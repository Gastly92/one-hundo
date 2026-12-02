import UIKit

/// The iPhone Duo's two screens, in points
/// (both 3x), from the Xcode 27.1
/// simulator's device profile: the inner
/// one (open) and the outer one (closed).
/// Their pixel sizes are App Store
/// Connect's Duo screenshot sizes.
enum Duo {
  static let inner = CGSize(
    width: 669,
    height: 951
  )

  static let outer = CGSize(
    width: 466,
    height: 678
  )

  /// Apple publishes none, and the
  /// simulator's inner screen stayed dark
  /// on CI, so these are a Dynamic Island
  /// iPhone's.
  static let innerInsets = UIEdgeInsets(
    top: 62,
    left: 0,
    bottom: 34,
    right: 0
  )

  /// Measured on the simulator: iOS puts
  /// the status bar and tab bar in a column
  /// down the right side.
  static let outerInsets = UIEdgeInsets(
    top: 0,
    left: 0,
    bottom: 0,
    right: 84
  )
}
