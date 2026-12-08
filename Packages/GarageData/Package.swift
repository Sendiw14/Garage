// swift-tools-version: 6.2
import PackageDescription

let package = Package(
  name: "GarageData",
  platforms: [.iOS(.v26), .macOS(.v26)],
  products: [.library(name: "GarageData", targets: ["GarageData"])],
  dependencies: [.package(path: "../GarageDomain")],
  targets: [
    .target(name: "GarageData", dependencies: ["GarageDomain"], swiftSettings: settings),
    .testTarget(name: "GarageDataTests", dependencies: ["GarageData"], swiftSettings: settings),
  ],
  swiftLanguageModes: [.v6]
)

var settings: [SwiftSetting] {
  [
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
    .treatAllWarnings(as: .error),
  ]
}
