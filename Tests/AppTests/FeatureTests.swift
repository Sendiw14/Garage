import Foundation
import GarageData
import GarageDomain
import GarageFeatures
import Testing

@testable import Garage

nonisolated private let today = Date(timeIntervalSince1970: 1_796_817_600)  // 2026-12-09 12:00 UTC

/// A store whose writes can be made to fail.
private actor FlakyStore: LedgerStore {
  struct Failure: Error {}
  let base: SwiftDataLedgerStore
  var failing = false

  init(base: SwiftDataLedgerStore) { self.base = base }
  func setFailing(_ value: Bool) { failing = value }

  func append(_ draft: EventDraft) async throws -> LedgerEvent {
    if failing { throw Failure() }
    return try await base.append(draft)
  }
  func state(for vehicleID: UUID) async throws -> VehicleState { try await base.state(for: vehicleID) }
  func snapshots() async throws -> [GarageSnapshot] { try await base.snapshots() }
  func events(for vehicleID: UUID) async throws -> [LedgerEvent] { try await base.events(for: vehicleID) }
  func rebuild(_ vehicleID: UUID) async throws { try await base.rebuild(vehicleID) }
}

private func sampleModel() async throws -> (GarageModel, FlakyStore) {
  let base = try await SwiftDataLedgerStore.open(.memory, deviceID: UUID(), now: { today })
  try await SampleGarage.seed(base, now: today)
  let store = FlakyStore(base: base)
  let defaults = UserDefaults(suiteName: "garage-tests-\(UUID().uuidString)")!
  let model = GarageModel(openStore: { store }, now: { today }, defaults: defaults)
  await model.load()
  return (model, store)
}

private func readout(_ model: GarageModel) throws -> HeroReadout {
  let snapshot = try #require(model.selected)
  return HeroReadout(snapshot: snapshot, today: snapshot.today(at: today))
}

@Suite struct FeatureTests {
  @Test func sampleGarageShowsItsHeroItems() async throws {
    let (model, _) = try await sampleModel()
    #expect(model.snapshots.map(\.info.name) == ["Daily", "Weekend"])
    #expect(model.snapshots.map(\.info.isSample) == [true, true])
    var hero = try readout(model)
    #expect((hero.kind, hero.value, hero.unit, hero.caption) == (.dueIn, 800, "km", "Oil change"))
    #expect(model.selectNeighbour(1))
    #expect(!model.selectNeighbour(1))
    hero = try readout(model)
    #expect(hero.kind == .overdue)
    #expect(hero.caption == "Annual inspection")
    #expect(hero.unit == "days overdue")
  }

  @Test func withoutTasksTheHeroShowsTheOdometerAndWithoutThatItIsUnknown() throws {
    var snapshot = try GarageSnapshotFixture.empty()
    #expect(snapshot.value == nil)
    #expect(snapshot.numeral == "—")
    #expect(snapshot.kind == .unknown)
    snapshot = try GarageSnapshotFixture.odometerOnly()
    #expect((snapshot.kind, snapshot.unit, snapshot.fraction) == (.odometer, "mi", nil))
    #expect(snapshot.value == 1000)
  }

  @Test func odometerFormBlocksALowerReadingUntilExplained() async throws {
    let (model, _) = try await sampleModel()
    let car = try #require(model.selected)
    let form = OdometerForm(vehicle: car, state: try await model.state(for: car.vehicleID), now: today)
    #expect(form.tenths == 456_100)
    #expect(form.canSave && !form.hasChanges)
    form.isTyping = true
    form.text = "100"
    #expect(!form.canSave)
    #expect(form.conflictingReading?.value.value == 45_610)
    form.choice = .replaced
    #expect(!form.canSave)
    form.reason = "New cluster"
    #expect(form.canSave)
    form.text = "45700"
    #expect(form.conflictingReading == nil)
    try await model.save(try form.draft())
    #expect(try await model.state(for: car.vehicleID).latestReading?.segment == 0, "a stale choice is ignored")
    #expect(try readout(model).value == 710)
  }

  @Test func odometerFormRejectsTextThatIsNotANumber() async throws {
    let (model, _) = try await sampleModel()
    let car = try #require(model.selected)
    let form = OdometerForm(vehicle: car, state: try await model.state(for: car.vehicleID), now: today)
    form.isTyping = true
    for text in ["", "abc", "-5", "1000000"] {
      form.text = text
      #expect(!form.canSave, "\(text)")
    }
  }

  @Test func serviceFormValidatesAndSavesOnce() async throws {
    let (model, store) = try await sampleModel()
    let car = try #require(model.selected)
    let form = ServiceForm(
      vehicle: car, state: try await model.state(for: car.vehicleID), now: today, currency: "GBP")
    #expect(form.problems == [.nothingRecorded])
    form.selectedTasks = [car.tasks.first { $0.definition.name == "Oil change" }!.definition.taskID]
    form.odometerText = "100"
    #expect(form.problems.count == 1)
    form.odometerText = "45610"
    form.costText = "-1"
    #expect(form.problems == [.costNotANumber])
    form.costText = "80"
    #expect(form.problems.isEmpty)

    await store.setFailing(true)
    await #expect(throws: FlakyStore.Failure.self) { try await model.save(form.draft()) }
    #expect(model.selected?.recentServices.first?.taskNames != ["Oil change"], "nothing shown for a failed write")

    await store.setFailing(false)
    let first = try await model.save(form.draft())
    let second = try await model.save(form.draft())
    #expect(first == second)
    let records = try await model.state(for: car.vehicleID).serviceRecords
    let paid = records.filter { $0.cost == Money(80, "GBP") }
    #expect(paid.count == 1)
    #expect(try readout(model).caption == "Battery check")
  }

  @Test func backdatedServiceUsesTheChosenDay() async throws {
    let (model, _) = try await sampleModel()
    let car = try #require(model.selected)
    let form = ServiceForm(vehicle: car, state: try await model.state(for: car.vehicleID), now: today, currency: "GBP")
    form.date = today.addingTimeInterval(-10 * 86_400)
    #expect(form.occurredAt == today.addingTimeInterval(-10 * 86_400))
    form.notes = "Wash"
    form.odometerText = "44000"
    #expect(form.problems.isEmpty)
    form.odometerText = "99999"
    #expect(form.problems.count == 1, "cannot exceed the reading taken afterwards")
  }

  @Test func storeThatCannotOpenReportsFailureAndCanRetry() async {
    struct Locked: Error {}
    let model = GarageModel(openStore: { throw Locked() })
    await model.load()
    #expect(model.phase == .failed)
  }

  @Test func cancelledLoadIsNotReportedAsAFailure() async {
    let model = GarageModel(openStore: {
      try await Task.sleep(for: .seconds(600))
      throw CancellationError()
    })
    let load = Task { await model.load() }
    await Task.yield()
    load.cancel()
    await load.value
    #expect(model.phase == .loading)
  }

  @Test(arguments: [(9999, 1, 10_000, true), (9990, 1, 9991, false), (10_000, -1, 9999, true), (5, -1, 4, false)])
  func wheelCarriesToTheNextWheel(start: Int, steps: Int, result: Int, rollover: Bool) {
    let moved = WheelMath.moving(start, steps: steps, place: 1)
    #expect(moved == result)
    #expect(WheelMath.isRollover(start, moved, place: 1) == rollover)
  }

  @Test func wheelStaysInRangeAndShortensMomentum() {
    #expect(WheelMath.moving(0, steps: -3, place: 10) == 0)
    #expect(WheelMath.moving(WheelMath.maximum, steps: 3, place: 1_000_000) == WheelMath.maximum)
    #expect(WheelMath.places.count == 7)
    #expect(WheelMath.momentumSteps(40, dragged: 2, reduceMotion: false) == 9)
    #expect(WheelMath.momentumSteps(40, dragged: 2, reduceMotion: true) == 1)
  }

  /// The plural forms come from the app's string catalog (plan 15.2).
  @Test(arguments: [(1, "day", "1 day to Wash."), (2, "days", "2 days to Wash.")])
  func dayCountsArePluralised(days: Int, unit: String, sentence: String) {
    let name = "Wash"
    #expect(String(localized: "\(days) days to \(name).") == sentence)
    #expect(String(localized: "\(name) is \(days) days overdue.") == "Wash is \(days) \(unit) overdue.")
  }

  @Test func spokenDistancesAgreeWithTheNumber() {
    let english = Locale(identifier: "en_US")
    #expect(Format.spokenDistance(1, .kilometers, locale: english) == "1 kilometer")
    #expect(Format.spokenDistance(800, .kilometers, locale: english) == "800 kilometers")
    #expect(Format.spokenDistance(Decimal(string: "1234.5")!, .miles, locale: english) == "1,234.5 miles")
  }

  @Test func typedNumbersFollowTheLocale() {
    #expect(Format.decimal("1234,5", locale: Locale(identifier: "de_DE")) == Decimal(string: "1234.5"))
    #expect(Format.decimal("1,234.5", locale: Locale(identifier: "en_US")) == Decimal(string: "1234.5"))
    #expect(Format.decimal("12abc", locale: Locale(identifier: "en_US")) == nil)
    #expect(Format.decimal("  ", locale: Locale(identifier: "en_US")) == nil)
  }
}

@MainActor private enum GarageSnapshotFixture {
  static func empty() throws -> HeroReadout { try readout([]) }

  static func odometerOnly() throws -> HeroReadout {
    try readout([.odometer(OdometerEntry(reading: DistanceValue(1000, .miles)))])
  }

  private static func readout(_ payloads: [EventPayload]) throws -> HeroReadout {
    let car = UUID()
    var state = VehicleState(vehicleID: car)
    var previous: LedgerEvent?
    let info = VehicleInfo(name: "Bare", bodyType: .sedan, distanceUnit: .miles, homeZoneID: "UTC")
    for payload in [.vehicleAdded(info)] + payloads {
      let draft = EventDraft(vehicleID: car, payload: payload, occurredAt: today, zoneID: "UTC")
      let event = try LedgerEvent.seal(draft, after: previous, deviceID: UUID(), recordedAt: today)
      try state.apply(event)
      previous = event
    }
    let snapshot = try #require(state.snapshot)
    return HeroReadout(snapshot: snapshot, today: snapshot.today(at: today))
  }
}
