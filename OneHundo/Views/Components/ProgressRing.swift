import SwiftUI

/// The challenge screen's ring: the current
/// count out of the goal, and below it what
/// that count is. Read out as one.
struct ProgressRing: View {
  let challenge: Challenge

  init(_ challenge: Challenge) {
    self.challenge = challenge
  }

  @ScaledMetric(relativeTo: .largeTitle)
  private var countSize: CGFloat = 44
  @ScaledMetric(relativeTo: .largeTitle)
  private var ringSize: CGFloat = 180

  private static let stroke = StrokeStyle(
    lineWidth: 14, lineCap: .round
  )

  private var color: Color {
    challenge.color
  }

  var body: some View {
    let label = challenge.ringLabel
    VStack(spacing: 8) {
      ring
      Text(label)
        .font(.subheadline)
        .multilineTextAlignment(.center)
        .wrapsText()
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(label)
    .accessibilityValue(
      challenge.progressText
    )
  }

  private var ring: some View {
    let size = min(ringSize, 280)
    let progress = challenge.progress
    return ZStack {
      Circle()
        .stroke(
          color.opacity(0.2), lineWidth: 14
        )
      Circle()
        .trim(from: 0, to: progress)
        .stroke(color, style: Self.stroke)
        .rotationEffect(.degrees(-90))
        .animation(.easeOut, value: progress)
      VStack(spacing: 2) {
        Text("\(challenge.currentCount)")
          .font(.system(
            size: countSize,
            weight: .bold,
            design: .rounded
          ))
          .monospacedDigit()
        Text("of \(challenge.goal)")
          .font(.subheadline)
          .foregroundStyle(.secondary)
      }
    }
    .frame(width: size, height: size)
  }
}
