import SwiftUI

/// A bar filled up to `value` (0 to 1),
/// thicker than the system's. Hidden from
/// VoiceOver: the text next to it says the
/// same.
struct ProgressBar: View {
  private static let height: CGFloat = 8

  let value: Double
  let color: Color

  var body: some View {
    Capsule()
      .fill(Color(.systemGray4))
      .overlay {
        GeometryReader { space in
          Capsule()
            .fill(color)
            .frame(
              width: width(in: space.size)
            )
        }
      }
      .frame(height: Self.height)
      .accessibilityHidden(true)
  }

  /// A small start still shows as a dot.
  private func width(
    in size: CGSize
  ) -> CGFloat {
    let part = size.width * value
    return value > 0
      ? max(part, Self.height) : 0
  }
}
