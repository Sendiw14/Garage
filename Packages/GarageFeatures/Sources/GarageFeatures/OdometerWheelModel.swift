import Foundation

/// The wheel as arithmetic on tenths, so a carry (999.9 to 1,000.0) is just addition.
public nonisolated enum WheelMath {
  /// Six whole digits and one tenth: seven wheels.
  public static let places = [1_000_000, 100_000, 10_000, 1000, 100, 10, 1]
  public static let maximum = 9_999_999

  public static func digit(_ tenths: Int, place: Int) -> Int {
    tenths / place % 10
  }

  public static func moving(_ tenths: Int, steps: Int, place: Int) -> Int {
    min(max(tenths + steps * place, 0), maximum)
  }

  /// True when moving from `old` to `new` on the wheel at `place` also turned a wheel to its left.
  public static func isRollover(_ old: Int, _ new: Int, place: Int) -> Bool {
    old / (place * 10) != new / (place * 10)
  }

  /// Extra detents after release; much shorter with Reduce Motion.
  public static func momentumSteps(_ predicted: Int, dragged: Int, reduceMotion: Bool) -> Int {
    let extra = predicted - dragged
    let limit = reduceMotion ? 1 : 9
    return min(max(extra, -limit), limit)
  }
}
