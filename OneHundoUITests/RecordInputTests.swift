import XCTest

@MainActor
final class RecordInputTests: XCTestCase {
  private func clear(
    _ field: XCUIElement, in app: App
  ) {
    XCTAssertTrue(field.appears())
    let end = CGVector(dx: 0.95, dy: 0.5)
    let spot = field.coordinate(
      withNormalizedOffset: end
    )
    app.focus(field) { _ in spot.tap() }
    let key = XCUIKeyboardKey.delete.rawValue
    field.typeText(
      String(repeating: key, count: 4)
    )
  }

  func testReplacementTracksInput() {
    let app = App.show(.logReplace)
    let save = app.button("logSaveButton")
    XCTAssertTrue(save.appears())
    XCTAssertEqual(save.label, "Replace")
    let field = app.field("logCount.field")
    let note = app.text("replaceNote")
    clear(field, in: app)
    XCTAssertFalse(save.isEnabled)
    XCTAssertFalse(note.exists)
    field.typeText("16")
    XCTAssertTrue(note.appears())
    let prompt = note.label
    XCTAssertTrue(
      prompt.contains("Replace 20 with 16")
    )
    save.tap()
    XCTAssertTrue(
      app.text("logOutcomeTitle").appears()
    )
  }

  func testEmptyLogAndExplicitZero() {
    let app = App.show(.logAttempt)
    let field = app.field("logCount.field")
    let save = app.button("logSaveButton")
    clear(field, in: app)
    XCTAssertFalse(save.isEnabled)
    field.typeText("0")
    XCTAssertTrue(save.isEnabled)
    XCTAssertEqual(field.textValue, "0")
  }

  func testTestAndGoalRequireNumbers() {
    let app = App.show(.enrollTest)
    let next = app.button("enrollNext")
    let test = app.field("testCount.field")
    clear(test, in: app)
    XCTAssertFalse(next.isEnabled)
    app.button("testCount.plus").tap()
    XCTAssertTrue(next.isEnabled)
    next.tap()
    clear(app.field("goal.field"), in: app)
    XCTAssertFalse(next.isEnabled)
    app.button("goalChoice.100").tap()
    XCTAssertTrue(next.isEnabled)
    XCTAssertEqual(
      app.field("goal.field").textValue,
      "100"
    )
  }

  func testCustomNeedsTestCount() {
    let app = App.show(.customChallenge)
    let name = app.field("customName")
    XCTAssertTrue(name.appears())
    app.focus(name)
    name.typeText("Plank\n")
    let start = app.button("customStart")
    XCTAssertTrue(start.isEnabled)
    let test = app.field("testCount.field")
    clear(test, in: app)
    XCTAssertFalse(start.isEnabled)
    test.typeText("0")
    XCTAssertTrue(start.isEnabled)
  }

  func testSettingsAndNewGoal() {
    let app = App.show(.challengeSettings)
    clear(app.field("goal.field"), in: app)
    let save = app.button("settingsSave")
    XCTAssertFalse(save.isEnabled)
    app.button("goalChoice.100").tap()
    XCTAssertTrue(save.isEnabled)
    let more = App.show(.newGoal)
    let goal = more.field("newGoal.field")
    clear(goal, in: more)
    XCTAssertFalse(
      more.button("keepGoing").isEnabled
    )
  }

  func testLowerGoalAfterRetry() {
    let app = App.start(
      screen: .challengeSettings,
      arguments: ["-failFirstSave"]
    )
    let field = app.field("goal.field")
    clear(field, in: app)
    field.typeText("10")
    app.button("settingsSave").tap()
    let retry = app.buttons["Retry"]
    XCTAssertTrue(retry.appears())
    let title = app.text("logOutcomeTitle")
    XCTAssertFalse(title.exists)
    retry.tap()
    XCTAssertTrue(title.appears())
    XCTAssertEqual(
      title.label, "Goal reached!"
    )
    XCTAssertTrue(
      app.button("setNewGoal").exists
    )
  }

  func testCancelKeepsEditedCount() {
    let app = App.start(
      screen: .editAttempt,
      arguments: ["-failFirstSave"]
    )
    let field = app.field("logCount.field")
    XCTAssertTrue(field.appears())
    app.button("logCount.plus").tap()
    let typed = field.textValue
    app.button("logSaveButton").tap()
    let alert = app.alerts.firstMatch
    XCTAssertTrue(alert.appears())
    alert.buttons["Cancel"].tap()
    XCTAssertTrue(alert.disappears())
    XCTAssertEqual(field.textValue, typed)
    XCTAssertFalse(
      app.text("logOutcomeTitle").exists
    )
  }

  func testFailedLogRetries() {
    let app = App.start(
      screen: .logAttempt,
      arguments: ["-failFirstSave"]
    )
    let field = app.field("logCount.field")
    XCTAssertTrue(field.appears())
    app.button("logCount.plus").tap()
    app.button("logSaveButton").tap()
    let retry = app.buttons["Retry"]
    XCTAssertTrue(retry.appears())
    let result = app.text("logOutcomeTitle")
    XCTAssertFalse(result.exists)
    retry.tap()
    XCTAssertTrue(result.appears())
  }
}
