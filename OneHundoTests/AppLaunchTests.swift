@testable import OneHundo
import SwiftData
import XCTest

@MainActor
final class AppLaunchTests: XCTestCase {
  private struct StoreDown: Error {}

  private func memory(
    _: Bool
  ) throws -> ModelContainer {
    try AppStore.open(inMemory: true)
  }

  /// A launch with an in-memory store.
  private func start(
    _ args: [String]
  ) -> AppLaunch {
    AppLaunch(arguments: args, open: memory)
  }

  /// How many challenges the launch's store
  /// holds.
  private func count(
    _ launch: AppLaunch
  ) throws -> Int {
    let store = try launch.store.get()
    return try store.mainContext.fetchCount(
      FetchDescriptor<Challenge>()
    )
  }

  func testNormalLaunchIsEmpty() throws {
    var asked: [Bool] = []
    let launch = AppLaunch(
      arguments: ["OneHundo"]
    ) {
      asked.append($0)
      return try self.memory($0)
    }
    XCTAssertFalse(launch.isUITesting)
    XCTAssertEqual(asked, [false])
    XCTAssertEqual(try count(launch), 0)
    // Watches for iCloud's changes.
    XCTAssertNotNil(launch.sync)
    // Empty, but tests aren't signed for
    // iCloud: no iCloud check.
    XCTAssertEqual(
      launch.restore.phase, .done
    )
  }

  /// Challenges on the phone already: no
  /// iCloud check.
  func testDataSkipsRestore() {
    let launch = AppLaunch(
      arguments: ["OneHundo"]
    ) { _ in
      let store = try AppStore.open(
        inMemory: true
      )
      store.mainContext.insert(
        Challenge(
          name: "Push-ups",
          colorName: "violet",
          startingCount: 5
        )
      )
      try store.mainContext.save()
      return store
    }
    XCTAssertEqual(
      launch.restore.phase, .done
    )
  }

  func testUITestingIsInMemory() throws {
    var asked: [Bool] = []
    let launch = AppLaunch(
      arguments: ["-uiTesting"]
    ) {
      asked.append($0)
      return try self.memory($0)
    }
    XCTAssertTrue(launch.isUITesting)
    XCTAssertEqual(asked, [true])
    XCTAssertEqual(try count(launch), 0)
    // UI tests never check iCloud.
    XCTAssertEqual(
      launch.restore.phase, .done
    )
  }

  func testSampleDataOnlyInUITests() throws {
    let seeded = start(
      ["-uiTesting", "-seedSampleData"]
    )
    XCTAssertEqual(try count(seeded), 4)

    // -seedSampleData alone is ignored, so
    // it can never touch real data.
    let real = start(["-seedSampleData"])
    XCTAssertEqual(try count(real), 0)
  }

  func testStoreFailureIsNotFatal() {
    let launch = AppLaunch(
      arguments: [
        "-uiTesting", "-seedSampleData",
      ]
    ) { _ in
      throw StoreDown()
    }
    XCTAssertThrowsError(
      try launch.store.get()
    ) { XCTAssertTrue($0 is StoreDown) }
    XCTAssertNil(launch.sync)
    XCTAssertEqual(
      launch.restore.phase, .done
    )
  }

  func testShowScreenWithItsData() throws {
    let detail = start([
      "-uiTesting",
      "-showScreen", "challengeDetail",
    ])
    XCTAssertEqual(
      detail.screen, .challengeDetail
    )
    // Screens that show challenges get the
    // sample data; the rest start empty.
    XCTAssertEqual(try count(detail), 4)

    let welcome = start([
      "-uiTesting", "-showScreen", "welcome",
    ])
    XCTAssertEqual(welcome.screen, .welcome)
    XCTAssertEqual(try count(welcome), 0)
  }

  /// The hidden jump buttons only in UI
  /// tests that ask for them.
  func testJumps() {
    XCTAssertFalse(
      start(["-uiTesting"]).jumpable
    )
    XCTAssertTrue(
      start([
        "-uiTesting", "-screenJumps",
      ]).jumpable
    )
    XCTAssertFalse(
      start(["-screenJumps"]).jumpable
    )
  }

  /// A jump's reset leaves what a launch on
  /// that screen would: the sample data, or
  /// nothing.
  func testResetRefillsPerScreen() throws {
    let store = try AppStore.open(
      inMemory: true
    )
    let context = store.mainContext
    let all = FetchDescriptor<Challenge>()
    try AppLaunch.reset(
      context, for: .challengeList
    )
    XCTAssertEqual(
      try context.fetchCount(all), 4
    )
    // Again: still the sample, not twice.
    try AppLaunch.reset(
      context, for: .challengeList
    )
    XCTAssertEqual(
      try context.fetchCount(all), 4
    )
    try AppLaunch.reset(
      context, for: .welcome
    )
    XCTAssertEqual(
      try context.fetchCount(all), 0
    )
    XCTAssertEqual(
      try context.fetchCount(
        FetchDescriptor<Attempt>()
      ),
      0
    )
  }

  func testStoreErrorScreenFails() {
    let error = start([
      "-uiTesting",
      "-showScreen", "storeError",
    ])
    XCTAssertEqual(error.screen, .storeError)
    XCTAssertThrowsError(
      try error.store.get()
    )
  }

  func testShowScreenNeedsUITesting() {
    let cases: [[String]] = [
      // Never outside UI tests.
      ["-showScreen", "welcome"],
      ["-uiTesting", "-showScreen", "nope"],
      // No screen name after the flag.
      ["-uiTesting", "-showScreen"],
      ["-uiTesting"],
    ]
    for args in cases {
      let screen = start(args).screen
      XCTAssertNil(screen, "\(args)")
    }
  }

  func testNotifierOnlyRealOutsideTests() {
    XCTAssertTrue(
      start(["OneHundo"]).notifier
        is PhoneNotifier
    )
    // UI tests get no permission prompt.
    XCTAssertTrue(
      start(["-uiTesting"]).notifier
        is SilentNotifier
    )
  }

  func testDefaultStoreOpens() throws {
    XCTAssertNoThrow(
      try AppStore.open(inMemory: true)
    )
  }
}
