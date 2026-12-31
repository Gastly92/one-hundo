import SwiftData
import SwiftUI

/// Starting a custom challenge, on one form:
/// name, unit, today's test, goal, daily
/// increase, reminder and icon.
struct CustomChallengeView: View {
  /// Closes the Add challenge sheet: once
  /// the challenge is saved, or on Cancel.
  let onClose: (() -> Void)?
  /// The ID of a row to open scrolled to,
  /// e.g. `IconSection.shapes`.
  let scrollTo: String?

  @Environment(\.modelContext)
  private var modelContext
  @State private var countInvalid = false
  @State private var goalInvalid = false
  private var saver = SaveAction()
  @State private var draft: ChallengeDraft

  /// `unit` starts the form on another unit,
  /// `scrollTo` scrolled to that row (screen
  /// states).
  init(
    unit: CountUnit = .reps,
    scrollTo: String? = nil,
    onClose: (() -> Void)? = nil
  ) {
    self.onClose = onClose
    self.scrollTo = scrollTo
    var start = ChallengeDraft()
    start.unit = unit
    _draft = State(initialValue: start)
  }

  var body: some View {
    ScrollViewReader { proxy in
      form.onAppear {
        if let scrollTo {
          proxy.scrollTo(
            scrollTo, anchor: .center
          )
        }
      }
    }
  }

  private var form: some View {
    Form {
      CustomSections(
        draft: $draft, locked: false
      )
      test
      PlanSections(
        invalid: $goalInvalid,
        draft: $draft,
        goals: draft.quickGoals,
        note: countInvalid
          ? "" : draft.paceText
      )
      IconSection(draft: $draft)
    }
    .scrollDismissesKeyboard(.interactively)
    .safeAreaInset(edge: .bottom) {
      startBar
    }
    .navigationTitle("Custom challenge")
    .saveAlert(saver.alert)
    .navigationBarTitleDisplayMode(.inline)
    .toolbar { CancelItem(action: onClose) }
  }

  private var test: some View {
    Section {
      Text("""
        Warm up, then do as many as you can \
        in one go. This is your starting \
        point.
        """)
        .font(.subheadline)
      NumberEntry(
        value: $draft.startingCount,
        invalid: $countInvalid,
        id: "testCount",
        range: 0...999
      )
      .buttonStyle(.borderless)
      if draft.unit != .reps {
        Text(draft.unit.name)
          .foregroundStyle(.secondary)
          .fullWidth()
      }
    } header: {
      SectionTitle("Test yourself")
    }
  }

  /// Start, on a solid background below the
  /// form.
  private var startBar: some View {
    Button {
      start()
    } label: {
      Text("Start").fullWidth()
    }
    .buttonStyle(.borderedProminent)
    .controlSize(.large)
    .disabled(
      !draft.canStart || countInvalid
        || goalInvalid
    )
    .testID("customStart")
    .padding()
    .background(
      Color(.systemGroupedBackground)
    )
  }

  private func start() {
    saver.save(in: modelContext) {
      draft.start(into: modelContext)
    } success: { _ in
      onClose?()
    }
  }
}
