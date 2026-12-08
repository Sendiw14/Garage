import XCTest

/// E2E27: a second gesture at 25, 50 and 75 percent of each built sequence must leave a correct end
/// state with no stale value (plan 6.8). Sequences run eight times slower so the points are real.
/// The Studio-Lift and recap sequences do not exist yet.
@MainActor
final class InterruptionTests: XCTestCase {
  private static let pace = 8.0
  private static let points = [0.25, 0.5, 0.75]
  private let app = XCUIApplication()

  private var numeral: XCUIElement { app.buttons["hero.numeral"] }
  private var drawing: XCUIElement { app.otherElements["hero.drawing"].firstMatch }
  private var vehicleName: XCUIElement { app.staticTexts["hero.name"] }

  private func launch() {
    continueAfterFailure = false
    app.launchArguments = [
      "-GarageInMemory", "-garage.motionScale", "\(Int(Self.pace))", "-AppleLanguages", "(en)", "-AppleLocale", "en_US",
    ]
    app.launch()
    XCTAssertTrue(numeral.waitForExistence(timeout: 20))
  }

  private func pause(_ seconds: Double) {
    _ = XCTWaiter.wait(for: [XCTestExpectation(description: "part way")], timeout: seconds)
  }

  /// Runs `gesture` at `point` of a sequence that lasts `length` seconds at normal speed, and proves
  /// the gesture really finished before the sequence did.
  private func interrupt(_ length: Double, at point: Double, since start: Date, with gesture: () -> Void) {
    let slowed = length * Self.pace
    pause(slowed * point - Date().timeIntervalSince(start))
    gesture()
    XCTAssertLessThan(Date().timeIntervalSince(start), slowed, "the gesture at \(point) arrived after the sequence")
  }

  private func assertShows(_ vehicle: String, file: StaticString = #filePath, line: UInt = #line) {
    let (body, next) =
      vehicle == "Daily" ? ("hatchback", "800 kilometers to Oil change.") : ("sedan", "Annual inspection is")
    XCTAssertEqual(vehicleName.label, vehicle, file: file, line: line)
    XCTAssertTrue(numeral.label.hasPrefix(next), numeral.label, file: file, line: line)
    XCTAssertTrue(drawing.label.hasPrefix("Body type \(body)."), drawing.label, file: file, line: line)
  }

  /// Draw 900 ms.
  func testSwipeDuringTheFirstDraw() {
    for point in Self.points {
      launch()
      let start = Date()
      interrupt(0.9, at: point, since: start) { drawing.swipeLeft(velocity: .fast) }
      assertShows("Weekend")
      app.terminate()
    }
  }

  /// Incoming draw starts at 120 ms and lasts 450 ms.
  func testSwipeBackDuringAVehicleSwitch() {
    launch()
    for point in Self.points {
      drawing.swipeLeft(velocity: .fast)
      let start = Date()
      interrupt(0.57, at: point, since: start) { drawing.swipeRight(velocity: .fast) }
      pause(0.57 * Self.pace)
      assertShows("Daily")
    }
  }

  /// Stamp settles over 450 ms; the numeral follows at 200 ms.
  func testLeavingDuringTheServiceStamp() {
    for point in Self.points {
      launch()
      numeral.tap()
      app.buttons["service.save"].tap()
      XCTAssertTrue(app.descendants(matching: .any)["service.stamp"].waitForExistence(timeout: 5))
      let start = Date()
      interrupt(0.55, at: point, since: start) { app.buttons["service.done"].tap() }
      XCTAssertTrue(numeral.waitForExistence(timeout: 5))
      XCTAssertTrue(numeral.label.hasSuffix("days to Battery check."), numeral.label)
      XCTAssertEqual(vehicleName.label, "Daily")
      app.terminate()
    }
  }
}
