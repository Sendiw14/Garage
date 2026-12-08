import Foundation
import GarageDomain

/// What the hero numeral shows (plan 3.4, 5.4, 10.2). Always a real value or an honest unknown.
public struct HeroReadout: Hashable, Sendable {
  public enum Kind: Hashable, Sendable {
    case dueIn, overdue, odometer, unknown
  }

  public var kind: Kind
  public var value: Decimal?
  public var unit: String
  public var caption: String
  /// Remaining fraction for the gauge; nil when there is no gauge.
  public var fraction: Double?
  /// The VoiceOver sentence.
  public var spoken: String
  public var taskID: UUID?

  public var numeral: String { value.map { Format.number($0) } ?? "—" }

  public init(snapshot: GarageSnapshot, today: CalendarDay) {
    let preferred = snapshot.info.distanceUnit
    guard let hero = MaintenanceEngine.hero(snapshot.evaluations(today: today)), let binding = hero.binding else {
      if let reading = snapshot.latestReading {
        let shown = DistanceValue.display(meters: reading.value.meters, in: preferred)
        kind = .odometer
        value = shown
        unit = preferred.symbol
        caption = String(localized: "on the odometer")
        spoken = String(localized: "Odometer \(Format.spokenDistance(shown, preferred)).")
      } else {
        kind = .unknown
        value = nil
        unit = ""
        caption = String(localized: "No odometer reading yet")
        spoken = caption
      }
      fraction = nil
      taskID = nil
      return
    }

    let name = hero.task.name
    taskID = hero.id
    fraction = hero.fraction
    switch binding {
    case .distance(let meters, let taskUnit):
      let shown = DistanceValue.display(meters: abs(meters), in: taskUnit)
      kind = meters < 0 ? .overdue : .dueIn
      value = shown
      unit = meters < 0 ? String(localized: "hero.unit.distanceOverdue \(taskUnit.symbol)") : taskUnit.symbol
      spoken =
        meters < 0
        ? String(localized: "\(name) is \(Format.spokenDistance(shown, taskUnit)) overdue.")
        : String(localized: "\(Format.spokenDistance(shown, taskUnit)) to \(name).")
    case .days(let days):
      kind = days < 0 ? .overdue : .dueIn
      value = Decimal(abs(days))
      // The unit labels do not show the number, so the catalog cannot pluralise them: two keys each.
      let one = abs(days) == 1
      unit =
        days < 0
        ? one ? String(localized: "hero.unit.dayOverdue") : String(localized: "hero.unit.daysOverdue")
        : one ? String(localized: "hero.unit.day") : String(localized: "hero.unit.days")
      spoken =
        days < 0
        ? String(localized: "\(name) is \(abs(days)) days overdue.")
        : days == 0 ? String(localized: "\(name) is due today.") : String(localized: "\(days) days to \(name).")
    }
    caption = name
  }
}
