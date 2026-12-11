import Foundation
import GarageDomain
import Observation

/// State and rules of CA05, add or edit a maintenance task.
@Observable
public final class TaskForm {
  public enum Problem: Hashable, Sendable {
    case nameMissing, noInterval, distanceNotANumber, monthsNotANumber, lastOdometerNotANumber
  }

  public let vehicle: GarageSnapshot
  /// Nil when adding.
  public let editing: TaskDefinition?
  public let taskID: UUID
  /// One identifier per form, so saving twice records once.
  public let eventID = UUID()
  public let openedAt: Date

  public var name: String
  public var area: MaintenanceArea
  public var distanceText: String
  public var monthsText: String
  /// Off means the owner does not know, and the task stays unknown until it is first recorded as done.
  public var knowsLastDone: Bool
  public var lastDoneDate: Date
  public var lastDoneOdometerText: String
  private let initial: TaskDefinition?

  public init(vehicle: GarageSnapshot, editing: TaskDefinition? = nil, now: Date) {
    self.vehicle = vehicle
    self.editing = editing
    taskID = editing?.taskID ?? UUID()
    openedAt = now
    initial = editing
    name = editing?.name ?? ""
    area = editing?.area ?? .other
    let unit = vehicle.info.distanceUnit
    distanceText =
      editing?.distanceInterval.map {
        DistanceValue.display(meters: $0.meters, in: unit, fractionDigits: 0).formatted(.number.grouping(.never))
      } ?? ""
    monthsText = editing?.monthInterval.map(String.init) ?? ""
    let baseline = editing?.baseline
    knowsLastDone = baseline != nil
    lastDoneDate = baseline?.day.map { Self.date($0, zone: vehicle.info.homeZoneID) } ?? now
    lastDoneOdometerText =
      baseline?.odometer.map {
        DistanceValue.display(meters: $0.meters, in: unit, fractionDigits: 1)
          .formatted(.number.grouping(.never).precision(.fractionLength(0...1)))
      } ?? ""
  }

  public var unit: DistanceUnit { vehicle.info.distanceUnit }

  private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

  private var distance: DistanceValue? {
    Format.decimal(distanceText).map { DistanceValue($0, unit) }
  }

  private var months: Int? {
    Int(monthsText.trimmingCharacters(in: .whitespaces))
  }

  private var lastOdometer: DistanceValue? {
    Format.decimal(lastDoneOdometerText).map { DistanceValue($0, unit) }
  }

  public var problems: [Problem] {
    var problems: [Problem] = []
    if trimmedName.isEmpty { problems.append(.nameMissing) }
    let distanceOK = distanceText.isEmpty || (distance?.value ?? 0) > 0
    let monthsOK = monthsText.isEmpty || (months ?? 0) > 0 && (months ?? 0) <= 240
    if !distanceOK { problems.append(.distanceNotANumber) }
    if !monthsOK { problems.append(.monthsNotANumber) }
    if distanceOK, monthsOK, distanceText.isEmpty, monthsText.isEmpty { problems.append(.noInterval) }
    if knowsLastDone, !lastDoneOdometerText.isEmpty, (lastOdometer?.value ?? -1) < 0 {
      problems.append(.lastOdometerNotANumber)
    }
    return problems
  }

  public var definition: TaskDefinition {
    var baseline: TaskBaseline?
    if knowsLastDone {
      let zone = TimeZone(identifier: vehicle.info.homeZoneID) ?? .current
      baseline = TaskBaseline(
        day: CalendarDay(lastDoneDate, in: zone), odometer: lastDoneOdometerText.isEmpty ? nil : lastOdometer)
    }
    return TaskDefinition(
      taskID: taskID, name: trimmedName, area: area,
      distanceInterval: distanceText.isEmpty ? nil : distance, monthInterval: monthsText.isEmpty ? nil : months,
      // Lead times are kept from the earlier definition; this form does not edit them yet.
      distanceLead: initial?.distanceLead, dayLead: initial?.dayLead, baseline: baseline)
  }

  public var hasChanges: Bool {
    guard let initial else { return !trimmedName.isEmpty || !distanceText.isEmpty || !monthsText.isEmpty }
    return definition != initial
  }

  public func draft() -> EventDraft {
    EventDraft(
      id: eventID, vehicleID: vehicle.vehicleID, payload: .taskDefined(definition), occurredAt: openedAt,
      zoneID: vehicle.info.homeZoneID)
  }

  private static func date(_ day: CalendarDay, zone: String) -> Date {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: zone) ?? .current
    return calendar.date(from: DateComponents(year: day.year, month: day.month, day: day.day, hour: 12)) ?? Date()
  }
}
