import SwiftUI

/// Motion tokens (plan 6.2). Values are design targets until tuned on a device.
nonisolated public enum MotionToken: String, CaseIterable, Sendable {
  case detent, settle, ratchet, rise, sweep, draw, relight, shutter, fade, micro

  public enum Shape: Hashable, Sendable {
    case spring(duration: Double, bounce: Double)
    case bezier(Double, Double, Double, Double, duration: Double)
    case easeOut(duration: Double)
    case easeInOut(duration: Double)
  }

  public var shape: Shape {
    switch self {
    case .detent: .spring(duration: 0.22, bounce: 0)
    case .settle: .spring(duration: 0.45, bounce: 0.15)
    case .ratchet: .spring(duration: 0.32, bounce: 0.08)
    case .rise: .spring(duration: 0.38, bounce: 0.10)
    case .sweep: .bezier(0.2, 0.8, 0.2, 1, duration: 0.70)
    case .draw: .bezier(0.3, 0, 0.2, 1, duration: 0.90)
    case .relight: .easeOut(duration: 1.20)
    case .shutter: .bezier(0.4, 0, 0.2, 1, duration: 0.26)
    case .fade: .easeInOut(duration: 0.15)
    case .micro: .easeOut(duration: 0.12)
    }
  }

  /// How long a relighting marker takes to return to rest after it peaks.
  public static let relightReturn = 0.40

  public var animation: Animation {
    let pace = MotionPace.scale
    return switch shape {
    case .spring(let duration, let bounce): .spring(duration: duration * pace, bounce: bounce)
    case .bezier(let x1, let y1, let x2, let y2, let duration):
      .timingCurve(x1, y1, x2, y2, duration: duration * pace)
    case .easeOut(let duration): .easeOut(duration: duration * pace)
    case .easeInOut(let duration): .easeInOut(duration: duration * pace)
    }
  }

  /// With Reduce Motion every token becomes the same short fade.
  public func animation(reduceMotion: Bool) -> Animation {
    reduceMotion ? MotionToken.fade.animation : animation
  }
}

/// Slows every sequence so a UI test can interrupt it part of the way through (plan 6.8).
nonisolated public enum MotionPace {
  #if DEBUG
    /// Set with the launch argument `-garage.motionScale 8`.
    public static let scale = max(UserDefaults.standard.double(forKey: "garage.motionScale"), 1)
  #else
    public static let scale = 1.0
  #endif
}

nonisolated public enum MotionDistance {
  public static let switchSlide: CGFloat = 24
  public static let sheetRise: CGFloat = 32
  /// Never applied to text.
  public static let parallaxMaximum: CGFloat = 8
}

nonisolated public enum Stagger {
  public static let step = 0.024
  public static let cap = 8

  public static func delay(index: Int) -> Double {
    Double(min(max(index, 0), cap - 1)) * step
  }
}

nonisolated public enum GestureCommit {
  public static let travelFraction = 0.3
  public static let velocity = 600.0

  /// -1, 0 or +1: whether a horizontal drag commits, and which way.
  public static func direction(translation: Double, velocity: Double, travel: Double) -> Int {
    if abs(velocity) > Self.velocity, velocity * translation >= 0 { return velocity > 0 ? 1 : -1 }
    if abs(translation) > travel * travelFraction { return translation > 0 ? 1 : -1 }
    return 0
  }
}
