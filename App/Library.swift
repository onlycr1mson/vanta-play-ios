import Foundation

struct Clip: Codable, Identifiable, Equatable {
    let id: String
    var title: String
    var by = ""
}

struct Moment: Codable, Identifiable, Equatable {
    var id = UUID()
    let video: String
    let title: String
    let at: Double
    var note = ""
}

@MainActor
final class Library: ObservableObject {
    @Published var queue: [Clip] { didSet { keep(queue, "queue") } }
    @Published var moments: [Moment] { didSet { keep(moments, "moments") } }
    @Published var topics: [String] { didSet { keep(topics, "topics") } }
    @Published var hiddenChips: [String] { didSet { keep(hiddenChips, "hiddenChips") } }
    @Published var foldedChips: Bool { didSet { keep(foldedChips, "foldedChips") } }
    @Published var searches: [String] { didSet { keep(searches, "searches") } }

    init() {
        queue = Self.load("queue") ?? []
        moments = Self.load("moments") ?? []
        topics = Self.load("topics") ?? []
        hiddenChips = Self.load("hiddenChips") ?? []
        foldedChips = Self.load("foldedChips") ?? false
        searches = Self.load("searches") ?? []
    }

    func addToQueue(_ id: String) {
        guard !queue.contains(where: { $0.id == id }) else { return }
        queue.append(Clip(id: id, title: ""))
        Task {
            guard let name = await Self.name(of: id), let place = queue.firstIndex(where: { $0.id == id }) else { return }
            queue[place].title = name.title
            queue[place].by = name.author_name
        }
    }

    func searched(_ text: String) {
        searches.removeAll { $0.caseInsensitiveCompare(text) == .orderedSame }
        searches.insert(text, at: 0)
        searches = Array(searches.prefix(12))
    }

    struct Name: Decodable {
        let title: String
        let author_name: String
    }

    static func name(of id: String) async -> Name? {
        guard let url = URL(string: "https://www.youtube.com/oembed?format=json&url=https://www.youtube.com/watch?v%3D\(id)"),
              let (data, _) = try? await URLSession.shared.data(from: url) else { return nil }
        return try? JSONDecoder().decode(Name.self, from: data)
    }

    private func keep<T: Encodable>(_ value: T, _ key: String) {
        UserDefaults.standard.set(try? JSONEncoder().encode(value), forKey: "lib." + key)
    }

    private static func load<T: Decodable>(_ key: String) -> T? {
        UserDefaults.standard.data(forKey: "lib." + key).flatMap { try? JSONDecoder().decode(T.self, from: $0) }
    }
}
