import AVFoundation
import SwiftUI

@main
struct VantaPlayApp: App {
    @StateObject private var web = WebModel()

    init() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(web)
                .preferredColorScheme(.dark)
                .tint(.white)
        }
    }
}
