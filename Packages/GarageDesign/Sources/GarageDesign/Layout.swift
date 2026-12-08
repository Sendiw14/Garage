import SwiftUI

/// Spacing, shape and touch tokens (plan 4.4).
nonisolated public enum Spacing {
  public static let xxs: CGFloat = 4
  public static let xs: CGFloat = 8
  public static let s: CGFloat = 12
  public static let m: CGFloat = 16
  public static let inset: CGFloat = 20
  public static let l: CGFloat = 24
  public static let xl: CGFloat = 32
  public static let xxl: CGFloat = 40
  public static let xxxl: CGFloat = 48
  public static let huge: CGFloat = 64
  public static let scale: [CGFloat] = [xxs, xs, s, m, inset, l, xl, xxl, xxxl, huge]
}

nonisolated public enum Radius {
  public static let small: CGFloat = 10
  public static let standard: CGFloat = 18
  public static let immersive: CGFloat = 28
}

nonisolated public enum Touch {
  public static let minimum: CGFloat = 44
}

/// Flat content surface with a neutral hairline. No glass on content (plan 4.5).
public struct Card<Content: View>: View {
  @ViewBuilder var content: Content

  public init(@ViewBuilder content: () -> Content) {
    self.content = content()
  }

  public var body: some View {
    content
      .padding(Spacing.m)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(.surface, in: .rect(cornerRadius: Radius.standard))
      .overlay {
        RoundedRectangle(cornerRadius: Radius.standard).strokeBorder(.hairline.opacity(0.35), lineWidth: 1)
      }
  }
}

public enum StatusTone: CaseIterable, Sendable {
  case neutral, success, warning, critical

  public var color: Color {
    switch self {
    case .neutral: .inkSecondary
    case .success: .statusSuccess
    case .warning: .statusWarning
    case .critical: .statusCritical
    }
  }
}

/// Status is always a label plus an icon plus a color, never color alone.
public struct StatusChip: View {
  var title: LocalizedStringResource
  var systemImage: String
  var tone: StatusTone

  public init(_ title: LocalizedStringResource, systemImage: String, tone: StatusTone) {
    self.title = title
    self.systemImage = systemImage
    self.tone = tone
  }

  public var body: some View {
    Label {
      Text(title).fixedSize(horizontal: false, vertical: true)
    } icon: {
      Image(systemName: systemImage)
    }
    .font(.footnote.weight(.semibold))
    .foregroundStyle(tone.color)
    .padding(.horizontal, Spacing.s)
    .padding(.vertical, Spacing.xs)
    .background(.surface, in: .capsule)
    .overlay { Capsule().strokeBorder(tone.color.opacity(0.5), lineWidth: 1) }
    .accessibilityElement(children: .combine)
  }
}
