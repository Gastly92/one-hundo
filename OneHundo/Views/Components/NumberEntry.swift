import SwiftUI

/// A big number with − / + buttons; tap the
/// number to type it on the number pad.
/// Shared by the enroll flow, the custom
/// challenge form, and logging attempts.
struct NumberEntry: View {
  @Binding var value: Int
  @Binding var invalid: Bool
  let range: ClosedRange<Int>
  /// Prefix for accessibility identifiers:
  /// `<id>.field`, `<id>.plus`,
  /// `<id>.minus`.
  let id: String

  init(
    value: Binding<Int>,
    invalid: Binding<Bool>,
    id: String,
    range: ClosedRange<Int> = 0...9999
  ) {
    _value = value
    _invalid = invalid
    self.range = range
    self.id = id
  }

  // The number scales fully with the user's
  // text size setting. The − / + buttons
  // grow less, so a three-digit number and
  // both buttons still fit across the
  // screen.
  @ScaledMetric(relativeTo: .largeTitle)
  private var numberSize: CGFloat = 56
  @ScaledMetric(relativeTo: .body)
  private var buttonBase: CGFloat = 44
  private var buttonSize: CGFloat {
    min(buttonBase, 56)
  }

  var body: some View {
    HStack(spacing: 8) {
      stepButton("minus", "Decrease", by: -1)
        .testID("\(id).minus")
      field
      stepButton("plus", "Increase", by: 1)
        .testID("\(id).plus")
    }
    .fullWidth()
    .sensoryFeedback(
      .selection, trigger: value
    )
  }

  /// Read the same state the form checks.
  /// An empty field stays empty even after
  /// scrolling a form row out of view.
  private var input: Binding<String> {
    Binding {
      invalid ? "" : String(value)
    } set: { text in
      let number = NumberText.clean(
        text, in: range
      ).value
      invalid = number == nil
      value = number ?? range.lowerBound
    }
  }

  private var field: some View {
    TextField("0", text: input)
      .keyboardType(.numberPad)
      .multilineTextAlignment(.center)
      .font(.system(
        size: numberSize,
        weight: .bold,
        design: .rounded
      ))
      .monospacedDigit()
      .frame(minWidth: 100)
      .testID("\(id).field")
  }

  private func stepButton(
    _ sign: String,
    _ label: LocalizedStringKey,
    by delta: Int
  ) -> some View {
    Button {
      invalid = false
      value = NumberText.clamp(
        value + delta, to: range
      )
    } label: {
      Image(
        systemName: "\(sign).circle.fill"
      )
        .font(.system(size: buttonSize))
        .symbolRenderingMode(.hierarchical)
    }
    .accessibilityLabel(label)
    .disabled(!range.contains(value + delta))
  }
}
