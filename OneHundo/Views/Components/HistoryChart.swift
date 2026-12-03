import Charts
import SwiftUI

/// A challenge's counts over time, oldest
/// first, as a line in its color; until
/// there are two, a note saying the line
/// comes with more days.
struct HistoryChart: View {
  let challenge: Challenge

  @ScaledMetric(relativeTo: .body)
  private var height: CGFloat = 180

  @Environment(\.locale)
  private var locale

  init(_ challenge: Challenge) {
    self.challenge = challenge
  }

  @ViewBuilder
  var body: some View {
    if challenge.hasChart {
      chart
    } else {
      Text("""
        Log a couple of days to see your \
        progress here.
        """)
        .font(.subheadline)
        .foregroundStyle(.secondary)
        .testID("chartEmpty")
    }
  }

  private var chart: some View {
    Chart(challenge.oldestFirst) { attempt in
      let day = PlottableValue.value(
        "Day", attempt.noon(), unit: .day
      )
      let count = PlottableValue.value(
        "Count", attempt.count
      )
      LineMark(x: day, y: count)
      PointMark(x: day, y: count)
    }
    .chartXAxis {
      AxisMarks { _ in
        AxisGridLine()
        AxisTick()
        AxisValueLabel(
          format: Date.FormatStyle
            .axisDay(in: locale)
        )
      }
    }
    .foregroundStyle(challenge.color)
    .frame(height: min(height, 320))
    .testID("historyChart")
  }
}
