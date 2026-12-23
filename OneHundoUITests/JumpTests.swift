import ScreenTests
import XCTest

/// A jump opens a screen afresh, within
/// the same launch, whatever was done on
/// the one before (`ScreenHost`,
/// `AppLaunch.reset`). Strict: a jump
/// that failed, with the app launched
/// again instead, fails here (`App.jump`).
final class JumpTests: XCTestCase {
  /// With a challenge's screen open, a
  /// jump to the same screen shows the
  /// list again, and counts as one more
  /// jump.
  @MainActor
  func testJumpStartsAfresh() {
    let app = App.show(.tabs)
    let pushUps = app.card("pushups")
    XCTAssertTrue(
      pushUps.appears(within: 10)
    )
    pushUps.tap()
    let opened = app.bar("Push-ups")
    XCTAssertTrue(opened.appears())
    let again = App.jump(
      to: .tabs, in: app
    )
    XCTAssertTrue(
      again.card("pushups").appears()
    )
    XCTAssertFalse(opened.exists)
  }

  /// A launch isn't taken for a jump:
  /// with the app forgotten, `show`
  /// launches it again, as it does when
  /// a jump fails, and `App.jump` fails.
  @MainActor
  func testLaunchIsNoJump() {
    let app = App.show(.tabsEmpty)
    ScreenJumping.forget()
    XCTExpectFailure("A launch, no jump") {
      let shown = App.jump(
        to: .tabs, in: app
      )
      XCTAssertEqual(shown.jumps, 0)
    }
  }
}
