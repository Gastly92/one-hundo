import UIKit

/// Where `AppStoreTests` draws its
/// screenshots.
extension AppStoreTests {
  /// A size App Store Connect takes, in
  /// pixels, and what's added to the file
  /// name.
  struct Output {
    let suffix: String
    let pixels: (width: Int, height: Int)
  }

  /// A phone the screens are drawn on, its
  /// safe area, and the sizes saved.
  struct Device {
    let phone: Poster.Phone
    let insets: UIEdgeInsets
    let outputs: [Output]
    /// The Duo's outer screen, where a
    /// shot can show another screen.
    var closed = false
  }

  /// A 6.9-inch iPhone, saved large (e.g.
  /// 17 Pro Max) and medium (6.3-inch, e.g.
  /// 17 Pro, the one App Store Connect
  /// requires); the iPhone Duo open and
  /// closed.
  static let devices = [
    Device(
      phone: .proMax,
      insets: UIEdgeInsets(
        top: 62,
        left: 0,
        bottom: 34,
        right: 0
      ),
      outputs: [
        Output(
          suffix: "",
          pixels: (1320, 2868)
        ),
        Output(
          suffix: "-medium",
          pixels: (1206, 2622)
        ),
      ]
    ),
    Device(
      phone: .duo,
      insets: Duo.innerInsets,
      outputs: [
        Output(
          suffix: "-duo",
          pixels: (2007, 2853)
        ),
      ]
    ),
    Device(
      phone: .duoOuter,
      insets: Duo.outerInsets,
      outputs: [
        Output(
          suffix: "-duo-outer",
          pixels: (1398, 2034)
        ),
      ],
      closed: true
    ),
  ]
}
