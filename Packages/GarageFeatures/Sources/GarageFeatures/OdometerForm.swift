import Foundation
import GarageDomain
import Observation

/// State and rules of CA11. Validation is the domain's; this only holds what the owner is typing.
@Observable
public final class OdometerForm {
  public enum Choice: Hashable, Sendable {
    case correctPrevious, replaced
  }

  public let vehicle: GarageSnapshot
  let state: VehicleState
  /// One identifier per form, so saving twice records once.
  public let eventID = UUID()
  public let openedAt: Date
  public let unit: DistanceUnit
  private let initialTenths: Int

  public var tenths: Int {
    didSet { if !isTyping { text = Self.text(tenths) } }
  }
  public var text: String {
    didSet { if isTyping, let value = Format.decimal(text) { tenths = Self.tenths(value) } }
  }
  /// True while the numeric field is the input.
  public var isTyping = false
  public var choice: Choice?
  public var reason = ""

  public init(vehicle: GarageSnapshot, state: VehicleState, now: Date) {
    self.vehicle = vehicle
    self.state = state
    openedAt = now
    unit = vehicle.info.distanceUnit
    let start = vehicle.latestReading.map {
      Self.tenths(DistanceValue.display(meters: $0.value.meters, in: vehicle.info.distanceUnit, fractionDigits: 1))
    }
    initialTenths = start ?? 0
    tenths = start ?? 0
    text = Self.text(start ?? 0)
  }

  private static func text(_ tenths: Int) -> String {
    (Decimal(tenths) / 10).formatted(.number.grouping(.never).precision(.fractionLength(0...1)))
  }

  private static func tenths(_ value: Decimal) -> Int {
    min(max((value * 10).roundedHalfUp(0).intValue, 0), WheelMath.maximum)
  }

  /// Nil while the typed text is not a number.
  public var value: DistanceValue? {
    if isTyping {
      guard let typed = Format.decimal(text), typed >= 0, typed * 10 <= Decimal(WheelMath.maximum) else { return nil }
      return DistanceValue(typed, unit)
    }
    return DistanceValue(Decimal(tenths) / 10, unit)
  }

  public var hasChanges: Bool { tenths != initialTenths || choice != nil }

  private var resolution: OdometerResolution {
    switch choice {
    case nil: .normal
    case .correctPrevious: .correctPrevious(reason: reason)
    case .replaced: .odometerReplaced(reason: reason)
    }
  }

  /// Why the reading cannot be saved yet.
  public var issue: OdometerIssue? {
    guard let value else { return nil }
    do {
      _ = try state.odometerEntry(value, takenAt: openedAt, eventID: eventID, resolution: resolution)
      return nil
    } catch {
      return error
    }
  }

  /// The reading that makes this one "lower", whichever choice is selected.
  public var conflictingReading: OdometerReading? {
    guard let value else { return nil }
    do {
      _ = try state.odometerEntry(value, takenAt: openedAt, eventID: eventID)
      return nil
    } catch {
      if case .lowerThanPrevious(let previous) = error { return previous }
      return nil
    }
  }

  public var isLargeJump: Bool {
    guard let value, choice == nil else { return false }
    return state.isLargeJump(value, takenAt: openedAt, eventID: eventID)
  }

  public var canSave: Bool { value != nil && issue == nil }

  public func draft() throws -> EventDraft {
    guard let value else { throw OdometerIssue.negative }
    // A choice made for an earlier value no longer applies once the value is valid again.
    let effective = conflictingReading == nil ? .normal : resolution
    let entry = try state.odometerEntry(value, takenAt: openedAt, eventID: eventID, resolution: effective)
    return EventDraft(
      id: eventID, vehicleID: vehicle.vehicleID, payload: .odometer(entry), occurredAt: openedAt,
      zoneID: vehicle.info.homeZoneID)
  }
}
