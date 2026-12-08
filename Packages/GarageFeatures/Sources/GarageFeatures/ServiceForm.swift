import Foundation
import GarageDomain
import Observation

/// State and rules of CA08. Parts and attachments arrive with the Care milestone.
@Observable
public final class ServiceForm {
  public enum Problem: Hashable, Sendable {
    case nothingRecorded, odometerNotANumber, odometerLower(OdometerReading), odometerHigher(OdometerReading)
    case costNotANumber
  }

  public let vehicle: GarageSnapshot
  let state: VehicleState
  /// One identifier per form, so saving twice records once.
  public let eventID = UUID()
  public let openedAt: Date

  public var date: Date
  public var odometerText: String
  public var selectedTasks: Set<UUID>
  public var costText = ""
  public var currency: String
  public var notes = ""
  private let initialOdometerText: String
  private let initialTasks: Set<UUID>

  public init(
    vehicle: GarageSnapshot, state: VehicleState, now: Date, preselected: UUID? = nil, currency: String
  ) {
    self.vehicle = vehicle
    self.state = state
    openedAt = now
    date = now
    self.currency = currency
    let odometer = vehicle.latestReading.map {
      DistanceValue.display(meters: $0.value.meters, in: vehicle.info.distanceUnit, fractionDigits: 1)
        .formatted(.number.grouping(.never).precision(.fractionLength(0...1)))
    }
    odometerText = odometer ?? ""
    initialOdometerText = odometer ?? ""
    initialTasks = preselected.map { [$0] } ?? []
    selectedTasks = initialTasks
  }

  public var tasks: [TaskDefinition] { vehicle.tasks.map(\.definition) }

  public var hasChanges: Bool {
    odometerText != initialOdometerText || selectedTasks != initialTasks || !costText.isEmpty || !notes.isEmpty
      || date != openedAt
  }

  /// The chosen day at the time the form was opened, so retries describe the same instant.
  public var occurredAt: Date {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: vehicle.info.homeZoneID) ?? .current
    let time = calendar.dateComponents([.hour, .minute, .second], from: openedAt)
    return calendar.date(
      bySettingHour: time.hour!, minute: time.minute!, second: time.second!, of: date) ?? date
  }

  private var odometer: DistanceValue? {
    Format.decimal(odometerText).map { DistanceValue($0, vehicle.info.distanceUnit) }
  }

  private var cost: Money? {
    Format.decimal(costText).map { Money($0, currency) }
  }

  public var problems: [Problem] {
    var problems: [Problem] = []
    if selectedTasks.isEmpty && notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
      problems.append(.nothingRecorded)
    }
    if !odometerText.isEmpty {
      if let odometer, odometer.value >= 0 {
        do {
          _ = try state.odometerEntry(odometer, takenAt: occurredAt, eventID: eventID)
        } catch .lowerThanPrevious(let reading) {
          problems.append(.odometerLower(reading))
        } catch .higherThanLater(let reading) {
          problems.append(.odometerHigher(reading))
        } catch {
          problems.append(.odometerNotANumber)
        }
      } else {
        problems.append(.odometerNotANumber)
      }
    }
    if !costText.isEmpty, (cost?.amount ?? -1) < 0 {
      problems.append(.costNotANumber)
    }
    return problems
  }

  public var isLargeJump: Bool {
    odometer.map { state.isLargeJump($0, takenAt: occurredAt, eventID: eventID) } ?? false
  }

  public func draft() -> EventDraft {
    let entry = ServiceEntry(
      completedTaskIDs: tasks.map(\.taskID).filter(selectedTasks.contains), odometer: odometer, cost: cost,
      notes: notes.trimmingCharacters(in: .whitespacesAndNewlines))
    return EventDraft(
      id: eventID, vehicleID: vehicle.vehicleID, payload: .service(entry), occurredAt: occurredAt,
      zoneID: vehicle.info.homeZoneID)
  }
}
