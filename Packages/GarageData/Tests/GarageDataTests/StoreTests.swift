import Foundation
import GarageDomain
import SwiftData
import Testing

@testable import GarageData

private let zone = "Europe/London"

private struct Disk {
  let directory = URL.temporaryDirectory.appending(path: "garage-tests-\(UUID().uuidString)")
  var location: GarageStoreLocation { .file(directory.appending(path: "ledger.store")) }
  func remove() { try? FileManager.default.removeItem(at: directory) }
}

private func vehicle(_ id: UUID, name: String = "Daily") -> EventDraft {
  EventDraft(
    vehicleID: id,
    payload: .vehicleAdded(VehicleInfo(name: name, bodyType: .hatchback, distanceUnit: .kilometers, homeZoneID: zone)),
    occurredAt: Date(timeIntervalSince1970: 1_700_000_000), zoneID: zone)
}

private func reading(_ vehicleID: UUID, _ km: Int, id: UUID = UUID(), at seconds: Double) -> EventDraft {
  EventDraft(
    id: id, vehicleID: vehicleID,
    payload: .odometer(OdometerEntry(reading: DistanceValue(Decimal(km), .kilometers))),
    occurredAt: Date(timeIntervalSince1970: seconds), zoneID: zone)
}

@Suite struct Store {
  @Test func appendWritesTheEventAndSnapshotTogetherAndSurvivesReopening() async throws {
    let disk = Disk()
    defer { disk.remove() }
    let car = UUID()
    let device = UUID()
    let store = try await SwiftDataLedgerStore.open(disk.location, deviceID: device)
    try await store.append(vehicle(car))
    try await store.append(reading(car, 100, at: 1_700_000_100))

    let reopened = try await SwiftDataLedgerStore.open(disk.location, deviceID: device)
    try await reopened.append(reading(car, 200, at: 1_700_000_200))
    let events = try await reopened.events(for: car)
    #expect(events.map(\.sequence) == [0, 1, 2])
    #expect(ChainProblem.verify(events).isEmpty)
    #expect(try await reopened.snapshots().first?.latestReading?.value.value == 200)
  }

  @Test func appendingTwiceStoresOneEvent() async throws {
    let store = try await SwiftDataLedgerStore.open(.memory, deviceID: UUID())
    let car = UUID()
    try await store.append(vehicle(car))
    let id = UUID()
    let first = try await store.append(reading(car, 100, id: id, at: 1_700_000_100))
    let second = try await store.append(reading(car, 100, id: id, at: 1_700_000_100))
    #expect(first == second)
    #expect(try await store.events(for: car).count == 2)
    await #expect(throws: LedgerError.identifierConflict(id)) {
      try await store.append(reading(car, 101, id: id, at: 1_700_000_100))
    }
  }

  @Test func aFailedWriteLeavesNeitherEventNorSnapshotChange() async throws {
    struct DiskFull: Error {}
    let disk = Disk()
    defer { disk.remove() }
    let car = UUID()
    let device = UUID()
    let healthy = try await SwiftDataLedgerStore.open(disk.location, deviceID: device)
    try await healthy.append(vehicle(car))

    let failing = try await SwiftDataLedgerStore.open(
      disk.location, deviceID: device, hooks: StoreHooks(beforeSave: { throw DiskFull() }))
    await #expect(throws: DiskFull.self) { try await failing.append(reading(car, 100, at: 1_700_000_100)) }
    #expect(try await failing.events(for: car).count == 1)
    #expect(try await failing.snapshots().first?.latestReading == nil)

    let reopened = try await SwiftDataLedgerStore.open(disk.location, deviceID: device)
    #expect(try await reopened.events(for: car).count == 1)
  }

  @Test func supersedingTheSameEventTwiceIsRefused() async throws {
    let store = try await SwiftDataLedgerStore.open(.memory, deviceID: UUID())
    let car = UUID()
    try await store.append(vehicle(car))
    let target = try await store.append(reading(car, 100, at: 1_700_000_100))
    var delete = EventDraft(
      vehicleID: car, payload: .tombstone(Tombstone()), occurredAt: Date(timeIntervalSince1970: 1_700_000_200),
      zoneID: zone, supersedes: target.id)
    try await store.append(delete)
    delete.id = UUID()
    await #expect(throws: LedgerError.alreadySuperseded(target.id)) { try await store.append(delete) }
    delete.supersedes = UUID()
    await #expect(throws: LedgerError.self) { try await store.append(delete) }
  }

  @Test func vehiclesAreListedInTheOrderTheyWereAddedAndRebuildKeepsThem() async throws {
    let store = try await SwiftDataLedgerStore.open(.memory, deviceID: UUID())
    let first = UUID()
    let second = UUID()
    try await store.append(vehicle(first, name: "First"))
    var later = vehicle(second, name: "Second")
    later.occurredAt += 60
    try await store.append(later)
    let before = try await store.snapshots()
    #expect(before.map(\.info.name) == ["First", "Second"])
    try await store.rebuild(first)
    #expect(try await store.snapshots() == before)
  }
}
