import GarageDesign
import GarageMotion
import SwiftUI

/// The numeral, its unit and item name, with the gauge underneath.
struct HeroNumeral: View {
  var readout: HeroReadout
  @Environment(\.dynamicTypeSize) private var typeSize
  @Environment(\.reducesMotion) private var reducesMotion

  var body: some View {
    VStack(alignment: .leading, spacing: Spacing.xs) {
      // At accessibility sizes the numeral takes its own line.
      let layout =
        typeSize.isAccessibilitySize
        ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
        : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.xs))
      layout {
        Text(readout.numeral)
          .heroNumeralStyle()
          .contentTransition(reducesMotion ? .opacity : .numericText(value: readout.value?.doubleValue ?? 0))
        Text(readout.unit)
          .font(.title3.weight(.semibold))
          .foregroundStyle(readout.kind == .overdue ? .statusCritical : .inkSecondary)
      }
      Text(readout.caption)
        .font(.title3)
        .foregroundStyle(.ink)
      if let fraction = readout.fraction {
        Gauge(fraction: fraction, overdue: readout.kind == .overdue, linear: typeSize.isAccessibilitySize)
          .accessibilityHidden(true)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .animation(
      reducesMotion
        ? MotionToken.fade.animation
        : MotionToken.ratchet.animation.delay(MotionTimeline.vehicleSwitch.delay("numeral")), value: readout)
  }
}

/// Remaining fraction of the interval. It moves only when the value changes.
private struct Gauge: View {
  var fraction: Double
  var overdue: Bool
  var linear: Bool
  @Environment(\.reducesMotion) private var reducesMotion

  private var filled: Double { min(max(fraction, 0), 1) }

  var body: some View {
    Group {
      if linear {
        GeometryReader { proxy in
          ZStack(alignment: .leading) {
            Capsule().fill(track)
            Capsule().fill(.accentFill).frame(width: proxy.size.width * filled)
          }
        }
        .frame(height: 8)
      } else {
        ZStack {
          Arc(end: 1).stroke(track, style: StrokeStyle(lineWidth: 5, lineCap: .round))
          Arc(end: filled).stroke(.accentFill, style: StrokeStyle(lineWidth: 5, lineCap: .round))
            .opacity(filled > 0 ? 1 : 0)
        }
        .frame(height: 26)
      }
    }
    .padding(.top, Spacing.xxs)
    .animation(MotionToken.sweep.animation(reduceMotion: reducesMotion), value: fraction)
  }

  private var track: Color { overdue ? .statusCritical : .hairline.opacity(0.3) }
}

/// A shallow arc across the available width, filled from the left up to `end`.
private nonisolated struct Arc: Shape {
  var end: Double

  var animatableData: Double {
    get { end }
    set { end = newValue }
  }

  func path(in rect: CGRect) -> Path {
    var path = Path()
    path.move(to: CGPoint(x: rect.minX + 3, y: rect.maxY - 4))
    path.addQuadCurve(
      to: CGPoint(x: rect.maxX - 3, y: rect.maxY - 4), control: CGPoint(x: rect.midX, y: rect.minY - 12))
    return path.trimmedPath(from: 0, to: end)
  }
}
