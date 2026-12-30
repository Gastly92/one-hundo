@testable import OneHundo
import XCTest

/// Logging an attempt: the outcome (target
/// hit, new best, next target), its wording,
/// and the Log attempt sheet's button title
/// and replacement note.
@MainActor
final class LoggingTests: XCTestCase {
  func testHittingTargetIsNewBest() throws {
    let store = try TestStore()
    let pushUps = store.pushUps()
    pushUps.log(5, day: 1)
    let outcome = pushUps.record(6, day: 2)
    XCTAssertEqual(outcome.target, 6)
    XCTAssertTrue(outcome.hitTarget)
    XCTAssertTrue(outcome.isNewBest)
    XCTAssertEqual(outcome.nextTarget, 7)
    XCTAssertEqual(
      outcome.title, "Nice work!"
    )
    XCTAssertEqual(
      outcome.message,
      "You did 6. Next time, try for 7."
    )
  }

  func testFallingShort() throws {
    let store = try TestStore()
    let pushUps = store.pushUps()
    pushUps.log(5, day: 1)
    pushUps.log(6, day: 2)
    let outcome = pushUps.record(4, day: 3)
    XCTAssertEqual(outcome.target, 7)
    XCTAssertFalse(outcome.hitTarget)
    XCTAssertFalse(outcome.isNewBest)
    XCTAssertEqual(outcome.nextTarget, 5)
    XCTAssertEqual(
      outcome.title, "Every bit counts!"
    )
    XCTAssertEqual(outcome.message, """
      4 logged. Aim for 5 next time.
      """)
  }

  func testTyingBestIsNotNewBest() throws {
    let store = try TestStore()
    let pushUps = store.pushUps()
    pushUps.log(8, day: 2)
    let same = pushUps.record(8, day: 3)
    XCTAssertFalse(same.isNewBest)
    let more = pushUps.record(9, day: 4)
    XCTAssertTrue(more.isNewBest)
  }

  func testRelogComparesOtherDays() throws {
    let store = try TestStore()
    let pushUps = store.pushUps()
    pushUps.log(5, day: 1)
    pushUps.record(7, day: 2, hour: 9)
    // Re-logging day 2 with 6: still above
    // the earlier best of 5, and replaces
    // the 7.
    let outcome = pushUps.record(
      6, day: 2, hour: 18
    )
    XCTAssertTrue(outcome.isNewBest)
    XCTAssertEqual(outcome.target, 6)
    XCTAssertEqual(
      pushUps.attempts?.count, 2
    )
    XCTAssertEqual(pushUps.personalBest, 6)
  }

  func testBeatingTestOnStartDay() throws {
    let store = try TestStore()
    let pushUps = store.pushUps()
    pushUps.log(5, day: 1, hour: 8)
    let outcome = pushUps.record(
      6, day: 1, hour: 18
    )
    XCTAssertTrue(outcome.isNewBest)
    XCTAssertEqual(
      pushUps.attempts?.count, 1
    )
  }

  func testReachingGoal() throws {
    let store = try TestStore()
    let pushUps = store.pushUps(
      start: 98, increase: 5
    )
    XCTAssertFalse(
      pushUps.record(99, day: 2).reachedGoal
    )
    XCTAssertFalse(pushUps.isCompleted)
    let outcome = pushUps.record(100, day: 2)
    XCTAssertTrue(outcome.reachedGoal)
    // Reaching it completes the challenge.
    XCTAssertTrue(pushUps.isCompleted)
    XCTAssertEqual(
      outcome.title, "Goal reached!"
    )
    XCTAssertEqual(
      outcome.message,
      "You hit your goal of 100."
    )
    XCTAssertEqual(outcome.nextTarget, 100)
  }

  func testOutcomeMessageUsesUnit() throws {
    let store = try TestStore()
    let plank = store.pushUps(start: 45)
    plank.unit = .seconds
    let outcome = plank.record(46, day: 2)
    XCTAssertEqual(outcome.message, """
      You did 46 seconds. \
      Next time, try for 47 seconds.
      """)
  }

  func testMissedMessageUsesUnit() throws {
    let store = try TestStore()
    let plank = store.pushUps(
      start: 45, increase: 5
    )
    plank.unit = .seconds
    let outcome = plank.record(40, day: 2)
    XCTAssertEqual(outcome.message, """
      40 seconds logged. \
      Aim for 45 seconds next time.
      """)
  }

  func testLogQuestions() {
    for builtIn in BuiltIn.all {
      let what = builtIn.name.lowercased()
      let run = Challenge(
        name: builtIn.name,
        colorName: builtIn.colorName,
        startingCount: 5,
        kind: builtIn.id
      )
      XCTAssertEqual(
        run.logQuestion,
        "How many \(what) did you do?"
      )
    }
    let custom = Challenge(
      name: "Squats",
      colorName: "teal",
      startingCount: 5
    )
    XCTAssertEqual(
      custom.logQuestion,
      "How many did you do?"
    )
    custom.unit = .minutes
    XCTAssertEqual(
      custom.logQuestion,
      "How long did you go?"
    )
  }

  /// The picked day's own target; none for
  /// the starting test.
  func testTargetText() throws {
    let store = try TestStore()
    let plank = store.pushUps(
      start: 30, increase: 5
    )
    plank.unit = .seconds
    plank.log(30, day: 1)
    plank.log(40, day: 3)
    XCTAssertNil(plank.targetText(day: 1))
    XCTAssertEqual(
      plank.targetText(day: 2),
      "Target 35 seconds"
    )
    XCTAssertEqual(
      plank.targetText(day: 4),
      "Target 45 seconds"
    )
  }

  /// Deleting the starting test doesn't
  /// give its day a target: logged again,
  /// it's still the test.
  func testNoTargetOnStartDay() throws {
    let store = try TestStore()
    let pushUps = store.pushUps()
    let test = pushUps.log(5, day: 1)
    pushUps.log(6, day: 2)
    pushUps.remove(test)
    XCTAssertNil(pushUps.targetText(day: 1))
    pushUps.log(7, day: 1)
    XCTAssertNil(pushUps.targetText(day: 1))
    let entry = pushUps.entry(
      on: day(1), in: utc
    )
    XCTAssertEqual(entry?.isTest, true)
  }

  func testLogButtonTitle() throws {
    let store = try TestStore()
    let pushUps = store.pushUps()
    pushUps.log(5, day: 1)
    // The starting test counts as that day's
    // attempt.
    XCTAssertEqual(
      pushUps.logButtonTitle(day: 1),
      "Edit today"
    )
    pushUps.log(6, day: 2)
    XCTAssertEqual(
      pushUps.logButtonTitle(day: 2),
      "Edit today"
    )
    XCTAssertEqual(
      pushUps.logButtonTitle(day: 3),
      "Log attempt"
    )
  }

  func testReplacementNote() throws {
    let store = try TestStore()
    let plank = store.pushUps(start: 30)
    plank.unit = .seconds
    let first = plank.replacementNote(day: 2)
    XCTAssertNil(first)
    plank.log(31, day: 2)
    let note = plank.replacementNote(
      day: 2, hour: 20
    )
    XCTAssertEqual(note, """
      Replace 31 seconds with 16 seconds \
      on Jan 2, 2026?
      """)
  }

  func testOutcomeSymbols() throws {
    let store = try TestStore()
    let pushUps = store.pushUps(
      start: 98, increase: 1
    )
    XCTAssertEqual(
      pushUps.record(90, day: 2).symbol,
      "arrow.up.forward.circle.fill"
    )
    XCTAssertEqual(
      pushUps.record(91, day: 3).symbol,
      "hands.clap.fill"
    )
    XCTAssertEqual(
      pushUps.record(100, day: 4).symbol,
      "trophy.fill"
    )
  }
}
