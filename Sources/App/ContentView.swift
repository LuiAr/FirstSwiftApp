import SwiftUI

struct ContentView: View {
    @State private var selectedTab: Tab = .dashboard

    enum Tab { case dashboard, history, settings }

    var body: some View {
        ZStack(alignment: .bottom) {
            // Tab content
            Group {
                switch selectedTab {
                case .dashboard: DashboardView()
                case .history:   HistoryView()
                case .settings:  SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Custom tab bar
            CustomTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

// MARK: - Custom Tab Bar

private struct CustomTabBar: View {
    @Binding var selectedTab: ContentView.Tab
    @Environment(AppState.self) private var appState

    var body: some View {
        HStack(spacing: 0) {
            tabItem(tab: .dashboard, icon: "dial.medium",  label: "Dashboard")
            tabItem(tab: .history,   icon: "chart.line.uptrend.xyaxis", label: "History")
            tabItem(tab: .settings,  icon: "gearshape.fill", label: "Settings")
        }
        .padding(.horizontal, 8)
        .padding(.top, 10)
        .padding(.bottom, 24) // safe-area-style bottom padding
        .background(
            Color(.systemBackground)
                .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: -2)
        )
    }

    @ViewBuilder
    private func tabItem(tab: ContentView.Tab, icon: String, label: String) -> some View {
        let isSelected = selectedTab == tab
        let accent = Color(hex: "B8860B")

        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? accent : Color(.label).opacity(0.7))
                Text(label)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? accent : Color(.label).opacity(0.7))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                Group {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color(hex: "EBEBDF"))
                    }
                }
            )
            // Peak-hours badge on Dashboard tab
            .overlay(alignment: .topTrailing) {
                if tab == .dashboard,
                   appState.peakHoursAlertEnabled,
                   NotificationManager.shared.isInPeakHours() {
                    Circle()
                        .fill(Color.orange)
                        .frame(width: 8, height: 8)
                        .offset(x: -6, y: 4)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Color Extension

extension Color {
    /// Initialize from a hex string like "B8860B" or "#B8860B".
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red:   Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    ContentView()
        .environment(AppState())
        .environment(ClaudeSessionMonitor())
}
