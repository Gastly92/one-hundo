/// Every screen (and screen state) in the
/// app. UI tests open each one directly with
/// `-uiTesting -showScreen <rawValue>` and
/// run the localization check on all of
/// them; snapshot tests show each one.
/// `ScreenHost` shows each case.
///
/// Also compiled into the UI test target
/// (see `project.yml`), so the tests always
/// loop over the full list. Adding a screen:
/// add a case here and show it in
/// `ScreenHost`; CI (`check-screens.sh`)
/// fails if a view in `Views/Screens/` isn't
/// shown there. `Sendable`, which the
/// hidden jump buttons need (`Jumpable`,
/// in `ScreenHost.swift`).
enum ScreenID: String, CaseIterable,
  Sendable {
  case welcome, challengeList
  // A fresh install waiting for iCloud:
  // the launch logo, then (data there, but
  // slow) the welcome screen with a note.
  case launchCover, welcomeSlow
  case calendar, calendarDay
  case calendarEmpty
  case addChallenge, customChallenge
  case enrollIntro, enrollTest
  case enrollGoal, enrollReminder
  case challengeDetail, logAttempt
  case completedList, completedDetail
  case noHistory, logMissed, logReplace
  case newGoalLow, addInProgress, dayMissed
  case detailToday, settingsNoReminder
  case blockedList, blockedSettings
  case blockedEnrollment
  case tabs, customTimed, customIcon
  // The tabs with no challenges yet, as on
  // a first launch.
  case tabsEmpty
  case editAttempt, logTimed, logResult
  case goalReached, newGoal, logCalendar
  case logMilestone
  case challengeSettings, customSettings
  case storeError
}
