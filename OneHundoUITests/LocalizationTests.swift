import ScreenTests
import XCTest

/// Every screen's visible text is
/// translatable (the template's shared
/// `LocalizationCheck`).
final class LocalizationTests: XCTestCase {
  /// Launches on `screen` with `arguments`.
  @MainActor
  private func launch(
    _ screen: ScreenID,
    _ arguments: [String]
  ) -> App {
    App.start(
      screen: screen,
      arguments: arguments
    )
  }

  override func setUp() {
    continueAfterFailure = true
  }

  /// Every screen in the app (`ScreenID`),
  /// each with its sample data, in one
  /// launch: the rest are shown with the
  /// app's hidden jump buttons, as a
  /// launch takes 10-15 s on CI's busy
  /// runners, and a failed jump fails its
  /// screen. The store error needs a store
  /// that failed at launch, so it gets its
  /// own.
  @MainActor
  func testEveryScreen() {
    let check = LocalizationCheck(
      // System-formatted text: dates (a
      // completed card's is its detail),
      // weekday letters, and the system's
      // own error description.
      systemIDs: [
        "attemptRow", "attemptDate",
        "errorDetails", "monthTitle",
        "weekday", "dayTitle", "cardDetail",
      ],
      // Calendar days ("day.5"): a date,
      // and the names of challenges logged
      // then (the sample Plank's stays as
      // typed).
      idPrefixes: ["day."],
      // Text the user typed (the sample
      // custom challenge's name).
      userText: ["Plank"],
      // The history chart: its axis labels
      // are system-formatted dates and
      // numbers.
      systemAreaIDs: ["historyChart"]
    )
    let jumped = ScreenID.allCases.filter {
      $0 != .storeError
    }
    check.run(jumped, launch: launch)
    check.run([.storeError], launch: launch)
  }
}
