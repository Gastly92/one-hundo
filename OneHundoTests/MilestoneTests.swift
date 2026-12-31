@testable import OneHundo
import XCTest

/// Passing 25%, 50% and 75% of the goal,
/// and what the result says about it.
@MainActor
final class MilestoneTests: XCTestCase {
  func testBoundaries() {
    func crossed(
      _ best: Int,
      _ count: Int,
      goal: Int = 100
    ) -> Milestone? {
      Milestone.crossed(
        from: best, to: count, goal: goal
      )
    }
    XCTAssertNil(crossed(10, 24))
    XCTAssertEqual(
      crossed(24, 25), .quarter
    )
    XCTAssertNil(crossed(25, 26))
    XCTAssertEqual(crossed(49, 50), .half)
    XCTAssertEqual(
      crossed(74, 75), .threeQuarters
    )
    // Past several: only the furthest.
    XCTAssertEqual(
      crossed(5, 80), .threeQuarters
    )
    // The goal has its own celebration.
    XCTAssertNil(crossed(5, 100))
    // 25% of 30 is 7.5.
    XCTAssertNil(crossed(5, 7, goal: 30))
    XCTAssertEqual(
      crossed(5, 8, goal: 30), .quarter
    )
  }

  func testTitles() throws {
    let store = try TestStore()
    let pushUps = store.pushUps()
    pushUps.log(5, day: 1)
    let first = pushUps.record(25, day: 2)
    XCTAssertEqual(
      first.title, "A quarter of the way!"
    )
    XCTAssertEqual(first.symbol, "flag.fill")
    XCTAssertEqual(
      pushUps.record(50, day: 3).title,
      "Halfway there!"
    )
    XCTAssertEqual(
      pushUps.record(75, day: 4).title,
      "Three quarters there!"
    )
  }

  /// Only a real drop below it shows a
  /// milestone again.
  func testCorrections() throws {
    let store = try TestStore()
    let pushUps = store.pushUps()
    pushUps.log(5, day: 1)
    pushUps.record(26, day: 2)
    XCTAssertNil(
      pushUps.record(27, day: 2).milestone
    )
    XCTAssertNil(
      pushUps.record(20, day: 2).milestone
    )
    XCTAssertEqual(
      pushUps.record(26, day: 2).milestone,
      .quarter
    )
  }

  /// A test corrected down no longer counts
  /// as the best; the next target still
  /// builds on the latest count.
  func testCorrectedStart() throws {
    let store = try TestStore()
    let pushUps = store.pushUps(start: 30)
    pushUps.log(30, day: 1)
    pushUps.record(20, day: 1)
    XCTAssertEqual(pushUps.personalBest, 20)
    let next = pushUps.record(25, day: 2)
    XCTAssertEqual(next.target, 21)
    XCTAssertEqual(next.milestone, .quarter)
    XCTAssertTrue(next.isNewBest)
    XCTAssertEqual(
      next.startText, "You started at 20."
    )
  }

  /// With no entries left, the starting
  /// count is all there is to beat.
  func testEmptyHistory() throws {
    let store = try TestStore()
    let pushUps = store.pushUps(start: 30)
    let test = pushUps.log(30, day: 1)
    pushUps.remove(test)
    XCTAssertEqual(pushUps.personalBest, 30)
    let lower = pushUps.record(26, day: 2)
    XCTAssertNil(lower.milestone)
    XCTAssertFalse(lower.isNewBest)
  }

  func testFollowsNewGoal() throws {
    let store = try TestStore()
    let pushUps = store.pushUps(goal: 40)
    pushUps.log(5, day: 1)
    pushUps.record(40, day: 2)
    pushUps.keepGoing(to: 100)
    XCTAssertNil(
      pushUps.record(41, day: 3).milestone
    )
    XCTAssertEqual(
      pushUps.record(50, day: 4).milestone,
      .half
    )
  }

  func testStartText() throws {
    let store = try TestStore()
    let plank = store.pushUps(start: 30)
    plank.unit = .seconds
    let test = plank.log(30, day: 1)
    XCTAssertEqual(
      plank.record(31, day: 2).startText,
      "You started at 30 seconds."
    )
    // Not a best.
    XCTAssertNil(
      plank.record(29, day: 3).startText
    )
    // The test itself, corrected up.
    XCTAssertNil(
      plank.record(35, day: 1).startText
    )
    XCTAssertEqual(
      plank.record(36, day: 4).startText,
      "You started at 35 seconds."
    )
    plank.remove(test)
    XCTAssertEqual(plank.firstCount, 30)
  }
}
