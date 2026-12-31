import ScreenJumps
import SwiftData
import SwiftUI

/// Shows one screen on its own for UI tests
/// (`-uiTesting -showScreen <id>`), with the
/// sample challenges where it needs them
/// (`AppLaunch.seededScreens`). Every view
/// in `Views/Screens/` must appear here; CI
/// (`check-screens.sh`) fails otherwise.
struct ScreenHost: View {
  @State private var screen: ScreenID
  /// Counts jumps, so a jump runs `body`
  /// again even to the screen already
  /// shown: `page` hands views the sample
  /// challenges, and the ones from before
  /// the jump are deleted.
  @State private var jumps = 0
  /// For UI tests: hidden buttons, one a
  /// screen, that show it afresh, with its
  /// sample data, without relaunching the
  /// app (a launch takes 10-15 s on CI;
  /// `screenJumps`, from the template's
  /// package).
  let jumpable: Bool

  @Environment(\.modelContext)
  private var context

  @Query(sort: \Challenge.createdDate)
  private var challenges: [Challenge]
  @Environment(\.now)
  private var now

  /// The seeded Push-ups challenge: started
  /// 3 days ago, with attempts.
  private var pushUps: Challenge? {
    let id = BuiltIn.pushUps.id
    return challenges.first { $0.kind == id }
  }

  /// The seeded Sit-ups, logged today.
  private var sitUps: Challenge? {
    let id = BuiltIn.sitUps.id
    return challenges.first { $0.kind == id }
  }

  /// The seeded Plank, counted in seconds.
  private var plank: Challenge? {
    challenges.first { $0.unit == .seconds }
  }

  private var lastAttempt: Attempt? {
    pushUps?.sortedAttempts.first
  }

  private static let error = """
    The file couldn't be saved because the \
    disk is full.
    """

  init(
    screen: ScreenID,
    jumpable: Bool = false
  ) {
    _screen = State(initialValue: screen)
    self.jumpable = jumpable
  }

  var body: some View {
    // Built afresh on each jump, so no
    // state carries over. The jump takes
    // the screen down, then resets the
    // sample data as a launch on the new
    // one would.
    page
      .id(jumps)
      .screenJumps(
        jumpable,
        screen: $screen
      ) { target in
        try? AppLaunch.reset(
          context, for: target
        )
        jumps += 1
      }
  }

  /// The screen's view.
  @ViewBuilder
  private var page: some View {
    switch screen {
    case .welcome:
      // The list with no challenges yet.
      ChallengeListView()
    case .launchCover:
      // A fresh install asking iCloud.
      LaunchCover().environment(
        \.restorePhase, .deciding
      )
    case .welcomeSlow:
      welcome(.slow)
    case .challengeList:
      ChallengeListView()
    case .calendar:
      CalendarView()
    case .calendarEmpty:
      // No challenges; last month, so Today
      // shows too.
      CalendarView(
        month: CalendarMonth(
          containing: now
        ).adding(-1)
      )
    case .calendarDay, .dayMissed:
      // Today: Sit-ups (target hit) and
      // Pull-ups (started today); with
      // Push-ups short of its target.
      NavigationStack { DayView(now) }
    case .addChallenge, .addInProgress:
      // In progress: the sample built-ins
      // are dimmed.
      AddChallengeView()
    case .customChallenge:
      NavigationStack {
        CustomChallengeView()
      }
    case .customTimed:
      // Seconds: the unit under the count.
      NavigationStack {
        CustomChallengeView(unit: .seconds)
      }
    case .customIcon:
      // Scrolled to the Icon section.
      NavigationStack {
        CustomChallengeView(
          scrollTo: IconSection.shapes
        )
      }
    case .tabs, .tabsEmpty:
      // The app as it opens, with its tab
      // bar.
      RootView(
        notifier: SilentNotifier(),
        restore: RestoreCheck(
          active: false, cloud: nil
        )
      )
    case .enrollIntro:
      enroll(at: .intro)
    case .enrollTest:
      enroll(at: .test)
    case .enrollGoal:
      enroll(at: .goal)
    case .blockedList:
      ChallengeListView()
        .environment(
          \.remindersBlocked, true
        )
    case .blockedSettings:
      if let pushUps {
        ChallengeSettingsView(pushUps)
          .environment(
            \.remindersBlocked, true
          )
      }
    case .blockedEnrollment:
      enroll(at: .reminder)
        .environment(
          \.remindersBlocked, true
        )
    case .enrollReminder:
      enroll(at: .reminder)
    case .challengeDetail:
      if let pushUps {
        NavigationStack {
          ChallengeDetailView(pushUps)
        }
      }
    case .completedList:
      // Push-ups under Completed.
      ChallengeListView()
    case .completedDetail, .noHistory,
      .detailToday:
      // Reached 10, no attempts left, or
      // logged today.
      if let pushUps {
        NavigationStack {
          ChallengeDetailView(pushUps)
        }
      }
    case .logMissed:
      if let pushUps {
        LogAttemptView(
          pushUps,
          on: now,
          outcome: Self.missed
        )
      }
    case .logReplace:
      // Today is logged already.
      if let sitUps {
        LogAttemptView(sitUps, on: now)
      }
    case .logAttempt:
      if let pushUps {
        LogAttemptView(pushUps, on: now)
      }
    case .editAttempt:
      if let pushUps {
        LogAttemptView(
          pushUps,
          editing: lastAttempt,
          on: now
        )
      }
    case .logTimed:
      if let plank {
        LogAttemptView(plank, on: now)
      }
    case .logCalendar:
      // The day's calendar open.
      if let pushUps {
        LogAttemptView(
          pushUps, on: now, picking: true
        )
      }
    case .logResult:
      if let pushUps {
        LogAttemptView(
          pushUps,
          on: now,
          outcome: Self.outcome
        )
      }
    case .logMilestone:
      if let pushUps {
        LogAttemptView(
          pushUps,
          on: now,
          outcome: Self.quarter
        )
      }
    case .goalReached:
      if let pushUps {
        LogAttemptView(
          pushUps,
          on: now,
          outcome: Self.reached
        )
      }
    case .newGoal:
      if let pushUps {
        NavigationStack {
          NewGoalView(pushUps, cancels: true)
        }
      }
    case .newGoalLow:
      // At the current count: too low.
      if let pushUps {
        NavigationStack {
          NewGoalView(
            pushUps, goal: 10, cancels: true
          )
        }
      }
    case .challengeSettings,
      .settingsNoReminder:
      if let pushUps {
        ChallengeSettingsView(pushUps)
      }
    case .customSettings:
      if let plank {
        ChallengeSettingsView(plank)
      }
    case .storeError:
      StoreErrorView(details: Self.error)
    }
  }

  /// The empty list while a fresh install
  /// checks iCloud.
  private func welcome(
    _ phase: RestorePhase
  ) -> some View {
    ChallengeListView()
      .environment(\.restorePhase, phase)
  }

  private func enroll(
    at step: EnrollFlowView.Step
  ) -> some View {
    NavigationStack {
      EnrollFlowView(.pushUps, startAt: step)
    }
  }
}

// Results to show, kept apart so the main
// type stays short.
extension ScreenHost {
  private static let outcome = LogOutcome(
    count: 11,
    target: 11,
    goal: 100,
    nextTarget: 12,
    isNewBest: true,
    start: 8,
    milestone: nil,
    unit: .reps
  )

  /// Push-ups misses its target of 11.
  private static let missed = LogOutcome(
    count: 8,
    target: 11,
    goal: 100,
    nextTarget: 9,
    isNewBest: false,
    start: 8,
    milestone: nil,
    unit: .reps
  )

  /// Push-ups reaches its goal of 100.
  private static let reached = LogOutcome(
    count: 100,
    target: 11,
    goal: 100,
    nextTarget: 100,
    isNewBest: true,
    start: 8,
    milestone: nil,
    unit: .reps
  )

  /// Push-ups passes a quarter of its goal.
  private static let quarter = LogOutcome(
    count: 25,
    target: 11,
    goal: 100,
    nextTarget: 26,
    isNewBest: true,
    start: 8,
    milestone: .quarter,
    unit: .reps
  )
}

/// UI tests jump between the screens
/// within one launch (`screenJumps`).
extension ScreenID: Jumpable {}
