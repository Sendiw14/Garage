import Foundation
import GarageDomain

let zone = "Europe/London"
let london = TimeZone(identifier: zone)!

func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 12, in timeZone: TimeZone = london) -> Date {
  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = timeZone
  return calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
}

func day(_ year: Int, _ month: Int, _ day: Int) -> CalendarDay {
  CalendarDay(year: year, month: month, day: day)
}

func km(_ value: Int) -> DistanceValue { DistanceValue(Decimal(value), .kilometers) }

/// Appends events to one vehicle the way a store does, keeping the incrementally built state.
struct Garage {
  let vehicleID = UUID()
  let deviceID = UUID()
  var events: [LedgerEvent] = []
  var state: VehicleState
  private var clock = date(2026, 1, 1)

  init() throws {
    state = VehicleState(vehicleID: vehicleID)
    try record(
      .vehicleAdded(VehicleInfo(name: "Test", bodyType: .sedan, distanceUnit: .kilometers, homeZoneID: zone)),
      at: date(2025, 1, 1))
  }

  @discardableResult
  mutating func record(
    _ payload: EventPayload, at occurred: Date, id: UUID = UUID(), supersedes: UUID? = nil
  ) throws -> LedgerEvent {
    clock += 1
    let draft = EventDraft(
      id: id, vehicleID: vehicleID, payload: payload, occurredAt: occurred, zoneID: zone, supersedes: supersedes)
    let event = try LedgerEvent.seal(draft, after: events.last, deviceID: deviceID, recordedAt: clock)
    events.append(event)
    try state.apply(event)
    return event
  }

  @discardableResult
  mutating func read(
    _ value: Int, on occurred: Date, resolution: OdometerResolution = .normal
  ) throws -> LedgerEvent {
    let id = UUID()
    let entry = try state.odometerEntry(km(value), takenAt: occurred, eventID: id, resolution: resolution)
    return try record(.odometer(entry), at: occurred, id: id)
  }
}
