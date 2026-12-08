// swift-tools-version: 6.2
import PackageDescription

let package = Package(
  name: "GarageGraphics",
  defaultLocalization: "en",
  platforms: [.iOS(.v26), .macOS(.v26)],
  products: [.library(name: "GarageGraphics", targets: ["GarageGraphics"])],
  dependencies: [
    .package(path: "../GarageDomain"), .package(path: "../GarageDesign"), .package(path: "../GarageMotion"),
  ],
  targets: [
    .target(
      name: "GarageGraphics", dependencies: ["GarageDomain", "GarageDesign", "GarageMotion"],
      swiftSettings: [
        .defaultIsolation(MainActor.self),
        .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        .enableUpcomingFeature("InferIsolatedConformances"),
        .treatAllWarnings(as: .error),
      ])
  ],
  swiftLanguageModes: [.v6]
)
