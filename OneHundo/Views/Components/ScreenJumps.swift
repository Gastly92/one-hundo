import SwiftData
import SwiftUI

/// For UI tests (`-screenJumps`): a button
/// for each screen, invisible and
/// unlabelled, in rows of 10 at the top
/// leading corner of `ScreenHost`. A tap
/// resets the sample data for that screen
/// and shows it afresh, so a test needs no
/// new launch (10-15 s on CI). The shown
/// screen's button has the value "shown",
/// so a test knows it changed.
struct ScreenJumps: View {
  @Binding var screen: ScreenID
  @Binding var jumps: Int

  @Environment(\.modelContext)
  private var context

  init(
    screen: Binding<ScreenID>,
    jumps: Binding<Int>
  ) {
    _screen = screen
    _jumps = jumps
  }

  var body: some View {
    VStack(spacing: 0) {
      let rows = ScreenID.rows(of: 10)
      ForEach(rows, id: \.self) { row in
        HStack(spacing: 0) {
          ForEach(row, id: \.self) {
            jump(to: $0)
          }
        }
      }
    }
  }

  /// The hidden button that shows `target`.
  private func jump(
    to target: ScreenID
  ) -> some View {
    let shown = target == screen
    return Button {
      try? AppLaunch.reset(
        context, for: target
      )
      screen = target
      jumps += 1
    } label: {
      Color.clear
        .frame(width: 20, height: 20)
        .contentShape(.rect)
    }
    .testID("show-\(target.rawValue)")
    .accessibilityValue(
      Text(verbatim: shown ? "shown" : "")
    )
  }
}
