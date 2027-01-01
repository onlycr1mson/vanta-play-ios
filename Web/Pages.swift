import Combine
import UIKit
import WebKit

@MainActor
final class Pages: ObservableObject {
    @Published private(set) var current: PageModel
    @Published private(set) var extras: [PageModel] = []
    @Published private(set) var full = false
    @Published private(set) var fullTall = false

    let roots: [PageModel]
    private let options: Options
    private var watch: AnyCancellable?
    private var memory: AnyCancellable?
    private var warmed = false

    var awake: [PageModel] { (roots + extras).filter { $0.view != nil } }

    init(options: Options) {
        self.options = options
        roots = Spot.allCases.map { PageModel(spot: $0, url: $0.url) }
        let start = options.spots.first { $0.rawValue == options.start } ?? .home
        current = roots.first { $0.spot == start } ?? roots[0]
        roots.forEach { $0.pages = self }

        if options.keepTabs {
            extras = (UserDefaults.standard.stringArray(forKey: "tabs") ?? [])
                .compactMap(URL.init(string:))
                .map { make($0) }
        }
        memory = NotificationCenter.default
            .publisher(for: UIApplication.didReceiveMemoryWarningNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.slim() }
        show(current)
    }

    func select(_ spot: Spot) {
        guard let page = roots.first(where: { $0.spot == spot }) else { return }
        if page === current { page.backToStart() } else { show(page) }
    }

    func show(_ page: PageModel) {
        if page !== current {
            if full { setFull(false) }
            current.run("pause()")
        }
        page.wake()
        current = page
        watch = page.objectWillChange.sink { [weak self] in self?.objectWillChange.send() }
    }

    func add(_ url: URL = Spot.home.url, show visible: Bool = true) {
        let page = make(url)
        extras.append(page)
        save()
        if visible { show(page) }
    }

    func close(_ page: PageModel) {
        if page === current { show(roots[0]) }
        page.sleep()
        extras.removeAll { $0 === page }
        save()
    }

    func toggleFull(tall: Bool) {
        setFull(!full, tall: tall)
        rotate(full && !tall ? .landscapeRight : .portrait)
    }

    func turned(wide: Bool) {
        guard UIDevice.current.userInterfaceIdiom == .phone else { return }
        if wide, !full, options.rotateFull, current.watching { setFull(true) }
        if !wide, full, !fullTall { setFull(false) }
    }

    func moved(_ page: PageModel) {
        if page === current, full, !page.watching { setFull(false) }
        if page.spot == nil { save() }
    }

    func started(_ page: PageModel) {
        for other in awake where other !== page { other.run("stop()") }
    }

    func finished(_ page: PageModel) {
        if page.signingIn, page.url.host?.hasSuffix("youtube.com") == true {
            page.signingIn = false
            for other in awake where other !== page { other.reload() }
        }
        guard !warmed else { return }
        warmed = true
        Task {
            for page in roots where page.spot != .shorts && page.view == nil {
                try? await Task.sleep(for: .seconds(1.5))
                page.wake()
                objectWillChange.send()
            }
        }
    }

    func style(_ page: PageModel) {
        page.run("set(\(options.pageJSON))")
        if page === current, full { page.run("full(true)") }
    }

    func styleAll() {
        awake.forEach(style)
        if options.noShorts, current.spot == .shorts { show(roots[0]) }
    }

    func clearData() {
        let types = WKWebsiteDataStore.allWebsiteDataTypes()
        Task {
            await WKWebsiteDataStore.default().removeData(ofTypes: types, modifiedSince: .distantPast)
            extras.forEach { $0.sleep() }
            extras = []
            save()
            show(roots[0])
            awake.forEach { page in
                if let spot = page.spot { page.view?.load(URLRequest(url: spot.url)) }
            }
        }
    }

    private func setFull(_ on: Bool, tall: Bool = false) {
        full = on
        fullTall = on && tall
        current.view?.allowsBackForwardNavigationGestures = !on
        current.run("full(\(on))")
    }

    private func rotate(_ side: UIInterfaceOrientationMask) {
        guard UIDevice.current.userInterfaceIdiom == .phone else { return }
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        scene?.requestGeometryUpdate(.iOS(interfaceOrientations: side))
    }

    private func make(_ url: URL) -> PageModel {
        let page = PageModel(url: url)
        page.pages = self
        return page
    }

    private func save() {
        UserDefaults.standard.set(extras.map(\.url.absoluteString), forKey: "tabs")
    }

    private func slim() {
        for page in awake where page !== current && !page.playing { page.sleep() }
    }
}
