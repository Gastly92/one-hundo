import SwiftUI

/// Under a month with logged days: how many,
/// and which challenge each marker is.
struct MonthLegend: View {
  /// "4 days logged".
  let summary: String
  let challenges: [Challenge]

  /// Room for a marker and its name. Fewer
  /// columns fit as text grows.
  @ScaledMetric private var width: CGFloat

  init(
    _ summary: String,
    challenges: [Challenge]
  ) {
    self.summary = summary
    self.challenges = challenges
    _width = ScaledMetric(wrappedValue: 130)
  }

  private var columns: [GridItem] {
    let size = GridItem.Size.adaptive(
      minimum: width
    )
    return [
      GridItem(size, alignment: .topLeading),
    ]
  }

  var body: some View {
    LeadingStack(spacing: 12) {
      Text(summary)
        .font(.headline)
        .testID("monthSummary")
      LazyVGrid(
        columns: columns,
        alignment: .leading,
        spacing: 8
      ) {
        ForEach(challenges) { name($0) }
      }
    }
    .fullWidth(.leading)
  }

  private func name(
    _ challenge: Challenge
  ) -> some View {
    HStack(alignment: .firstTextBaseline) {
      Image(
        systemName: challenge.marker.symbol
      )
        .foregroundStyle(challenge.color)
        .accessibilityHidden(true)
      Text(challenge.displayName)
        .wrapsText()
    }
    .font(.subheadline)
  }
}
