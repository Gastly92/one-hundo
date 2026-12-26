@testable import OneHundo
import SwiftData
import XCTest

@MainActor
final class SaveTests: XCTestCase {
  private enum Failure: Error {
    case full
  }

  private func fail() throws {
    throw Failure.full
  }

  func testFailedStartAndRetry() throws {
    let store = try TestStore()
    let context = store.context
    let draft = ChallengeDraft()
    let all = FetchDescriptor<Challenge>()
    let start = {
      draft.start(into: context)
    }
    let failed = context.commit(
      saving: fail, start
    )
    XCTAssertNil(failed)
    XCTAssertFalse(context.hasChanges)
    XCTAssertEqual(
      try context.fetchCount(all), 0
    )
    let saved = context.commit(start)
    XCTAssertEqual(saved?.attempts?.count, 1)
    let fresh = ModelContext(store.container)
    XCTAssertEqual(
      try fresh.fetchCount(all), 1
    )
  }

  func testPendingWorkSurvives() throws {
    let store = try TestStore()
    let run = store.pushUps()
    let context = store.context
    let result = context.commit(
      saving: fail
    ) { run.log(5, day: 1) }
    XCTAssertNil(result)
    XCTAssertTrue(context.hasChanges)
    XCTAssertNil(run.attempt(day: 1))
  }

  func testFailedLogAndRetry() throws {
    let store = try TestStore()
    let context = store.context
    let run = store.pushUps()
    run.log(5, day: 1)
    try context.save()
    let log = { run.record(100, day: 2) }
    let failed = context.commit(
      saving: fail, log
    )
    XCTAssertNil(failed)
    XCTAssertFalse(run.isCompleted)
    XCTAssertNil(run.attempt(day: 2))
    XCTAssertFalse(context.hasChanges)
    XCTAssertNotNil(context.commit(log))
    XCTAssertTrue(run.isCompleted)
    XCTAssertEqual(run.attempts?.count, 2)
  }

  func testFailedEditsAndDeletes() throws {
    let store = try TestStore()
    let context = store.context
    let run = store.pushUps()
    let entry = run.log(10, day: 1)
    try context.save()
    var draft = ChallengeDraft(run)
    draft.goal = 80
    let edits: [() -> Void] = [
      { draft.apply(to: run) },
      { run.log(20, day: 1) },
      { run.keepGoing(to: 150) },
      { context.delete(entry) },
      { context.delete(run) },
    ]
    for edit in edits {
      XCTAssertNil(
        context.commit(saving: fail, edit)
      )
      XCTAssertFalse(context.hasChanges)
      XCTAssertEqual(run.goal, 100)
      XCTAssertEqual(
        run.attempt(day: 1)?.count, 10
      )
    }
  }
}
