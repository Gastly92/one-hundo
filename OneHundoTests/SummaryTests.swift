@testable import OneHundo
import XCTest

/// The line above the list's cards.
@MainActor
final class SummaryTests: XCTestCase {
  private func text(
    _ challenges: [Challenge],
    day number: Int
  ) -> String? {
    TodaySummary.text(
      challenges, on: day(number), in: utc
    )
  }

  func testCountsLoggedToday() throws {
    let store = try TestStore()
    let first = store.pushUps()
    let second = store.pushUps()
    let both = [first, second]
    XCTAssertEqual(
      text(both, day: 1),
      "0 of 2 challenges done today"
    )
    // The starting test counts.
    first.log(5, day: 1)
    XCTAssertEqual(
      text(both, day: 1),
      "1 of 2 challenges done today"
    )
    second.log(5, day: 1)
    XCTAssertEqual(
      text(both, day: 1),
      "2 of 2 challenges done today"
    )
    // A new day starts over, and a missed
    // target (6) still counts.
    first.log(2, day: 2)
    XCTAssertEqual(
      text(both, day: 2),
      "1 of 2 challenges done today"
    )
  }

  func testOneChallenge() throws {
    let store = try TestStore()
    let pushUps = store.pushUps()
    XCTAssertEqual(
      text([pushUps], day: 1),
      "0 of 1 challenge done today"
    )
    pushUps.log(5, day: 1)
    XCTAssertEqual(
      text([pushUps], day: 1),
      "1 of 1 challenge done today"
    )
  }

  func testSkipsCompleted() throws {
    let store = try TestStore()
    let won = store.pushUps(goal: 6)
    let active = store.pushUps()
    won.log(6, day: 2)
    won.complete(on: day(2))
    XCTAssertEqual(
      text([won, active], day: 2),
      "0 of 1 challenge done today"
    )
    XCTAssertNil(text([won], day: 2))
    XCTAssertNil(text([], day: 2))
  }
}
