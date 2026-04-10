import SwiftUI

struct ProviderCardView: View {
    let providerName: String
    let iconName: String
    let accentColor: Color
    let usagePercent: Double
    let lastChecked: Date?
    let onRefresh: () async -> Void
    let isRefreshing: Bool

    // Progress ring color changes by usage level
    private var ringColor: Color {
        switch usagePercent {
        case ..<60: return accentColor
        case 60..<80: return .orange
        default:     return .red
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Provider header
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(accentColor.opacity(0.15))
                        .frame(width: 36, height: 36)
                    Image(systemName: iconName)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(accentColor)
                }
                Text(providerName)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.primary)
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)

            // Circular progress ring
            ZStack {
                // Track
                Circle()
                    .stroke(Color(.systemGray5), lineWidth: 10)
                    .frame(width: 140, height: 140)

                // Fill arc
                Circle()
                    .trim(from: 0, to: min(usagePercent / 100, 1))
                    .stroke(
                        ringColor,
                        style: StrokeStyle(lineWidth: 10, lineCap: .round)
                    )
                    .frame(width: 140, height: 140)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.6), value: usagePercent)

                // Center labels
                VStack(spacing: 2) {
                    Text(String(format: "%.0f%%", usagePercent))
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.primary)
                    Text("5h Window")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.secondary)
                }
            }
            .padding(.vertical, 24)

            // Last-checked time
            Text(lastCheckedText)
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .padding(.bottom, 20)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
    }

    private var lastCheckedText: String {
        guard let date = lastChecked else { return "--:--" }
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.dateStyle = .none
        return formatter.string(from: date)
    }
}

#Preview {
    ProviderCardView(
        providerName: "Claude",
        iconName: "brain.head.profile",
        accentColor: Color(hex: "B8860B"),
        usagePercent: 42,
        lastChecked: Date(),
        onRefresh: {},
        isRefreshing: false
    )
    .padding()
    .background(Color(hex: "F5F0E8"))
}
