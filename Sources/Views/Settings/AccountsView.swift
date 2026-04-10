import SwiftUI
import WebKit

/// Shows the embedded Claude.ai WKWebView so the user can log in once.
/// The WKWebView's cookie store persists across sessions.
struct AccountsView: View {
    @Environment(ClaudeSessionMonitor.self) private var monitor
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Status banner
                HStack(spacing: 8) {
                    Circle()
                        .fill(monitor.isLoggedIn ? Color.green : Color.orange)
                        .frame(width: 8, height: 8)
                    Text(monitor.isLoggedIn ? "Connected to Claude.ai" : "Log in to Claude.ai below")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(.systemGray6))

                // Embedded WebView
                ClaudeWebViewRepresentable(webView: monitor.webView)
                    .ignoresSafeArea(edges: .bottom)
            }
            .navigationTitle("Accounts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(Color(hex: "B8860B"))
                }
            }
            .onAppear {
                monitor.loadLoginPage()
            }
        }
    }
}

// MARK: - UIViewRepresentable wrapper for WKWebView

private struct ClaudeWebViewRepresentable: UIViewRepresentable {
    let webView: WKWebView

    func makeUIView(context: Context) -> WKWebView { webView }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

#Preview {
    AccountsView()
        .environment(ClaudeSessionMonitor())
}
