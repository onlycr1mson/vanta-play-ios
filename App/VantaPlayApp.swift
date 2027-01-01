import AVFoundation
import SwiftUI

@main
struct VantaPlayApp: App {
    @StateObject private var options: Options
    @StateObject private var pages: Pages

    init() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
        let options = Options()
        _options = StateObject(wrappedValue: options)
        _pages = StateObject(wrappedValue: Pages(options: options))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(options)
                .environmentObject(pages)
                .preferredColorScheme(.dark)
                .tint(.white)
        }
    }
}
