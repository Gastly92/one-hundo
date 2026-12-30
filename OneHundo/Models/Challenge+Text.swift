import Foundation

/// What the challenge screen, its card and
/// the log sheet say about a day.
extension Challenge {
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

  /// Under today's count once logged: "Try 7
  /// tomorrow". Nil before that, and once
  /// completed.
  func tomorrowText(
    on day: Date = Date(),
    in cal: Calendar = .current
  ) -> String? {
    guard !isCompleted,
      attempt(on: day, in: cal) != nil
    else { return nil }
    let text = unit.format(nextTarget)
    return String(
      localized: "Try \(text) tomorrow"
    )
  }

  /// The log sheet's question. A custom
  /// name can't be put in a sentence (it may
  /// be "Plank" or "My squats"), so it asks
  /// without one.
  var logQuestion: String {
    if let builtIn {
      return builtIn.logQuestion
    }
    return unit == .reps
      ? String(
        localized: "How many did you do?"
      )
      : String(
        localized: "How long did you go?"
      )
  }

  /// The log sheet's target for the picked
  /// day, e.g. "Target 45 seconds". Nil for
  /// the start day, logged or not: its
  /// entry is a test rather than a try at a
  /// target (as in the day view).
  func targetText(
    on day: Date,
    in cal: Calendar = .current
  ) -> String? {
    guard cal.day(of: day) != startDay else {
      return nil
    }
    let aim = target(on: day, in: cal)
    let text = unit.format(aim)
    return String(
      localized: "Target \(text)"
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
}
