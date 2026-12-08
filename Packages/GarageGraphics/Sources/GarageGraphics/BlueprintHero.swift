import GarageDesign
import GarageDomain
import GarageMotion
import SwiftUI

public enum MarkerState: Hashable, Sendable {
  case unknown, good, dueSoon, overdue
}

/// How the drawing appears.
public enum BlueprintEntrance: Hashable, Sendable {
  /// Stroke draw-on, for a first appearance or a vehicle switch.
  case draw(duration: Double, delay: Double)
  case fade
}

extension MaintenanceArea {
  public var title: LocalizedStringResource {
    switch self {
    case .tires: "Tires"
    case .brakes: "Brakes"
    case .battery: "Battery"
    case .fluids: "Fluids"
    case .other: "Other"
    }
  }
}

/// The Blueprint Line vehicle hero (plan 5.1): a license-free drawing with labeled component markers.
/// Nothing loops; it redraws only when something changes.
public struct BlueprintHero: View {
  var bodyType: BodyType
  var markers: [MaintenanceArea: MarkerState]
  /// Markers to relight when `relightTrigger` changes.
  var relit: Set<MaintenanceArea>
  var relightTrigger: Int
  var entrance: BlueprintEntrance

  @State private var progress = 0.0
  @State private var glow = 0.0
  @Environment(\.reducesMotion) private var reducesMotion

  public init(
    bodyType: BodyType, markers: [MaintenanceArea: MarkerState], relit: Set<MaintenanceArea> = [],
    relightTrigger: Int = 0, entrance: BlueprintEntrance = .fade
  ) {
    self.bodyType = bodyType
    self.markers = markers
    self.relit = relit
    self.relightTrigger = relightTrigger
    self.entrance = entrance
  }

  public var body: some View {
    BlueprintCanvas(
      profile: VehicleProfile(bodyType), markers: markers, relit: relit, progress: progress, glow: glow
    )
    .aspectRatio(VehicleProfile.size.width / (VehicleProfile.size.height), contentMode: .fit)
    // Labels inside the drawing stop growing here; the chips below carry the same facts at any size.
    .dynamicTypeSize(...DynamicTypeSize.xLarge)
    .opacity(progress > 0 ? 1 : 0)
    .onAppear(perform: appear)
    .task(id: relightTrigger) { await relight() }
  }

  private func appear() {
    guard progress == 0 else { return }
    switch entrance {
    case .draw(let duration, let delay) where !reducesMotion:
      progress = 0.001
      let curve = Animation.timingCurve(0.3, 0, 0.2, 1, duration: duration * MotionPace.scale).delay(delay)
      withAnimation(curve) { progress = 1 }
    case .draw, .fade:
      withAnimation(MotionToken.fade.animation) { progress = 1 }
    }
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

private struct BlueprintCanvas: View, Animatable {
  var profile: VehicleProfile
  var markers: [MaintenanceArea: MarkerState]
  var relit: Set<MaintenanceArea>
  var progress: Double
  var glow: Double

  var animatableData: AnimatablePair<Double, Double> {
    get { AnimatablePair(progress, glow) }
    set { (progress, glow) = (newValue.first, newValue.second) }
  }

  var body: some View {
    Canvas { context, size in
      // Labels sit below the ground line, so leave room for them inside the same space.
      let scale = min(size.width / VehicleProfile.size.width, size.height / VehicleProfile.size.height)
      let offset = CGPoint(
        x: (size.width - VehicleProfile.size.width * scale) / 2,
        y: (size.height - VehicleProfile.size.height * scale) / 2)
      let transform = CGAffineTransform(translationX: offset.x, y: offset.y).scaledBy(x: scale, y: scale)

      func stroke(_ path: Path, _ color: Color, _ width: CGFloat) {
        context.stroke(
          path.trimmedPath(from: 0, to: progress).applying(transform), with: .color(color),
          style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
      }
      stroke(profile.groundLine, .hairline.opacity(0.45), 1)
      stroke(profile.body, .ink, 2.2)
      stroke(profile.glass, .ink.opacity(0.75), 1.3)
      stroke(profile.details, .hairline, 1.1)
      stroke(profile.wheels, .ink, 1.8)

      guard progress > 0.98 else { return }
      for area in MaintenanceArea.allCases {
        guard let place = profile.marker(area) else { continue }
        draw(
          area, at: place.point.applying(transform), labelAt: place.label.applying(transform), width: size.width,
          in: &context)
      }
    }
  }

  private func draw(
    _ area: MaintenanceArea, at point: CGPoint, labelAt wanted: CGPoint, width: CGFloat, in context: inout GraphicsContext
  ) {
    let state = markers[area] ?? .unknown
    let lit = relit.contains(area) ? glow : 0
    if lit > 0 {
      context.fill(circle(5 + 9 * lit, at: point), with: .color(.accentFill.opacity(0.35 * lit)))
    }
    drawSymbol(state, at: point, in: &context)
    if lit > 0 {
      context.fill(circle(4, at: point), with: .color(.accentFill.opacity(lit)))
    }
    let label = context.resolve(
      Text(title(area, state)).font(.caption2.weight(.medium))
        .foregroundStyle(state == .unknown ? .inkSecondary : color(state)))
    // Longer translations stay inside the drawing instead of running off its edge.
    let half = label.measure(in: CGSize(width: width * 4, height: .infinity)).width / 2
    let labelAt = CGPoint(x: max(half, min(wanted.x, width - half)), y: wanted.y)
    if abs(labelAt.y - point.y) > 16 {
      var leader = Path()
      leader.move(to: CGPoint(x: point.x, y: point.y + (labelAt.y > point.y ? 7 : -7)))
      leader.addLine(to: CGPoint(x: labelAt.x, y: labelAt.y + (labelAt.y > point.y ? -7 : 8)))
      context.stroke(leader, with: .color(.hairline.opacity(0.6)), lineWidth: 0.8)
    }
    context.draw(label, at: labelAt)
  }

  private func circle(_ radius: CGFloat, at point: CGPoint) -> Path {
    Path(ellipseIn: CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2))
  }

  private func color(_ state: MarkerState) -> Color {
    switch state {
    case .unknown: .hairline
    case .good: .ink
    case .dueSoon: .statusWarning
    case .overdue: .statusCritical
    }
  }

  /// Shape carries the state as well as color: hollow, dot, ring, triangle.
  private func drawSymbol(_ state: MarkerState, at point: CGPoint, in context: inout GraphicsContext) {
    let color = color(state)
    switch state {
    case .unknown:
      context.fill(circle(4, at: point), with: .color(.garageBackground))
      context.stroke(circle(4, at: point), with: .color(color), lineWidth: 1.5)
    case .good:
      context.fill(circle(4, at: point), with: .color(color))
    case .dueSoon:
      context.fill(circle(5, at: point), with: .color(.garageBackground))
      context.stroke(circle(5, at: point), with: .color(color), lineWidth: 2.5)
    case .overdue:
      var triangle = Path()
      triangle.move(to: CGPoint(x: point.x, y: point.y - 7))
      triangle.addLine(to: CGPoint(x: point.x + 7, y: point.y + 5))
      triangle.addLine(to: CGPoint(x: point.x - 7, y: point.y + 5))
      triangle.closeSubpath()
      context.fill(triangle, with: .color(color))
    }
  }

  private func title(_ area: MaintenanceArea, _ state: MarkerState) -> String {
    let title = String(localized: area.title)
    return switch state {
    case .overdue: String(localized: "\(title) overdue")
    case .dueSoon: String(localized: "\(title) due soon")
    case .unknown, .good: title
    }
  }
}
