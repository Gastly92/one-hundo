import Foundation

/// A part of the way to the goal that the
/// result screen celebrates, in percent.
/// Nothing is stored: each log is judged
/// from the best before it.
enum Milestone: Int, CaseIterable {
  case quarter = 25
  case half = 50
  case threeQuarters = 75

  /// The furthest one a log of `count`
  /// passes, when the best before it was
  /// `best`. Nil at the goal, which has its
  /// own celebration.
  static func crossed(
    from best: Int, to count: Int, goal: Int
  ) -> Self? {
    guard count < goal else {
      return nil
    }
    return allCases.last {
      let mark = goal * $0.rawValue
      return best * 100 < mark
        && count * 100 >= mark
    }
  }

  /// The result screen's title.
  var title: String {
    switch self {
    case .quarter:
      String(localized: """
        A quarter of the way!
        """)
    case .half:
      String(localized: "Halfway there!")
    case .threeQuarters:
      String(localized: """
        Three quarters there!
        """)
    }
  }
}
