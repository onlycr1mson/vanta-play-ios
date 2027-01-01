import Foundation

enum PlayTab: String, CaseIterable, Identifiable {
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

    var path: String {
        switch self {
        case .home: return "/"
        case .shorts: return "/shorts"
        case .subs: return "/feed/subscriptions"
        case .you: return "/feed/library"
        }
    }

    static func matching(_ url: URL) -> PlayTab? {
        let path = url.path
        if path.isEmpty || path == "/" { return .home }
        if path.hasPrefix("/shorts") { return .shorts }
        if path.hasPrefix("/feed/subscriptions") { return .subs }
        if path.hasPrefix("/feed/library") || path.hasPrefix("/feed/you") { return .you }
        return nil
    }
}
