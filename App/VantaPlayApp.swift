import AVFoundation
import SwiftUI

@main
struct VantaPlayApp: App {
    @StateObject private var options: Options
    @StateObject private var library: Library
    @StateObject private var player: Player
    @StateObject private var pages: Pages

    init() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
        let options = Options()
        let library = Library()
        let player = Player(options: options, library: library)
        _options = StateObject(wrappedValue: options)
        _library = StateObject(wrappedValue: library)
        _player = StateObject(wrappedValue: player)
        _pages = StateObject(wrappedValue: Pages(options: options, player: player))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(options)
                .environmentObject(library)
                .environmentObject(player)
                .environmentObject(pages)
                .preferredColorScheme(.dark)
                .tint(.white)
        }
    }
}
