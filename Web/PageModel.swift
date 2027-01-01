import Combine
import UIKit
import WebKit

@MainActor
final class PageModel: NSObject, ObservableObject, Identifiable {
    let id = UUID()
    let spot: Spot?
    weak var pages: Pages?

    @Published var url: URL
    @Published var title = ""
    @Published var canGoBack = false
    @Published var playing = false
    @Published var failed = false
    @Published var loaded = false

    private(set) var view: WKWebView?
    var signingIn = false
    var hasVideo = false
    private var bag = Set<AnyCancellable>()

    init(spot: Spot? = nil, url: URL) {
        self.spot = spot
        self.url = url
    }

    var watching: Bool { url.path == "/watch" }
    var onShorts: Bool { url.path.hasPrefix("/shorts") }

    var name: String {
        if let spot, spot.owns(url) { return spot.title }
        let text = title.replacingOccurrences(of: " - YouTube", with: "")
        return text.isEmpty || text == "YouTube" ? spot?.title ?? "New tab" : text
    }

    var videoID: String? {
        if watching {
            return URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.first { $0.name == "v" }?.value
        }
        return onShorts && url.pathComponents.count > 2 ? url.pathComponents[2] : nil
    }

    func wake() {
        guard view == nil else { return }
        let made = PageSetup.makeView(for: self)
        made.navigationDelegate = self
        made.uiDelegate = self
        view = made

        made.publisher(for: \.url)
            .receive(on: RunLoop.main)
            .sink { [weak self] in
                guard let self, let next = $0, next != self.url else { return }
                self.url = next
                if !self.watching { self.hasVideo = false }
                self.pages?.moved(self)
            }
            .store(in: &bag)
        made.publisher(for: \.title)
            .receive(on: RunLoop.main)
            .sink { [weak self] in self?.title = $0 ?? "" }
            .store(in: &bag)
        made.publisher(for: \.canGoBack)
            .receive(on: RunLoop.main)
            .sink { [weak self] in self?.canGoBack = $0 }
            .store(in: &bag)

        made.load(URLRequest(url: url))
    }

    func sleep() {
        bag.removeAll()
        view?.removeFromSuperview()
        view = nil
        loaded = false
        playing = false
        hasVideo = false
    }

    func run(_ code: String) {
        view?.evaluateJavaScript("window.vanta && (vanta.\(code), 0)")
    }

    func reload() {
        failed = false
        view?.load(URLRequest(url: url))
    }

    func backToStart() {
        guard let view, let spot, !spot.owns(url) else {
            run("top()")
            return
        }
        if let item = view.backForwardList.backList.last(where: { spot.owns($0.url) }) {
            view.go(to: item)
        } else {
            view.load(URLRequest(url: spot.url))
        }
    }

    func heard(_ body: [String: Any]) {
        switch body["t"] as? String {
        case "ready":
            pages?.style(self)
        case "play":
            playing = true
            hasVideo = watching
            pages?.started(self)
        case "pause":
            playing = false
        case "full":
            pages?.toggleFull(tall: body["tall"] as? Bool ?? false)
        default:
            break
        }
    }
}
