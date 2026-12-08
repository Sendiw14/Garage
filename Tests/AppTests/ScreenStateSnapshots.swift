import Foundation
import GarageData
import GarageDesign
import GarageDomain
import GarageMotion
import SwiftUI
import Testing
import UIKit

@testable import Garage
@testable import GarageFeatures
@testable import GarageGraphics

/// Golden images of every state of the built screens (plan 14.2, 16.6), listed in `docs/SCREEN_STATES.md`.
///
/// A missing image is recorded and the test fails once, so a new or re-recorded image is always looked at.
/// To re-record, delete the file. Images belong to one iOS version and screen size.
@MainActor
@Suite(.serialized)
struct ScreenStateSnapshots {
  // MARK: GA01

  @Test func garageLoading() async throws {
    let model = GarageModel(openStore: {
      try await Task.sleep(for: .seconds(600))
      throw CancellationError()
    })
    try await verify("ga01-loading", GarageRootView(model: model))
  }

  @Test func garageCannotOpen() async throws {
    let model = GarageModel(openStore: { throw CancellationError() })
    await model.load()
    try await verify("ga01-error", GarageRootView(model: model))
  }

  @Test func garageEmpty() async throws {
    try await verify("ga01-empty", GarageRootView(model: try await Fixture.model([])))
  }

  @Test func garageWithNothingRecorded() async throws {
    let model = try await Fixture.model([.vehicleAdded(Fixture.bare)])
    try await verify("ga01-partial-no-reading", GarageRootView(model: model))
  }

  @Test func garageWithoutTasks() async throws {
    let model = try await Fixture.model([
      .vehicleAdded(Fixture.bare), .odometer(OdometerEntry(reading: DistanceValue(1000, .miles))),
    ])
    try await verify("ga01-partial-no-tasks", GarageRootView(model: model))
  }

  @Test func garagePopulated() async throws {
    try await verify("ga01-populated", GarageRootView(model: try await Fixture.sample()))
  }

  @Test func garageOverdue() async throws {
    let model = try await Fixture.sample()
    model.selectNeighbour(1)
    try await verify("ga01-overdue", GarageRootView(model: model))
  }

  @Test func garageWithLongNamesAndNumbers() async throws {
    var car = Fixture.bare
    car.name = "Grandfather's restored long-wheelbase estate"
    let task = TaskDefinition(
      name: "Automatic transmission fluid and filter replacement", area: .fluids,
      distanceInterval: DistanceValue(500_000, .miles))
    let model = try await Fixture.model([
      .vehicleAdded(car), .taskDefined(task),
      .service(
        ServiceEntry(
          completedTaskIDs: [task.taskID], odometer: DistanceValue(900_000, .miles),
          cost: Money(1_234_567, "USD"))),
    ])
    try await verify("ga01-long-names", GarageRootView(model: model))
  }

  // MARK: CA11

  @Test func odometerPopulated() async throws {
    let (model, form) = try await Fixture.odometer()
    let car = form.vehicle.vehicleID
    try await verify("ca11-populated", OdometerSheet(model: model, vehicleID: car, form: form))
  }

  @Test func odometerWithoutAnEarlierReading() async throws {
    let model = try await Fixture.model([.vehicleAdded(Fixture.bare)])
    let car = try #require(model.selected)
    let form = OdometerForm(vehicle: car, state: try await model.state(for: car.vehicleID), now: Fixture.now)
    try await verify("ca11-empty", OdometerSheet(model: model, vehicleID: car.vehicleID, form: form))
  }

  @Test func odometerLowerReading() async throws {
    let (model, form) = try await Fixture.odometer()
    let car = form.vehicle.vehicleID
    form.isTyping = true
    form.text = "100"
    form.choice = .replaced
    try await verify("ca11-lower-reading", OdometerSheet(model: model, vehicleID: car, form: form))
  }

  @Test func odometerWriteFailed() async throws {
    let (model, form) = try await Fixture.odometer()
    let car = form.vehicle.vehicleID
    let sheet = OdometerSheet(
      model: model, vehicleID: car, form: form,
      failure: "The reading was not saved. Your entry is still here; try again.")
    try await verify("ca11-error", sheet)
  }

  /// A vehicle the model does not know stops the sheet from reading, which leaves the message alone.
  @Test func odometerCannotBeRead() async throws {
    let sheet = OdometerSheet(
      model: try await Fixture.sample(), vehicleID: UUID(),
      failure: "The odometer history could not be read. Nothing was changed.")
    try await verify("ca11-unreadable", sheet)
  }

  // MARK: CA08

  @Test func servicePopulated() async throws {
    let (model, form) = try await Fixture.service()
    let car = form.vehicle.vehicleID
    try await verify("ca08-populated", ServiceSheet(model: model, vehicleID: car, preselected: nil, form: form))
  }

  @Test func serviceWithoutTasks() async throws {
    let model = try await Fixture.model([.vehicleAdded(Fixture.bare)])
    let car = try #require(model.selected)
    let form = ServiceForm(
      vehicle: car, state: try await model.state(for: car.vehicleID), now: Fixture.now, currency: "USD")
    try await verify(
      "ca08-empty", ServiceSheet(model: model, vehicleID: car.vehicleID, preselected: nil, form: form))
  }

  @Test func serviceNeedsFixing() async throws {
    let (model, form) = try await Fixture.service()
    let car = form.vehicle.vehicleID
    form.costText = "-1"
    let sheet = ServiceSheet(model: model, vehicleID: car, preselected: nil, form: form, showsProblems: true)
    try await verify("ca08-problems", sheet)
  }

  @Test func serviceWriteFailed() async throws {
    let (model, form) = try await Fixture.service()
    let car = form.vehicle.vehicleID
    let sheet = ServiceSheet(
      model: model, vehicleID: car, preselected: nil, form: form,
      failure: "The service was not saved. Your entry is still here; try again.")
    try await verify("ca08-error", sheet)
  }

  @Test func serviceSaved() async throws {
    let (model, form) = try await Fixture.service()
    let car = form.vehicle.vehicleID
    form.selectedTasks = [try #require(form.tasks.first { $0.name == "Oil change" }).taskID]
    let before = HeroReadout(snapshot: form.vehicle, today: form.vehicle.today(at: Fixture.now))
    let event = try await model.save(form.draft())
    let state = try await model.state(for: car)
    let snapshot = try #require(state.snapshot)
    // No relit areas: the glow is timed, and a timed frame cannot be compared.
    let saved = ServiceSheet.Saved(
      record: try #require(state.serviceRecords.first { $0.id == event.id }), before: before,
      after: HeroReadout(snapshot: snapshot, today: snapshot.today(at: Fixture.now)), snapshot: snapshot, areas: [])
    try await verify(
      "ca08-saved", ServiceSheet(model: model, vehicleID: car, preselected: nil, saved: saved), settle: 2)
  }

  @Test func serviceCannotBeRead() async throws {
    let sheet = ServiceSheet(
      model: try await Fixture.sample(), vehicleID: UUID(), preselected: nil,
      failure: "The service history could not be read. Nothing was changed.")
    try await verify("ca08-unreadable", sheet)
  }

  // MARK: Blueprint Line golden set (plan 16.6)

  @Test(arguments: BodyType.allCases)
  func blueprint(_ body: BodyType) async throws {
    let drawing = BlueprintHero(
      bodyType: body, markers: [.tires: .good, .brakes: .dueSoon, .battery: .overdue, .fluids: .unknown]
    )
    .padding()
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(.garageBackground)
    try await verify("blueprint-\(body)", drawing, variants: [.light, .dark, .contrast])
  }

  // MARK: Rendering

  enum Variant: String, CaseIterable {
    case light, dark, contrast
    case largeText = "large-text"
  }

  private func verify(
    _ name: String, _ view: some View, variants: [Variant] = Variant.allCases, settle: Double = 0.8,
    sourceLocation: SourceLocation = #_sourceLocation
  ) async throws {
    let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
    for variant in variants {
      let window = UIWindow(windowScene: scene)
      window.traitOverrides.userInterfaceStyle = variant == .dark ? .dark : .light
      window.traitOverrides.accessibilityContrast = variant == .contrast ? .high : .normal
      window.traitOverrides.preferredContentSizeCategory = variant == .largeText ? .accessibilityExtraLarge : .large
      window.rootViewController = UIHostingController(
        rootView: view.environment(\.motionOverrideReduced, true).tint(.accentText))
      window.makeKeyAndVisible()
      try await Task.sleep(for: .seconds(settle))
      let format = UIGraphicsImageRendererFormat()
      format.scale = 1
      format.preferredRange = .standard  // keeps the stored images small
      let image = UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { _ in
        window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
      }
      window.isHidden = true
      try compare(image, with: "\(name)-\(variant.rawValue)", sourceLocation: sourceLocation)
    }
  }

  private func compare(_ image: UIImage, with name: String, sourceLocation: SourceLocation) throws {
    let screen = image.size
    let folder = URL(filePath: #filePath).deletingLastPathComponent()
      .appending(path: "Snapshots/iOS\(UIDevice.current.systemVersion)-\(Int(screen.width))x\(Int(screen.height))")
    let file = folder.appending(path: "\(name).png")
    let png = try #require(image.pngData())
    guard let golden = UIImage(contentsOfFile: file.path()) else {
      try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
      try png.write(to: file)
      Issue.record("recorded \(name).png; look at it, then run again", sourceLocation: sourceLocation)
      return
    }
    let different = try differingShare(golden, image)
    guard different > 0.002 else { return }
    Attachment.record(png, named: "\(name)-actual.png")
    Issue.record("\(name): \(different * 100) percent of pixels changed", sourceLocation: sourceLocation)
  }

  /// The share of pixels whose colour moved by more than anti-aliasing noise.
  private func differingShare(_ first: UIImage, _ second: UIImage) throws -> Double {
    func bytes(_ image: UIImage) throws -> [UInt8] {
      let cg = try #require(image.cgImage)
      var data = [UInt8](repeating: 0, count: cg.width * cg.height * 4)
      try data.withUnsafeMutableBytes { buffer in
        let context = try #require(
          CGContext(
            data: buffer.baseAddress, width: cg.width, height: cg.height, bitsPerComponent: 8,
            bytesPerRow: cg.width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        context.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
      }
      return data
    }
    let (a, b) = (try bytes(first), try bytes(second))
    guard a.count == b.count else { return 1 }
    var changed = 0
    for pixel in stride(from: 0, to: a.count, by: 4)
    where (0..<3).contains(where: { abs(Int(a[pixel + $0]) - Int(b[pixel + $0])) > 12 }) {
      changed += 1
    }
    return Double(changed) / Double(a.count / 4)
  }
}

/// Fixed data and a fixed clock, so the images do not change from one day to the next.
@MainActor
private enum Fixture {
  nonisolated static let now = Date(timeIntervalSince1970: 1_796_817_600)  // 2026-12-09 12:00 UTC
  static let bare = VehicleInfo(name: "Bare", bodyType: .sedan, distanceUnit: .miles, homeZoneID: "UTC")

  private static func model(
    seeding: (SwiftDataLedgerStore) async throws -> Void
  ) async throws -> GarageModel {
    let store = try await SwiftDataLedgerStore.open(.memory, deviceID: UUID(), now: { now })
    try await seeding(store)
    let defaults = UserDefaults(suiteName: "garage-snapshots-\(UUID().uuidString)")!
    let model = GarageModel(openStore: { store }, now: { now }, defaults: defaults)
    await model.load()
    return model
  }

  static func model(_ payloads: [EventPayload]) async throws -> GarageModel {
    let car = UUID()
    return try await model { store in
      for payload in payloads {
        _ = try await store.append(EventDraft(vehicleID: car, payload: payload, occurredAt: now, zoneID: "UTC"))
      }
    }
  }

  static func sample() async throws -> GarageModel {
    try await model { try await SampleGarage.seed($0, now: now) }
  }

  static func odometer() async throws -> (GarageModel, OdometerForm) {
    let model = try await sample()
    let car = try #require(model.selected)
    let form = OdometerForm(vehicle: car, state: try await model.state(for: car.vehicleID), now: now)
    return (model, form)
  }

  static func service() async throws -> (GarageModel, ServiceForm) {
    let model = try await sample()
    let car = try #require(model.selected)
    let form = ServiceForm(
      vehicle: car, state: try await model.state(for: car.vehicleID), now: now, currency: "USD")
    return (model, form)
  }
}
