import Foundation
import GarageDomain
import Observation

/// A common maintenance item offered when a vehicle is added. These are starting points, not a maker's
/// schedule: the sheet says so, and every one can be edited or stopped later.
public struct StarterTask: Hashable, Sendable, Identifiable {
  public var id: String
  public var name: String
  public var area: MaintenanceArea
  public var distance: DistanceValue?
  public var months: Int?

  /// Round numbers in the owner's unit, so the schedule reads naturally.
  public static func all(in unit: DistanceUnit) -> [StarterTask] {
    func distance(_ kilometers: Int, _ miles: Int) -> DistanceValue {
      unit == .kilometers ? DistanceValue(Decimal(kilometers), .kilometers) : DistanceValue(Decimal(miles), .miles)
    }
    return [
      StarterTask(
        id: "oil", name: String(localized: "Oil change"), area: .fluids, distance: distance(10_000, 6_000), months: 12),
      StarterTask(
        id: "tires", name: String(localized: "Tire rotation"), area: .tires, distance: distance(10_000, 6_000)),
      StarterTask(
        id: "brakes", name: String(localized: "Brake inspection"), area: .brakes, distance: distance(20_000, 12_000),
        months: 24),
      StarterTask(id: "battery", name: String(localized: "Battery check"), area: .battery, months: 12),
      StarterTask(id: "coolant", name: String(localized: "Coolant check"), area: .fluids, months: 24),
      StarterTask(
        id: "airFilter", name: String(localized: "Air filter"), area: .other, distance: distance(20_000, 12_000)),
    ]
  }

  /// No baseline: until the owner says when it was last done, the task is honestly unknown.
  func definition(id taskID: UUID) -> TaskDefinition {
    TaskDefinition(taskID: taskID, name: name, area: area, distanceInterval: distance, monthInterval: months)
  }
}

/// State and rules of GA06, add or edit a vehicle.
@Observable
public final class VehicleForm {
  public enum Problem: Hashable, Sendable {
    case nameMissing, odometerNotANumber
  }

  /// Nil when adding.
  public let editing: GarageSnapshot?
  public let vehicleID: UUID
  public let openedAt: Date
  /// Fixed per form, so saving again after a failure records each item once.
  private let vehicleEventID = UUID()
  private let odometerEventID = UUID()
  /// One task identifier per starter, the same in either unit.
  private let taskIDs: [String: UUID]
  private let zoneID: String

  public var name: String
  public var bodyType: BodyType
  public var paint: VehiclePaint
  public var unit: DistanceUnit {
    didSet { if oldValue != unit { starters = StarterTask.all(in: unit) } }
  }
  public var odometerText = ""
  public private(set) var starters: [StarterTask]
  public var chosenStarters: Set<String>

  public init(editing: GarageSnapshot? = nil, now: Date, zone: TimeZone = .current, locale: Locale = .current) {
    self.editing = editing
    vehicleID = editing?.vehicleID ?? UUID()
    openedAt = now
    zoneID = editing?.info.homeZoneID ?? zone.identifier
    name = editing?.info.name ?? ""
    bodyType = editing?.info.bodyType ?? .hatchback
    paint = editing?.info.paint ?? .signal
    let unit = editing?.info.distanceUnit ?? (locale.measurementSystem == .metric ? .kilometers : .miles)
    self.unit = unit
    let starters = StarterTask.all(in: unit)
    self.starters = starters
    taskIDs = Dictionary(uniqueKeysWithValues: starters.map { ($0.id, UUID()) })
    // The first four are the ones nearly every car needs; the rest are offered, not assumed.
    chosenStarters = editing == nil ? Set(starters.prefix(4).map(\.id)) : []
  }

  public var isNew: Bool { editing == nil }

  private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

  private var odometer: DistanceValue? {
    Format.decimal(odometerText).map { DistanceValue($0, unit) }
  }

  public var problems: [Problem] {
    var problems: [Problem] = []
    if trimmedName.isEmpty { problems.append(.nameMissing) }
    if isNew, !odometerText.isEmpty, (odometer?.value ?? -1) < 0 { problems.append(.odometerNotANumber) }
    return problems
  }

  public var hasChanges: Bool {
    guard let editing else { return !trimmedName.isEmpty || !odometerText.isEmpty }
    // A vehicle saved before paint existed shows the default colour, which is not a change.
    return trimmedName != editing.info.name || bodyType != editing.info.bodyType
      || paint != (editing.info.paint ?? .signal)
  }

  public var info: VehicleInfo {
    VehicleInfo(
      name: trimmedName, bodyType: bodyType, distanceUnit: unit, homeZoneID: zoneID,
      isSample: editing?.info.isSample ?? false, paint: paint)
  }

  /// Every record this form saves, vehicle first. The same form always produces the same drafts.
  public func drafts() -> [EventDraft] {
    var payloads: [(UUID, EventPayload)] = [(vehicleEventID, .vehicleAdded(info))]
    if isNew {
      if let odometer, !odometerText.isEmpty {
        payloads.append((odometerEventID, .odometer(OdometerEntry(reading: odometer))))
      }
      for starter in starters where chosenStarters.contains(starter.id) {
        // The task identifier doubles as the event identifier of its first definition.
        guard let taskID = taskIDs[starter.id] else { continue }
        payloads.append((taskID, .taskDefined(starter.definition(id: taskID))))
      }
    }
    return payloads.map { id, payload in
      EventDraft(id: id, vehicleID: vehicleID, payload: payload, occurredAt: openedAt, zoneID: zoneID)
    }
  }
}
