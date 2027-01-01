import Foundation

@MainActor
final class Updates: ObservableObject {
    @Published var text = ""
    @Published var ready = false
    @Published var busy = false

    static let page = URL(string: "https://github.com/onlycr1mson/vanta-play-ios/releases/latest")!
    private static let api = URL(string: "https://api.github.com/repos/onlycr1mson/vanta-play-ios/releases/latest")!

    let build = Int(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "") ?? 0
    let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""

    private struct Release: Decodable {
        let tag_name: String
    }

    func check() async {
        busy = true
        defer { busy = false }
        do {
            let (data, _) = try await URLSession.shared.data(from: Self.api)
            let parts = try JSONDecoder().decode(Release.self, from: data).tag_name.split(separator: "-")
            let latest = parts.count > 1 ? Int(parts[1]) ?? 0 : 0
            ready = latest > build
            text = ready ? "Build \(latest) is ready" : "You have the newest one"
        } catch {
            text = "Couldn't check right now"
        }
    }
}
