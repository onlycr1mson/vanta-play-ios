import Combine
import UIKit
import WebKit

@MainActor
final class Pages: ObservableObject {
    @Published private(set) var current: PageModel
    @Published private(set) var extras: [PageModel] = []
    @Published private(set) var started = false

    let roots: [PageModel]
    let player: Player
    private let options: Options
    private var room = (top: 0.0, home: 0.0, bottom: 0.0)
    private var watch: AnyCancellable?
    private var memory: AnyCancellable?
    private var warmed = false

    var awake: [PageModel] { (roots + extras).filter { $0.view != nil } }

    init(options: Options, player: Player) {
        self.options = options
        self.player = player
        roots = Spot.allCases.map { PageModel(spot: $0, url: $0.url) }
        let start = options.spots.first { $0.rawValue == options.start } ?? .home
        current = roots.first { $0.spot == start } ?? roots[0]
        (roots + [player.page]).forEach { $0.pages = self }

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
        let covered = player.mode == .open
        player.minimize()
        if page !== current { show(page) } else if !covered { page.backToStart() }
    }

    func show(_ page: PageModel) {
        if let id = Links.video(page.url) { return play(Links.watch(id)) }
        if page !== current { current.run("pause()") }
        player.minimize()
        page.wake()
        current = page
        watch = page.objectWillChange.sink { [weak self] in self?.objectWillChange.send() }
    }

    func play(_ url: URL) {
        player.open(url)
    }

    func browse(_ url: URL) {
        if Links.video(url) != nil { return play(url) }
        let page = current.spot == .shorts ? roots[0] : current
        if page !== current { show(page) }
        player.minimize()
        page.load(url)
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

    func moved(_ page: PageModel) {
        if page.isPlayer {
            let host = page.url.host ?? ""
            let allowed = ["/watch", "/signin", "/sorry", "/consent", "/oops"]
            if host.hasSuffix("youtube.com"), !allowed.contains(where: page.url.path.hasPrefix) {
                let target = page.url
                page.view?.goBack()
                browse(target)
            }
        } else if Links.video(page.url) != nil {
            let target = page.url
            page.view?.goBack()
            play(target)
        } else if page.spot == nil {
            save()
        }
    }

    func started(_ page: PageModel) {
        for other in awake + [player.page] where other !== page { other.run("stop()") }
    }

    func finished(_ page: PageModel) {
        started = true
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

    func setRoom(top: Double, home: Double, bottom: Double) {
        room = (top, home, bottom)
        (awake + [player.page]).forEach(makeRoom)
    }

    func style(_ page: PageModel) {
        makeRoom(page)
        page.run("set(\(options.pageJSON))")
        if page.isPlayer { player.ready() }
    }

    func styleAll() {
        (awake + [player.page]).forEach { $0.run("set(\(options.pageJSON))") }
        player.tell()
        if options.noShorts, current.spot == .shorts { show(roots[0]) }
    }

    func clearData() {
        let types = WKWebsiteDataStore.allWebsiteDataTypes()
        player.close()
        Task {
            await WKWebsiteDataStore.default().removeData(ofTypes: types, modifiedSince: .distantPast)
            extras.forEach { $0.sleep() }
            extras = []
            save()
            show(roots[0])
            awake.forEach { page in
                if let spot = page.spot { page.load(spot.url) }
            }
        }
    }

    private func makeRoom(_ page: PageModel) {
        page.run("room(\(page.isPlayer ? 0 : room.top), \(page.isPlayer ? 0 : room.home), \(room.bottom))")
    }

    private func make(_ url: URL) -> PageModel {
        let page = PageModel(url: url)
        page.pages = self
        if let id = Links.video(url) {
            Task { page.title = await Library.name(of: id)?.title ?? "Video" }
        }
        return page
    }

    private func save() {
        UserDefaults.standard.set(extras.map(\.url.absoluteString), forKey: "tabs")
    }

    private func slim() {
        for page in awake where page !== current && !page.playing { page.sleep() }
    }
}
