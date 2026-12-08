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

extension View {
  public func heroNumeralStyle() -> some View { modifier(HeroNumeralStyle()) }

  /// Instrument readouts: fixed digit width so values do not jitter.
  public func readoutStyle() -> some View { font(.body.weight(.medium).monospacedDigit()) }
}
