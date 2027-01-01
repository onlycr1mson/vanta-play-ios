import UIKit
import WebKit

extension PageModel: WKNavigationDelegate, WKUIDelegate {
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction) async -> WKNavigationActionPolicy {
        guard let url = navigationAction.request.url else { return .cancel }
        if url.scheme == "about" || url.scheme == "blob" { return .allow }
        guard url.scheme == "https" || url.scheme == "http" else { return .cancel }

        let isMain = navigationAction.targetFrame?.isMainFrame ?? true
        guard isMain else { return .allow }
        if !Self.staysInside(url) {
            _ = await UIApplication.shared.open(Self.unwrapped(url))
            return .cancel
        }
        if !isPlayer, navigationAction.navigationType != .backForward, Links.video(url) != nil {
            pages?.play(url)
            return .cancel
        }
        if url.host?.hasPrefix("accounts.google.") == true { signingIn = true }
        return WKNavigationActionPolicy(rawValue: WKNavigationActionPolicy.allow.rawValue + 2) ?? .allow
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

    func webView(
        _ webView: WKWebView,
        contextMenuConfigurationForElement elementInfo: WKContextMenuElementInfo,
        completionHandler: @escaping @MainActor (UIContextMenuConfiguration?) -> Void
    ) {
        guard let link = elementInfo.linkURL, Self.staysInside(link) else {
            completionHandler(nil)
            return
        }
        completionHandler(UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { [weak self] _ in
            var items = [
                UIAction(title: "Open in new tab", image: UIImage(named: "tabs")) { _ in self?.pages?.add(link, show: false) },
                UIAction(title: "Copy link", image: UIImage(systemName: "link")) { _ in UIPasteboard.general.url = link }
            ]
            if let id = Links.video(link) {
                items.insert(UIAction(title: "Add to queue", image: UIImage(named: "queue")) { _ in
                    self?.pages?.player.library.addToQueue(id)
                }, at: 0)
            }
            return UIMenu(children: items)
        })
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        failed = false
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        loaded = true
        pages?.finished(self)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        let code = (error as NSError).code
        failed = code != NSURLErrorCancelled && code != 102
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        if pages?.current === self || isPlayer { reload() } else { sleep() }
    }

    private static func unwrapped(_ url: URL) -> URL {
        guard url.path == "/redirect" else { return url }
        let target = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.first { $0.name == "q" }?.value
        return target.flatMap(URL.init(string:)) ?? url
    }

    static func staysInside(_ url: URL) -> Bool {
        guard let host = url.host?.lowercased() else { return false }
        if url.path == "/redirect" { return false }
        if host.hasPrefix("accounts.google.") || host.hasPrefix("consent.google.") { return true }
        return ["youtube.com", "youtu.be", "myaccount.google.com"].contains { host == $0 || host.hasSuffix("." + $0) }
    }
}
