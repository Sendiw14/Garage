import SwiftUI

#if canImport(UIKit)
  import UIKit
#endif

/// Primitive values (plan 4.2). Views never use these directly.
nonisolated public enum Primitive {
  public static let porcelain: UInt32 = 0xF7F7F3
  public static let white: UInt32 = 0xFFFFFF
  public static let carbon: UInt32 = 0x121416
  public static let titaniumText: UInt32 = 0x6B7075
  public static let titaniumLine: UInt32 = 0x777D83
  public static let signalOrange: UInt32 = 0xF45124
  public static let orangeText: UInt32 = 0xC8421D
  public static let racingGreen: UInt32 = 0x197C55
  public static let amberText: UInt32 = 0xA36210
  public static let criticalRed: UInt32 = 0xBD3039
  public static let midnight: UInt32 = 0x191C20
  public static let raised: UInt32 = 0x23272C
  public static let inkDark: UInt32 = 0xF2F3F1
  public static let secondaryDark: UInt32 = 0x9AA1A8
}

/// A semantic color with its four appearances.
nonisolated public struct ColorToken: Hashable, Sendable {
  public var light: UInt32
  public var dark: UInt32
  public var lightHighContrast: UInt32
  public var darkHighContrast: UInt32

  init(_ light: UInt32, _ dark: UInt32, highContrast: (UInt32, UInt32)? = nil) {
    self.light = light
    self.dark = dark
    lightHighContrast = highContrast?.0 ?? light
    darkHighContrast = highContrast?.1 ?? dark
  }

  public func hex(dark isDark: Bool, highContrast: Bool) -> UInt32 {
    switch (isDark, highContrast) {
    case (false, false): light
    case (true, false): dark
    case (false, true): lightHighContrast
    case (true, true): darkHighContrast
    }
  }

  public var color: Color {
    #if canImport(UIKit)
      Color(
        uiColor: UIColor { traits in
          UIColor(
            hex: hex(dark: traits.userInterfaceStyle == .dark, highContrast: traits.accessibilityContrast == .high))
        })
    #else
      Color(
        red: Double(light >> 16 & 0xFF) / 255, green: Double(light >> 8 & 0xFF) / 255, blue: Double(light & 0xFF) / 255)
    #endif
  }
}

#if canImport(UIKit)
  extension UIColor {
    nonisolated fileprivate convenience init(hex: UInt32) {
      self.init(
        red: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
  }
#endif

/// What views use. Dark status and accent values are lighter than plan 4.2 so that they also pass
/// on the Raised surface (docs/DECISIONS.md D-20).
nonisolated public enum SemanticColor: String, CaseIterable, Sendable {
  case background, surface, ink, inkSecondary, line, accentFill, onAccent, accentText
  case statusSuccess, statusWarning, statusCritical

  public var token: ColorToken {
    switch self {
    case .background: ColorToken(Primitive.porcelain, Primitive.midnight)
    case .surface: ColorToken(Primitive.white, Primitive.raised)
    case .ink: ColorToken(Primitive.carbon, Primitive.inkDark, highContrast: (Primitive.carbon, Primitive.white))
    case .inkSecondary: ColorToken(Primitive.titaniumText, Primitive.secondaryDark, highContrast: (0x515458, 0xACB2B8))
    case .line: ColorToken(Primitive.titaniumLine, Primitive.titaniumLine, highContrast: (0x505458, 0xAEB2B5))
    case .accentFill:
      ColorToken(Primitive.signalOrange, Primitive.signalOrange, highContrast: (Primitive.signalOrange, 0xF9997E))
    case .onAccent: ColorToken(Primitive.carbon, Primitive.carbon)
    case .accentText: ColorToken(Primitive.orangeText, 0xF4592E, highContrast: (0x973216, 0xF9997E))
    case .statusSuccess: ColorToken(Primitive.racingGreen, 0x469C7A, highContrast: (0x136042, 0x73C0A2))
    case .statusWarning: ColorToken(Primitive.amberText, 0xC67D22, highContrast: (0x7A490C, 0xE3A559))
    case .statusCritical: ColorToken(Primitive.criticalRed, 0xD27177, highContrast: (0x9D282F, 0xE1A1A5))
    }
  }
}

extension ShapeStyle where Self == Color {
  public static var garageBackground: Color { SemanticColor.background.token.color }
  public static var surface: Color { SemanticColor.surface.token.color }
  public static var ink: Color { SemanticColor.ink.token.color }
  public static var inkSecondary: Color { SemanticColor.inkSecondary.token.color }
  public static var hairline: Color { SemanticColor.line.token.color }
  public static var accentFill: Color { SemanticColor.accentFill.token.color }
  public static var onAccent: Color { SemanticColor.onAccent.token.color }
  public static var accentText: Color { SemanticColor.accentText.token.color }
  public static var statusSuccess: Color { SemanticColor.statusSuccess.token.color }
  public static var statusWarning: Color { SemanticColor.statusWarning.token.color }
  public static var statusCritical: Color { SemanticColor.statusCritical.token.color }
}

/// WCAG 2.x contrast ratio.
nonisolated public func contrastRatio(_ first: UInt32, _ second: UInt32) -> Double {
  func luminance(_ hex: UInt32) -> Double {
    let channels = [16, 8, 0].map { shift -> Double in
      let value = Double(hex >> UInt32(shift) & 0xFF) / 255
      return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
    }
    return 0.2126 * channels[0] + 0.7152 * channels[1] + 0.0722 * channels[2]
  }
  let (a, b) = (luminance(first), luminance(second))
  return (max(a, b) + 0.05) / (min(a, b) + 0.05)
}
