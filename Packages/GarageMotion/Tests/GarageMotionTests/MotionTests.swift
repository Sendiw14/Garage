import AVFoundation
import GarageMotion
import Testing

@Suite struct Motion {
  /// Records every value, so an accidental change fails (plan 11.6).
  @Test func tokenSnapshot() {
    #expect(
      MotionToken.allCases.map { "\($0.rawValue) \($0.shape)" } == [
        "detent spring(duration: 0.22, bounce: 0.0)",
        "settle spring(duration: 0.45, bounce: 0.15)",
        "ratchet spring(duration: 0.32, bounce: 0.08)",
        "rise spring(duration: 0.38, bounce: 0.1)",
        "sweep bezier(0.2, 0.8, 0.2, 1.0, duration: 0.7)",
        "draw bezier(0.3, 0.0, 0.2, 1.0, duration: 0.9)",
        "relight easeOut(duration: 1.2)",
        "shutter bezier(0.4, 0.0, 0.2, 1.0, duration: 0.26)",
        "fade easeInOut(duration: 0.15)",
        "micro easeOut(duration: 0.12)",
      ])
    #expect(MotionToken.relightReturn == 0.4)
    #expect(
      [MotionDistance.switchSlide, MotionDistance.sheetRise, MotionDistance.parallaxMaximum] == [24, 32, 8])
  }

  @Test func timelineSnapshot() {
    let offsets = MotionTimeline.all.map { "\($0.name): \($0.steps.map(\.offset))" }
    #expect(
      offsets == [
        "First reveal: [0, 900, 1500, 2400]",
        "Service stamp: [0, 120, 200, 420]",
        "Vehicle switch: [0, 120, 200]",
        "Studio-Lift reveal: [0, 100, 360]",
        "Recap card advance: [0, 450]",
      ])
    #expect(MotionTimeline.serviceStamp.delay("numeral") == 0.2)
  }

  @Test func staggerIsCappedAtEightItems() {
    #expect(Stagger.delay(index: 0) == 0)
    #expect(Stagger.delay(index: 7) == Stagger.delay(index: 30))
    #expect(abs(Stagger.delay(index: 7) - 0.168) < 1e-9)
  }

  @Test func gestureCommitsOnTravelOrVelocity() {
    #expect(GestureCommit.direction(translation: 100, velocity: 0, travel: 400) == 0)
    #expect(GestureCommit.direction(translation: -130, velocity: 0, travel: 400) == -1)
    #expect(GestureCommit.direction(translation: 20, velocity: 700, travel: 400) == 1)
    #expect(GestureCommit.direction(translation: 150, velocity: -700, travel: 400) == 1, "a flick back does not reverse")
  }

  @Test func wheelTicksAreCappedAtTwelveASecond() {
    var limiter = HapticLimiter()
    let allowed = (0..<1000).count { limiter.allowTick(at: Double($0) / 1000) }
    #expect(allowed <= 12)
    #expect(allowed >= 11)
  }

  @Test(arguments: GarageSound.allCases) func everySoundExistsAndIsShort(sound: GarageSound) throws {
    let file = try AVAudioFile(forReading: #require(sound.url))
    #expect(Double(file.length) / file.fileFormat.sampleRate < 0.4)
  }

  @Test func soundIsOffByDefault() {
    #expect(UserDefaults.standard.object(forKey: FeedbackSettings.soundKey) == nil)
    #expect(!FeedbackSettings.soundEnabled)
  }
}
