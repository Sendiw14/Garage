import GarageDesign
import GarageDomain
import SwiftUI

/// The mark a saved service carries: date and odometer. It exists only for stored records.
struct StampMark: View {
  var day: CalendarDay
  var odometer: DistanceValue?
  var large = false

  var body: some View {
    VStack(spacing: 2) {
      if large {
        Text("SERVICED").font(.footnote.weight(.bold)).kerning(2)
      }
      Text(Format.day(day)).font((large ? Font.headline : .caption).monospacedDigit())
      if let odometer {
        Text(Format.distance(odometer)).font((large ? Font.subheadline : .caption).monospacedDigit())
      }
    }
    .fontWeight(.semibold)
    .foregroundStyle(.accentText)
    .padding(.horizontal, large ? Spacing.m : Spacing.xs)
    .padding(.vertical, large ? Spacing.s : Spacing.xxs)
    .overlay {
      RoundedRectangle(cornerRadius: Radius.small).strokeBorder(.accentText, lineWidth: large ? 3 : 1.5)
    }
    .rotationEffect(.degrees(large ? -5 : -3))
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(
      odometer.map { Text("Stamped \(Format.day(day)) at \(Format.distance($0))") }
        ?? Text("Stamped \(Format.day(day))"))
  }
}

extension ServiceRecord {
  var title: String {
    taskNames.isEmpty ? String(localized: "Service") : taskNames.formatted(.list(type: .and))
  }
}

struct RecordRow: View {
  var record: ServiceRecord
  @Environment(\.dynamicTypeSize) private var typeSize

  private var dayAndCost: String {
    let day = Format.day(record.day)
    guard let cost = record.cost else { return day }
    return String(localized: "\(day) · \(Format.money(cost))")
  }

  var body: some View {
    let layout =
      typeSize.isAccessibilitySize
      ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.xs))
      : AnyLayout(HStackLayout(alignment: .center, spacing: Spacing.s))
    layout {
      VStack(alignment: .leading, spacing: 2) {
        Text(record.title).font(.body.weight(.medium)).foregroundStyle(.ink)
        Text(dayAndCost)
          .font(.footnote.monospacedDigit())
          .foregroundStyle(.inkSecondary)
        if !record.notes.isEmpty {
          Text(record.notes).font(.footnote).foregroundStyle(.inkSecondary).lineLimit(2)
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      StampMark(day: record.day, odometer: record.odometer)
    }
    .padding(.vertical, Spacing.s)
    .accessibilityElement(children: .combine)
    .accessibilityIdentifier("record.row")
  }
}
