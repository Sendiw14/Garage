import XCTest

/// End-to-end checks of the Hero Slice on the simulator (evidence class S).
@MainActor
final class GarageUITests: XCTestCase {
  private let app = XCUIApplication()

  private func launch(_ arguments: String..., store: [String] = ["-GarageInMemory"]) {
    continueAfterFailure = false
    app.launchArguments = store + arguments + ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
    app.launch()
    XCTAssertTrue(numeral.waitForExistence(timeout: 20) || arguments.contains("-GarageNoSeed"))
  }

  private var numeral: XCUIElement { app.buttons["hero.numeral"] }
  private var vehicleName: XCUIElement { app.staticTexts["hero.name"] }

  private func quickAdd(_ item: String) {
    app.buttons["quickAdd"].tap()
    app.buttons[item].tap()
  }

  private func typeReading(_ value: String) {
    quickAdd("Update odometer")
    app.buttons["odometer.typeToggle"].tap()
    let field = app.textFields["odometer.field"]
    XCTAssertTrue(field.waitForExistence(timeout: 5))
    field.tap()
    field.press(forDuration: 1.2)
    app.menuItems["Select All"].tap()
    field.typeText(value)
  }

  func testHeroShowsTheEarliestDueItem() {
    launch()
    XCTAssertEqual(numeral.label, "800 kilometers to Oil change.")
    XCTAssertEqual(vehicleName.label, "Daily")
    XCTAssertTrue(app.staticTexts["Sample data"].exists)
  }

  /// Plan 5.5: thirty seconds of rapid switching leaves no stale value.
  func testRapidVehicleSwitchingStaysConsistent() {
    launch()
    let drawing = app.otherElements["hero.drawing"].firstMatch
    let expected = ["Daily": "800 kilometers to Oil change.", "Weekend": "Annual inspection is"]
    let end = Date().addingTimeInterval(30)
    var switches = 0
    while Date() < end {
      let before = vehicleName.label
      if before == "Daily" { drawing.swipeLeft(velocity: .fast) } else { drawing.swipeRight(velocity: .fast) }
      let name = vehicleName.label
      XCTAssertNotEqual(name, before, "swipe \(switches) did not switch")
      XCTAssertTrue(numeral.label.hasPrefix(expected[name]!), "\(name) shows \(numeral.label)")
      switches += 1
    }
    XCTAssertGreaterThan(switches, 5)
  }

  func testPickerSwitchesVehicle() {
    launch()
    app.buttons["vehicle.picker"].tap()
    app.buttons["Weekend"].tap()
    XCTAssertEqual(vehicleName.label, "Weekend")
    XCTAssertTrue(numeral.label.hasPrefix("Annual inspection is"), numeral.label)
  }

  /// Plan 14.2, destructive pending: unsaved changes are never dropped without asking.
  func testCancellingAChangedReadingAsksFirst() {
    launch()
    typeReading("45700")
    app.navigationBars.buttons["Cancel"].tap()
    let discard = app.buttons["Discard reading"]
    XCTAssertTrue(discard.waitForExistence(timeout: 5))
    XCTAssertTrue(app.textFields["odometer.field"].exists, "the sheet stays until the choice is made")
    discard.tap()
    XCTAssertTrue(app.textFields["odometer.field"].waitForNonExistence(timeout: 5))
    XCTAssertEqual(numeral.label, "800 kilometers to Oil change.")
  }

  func testTypedOdometerReadingUpdatesTheNumeral() {
    launch()
    typeReading("45700")
    app.buttons["odometer.save"].tap()
    XCTAssertTrue(numeral.waitForExistence(timeout: 5))
    let updated = NSPredicate(format: "label == %@", "710 kilometers to Oil change.")
    wait(for: [expectation(for: updated, evaluatedWith: numeral)], timeout: 5)
  }

  func testLowerReadingNeedsAChoiceAndAReason() {
    launch()
    typeReading("120")
    let save = app.buttons["odometer.save"]
    XCTAssertFalse(save.isEnabled)
    app.buttons["The odometer was replaced"].tap()
    XCTAssertFalse(save.isEnabled, "a reason is required")
    let field = app.textFields["odometer.reason"]
    let reason = field.exists ? field : app.textViews["odometer.reason"]
    reason.tap()
    reason.typeText("New cluster")
    XCTAssertTrue(save.isEnabled)
  }

  func testWheelTurnsWithADrag() {
    launch()
    quickAdd("Update odometer")
    let wheel = app.otherElements["odometer.wheel"].firstMatch
    XCTAssertTrue(wheel.waitForExistence(timeout: 5))
    let before = wheel.value as? String
    // The sixth of seven wheels is the units digit.
    let start = wheel.coordinate(withNormalizedOffset: CGVector(dx: 11.0 / 14.0, dy: 0.6))
    start.press(forDuration: 0.05, thenDragTo: start.withOffset(CGVector(dx: 0, dy: -50)))
    XCTAssertNotEqual(wheel.value as? String, before)
  }

  func testSavingAServiceShowsTheStampThenTheNewNumeral() {
    launch()
    numeral.tap()
    app.buttons["service.save"].tap()
    XCTAssertTrue(app.descendants(matching: .any)["service.stamp"].waitForExistence(timeout: 5))
    app.buttons["service.done"].tap()
    XCTAssertTrue(numeral.waitForExistence(timeout: 5))
    XCTAssertTrue(numeral.label.hasSuffix("days to Battery check."), numeral.label)
  }

  func testReduceMotionPathCompletesTheSameFlow() {
    launch("-GarageReduceMotion")
    app.buttons["vehicle.picker"].tap()
    app.buttons["Weekend"].tap()
    numeral.tap()
    app.buttons["service.save"].tap()
    XCTAssertTrue(app.descendants(matching: .any)["service.stamp"].waitForExistence(timeout: 5))
  }

  func testFailedWriteShowsRetryAndNoStamp() {
    launch("-GarageFailWrites")
    numeral.tap()
    app.buttons["service.save"].tap()
    XCTAssertTrue(app.descendants(matching: .any)["service.failure"].waitForExistence(timeout: 5))
    XCTAssertEqual(app.buttons["service.save"].label, "Retry")
    XCTAssertFalse(app.descendants(matching: .any)["service.stamp"].exists)
  }

  // MARK: Kill during save (plan 5.7)

  private var firstRecord: XCUIElement { app.descendants(matching: .any)["record.row"].firstMatch }

  private func saveServiceAndDie(_ fault: String) {
    launch(fault, store: ["-GarageResetStore"])
    numeral.tap()
    let notes = app.textFields["service.notes"].exists ? app.textFields["service.notes"] : app.textViews["service.notes"]
    if !notes.exists { app.swipeUp() }
    notes.tap()
    notes.typeText("Killed mid-save")
    app.buttons["service.save"].tap()
    XCTAssertTrue(app.wait(for: .notRunning, timeout: 10))
    launch(store: [])
    app.swipeUp()
    XCTAssertTrue(firstRecord.waitForExistence(timeout: 5))
  }

  func testKillBeforeTheWriteLeavesNeitherRecordNorStamp() {
    saveServiceAndDie("-GarageCrashBeforeSave")
    XCTAssertFalse(firstRecord.label.contains("Killed mid-save"), firstRecord.label)
  }

  func testKillAfterTheWriteKeepsRecordAndStamp() {
    saveServiceAndDie("-GarageCrashAfterSave")
    XCTAssertTrue(firstRecord.label.contains("Killed mid-save"), firstRecord.label)
    XCTAssertTrue(firstRecord.label.contains("Stamped"), firstRecord.label)
  }

  // MARK: Accessibility audit

  func testAccessibilityAudit() throws {
    launch()
    continueAfterFailure = true
    try audit("GA01")
    // Again with the records clear of the floating button.
    app.swipeUp()
    try audit("GA01-scrolled")
    app.swipeDown()
    quickAdd("Update odometer")
    XCTAssertTrue(app.buttons["odometer.save"].waitForExistence(timeout: 5))
    try audit("CA11")
    app.buttons["Cancel"].tap()
    numeral.tap()
    XCTAssertTrue(app.buttons["service.save"].waitForExistence(timeout: 5))
    try audit("CA08")
  }

  /// Navigation bar buttons do not scale by design; iOS shows them in the Large Content Viewer.
  private static let systemBarButtons: Set<String> = ["Cancel", "Save", "Vehicles"]

  /// Every issue fails the test unless it is listed here and in `docs/TRACEABILITY.md` (R12).
  private func isDocumented(_ issue: XCUIAccessibilityAuditIssue, under floating: CGRect) -> Bool {
    switch issue.auditType {
    case .dynamicType: Self.systemBarButtons.contains(issue.element?.label ?? "")
    // Audit false positive on bar glass: ink Cancel and Save measure 16.6 to 1 in screenshots.
    // Or text at rest in the floating quick add strip; it is audited again after scrolling.
    case .contrast:
      ["Cancel", "Save"].contains(issue.element?.label ?? "")
        || issue.element.map { floating.intersects($0.frame) } == true
    default: false
    }
  }

  private func audit(_ screen: String) throws {
    var found: [String] = []
    var failures: [String] = []
    // The strip from the top of the floating button to the bottom of the screen.
    let button = app.buttons["quickAdd"]
    let window = app.windows.firstMatch.frame
    let floating =
      button.exists && button.isHittable
      ? CGRect(x: 0, y: button.frame.minY, width: window.width, height: window.height - button.frame.minY)
      : .null
    try app.performAccessibilityAudit { issue in
      let element = issue.element
      let line = "\(screen): \(issue.compactDescription) | \(element?.label ?? "no element")"
        + " | \(element?.identifier ?? "") | \(element.map { "\($0.frame)" } ?? "")"
      let documented = self.isDocumented(issue, under: floating)
      found.append(documented ? "\(line) | documented" : line)
      if !documented { failures.append(line) }
      return true
    }
    let note = XCTAttachment(string: found.joined(separator: "\n"))
    note.name = "audit-\(screen).txt"
    note.lifetime = .keepAlways
    add(note)
    found.forEach { print("AUDIT \($0)") }
    XCTAssertTrue(failures.isEmpty, "\n" + failures.joined(separator: "\n"))
  }

  /// The largest text size once squeezed the drawing to nothing and pushed the name under the bar.
  func testLargestTextKeepsTheDrawingAndTheName() {
    launch("-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL")
    let drawing = app.otherElements["hero.drawing"].firstMatch
    // Full width at the drawing's 8 to 3 proportion is about 139 pt.
    XCTAssertGreaterThanOrEqual(drawing.frame.height, 130)
    XCTAssertGreaterThanOrEqual(vehicleName.frame.minY, app.buttons["vehicle.picker"].frame.maxY)
  }

  func testEmptyGarage() {
    app.launchArguments = ["-GarageInMemory", "-GarageNoSeed"]
    app.launch()
    XCTAssertTrue(app.staticTexts["No vehicles yet"].waitForExistence(timeout: 20))
  }
}
