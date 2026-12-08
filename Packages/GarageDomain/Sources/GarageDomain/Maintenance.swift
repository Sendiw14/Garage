import Foundation

public enum TaskStatus: String, Codable, Sendable {
  case unknown, scheduled, dueSoon, due, overdue, deferred, notApplicable
}

public struct DeferralLimit: Codable, Hashable, Sendable {
  public var day: CalendarDay?
  public var odometer: DistanceValue?

  public init(day: CalendarDay? = nil, odometer: DistanceValue? = nil) {
    self.day = day
    self.odometer = odometer
  }
}

/// A task with its effective baseline resolved from history.
public struct TaskSnapshot: Codable, Hashable, Sendable {
  public var definition: TaskDefinition
  public var baselineDay: CalendarDay?
  public var baselineContinuousMeters: Int?
  public var deferral: DeferralLimit?
  public var isNotApplicable: Bool

  public init(
    definition: TaskDefinition, baselineDay: CalendarDay? = nil, baselineContinuousMeters: Int? = nil,
    deferral: DeferralLimit? = nil, isNotApplicable: Bool = false
  ) {
    self.definition = definition
    self.baselineDay = baselineDay
    self.baselineContinuousMeters = baselineContinuousMeters
    self.deferral = deferral
    self.isNotApplicable = isNotApplicable
  }
}

public struct TaskEvaluation: Hashable, Sendable, Identifiable {
  public struct Limit: Hashable, Sendable {
    /// Meters for a distance limit, days for a time limit. Negative once passed.
    public var remaining: Int
    /// Remaining divided by interval.
    public var fraction: Double
    var lead: Int
  }

  public enum Binding: Hashable, Sendable {
    case distance(meters: Int, unit: DistanceUnit)
    case days(Int)
  }

  public var task: TaskDefinition
  public var status: TaskStatus
  /// What the status would be if the task were not deferred.
  public var underlyingStatus: TaskStatus
  public var distance: Limit?
  public var time: Limit?
  public var dueDay: CalendarDay?

  public var id: UUID { task.taskID }

  /// The limit with the smaller remaining fraction; distance wins an exact tie.
  public var binding: Binding? {
    let byDistance = distance.map { Binding.distance(meters: $0.remaining, unit: task.distanceInterval!.unit) }
    let byTime = time.map { Binding.days($0.remaining) }
    guard let distance, let time else { return byDistance ?? byTime }
    return distance.fraction <= time.fraction ? byDistance : byTime
  }

  public var fraction: Double? { [distance?.fraction, time?.fraction].compactMap(\.self).min() }

  public var isEligibleForHero: Bool {
    status != .unknown && status != .deferred && status != .notApplicable
  }
}

public enum MaintenanceEngine {
  public static let defaultDayLead = 30

  public static func evaluate(_ task: TaskSnapshot, currentContinuousMeters: Int?, today: CalendarDay) -> TaskEvaluation {
    let definition = task.definition

    var distance: TaskEvaluation.Limit?
    if let interval = definition.distanceInterval?.meters, interval > 0,
      let baseline = task.baselineContinuousMeters, let current = currentContinuousMeters
    {
      let remaining = baseline + interval - current
      distance = .init(
        remaining: remaining, fraction: Double(remaining) / Double(interval),
        lead: definition.distanceLead?.meters ?? interval / 10)
    }

    var time: TaskEvaluation.Limit?
    var dueDay: CalendarDay?
    if let months = definition.monthInterval, months > 0, let baseline = task.baselineDay {
      let due = baseline.adding(months: months)
      let remaining = today.days(until: due)
      dueDay = due
      time = .init(
        remaining: remaining, fraction: Double(remaining) / Double(max(1, baseline.days(until: due))),
        lead: definition.dayLead ?? defaultDayLead)
    }

    let limits = [distance, time].compactMap(\.self)
    let underlying: TaskStatus =
      if limits.isEmpty {
        .unknown
      } else if limits.contains(where: { $0.remaining < 0 }) {
        .overdue
      } else if limits.contains(where: { $0.remaining == 0 }) {
        .due
      } else if limits.contains(where: { $0.remaining <= $0.lead }) {
        .dueSoon
      } else {
        .scheduled
      }

    var status = underlying
    if task.isNotApplicable {
      status = .notApplicable
    } else if let deferral = task.deferral, !isExpired(deferral, current: currentContinuousMeters, today: today) {
      status = .deferred
    }

    return TaskEvaluation(
      task: definition, status: status, underlyingStatus: underlying,
      distance: distance, time: time, dueDay: dueDay)
  }

  private static func isExpired(_ deferral: DeferralLimit, current: Int?, today: CalendarDay) -> Bool {
    if let day = deferral.day, today > day { return true }
    if let target = deferral.odometer?.meters, let current, current >= target { return true }
    return false
  }

  /// Smallest remaining fraction first (so overdue items lead, most overdue first), then name,
  /// then identifier, then everything that cannot be ranked.
  public static func ranked(_ evaluations: [TaskEvaluation]) -> [TaskEvaluation] {
    evaluations.sorted { lhs, rhs in
      let left = (lhs.isEligibleForHero ? 0 : 1, lhs.fraction ?? .infinity, lhs.task.name, lhs.id.uuidString)
      let right = (rhs.isEligibleForHero ? 0 : 1, rhs.fraction ?? .infinity, rhs.task.name, rhs.id.uuidString)
      return left < right
    }
  }

  public static func hero(_ evaluations: [TaskEvaluation]) -> TaskEvaluation? {
    ranked(evaluations).first { $0.isEligibleForHero }
  }
}
