import Combine
import UIKit
import WebKit

@MainActor
final class PageModel: NSObject, ObservableObject, Identifiable {
    let id = UUID()
    let spot: Spot?
    let isPlayer: Bool
    weak var pages: Pages?

    @Published var url: URL
    @Published var title = ""
    @Published var canGoBack = false
    @Published var playing = false
    @Published var failed = false
    @Published var loaded = false
    @Published var modal = false
    @Published var progress = 0.0
    @Published var scrolledAway = false
    @Published var chips: [Chip] = []

    private(set) var view: WKWebView?
    var signingIn = false
    private var bag = Set<AnyCancellable>()
    private var lastY: CGFloat = 0

    struct Chip: Equatable, Identifiable {
        let name: String
        let on: Bool
        var id: String { name }
    }

    init(spot: Spot? = nil, url: URL, isPlayer: Bool = false) {
        self.spot = spot
        self.url = url
        self.isPlayer = isPlayer
    }

    var onShorts: Bool { url.path.hasPrefix("/shorts") }
    var onHome: Bool { url.path.isEmpty || url.path == "/" }
    var atRoot: Bool { spot?.owns(url) ?? onHome }

    var name: String {
        if let spot, spot.owns(url) { return spot.title }
        let text = title.replacingOccurrences(of: " - YouTube", with: "")
        return text.isEmpty || text == "YouTube" ? spot?.title ?? "New tab" : text
    }

    var searchText: String? {
        guard url.path == "/results" else { return nil }
        return URLComponents(url: url, resolvingAgainstBaseURL: false)?
            .queryItems?.first { $0.name == "search_query" }?.value?
            .replacingOccurrences(of: "+", with: " ")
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
                self.scrolledAway = false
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
        made.publisher(for: \.estimatedProgress)
            .receive(on: RunLoop.main)
            .sink { [weak self] in
                guard let self, !self.loaded else { return }
                self.progress = $0
            }
            .store(in: &bag)
        if !isPlayer {
            made.scrollView.publisher(for: \.contentOffset)
                .sink { [weak self] in self?.scrolled(to: $0.y) }
                .store(in: &bag)
        }
        made.load(URLRequest(url: url))
    }

    func sleep() {
        bag.removeAll()
        view?.removeFromSuperview()
        view = nil
        loaded = false
        playing = false
        modal = false
    }

    func load(_ next: URL) {
        url = next
        scrolledAway = false
        if let view { view.load(URLRequest(url: next)) } else { wake() }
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
            scrolledAway = false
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
            modal = false
            pages?.style(self)
        case "play":
            playing = true
            pages?.started(self)
        case "pause":
            playing = false
        case "modal":
            modal = body["on"] as? Bool ?? false
        case "chips":
            let list = body["list"] as? [[String: Any]] ?? []
            let next = list.compactMap { item in
                (item["n"] as? String).map { Chip(name: $0, on: item["on"] as? Bool ?? false) }
            }
            if next != chips { chips = next }
        case "open":
            if let text = body["url"] as? String, let link = URL(string: text) { pages?.play(link) }
        case "browse":
            if let text = body["url"] as? String, let link = URL(string: text) { pages?.browse(link) }
        default:
            if isPlayer { pages?.player.heard(body) }
        }
    }

    private func scrolled(to y: CGFloat) {
        let move = y - lastY
        guard abs(move) > 12 else { return }
        lastY = y
        let away = y > 80 && move > 0
        if away != scrolledAway { scrolledAway = away }
    }
}
