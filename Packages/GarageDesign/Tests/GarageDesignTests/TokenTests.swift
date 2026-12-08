import GarageDesign
import Testing

nonisolated private let textColors: [SemanticColor] = [
  .ink, .inkSecondary, .accentText, .statusSuccess, .statusWarning, .statusCritical,
]

@Suite struct Tokens {
  @Test(arguments: textColors, [false, true])
  func everyTextColorPassesOnBothSurfaces(color: SemanticColor, dark: Bool) {
    for surface in [SemanticColor.background, .surface] {
      let standard = contrastRatio(
        color.token.hex(dark: dark, highContrast: false), surface.token.hex(dark: dark, highContrast: false))
      #expect(standard >= 4.5, "\(color) on \(surface) dark=\(dark): \(standard)")
      let increased = contrastRatio(
        color.token.hex(dark: dark, highContrast: true), surface.token.hex(dark: dark, highContrast: true))
      #expect(increased >= 7, "high contrast \(color) on \(surface) dark=\(dark): \(increased)")
    }
  }

  @Test(arguments: [false, true], [false, true])
  func linesAndAccentFillPass(dark: Bool, highContrast: Bool) {
    func hex(_ color: SemanticColor) -> UInt32 { color.token.hex(dark: dark, highContrast: highContrast) }
    #expect(contrastRatio(hex(.line), hex(.background)) >= 3)
    #expect(contrastRatio(hex(.line), hex(.surface)) >= 3)
    #expect(contrastRatio(hex(.onAccent), hex(.accentFill)) >= 4.5)
  }

  @Test func publishedPlanRatiosAreReproduced() {
    #expect(abs(contrastRatio(Primitive.carbon, Primitive.porcelain) - 17.19) < 0.01)
    #expect(abs(contrastRatio(Primitive.inkDark, Primitive.raised) - 13.49) < 0.01)
    #expect(abs(contrastRatio(Primitive.white, Primitive.signalOrange) - 3.47) < 0.01, "why labels on orange are Carbon")
  }

  /// Records every value, so an accidental change fails (plan 11.6).
  @Test func colorSnapshot() {
    let lines = SemanticColor.allCases.map { color in
      let t = color.token
      let values = [t.light, t.dark, t.lightHighContrast, t.darkHighContrast]
        .map { String($0, radix: 16, uppercase: true) }
      return "\(color.rawValue) \(values.joined(separator: " "))"
    }
    #expect(
      lines == [
        "background F7F7F3 191C20 F7F7F3 191C20",
        "surface FFFFFF 23272C FFFFFF 23272C",
        "ink 121416 F2F3F1 121416 FFFFFF",
        "inkSecondary 6B7075 9AA1A8 515458 ACB2B8",
        "line 777D83 777D83 505458 AEB2B5",
        "accentFill F45124 F45124 F45124 F9997E",
        "onAccent 121416 121416 121416 121416",
        "accentText C8421D F4592E 973216 F9997E",
        "statusSuccess 197C55 469C7A 136042 73C0A2",
        "statusWarning A36210 C67D22 7A490C E3A559",
        "statusCritical BD3039 D27177 9D282F E1A1A5",
      ])
  }

  @Test func layoutSnapshot() {
    #expect(Spacing.scale == [4, 8, 12, 16, 20, 24, 32, 40, 48, 64])
    #expect([Radius.small, Radius.standard, Radius.immersive] == [10, 18, 28])
    #expect(Touch.minimum == 44)
  }
}
