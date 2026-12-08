import GarageDomain
import Testing
import UserNotifications

/// M00 notification spike (plan 10.8, 17.2): how many pending requests does the system keep, and
/// which ones? Provisional authorization shows no prompt.
@Suite(.serialized) struct NotificationLimitSpike {
  private let requested = 100

  /// Adds `requested` reminders in identifier order and returns the identifiers the system kept.
  private func kept(delay: (Int) -> TimeInterval) async throws -> [String] {
    let center = UNUserNotificationCenter.current()
    _ = try await center.requestAuthorization(options: [.alert, .provisional])
    let status = await center.notificationSettings().authorizationStatus
    try #require(status == .provisional || status == .authorized, "notification authorization status \(status.rawValue)")
    center.removeAllPendingNotificationRequests()
    for index in 0..<requested {
      let content = UNMutableNotificationContent()
      content.title = "Spike \(index)"
      let trigger = UNTimeIntervalNotificationTrigger(timeInterval: delay(index), repeats: false)
      try await center.add(
        UNNotificationRequest(identifier: String(format: "spike-%03d", index), content: content, trigger: trigger))
    }
    let identifiers = await center.pendingNotificationRequests().map(\.identifier).sorted()
    center.removeAllPendingNotificationRequests()
    return identifiers
  }

  @Test(arguments: [true, false]) func whichPendingRequestsAreKept(soonestAddedFirst: Bool) async throws {
    let identifiers = try await kept {
      TimeInterval(86_400 + (soonestAddedFirst ? $0 : requested - $0) * 60)
    }
    print(
      "SPIKE notifications soonestAddedFirst=\(soonestAddedFirst) requested=\(requested) kept=\(identifiers.count) "
        + "first=\(identifiers.first ?? "-") last=\(identifiers.last ?? "-")")
    #expect(identifiers.count >= ReminderPlanner.budget)
  }
}
