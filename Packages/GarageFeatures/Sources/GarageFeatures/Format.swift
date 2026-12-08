import Foundation
import GarageDomain

/// Display formatting follows the system locale; rounding happens only here.
public enum Format {
  public static func number(_ value: Decimal, fractionDigits: Int = 0) -> String {
    value.formatted(.number.precision(.fractionLength(0...fractionDigits)))
  }

  public static func distance(meters: Int, in unit: DistanceUnit) -> String {
    "\(number(DistanceValue.display(meters: meters, in: unit))) \(unit.symbol)"
  }

  /// A reading as the owner entered it.
  public static func distance(_ value: DistanceValue) -> String {
    "\(number(value.value, fractionDigits: 1)) \(value.unit.symbol)"
  }

  public static func spoken(_ unit: DistanceUnit) -> String {
    switch unit {
    case .kilometers: String(localized: "kilometers")
    case .miles: String(localized: "miles")
    }
  }

  public static func day(_ day: CalendarDay) -> String {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = .gmt
    let date = calendar.date(from: DateComponents(year: day.year, month: day.month, day: day.day, hour: 12))!
    var style = Date.FormatStyle.dateTime.day().month(.abbreviated).year()
    style.timeZone = .gmt
    return date.formatted(style)
  }

  public static func money(_ money: Money) -> String {
    money.amount.formatted(.currency(code: money.currency))
  }

  /// Parses what the owner typed, with the locale's separators. Nil for anything that is not a number.
  public static func decimal(_ text: String, locale: Locale = .current) -> Decimal? {
    // The whole text must match: `Decimal(_:format:)` accepts "12abc" as 12.
    text.trimmingCharacters(in: .whitespaces).wholeMatch(of: .localizedDecimal(locale: locale))?.output
  }
}
