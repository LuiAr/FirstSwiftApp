import SwiftUI

struct HistoryView: View {
    @Environment(AppState.self) private var appState

    private var groupedHistory: [(String, [SessionRecord])] {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none

        var groups: [(String, [SessionRecord])] = []
        var seen: [String: Int] = [:]

        for record in appState.sessionHistory {
            let key = formatter.string(from: record.timestamp)
            if let idx = seen[key] {
                groups[idx].1.append(record)
            } else {
                seen[key] = groups.count
                groups.append((key, [record]))
            }
        }
        return groups
    }

    var body: some View {
        NavigationStack {
            Group {
                if appState.sessionHistory.isEmpty {
                    emptyState
                } else {
                    historyList
                }
            }
            .background(Color(hex: "F5F0E8"))
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 64, weight: .regular))
                .foregroundColor(Color(hex: "B8860B"))

            Text("Usage History")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.primary)

            Text("No sessions recorded yet.\nTap the refresh button on\nthe Dashboard to start tracking.")
                .font(.system(size: 15))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 32)
    }

    // MARK: - History List

    private var historyList: some View {
        List {
            ForEach(groupedHistory, id: \.0) { (dateString, records) in
                Section(header: Text(dateString).font(.subheadline).foregroundColor(.secondary)) {
                    ForEach(records) { record in
                        HistoryRowView(record: record)
                            .listRowBackground(Color.white)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }
}

// MARK: - History Row

private struct HistoryRowView: View {
    let record: SessionRecord

    private var ringColor: Color {
        switch record.usagePercent {
        case ..<60: return Color(hex: "B8860B")
        case 60..<80: return .orange
        default:     return .red
        }
    }

    var body: some View {
        HStack(spacing: 14) {
            // Mini ring
            ZStack {
                Circle()
                    .stroke(Color(.systemGray5), lineWidth: 4)
                    .frame(width: 36, height: 36)
                Circle()
                    .trim(from: 0, to: min(record.usagePercent / 100, 1))
                    .stroke(ringColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 36, height: 36)
                    .rotationEffect(.degrees(-90))
                Text(String(format: "%.0f", record.usagePercent))
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.primary)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(String(format: "%.1f%% of 5h window", record.usagePercent))
                    .font(.system(size: 15, weight: .medium))
                Text(timeString(from: record.timestamp))
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }

            Spacer()

            // Badge for high usage
            if record.usagePercent >= 70 {
                Text("Alert")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(record.usagePercent >= 80 ? Color.red : Color.orange)
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 4)
    }

    private func timeString(from date: Date) -> String {
        let f = DateFormatter()
        f.timeStyle = .short
        f.dateStyle = .none
        return f.string(from: date)
    }
}

#Preview {
    HistoryView()
        .environment({
            let state = AppState()
            state.sessionHistory = [
                SessionRecord(timestamp: Date(), usagePercent: 72),
                SessionRecord(timestamp: Date().addingTimeInterval(-3600), usagePercent: 45),
                SessionRecord(timestamp: Date().addingTimeInterval(-7200), usagePercent: 20),
            ]
            return state
        }())
}
