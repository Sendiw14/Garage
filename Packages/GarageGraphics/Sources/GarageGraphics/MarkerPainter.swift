import GarageDesign
import GarageDomain
import SwiftUI

/// Draws the component markers shared by the line drawing and the poster car.
/// State is carried by shape as well as color: hollow ring, dot, thick ring, triangle.
struct MarkerPainter {
  var markers: [MaintenanceArea: MarkerState]
  var relit: Set<MaintenanceArea>
  var glow: Double
  /// A surface disc behind each symbol, for markers drawn over paint.
  var haloed = false
  var showsLabels = true

  func draw(profile: VehicleProfile, transform: CGAffineTransform, width: CGFloat, in context: inout GraphicsContext) {
    for area in MaintenanceArea.allCases {
      guard let place = profile.marker(area) else { continue }
      draw(
        area, at: place.point.applying(transform), labelAt: place.label.applying(transform), width: width,
        in: &context)
    }
  }

  private func draw(
    _ area: MaintenanceArea, at point: CGPoint, labelAt wanted: CGPoint, width: CGFloat, in context: inout GraphicsContext
  ) {
    let state = markers[area] ?? .unknown
    let lit = relit.contains(area) ? glow : 0
    if haloed {
      // On a painted body the symbol needs its own ground to stay legible.
      context.fill(circle(9, at: point), with: .color(.surface))
      context.stroke(circle(9, at: point), with: .color(.hairline.opacity(0.5)), lineWidth: 0.8)
    }
    if lit > 0 {
      context.fill(circle(5 + 9 * lit, at: point), with: .color(.accentFill.opacity(0.35 * lit)))
    }
    drawSymbol(state, at: point, in: &context)
    if lit > 0 {
      context.fill(circle(4, at: point), with: .color(.accentFill.opacity(lit)))
    }
    guard showsLabels else { return }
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
      context.fill(circle(4, at: point), with: .color(haloed ? .surface : .garageBackground))
      context.stroke(circle(4, at: point), with: .color(color), lineWidth: 1.5)
    case .good:
      context.fill(circle(4, at: point), with: .color(color))
    case .dueSoon:
      context.fill(circle(5, at: point), with: .color(haloed ? .surface : .garageBackground))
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
