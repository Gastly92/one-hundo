import SwiftUI

/// How a built-in challenge is done and its
/// form tips, under a
/// "Good form" heading. On the challenge
/// screen the heading opens and closes
/// them (`folds`, starting closed); in
/// the enroll intro they always show.
struct FormTips: View {
  let builtIn: BuiltIn
  let folds: Bool

  init(
    _ builtIn: BuiltIn, folds: Bool = false
  ) {
    self.builtIn = builtIn
    self.folds = folds
  }

  var body: some View {
    if folds {
      DisclosureGroup {
        list.padding(.top, 8)
      } label: {
        heading
      }
    } else {
      LeadingStack(spacing: 8) {
        heading
        list
      }
    }
  }

  private var heading: some View {
    Text("Good form")
      .font(.headline)
      .foregroundStyle(.primary)
  }

  private var list: some View {
    LeadingStack(spacing: 10) {
      Text(builtIn.howTo)
        .wrapsText()
      ForEach(
        builtIn.tips, id: \.self
      ) { tip in
        Label(
          tip,
          systemImage: "checkmark.circle"
        )
        .wrapsText()
      }
    }
    .fullWidth(.leading)
  }
}
