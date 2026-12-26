import SwiftUI

extension View {
  func saveAlert(
    _ failure: Binding<SaveFailure?>
  ) -> some View {
    alert(item: failure) { action in
      Alert(
        title: Text(
          "Couldn’t save changes"
        ),
        primaryButton: .default(
          Text("Retry")
        ) {
          Task { @MainActor in
            action.retry()
          }
        },
        secondaryButton: .cancel(
          Text("Cancel")
        )
      )
    }
  }
}
