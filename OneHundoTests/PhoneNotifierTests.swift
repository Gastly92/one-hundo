@testable import OneHundo
import UserNotifications
import XCTest

/// `PhoneNotifier` against a stand-in for
/// the phone's notification center.
@MainActor
final class PhoneNotifierTests: XCTestCase {
  func testAsksForAlertsAndSounds() async {
    let hub = FakeHub()
    await PhoneNotifier(hub: hub).ask()
    XCTAssertEqual(hub.log, ["ask"])
    XCTAssertEqual(
      hub.options, [.alert, .sound]
    )
  }

  func testDeviceAccessChanges() async {
    let hub = FakeHub()
    let phone = PhoneNotifier(hub: hub)
    let unknown = await phone.blocked()
    XCTAssertFalse(unknown)
    hub.status = .denied
    let denied = await phone.blocked()
    XCTAssertTrue(denied)
    hub.status = .authorized
    let allowed = await phone.blocked()
    XCTAssertFalse(allowed)
    XCTAssertTrue(hub.log.isEmpty)
  }

  func testReadWithoutPrompt() async {
    let phone = PhoneNotifier()
    let denied = await phone.blocked()
    let hub = UNUserNotificationCenter
      .current()
    let status = await hub.permission()
    XCTAssertEqual(denied, status == .denied)
  }

  func testReplacesWhatIsPending() async {
    let hub = FakeHub()
    let reminder = Reminder(
      id: "pushups",
      title: "Title",
      body: "Body",
      date: .now
    )
    await PhoneNotifier(hub: hub)
      .replace(with: [reminder.request()])
    XCTAssertEqual(
      hub.log, ["clear", "add pushups"]
    )
  }
}

/// Records what `PhoneNotifier` asks of the
/// notification center.
@MainActor
private final class FakeHub:
  NotificationHub {
  var status: UNAuthorizationStatus =
    .notDetermined

  func permission()
    -> UNAuthorizationStatus {
    status
  }

  private(set) var log: [String] = []
  private(set) var options:
    UNAuthorizationOptions = []

  func requestAuthorization(
    options: UNAuthorizationOptions
  ) -> Bool {
    log.append("ask")
    self.options = options
    return true
  }

  func removeAllPendingNotificationRequests(
  ) {
    log.append("clear")
  }

  func add(
    _ request: UNNotificationRequest
  ) {
    let id = request.identifier
    log.append("add \(id)")
  }
}
