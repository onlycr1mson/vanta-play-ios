import SwiftUI

struct GlassBar: View {
    @EnvironmentObject private var pages: Pages
    @EnvironmentObject private var options: Options
    @Binding var showTabs: Bool
    @Binding var showSettings: Bool

    var body: some View {
        VStack(spacing: 10) {
            if pages.current.watching {
                HStack {
                    GlassButton(icon: "chevron.left", label: "Back") { pages.current.view?.goBack() }
                        .opacity(pages.current.canGoBack ? 1 : 0)
                    Spacer()
                    GlassButton(icon: "pip.enter", label: "Mini player") { pages.current.run("pip()") }
                }
                .transition(.opacity)
            }
            GlassGroup {
                HStack(spacing: 8) {
                    SlideBar(spots: options.spots, selected: pages.current.spot, accent: options.accentColor) {
                        pages.select($0)
                    }
                    GlassButton(
                        icon: "square.on.square",
                        label: "Tabs",
                        badge: pages.extras.count,
                        lit: pages.current.spot == nil
                    ) { showTabs = true }
                    GlassButton(icon: "gearshape.fill", label: "Settings") { showSettings = true }
                }
            }
        }
        .frame(maxWidth: 480)
        .padding(.horizontal, 16)
        .animation(.snappy(duration: 0.25), value: pages.current.watching)
    }
}

struct GlassButton: View {
    let icon: String
    let label: String
    var badge = 0
    var lit = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold))
                .frame(width: 48, height: 48)
                .background { if lit { Circle().fill(.white.opacity(0.16)) } }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .glass(Circle())
        .overlay(alignment: .topTrailing) {
            if badge > 0 {
                Text("\(badge)")
                    .font(.system(size: 11, weight: .bold))
                    .frame(minWidth: 18, minHeight: 18)
                    .background(Color.card2, in: Capsule())
            }
        }
        .accessibilityLabel(label)
    }
}
