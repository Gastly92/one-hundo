@testable import OneHundo
import XCTest

/// What a challenge's card shows.
@MainActor
final class ChallengeCardTests: XCTestCase {
  func testCardTextTryAndDone() throws {
    let store = try TestStore()
    let pushUps = store.pushUps()
    pushUps.log(5, day: 1)
    XCTAssertEqual(
      pushUps.todayText(day: 2),
      "Try 6 today"
    )
    pushUps.log(6, day: 2)
    XCTAssertEqual(
      pushUps.todayText(day: 2), "Done: 6"
    )
    XCTAssertEqual(
      pushUps.progressText, "6 / 100"
    )
  }

  func testCompletedCard() throws {
    let store = try TestStore()
    let pushUps = store.pushUps()
    pushUps.log(6, day: 2)
    XCTAssertTrue(
      pushUps.showsDoneMark(
        on: day(2), in: utc
      )
    )
    XCTAssertEqual(
      pushUps.cardDetail, "6 / 100"
    )
    // Reached on the day it was logged.
    pushUps.recordAttempt(
      count: 100, on: day(3), in: utc
    )
    XCTAssertEqual(
      pushUps.completedDate, day(3)
    )
    XCTAssertFalse(
      pushUps.showsDoneMark(
        on: day(3), in: utc
      )
    )
    XCTAssertEqual(
      pushUps.cardDetail,
      day(3).formatted(
        .dateTime.month().day().year()
      )
    )
  }

  /// Only once today is logged, and not
  /// after a win.
  func testTomorrowText() throws {
    let store = try TestStore()
    let plank = store.pushUps(
      goal: 40, increase: 5
    )
    plank.unit = .seconds
    XCTAssertNil(plank.tomorrowText(day: 2))
    plank.record(20, day: 2)
    XCTAssertEqual(
      plank.tomorrowText(day: 2),
      "Try 25 seconds tomorrow"
    )
    XCTAssertNil(plank.tomorrowText(day: 3))
    plank.record(40, day: 3)
    XCTAssertNil(plank.tomorrowText(day: 3))
  }

  func testRingLabel() throws {
    let store = try TestStore()
    let run = store.pushUps()
    XCTAssertEqual(
      run.ringLabel, "Starting point"
    )
    run.unit = .seconds
    XCTAssertEqual(
      run.ringLabel,
      "Starting point (seconds)"
    )
    run.log(6, day: 2)
    XCTAssertEqual(
      run.ringLabel,
      "Latest result (seconds)"
    )
    run.unit = .reps
    XCTAssertEqual(
      run.ringLabel, "Latest result"
    )
  }
}
