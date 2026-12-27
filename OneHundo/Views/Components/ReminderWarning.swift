import SwiftUI

private struct BlockedKey: EnvironmentKey {
  static let defaultValue = false
}

extension EnvironmentValues {
  /// Local to this device, never synced.
  var remindersBlocked: Bool {
    get { self[BlockedKey.self] }
    set { self[BlockedKey.self] = newValue }
  }
}

struct ReminderWarning: View {
  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text("""
        Notifications are off on this \
        device. Turn them on to receive \
        reminders.
        """)
        .font(.callout)
        .wrapsText()
      let path = UIApplication
        .openNotificationSettingsURLString
      if let url = URL(string: path) {
        Link(
          "Open Settings", destination: url
        )
        .testID("openSettings")
      }
    }
  }
}
