import Foundation

extension Challenge {
  static let customKind = "custom"

  var unit: CountUnit {
    get {
      CountUnit(rawValue: unitRaw) ?? .reps
    }
    set { unitRaw = newValue.rawValue }
  }

  var marker: Marker {
    get {
      Marker(rawValue: markerName) ?? .circle
    }
    set { markerName = newValue.rawValue }
  }

  var isCustom: Bool {
    kind == Self.customKind
  }

  var builtIn: BuiltIn? {
    BuiltIn.with(id: kind)
  }

  /// The name to show: a built-in's name in
  /// the user's language (the stored name is
  /// in whatever language it was started
  /// in), or a custom challenge's own name.
  var displayName: String {
    builtIn?.name ?? name
  }

  /// All attempts, in no particular order,
  /// treating a nil relationship as none.
  /// (Written without `?? []`: SwiftData
  /// returns [] for nil, so that fallback
  /// could never run in tests and would fail
  /// the coverage gate.)
  var allAttempts: [Attempt] {
    let lists = [attempts].compactMap(\.self)
    return Array(lists.joined())
  }

  /// Attempts, newest day first.
  var sortedAttempts: [Attempt] {
    allAttempts.sorted { $0.day > $1.day }
  }

  /// Attempts, oldest first (the history
  /// chart, left to right).
  var oldestFirst: [Attempt] {
    sortedAttempts.reversed()
  }

  /// Whether there's a line to draw: two
  /// attempts or more.
  var hasChart: Bool {
    allAttempts.count > 1
  }

  /// The attempt logged on the same calendar
  /// day as `day`, if any. That day counts
  /// as done, including the start day: the
  /// starting test is that day's attempt.
  func attempt(
    on day: Date,
    in cal: Calendar = .current
  ) -> Attempt? {
    let number = cal.day(of: day)
    return allAttempts.first {
      $0.day == number
    }
  }

  /// Whether the goal was reached and the
  /// challenge set aside, until a new goal
  /// continues it. It keeps its history.
  var isCompleted: Bool {
    completedDate != nil
  }

  /// Sets the challenge aside as completed,
  /// reached on `date`.
  func complete(on date: Date = Date()) {
    completedDate = date
  }

  /// Whether a logged entry reaches the
  /// goal. The starting test is an entry,
  /// corrected like any other; the stored
  /// starting count is no evidence, even
  /// with no entries left (it still sets
  /// the next target).
  private var hasEarnedGoal: Bool {
    allAttempts.contains { $0.count >= goal }
  }

  /// A win stands on the history: once no
  /// entry reaches the goal, a completed
  /// challenge is active again. Run after
  /// a correction on this device only,
  /// never on what iCloud brings in: a
  /// sync can deliver a challenge before
  /// its attempts, and would take a real
  /// win away on every device
  /// (`docs/UX-REVIEW.md`, A4).
  func reopenIfUnearned() {
    guard isCompleted, !hasEarnedGoal
    else { return }
    completedDate = nil
  }

  /// Deletes `attempt` from the history. A
  /// win it alone earned goes with it.
  func remove(_ attempt: Attempt) {
    attempts?.removeAll { $0 == attempt }
    modelContext?.delete(attempt)
    reopenIfUnearned()
  }

  /// The new goal to suggest: half as much
  /// again over the goal, or over the
  /// count if it went past the goal (so
  /// the suggestion is always higher).
  var suggestedGoal: Int {
    Progression.nextGoal(
      after: max(goal, currentCount)
    )
  }

  /// Continues a challenge with a new goal,
  /// active again.
  func keepGoing(to goal: Int) {
    self.goal = goal
    completedDate = nil
  }

  /// Card text for `day`: "Try 6 today",
  /// "Done: 6" once logged, or "Reached 100"
  /// once completed.
  func todayText(
    on day: Date = Date(),
    in cal: Calendar = .current
  ) -> String {
    if isCompleted {
      let text = unit.format(goal)
      return String(
        localized: "Reached \(text)"
      )
    }
    if let done = attempt(on: day, in: cal) {
      let text = unit.format(done.count)
      return String(
        localized: "Done: \(text)"
      )
    }
    let next = target(on: day, in: cal)
    let text = unit.format(next)
    return String(
      localized: "Try \(text) today"
    )
  }

  /// The Today button and card menu item:
  /// "Log attempt", or "Edit today" once
  /// logged.
  func logButtonTitle(
    on day: Date = Date(),
    in cal: Calendar = .current
  ) -> String {
    attempt(on: day, in: cal) == nil
      ? String(localized: "Log attempt")
      : String(localized: "Edit today")
  }

  /// Shown when logging a day that already
  /// has an attempt, which a new log
  /// replaces.
  func replacementNote(
    on day: Date,
    with count: Int,
    in cal: Calendar = .current
  ) -> String? {
    guard let old = attempt(on: day, in: cal)
    else { return nil }
    let before = unit.format(old.count)
    let after = unit.format(count)
    var style = Date.FormatStyle.dateTime
      .year().month().day()
    style.timeZone = cal.timeZone
    let date = day.formatted(style)
    return String(localized: """
      Replace \(before) with \(after) on \
      \(date)?
      """)
  }

  /// The count a day's target builds on: the
  /// latest attempt before that day, or the
  /// starting count if there is none. Missed
  /// days don't change it, and logging today
  /// doesn't move today's target.
  func baseline(
    before day: Date,
    in cal: Calendar = .current
  ) -> Int {
    let number = cal.day(of: day)
    let earlier = allAttempts.filter {
      $0.day < number
    }
    let last = latest(of: earlier)
    return last?.count ?? startingCount
  }

  /// The suggested count for `day`, e.g.
  /// "Try 6 today".
  func target(
    on day: Date = Date(),
    in cal: Calendar = .current
  ) -> Int {
    let base = baseline(before: day, in: cal)
    return Progression.target(
      baseline: base,
      step: dailyIncrease,
      goal: goal
    )
  }

  /// The latest logged count, or the
  /// starting count if nothing is logged
  /// yet.
  var currentCount: Int {
    let last = latest(of: allAttempts)
    return last?.count ?? startingCount
  }

  /// Progress toward the goal, from 0 to 1
  /// (current / goal).
  var progress: Double {
    Progression.progress(
      current: currentCount, goal: goal
    )
  }

  /// Estimated days left to reach the goal
  /// at the current pace.
  var daysToGoal: Int {
    Progression.daysToGoal(
      from: currentCount,
      goal: goal,
      step: dailyIncrease
    )
  }

  /// Whether there's a count to speak of:
  /// an entry in the history.
  var hasHistory: Bool {
    !allAttempts.isEmpty
  }

  /// Whether the latest logged count is at
  /// the goal. Never with an empty
  /// history: the starting count alone
  /// reaches no goal.
  var isGoalReached: Bool {
    hasHistory && currentCount >= goal
  }

  /// The highest count ever, including the
  /// starting test.
  var personalBest: Int {
    best(of: allAttempts)
  }

  /// Number of days with an attempt (the
  /// starting test counts). Missed days are
  /// fine; this is shown instead of a
  /// streak.
  var daysLogged: Int {
    Set(allAttempts.map(\.day)).count
  }

  /// The best count on any day other than
  /// `day`'s, or the starting count. Logging
  /// a day replaces that day's count, so
  /// it's left out when checking for a new
  /// best.
  func best(
    excludingDayOf day: Date,
    in cal: Calendar = .current
  ) -> Int {
    let number = cal.day(of: day)
    let others = allAttempts.filter {
      $0.day != number
    }
    return best(of: others)
  }

  /// Logs a count from the Log attempt sheet
  /// and says how it went: whether it hit
  /// that day's target, whether it's a new
  /// personal best, and the next target.
  /// Reaching the goal completes the
  /// challenge (a new goal continues it);
  /// one already won keeps its date.
  /// Correcting a day to below the goal
  /// takes back a win no other entry
  /// earned.
  @discardableResult
  func recordAttempt(
    count: Int,
    on date: Date = Date(),
    in cal: Calendar = .current
  ) -> LogOutcome {
    let dayTarget = target(on: date, in: cal)
    let top = best(
      excludingDayOf: date, in: cal
    )
    logAttempt(
      count: count, on: date, in: cal
    )
    if count < goal {
      reopenIfUnearned()
    } else if !isCompleted {
      complete(on: date)
    }
    return LogOutcome(
      count: count,
      target: dayTarget,
      goal: goal,
      nextTarget: Progression.target(
        baseline: currentCount,
        step: dailyIncrease,
        goal: goal
      ),
      isNewBest: count > top,
      unit: unit
    )
  }

  /// Logs a count for the day of `date`,
  /// with that day's target, at `now`.
  /// Logging the same day again replaces
  /// that day's count, keeping one attempt
  /// per day.
  @discardableResult
  func logAttempt(
    count: Int,
    on date: Date = Date(),
    in cal: Calendar = .current,
    at now: Date = .now
  ) -> Attempt {
    let aim = target(on: date, in: cal)
    if let old = attempt(on: date, in: cal) {
      old.count = count
      old.date = date
      old.target = aim
      old.loggedAt = now
      return old
    }
    let new = Attempt(
      date: date,
      count: count,
      target: aim,
      in: cal,
      at: now
    )
    modelContext?.insert(new)
    if attempts == nil { attempts = [] }
    attempts?.append(new)
    return new
  }

  /// The latest day's of `attempts`, if
  /// any.
  private func latest(
    of attempts: [Attempt]
  ) -> Attempt? {
    attempts.max { $0.day < $1.day }
  }

  /// The highest of `attempts` and the
  /// starting count.
  private func best(
    of attempts: [Attempt]
  ) -> Int {
    let top =
      attempts.map(\.count).max() ?? 0
    return max(startingCount, top)
  }
}
