// swift-tools-version: 6.2
import PackageDescription

let package = Package(
  name: "GarageDomain",
  platforms: [.iOS(.v26), .macOS(.v26)],
  products: [.library(name: "GarageDomain", targets: ["GarageDomain"])],
  targets: [
    .target(name: "GarageDomain", swiftSettings: settings),
    .testTarget(name: "GarageDomainTests", dependencies: ["GarageDomain"], swiftSettings: settings),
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
