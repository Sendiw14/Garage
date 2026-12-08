import XCTest

/// Captures every changed screen for review. The appearance and text size come from the simulator.
@MainActor
final class ScreenshotTests: XCTestCase {
  private let app = XCUIApplication()

  private func shot(_ name: String) {
    // Let entrance animations finish.
    _ = XCTWaiter.wait(for: [XCTestExpectation(description: "settle")], timeout: 2)
    let attachment = XCTAttachment(screenshot: app.screenshot())
    attachment.name = name
    attachment.lifetime = .keepAlways
    add(attachment)
  }

  func testCaptureScreens() {
    app.launchArguments = ["-GarageInMemory", "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
    app.launch()
    let numeral = app.buttons["hero.numeral"]
    XCTAssertTrue(numeral.waitForExistence(timeout: 20))
    shot("ga01-daily")
    app.swipeUp()
    shot("ga01-daily-lower")
    app.swipeDown()
    app.buttons["vehicle.picker"].tap()
    app.buttons["Weekend"].tap()
    shot("ga01-weekend-overdue")

    app.buttons["quickAdd"].tap()
    shot("ga01-quick-add")
    app.buttons["Update odometer"].tap()
    XCTAssertTrue(app.buttons["odometer.save"].waitForExistence(timeout: 5))
    shot("ca11-wheel")
    app.buttons["odometer.typeToggle"].tap()
    let field = app.textFields["odometer.field"]
    field.tap()
    field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 10) + "100")
    shot("ca11-lower-reading")
    app.buttons["Cancel"].tap()
    if app.buttons["Discard reading"].waitForExistence(timeout: 2) { app.buttons["Discard reading"].tap() }

    XCTAssertTrue(numeral.waitForExistence(timeout: 5))
    numeral.tap()
    XCTAssertTrue(app.buttons["service.save"].waitForExistence(timeout: 5))
    shot("ca08-form")
    app.buttons["service.save"].tap()
    XCTAssertTrue(app.descendants(matching: .any)["service.stamp"].waitForExistence(timeout: 5))
    shot("ca08-stamp")
  }
}
