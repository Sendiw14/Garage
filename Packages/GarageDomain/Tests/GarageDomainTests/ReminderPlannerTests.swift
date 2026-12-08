import Foundation
import GarageDomain
import Testing

private func candidates(_ vehicle: UUID, _ count: Int, from start: Int) -> [ReminderCandidate] {
  (0..<count).map {
    ReminderCandidate(id: "\(vehicle)-\($0)", vehicleID: vehicle, due: day(2026, 1, 1).adding(days: start + $0))
  }
}

@Suite struct Reminders {
  @Test func staysWithinBudgetAndGuaranteesEveryVehicleSix() {
    let busy = UUID()
    let quiet = UUID()
    let plan = ReminderPlanner.plan(candidates(busy, 100, from: 0) + candidates(quiet, 10, from: 500))
    #expect(plan.armed.count == 40)
    #expect(plan.armed.count { $0.vehicleID == quiet } == 6)
    #expect(plan.queued.count == 70)
  }

  @Test func moreVehiclesThanSlotsShareEvenly() {
    let vehicles = (0..<10).map { _ in UUID() }
    let plan = ReminderPlanner.plan(vehicles.flatMap { candidates($0, 6, from: 0) })
    #expect(plan.armed.count == 40)
    for vehicle in vehicles { #expect(plan.armed.count { $0.vehicleID == vehicle } == 4) }
  }

  @Test func reconcileAddsMissingAndRemovesStale() {
    let plan = ReminderPlanner.plan(candidates(UUID(), 2, from: 0))
    let changes = ReminderPlanner.reconcile(plan, pending: [plan.armed[0].id, "deleted-task"])
    #expect(changes.add == [plan.armed[1]])
    #expect(changes.remove == ["deleted-task"])
  }

  @Test func soonestReminderIsAddedLast() {
    let plan = ReminderPlanner.plan(candidates(UUID(), 5, from: 0))
    #expect(ReminderPlanner.reconcile(plan, pending: []).add == plan.armed.reversed())
  }
}
