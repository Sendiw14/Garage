import GarageDesign
import GarageMotion
import SwiftUI

/// The poster headline (design v2): what the number is, the number itself, what it counts down to,
/// and how much of the interval is left. Always a real value or an honest unknown.
struct PosterNumeral: View {
  var readout: HeroReadout
  @Environment(\.dynamicTypeSize) private var typeSize
  @Environment(\.reducesMotion) private var reducesMotion

  private var eyebrow: LocalizedStringResource {
    switch readout.kind {
    case .dueIn: "Next up"
    case .overdue: "Overdue"
    case .odometer: "Odometer"
    case .unknown: "Getting started"
    }
  }

  private var eyebrowColor: Color {
    readout.kind == .overdue ? .statusCritical : .accentText
  }

  var body: some View {
    VStack(alignment: .leading, spacing: Spacing.xs) {
      Label {
        Text(eyebrow)
      } icon: {
        Image(systemName: readout.kind == .overdue ? "exclamationmark.triangle.fill" : "arrow.forward.circle.fill")
      }
      .eyebrowStyle()
      .foregroundStyle(eyebrowColor)

      // At accessibility sizes the unit takes its own line under the number.
      let layout =
        typeSize.isAccessibilitySize
        ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
        : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.xs))
      layout {
        Text(readout.numeral)
          .posterNumeralStyle()
          .contentTransition(reducesMotion ? .opacity : .numericText(value: readout.value?.doubleValue ?? 0))
        Text(readout.unit)
          .font(.title2.weight(.semibold).width(.expanded))
          .foregroundStyle(readout.kind == .overdue ? .statusCritical : .inkSecondary)
          .lineLimit(2)
          .minimumScaleFactor(0.7)
      }

      Text(readout.caption)
        .font(.title2.weight(.medium))
        .foregroundStyle(.ink)
        .lineLimit(3)

      if let fraction = readout.fraction {
        LifeBar(fraction: fraction, overdue: readout.kind == .overdue)
          .padding(.top, Spacing.xxs)
          .animation(MotionToken.sweep.animation(reduceMotion: reducesMotion), value: fraction)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .animation(
      reducesMotion
        ? MotionToken.fade.animation
        : MotionToken.ratchet.animation.delay(MotionTimeline.vehicleSwitch.delay("numeral")), value: readout)
  }
}
