import XCTest

final class DetailScreenTests: XCTestCase {
  override func setUp() {
    continueAfterFailure = false
  }

  @MainActor
  func testLogThenReplaceSameDay() {
    let app = App.show(.tabs)

    // Push-ups started 3 days ago at 8,
    // logged 10 yesterday: "Try 11 today".
    let pushUps = app.card("pushups")
    XCTAssertTrue(
      pushUps.appears(within: 10)
    )
    pushUps.tap()

    let log = app.button("logAttemptButton")
    let best = app.text("personalBestValue")
    let days = app.text("daysLoggedValue")
    let today = app.text("todayText")
    XCTAssertTrue(log.appears())
    XCTAssertEqual(
      today.label, "Try 11 today"
    )
    XCTAssertEqual(best.label, "10")
    XCTAssertEqual(days.label, "2")
    XCTAssertEqual(log.label, "Log attempt")

    // Log 13: prefilled with today's target
    // of 11, then + twice.
    log.tap()
    logCount(app, from: 11, to: 13)

    let title = app.text("logOutcomeTitle")
    XCTAssertTrue(title.appears())
    XCTAssertEqual(title.label, "Nice work!")
    let badge = app.text("newBestBadge")
    XCTAssertTrue(badge.exists)
    let done = app.button("logDoneButton")
    done.tap()

    XCTAssertTrue(
      app.text("Done: 13").appears()
    )
    XCTAssertEqual(best.label, "13")
    XCTAssertEqual(days.label, "3")
    XCTAssertEqual(log.label, "Edit today")

    // Logging again the same day replaces
    // today's count.
    log.tap()
    logCount(app, from: 13, to: 14)
    XCTAssertTrue(done.appears())
    done.tap()

    XCTAssertTrue(
      app.text("Done: 14").appears()
    )
    XCTAssertEqual(days.label, "3")

    // Back on the list, the card shows
    // today's count.
    let back = app.navigationBars.buttons
      .element(boundBy: 0)
    back.tap()
    XCTAssertTrue(pushUps.appears())
    let card = pushUps.label
    XCTAssertTrue(card.contains("14 / 100"))
    XCTAssertTrue(card.contains("Done: 14"))
  }

  @MainActor
  func testHistoryRowEditsAttempt() {
    let app = App.show(.tabs)

    // Push-ups has attempts of 8 (start) and
    // 10 (yesterday).
    let pushUps = app.card("pushups")
    XCTAssertTrue(
      pushUps.appears(within: 10)
    )
    pushUps.tap()

    let row = app.button("attemptRow")
      .firstMatch
    XCTAssertTrue(row.appears())
    row.tap()

    let sheet = app.bar("Edit attempt")
    XCTAssertTrue(sheet.appears())
    let field = app.field("logCount.field")
    XCTAssertEqual(field.textValue, "10")
    app.button("Cancel").tap()
    let log = app.button("logAttemptButton")
    XCTAssertTrue(log.appears())
  }

  @MainActor
  func testHistoryMenuEditsAndDeletes() {
    let app = App.show(.tabs)
    let pushUps = app.card("pushups")
    XCTAssertTrue(
      pushUps.appears(within: 10)
    )
    pushUps.tap()
    let row = app.button("attemptRow")
      .firstMatch
    XCTAssertTrue(row.appears())

    // Edit from the row's menu.
    pick("Edit", on: row, app)
    let sheet = app.bar("Edit attempt")
    XCTAssertTrue(sheet.appears())
    app.button("Cancel").tap()
    XCTAssertTrue(sheet.disappears())

    // Delete both attempts (8 and 10).
    pick("Delete", on: row, app)
    pick("Delete", on: row, app)
    let empty = app.text("No attempts yet")
    XCTAssertTrue(empty.appears())
  }

  /// Deleting the only entry that reached
  /// the goal (10) reopens the challenge.
  @MainActor
  func testDeletingWinReopens() {
    let app = App.show(.completedDetail)
    let row = app.button("attemptRow")
      .firstMatch
    XCTAssertTrue(row.appears(within: 10))
    let goal = app.button("newGoalButton")
    XCTAssertTrue(goal.exists)
    pick("Delete", on: row, app)
    let log = app.button("logAttemptButton")
    XCTAssertTrue(log.appears())
    XCTAssertFalse(goal.exists)
  }

  /// Below the history: the chart, and the
  /// form tips, closed until tapped.
  @MainActor
  func testChartAndTips() {
    let app = App.show(.tabs)
    let pushUps = app.card("pushups")
    XCTAssertTrue(
      pushUps.appears(within: 10)
    )
    pushUps.tap()
    let tips = app.button("Good form")
    let log = app.button("logAttemptButton")
    XCTAssertTrue(log.appears())
    app.swipeUp()
    XCTAssertTrue(tips.appears())
    let chart = app
      .descendants(matching: .any)
      .matching(identifier: "historyChart")
      .firstMatch
    XCTAssertTrue(chart.exists)
    let tip = app.text("""
      Hands just wider than your shoulders.
      """)
    XCTAssertFalse(tip.exists)
    tips.tap()
    XCTAssertTrue(tip.appears())
  }

  /// The log sheet says which challenge and
  /// target the number is for.
  @MainActor
  func testLogSheetNamesTarget() {
    let app = App.show(.logAttempt)
    let target = app.text("logTarget")
    XCTAssertTrue(target.appears(within: 10))
    XCTAssertEqual(target.label, "Target 11")
    let name = app.text("logName")
    XCTAssertEqual(name.label, "Push-ups")
  }

  /// Once today is logged (5), tomorrow's
  /// target shows under it.
  @MainActor
  func testTomorrowAfterLogging() {
    let app = App.show(.detailToday)
    let next = app.text("tomorrowText")
    XCTAssertTrue(next.appears(within: 10))
    XCTAssertEqual(
      next.label, "Try 6 tomorrow"
    )
  }

  /// The log sheet's day opens a calendar
  /// below it, and closes it again. The
  /// first tap is a quarter across the
  /// row, in the gap between "Date" and
  /// the day on any date: the middle is
  /// the day itself on a long date, and
  /// the gap took no tap (Jan 1, 2027).
  @MainActor
  func testDayOpensCalendar() {
    let app = App.show(.logAttempt)
    let day = app.button("logDate")
    XCTAssertTrue(day.appears(within: 10))
    let calendar = app.datePickers.firstMatch
    XCTAssertFalse(calendar.exists)
    let gap = CGVector(dx: 0.25, dy: 0.5)
    let spot = day
      .coordinate(withNormalizedOffset: gap)
    spot.tap()
    XCTAssertTrue(calendar.appears())
    day.tap()
    XCTAssertTrue(calendar.disappears())
  }

  /// Long-presses `row`, then taps `label`
  /// in its menu.
  @MainActor
  private func pick(
    _ label: String,
    on row: XCUIElement,
    _ app: XCUIApplication
  ) {
    let item = app.menuItem(
      label, on: row, ifTapped: app.editSheet
    )
    item.tap()
    // Wait for the menu to close, so the
    // next pick doesn't find this one.
    _ = item.disappears()
  }

  /// In the open Log attempt sheet: checks
  /// the count starts at `start`, taps + up
  /// to `end`, and saves.
  @MainActor
  private func logCount(
    _ app: XCUIApplication,
    from start: Int,
    to end: Int
  ) {
    let field = app.field("logCount.field")
    XCTAssertTrue(field.appears())
    XCTAssertEqual(
      field.textValue, "\(start)"
    )
    let plus = app.button("logCount.plus")
    for _ in start..<end { plus.tap() }
    XCTAssertEqual(field.textValue, "\(end)")
    app.button("logSaveButton").tap()
  }
}
