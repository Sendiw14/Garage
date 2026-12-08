import Foundation
import GarageDomain
import Testing

@Suite struct UnitsAndDates {
  @Test func mileIsExactly1609344Millimeters() {
    #expect(DistanceValue(1000, .miles).meters == 1_609_344)
  }

  @Test(arguments: ["0", "0.1", "12.5", "99999.9", "123456.7", "999999.9"], DistanceUnit.allCases)
  func tenthsSurviveARoundTripThroughMeters(value: String, unit: DistanceUnit) {
    let entered = DistanceValue(Decimal(string: value)!, unit)
    #expect(DistanceValue.display(meters: entered.meters, in: unit, fractionDigits: 1) == entered.value)
  }

  @Test func enteredDecimalSurvivesEncoding() throws {
    let entered = DistanceValue(Decimal(string: "123456.7")!, .miles)
    let data = try JSONEncoder().encode(entered)
    #expect(try JSONDecoder().decode(DistanceValue.self, from: data) == entered)
  }

  @Test func roundingIsHalfUp() {
    #expect(Decimal(string: "2.5")!.roundedHalfUp(0) == 3)
    #expect(Decimal(string: "1.005")!.roundedHalfUp(2) == Decimal(string: "1.01")!)
  }

  @Test func moneyIsDecimalAndTotalsStayPerCurrency() {
    let totals = Money.totalsByCurrency([
      Money(Decimal(string: "0.10")!, "GBP"), Money(Decimal(string: "0.20")!, "GBP"), Money(5, "EUR"),
    ])
    #expect(totals == ["GBP": Decimal(string: "0.30")!, "EUR": 5])
  }

  @Test func monthEndClampsAndLeapDayWorks() {
    #expect(day(2026, 1, 31).adding(months: 1) == day(2026, 2, 28))
    #expect(day(2028, 1, 31).adding(months: 1) == day(2028, 2, 29))
    #expect(day(2028, 2, 29).adding(months: 12) == day(2029, 2, 28))
  }

  @Test func daylightSavingCannotMoveADueDate() {
    // Clocks go forward in London on 29 March 2026.
    #expect(day(2026, 3, 28).adding(days: 1) == day(2026, 3, 29))
    #expect(day(2026, 3, 28).days(until: day(2026, 3, 30)) == 2)
    #expect(CalendarDay(date(2026, 3, 29, 23), in: london) == day(2026, 3, 29))
  }

  @Test func theSameInstantIsADifferentDayInAnotherZone() {
    let instant = date(2026, 6, 1, 23)
    #expect(CalendarDay(instant, in: london) == day(2026, 6, 1))
    #expect(CalendarDay(instant, in: TimeZone(identifier: "Asia/Colombo")!) == day(2026, 6, 2))
  }
}
