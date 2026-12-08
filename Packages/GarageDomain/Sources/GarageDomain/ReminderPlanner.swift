import Foundation

public struct ReminderCandidate: Hashable, Sendable, Identifiable {
  public var id: String
  public var vehicleID: UUID
  public var due: CalendarDay

  public init(id: String, vehicleID: UUID, due: CalendarDay) {
    self.id = id
    self.vehicleID = vehicleID
    self.due = due
  }
}

public struct ReminderPlan: Hashable, Sendable {
  public var armed: [ReminderCandidate]
  /// Beyond the window; shown to the owner as queued.
  public var queued: [ReminderCandidate]
}

public enum ReminderPlanner {
  public static let budget = 40
  public static let slotsPerVehicle = 6

  /// Each vehicle gets its nearest reminders up to the guaranteed share, then the rest of the
  /// budget is filled in due order.
  public static func plan(
    _ candidates: [ReminderCandidate], budget: Int = budget, slotsPerVehicle: Int = slotsPerVehicle
  ) -> ReminderPlan {
    let ordered = candidates.sorted { ($0.due, $0.id) < ($1.due, $1.id) }
    let perVehicle = Dictionary(grouping: ordered, by: \.vehicleID)
    let vehicles = perVehicle.keys.sorted { $0.uuidString < $1.uuidString }
    var armed: Set<String> = []
    // Round-robin, so the guarantee degrades evenly if vehicles outnumber the budget.
    for rank in 0..<slotsPerVehicle {
      let turn = vehicles.compactMap { perVehicle[$0].flatMap { $0.indices.contains(rank) ? $0[rank] : nil } }
        .sorted { ($0.due, $0.id) < ($1.due, $1.id) }
      for candidate in turn where armed.count < budget { armed.insert(candidate.id) }
    }
    for candidate in ordered where armed.count < budget { armed.insert(candidate.id) }
    return ReminderPlan(
      armed: ordered.filter { armed.contains($0.id) }, queued: ordered.filter { !armed.contains($0.id) })
  }

  /// Requests to add and stale ones to remove so the system matches the plan.
  /// Additions are ordered farthest-due first: past 64 pending requests the system keeps the most
  /// recently added (M00 spike), so the soonest reminders must go in last.
  public static func reconcile(
    _ plan: ReminderPlan, pending: Set<String>
  ) -> (add: [ReminderCandidate], remove: Set<String>) {
    let wanted = Set(plan.armed.map(\.id))
    return (plan.armed.reversed().filter { !pending.contains($0.id) }, pending.subtracting(wanted))
  }
}
