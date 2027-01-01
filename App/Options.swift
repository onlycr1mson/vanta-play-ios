import SwiftUI

@MainActor
final class Options: ObservableObject {
    @AppStorage("accent") var accent = "red"
    @AppStorage("border") var border = "rainbow"
    @AppStorage("borderLight") var borderLight = 1.0
    @AppStorage("borderSize") var borderSize = 6.0
    @AppStorage("borderIn") var borderIn = 5.0
    @AppStorage("noShorts") var noShorts = false
    @AppStorage("focus") var focus = false
    @AppStorage("quality") var quality = "auto"
    @AppStorage("speed") var speed = "1"
    @AppStorage("sound") var sound = "normal"
    @AppStorage("boost") var boost = "100"
    @AppStorage("autoplay") var autoplay = true
    @AppStorage("keepGoing") var keepGoing = false
    @AppStorage("dislikes") var dislikes = true
    @AppStorage("rotateFull") var rotateFull = true
    @AppStorage("leaveMini") var leaveMini = true
    @AppStorage("miniSize") var miniSize = "medium"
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
    static let speeds = [("0.5", "0.5x"), ("0.75", "0.75x"), ("1", "Normal"), ("1.25", "1.25x"), ("1.5", "1.5x"), ("1.75", "1.75x"), ("2", "2x")]
    static let sounds = [("normal", "Normal"), ("bass", "Bass"), ("voice", "Voice"), ("night", "Night")]
    static let boosts = [("100", "Off"), ("150", "150%"), ("200", "200%"), ("250", "250%"), ("300", "300%")]

    var accentColor: Color {
        Self.accents.first { $0.0 == accent }?.1 ?? Self.accents[0].1
    }

    var spots: [Spot] {
        Spot.allCases.filter { !(noShorts && $0 == .shorts) }
    }

    var miniWidth: CGFloat {
        switch miniSize {
        case "small": return 170
        case "large": return 270
        default: return 220
        }
    }

    var pageJSON: String {
        let values: [String: Any] = [
            "accent": accent, "noShorts": noShorts, "focus": focus, "quality": quality,
            "speed": speed, "sound": sound, "boost": boost, "keepGoing": keepGoing
        ]
        let data = try? JSONSerialization.data(withJSONObject: values, options: .sortedKeys)
        return data.flatMap { String(data: $0, encoding: .utf8) } ?? "{}"
    }
}

extension Color {
    static let page = Color(red: 5 / 255, green: 5 / 255, blue: 5 / 255)
    static let card = Color(red: 17 / 255, green: 17 / 255, blue: 17 / 255)
    static let card2 = Color(red: 30 / 255, green: 30 / 255, blue: 30 / 255)
    static let soft = Color(red: 150 / 255, green: 150 / 255, blue: 150 / 255)
}
