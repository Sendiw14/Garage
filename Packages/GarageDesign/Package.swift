// swift-tools-version: 6.2
import PackageDescription

let package = Package(
  name: "GarageDesign",
  defaultLocalization: "en",
  platforms: [.iOS(.v26), .macOS(.v26)],
  products: [.library(name: "GarageDesign", targets: ["GarageDesign"])],
  targets: [
    .target(name: "GarageDesign", swiftSettings: settings),
    .testTarget(name: "GarageDesignTests", dependencies: ["GarageDesign"], swiftSettings: settings),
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
