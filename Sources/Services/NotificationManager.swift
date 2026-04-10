import Foundation
import UserNotifications

/// Manages local notifications for Claude session usage alerts.
final class NotificationManager {

    static let shared = NotificationManager()
    private init() {}

    private let alertThreshold: Double = 70.0
    // Key storing the start of the last 5-hour window in which we already notified
    private let lastNotifiedWindowKey = "lastNotifiedWindowStart"

    // MARK: - Permission

    func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    // MARK: - Alert

    /// Schedule a 70% alert notification if:
    ///   - `percent` >= threshold
    ///   - We haven't already notified within the current 5-hour window
    func scheduleAlertIfNeeded(for percent: Double) {
        guard percent >= alertThreshold else { return }
        guard !alreadyNotifiedThisWindow() else { return }

        markNotifiedForCurrentWindow()

        let content = UNMutableNotificationContent()
        content.title = "Claude Session Alert"
        content.body  = String(format: "You've used %.0f%% of your Claude 5h session limit.", percent)
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "claude-usage-alert-\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Peak Hours

    /// Returns true if the current time falls in Anthropic's peak hours (5–11 AM PT).
    func isInPeakHours() -> Bool {
        var calendar = Calendar.current
        guard let ptTimeZone = TimeZone(identifier: "America/Los_Angeles") else { return false }
        calendar.timeZone = ptTimeZone
        let hour = calendar.component(.hour, from: Date())
        return hour >= 5 && hour < 11
    }

    // MARK: - Private helpers

    private func alreadyNotifiedThisWindow() -> Bool {
        guard let windowStart = UserDefaults.standard.object(forKey: lastNotifiedWindowKey) as? Date else {
            return false
        }
        // 5-hour window
        return Date().timeIntervalSince(windowStart) < 5 * 3600
    }

    private func markNotifiedForCurrentWindow() {
        UserDefaults.standard.set(Date(), forKey: lastNotifiedWindowKey)
    }
}
