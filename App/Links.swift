import Foundation

enum Links {
    static func video(_ url: URL) -> String? {
        let parts = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let host = url.host?.lowercased() ?? ""
        var id: String?
        if host == "youtu.be" || host.hasSuffix(".youtu.be") {
            id = url.pathComponents.dropFirst().first
        } else if host.hasSuffix("youtube.com"), url.path == "/watch" {
            id = parts?.queryItems?.first { $0.name == "v" }?.value
        }
        guard let id, id.range(of: "^[A-Za-z0-9_-]{11}$", options: .regularExpression) != nil else { return nil }
        return id
    }

    static func watch(_ id: String, at seconds: Double = 0) -> URL {
        URL(string: "https://m.youtube.com/watch?v=\(id)" + (seconds > 0 ? "&t=\(Int(seconds))s" : ""))!
    }

    static func search(_ text: String, kind: String = "") -> URL {
        var parts = URLComponents(string: "https://m.youtube.com/results")!
        parts.queryItems = [URLQueryItem(name: "search_query", value: text)]
        if !kind.isEmpty { parts.queryItems?.append(URLQueryItem(name: "sp", value: kind)) }
        return parts.url!
    }

    static func picture(_ id: String) -> URL? {
        URL(string: "https://i.ytimg.com/vi/\(id)/mqdefault.jpg")
    }

    static func time(_ seconds: Double) -> String {
        guard seconds.isFinite else { return "0:00" }
        let total = Int(max(seconds, 0))
        let (h, m, s) = (total / 3600, total / 60 % 60, total % 60)
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
    }
}
