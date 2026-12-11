import GarageDesign
import GarageDomain
import GarageGraphics
import GarageMotion
import SwiftUI

/// Counts of what needs attention, as labeled chips.
struct StatusChips: View {
  var evaluations: [TaskEvaluation]

  var body: some View {
    let overdue = evaluations.count { $0.status == .overdue }
    let soon = evaluations.count { $0.status == .dueSoon || $0.status == .due }
    ViewThatFits(in: .horizontal) {
      HStack(spacing: Spacing.xs) { chips(overdue: overdue, soon: soon) }
      VStack(alignment: .leading, spacing: Spacing.xs) { chips(overdue: overdue, soon: soon) }
    }
  }

  @ViewBuilder
  private func chips(overdue: Int, soon: Int) -> some View {
    if overdue > 0 {
      StatusChip("\(overdue) overdue", systemImage: "exclamationmark.triangle.fill", tone: .critical)
    }
    if soon > 0 {
      StatusChip("\(soon) due soon", systemImage: "clock.badge.exclamationmark", tone: .warning)
    }
    if overdue == 0 && soon == 0 {
      StatusChip("Nothing due soon", systemImage: "checkmark.circle", tone: .success)
    }
  }
}

enum Markers {
  /// The worst state among the tasks of each component; no usable task means unknown.
  static func states(for evaluations: [TaskEvaluation]) -> [MaintenanceArea: MarkerState] {
    var result: [MaintenanceArea: MarkerState] = [:]
    for evaluation in evaluations where evaluation.task.area != .other {
      let state: MarkerState =
        switch evaluation.status {
        case .overdue: .overdue
        case .due, .dueSoon: .dueSoon
        case .scheduled: .good
        case .unknown, .deferred, .notApplicable: .unknown
        }
      let area = evaluation.task.area
      if rank(state) > rank(result[area] ?? .unknown) { result[area] = state }
    }
    return result
  }

  private static func rank(_ state: MarkerState) -> Int {
    switch state {
    case .unknown: 0
    case .good: 1
    case .dueSoon: 2
    case .overdue: 3
    }
  }

  static func spoken(for evaluations: [TaskEvaluation]) -> Text {
    let states = states(for: evaluations)
    let parts = MaintenanceArea.allCases.filter { $0 != .other }.map { area in
      let title = String(localized: area.title)
      return switch states[area] ?? .unknown {
      case .overdue: String(localized: "\(title) overdue")
      case .dueSoon: String(localized: "\(title) due soon")
      case .good: String(localized: "\(title) up to date")
      case .unknown: String(localized: "\(title) unknown")
      }
    }
    return Text(parts.formatted(.list(type: .and)))
  }
}

extension BodyType {
  /// The title with only its first letter raised, so "SUV" stays "SUV" at the start of a line.
  var leadingTitle: String { title.prefix(1).uppercased() + title.dropFirst() }

  var title: String {
    switch self {
    case .sedan: String(localized: "sedan")
    case .hatchback: String(localized: "hatchback")
    case .suv: String(localized: "SUV", comment: "Body type: sport utility vehicle.")
    case .wagon: String(localized: "wagon", comment: "Body type: estate car with a long roof.")
    case .coupe: String(localized: "coupe", comment: "Body type: two-door car.")
    case .pickup: String(localized: "pickup", comment: "Body type: pickup truck with an open load bed.")
    case .van: String(localized: "van", comment: "Body type: van or people carrier.")
    }
  }
}
