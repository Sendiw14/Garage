import Foundation

public struct OdometerReading: Codable, Hashable, Sendable {
  public var eventID: UUID
  /// What the odometer showed, after any correction.
  public var value: DistanceValue
  public var takenAtMillis: Int64
  public var segment: Int
  /// Lifetime distance across odometer replacements.
  public var continuousMeters: Int

  public var takenAt: Date { Date(millis: takenAtMillis) }
}

/// Last confirmed reading plus recorded driving. Always labeled "Estimated"; it becomes a
/// reading only if the owner confirms it.
public struct OdometerEstimate: Hashable, Sendable {
  public var meters: Int
  public var basedOn: OdometerReading
}

public enum OdometerIssue: Error, Equatable {
  case negative
  case lowerThanPrevious(OdometerReading)
  case higherThanLater(OdometerReading)
  case reasonRequired
  /// "Correct previous" needs an earlier reading to correct.
  case nothingToCorrect
}

public enum OdometerResolution: Hashable, Sendable {
  case normal
  case correctPrevious(reason: String)
  case odometerReplaced(reason: String)
}

public enum OdometerRules {
  /// Average distance per day above which the owner is warned. Never blocks.
  public static let jumpWarningMetersPerDay = 1_500_000
}

private struct RawReading {
  var stamp: EventStamp
  var value: DistanceValue
  var newSegment: Bool
}

extension VehicleState {
  /// Oldest first.
  public var readings: [OdometerReading] {
    let amended = amendments
    var raw: [RawReading] = []
    for entry in odometerEntries.values {
      let id = entry.stamp.eventID
      let value = amended[id]?.value.reading ?? entry.value.reading
      raw.append(RawReading(stamp: entry.stamp, value: value, newSegment: entry.value.startsNewSegment))
    }
    for entry in serviceEntries.values {
      let id = entry.stamp.eventID
      guard let value = amended[id]?.value.reading ?? entry.value.odometer else { continue }
      raw.append(RawReading(stamp: entry.stamp, value: value, newSegment: false))
    }
    raw.sort { $0.stamp < $1.stamp }

    var result: [OdometerReading] = []
    var segment = 0
    var offset = 0
    for item in raw {
      if item.newSegment, let last = result.last {
        segment += 1
        offset = last.continuousMeters - item.value.meters
      }
      result.append(
        OdometerReading(
          eventID: item.stamp.eventID, value: item.value, takenAtMillis: item.stamp.occurredAtMillis,
          segment: segment, continuousMeters: item.value.meters + offset))
    }
    return result
  }

  public var latestReading: OdometerReading? { readings.last }

  public func estimate(drivenSinceMeters: Int) -> OdometerEstimate? {
    guard drivenSinceMeters > 0, let last = latestReading else { return nil }
    return OdometerEstimate(meters: last.value.meters + drivenSinceMeters, basedOn: last)
  }

  /// Checks `value` against its neighbours in time and returns the entry to record.
  /// `eventID` is excluded so that saving the same form twice stays valid.
  public func odometerEntry(
    _ value: DistanceValue, takenAt: Date, eventID: UUID,
    resolution: OdometerResolution = .normal, source: ReadingSource = .manual, note: String = ""
  ) throws(OdometerIssue) -> OdometerEntry {
    guard value.value >= 0 else { throw .negative }
    let others = readings.filter { $0.eventID != eventID }
    let millis = takenAt.millis
    let previous = others.last { $0.takenAtMillis <= millis }
    let later = others.first { $0.takenAtMillis > millis }

    switch resolution {
    case .normal:
      if let previous, value.meters < previous.value.meters { throw .lowerThanPrevious(previous) }
      // A later reading in a new segment belongs to a different odometer.
      if let later, later.segment == previous?.segment ?? later.segment, value.meters > later.value.meters {
        throw .higherThanLater(later)
      }
      return OdometerEntry(reading: value, source: source, note: note)

    case .correctPrevious(let reason):
      return try correction(value, of: previous, among: others, reason: reason, note: note)

    case .odometerReplaced(let reason):
      guard !reason.trimmingCharacters(in: .whitespaces).isEmpty else { throw .reasonRequired }
      if let later { throw .higherThanLater(later) }
      return OdometerEntry(reading: value, source: source, note: note, startsNewSegment: true, reason: reason)
    }
  }

  private func correction(
    _ value: DistanceValue, of previous: OdometerReading?, among others: [OdometerReading], reason: String, note: String
  ) throws(OdometerIssue) -> OdometerEntry {
    guard !reason.trimmingCharacters(in: .whitespaces).isEmpty else { throw .reasonRequired }
    guard let previous else { throw .nothingToCorrect }
    let earlier = others.last { $0.takenAtMillis < previous.takenAtMillis && $0.segment == previous.segment }
    if let earlier, value.meters < earlier.value.meters { throw .lowerThanPrevious(earlier) }
    return OdometerEntry(reading: value, source: .correction, note: note, corrects: previous.eventID, reason: reason)
  }

  /// True when the implied average since the previous reading is implausibly high.
  public func isLargeJump(_ value: DistanceValue, takenAt: Date, eventID: UUID) -> Bool {
    let millis = takenAt.millis
    guard let previous = readings.last(where: { $0.eventID != eventID && $0.takenAtMillis <= millis }) else {
      return false
    }
    let days = max(1, Double(millis - previous.takenAtMillis) / 86_400_000)
    return Double(value.meters - previous.value.meters) / days > Double(OdometerRules.jumpWarningMetersPerDay)
  }
}
