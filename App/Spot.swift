import Foundation

enum Spot: String, CaseIterable, Identifiable {
    case home, shorts, subs, you

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return "Home"
        case .shorts: return "Shorts"
        case .subs: return "Subs"
        case .you: return "You"
        }
    }

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .shorts: return "bolt.fill"
        case .subs: return "rectangle.stack.fill"
        case .you: return "person.fill"
        }
    }

    var url: URL {
        switch self {
        case .home: return URL(string: "https://m.youtube.com/")!
        case .shorts: return URL(string: "https://m.youtube.com/shorts")!
        case .subs: return URL(string: "https://m.youtube.com/feed/subscriptions")!
        case .you: return URL(string: "https://m.youtube.com/feed/library")!
        }
    }

    func owns(_ url: URL) -> Bool {
        let path = url.path
        switch self {
        case .home: return path.isEmpty || path == "/"
        case .shorts: return path.hasPrefix("/shorts")
        case .subs: return path.hasPrefix("/feed/subscriptions")
        case .you: return path.hasPrefix("/feed/library") || path.hasPrefix("/feed/you")
        }
    }
}
