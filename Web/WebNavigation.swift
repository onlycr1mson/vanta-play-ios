import UIKit
import WebKit

extension WebModel: WKNavigationDelegate, WKUIDelegate {
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction) async -> WKNavigationActionPolicy {
        guard let url = navigationAction.request.url else { return .cancel }
        if url.scheme == "about" || url.scheme == "blob" { return .allow }
        guard url.scheme == "https" || url.scheme == "http" else { return .cancel }

        let isMain = navigationAction.targetFrame?.isMainFrame ?? true
        if isMain, !staysInside(url) {
            await UIApplication.shared.open(url)
            return .cancel
        }
        return stayInAppPolicy
    }

    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        webView.load(navigationAction.request)
        return nil
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        failed = false
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        let code = (error as NSError).code
        failed = code != NSURLErrorCancelled && code != 102
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        reload()
    }

    private var stayInAppPolicy: WKNavigationActionPolicy {
        WKNavigationActionPolicy(rawValue: WKNavigationActionPolicy.allow.rawValue + 2) ?? .allow
    }

    private func staysInside(_ url: URL) -> Bool {
        guard let host = url.host?.lowercased() else { return false }
        if url.path == "/redirect" { return false }
        if host.hasPrefix("accounts.google.") || host.hasPrefix("consent.google.") { return true }
        return ["youtube.com", "youtu.be", "accounts.google.com", "myaccount.google.com"]
            .contains { host == $0 || host.hasSuffix("." + $0) }
    }
}
