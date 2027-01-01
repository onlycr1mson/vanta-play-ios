import SwiftUI

struct GlassBar: View {
    @EnvironmentObject private var pages: Pages
    @EnvironmentObject private var player: Player
    @EnvironmentObject private var options: Options
    @Binding var showLibrary: Bool
    @Binding var showSettings: Bool

    var body: some View {
        GlassGroup {
            HStack(spacing: 8) {
                SlideBar(
                    spots: options.spots,
                    selected: player.mode == .open ? nil : pages.current.spot,
                    accent: options.accentColor
                ) { pages.select($0) }
                GlassButton(icon: "tabs", label: "Tabs", badge: pages.extras.count, lit: pages.current.spot == nil) {
                    showLibrary = true
                }
                GlassButton(icon: "settings", label: "Settings") { showSettings = true }
            }
        }
        .frame(maxWidth: 480)
        .padding(.horizontal, 18)
    }
}
