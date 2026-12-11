import SwiftUI

/// Type roles (plan 4.3). Everything scales with Dynamic Type.
public struct HeroNumeralStyle: ViewModifier {
  @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 76

  public func body(content: Content) -> some View {
    content
      .font(.system(size: size, weight: .semibold).width(.expanded).monospacedDigit())
      .foregroundStyle(.ink)
      .lineLimit(1)
      .minimumScaleFactor(0.4)
  }
}

/// The poster headline on the main garage: one very large number, read from across a room (design v2).
public struct PosterNumeralStyle: ViewModifier {
  @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 112

  public func body(content: Content) -> some View {
    content
      .font(.system(size: size, weight: .bold).width(.expanded).monospacedDigit())
      .foregroundStyle(.ink)
      .lineLimit(1)
      .minimumScaleFactor(0.35)
      .kerning(-2)
  }
}

/// Small spaced capitals that label a section or a number.
public struct EyebrowStyle: ViewModifier {
  public func body(content: Content) -> some View {
    content
      .font(.caption.weight(.bold).width(.expanded))
      .textCase(.uppercase)
      .kerning(1.2)
  }
}

extension View {
  public func heroNumeralStyle() -> some View { modifier(HeroNumeralStyle()) }

  public func posterNumeralStyle() -> some View { modifier(PosterNumeralStyle()) }

  public func eyebrowStyle() -> some View { modifier(EyebrowStyle()) }

  /// Instrument readouts: fixed digit width so values do not jitter.
  public func readoutStyle() -> some View { font(.body.weight(.medium).monospacedDigit()) }
}
