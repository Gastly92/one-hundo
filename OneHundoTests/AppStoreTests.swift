@testable import OneHundo
import Posters
import SwiftData
import SwiftUI
import XCTest

/// The App Store screenshots
/// (`AppStoreShots`): seven screens (one in
/// dark mode) on a 6.9-inch iPhone, saved
/// at the large and medium sizes, and on
/// the iPhone Duo's inner screen, with a
/// month of sample training (`Showcase`).
/// Recorded and compared like
/// `SnapshotTests`; the images
/// in `__Snapshots__/AppStoreTests/` are the
/// ones to upload (docs/APPSTORE.md).
@MainActor
final class AppStoreTests: XCTestCase {
  /// Noon, Jan 28 2026, UTC: late in the
  /// month, so the calendar is full.
  private static let now = Date(
    timeIntervalSince1970: 1_769_601_600
  )

  /// Kept for the whole run (see
  /// `SnapshotTests.stores`).
  private static var stores: [ModelContainer]
    = []

  /// The icon's gradient (#8B2CF5 into
  /// #00B4F0), violet at the top so white
  /// text on it is easy to read.
  private static let colors = [
    Color(
      red: 0.545, green: 0.173, blue: 0.961
    ),
    Color(red: 0, green: 0.706, blue: 0.941),
  ]

  /// The screenshots, in the listing's
  /// order. Search results show the first
  /// three, so they show three different
  /// things: progress, the habit, variety.
  private func shots() throws -> [Shot] {
    [
      Shot(
        name: "1-challenge",
        caption: "One more than last time",
        view: try page(.challengeDetail)
      ),
      Shot(
        name: "2-calendar",
        caption: "Every day you trained",
        view: try page(.calendar)
      ),
      Shot(
        name: "3-list",
        caption:
          "Get to 100,\none day at a time",
        view: try page(.tabs)
      ),
      Shot(
        name: "4-plan",
        caption: "Set your goal and pace",
        view: try page(.enrollGoal)
      ),
      Shot(
        name: "5-log",
        caption: "Log what you actually did",
        view: try page(.logAttempt)
      ),
      Shot(
        name: "6-goal",
        caption:
          "Reach 100, then aim higher",
        view: try page(.goalReached)
      ),
      Shot(
        name: "7-dark",
        caption:
          "Light or dark, your choice",
        view: try page(.challengeDetail),
        dark: true
      ),
    ]
  }

  func testScreenshots() throws {
    guard try SnapshotOS.matches() else {
      return
    }
    try AppStoreShots.check(
      try shots(),
      colors: Self.colors
    )
  }

  /// A poster that couldn't be drawn fails
  /// the test, and what stands in for it
  /// is never kept as the image.
  func testUndrawnPosterFails() throws {
    let png = FileManager.default
      .temporaryDirectory
      .appending(path: "undrawn.png")
    let size = try XCTUnwrap(
      PosterSize.all.first
    )
    try XCTExpectFailure("No poster") {
      let image = AppStoreShots.drawn(nil)
      try XCTUnwrap(image.pngData())
        .write(to: png)
      try AppStoreShots.verify(
        "undrawn",
        at: png,
        size: size
      )
    }
    XCTAssertFalse(
      FileManager.default.fileExists(
        atPath: png.path
      )
    )
  }

  /// The screen as `ScreenHost` shows it,
  /// with the showcase data, on the fixed
  /// day.
  private func page(
    _ screen: ScreenID
  ) throws -> some View {
    let store = try AppStore.open(
      inMemory: true
    )
    Self.stores.append(store)
    Showcase.insert(
      into: store.mainContext,
      now: Self.now
    )
    return ScreenHost(screen: screen)
      .modelContainer(store)
      .environment(\.now, Self.now)
      .transaction { $0.animation = nil }
  }
}
