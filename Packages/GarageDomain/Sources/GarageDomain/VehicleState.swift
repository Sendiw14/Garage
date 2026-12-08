import Foundation

public struct EventStamp: Hashable, Sendable, Comparable {
  public var eventID: UUID
  public var occurredAtMillis: Int64
  public var recordedAtMillis: Int64
  public var zoneID: String

  public var occurredAt: Date { Date(millis: occurredAtMillis) }
  public var day: CalendarDay { CalendarDay(occurredAt, in: TimeZone(identifier: zoneID) ?? .gmt) }

  public static func < (lhs: EventStamp, rhs: EventStamp) -> Bool {
    (lhs.occurredAtMillis, lhs.recordedAtMillis, lhs.eventID.uuidString)
      < (rhs.occurredAtMillis, rhs.recordedAtMillis, rhs.eventID.uuidString)
  }

  /// Order in which the owner made the entries, used for "latest wins" rules.
  func recordedAfter(_ other: EventStamp) -> Bool {
    (recordedAtMillis, eventID.uuidString) > (other.recordedAtMillis, other.eventID.uuidString)
  }
}

public struct Stamped<Value: Hashable & Sendable>: Hashable, Sendable {
  public var stamp: EventStamp
  public var value: Value
}

/// State derived from one vehicle's events. Everything is keyed by event identifier, so applying
/// events one at a time, in any order, gives the same result as a full rebuild.
public struct VehicleState: Hashable, Sendable {
  public let vehicleID: UUID
  private(set) var vehicles: [UUID: Stamped<VehicleInfo>] = [:]
  private(set) var odometerEntries: [UUID: Stamped<OdometerEntry>] = [:]
  private(set) var serviceEntries: [UUID: Stamped<ServiceEntry>] = [:]
  private(set) var taskDefinitions: [UUID: Stamped<TaskDefinition>] = [:]
  private(set) var statusChanges: [UUID: Stamped<TaskStatusChange>] = [:]
  public private(set) var supersededIDs: Set<UUID> = []

  public init(vehicleID: UUID) {
    self.vehicleID = vehicleID
  }

  public init(vehicleID: UUID, events: some Sequence<LedgerEvent>) throws {
    self.init(vehicleID: vehicleID)
    for event in events { try apply(event) }
  }

  public mutating func apply(_ event: LedgerEvent) throws {
    guard event.vehicleID == vehicleID else { return }
    if let target = event.supersedes {
      supersededIDs.insert(target)
      vehicles[target] = nil
      odometerEntries[target] = nil
      serviceEntries[target] = nil
      taskDefinitions[target] = nil
      statusChanges[target] = nil
    }
    guard !supersededIDs.contains(event.id) else { return }
    let stamp = EventStamp(
      eventID: event.id, occurredAtMillis: event.occurredAtMillis,
      recordedAtMillis: event.recordedAtMillis, zoneID: event.zoneID)
    switch try event.decodedPayload() {
    case .vehicleAdded(let value): vehicles[event.id] = Stamped(stamp: stamp, value: value)
    case .odometer(let value): odometerEntries[event.id] = Stamped(stamp: stamp, value: value)
    case .service(let value): serviceEntries[event.id] = Stamped(stamp: stamp, value: value)
    case .taskDefined(let value): taskDefinitions[event.id] = Stamped(stamp: stamp, value: value)
    case .taskStatus(let value): statusChanges[event.id] = Stamped(stamp: stamp, value: value)
    case .tombstone: break
    }
  }

  public var info: VehicleInfo? {
    vehicles.values.max { $1.stamp.recordedAfter($0.stamp) }?.value
  }

  /// One definition per task: the most recently recorded one.
  public var tasks: [TaskDefinition] {
    var latest: [UUID: Stamped<TaskDefinition>] = [:]
    for entry in taskDefinitions.values {
      if let current = latest[entry.value.taskID], !entry.stamp.recordedAfter(current.stamp) { continue }
      latest[entry.value.taskID] = entry
    }
    return latest.values.map(\.value).sorted { ($0.name, $0.taskID.uuidString) < ($1.name, $1.taskID.uuidString) }
  }

  /// Newest first.
  public var services: [Stamped<ServiceEntry>] {
    let amended = amendments
    return serviceEntries.values
      .map { entry in
        var entry = entry
        if let correction = amended[entry.stamp.eventID] { entry.value.odometer = correction.value.reading }
        return entry
      }
      .sorted { $1.stamp < $0.stamp }
  }

  /// Latest correction for each corrected event.
  var amendments: [UUID: Stamped<OdometerEntry>] {
    var result: [UUID: Stamped<OdometerEntry>] = [:]
    for entry in odometerEntries.values {
      guard let target = entry.value.corrects else { continue }
      if let current = result[target], !entry.stamp.recordedAfter(current.stamp) { continue }
      result[target] = entry
    }
    return result
  }

  func statusChange(for taskID: UUID) -> Stamped<TaskStatusChange>? {
    statusChanges.values.filter { $0.value.taskID == taskID }.max { $1.stamp.recordedAfter($0.stamp) }
  }
}
