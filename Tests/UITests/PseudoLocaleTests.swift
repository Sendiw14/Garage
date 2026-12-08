import XCTest

/// Pseudolocalization and right-to-left runs (plan 15.2): doubled strings and a mirrored layout must
/// still leave every main control on screen and usable.
@MainActor
final class PseudoLocaleTests: XCTestCase {
  private let app = XCUIApplication()

  func testDoubledStringsKeepEveryControlUsable() {
    walk("double", arguments: ["-NSDoubleLocalizedStrings", "YES"])
  }

  func testRightToLeftKeepsEveryControlUsable() {
    walk("rtl", arguments: ["-AppleTextDirection", "YES", "-NSForceRightToLeftWritingDirection", "YES"])
  }

  private func walk(_ name: String, arguments: [String]) {
    continueAfterFailure = false
    app.launchArguments = ["-GarageInMemory", "-AppleLanguages", "(en)", "-AppleLocale", "en_US"] + arguments
    app.launch()
    let numeral = app.buttons["hero.numeral"]
    XCTAssertTrue(numeral.waitForExistence(timeout: 20))
    assertOnScreen(app.buttons["vehicle.picker"], app.buttons["quickAdd"], app.staticTexts["hero.name"], numeral)
    shot("\(name)-ga01")

    app.buttons["quickAdd"].tap()
    app.buttons["quickAdd.odometer"].tap()
    XCTAssertTrue(app.buttons["odometer.save"].waitForExistence(timeout: 5))
    assertOnScreen(app.buttons["odometer.save"], app.buttons["odometer.typeToggle"])
    shot("\(name)-ca11")
    app.navigationBars.buttons.element(boundBy: 0).tap()

    XCTAssertTrue(numeral.waitForExistence(timeout: 5))
    numeral.tap()
    XCTAssertTrue(app.buttons["service.save"].waitForExistence(timeout: 5))
    assertOnScreen(app.buttons["service.save"])
    shot("\(name)-ca08")
  }

  private func assertOnScreen(_ elements: XCUIElement...) {
    let screen = app.windows.firstMatch.frame
    for element in elements {
      XCTAssertTrue(element.isHittable, "\(element) cannot be tapped")
      XCTAssertTrue(screen.contains(element.frame), "\(element) leaves the screen: \(element.frame)")
    }
  }

  private func shot(_ name: String) {
    _ = XCTWaiter.wait(for: [XCTestExpectation(description: "settle")], timeout: 2)
    let attachment = XCTAttachment(screenshot: app.screenshot())
    attachment.name = name
    attachment.lifetime = .keepAlways
    add(attachment)
  }
}
