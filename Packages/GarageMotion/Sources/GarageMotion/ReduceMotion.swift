import SwiftUI

extension EnvironmentValues {
  /// Set by the app's motion preference (or a test); nil follows the system.
  @Entry public var motionOverrideReduced: Bool?

  public var reducesMotion: Bool { motionOverrideReduced ?? accessibilityReduceMotion }
}
