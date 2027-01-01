import Combine
import UIKit
import WebKit

struct Choice: Equatable, Hashable, Identifiable {
    let id: String
    let name: String
}

struct PlayState: Equatable {
    var id = ""
    var title = ""
    var by = ""
    var length = 0.0
    var paused = true
    var ad = false
    var live = false
    var height = 0.0
    var tall = false
    var quality = ""
    var levels: [Choice] = []
    var caption = ""
    var captions: [Choice] = []
    var speed = "1"

    var active: Bool { !id.isEmpty && !ad && (length > 0 || live) }
}

@MainActor
final class Clock: ObservableObject {
    @Published var at = 0.0
}

@MainActor
final class Player: ObservableObject {
    enum Mode { case off, open, mini }

    @Published private(set) var mode = Mode.off
    @Published private(set) var state = PlayState()
    @Published private(set) var full = false
    @Published private(set) var dislikes = ""
    @Published private(set) var loopA: Double?
    @Published private(set) var loopB: Double?
    @Published private(set) var sleepAt: Date?
    @Published private(set) var stopAtEnd = false

    let page = PageModel(url: URL(string: "about:blank")!, isPlayer: true)
    let clock = Clock()
    let library: Library
    private let options: Options
    private var fullTall = false
    private var sleeping: Task<Void, Never>?
    private var bag = Set<AnyCancellable>()

    init(options: Options, library: Library) {
        self.options = options
        self.library = library
        page.objectWillChange
            .sink { [weak self] in self?.objectWillChange.send() }
            .store(in: &bag)
        library.$queue
            .map(\.isEmpty)
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.tell() }
            .store(in: &bag)
    }

    func open(_ url: URL) {
        guard let id = Links.video(url) else { return }
        mode = .open
        if id == state.id, page.view != nil {
            if let text = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.first(where: { $0.name == "t" })?.value,
               let time = Double(text.replacingOccurrences(of: "s", with: "")) { seek(time) }
            page.run("play()")
            return
        }
        state = PlayState()
        clock.at = 0
        dislikes = ""
        clearLoop()
        var parts = URLComponents(string: "https://m.youtube.com/watch")!
        let given = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        parts.queryItems = [URLQueryItem(name: "v", value: id)] + given.filter { ["list", "index", "t", "pp"].contains($0.name) }
        page.load(parts.url!)
    }

    func minimize() {
        guard mode == .open else { return }
        if full { setFull(false); turn(.portrait) }
        mode = state.active || !page.loaded ? .mini : .off
        if mode == .off { close() }
    }

    func expand() { mode = .open }

    func close() {
        if full { setFull(false); turn(.portrait) }
        mode = .off
        page.sleep()
        state = PlayState()
        clearLoop()
    }

    func ready() {
        if full { page.run("full(true)") }
        tell()
    }

    func tell() {
        page.run("hold(\(stopAtEnd || !library.queue.isEmpty || !options.autoplay))")
    }

    func toggle() { page.run(state.paused ? "play()" : "stop()") }
    func seek(_ time: Double) {
        clock.at = time
        page.run("seek(\(time))")
    }
    func skip(_ seconds: Double) { seek(min(max(clock.at + seconds, 0), state.live ? .infinity : max(state.length - 0.5, 0))) }

    func next() {
        if library.queue.isEmpty { page.run("next()") } else { playQueue(0) }
    }

    func playQueue(_ place: Int) {
        guard library.queue.indices.contains(place) else { return }
        open(Links.watch(library.queue.remove(at: place).id))
    }

    func quality(_ level: String) { page.run("level('\(level)')") }
    func speed(_ value: String) { page.run("speed('\(value)')") }
    func caption(_ code: String) { page.run("caption('\(code)')") }

    func saveMoment() {
        guard state.active else { return }
        library.moments.insert(Moment(video: state.id, title: state.title, at: clock.at), at: 0)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    func loopStart() {
        loopA = clock.at
        if let end = loopB, end <= clock.at + 0.3 { loopB = nil }
        sendLoop()
    }

    func loopEnd() {
        guard clock.at > (loopA ?? 0) + 0.3 else { return }
        loopA = loopA ?? 0
        loopB = clock.at
        sendLoop()
    }

    func clearLoop() {
        loopA = nil
        loopB = nil
        sendLoop()
    }

    func sleep(minutes: Int) {
        sleeping?.cancel()
        stopAtEnd = false
        sleepAt = minutes > 0 ? Date().addingTimeInterval(Double(minutes) * 60) : nil
        tell()
        guard minutes > 0 else { return }
        sleeping = Task { [weak self] in
            try? await Task.sleep(for: .seconds(minutes * 60))
            guard !Task.isCancelled else { return }
            self?.sleepAt = nil
            self?.page.run("stop()")
        }
    }

    func sleepAtEnd() {
        sleep(minutes: 0)
        stopAtEnd = true
        tell()
    }

    func toggleFull() {
        setFull(!full, tall: state.tall)
        turn(full && !state.tall ? .landscapeRight : .portrait)
    }

    func turned(wide: Bool) {
        guard UIDevice.current.userInterfaceIdiom == .phone else { return }
        if wide, !full, options.rotateFull, mode == .open, state.active { setFull(true) }
        if !wide, full, !fullTall { setFull(false) }
    }

    func leaving() {
        guard options.leaveMini, mode != .off, !state.paused, state.active else { return }
        page.run("pip(true)")
    }

    func returned() { page.run("pip(false)") }

    func heard(_ body: [String: Any]) {
        switch body["t"] as? String {
        case "state": update(body)
        case "full": toggleFull()
        case "ended":
            if stopAtEnd {
                stopAtEnd = false
                tell()
            } else if !library.queue.isEmpty {
                playQueue(0)
            }
        default: break
        }
    }

    private var faked = false
    func fake() {
        update(["id": "aqz-KE-bpKQ", "title": "Big Buck Bunny 60fps 4K", "by": "Blender", "length": 634.0, "at": 210.0, "height": 226.0, "paused": true, "levels": [["auto", "Auto"]], "quality": "auto", "speed": "1"])
        faked = true
    }

    private func update(_ body: [String: Any]) {
        if faked { return }
        func text(_ key: String) -> String { body[key] as? String ?? "" }
        func number(_ key: String) -> Double { (body[key] as? NSNumber)?.doubleValue ?? 0 }
        func flag(_ key: String) -> Bool { body[key] as? Bool ?? false }
        func choices(_ key: String) -> [Choice] {
            (body[key] as? [[String]] ?? []).filter { $0.count == 2 }.map { Choice(id: $0[0], name: $0[1]) }
        }
        let next = PlayState(
            id: text("id"), title: text("title"), by: text("by"), length: number("length"), paused: flag("paused"),
            ad: flag("ad"), live: flag("live"), height: number("height"), tall: flag("tall"), quality: text("quality"),
            levels: choices("levels"), caption: text("caption"), captions: choices("captions"), speed: text("speed")
        )
        let fresh = next.id != state.id
        if next != state { state = next }
        clock.at = number("at")
        if fresh {
            clearLoop()
            loadDislikes(next.id)
        }
    }

    private func loadDislikes(_ id: String) {
        dislikes = ""
        guard options.dislikes, !id.isEmpty, let url = URL(string: "https://returnyoutubedislikeapi.com/votes?videoId=\(id)") else { return }
        struct Votes: Decodable { let dislikes: Int }
        Task {
            guard let (data, _) = try? await URLSession.shared.data(from: url),
                  let votes = try? JSONDecoder().decode(Votes.self, from: data), state.id == id else { return }
            dislikes = votes.dislikes.formatted(.number.notation(.compactName)) + " dislikes"
        }
    }

    private func sendLoop() {
        page.run("loop(\(loopA.map { "\($0)" } ?? "null"), \(loopB.map { "\($0)" } ?? "null"))")
    }

    private func setFull(_ on: Bool, tall: Bool = false) {
        full = on
        fullTall = on && tall
        page.run("full(\(on))")
    }

    private func turn(_ side: UIInterfaceOrientationMask) {
        guard UIDevice.current.userInterfaceIdiom == .phone else { return }
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        scene?.requestGeometryUpdate(.iOS(interfaceOrientations: side))
    }
}
