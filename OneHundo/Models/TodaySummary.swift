import Foundation

/// The line above the challenge list's
/// cards: how many are done today.
enum TodaySummary {
  /// "2 of 4 challenges done today", from
  /// the active ones in `challenges`. Nil
  /// with none active. Any log counts, also
  /// one short of its target and the test
  /// on the start day.
  static func text(
    _ challenges: [Challenge],
    on day: Date,
    in cal: Calendar = .current
  ) -> String? {
    let active = challenges.filter {
      !$0.isCompleted
    }
    let done = active.count {
      $0.attempt(on: day, in: cal) != nil
    }
    switch active.count {
    case 0:
      return nil
    case 1:
      return String(localized: """
        \(done) of 1 challenge done today
        """)
    default:
      let total = active.count
      return String(localized: """
        \(done) of \(total) challenges done \
        today
        """)
    }
  }
}
