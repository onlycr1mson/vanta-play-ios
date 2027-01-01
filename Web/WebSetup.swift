import Foundation
import WebKit

enum WebSetup {
    static let home = URL(string: "https://m.youtube.com/")!

    @MainActor
    static func makeView(handler: WKScriptMessageHandler) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.allowsInlineMediaPlayback = true
        config.allowsPictureInPictureMediaPlayback = true
        config.preferences.isElementFullscreenEnabled = true
        config.defaultWebpagePreferences.preferredContentMode = .mobile
        config.applicationNameForUserAgent = "Version/26.0 Mobile/15E148 Safari/604.1"

        let css = file("style", "css")
        let encoded = Data(css.utf8).base64EncodedString()
        let script = file("page", "js").replacingOccurrences(of: "__CSS__", with: encoded)
        config.userContentController.addUserScript(
            WKUserScript(source: script, injectionTime: .atDocumentStart, forMainFrameOnly: true)
        )
        config.userContentController.add(handler, name: "vanta")

        let view = WKWebView(frame: .zero, configuration: config)
        view.allowsBackForwardNavigationGestures = true
        view.isOpaque = false
        view.backgroundColor = .black
        view.scrollView.backgroundColor = .black
        view.overrideUserInterfaceStyle = .dark
        return view
    }

    private static func file(_ name: String, _ ext: String) -> String {
        guard let url = Bundle.main.url(forResource: name, withExtension: ext) else { return "" }
        return (try? String(contentsOf: url, encoding: .utf8)) ?? ""
    }
}
