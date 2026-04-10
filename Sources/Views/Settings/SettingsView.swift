import SwiftUI

struct SettingsView: View {
    @Environment(AppState.self) private var appState
    @State private var showAccounts = false
    @State private var showLanguagePicker = false

    var body: some View {
        NavigationStack {
            List {
                // ── Account Management ────────────────────────────
                Section("Account Management") {
                    Button {
                        showAccounts = true
                    } label: {
                        HStack(spacing: 12) {
                            iconView(systemName: "person.2.fill", color: Color(hex: "B8860B"))
                            Text("Accounts")
                                .foregroundColor(.primary)
                            Spacer()
                            Text("1 account, 1 connected")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .listRowBackground(Color.white)

                // ── Account Visibility ────────────────────────────
                Section {
                    @Bindable var state = appState
                    ForEach(appState.allProviders, id: \.name) { provider in
                        HStack(spacing: 12) {
                            iconView(systemName: provider.icon, color: Color(hex: provider.color))
                            Text(provider.name)
                                .foregroundColor(.primary)
                            Spacer()
                            Toggle("", isOn: Binding(
                                get: { appState.enabledProviders.contains(provider.name) },
                                set: { enabled in
                                    if enabled {
                                        appState.enabledProviders.insert(provider.name)
                                    } else {
                                        appState.enabledProviders.remove(provider.name)
                                    }
                                }
                            ))
                            .tint(Color(hex: "B8860B"))
                            .labelsHidden()

                            Image(systemName: "line.3.horizontal")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                } header: {
                    Text("Account Visibility")
                } footer: {
                    Text("Disable accounts to hide them from Dashboard")
                }
                .listRowBackground(Color.white)

                // ── Background Refresh ────────────────────────────
                Section("Background Refresh") {
                    @Bindable var state = appState
                    Toggle(isOn: $state.backgroundRefreshEnabled) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Enable")
                                .foregroundColor(.primary)
                            Text("Refresh usage data every 15 minutes")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .tint(Color(hex: "B8860B"))
                    .onChange(of: appState.backgroundRefreshEnabled) { _, enabled in
                        if enabled {
                            BackgroundRefreshManager.shared.scheduleNextRefresh()
                        } else {
                            BackgroundRefreshManager.shared.cancelAll()
                        }
                    }
                }
                .listRowBackground(Color.white)

                // ── Claude-specific ───────────────────────────────
                Section("Claude") {
                    @Bindable var state = appState
                    Toggle(isOn: $state.peakHoursAlertEnabled) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Peak Hours Alert")
                                .foregroundColor(.primary)
                            Text("Show badge during Anthropic peak hours (5–11 AM PT)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .tint(Color(hex: "B8860B"))
                }
                .listRowBackground(Color.white)

                // ── Notifications ─────────────────────────────────
                Section("Notifications") {
                    @Bindable var state = appState
                    Toggle(isOn: $state.notificationsEnabled) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Enable Notifications")
                                .foregroundColor(.primary)
                            Text("Receive alerts about your AI usage")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .tint(Color(hex: "B8860B"))
                    .onChange(of: appState.notificationsEnabled) { _, enabled in
                        if enabled {
                            Task {
                                let granted = await NotificationManager.shared.requestAuthorization()
                                if !granted {
                                    await MainActor.run { appState.notificationsEnabled = false }
                                }
                            }
                        }
                    }
                }
                .listRowBackground(Color.white)

                // ── Language ──────────────────────────────────────
                Section("Language") {
                    Button {
                        showLanguagePicker = true
                    } label: {
                        HStack {
                            iconView(systemName: "globe", color: Color(hex: "B8860B"))
                            Text("Language")
                                .foregroundColor(.primary)
                            Spacer()
                            Text("🇬🇧 \(appState.selectedLanguage)")
                                .foregroundColor(.secondary)
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .listRowBackground(Color.white)

                // ── Time Display ──────────────────────────────────
                Section {
                    HStack {
                        iconView(systemName: "clock", color: Color(hex: "B8860B"))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Time Display")
                                .foregroundColor(.primary)
                            Text("How to show reset time in dashboard cards.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Text("Reset Time")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Image(systemName: "chevron.up")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                } header: {
                    Text("Time Display")
                } footer: {
                    Text("Tap the time on any card to cycle through modes.")
                }
                .listRowBackground(Color.white)

                // ── About ─────────────────────────────────────────
                Section("About") {
                    externalLinkRow(icon: "envelope", label: "Contact Support", url: "mailto:support@firstswiftapp.com")
                    externalLinkRow(icon: "lightbulb", label: "Suggest a Feature", url: "https://github.com/luiar/firstswiftapp/issues")

                    HStack {
                        Text("Version")
                            .foregroundColor(.primary)
                        Spacer()
                        Text(appVersion)
                            .foregroundColor(.secondary)
                    }
                }
                .listRowBackground(Color.white)

                // Footer
                Section {
                    EmptyView()
                } footer: {
                    VStack(spacing: 8) {
                        Text("AI Usage Tracker monitors your Claude.ai session usage. Your credentials are securely stored in the device Keychain.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)

                        HStack(spacing: 4) {
                            Link("Terms of Service", destination: URL(string: "https://www.anthropic.com/legal/consumer-terms")!)
                            Text("·")
                            Link("Privacy Policy", destination: URL(string: "https://www.anthropic.com/legal/privacy")!)
                        }
                        .font(.caption)
                        .foregroundColor(Color(hex: "B8860B"))

                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "lock.fill")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            Text("Your credentials are only used to authenticate with AI providers and retrieve usage data. They are stored securely in your device's Keychain and never shared.")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 4)
                    }
                    .padding(.horizontal, 4)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color(hex: "F5F0E8"))
            .navigationTitle("Settings")
            .sheet(isPresented: $showAccounts) {
                AccountsView()
            }
            .confirmationDialog("Select Language", isPresented: $showLanguagePicker) {
                Button("English") { appState.selectedLanguage = "English" }
                Button("Spanish") { appState.selectedLanguage = "Spanish" }
                Button("French")  { appState.selectedLanguage = "French" }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    // MARK: - Helpers

    @ViewBuilder
    private func iconView(systemName: String, color: Color) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(color.opacity(0.15))
                .frame(width: 30, height: 30)
            Image(systemName: systemName)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(color)
        }
    }

    @ViewBuilder
    private func externalLinkRow(icon: String, label: String, url: String) -> some View {
        if let dest = URL(string: url) {
            Link(destination: dest) {
                HStack {
                    iconView(systemName: icon, color: Color(hex: "B8860B"))
                    Text(label)
                        .foregroundColor(.primary)
                    Spacer()
                    Image(systemName: "arrow.up.right.square")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
    }

    private var appVersion: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(v) (\(b))"
    }
}

#Preview {
    SettingsView()
        .environment(AppState())
        .environment(ClaudeSessionMonitor())
}
