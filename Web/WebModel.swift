import Combine
import UIKit
import WebKit

@MainActor
final class WebModel: NSObject, ObservableObject {
    @Published var tab: PlayTab? = .home
    @Published var isWatching = false
    @Published var isFullscreen = false
    @Published var failed = false

    private(set) var view: WKWebView!
    private var bag = Set<AnyCancellable>()
    private var pageFullscreen = false
    private var videoFullscreen = false

    override init() {
        super.init()
        view = WebSetup.makeView(handler: self)
        view.navigationDelegate = self
        view.uiDelegate = self

        view.publisher(for: \.url)
            .receive(on: RunLoop.main)
            .sink { [weak self] url in self?.urlChanged(url) }
            .store(in: &bag)

        view.publisher(for: \.fullscreenState)
            .receive(on: RunLoop.main)
            .sink { [weak self] state in
                self?.pageFullscreen = state == .enteringFullscreen || state == .inFullscreen
                self?.updateFullscreen()
            }
            .store(in: &bag)

        view.load(URLRequest(url: WebSetup.home))
    }

    func open(_ target: PlayTab) {
        if view.url?.host?.hasSuffix("youtube.com") == true {
            view.evaluateJavaScript("window.vantaOpen && window.vantaOpen('\(target.rawValue)', '\(target.path)')")
        } else if let url = URL(string: target.path, relativeTo: WebSetup.home) {
            view.load(URLRequest(url: url))
        }
    }

    func miniPlayer() {
        view.evaluateJavaScript("window.vantaMini && window.vantaMini()")
    }

    func reload() {
        failed = false
        view.load(URLRequest(url: view.url ?? WebSetup.home))
    }

    func clearData() {
        let store = WKWebsiteDataStore.default()
        store.removeData(ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(), modifiedSince: .distantPast) { [weak self] in
            Task { @MainActor in
                self?.view.load(URLRequest(url: WebSetup.home))
            }
        }
    }

    private func urlChanged(_ url: URL?) {
        guard let url else { return }
        isWatching = url.path == "/watch"
        if let match = PlayTab.matching(url), url.host?.hasSuffix("youtube.com") == true {
            tab = match
        } else if tab == .shorts {
            tab = nil
        }
    }

    private func updateFullscreen() {
        isFullscreen = pageFullscreen || videoFullscreen
    }
}

extension WebModel: WKScriptMessageHandler {
    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let value = message.body as? Bool else { return }
        videoFullscreen = value
        updateFullscreen()
    }
}
