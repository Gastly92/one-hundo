import XCTest

/// A jump opens a screen afresh, within
/// the same launch, whatever was done on
/// the one before (`ScreenHost`,
/// `AppLaunch.reset`). Strict: a jump
/// that fails, fails here (`app.jump`),
/// with no launch in its place.
final class JumpTests: XCTestCase {
  /// With a challenge's screen open, a
  /// jump to the same screen shows the
  /// list again.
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
    app.jump(to: .tabs)
    XCTAssertTrue(pushUps.appears())
    XCTAssertFalse(opened.exists)
  }
}
