@testable import OneHundo
import SwiftData
import XCTest

@MainActor
final class RunTests: XCTestCase {
  func testReopenThroughSettings() throws {
    let store = try TestStore()
    let old = store.pushUps()
    old.record(100, day: 2)
    let fresh = store.pushUps()
    fresh.log(6, day: 2)

    var draft = ChallengeDraft(old)
    draft.goal = 150
    draft.apply(to: old)
    try checkBoth(store, old, fresh)
  }

  func testReopenWithNewGoal() throws {
    let store = try TestStore()
    let old = store.pushUps()
    old.record(100, day: 2)
    let fresh = store.pushUps()
    fresh.log(6, day: 2)

    old.keepGoing(to: 150)
    try checkBoth(store, old, fresh)
  }

  private func checkBoth(
    _ store: TestStore,
    _ old: Challenge,
    _ fresh: Challenge
  ) throws {
    try Duplicates.merge(in: store.context)
    let container = store.container
    let context = ModelContext(container)
    let runs = try context.fetch(
      FetchDescriptor<Challenge>()
    )
    XCTAssertEqual(runs.count, 2)
    let first = try XCTUnwrap(
      runs.first { $0.id == old.id }
    )
    let other = try XCTUnwrap(
      runs.first { $0.id == fresh.id }
    )
    XCTAssertEqual(
      first.cardDetail, "100 / 150"
    )
    XCTAssertEqual(
      other.cardDetail, "6 / 100"
    )
    let plan = ReminderPlan.reminders(
      for: runs, now: day(3), in: utc
    )
    XCTAssertEqual(
      Set(plan.map(\.id)).count,
      2 * ReminderPlan.days
    )
    other.record(100, day: 3)
    XCTAssertFalse(first.isCompleted)
    XCTAssertTrue(other.isCompleted)
    XCTAssertTrue(first.remindsDaily)
    XCTAssertFalse(other.remindsDaily)
  }

  func testSettingsKeepWinDate() throws {
    let store = try TestStore()
    let run = store.pushUps()
    run.record(100, day: 2)
    var draft = ChallengeDraft(run)
    draft.increase = 2
    draft.apply(to: run)
    XCTAssertEqual(run.completedDate, day(2))
    XCTAssertEqual(run.dailyIncrease, 2)
    // Even if a later count is lower,
    // reminder edits cannot reopen a run.
    run.log(80, day: 3)
    draft.remind = false
    draft.apply(to: run)
    XCTAssertEqual(run.completedDate, day(2))
  }

  func testCelebrateOnce() throws {
    let store = try TestStore()
    let run = store.pushUps()
    run.log(50, day: 2)
    var draft = ChallengeDraft(run)
    draft.goal = 40
    let win = try XCTUnwrap(
      draft.apply(to: run)
    )
    XCTAssertTrue(win.reachedGoal)
    XCTAssertFalse(win.isNewBest)
    XCTAssertEqual(win.count, 50)
    XCTAssertEqual(win.goal, 40)
    XCTAssertNil(draft.apply(to: run))
    draft.goal = 30
    XCTAssertNil(draft.apply(to: run))
    XCTAssertEqual(run.allAttempts.count, 1)
  }

  func testRaiseBelowResult() throws {
    let store = try TestStore()
    let run = store.pushUps()
    run.record(120, day: 2)
    var draft = ChallengeDraft(run)
    draft.goal = 110
    draft.apply(to: run)
    XCTAssertEqual(run.goal, 110)
    XCTAssertTrue(run.isCompleted)
  }
}
