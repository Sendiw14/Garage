import Foundation

/// The five named sequences (plan 6.5). Views read their offsets from here and never invent their own.
nonisolated public struct MotionTimeline: Hashable, Sendable {
  public struct Step: Hashable, Sendable {
    public var offset: Int
    public var name: String
    public var token: MotionToken?
  }

  public var name: String
  public var steps: [Step]
  public var endState: String

  /// Seconds from the start of the sequence to the named step.
  public func delay(_ step: String) -> Double {
    Double(steps.first { $0.name == step }?.offset ?? 0) / 1000 * MotionPace.scale
  }

  public static let firstReveal = MotionTimeline(
    name: "First reveal",
    steps: [
      Step(offset: 0, name: "drawOutline", token: .draw),
      Step(offset: 900, name: "nameAndOdometer", token: .fade),
      Step(offset: 1500, name: "firstMarkerPrompt", token: .rise),
      Step(offset: 2400, name: "settleHaptic"),
    ],
    endState: "Drawing complete, action available")

  public static let serviceStamp = MotionTimeline(
    name: "Service stamp",
    steps: [
      Step(offset: 0, name: "stamp", token: .settle),
      Step(offset: 120, name: "markerRelight", token: .relight),
      Step(offset: 200, name: "numeral", token: .ratchet),
      Step(offset: 420, name: "hapticTailEnds"),
    ],
    endState: "Record saved, state recalculated")

  public static let vehicleSwitch = MotionTimeline(
    name: "Vehicle switch",
    steps: [
      Step(offset: 0, name: "outgoing", token: .micro),
      Step(offset: 120, name: "incomingDraw", token: .draw),
      Step(offset: 200, name: "numeral", token: .ratchet),
    ],
    endState: "Incoming vehicle shown")

  /// The switch draws faster than the first appearance (plan 5.5).
  public static let switchDrawDuration = 0.45

  public static let studioLiftReveal = MotionTimeline(
    name: "Studio-Lift reveal",
    steps: [
      Step(offset: 0, name: "photo"),
      Step(offset: 100, name: "shutter", token: .shutter),
      Step(offset: 360, name: "contactShadow", token: .fade),
    ],
    endState: "Studio hero shown")

  public static let recapAdvance = MotionTimeline(
    name: "Recap card advance",
    steps: [
      Step(offset: 0, name: "cardExit", token: .settle),
      Step(offset: 450, name: "countUp", token: .sweep),
    ],
    endState: "Next card shown")

  public static let all = [firstReveal, serviceStamp, vehicleSwitch, studioLiftReveal, recapAdvance]
}
