import Foundation
import WebKit
import Observation

/// Monitors Claude.ai session usage by maintaining a hidden WKWebView,
/// injecting JavaScript to read the session-limit progress indicator from the DOM.
@Observable
@MainActor
final class ClaudeSessionMonitor: NSObject {

    // MARK: - Public state

    /// Whether the user is currently logged in to Claude.ai in the embedded view.
    var isLoggedIn: Bool = false

    // MARK: - Internal WebView

    /// The WKWebView used both for scraping (hidden) and for the login screen (shown in AccountsView).
    private(set) lazy var webView: WKWebView = {
        let config = WKWebViewConfiguration()
        config.userContentController.add(self, name: "usageHandler")
        // Non-persistent data store so cookies survive app restarts via WKHTTPCookieStore
        config.websiteDataStore = WKWebsiteDataStore.default()
        let wv = WKWebView(frame: .zero, configuration: config)
        wv.navigationDelegate = self
        return wv
    }()

    private let claudeURL = URL(string: "https://claude.ai")!
    private var checkContinuation: CheckedContinuation<Double, Never>?

    // MARK: - JavaScript

    /// JS injected into the loaded page to extract the usage percentage.
    /// Returns a number 0–100 on success, or -1 if the indicator is not found / user not logged in.
    private let usageJS = """
    (function() {
        // 1. Try <progress> or [role="progressbar"] with aria-valuenow
        const bar = document.querySelector('progress, [role="progressbar"]');
        if (bar) {
            const raw = bar.getAttribute('aria-valuenow') ?? bar.getAttribute('value') ?? bar.value;
            const n = parseFloat(raw);
            if (!isNaN(n) && n >= 0 && n <= 100) return n;
        }

        // 2. Look for a visible percentage string near session-related keywords
        function extractPercent(text) {
            const m = text.match(/(\\d{1,3}(?:\\.\\d+)?)\\s*%/);
            return m ? parseFloat(m[1]) : null;
        }
        const keywords = ['session', 'limit', 'usage', 'window'];
        const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT, null, false);
        let node;
        while ((node = walker.nextNode())) {
            const t = node.textContent.trim();
            if (keywords.some(k => node.parentElement?.closest('[class]')?.className?.toLowerCase().includes(k) ||
                                   t.toLowerCase().includes(k))) {
                const p = extractPercent(t);
                if (p !== null) return p;
            }
        }

        // 3. Broader fallback: first standalone percentage on the page
        const allText = document.body?.innerText ?? '';
        const m = allText.match(/(\\d{1,3}(?:\\.\\d+)?)\\s*%/);
        if (m) return parseFloat(m[1]);

        return -1;
    })()
    """

    // MARK: - Public API

    /// Navigate the webView to Claude.ai (call from AccountsView so the user can log in).
    func loadLoginPage() {
        let request = URLRequest(url: claudeURL)
        webView.load(request)
    }

    /// Attempt to read the current session usage percentage.
    /// Returns a value 0–100, or -1 if not found (not logged in, or selector changed).
    func checkUsage() async -> Double {
        // If the page isn't loaded yet (or navigated away), reload claude.ai
        if webView.url == nil || webView.url?.host != "claude.ai" {
            let request = URLRequest(url: claudeURL)
            webView.load(request)
            // Wait briefly for initial load
            try? await Task.sleep(nanoseconds: 4_000_000_000)
        }

        return await withCheckedContinuation { continuation in
            self.checkContinuation = continuation
            webView.evaluateJavaScript(self.usageJS) { [weak self] result, error in
                guard let self else { return }
                if let value = result as? Double {
                    self.checkContinuation?.resume(returning: value)
                } else if let value = result as? Int {
                    self.checkContinuation?.resume(returning: Double(value))
                } else {
                    self.checkContinuation?.resume(returning: -1)
                }
                self.checkContinuation = nil
            }
        }
    }
}

// MARK: - WKNavigationDelegate

extension ClaudeSessionMonitor: WKNavigationDelegate {
    nonisolated func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        Task { @MainActor in
            // Detect login state: if the URL is claude.ai but not the login page
            let url = webView.url?.absoluteString ?? ""
            self.isLoggedIn = url.contains("claude.ai") && !url.contains("/login")
        }
    }
}

// MARK: - WKScriptMessageHandler

extension ClaudeSessionMonitor: WKScriptMessageHandler {
    nonisolated func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage
    ) {
        // Reserved for future message-passing from injected scripts
    }
}
