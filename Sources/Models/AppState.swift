import Foundation
import Observation

@Observable
final class AppState {

    // MARK: - Usage
    var claudeUsagePercent: Double = 0
    var lastChecked: Date? = nil
    var isRefreshing: Bool = false
    var fetchError: String? = nil

    // MARK: - History
    var sessionHistory: [SessionRecord] = [] {
        didSet { saveHistory() }
    }

    // MARK: - Provider visibility
    var enabledProviders: Set<String> = ["Claude"] {
        didSet { UserDefaults.standard.set(Array(enabledProviders), forKey: "enabledProviders") }
    }

    // MARK: - Settings
    var backgroundRefreshEnabled: Bool = false {
        didSet { UserDefaults.standard.set(backgroundRefreshEnabled, forKey: "backgroundRefreshEnabled") }
    }
    var peakHoursAlertEnabled: Bool = true {
        didSet { UserDefaults.standard.set(peakHoursAlertEnabled, forKey: "peakHoursAlertEnabled") }
    }
    var notificationsEnabled: Bool = false {
        didSet { UserDefaults.standard.set(notificationsEnabled, forKey: "notificationsEnabled") }
    }
    var selectedLanguage: String = "English" {
        didSet { UserDefaults.standard.set(selectedLanguage, forKey: "selectedLanguage") }
    }

    // MARK: - All supported providers
    let allProviders: [(name: String, icon: String, color: String)] = [
        ("Claude",        "brain.head.profile", "#B8860B"),
        ("Z.ai",          "sparkles",           "#7C3AED"),
        ("Codex/ChatGPT", "circle.fill",        "#10A37F"),
        ("OpenAI",        "brain",              "#10A37F"),
        ("Kimi Code",     "bolt.fill",          "#E5451F"),
        ("MiniMax",       "cpu",                "#2563EB"),
        ("Anthropic API", "brain",              "#B8860B"),
        ("OpenRouter",    "arrow.triangle.branch", "#6B21A8"),
        ("Copilot",       "person.badge.key",   "#1A1A2E")
    ]

    init() {
        loadPersistedState()
    }

    // MARK: - History helpers

    func recordUsage(_ percent: Double) {
        let record = SessionRecord(usagePercent: percent)
        sessionHistory.insert(record, at: 0)
        // Keep only the last 200 records
        if sessionHistory.count > 200 {
            sessionHistory = Array(sessionHistory.prefix(200))
        }
        claudeUsagePercent = percent
        lastChecked = record.timestamp
    }

    // MARK: - Persistence

    private func saveHistory() {
        if let data = try? JSONEncoder().encode(sessionHistory) {
            UserDefaults.standard.set(data, forKey: "sessionHistory")
        }
    }

    private func loadPersistedState() {
        if let data = UserDefaults.standard.data(forKey: "sessionHistory"),
           let history = try? JSONDecoder().decode([SessionRecord].self, from: data) {
            sessionHistory = history
            claudeUsagePercent = history.first?.usagePercent ?? 0
            lastChecked = history.first?.timestamp
        }
        if let providers = UserDefaults.standard.array(forKey: "enabledProviders") as? [String] {
            enabledProviders = Set(providers)
        }
        backgroundRefreshEnabled = UserDefaults.standard.bool(forKey: "backgroundRefreshEnabled")
        peakHoursAlertEnabled    = UserDefaults.standard.object(forKey: "peakHoursAlertEnabled") as? Bool ?? true
        notificationsEnabled     = UserDefaults.standard.bool(forKey: "notificationsEnabled")
        selectedLanguage         = UserDefaults.standard.string(forKey: "selectedLanguage") ?? "English"
    }
}
