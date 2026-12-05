import UIKit

/// The iPhone Duo's inner screen (open), in
/// points (3x), from the Xcode 27.1
/// simulator's device profile. Its pixel
/// size is App Store Connect's Duo
/// screenshot size.
enum Duo {
  static let inner = CGSize(
    width: 669,
    height: 951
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
}
