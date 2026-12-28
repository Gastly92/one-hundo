@testable import OneHundo
import SwiftData
import XCTest

/// Correcting the entry that won a
/// challenge (A4): a win stands only while
/// an entry reaches the goal.
@MainActor
final class CorrectionTests: XCTestCase {
  func testEditingWinDownReopens() throws {
    let store = try TestStore()
    let run = store.pushUps()
    run.record(100, day: 2)
    XCTAssertTrue(run.isCompleted)
    let fixed = run.record(90, day: 2)
    XCTAssertFalse(fixed.reachedGoal)
    XCTAssertFalse(run.isCompleted)
    XCTAssertEqual(
      run.todayText(day: 2), "Done: 90"
    )
    XCTAssertEqual(
      run.cardDetail, "90 / 100"
    )
  }

  /// The card, reminders and history agree
  /// after a reload.
  func testDeletingWinReopens() throws {
    let store = try TestStore()
    let run = store.pushUps()
    run.record(100, day: 2)
    XCTAssertFalse(run.remindsDaily)
    let win = try XCTUnwrap(
      run.attempt(day: 2)
    )
    run.remove(win)
    try store.context.save()

    let context = ModelContext(
      store.container
    )
    let runs = try context.fetch(
      FetchDescriptor<Challenge>()
    )
    let saved = try XCTUnwrap(runs.first)
    XCTAssertNil(saved.completedDate)
    XCTAssertTrue(saved.allAttempts.isEmpty)
    XCTAssertEqual(
      saved.cardDetail, "5 / 100"
    )
    XCTAssertTrue(saved.remindsDaily)
    let plan = ReminderPlan.reminders(
      for: runs, now: day(3), in: utc
    )
    XCTAssertEqual(
      plan.count, ReminderPlan.days
    )
  }

  /// Another entry at the goal keeps the
  /// win, and its date.
  func testOtherWinKeepsDate() throws {
    let store = try TestStore()
    let run = store.pushUps()
    run.record(100, day: 2)
    run.log(105, day: 3)
    run.record(90, day: 2)
    XCTAssertEqual(run.completedDate, day(2))
    let other = try XCTUnwrap(
      run.attempt(day: 3)
    )
    run.remove(other)
    XCTAssertFalse(run.isCompleted)
  }

  /// A win logged for an earlier day.
  func testBackdatedWin() throws {
    let store = try TestStore()
    let run = store.pushUps()
    run.log(6, day: 4)
    run.record(100, day: 2)
    XCTAssertEqual(run.completedDate, day(2))
    let win = try XCTUnwrap(
      run.attempt(day: 2)
    )
    run.remove(win)
    XCTAssertFalse(run.isCompleted)
    XCTAssertEqual(run.cardDetail, "6 / 100")
  }

  /// A goal lowered to the count in
  /// Settings is a win the count earned.
  func testLoweredGoal() throws {
    let store = try TestStore()
    let run = store.pushUps()
    run.log(50, day: 2)
    var draft = ChallengeDraft(run)
    draft.goal = 40
    draft.apply(to: run)
    let won = try XCTUnwrap(
      run.completedDate
    )
    // Deleting an entry below the goal
    // changes nothing.
    run.log(20, day: 3)
    let low = try XCTUnwrap(
      run.attempt(day: 3)
    )
    run.remove(low)
    XCTAssertEqual(run.completedDate, won)
    run.record(30, day: 2)
    XCTAssertFalse(run.isCompleted)
    XCTAssertEqual(run.goal, 40)
  }

  /// A real start logs its test, which is
  /// corrected like any other entry: the
  /// stored starting count doesn't keep a
  /// win beside it.
  func testStartingTestEditedDown() throws {
    let store = try TestStore()
    let run = started(in: store)
    run.record(30, day: 1)
    XCTAssertFalse(run.isCompleted)
    try store.context.save()
    let saved = try reloaded(store)
    XCTAssertNil(saved.completedDate)
    XCTAssertEqual(
      saved.cardDetail, "30 / 45"
    )
  }

  /// No entry left means no win, even
  /// though the starting count (45) meets
  /// the goal. It still sets the target,
  /// and logging it wins again.
  func testStartingTestDeleted() throws {
    let store = try TestStore()
    let run = started(in: store)
    let test = try XCTUnwrap(
      run.attempt(day: 1)
    )
    run.remove(test)
    try store.context.save()
    let saved = try reloaded(store)
    XCTAssertFalse(saved.hasHistory)
    XCTAssertFalse(saved.isCompleted)
    XCTAssertFalse(saved.isGoalReached)
    XCTAssertEqual(
      saved.cardDetail, "45 / 45"
    )
    XCTAssertEqual(saved.target(day: 2), 45)
    // Settings can't complete it either.
    var draft = ChallengeDraft(saved)
    draft.goal = 40
    XCTAssertNil(draft.apply(to: saved))
    XCTAssertFalse(saved.isCompleted)
    let win = saved.record(40, day: 2)
    XCTAssertTrue(win.reachedGoal)
    XCTAssertEqual(
      saved.completedDate, day(2)
    )
  }

  /// A win keeps its date when another day
  /// is corrected up to the goal.
  func testQualifyingEditKeepsDate() throws {
    let store = try TestStore()
    let run = store.pushUps()
    run.log(6, day: 1)
    run.record(100, day: 2)
    run.record(100, day: 1)
    run.record(120, day: 2)
    try store.context.save()
    let saved = try reloaded(store)
    XCTAssertEqual(
      saved.completedDate, day(2)
    )
  }

  /// After Set a new goal, only the new
  /// goal's win is at stake.
  func testLaterGoal() throws {
    let store = try TestStore()
    let run = store.pushUps()
    run.record(100, day: 2)
    run.keepGoing(to: 150)
    run.record(150, day: 3)
    let old = try XCTUnwrap(
      run.attempt(day: 2)
    )
    run.remove(old)
    XCTAssertEqual(run.completedDate, day(3))
    run.record(140, day: 3)
    XCTAssertFalse(run.isCompleted)
    XCTAssertEqual(run.goal, 150)
  }

  /// A custom challenge started at 45 on
  /// day 1 (its test logged), its goal
  /// then lowered to 45: won.
  private func started(
    in store: TestStore
  ) -> Challenge {
    var draft = ChallengeDraft()
    draft.name = "Squats"
    draft.startingCount = 45
    let run = draft.start(
      into: store.context,
      on: day(1),
      in: utc
    )
    draft.goal = 45
    draft.apply(to: run)
    XCTAssertTrue(run.isCompleted)
    return run
  }

  /// The only challenge, read afresh.
  private func reloaded(
    _ store: TestStore
  ) throws -> Challenge {
    let context = ModelContext(
      store.container
    )
    let runs = try context.fetch(
      FetchDescriptor<Challenge>()
    )
    return try XCTUnwrap(runs.first)
  }

  /// What iCloud brings in never reopens a
  /// challenge: its attempts may not have
  /// arrived yet.
  func testSyncLeavesWinsAlone() throws {
    let store = try TestStore()
    let run = store.pushUps()
    run.complete(on: day(2))
    try store.context.save()
    try Duplicates.merge(in: store.context)
    XCTAssertEqual(run.completedDate, day(2))
  }
}
