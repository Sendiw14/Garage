import GarageData
import GarageDesign
import GarageDomain
import GarageFeatures
import GarageMotion
import SwiftUI

@main
struct GarageApp: App {
  @State private var model = GarageModel(openStore: { try await AppEnvironment.openStore() })

  var body: some Scene {
    WindowGroup {
      GarageRootView(model: model)
        .tint(.accentText)
        .environment(\.motionOverrideReduced, AppEnvironment.reducedMotionOverride)
    }
  }
}

/// Composition root: the only place that knows which store is used.
nonisolated enum AppEnvironment {
  /// Identifies this install's hash chains.
  static var deviceID: UUID {
    let key = "garage.deviceID"
    if let stored = UserDefaults.standard.string(forKey: key).flatMap(UUID.init(uuidString:)) { return stored }
    let new = UUID()
    UserDefaults.standard.set(new.uuidString, forKey: key)
    return new
  }

  static var reducedMotionOverride: Bool? {
    #if DEBUG
      ProcessInfo.processInfo.arguments.contains("-GarageReduceMotion") ? true : nil
    #else
      nil
    #endif
  }

  static func openStore() async throws -> any LedgerStore {
    #if DEBUG
      try await DebugLaunch.openStore(deviceID: deviceID)
    #else
      try await SwiftDataLedgerStore.open(.standard, deviceID: deviceID)
    #endif
  }
}
