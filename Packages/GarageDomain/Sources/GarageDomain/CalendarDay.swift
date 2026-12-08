import Foundation

/// A date without a time. Arithmetic runs on a UTC Gregorian calendar, so daylight-saving
/// changes cannot move a due date.
public struct CalendarDay: Codable, Hashable, Comparable, Sendable, CustomStringConvertible {
  public var year: Int
  public var month: Int
  public var day: Int

  public init(year: Int, month: Int, day: Int) {
    self.year = year
    self.month = month
    self.day = day
  }

  /// The local day on which `date` falls in `zone`.
  public init(_ date: Date, in zone: TimeZone) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = zone
    let parts = calendar.dateComponents([.year, .month, .day], from: date)
    self.init(year: parts.year!, month: parts.month!, day: parts.day!)
  }

  private static let utc: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = .gmt
    return calendar
  }()

  private var noonUTC: Date {
    Self.utc.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
  }

  /// Month-end dates clamp: 31 January plus one month is the last day of February.
  public func adding(months: Int) -> CalendarDay {
    CalendarDay(Self.utc.date(byAdding: .month, value: months, to: noonUTC)!, in: .gmt)
  }

  public func adding(days: Int) -> CalendarDay {
    CalendarDay(Self.utc.date(byAdding: .day, value: days, to: noonUTC)!, in: .gmt)
  }

  public func days(until other: CalendarDay) -> Int {
    Self.utc.dateComponents([.day], from: noonUTC, to: other.noonUTC).day!
  }

  public static func < (lhs: CalendarDay, rhs: CalendarDay) -> Bool {
    (lhs.year, lhs.month, lhs.day) < (rhs.year, rhs.month, rhs.day)
  }

  public var description: String { String(format: "%04d-%02d-%02d", year, month, day) }
}
