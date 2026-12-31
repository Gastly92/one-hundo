import SwiftUI

/// One segment a step, filled up to the
/// current one. Hidden from VoiceOver: the
/// step count next to it says the same.
struct StepSegments: View {
  let step: Int
  let total: Int

  var body: some View {
    HStack(spacing: 6) {
      ForEach(1...total, id: \.self) {
        Capsule()
          .fill(
            $0 <= step
              ? Color.accentColor
              : Color(.systemGray4)
          )
          .frame(height: 6)
      }
    }
    .accessibilityHidden(true)
  }
}
