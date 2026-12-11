// swift-tools-version: 6.2
import PackageDescription

let package = Package(
  name: "GarageFeatures",
  defaultLocalization: "en",
  platforms: [.iOS(.v26)],
  products: [.library(name: "GarageFeatures", targets: ["GarageFeatures"])],
  dependencies: [
    .package(path: "../GarageDomain"), .package(path: "../GarageDesign"), .package(path: "../GarageMotion"),
    .package(path: "../GarageGraphics"),
  ],
  targets: [
    .target(
      name: "GarageFeatures", dependencies: ["GarageDomain", "GarageDesign", "GarageMotion", "GarageGraphics"],
      resources: [.copy("Resources/Cars")],
      swiftSettings: [
        .defaultIsolation(MainActor.self),
        .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        .enableUpcomingFeature("InferIsolatedConformances"),
        .treatAllWarnings(as: .error),
      ])
  ],
  swiftLanguageModes: [.v6]
)
