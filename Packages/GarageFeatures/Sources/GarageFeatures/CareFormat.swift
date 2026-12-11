import Foundation
import GarageDesign
import GarageDomain
import SwiftUI

/// How a task's state is shown everywhere: always a label, an icon and a tone together.
extension TaskEvaluation {
  var statusTitle: LocalizedStringResource {
    switch status {
    case .overdue: "Overdue"
    case .due: "Due now"
    case .dueSoon: "Due soon"
    case .scheduled: "Up to date"
    case .unknown: "No starting point"
    case .deferred: "Paused"
    case .notApplicable: "Not tracked"
    }
  }

  var statusImage: String {
    switch status {
    case .overdue: "exclamationmark.triangle.fill"
    case .due: "exclamationmark.circle.fill"
    case .dueSoon: "clock.badge.exclamationmark"
    case .scheduled: "checkmark.circle"
    case .unknown: "questionmark.circle"
    case .deferred: "pause.circle"
    case .notApplicable: "minus.circle"
    }
  }

  var tone: StatusTone {
    switch status {
    case .overdue: .critical
    case .due, .dueSoon: .warning
    case .scheduled: .success
    case .unknown, .deferred, .notApplicable: .neutral
    }
  }

  /// What is left, by whichever limit comes first. Unknown stays unknown.
  var remainingText: String {
    switch binding {
    case .distance(let meters, let unit)?:
      let shown = Format.distance(meters: abs(meters), in: unit)
      return meters < 0 ? String(localized: "\(shown) past due") : String(localized: "\(shown) left")
    case .days(let days)?:
      if days == 0 { return String(localized: "Due today") }
      return days < 0 ? String(localized: "\(abs(days)) days past due") : String(localized: "\(days) days left")
    case nil:
      return switch status {
      case .notApplicable: String(localized: "Not tracked for this vehicle")
      case .deferred: String(localized: "Paused")
      default: String(localized: "Add when it was last done")
      }
    }
  }

  /// The group a task falls in on the Care tab.
  var careGroup: CareGroup {
    switch status {
    case .overdue, .due, .dueSoon: .attention
    case .scheduled: .upToDate
    case .unknown: .needsStart
    case .deferred, .notApplicable: .paused
    }
  }
}

enum CareGroup: CaseIterable, Hashable {
  case attention, upToDate, needsStart, paused

  var title: LocalizedStringResource {
    switch self {
    case .attention: "Needs attention"
    case .upToDate: "Up to date"
    case .needsStart: "Needs a starting point"
    case .paused: "Paused or not tracked"
    }
  }
}

extension TaskDefinition {
  /// "Every 10,000 km or 12 months", or nil when there is no interval.
  var intervalText: String? {
    let distance = distanceInterval.map { Format.distance(meters: $0.meters, in: $0.unit) }
    let months = monthInterval.map { String(localized: "\($0) months") }
    return switch (distance, months) {
    case (let distance?, let months?): String(localized: "Every \(distance) or \(months)")
    case (let distance?, nil): String(localized: "Every \(distance)")
    case (nil, let months?): String(localized: "Every \(months)")
    case (nil, nil): nil
    }
  }
}

/// One task in a list: state icon, name, what is left, and the state in words.
struct TaskRow: View {
  var evaluation: TaskEvaluation

  var body: some View {
    HStack(spacing: Spacing.s) {
      Image(systemName: evaluation.statusImage)
        .font(.title3)
        .foregroundStyle(evaluation.tone.color)
        .frame(width: 28)
        .accessibilityHidden(true)
      VStack(alignment: .leading, spacing: 2) {
        Text(evaluation.task.name).font(.body.weight(.medium)).foregroundStyle(.ink)
        Text(evaluation.remainingText)
          .font(.subheadline.monospacedDigit())
          .foregroundStyle(evaluation.status == .overdue ? .statusCritical : .inkSecondary)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      Text(evaluation.statusTitle)
        .font(.caption.weight(.semibold))
        .foregroundStyle(evaluation.tone.color)
        .multilineTextAlignment(.trailing)
    }
    .padding(.vertical, Spacing.xxs)
    .contentShape(.rect)
    .accessibilityElement(children: .combine)
    .accessibilityIdentifier("task.row")
  }
}

/// How much of the interval is left, as a thick bar. Full and red once overdue.
struct LifeBar: View {
  var fraction: Double?
  var overdue: Bool
  var height: CGFloat = 10

  var body: some View {
    GeometryReader { proxy in
      ZStack(alignment: .leading) {
        Capsule().fill(overdue ? Color.statusCritical : Color.hairline.opacity(0.22))
        if !overdue, let fraction {
          Capsule()
            .fill(fraction <= 0.1 ? Color.statusWarning : Color.accentFill)
            .frame(width: max(height, proxy.size.width * min(max(fraction, 0), 1)))
        }
      }
    }
    .frame(height: height)
    .accessibilityHidden(true)
  }
}
