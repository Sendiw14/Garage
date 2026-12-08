// swift-tools-version: 6.2
import PackageDescription

let package = Package(
  name: "GarageMotion",
  platforms: [.iOS(.v26), .macOS(.v26)],
  products: [.library(name: "GarageMotion", targets: ["GarageMotion"])],
  dependencies: [.package(path: "../GarageDesign")],
  targets: [
    .target(
      name: "GarageMotion", dependencies: ["GarageDesign"], resources: [.process("Resources")], swiftSettings: settings),
    .testTarget(name: "GarageMotionTests", dependencies: ["GarageMotion"], swiftSettings: settings),
  ],
  swiftLanguageModes: [.v6]
)

var settings: [SwiftSetting] {
  [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
    .treatAllWarnings(as: .error),
  ]
}
