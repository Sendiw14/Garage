import GarageDesign
import GarageDomain
import GarageMotion
import SwiftUI

extension VehiclePaint {
  /// The poster car is the one place in the interface where the owner's own color leads.
  /// Paint stays the same in light and dark mode, like a real car does; a rim keeps it off the background.
  public var color: Color {
    Color(hex: hex)
  }

  var hex: UInt32 {
    switch self {
    case .signal: Primitive.signalOrange
    case .carbon: 0x24282D
    case .chalk: 0xECEAE3
    case .cobalt: 0x2F5BD3
    case .racing: 0x1F6B4A
    case .sand: 0xC9B48A
    case .cherry: 0xA3262E
    case .slate: 0x6E7A86
    }
  }

  /// True for paints light enough that dark details read better on them.
  public var isLight: Bool {
    switch self {
    case .chalk, .sand, .signal: true
    case .carbon, .cobalt, .racing, .cherry, .slate: false
    }
  }

  public var title: LocalizedStringResource {
    switch self {
    case .signal: LocalizedStringResource("Signal orange", comment: "A paint color for the car picture.")
    case .carbon: LocalizedStringResource("Carbon", comment: "A paint color for the car picture.")
    case .chalk: LocalizedStringResource("Chalk", comment: "A paint color for the car picture.")
    case .cobalt: LocalizedStringResource("Cobalt", comment: "A paint color for the car picture.")
    case .racing: LocalizedStringResource("Racing green", comment: "A paint color for the car picture.")
    case .sand: LocalizedStringResource("Sand", comment: "A paint color for the car picture.")
    case .cherry: LocalizedStringResource("Cherry", comment: "A paint color for the car picture.")
    case .slate: LocalizedStringResource("Slate", comment: "A paint color for the car picture.")
    }
  }
}

extension Color {
  nonisolated init(hex: UInt32) {
    self.init(
      red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
  }
}

/// The poster car (plan 5.1, Poster direction): one bold, flat, license-free car in the owner's paint,
/// with the component markers on top. It replaces the thin line drawing on the main garage.
/// Nothing loops; it moves only when it appears, when the vehicle changes, or when a service relights a part.
public struct PosterCar: View {
  var bodyType: BodyType
  var paint: VehiclePaint
  var markers: [MaintenanceArea: MarkerState]
  var relit: Set<MaintenanceArea>
  var relightTrigger: Int
  var showsMarkers: Bool
  var showsLabels: Bool

  @State private var appeared = false
  @State private var glow = 0.0
  @Environment(\.reducesMotion) private var reducesMotion

  public init(
    bodyType: BodyType, paint: VehiclePaint?, markers: [MaintenanceArea: MarkerState] = [:],
    relit: Set<MaintenanceArea> = [], relightTrigger: Int = 0, showsMarkers: Bool = true, showsLabels: Bool = true
  ) {
    self.bodyType = bodyType
    self.paint = paint ?? .signal
    self.markers = markers
    self.relit = relit
    self.relightTrigger = relightTrigger
    self.showsMarkers = showsMarkers
    self.showsLabels = showsLabels
  }

  public var body: some View {
    PosterCanvas(
      profile: VehicleProfile(bodyType), paint: paint, markers: markers, relit: relit, glow: glow,
      markerOpacity: showsMarkers && appeared ? 1 : 0, showsLabels: showsLabels
    )
    .aspectRatio(VehicleProfile.size.width / VehicleProfile.size.height, contentMode: .fit)
    // Labels inside the picture stop growing here; the lists around it carry the same facts at any size.
    .dynamicTypeSize(...DynamicTypeSize.xLarge)
    .offset(x: appeared || reducesMotion ? 0 : -MotionDistance.switchSlide)
    .opacity(appeared ? 1 : 0)
    .onAppear {
      guard !appeared else { return }
      withAnimation(MotionToken.rise.animation(reduceMotion: reducesMotion)) { appeared = true }
    }
    .task(id: relightTrigger) { await relight() }
  }

  private func relight() async {
    guard relightTrigger > 0 else { return }
    do {
      try await Task.sleep(for: .seconds(MotionTimeline.serviceStamp.delay("markerRelight")))
      Feedback.shared.markerRelight()
      withAnimation(MotionToken.relight.animation(reduceMotion: reducesMotion)) { glow = 1 }
      try await Task.sleep(for: .seconds(1.2))
      withAnimation(.easeIn(duration: MotionToken.relightReturn * MotionPace.scale)) { glow = 0 }
    } catch {
      glow = 0
    }
  }
}

private struct PosterCanvas: View, Animatable {
  var profile: VehicleProfile
  var paint: VehiclePaint
  var markers: [MaintenanceArea: MarkerState]
  var relit: Set<MaintenanceArea>
  var glow: Double
  var markerOpacity: Double
  var showsLabels: Bool

  var animatableData: AnimatablePair<Double, Double> {
    get { AnimatablePair(glow, markerOpacity) }
    set { (glow, markerOpacity) = (newValue.first, newValue.second) }
  }

  private static let tyre = Color(hex: 0x16191C)
  private static let rim = Color(hex: 0xC5CAD0)
  private static let glass = Color(hex: 0x1D2329)

  var body: some View {
    Canvas { context, size in
      let scale = min(size.width / VehicleProfile.size.width, size.height / VehicleProfile.size.height)
      let offset = CGPoint(
        x: (size.width - VehicleProfile.size.width * scale) / 2,
        y: (size.height - VehicleProfile.size.height * scale) / 2)
      let transform = CGAffineTransform(translationX: offset.x, y: offset.y).scaledBy(x: scale, y: scale)
      func place(_ path: Path) -> Path { path.applying(transform) }

      // Contact shadow first, so the car sits on the ground instead of floating.
      context.drawLayer { layer in
        layer.addFilter(.blur(radius: 6 * scale))
        let shadow = CGRect(x: 28, y: VehicleProfile.ground - 5, width: 344, height: 12)
        layer.fill(place(Path(ellipseIn: shadow)), with: .color(.black.opacity(0.22)))
      }

      let body = place(profile.body)
      context.fill(body, with: .color(paint.color))
      // The lower flank in shade, and a highlight along the shoulder: a solid, not an outline.
      context.drawLayer { layer in
        layer.clip(to: body)
        layer.fill(place(Path(profile.lowerFlank)), with: .color(.black.opacity(0.16)))
        layer.stroke(
          place(profile.details), with: .color(paint.isLight ? .black.opacity(0.28) : .white.opacity(0.22)),
          style: StrokeStyle(lineWidth: 1.2 * scale, lineCap: .round))
      }
      context.stroke(body, with: .color(.ink.opacity(0.35)), lineWidth: max(1, 1.1 * scale))

      context.fill(place(profile.glass), with: .color(Self.glass))
      context.stroke(
        place(profile.pillar), with: .color(paint.color),
        style: StrokeStyle(lineWidth: 5 * scale, lineCap: .round))
      context.fill(place(profile.headLamp), with: .color(Color(hex: 0xF6F1DF)))
      context.fill(place(profile.tailLamp), with: .color(Color(hex: 0xC92A2A)))

      context.fill(place(profile.wheelDiscs(1)), with: .color(Self.tyre))
      context.fill(place(profile.wheelDiscs(0.58)), with: .color(Self.rim))
      context.fill(place(profile.wheelDiscs(0.2)), with: .color(Self.tyre))

      guard markerOpacity > 0 else { return }
      context.opacity = markerOpacity
      MarkerPainter(markers: markers, relit: relit, glow: glow, haloed: true, showsLabels: showsLabels)
        .draw(profile: profile, transform: transform, width: size.width, in: &context)
    }
  }
}
