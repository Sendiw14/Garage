import Foundation

/// Generic shapes, never a particular model. New cases go at the end; stored values decode as before.
public enum BodyType: String, Codable, Sendable, CaseIterable {
  case sedan, hatchback, suv, wagon, coupe, pickup, van
}

/// The color the owner picked for the poster car. Named after the swatch, never a maker's paint code.
public enum VehiclePaint: String, Codable, Sendable, CaseIterable {
  case signal, carbon, chalk, cobalt, racing, sand, cherry, slate
}

public struct VehicleInfo: Codable, Hashable, Sendable {
  public var name: String
  public var bodyType: BodyType
  public var distanceUnit: DistanceUnit
  public var homeZoneID: String
  /// Sample data is always labeled in the interface.
  public var isSample: Bool
  /// Optional, so records written before paint existed keep their exact bytes and hashes:
  /// a nil value is left out of the encoding.
  public var paint: VehiclePaint?

  public init(
    name: String, bodyType: BodyType, distanceUnit: DistanceUnit, homeZoneID: String, isSample: Bool = false,
    paint: VehiclePaint? = nil
  ) {
    self.name = name
    self.bodyType = bodyType
    self.distanceUnit = distanceUnit
    self.homeZoneID = homeZoneID
    self.isSample = isSample
    self.paint = paint
  }
}

public enum ReadingSource: String, Codable, Sendable {
  case manual, photoConfirmed, imported, correction
}

public struct OdometerEntry: Codable, Hashable, Sendable {
  public var reading: DistanceValue
  public var source: ReadingSource
  public var note: String
  /// Event whose reading this one replaces.
  public var corrects: UUID?
  /// Set when the physical odometer was replaced: starts a new segment.
  public var startsNewSegment: Bool
  /// Required for a correction or a replacement.
  public var reason: String?

  public init(
    reading: DistanceValue, source: ReadingSource = .manual, note: String = "",
    corrects: UUID? = nil, startsNewSegment: Bool = false, reason: String? = nil
  ) {
    self.reading = reading
    self.source = source
    self.note = note
    self.corrects = corrects
    self.startsNewSegment = startsNewSegment
    self.reason = reason
  }
}

public enum MaintenanceArea: String, Codable, Sendable, CaseIterable {
  case tires, brakes, battery, fluids, other
}

public struct TaskBaseline: Codable, Hashable, Sendable {
  public var day: CalendarDay?
  public var odometer: DistanceValue?

  public init(day: CalendarDay? = nil, odometer: DistanceValue? = nil) {
    self.day = day
    self.odometer = odometer
  }
}

public struct TaskDefinition: Codable, Hashable, Sendable {
  public var taskID: UUID
  public var name: String
  public var area: MaintenanceArea
  public var distanceInterval: DistanceValue?
  public var monthInterval: Int?
  /// Defaults to 10 percent of the distance interval.
  public var distanceLead: DistanceValue?
  /// Defaults to 30 days.
  public var dayLead: Int?
  public var baseline: TaskBaseline?

  public init(
    taskID: UUID = UUID(), name: String, area: MaintenanceArea = .other,
    distanceInterval: DistanceValue? = nil, monthInterval: Int? = nil,
    distanceLead: DistanceValue? = nil, dayLead: Int? = nil, baseline: TaskBaseline? = nil
  ) {
    self.taskID = taskID
    self.name = name
    self.area = area
    self.distanceInterval = distanceInterval
    self.monthInterval = monthInterval
    self.distanceLead = distanceLead
    self.dayLead = dayLead
    self.baseline = baseline
  }
}

public struct ServiceEntry: Codable, Hashable, Sendable {
  public var completedTaskIDs: [UUID]
  public var odometer: DistanceValue?
  public var cost: Money?
  public var notes: String

  public init(completedTaskIDs: [UUID], odometer: DistanceValue?, cost: Money? = nil, notes: String = "") {
    self.completedTaskIDs = completedTaskIDs
    self.odometer = odometer
    self.cost = cost
    self.notes = notes
  }
}

public struct TaskStatusChange: Codable, Hashable, Sendable {
  public enum Change: Codable, Hashable, Sendable {
    case deferred(until: CalendarDay?, odometer: DistanceValue?)
    case notApplicable
    case active
  }

  public var taskID: UUID
  public var change: Change

  public init(taskID: UUID, change: Change) {
    self.taskID = taskID
    self.change = change
  }
}

public struct Tombstone: Codable, Hashable, Sendable {
  public var reason: String

  public init(reason: String = "") {
    self.reason = reason
  }
}

public enum EventPayload: Hashable, Sendable {
  case vehicleAdded(VehicleInfo)
  case odometer(OdometerEntry)
  case taskDefined(TaskDefinition)
  case service(ServiceEntry)
  case taskStatus(TaskStatusChange)
  case tombstone(Tombstone)

  public var kind: String {
    switch self {
    case .vehicleAdded: "vehicleAdded"
    case .odometer: "odometer"
    case .taskDefined: "taskDefined"
    case .service: "service"
    case .taskStatus: "taskStatus"
    case .tombstone: "tombstone"
    }
  }

  /// Bumped when a payload shape changes; old versions are upgraded in `init(kind:version:data:)`.
  public var version: Int { 1 }

  /// Deterministic bytes. These exact bytes are stored and hashed.
  public func encoded() throws -> Data {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    return switch self {
    case .vehicleAdded(let value): try encoder.encode(value)
    case .odometer(let value): try encoder.encode(value)
    case .taskDefined(let value): try encoder.encode(value)
    case .service(let value): try encoder.encode(value)
    case .taskStatus(let value): try encoder.encode(value)
    case .tombstone(let value): try encoder.encode(value)
    }
  }

  public init(kind: String, version: Int, data: Data) throws {
    guard version == 1 else { throw LedgerError.unsupportedPayload(kind: kind, version: version) }
    let decoder = JSONDecoder()
    switch kind {
    case "vehicleAdded": self = .vehicleAdded(try decoder.decode(VehicleInfo.self, from: data))
    case "odometer": self = .odometer(try decoder.decode(OdometerEntry.self, from: data))
    case "taskDefined": self = .taskDefined(try decoder.decode(TaskDefinition.self, from: data))
    case "service": self = .service(try decoder.decode(ServiceEntry.self, from: data))
    case "taskStatus": self = .taskStatus(try decoder.decode(TaskStatusChange.self, from: data))
    case "tombstone": self = .tombstone(try decoder.decode(Tombstone.self, from: data))
    default: throw LedgerError.unsupportedPayload(kind: kind, version: version)
    }
  }
}
