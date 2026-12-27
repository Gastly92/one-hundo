import SwiftData
import SwiftUI

/// Log a new attempt (today by default, or a
/// past day), or edit an existing one. After
/// saving, shows a small celebration or an
/// encouraging message; reaching the goal
/// gets confetti and a new goal to pick.
struct LogAttemptView: View {
  let challenge: Challenge
  /// The attempt being edited, or nil to log
  /// a new one.
  let attempt: Attempt?

  @Environment(\.dismiss)
  private var dismiss
  @Environment(\.modelContext)
  private var modelContext
  @State private var countInvalid = false
  private var saver = SaveAction()

  @State private var count: Int
  @State private var date: Date
  @State private var outcome: LogOutcome?
  /// Whether the calendar under the day is
  /// open.
  @State private var picking: Bool
  @State private var bounce = 0
  @ScaledMetric(relativeTo: .largeTitle)
  private var iconSize: CGFloat = 72

  /// The latest day that can be picked.
  private let today: Date

  /// `now` is today (a new attempt's default
  /// day). `outcome` and `picking` let UI
  /// tests open the result or the calendar
  /// directly (see `ScreenHost`).
  init(
    _ challenge: Challenge,
    editing attempt: Attempt? = nil,
    on now: Date = Date(),
    outcome: LogOutcome? = nil,
    picking: Bool = false
  ) {
    self.challenge = challenge
    self.attempt = attempt
    today = now
    let start = attempt?.count
      ?? challenge.target(on: now)
    _count = State(initialValue: start)
    let day = attempt?.noon() ?? now
    _date = State(initialValue: day)
    _outcome = State(initialValue: outcome)
    _picking = State(initialValue: picking)
  }

  private var color: Color {
    challenge.color
  }

  private var title: Text {
    attempt == nil
      ? Text("Log attempt")
      : Text("Edit attempt")
  }

  /// Set when a new log would replace that
  /// day's attempt (one attempt per day).
  private var replacementNote: String? {
    guard attempt == nil else {
      return nil
    }
    return challenge
      .replacementNote(on: date, with: count)
  }

  var body: some View {
    NavigationStack { page }
      .saveAlert(saver.alert)
      .sensoryFeedback(
        .success, trigger: outcome
      )
  }

  private var page: some View {
    content
      .navigationTitle(title)
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        if outcome == nil { buttons }
      }
  }

  @ViewBuilder
  private var content: some View {
    if let outcome {
      result(outcome)
    } else {
      form
    }
  }

  @ToolbarContentBuilder
  private var buttons: some ToolbarContent {
    ToolbarItem(
      placement: .cancellationAction
    ) {
      Button("Cancel") { dismiss() }
    }
    ToolbarItem(
      placement: .confirmationAction
    ) {
      Button {
        save()
      } label: {
        if replacementNote == nil {
          Text("Save")
        } else {
          Text("Replace")
        }
      }
      .disabled(countInvalid)
      .testID("logSaveButton")
    }
  }

  private var form: some View {
    ScrollView {
      LeadingStack(spacing: 24) {
        Text("How many did you do?")
          .font(.title2.bold())
        NumberEntry(
          value: $count,
          invalid: $countInvalid,
          id: "logCount"
        )
        if challenge.unit != .reps {
          Text(challenge.unit.name)
            .foregroundStyle(.secondary)
            .fullWidth()
        }
        dateRow
        if let replacementNote,
          !countInvalid {
          Text(replacementNote)
            .font(.headline)
            .wrapsText()
            .testID("replaceNote")
        }
        if picking { dayPicker }
      }
      .padding()
    }
    .scrollDismissesKeyboard(.interactively)
  }

  /// A new attempt can pick its day; an
  /// edited one keeps its own.
  @ViewBuilder
  private var dateRow: some View {
    if attempt == nil {
      dayButton
    } else {
      LabeledContent("Date") { dayText }
    }
  }

  /// The day in our own words: the system's
  /// compact picker chose its own format,
  /// which changed between runs.
  private var dayText: some View {
    let style = Date.FormatStyle.dayText(
      date, now: today
    )
    return Text(date, format: style)
      .wrapsText()
      .testID("attemptDate")
  }

  /// The day; a tap opens or closes the
  /// calendar below it.
  private var dayButton: some View {
    Button {
      withAnimation { picking.toggle() }
    } label: {
      LabeledContent("Date") {
        dayText
          .foregroundStyle(
            picking ? color : Color.primary
          )
          .padding(.horizontal, 12)
          .padding(.vertical, 6)
          .background(
            .fill.tertiary, in: Capsule()
          )
      }
    }
    .buttonStyle(.plain)
    .testID("logDate")
  }

  private var dayPicker: some View {
    DatePicker(
      "Date",
      selection: $date,
      in: ...today,
      displayedComponents: .date
    )
    .datePickerStyle(.graphical)
    .labelsHidden()
    .tint(color)
    .testID("logCalendar")
  }

  private func result(
    _ outcome: LogOutcome
  ) -> some View {
    VStack(spacing: 20) {
      Spacer()
      Image(systemName: outcome.symbol)
        .font(.system(size: iconSize))
        .foregroundStyle(color)
        .symbolEffect(.bounce, value: bounce)
        .accessibilityHidden(true)
      Text(outcome.title)
        .font(.largeTitle.bold())
        .testID("logOutcomeTitle")
      Text(outcome.message)
        .font(.title3)
        .multilineTextAlignment(.center)
        .wrapsText()
        .foregroundStyle(.secondary)
      if outcome.isNewBest { newBest }
      Spacer()
      if outcome.reachedGoal { newGoalLink }
      doneButton
        .buttonStyle(.borderedProminent)
    }
    .controlSize(.large)
    .padding()
    .overlay {
      if outcome.reachedGoal { Confetti() }
    }
    .onAppear { bounce += 1 }
  }

  /// Done leaves a reached goal completed;
  /// a new goal continues it.
  private var doneButton: some View {
    Button {
      dismiss()
    } label: {
      Text("Done").fullWidth()
    }
    .testID("logDoneButton")
  }

  private var newGoalLink: some View {
    NavigationLink {
      NewGoalView(challenge) { dismiss() }
    } label: {
      Text("Set a new goal").fullWidth()
    }
    // Secondary to Done; primary-colored
    // text stays easy to read in dark mode.
    .buttonStyle(.bordered)
    .tint(.primary)
    .testID("setNewGoal")
  }

  private var newBest: some View {
    HStack(spacing: 6) {
      Image(systemName: "star.fill")
        .foregroundStyle(color)
        .accessibilityHidden(true)
      Text("New personal best!")
        .wrapsText()
        .testID("newBestBadge")
    }
    .font(.headline)
    .padding(.horizontal, 14)
    .padding(.vertical, 8)
    .background(
      color.opacity(0.18), in: Capsule()
    )
  }

  private func save() {
    saver.save(in: modelContext) {
      challenge.recordAttempt(
        count: count,
        on: attempt?.noon() ?? date
      )
    } success: { result in
      withAnimation { outcome = result }
    }
  }
}
