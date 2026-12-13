import SwiftData
import SwiftUI
import UIKit

@main
struct OneHundoApp: App {
  private let launch: AppLaunch

  init() {
    let info = ProcessInfo.processInfo
    launch = AppLaunch(
      arguments: info.arguments
    )
    if launch.isUITesting {
      // No UIKit animations (screen pushes,
      // sheets, menus): a long-press that
      // lands while a screen is still
      // sliding in turns into a tap.
      UIView.setAnimationsEnabled(false)
    }
  }

  var body: some Scene {
    WindowGroup {
      #if CLOUDKIT_SCHEMA
      SchemaProgress()
      #else
      content
      #endif
    }
  }

  @ViewBuilder
  private var content: some View {
    switch launch.store {
    case .success(let container):
      Group {
        if let screen = launch.screen {
          ScreenHost(
            screen: screen,
            jumpable: launch.jumpable
          )
        } else {
          RootView(
            notifier: launch.notifier,
            restore: launch.restore
          )
        }
      }
      .modelContainer(container)
    case .failure(let error):
      StoreErrorView(
        details: error.localizedDescription
      )
    }
  }
}

#if CLOUDKIT_SCHEMA
private struct SchemaProgress: View {
  @State private var status = "Uploading…"

  var body: some View {
    Text(verbatim: status)
      .padding()
      .task {
        do {
          try await Task.detached {
            let id =
              "iCloud.com.gastly92.onehundo"
            try CloudKitSchema.upload(
              container: id,
              models: [
                Challenge.self, Attempt.self
              ]
            )
          }.value
          status = "Check CloudKit Console"
        } catch {
          status = error.localizedDescription
        }
      }
  }
}
#endif
