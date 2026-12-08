import GarageDesign
import GarageDomain
import GarageMotion
import SwiftUI

/// The Odometer Wheel (plan 5.3). Digits track the finger exactly and snap with Detent on release.
struct OdometerWheel: View {
  @Binding var tenths: Int
  var unit: DistanceUnit
  @FocusState private var isFocused: Bool

  var body: some View {
    HStack(spacing: Spacing.xxs) {
      ForEach(WheelMath.places, id: \.self) { place in
        DigitWheel(tenths: $tenths, place: place)
      }
    }
    .environment(\.layoutDirection, .leftToRight)
    .focusable()
    .focused($isFocused)
    .onKeyPress(.upArrow) { nudge(1) }
    .onKeyPress(.downArrow) { nudge(-1) }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel("Odometer")
    .accessibilityValue("\(Format.number(Decimal(tenths) / 10, fractionDigits: 1)) \(Format.spoken(unit))")
    .accessibilityAdjustableAction { direction in
      switch direction {
      case .increment: nudge(1)
      case .decrement: nudge(-1)
      @unknown default: break
      }
    }
    .accessibilityActions {
      Button("Increase by 10") { nudge(10) }
      Button("Decrease by 10") { nudge(-10) }
      Button("Increase by 100") { nudge(100) }
      Button("Decrease by 100") { nudge(-100) }
    }
    .accessibilityIdentifier("odometer.wheel")
  }

  /// Changes the whole-unit part by `amount`.
  @discardableResult
  private func nudge(_ amount: Int) -> KeyPress.Result {
    tenths = WheelMath.moving(tenths, steps: amount, place: 10)
    return .handled
  }
}

private struct DigitWheel: View {
  @Binding var tenths: Int
  var place: Int

  @State private var dragStart: Int?
  @State private var offset: CGFloat = 0
  @ScaledMetric(relativeTo: .title) private var row: CGFloat = 46
  @Environment(\.reducesMotion) private var reducesMotion

  private var isTenth: Bool { place == 1 }

  var body: some View {
    VStack(spacing: 0) {
      face(shift: 9)
      face(shift: 0)
      face(shift: 1)
    }
    .offset(y: offset)
    .frame(maxWidth: .infinity)
    .frame(height: row * 3)
    .background {
      RoundedRectangle(cornerRadius: Radius.small)
        .fill(.surface)
        .overlay { RoundedRectangle(cornerRadius: Radius.small).strokeBorder(.hairline.opacity(0.5)) }
    }
    .overlay {
      if isTenth {
        // The orange tenths window; its digit is Carbon.
        RoundedRectangle(cornerRadius: Radius.small)
          .fill(.accentFill)
          .frame(height: row)
          .overlay {
            Text(verbatim: "\(WheelMath.digit(tenths, place: place))")
              .font(.title.monospacedDigit().weight(.semibold))
              .foregroundStyle(.onAccent)
          }
      } else {
        Rectangle()
          .strokeBorder(.hairline, lineWidth: 1)
          .frame(height: row)
      }
    }
    .clipShape(.rect(cornerRadius: Radius.small))
    .contentShape(.rect)
    .highPriorityGesture(drag)
  }

  /// `shift` 9 is the digit above (one lower), 1 the digit below (one higher).
  private func face(shift: Int) -> some View {
    Text(verbatim: "\((WheelMath.digit(tenths, place: place) + shift) % 10)")
      .font(.title.monospacedDigit().weight(.semibold))
      .minimumScaleFactor(0.6)
      // Neighbours stay at a readable contrast; size and the window mark the current digit.
      .foregroundStyle(shift == 0 ? .ink : .inkSecondary)
      .scaleEffect(shift == 0 ? 1 : 0.8)
      .frame(height: row)
  }

  /// Dragging up turns the wheel to higher numbers.
  private var drag: some Gesture {
    DragGesture(minimumDistance: 2)
      .onChanged { value in
        let start = dragStart ?? tenths
        dragStart = start
        let travelled = -value.translation.height / row
        let steps = Int(travelled.rounded())
        apply(WheelMath.moving(start, steps: steps, place: place))
        offset = -(travelled - CGFloat(steps)) * row
      }
      .onEnded { value in
        let start = dragStart ?? tenths
        dragStart = nil
        let dragged = Int((-value.translation.height / row).rounded())
        let predicted = Int((-value.predictedEndTranslation.height / row).rounded())
        let extra = WheelMath.momentumSteps(predicted, dragged: dragged, reduceMotion: reducesMotion)
        withAnimation(MotionToken.detent.animation(reduceMotion: reducesMotion)) {
          apply(WheelMath.moving(start, steps: dragged + extra, place: place))
          offset = 0
        }
      }
  }

  private func apply(_ new: Int) {
    guard new != tenths else { return }
    if WheelMath.isRollover(tenths, new, place: place) {
      Feedback.shared.wheelRollover()
    } else {
      Feedback.shared.wheelTick()
    }
    tenths = new
  }
}
