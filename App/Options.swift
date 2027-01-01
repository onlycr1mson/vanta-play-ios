import SwiftUI

@MainActor
final class Options: ObservableObject {
    @AppStorage("accent") var accent = "red"
    @AppStorage("border") var border = "rainbow"
    @AppStorage("borderLight") var borderLight = 1.0
    @AppStorage("noShorts") var noShorts = false
    @AppStorage("quality") var quality = "auto"
    @AppStorage("speed") var speed = "1"
    @AppStorage("keepGoing") var keepGoing = false
    @AppStorage("rotateFull") var rotateFull = true
    @AppStorage("keepTabs") var keepTabs = true
    @AppStorage("start") var start = "home"

    static let accents: [(String, Color)] = [
        ("red", Color(red: 0.55, green: 0.28, blue: 0.30)),
        ("pink", Color(red: 0.61, green: 0.27, blue: 0.44)),
        ("purple", Color(red: 0.45, green: 0.28, blue: 0.63)),
        ("green", Color(red: 0.24, green: 0.48, blue: 0.32)),
        ("orange", Color(red: 0.59, green: 0.35, blue: 0.16)),
        ("grey", Color(red: 0.36, green: 0.36, blue: 0.36))
    ]

    var accentColor: Color {
        Self.accents.first { $0.0 == accent }?.1 ?? Self.accents[0].1
    }

    var spots: [Spot] {
        Spot.allCases.filter { !(noShorts && $0 == .shorts) }
    }

    var pageJSON: String {
        let values: [String: Any] = [
            "accent": accent, "noShorts": noShorts, "quality": quality, "speed": speed, "keepGoing": keepGoing
        ]
        let data = try? JSONSerialization.data(withJSONObject: values, options: .sortedKeys)
        return data.flatMap { String(data: $0, encoding: .utf8) } ?? "{}"
    }
}

extension Color {
    static let page = Color(red: 15 / 255, green: 15 / 255, blue: 15 / 255)
    static let card = Color(red: 31 / 255, green: 31 / 255, blue: 31 / 255)
    static let card2 = Color(red: 46 / 255, green: 46 / 255, blue: 46 / 255)
    static let soft = Color(red: 166 / 255, green: 166 / 255, blue: 166 / 255)
}
