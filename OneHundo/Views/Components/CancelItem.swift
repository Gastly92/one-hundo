import SwiftUI

/// Cancel in the top bar of a page inside
/// the Add challenge sheet. On the trailing
/// side, as the back arrow leads.
struct CancelItem: ToolbarContent {
  let action: (() -> Void)?

  var body: some ToolbarContent {
    ToolbarItem(
      placement: .topBarTrailing
    ) {
      Button("Cancel") { action?() }
    }
  }
}
