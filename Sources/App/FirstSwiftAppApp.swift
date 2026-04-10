import SwiftUI
import BackgroundTasks

@main
struct FirstSwiftAppApp: App {

    @State private var appState    = AppState()
    @State private var monitor     = ClaudeSessionMonitor()

    init() {
        // Register BGAppRefreshTask handler before the app finishes launching
        BackgroundRefreshManager.shared.registerHandler {
            let monitor = ClaudeSessionMonitor()
            let percent = await monitor.checkUsage()
            guard percent >= 0 else { return }

            await MainActor.run {
                // We can't access the @State appState here, so use UserDefaults directly
                let record = SessionRecord(usagePercent: percent)
                if let existing = UserDefaults.standard.data(forKey: "sessionHistory"),
                   var history = try? JSONDecoder().decode([SessionRecord].self, from: existing) {
                    history.insert(record, at: 0)
                    if let updated = try? JSONEncoder().encode(Array(history.prefix(200))) {
                        UserDefaults.standard.set(updated, forKey: "sessionHistory")
                    }
                }
                let notifEnabled = UserDefaults.standard.bool(forKey: "notificationsEnabled")
                if notifEnabled {
                    NotificationManager.shared.scheduleAlertIfNeeded(for: percent)
                }
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(appState)
                .environment(monitor)
                .task {
                    // Request notification permission on first launch
                    _ = await NotificationManager.shared.requestAuthorization()
                    // Schedule background refresh if the user previously enabled it
                    if appState.backgroundRefreshEnabled {
                        BackgroundRefreshManager.shared.scheduleNextRefresh()
                    }
                }
        }
    }
}
