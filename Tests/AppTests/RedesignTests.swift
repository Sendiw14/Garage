import Foundation
import GarageData
import GarageDomain
import GarageFeatures
import Testing

@testable import Garage

nonisolated private let today = Date(timeIntervalSince1970: 1_796_817_600)  // 2026-12-09 12:00 UTC

/// A store that fails every write after the first `allowed` ones.
private actor CountingStore: LedgerStore {
  struct Failure: Error {}
  let base: SwiftDataLedgerStore
  var allowed = Int.max

  init(base: SwiftDataLedgerStore) { self.base = base }
  func allow(_ count: Int) { allowed = count }

  func append(_ draft: EventDraft) async throws -> LedgerEvent {
    guard allowed > 0 else { throw Failure() }
    allowed -= 1
    return try await base.append(draft)
  }
  func state(for vehicleID: UUID) async throws -> VehicleState { try await base.state(for: vehicleID) }
  func snapshots() async throws -> [GarageSnapshot] { try await base.snapshots() }
  func events(for vehicleID: UUID) async throws -> [LedgerEvent] { try await base.events(for: vehicleID) }
  func rebuild(_ vehicleID: UUID) async throws { try await base.rebuild(vehicleID) }
}

private func makeModel(seeded: Bool) async throws -> (GarageModel, CountingStore) {
  let base = try await SwiftDataLedgerStore.open(.memory, deviceID: UUID(), now: { today })
  if seeded { try await SampleGarage.seed(base, now: today) }
  let store = CountingStore(base: base)
  let defaults = UserDefaults(suiteName: "garage-redesign-\(UUID().uuidString)")!
  let model = GarageModel(openStore: { store }, now: { today }, defaults: defaults)
  await model.load()
  return (model, store)
}

@Suite struct RedesignTests {
  @Test func addingAVehicleSavesItsReadingAndTheChosenStarterTasks() async throws {
    let (model, _) = try await makeModel(seeded: false)
    let form = VehicleForm(now: today, zone: .gmt, locale: Locale(identifier: "en_GB"))
    form.name = "  Runabout "
    form.paint = .cobalt
    form.odometerText = "12500"
    #expect(form.problems.isEmpty)
    #expect(form.chosenStarters.count == 4)

    try await model.saveAll(form.drafts())
    let snapshot = try #require(model.snapshots.first)
    #expect(snapshot.info.name == "Runabout")
    #expect(snapshot.info.paint == .cobalt)
    #expect(snapshot.info.distanceUnit == .kilometers)
    #expect(snapshot.latestReading?.value == DistanceValue(12_500, .kilometers))
    #expect(snapshot.tasks.count == 4)
    // Starter tasks have no baseline, so none of them claims to be due.
    #expect(snapshot.evaluations(today: snapshot.today(at: today)).allSatisfy { $0.status == .unknown })
  }

  @Test func savingAgainAfterAFailureAddsNothingTwice() async throws {
    let (model, store) = try await makeModel(seeded: false)
    let form = VehicleForm(now: today, zone: .gmt, locale: Locale(identifier: "en_GB"))
    form.name = "Daily"
    form.odometerText = "100"
    await store.allow(2)
    await #expect(throws: (any Error).self) { try await model.saveAll(form.drafts()) }

    await store.allow(.max)
    try await model.saveAll(form.drafts())
    let snapshot = try #require(model.snapshots.first)
    let events = try await store.events(for: snapshot.vehicleID)
    #expect(events.count == 6)
    #expect(snapshot.tasks.count == 4)
  }

  @Test func aNameIsRequiredAndAnOdometerMustBeANumber() {
    let form = VehicleForm(now: today, zone: .gmt, locale: Locale(identifier: "en_GB"))
    form.odometerText = "lots"
    #expect(form.problems == [.nameMissing, .odometerNotANumber])
  }

  @Test func editingOnlyAddsTheVehicleRecordAndOldVehiclesAreUnchangedUntilEdited() async throws {
    let (model, store) = try await makeModel(seeded: true)
    let daily = try #require(model.snapshots.first)
    let form = VehicleForm(editing: daily, now: today)
    #expect(!form.hasChanges)
    form.paint = .racing
    #expect(form.hasChanges)
    #expect(form.drafts().count == 1)

    let before = try await store.events(for: daily.vehicleID).count
    try await model.saveAll(form.drafts())
    #expect(try await store.events(for: daily.vehicleID).count == before + 1)
    #expect(model.snapshots.first?.info.paint == .racing)
    #expect(model.snapshots.first?.info.name == "Daily")
  }

  @Test func aTaskNeedsAnIntervalAndKeepsItsBaselineOnlyWhenKnown() async throws {
    let (model, _) = try await makeModel(seeded: true)
    let vehicle = try #require(model.snapshots.first)
    let form = TaskForm(vehicle: vehicle, now: today)
    form.name = "Wiper blades"
    #expect(form.problems == [.noInterval])
    form.monthsText = "300"
    #expect(form.problems == [.monthsNotANumber])
    form.monthsText = "12"
    #expect(form.problems.isEmpty)
    #expect(form.definition.baseline == nil)
    form.knowsLastDone = true
    #expect(form.definition.baseline?.day != nil)
  }

  @Test func deletingAServiceTakesItOutOfHistoryButKeepsTheLedger() async throws {
    let (model, store) = try await makeModel(seeded: true)
    let daily = try #require(model.snapshots.first)
    let newest = try #require(daily.recentServices.first)
    let before = try await store.events(for: daily.vehicleID).count

    try await model.remove(newest.id, for: daily.vehicleID)
    let state = try await model.state(for: daily.vehicleID)
    #expect(!state.serviceRecords.contains { $0.id == newest.id })
    #expect(try await store.events(for: daily.vehicleID).count == before + 1)
  }

  @Test func stoppingATaskMarksItNotApplicable() async throws {
    let (model, _) = try await makeModel(seeded: true)
    let daily = try #require(model.snapshots.first)
    let task = try #require(daily.tasks.first)
    try await model.change(task.definition.taskID, to: .notApplicable, for: daily.vehicleID)
    let after = try #require(model.snapshots.first { $0.vehicleID == daily.vehicleID })
    #expect(after.tasks.first { $0.definition.taskID == task.definition.taskID }?.isNotApplicable == true)
  }
}
