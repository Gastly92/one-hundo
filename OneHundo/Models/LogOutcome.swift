import Foundation

/// What the Log attempt sheet shows after
/// saving: a small celebration or an
/// encouraging message, plus the next
/// target.
struct LogOutcome: Equatable {
  let count: Int
  /// That day's target.
  let target: Int
  let goal: Int
  /// The latest count plus the daily
  /// increase, capped at the goal.
  let nextTarget: Int
  let isNewBest: Bool
  /// The starting test's count.
  let start: Int
  /// The part of the way this log passed.
  let milestone: Milestone?
  let unit: CountUnit

  var hitTarget: Bool { count >= target }
  var reachedGoal: Bool { count >= goal }

  var title: String {
    if reachedGoal {
      String(localized: "Goal reached!")
    } else if let milestone {
      milestone.title
    } else if hitTarget {
      String(localized: "Nice work!")
    } else {
      String(localized: "Every bit counts!")
    }
  }

  var message: String {
    let done = unit.format(count)
    if reachedGoal {
      let goalText = unit.format(goal)
      return String(localized: """
        You hit your goal of \(goalText).
        """)
    }
    let nextText = unit.format(nextTarget)
    guard hitTarget else {
      return String(localized: """
        \(done) logged. Aim for \
        \(nextText) next time.
        """)
    }
    let next = String(localized: """
      Next time, try for \(nextText).
      """)
    return String(localized: """
      You did \(done). \(next)
      """)
  }

  /// With a new best: "You started at 5."
  var startText: String? {
    guard isNewBest, count > start else {
      return nil
    }
    let text = unit.format(start)
    return String(
      localized: "You started at \(text)."
    )
  }

  /// SF Symbol for the result screen.
  var symbol: String {
    if reachedGoal {
      return "trophy.fill"
    }
    if milestone != nil {
      return "flag.fill"
    }
    return hitTarget
      ? "hands.clap.fill"
      : "arrow.up.forward.circle.fill"
  }
}
