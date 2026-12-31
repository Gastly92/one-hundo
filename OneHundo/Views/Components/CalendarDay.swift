import SwiftUI

/// A day in the calendar grid: its number,
/// and the shape of each challenge logged
/// that day (in its color, up to
/// `CalendarLog.markers`), on a tile, as a
/// tap opens the day.
struct CalendarDay: View {
  /// The day of the month. Just the
  /// number: a date's day reads "26일" in
  /// Korean, which crowded the grid.
  let number: Int
  let entries: [DayEntry]
  let isToday: Bool

  private var shown: [DayEntry] {
    let most = CalendarLog.markers
    return Array(entries.prefix(most))
  }

  /// How far today's circle reaches past its
  /// number on each side.
  private static let ring: CGFloat = 6

  /// Fits the tallest marker at the largest
  /// size markers grow to.
  private static let markerRow: CGFloat = 16

  var body: some View {
    // More room than the circle reaches, so
    // it clears the markers below. Every day
    // has it, so the numbers stay in line.
    VStack(spacing: Self.ring + 2) {
      // Stops growing while two digits still
      // leave a gap to the next day, and
      // shrinks rather than breaking "26"
      // over two lines on a narrow screen.
      Text(number, format: .number)
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .foregroundStyle(
          isToday ? Color.white : .primary
        )
        .background { todayMark }
        .dynamicTypeSize(
          ...DynamicTypeSize.accessibility1
        )
      markers
    }
    // Room for today's circle on the tile.
    .padding(.top, Self.ring + 2)
    .padding(.bottom, Self.ring)
    // From the top, so every number in a
    // row lines up whatever shapes sit
    // below it (a triangle is taller than a
    // circle).
    .frame(
      maxWidth: .infinity,
      minHeight: 44,
      alignment: .top
    )
    .background(
      entries.isEmpty
        ? Color.clear
        : Color(.secondarySystemBackground),
      in: .rect(cornerRadius: 10)
    )
    .contentShape(Rectangle())
  }

  /// Today: a filled circle behind the
  /// number. Outside the layout, so the
  /// number lines up with the other days.
  @ViewBuilder
  private var todayMark: some View {
    if isToday {
      Circle()
        .fill(Color.accentColor)
        .padding(-Self.ring)
    }
  }

  /// Markers are shapes, not text
  /// (VoiceOver reads their names), so they
  /// stop growing where three still fit a
  /// cell. The row has one height, whatever
  /// shapes are in it (a diamond is taller
  /// than a circle) or none, so tiles match
  /// and numbers line up.
  private var markers: some View {
    HStack(spacing: 1) {
      ForEach(shown) { marker($0) }
    }
    .font(.caption2)
    .dynamicTypeSize(
      ...DynamicTypeSize.large
    )
    .frame(height: Self.markerRow)
  }

  /// Named for VoiceOver, so a day reads as
  /// "5, Push-ups, Sit-ups".
  private func marker(
    _ entry: DayEntry
  ) -> some View {
    let challenge = entry.challenge
    return Image(
      systemName: challenge.marker.symbol
    )
    .foregroundStyle(challenge.color)
    .accessibilityLabel(
      Text(challenge.displayName)
    )
  }
}
