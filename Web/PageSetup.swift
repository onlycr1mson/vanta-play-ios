import UIKit
import WebKit

final class MessageRelay: NSObject, WKScriptMessageHandler {
    weak var page: PageModel?

    init(_ page: PageModel) {
        self.page = page
    }

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let body = message.body as? [String: Any] else { return }
        page?.heard(body)
    }
}

@MainActor
enum PageSetup {
    private static let script: String = {
        let css = Data(file("style", "css").utf8).base64EncodedString()
        return file("page", "js").replacingOccurrences(of: "__CSS__", with: css)
    }()

    static func makeView(for page: PageModel) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.allowsPictureInPictureMediaPlayback = true
        config.defaultWebpagePreferences.preferredContentMode = .mobile
        config.applicationNameForUserAgent = "Version/26.0 Mobile/15E148 Safari/604.1"
        config.userContentController.addUserScript(
            WKUserScript(source: script, injectionTime: .atDocumentStart, forMainFrameOnly: true)
        )
        config.userContentController.add(MessageRelay(page), name: "vanta")

        let dark = UIColor(red: 15 / 255, green: 15 / 255, blue: 15 / 255, alpha: 1)
        let view = WKWebView(frame: UIScreen.main.bounds, configuration: config)
        view.allowsBackForwardNavigationGestures = true
        view.isOpaque = false
        view.backgroundColor = dark
        view.underPageBackgroundColor = dark
        view.scrollView.backgroundColor = dark
        view.scrollView.contentInsetAdjustmentBehavior = .never
        view.overrideUserInterfaceStyle = .dark
        return view
    }

    private static func file(_ name: String, _ ext: String) -> String {
        guard let url = Bundle.main.url(forResource: name, withExtension: ext) else { return "" }
        return (try? String(contentsOf: url, encoding: .utf8)) ?? ""
    }
}
