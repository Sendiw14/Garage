import Foundation
import GarageDomain
import Testing

private func task(
  _ name: String, every kilometers: Int? = nil, months: Int? = nil, from baselineKM: Int? = nil,
  since baselineDay: CalendarDay? = nil, deferred: Bool = false, notApplicable: Bool = false
) -> TaskSnapshot {
  TaskSnapshot(
    definition: TaskDefinition(name: name, distanceInterval: kilometers.map(km), monthInterval: months),
    baselineDay: baselineDay, baselineContinuousMeters: baselineKM.map { $0 * 1000 },
    deferral: deferred ? DeferralLimit(day: day(2027, 1, 1)) : nil, isNotApplicable: notApplicable)
}

/// Odometer 20,000 km, today 1 June 2026.
private struct Fixture: CustomTestStringConvertible {
  var testDescription: String
  var tasks: [TaskSnapshot]
  var hero: String?
  var status: TaskStatus?
  var binding: TaskEvaluation.Binding?
}

private let june = day(2026, 6, 1)
private func kmLeft(_ value: Int) -> TaskEvaluation.Binding { .distance(meters: value * 1000, unit: .kilometers) }

private let fixtures: [Fixture] = [
  Fixture(
    testDescription: "single distance limit",
    tasks: [task("Oil", every: 10_000, from: 15_000)], hero: "Oil", status: .scheduled, binding: kmLeft(5000)),
  Fixture(
    testDescription: "single time limit",
    tasks: [task("Inspection", months: 12, since: day(2025, 7, 1))], hero: "Inspection", status: .dueSoon,
    binding: .days(30)),
  Fixture(
    testDescription: "dual limits, distance binds",
    tasks: [task("Oil", every: 10_000, months: 12, from: 10_500, since: day(2026, 5, 1))], hero: "Oil",
    status: .dueSoon, binding: kmLeft(500)),
  Fixture(
    testDescription: "dual limits, time binds",
    tasks: [task("Oil", every: 10_000, months: 12, from: 19_000, since: day(2025, 6, 11))], hero: "Oil",
    status: .dueSoon, binding: .days(10)),
  Fixture(
    testDescription: "most overdue comes first",
    tasks: [task("Brakes", every: 10_000, from: 9000), task("Oil", every: 10_000, from: 5000)], hero: "Oil",
    status: .overdue, binding: kmLeft(-5000)),
  Fixture(
    testDescription: "overdue beats nearly due",
    tasks: [task("Air", every: 10_000, from: 10_001), task("Oil", every: 10_000, from: 9999)], hero: "Oil",
    status: .overdue, binding: kmLeft(-1)),
  Fixture(
    testDescription: "exactly zero remaining is due",
    tasks: [task("Oil", every: 10_000, from: 10_000)], hero: "Oil", status: .due, binding: kmLeft(0)),
  Fixture(
    testDescription: "tie breaks by name",
    tasks: [task("Wipers", every: 10_000, from: 15_000), task("Coolant", every: 10_000, from: 15_000)],
    hero: "Coolant", status: .scheduled, binding: kmLeft(5000)),
  Fixture(
    testDescription: "deferred is skipped",
    tasks: [task("Oil", every: 10_000, from: 5000, deferred: true), task("Tires", every: 10_000, from: 15_000)],
    hero: "Tires", status: .scheduled, binding: kmLeft(5000)),
  Fixture(
    testDescription: "not applicable is skipped",
    tasks: [
      task("Timing belt", every: 10_000, from: 5000, notApplicable: true), task("Tires", every: 10_000, from: 12_000),
    ], hero: "Tires", status: .scheduled, binding: kmLeft(2000)),
  Fixture(
    testDescription: "unknown is skipped",
    tasks: [task("Brake fluid", months: 24), task("Tires", every: 10_000, from: 12_000)], hero: "Tires",
    status: .scheduled, binding: kmLeft(2000)),
  Fixture(
    testDescription: "no eligible task",
    tasks: [task("Brake fluid", months: 24), task("Oil", every: 10_000)], hero: nil),
]

@Suite struct Maintenance {
  @Test(arguments: fixtures) fileprivate func earliestDue(fixture: Fixture) {
    let hero = MaintenanceEngine.hero(
      fixture.tasks.map { MaintenanceEngine.evaluate($0, currentContinuousMeters: 20_000_000, today: june) })
    #expect(hero?.task.name == fixture.hero)
    #expect(hero?.status == fixture.status)
    #expect(hero?.binding == fixture.binding)
  }

  @Test func dueDateIsValidThroughItsWholeDay() {
    let inspection = task("Inspection", months: 12, since: day(2025, 6, 1))
    #expect(MaintenanceEngine.evaluate(inspection, currentContinuousMeters: nil, today: june).status == .due)
    #expect(
      MaintenanceEngine.evaluate(inspection, currentContinuousMeters: nil, today: day(2026, 6, 2)).status == .overdue)
  }

  @Test func deferredTaskKeepsItsUnderlyingStatusAndExpires() {
    let snapshot = task("Oil", every: 10_000, from: 5000, deferred: true)
    let held = MaintenanceEngine.evaluate(snapshot, currentContinuousMeters: 20_000_000, today: june)
    #expect(held.status == .deferred)
    #expect(held.underlyingStatus == .overdue)
    let later = MaintenanceEngine.evaluate(snapshot, currentContinuousMeters: 20_000_000, today: day(2027, 1, 2))
    #expect(later.status == .overdue)
  }

  @Test func completionSetsTheNextBaselineAndEditingItRecalculates() throws {
    var garage = try Garage()
    let oil = TaskDefinition(
      name: "Oil", distanceInterval: km(10_000), monthInterval: 12,
      baseline: TaskBaseline(day: day(2025, 1, 1), odometer: km(0)))
    try garage.record(.taskDefined(oil), at: date(2025, 1, 1))
    let service = ServiceEntry(completedTaskIDs: [oil.taskID], odometer: km(12_000))
    let first = try garage.record(.service(service), at: date(2026, 2, 10))
    var snapshot = try #require(garage.state.taskSnapshots.first)
    #expect(snapshot.baselineDay == day(2026, 2, 10))
    #expect(snapshot.baselineContinuousMeters == 12_000_000)

    var preview = garage
    try preview.record(
      .service(ServiceEntry(completedTaskIDs: [oil.taskID], odometer: km(11_000))), at: date(2026, 2, 1),
      supersedes: first.id)
    #expect(preview.state.taskSnapshots.first?.baselineContinuousMeters == 11_000_000)
    #expect(garage.state.taskSnapshots.first?.baselineContinuousMeters == 12_000_000, "preview changed nothing")

    try garage.record(.tombstone(Tombstone(reason: "Entered twice")), at: date(2026, 3, 1), supersedes: first.id)
    snapshot = try #require(garage.state.taskSnapshots.first)
    #expect(snapshot.baselineDay == day(2025, 1, 1))
    #expect(garage.state.serviceRecords.isEmpty)
    #expect(garage.events.count == 4, "nothing is ever removed from the ledger")
  }

  @Test func completionEndsADeferral() throws {
    var garage = try Garage()
    let oil = TaskDefinition(name: "Oil", distanceInterval: km(10_000))
    try garage.record(.taskDefined(oil), at: date(2025, 1, 1))
    try garage.record(
      .taskStatus(TaskStatusChange(taskID: oil.taskID, change: .deferred(until: day(2027, 1, 1), odometer: nil))),
      at: date(2026, 1, 1))
    #expect(garage.state.taskSnapshots.first?.deferral != nil)
    try garage.record(.service(ServiceEntry(completedTaskIDs: [oil.taskID], odometer: km(100))), at: date(2026, 2, 1))
    #expect(garage.state.taskSnapshots.first?.deferral == nil)
  }
}
