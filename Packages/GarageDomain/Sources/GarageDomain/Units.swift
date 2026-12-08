import Foundation

public enum DistanceUnit: String, Codable, Sendable, CaseIterable {
  case kilometers, miles

  public var metersPerUnit: Decimal {
    switch self {
    case .kilometers: 1000
    case .miles: Decimal(string: "1609.344")!  // exact by definition
    }
  }

  public var symbol: String {
    switch self {
    case .kilometers: "km"
    case .miles: "mi"
    }
  }
}

/// A distance exactly as the owner entered it. Storage never converts it; `meters` is the
/// canonical value used for arithmetic.
public struct DistanceValue: Codable, Hashable, Sendable {
  public var value: Decimal
  public var unit: DistanceUnit

  public init(_ value: Decimal, _ unit: DistanceUnit) {
    self.value = value
    self.unit = unit
  }

  public var meters: Int { (value * unit.metersPerUnit).roundedHalfUp(0).intValue }

  /// Display conversion. Rounding happens here and nowhere else.
  public static func display(meters: Int, in unit: DistanceUnit, fractionDigits: Int = 0) -> Decimal {
    (Decimal(meters) / unit.metersPerUnit).roundedHalfUp(fractionDigits)
  }
}

public enum VolumeUnit: String, Codable, Sendable, CaseIterable {
  case liters, usGallons, ukGallons

  public var litersPerUnit: Decimal {
    switch self {
    case .liters: 1
    case .usGallons: Decimal(string: "3.785411784")!
    case .ukGallons: Decimal(string: "4.54609")!
    }
  }
}

public struct Money: Codable, Hashable, Sendable {
  public var amount: Decimal
  /// ISO 4217 code.
  public var currency: String

  public init(_ amount: Decimal, _ currency: String) {
    self.amount = amount
    self.currency = currency
  }

  /// Totals are never combined across currencies.
  public static func totalsByCurrency(_ amounts: some Sequence<Money>) -> [String: Decimal] {
    amounts.reduce(into: [:]) { $0[$1.currency, default: 0] += $1.amount }
  }
}

extension Decimal {
  /// Half rounds away from zero.
  public func roundedHalfUp(_ fractionDigits: Int) -> Decimal {
    var input = self
    var output = Decimal()
    NSDecimalRound(&output, &input, fractionDigits, .plain)
    return output
  }

  public var intValue: Int { NSDecimalNumber(decimal: self).intValue }
  public var doubleValue: Double { NSDecimalNumber(decimal: self).doubleValue }
}
