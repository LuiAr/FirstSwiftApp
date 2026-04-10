import Foundation
import BackgroundTasks

/// Schedules and handles BGAppRefreshTask for periodic Claude usage checks.
final class BackgroundRefreshManager {

    static let shared = BackgroundRefreshManager()
    private init() {}

    static let taskIdentifier = "com.firstswiftapp.claude-usage-check"

    // Called from AppDelegate / App entry point to register the handler
    func registerHandler(using handler: @escaping () async -> Void) {
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: Self.taskIdentifier,
            using: nil
        ) { task in
            guard let refreshTask = task as? BGAppRefreshTask else { return }

            refreshTask.expirationHandler = {
                refreshTask.setTaskCompleted(success: false)
            }

            Task {
                await handler()
                refreshTask.setTaskCompleted(success: true)
            }

            // Schedule the next refresh immediately after this one starts
            BackgroundRefreshManager.shared.scheduleNextRefresh()
        }
    }

    /// Request the next background refresh (minimum ~15 minutes; iOS decides actual timing).
    func scheduleNextRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: Self.taskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60)
        try? BGTaskScheduler.shared.submit(request)
    }

    /// Cancel any pending background refresh tasks.
    func cancelAll() {
        BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: Self.taskIdentifier)
    }
}
