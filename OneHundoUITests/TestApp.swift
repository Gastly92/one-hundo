import ScreenTests
import XCTest

/// The app under test.
typealias App = XCUIApplication

extension XCUIApplication {
  /// US English and UTC, whatever the
  /// simulator is set to, so dates and
  /// numbers read the same on every runner
  /// (the scheme sets the same for unit and
  /// snapshot tests in `project.yml`).
  static let fixedRegion = [
    "-AppleLanguages", "(en)",
    "-AppleLocale", "en_US",
  ]

  /// Launches the app for a UI test with a
  /// fresh in-memory store, optionally
  /// filled with sample challenges.
  @MainActor
  static func start(
    seeded: Bool = false,
    arguments: [String] = []
  ) -> XCUIApplication {
    let app = XCUIApplication()
    let seed = seeded
      ? ["-seedSampleData"] : []
    app.launchArguments = ["-uiTesting"]
      + fixedRegion + seed + arguments
    app.launchEnvironment["TZ"] = "UTC"
    // This launch replaces the app `show`
    // jumps within.
    ScreenJumping.forget()
    app.launch()
    return app
  }

  /// Launches straight into one screen (see
  /// `ScreenID` and the app's `ScreenHost`).
  @MainActor
  static func start(
    screen: ScreenID,
    arguments: [String] = []
  ) -> XCUIApplication {
    let show = [
      "-showScreen", screen.rawValue,
    ]
    return start(arguments: show + arguments)
  }

  /// Shows `screen` with its sample data,
  /// as a launch on it would: by a jump in
  /// the app an earlier `show` launched (a
  /// launch takes 10-15 s on CI), or with
  /// a new launch when there's none or the
  /// jump fails, which is logged (the
  /// template's `ScreenJumping`).
  @MainActor
  static func show(
    _ screen: ScreenID
  ) -> XCUIApplication {
    ScreenJumping.show(screen.rawValue) {
      start(
        screen: screen,
        arguments: ScreenJumping.arguments
      )
    }
  }

  /// Shows `screen` as `show` does, but
  /// only by a jump within `app`, for
  /// tests of the jump itself: fails when
  /// the jump failed and `show` launched
  /// the app instead, as a launch's count
  /// of jumps starts again at 0.
  @MainActor
  @discardableResult
  static func jump(
    to screen: ScreenID,
    in app: XCUIApplication,
    file: StaticString = #filePath,
    line: UInt = #line
  ) -> XCUIApplication {
    let before = app.jumps ?? 0
    let shown = show(screen)
    XCTAssertEqual(
      shown.jumps,
      before + 1,
      "No jump to \(screen.rawValue)",
      file: file,
      line: line
    )
    return shown
  }

  /// The jumps so far in this launch,
  /// from the hidden jump toggle (its
  /// value: "tabs 2"), or nil without it.
  @MainActor
  var jumps: Int? {
    let toggle = buttons["jumps"]
    guard toggle.exists,
      let value = toggle.value as? String,
      let count = value
        .split(separator: " ").last
    else { return nil }
    return Int(count)
  }

  /// A static text, by label or identifier.
  @MainActor
  func text(_ id: String) -> XCUIElement {
    staticTexts[id]
  }

  /// A button, by label or identifier.
  @MainActor
  func button(_ id: String) -> XCUIElement {
    buttons[id]
  }

  /// A text field, by identifier.
  @MainActor
  func field(_ id: String) -> XCUIElement {
    textFields[id]
  }

  /// A challenge card on the list, by its
  /// built-in id (e.g. "pushups"). Its label
  /// holds all of the card's text.
  @MainActor
  func card(_ id: String) -> XCUIElement {
    buttons["card.\(id)"]
  }

  /// A navigation bar, by title.
  @MainActor
  func bar(_ id: String) -> XCUIElement {
    navigationBars[id]
  }

  /// Presses after the first, at most, each
  /// only when the one before was read as a
  /// tap.
  static let stallRetries = 2

  /// Long-presses `element` and returns its
  /// menu's `label` item, which must appear.
  ///
  /// CI's free runners (3 cores, no GPU)
  /// sometimes stall for a few seconds, and
  /// a press held during a stall reaches the
  /// app as a tap: no menu, and the tap's
  /// own screen opens. Only that case, the
  /// menu missing and `tapped.opens` shown,
  /// gets another press (up to
  /// `stallRetries`), after closing it.
  /// Anything else is a real failure.
  /// `press` lets a test make the first
  /// press a tap, to check this path.
  @MainActor
  func menuItem(
    _ label: String,
    on element: XCUIElement,
    ifTapped tapped: Tapped,
    press: Press = {
      $0.press(forDuration: 1.5)
    }
  ) -> XCUIElement {
    let item = buttons[label].firstMatch
    press(element)
    for _ in 0..<Self.stallRetries {
      if isMenu(item, not: tapped) {
        return item
      }
      XCTAssertTrue(
        tapped.opens.appears(),
        "No menu, and no sign of a tap"
      )
      // Not `element`'s name: it's off
      // screen now, and reading it would
      // fail.
      print("""
        Long-press read as a tap (app \
        stalled): closing what it opened \
        and pressing again.
        """)
      tapped.close()
      let closed = tapped.opens.disappears()
      XCTAssertTrue(closed)
      element.press(forDuration: 1.5)
    }
    XCTAssertTrue(
      isMenu(item, not: tapped),
      "Every press was read as a tap"
    )
    return item
  }

  /// Taps `field` (`by` says how) and
  /// waits for the keyboard, which typing
  /// needs.
  ///
  /// A tap during a CI stall (see
  /// `menuItem`) can be lost: no keyboard,
  /// and typing fails ("Neither element nor
  /// any descendant has keyboard focus").
  /// Only that sign, the keyboard missing,
  /// gets another tap (up to
  /// `stallRetries`). `missFirst` skips
  /// the first tap, so a test can check
  /// this path.
  @MainActor
  func focus(
    _ field: XCUIElement,
    missFirst: Bool = false,
    by tap: Press = { $0.tap() }
  ) {
    let keys = keyboards.firstMatch
    if !missFirst { tap(field) }
    for _ in 0..<Self.stallRetries {
      if keys.appears() {
        return
      }
      print("""
        Tap on a field lost (app \
        stalled): tapping again.
        """)
      tap(field)
    }
    XCTAssertTrue(
      keys.appears(),
      "Every tap on the field was lost"
    )
  }

  /// Whether `item` is in the menu. The
  /// screen a tap opens can have a button
  /// with the same label (the challenge
  /// screen's Log attempt), so it counts
  /// only while that screen isn't open.
  @MainActor
  private func isMenu(
    _ item: XCUIElement,
    not tapped: Tapped
  ) -> Bool {
    item.appears() && !tapped.opens.exists
  }

  /// A card read as a tap: its challenge
  /// screen, closed with Back.
  @MainActor
  func screen(_ title: String) -> Tapped {
    let back = navigationBars.buttons
      .element(boundBy: 0)
    return Tapped(opens: bar(title)) {
      back.tap()
    }
  }

  /// A history row read as a tap: the Edit
  /// attempt sheet, closed with Cancel.
  @MainActor
  var editSheet: Tapped {
    let cancel = button("Cancel")
    let sheet = bar("Edit attempt")
    return Tapped(opens: sheet) {
      cancel.tap()
    }
  }
}

/// How a test presses an element.
typealias Press = @MainActor (XCUIElement)
  -> Void

/// What a press opens if the app reads it as
/// a tap, and how to close it again.
struct Tapped {
  let opens: XCUIElement
  let close: @MainActor () -> Void
}

extension XCUIElement {
  /// Waits up to `seconds` for the element
  /// to exist.
  @MainActor
  func appears(
    within seconds: TimeInterval = 5
  ) -> Bool {
    waitForExistence(timeout: seconds)
  }

  /// Waits up to `seconds` for the element
  /// to go away.
  @MainActor
  func disappears(
    within seconds: TimeInterval = 5
  ) -> Bool {
    waitForNonExistence(timeout: seconds)
  }

  /// A text field's current text.
  @MainActor
  var textValue: String? { value as? String }
}
