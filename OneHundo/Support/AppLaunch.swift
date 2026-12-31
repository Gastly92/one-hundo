import Foundation
import SwiftData

/// What the app does at launch: read the
/// launch arguments, open the data store,
/// and seed sample data for UI tests. Kept
/// out of the `App` so it can be unit tested
/// with a fake store.
@MainActor
struct AppLaunch {
  let isUITesting: Bool
  /// The opened store, or the error that
  /// stopped it from opening.
  let store:
    Result<ModelContainer, any Error>
  /// A single screen to show instead of the
  /// app (`-showScreen <id>`, UI tests
  /// only).
  let screen: ScreenID?
  /// In UI tests, with `-screenJumps`:
  /// hidden buttons show any screen without
  /// relaunching (`ScreenHost`).
  let jumpable: Bool
  /// Where reminders go. UI tests get none
  /// (no permission prompt).
  let notifier: any Notifier
  /// Handles what iCloud sync brings in,
  /// for as long as the app runs (none if
  /// the store didn't open).
  let sync: SyncWatcher?
  /// Whether a fresh install is still
  /// checking iCloud for challenges. Only
  /// when the store opened empty in a build
  /// signed for iCloud, never in UI tests.
  let restore: RestoreCheck

  /// Screens shown with the sample
  /// challenges; the rest show an empty app.
  static let seededScreens: Set<ScreenID> = [
    .challengeList, .challengeDetail,
    .calendar, .calendarDay,
    .logAttempt, .editAttempt, .logTimed,
    .logResult, .goalReached, .newGoal,
    .challengeSettings, .customSettings,
    .completedList, .completedDetail,
    .noHistory, .logMissed, .logReplace,
    .newGoalLow, .addInProgress, .dayMissed,
    .detailToday, .settingsNoReminder,
    .tabs, .logCalendar, .logMilestone,
    .blockedList, .blockedSettings,
  ]

  /// How the sample data differs for
  /// `screen`.
  static func sample(
    for screen: ScreenID?
  ) -> SampleData.Variant {
    switch screen {
    case .completedList, .completedDetail:
      .completed
    case .noHistory:
      .noHistory
    case .dayMissed, .detailToday:
      .loggedToday
    case .settingsNoReminder:
      .noReminder
    default:
      .standard
    }
  }

  /// Opens the store, in memory or on disk.
  typealias Opener = (_ inMemory: Bool)
    throws -> ModelContainer

  init(
    arguments args: [String],
    open: Opener = AppStore.open(inMemory:)
  ) {
    // UI tests launch with -uiTesting: an
    // in-memory store, so every run starts
    // clean.
    isUITesting = args.contains("-uiTesting")
    jumpable = isUITesting
      && args.contains("-screenJumps")
    let inMemory = isUITesting
    if isUITesting {
      notifier = SilentNotifier()
    } else {
      notifier = PhoneNotifier()
    }
    let shown = isUITesting
      ? Self.screen(in: args) : nil
    screen = shown
    if shown == .storeError {
      // The store-error screen opens through
      // the real failure path (a full disk).
      store = .failure(
        CocoaError(.fileWriteOutOfSpace)
      )
    } else {
      store = Result { try open(inMemory) }
    }
    let notes = notifier
    sync = (try? store.get()).map {
      SyncWatcher(store: $0, notifier: notes)
    }
    let all = FetchDescriptor<Challenge>()
    let count = try? store.get().mainContext
      .fetchCount(all)
    let info = Bundle.main.infoDictionary
    let signed = CloudCheck.isSigned(info)
    restore = RestoreCheck(
      active: !isUITesting && count == 0,
      cloud: CloudCheck.container(
        signed: signed
      )
    )
    let seeded = Self.seededScreens
    let needsData = seeded.contains {
      $0 == shown
    }
    let seedFlag = args.contains(
      "-seedSampleData"
    )
    guard isUITesting, seedFlag || needsData,
      case .success(let container) = store
    else { return }
    let context = container.mainContext
    SampleData.insert(
      into: context,
      variant: Self.sample(for: shown)
    )
  }

  /// Empties `context`, then fills it as a
  /// launch on `screen` would, so a jump
  /// (`ScreenHost`) shows the screen as a
  /// fresh launch does. Deleting a challenge
  /// deletes its attempts.
  static func reset(
    _ context: ModelContext,
    for screen: ScreenID
  ) throws {
    let all = FetchDescriptor<Challenge>()
    for challenge in try context.fetch(all) {
      context.delete(challenge)
    }
    if seededScreens.contains(screen) {
      SampleData.insert(
        into: context,
        variant: sample(for: screen)
      )
    }
    try context.save()
  }

  /// The screen named after `-showScreen`,
  /// if any and if it exists.
  private static func screen(
    in args: [String]
  ) -> ScreenID? {
    let key = "-showScreen"
    guard let pos = args.firstIndex(of: key),
      pos + 1 < args.count
    else { return nil }
    return ScreenID(rawValue: args[pos + 1])
  }
}
