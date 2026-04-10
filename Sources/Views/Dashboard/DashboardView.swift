import SwiftUI

struct DashboardView: View {
    @Environment(AppState.self) private var appState
    @Environment(ClaudeSessionMonitor.self) private var monitor

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Claude card (always shown if enabled)
                    if appState.enabledProviders.contains("Claude") {
                        ProviderCardView(
                            providerName: "Claude",
                            iconName: "brain.head.profile",
                            accentColor: Color(hex: "B8860B"),
                            usagePercent: appState.claudeUsagePercent,
                            lastChecked: appState.lastChecked,
                            onRefresh: refreshUsage,
                            isRefreshing: appState.isRefreshing
                        )
                    }

                    // Stub cards for other enabled providers (future expansion)
                    ForEach(appState.allProviders.dropFirst(), id: \.name) { provider in
                        if appState.enabledProviders.contains(provider.name) {
                            ProviderCardView(
                                providerName: provider.name,
                                iconName: provider.icon,
                                accentColor: Color(hex: provider.color),
                                usagePercent: 0,
                                lastChecked: nil,
                                onRefresh: {},
                                isRefreshing: false
                            )
                        }
                    }

                    // Error banner
                    if let error = appState.fetchError {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle")
                                .foregroundColor(.orange)
                            Text(error)
                                .font(.footnote)
                                .foregroundColor(.secondary)
                            Spacer()
                        }
                        .padding(12)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .background(Color(hex: "F5F0E8"))
            .navigationTitle("Usage by AI provider")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await refreshUsage() }
                    } label: {
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 36, height: 36)
                                .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)
                            if appState.isRefreshing {
                                ProgressView()
                                    .scaleEffect(0.7)
                            } else {
                                Image(systemName: "arrow.clockwise")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(.primary)
                            }
                        }
                    }
                    .disabled(appState.isRefreshing)
                }
            }
        }
    }

    @MainActor
    private func refreshUsage() async {
        appState.isRefreshing = true
        appState.fetchError = nil

        let percent = await monitor.checkUsage()

        if percent < 0 {
            appState.fetchError = "Could not read usage. Make sure you're logged in to Claude.ai via Settings → Accounts."
        } else {
            appState.recordUsage(percent)
            if appState.notificationsEnabled {
                NotificationManager.shared.scheduleAlertIfNeeded(for: percent)
            }
        }

        appState.isRefreshing = false
    }
}

#Preview {
    DashboardView()
        .environment(AppState())
        .environment(ClaudeSessionMonitor())
}
