import GarageDesign
import GarageDomain
import GarageGraphics
import RealityKit
import SwiftUI
import UIKit

/// The 3D models that ship with the app, one per body type, all generic and unbranded.
/// A body type without a model keeps the drawing, so the app never shows an empty stage.
enum CarModels {
  nonisolated static func url(for bodyType: BodyType) -> URL? {
    Bundle.module.url(forResource: bodyType.rawValue, withExtension: "usdz", subdirectory: "Cars")
  }

  nonisolated static func has(_ bodyType: BodyType) -> Bool { url(for: bodyType) != nil }
}

/// A studio view of the vehicle's body type in the owner's paint. Drag to turn it, pinch to look closer.
struct CarShowroom: View {
  let name: String
  let bodyType: BodyType
  let paint: VehiclePaint
  @State private var failed = false
  @Environment(\.dismiss) private var dismiss

  var body: some View {
    NavigationStack {
      stage
        .background {
          RadialGradient(
            colors: [paint.color.opacity(0.28), Color.garageBackground], center: .top, startRadius: 40,
            endRadius: 520
          )
          .ignoresSafeArea()
        }
        .navigationTitle(name)
        .toolbarTitleDisplayMode(.inline)
        .toolbar {
          ToolbarItem(placement: .confirmationAction) {
            Button("Done") { dismiss() }.tint(.ink)
          }
        }
        .safeAreaInset(edge: .bottom) {
          Text("A generic \(bodyType.title) in \(paintName), not your exact model.")
            .font(.footnote)
            .foregroundStyle(.inkSecondary)
            .multilineTextAlignment(.center)
            .padding(Spacing.m)
        }
    }
  }

  private var paintName: String { String(localized: paint.title) }

  @ViewBuilder private var stage: some View {
    if let url = CarModels.url(for: bodyType), !failed {
      RealityView { content in
        guard let car = try? await Entity(contentsOf: url) else {
          failed = true
          return
        }
        Self.prepare(car, paint: paint)
        content.add(car)
        content.add(Self.keyLight())
      } update: { content in
        for entity in content.entities { Self.repaint(entity, with: paint) }
      }
      .realityViewCameraControls(.orbit)
      .accessibilityElement()
      .accessibilityLabel(Text("A \(bodyType.title) in \(paintName). Drag to turn it."))
    } else {
      PosterCar(bodyType: bodyType, paint: paint, showsMarkers: false)
        .padding(Spacing.inset)
        .accessibilityHidden(true)
    }
  }

  /// Centres the car, scales it to a common size, paints it and lets it cast a soft shadow on the floor.
  private static func prepare(_ car: Entity, paint: VehiclePaint) {
    let bounds = car.visualBounds(relativeTo: nil)
    let longest = max(bounds.extents.x, bounds.extents.z)
    if longest > 0 {
      let scale = 0.6 / longest
      car.scale = SIMD3(repeating: scale)
      car.position = -bounds.center * scale
    }
    repaint(car, with: paint)
    castShadows(car)
  }

  /// Model parts named with "_Paint" at the end are the body panels; everything else keeps its own material.
  private static func repaint(_ entity: Entity, with paint: VehiclePaint, inherited: Bool = false) {
    let isPanel = inherited || entity.name.hasSuffix("_Paint")
    if isPanel, var model = entity.components[ModelComponent.self] {
      model.materials = model.materials.map { _ in carPaint(paint) }
      entity.components.set(model)
    }
    for child in entity.children { repaint(child, with: paint, inherited: isPanel) }
  }

  /// A deep metallic finish under a clear coat, so the studio light rolls along the body.
  private static func carPaint(_ paint: VehiclePaint) -> PhysicallyBasedMaterial {
    var material = PhysicallyBasedMaterial()
    material.baseColor = .init(tint: UIColor(paint.color))
    material.metallic = 0.65
    material.roughness = 0.24
    material.clearcoat = .init(scale: 1)
    material.clearcoatRoughness = .init(scale: 0.04)
    return material
  }

  private static func castShadows(_ entity: Entity) {
    if entity.components.has(ModelComponent.self) {
      entity.components.set(GroundingShadowComponent(castsShadow: true))
    }
    for child in entity.children { castShadows(child) }
  }

  private static func keyLight() -> Entity {
    let light = DirectionalLight()
    light.light.intensity = 2800
    light.shadow = DirectionalLightComponent.Shadow()
    light.look(at: .zero, from: SIMD3(0.6, 1.2, 0.9), relativeTo: nil)
    return light
  }
}
