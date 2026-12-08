import AVFoundation
import SwiftUI

#if canImport(CoreHaptics)
  import CoreHaptics
#endif

public nonisolated enum FeedbackSettings {
  public static let hapticsKey = "garage.haptics"
  /// Off unless the owner turns it on (plan 6.4).
  public static let soundKey = "garage.sound"

  public static var hapticsEnabled: Bool { UserDefaults.standard.object(forKey: hapticsKey) as? Bool ?? true }
  public static var soundEnabled: Bool { UserDefaults.standard.bool(forKey: soundKey) }
}

/// Keeps wheel ticks at or below 12 a second; rollover is never dropped (plan 6.3).
public nonisolated struct HapticLimiter: Sendable {
  public static let maximumTicksPerSecond = 12.0
  private var lastTick = -Double.infinity

  public init() {}

  public mutating func allowTick(at time: Double) -> Bool {
    guard time - lastTick >= 1 / Self.maximumTicksPerSecond else { return false }
    lastTick = time
    return true
  }
}

public enum GarageSound: String, CaseIterable, Sendable {
  case tick, detent, relight, stamp, start

  public var url: URL? { Bundle.module.url(forResource: rawValue, withExtension: "wav") }
}

/// Authored haptics and opt-in sounds. Every event also has a visible or textual change, so
/// nothing is lost when the hardware or the owner says no.
public final class Feedback {
  public static let shared = Feedback()

  private var limiter = HapticLimiter()
  private var players: [GarageSound: AVAudioPlayer] = [:]
  #if canImport(CoreHaptics)
    private var engine: CHHapticEngine?
  #endif

  public func wheelTick() {
    guard limiter.allowTick(at: ProcessInfo.processInfo.systemUptime) else { return }
    transient(intensity: 0.45, sharpness: 0.8)
    play(.tick)
  }

  public func wheelRollover() {
    transient(intensity: 0.8, sharpness: 0.6)
    play(.detent)
  }

  /// Call only after the record is durably stored.
  public func stamp() {
    #if canImport(CoreHaptics)
      perform([
        CHHapticEvent(
          eventType: .hapticTransient, parameters: parameters(intensity: 1, sharpness: 0.5), relativeTime: 0),
        CHHapticEvent(
          eventType: .hapticContinuous, parameters: parameters(intensity: 0.35, sharpness: 0.1), relativeTime: 0.01,
          duration: 0.06),
      ])
    #endif
    play(.stamp)
  }

  public func markerRelight() {
    transient(intensity: 0.4, sharpness: 0.2)
    play(.relight)
  }

  private func play(_ sound: GarageSound) {
    guard FeedbackSettings.soundEnabled, let url = sound.url else { return }
    #if os(iOS)
      // Ambient: respects the silent switch and never interrupts other audio.
      try? AVAudioSession.sharedInstance().setCategory(.ambient)
    #endif
    let player = players[sound] ?? (try? AVAudioPlayer(contentsOf: url))
    players[sound] = player
    player?.currentTime = 0
    player?.play()
  }

  private func transient(intensity: Float, sharpness: Float) {
    #if canImport(CoreHaptics)
      perform([
        CHHapticEvent(
          eventType: .hapticTransient, parameters: parameters(intensity: intensity, sharpness: sharpness),
          relativeTime: 0)
      ])
    #endif
  }

  #if canImport(CoreHaptics)
    private func parameters(intensity: Float, sharpness: Float) -> [CHHapticEventParameter] {
      [
        CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
        CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness),
      ]
    }

    private func perform(_ events: [CHHapticEvent]) {
      guard FeedbackSettings.hapticsEnabled, CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
      do {
        let engine = try self.engine ?? CHHapticEngine()
        self.engine = engine
        engine.isAutoShutdownEnabled = true
        try engine.start()
        try engine.makePlayer(with: CHHapticPattern(events: events, parameters: [])).start(atTime: CHHapticTimeImmediate)
      } catch {
        // A haptic is never the only signal, so a failure is not worth telling the owner about.
        engine = nil
      }
    }
  #endif
}
