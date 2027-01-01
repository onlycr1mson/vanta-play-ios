import SwiftUI

struct RootView: View {
    @EnvironmentObject private var web: WebModel
    @AppStorage("glowOn") private var glowOn = true
    @AppStorage("glowStrength") private var glowStrength = 0.9
    @State private var showSettings = false

    var body: some View {
        GeometryReader { geo in
            let roundScreen = geo.safeAreaInsets.bottom > 0
            ZStack(alignment: .bottom) {
                Color.black.ignoresSafeArea()

                WebPage(view: web.view)
                    .padding(.bottom, web.tab == .shorts ? 66 + geo.safeAreaInsets.bottom : 0)
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .padding(.horizontal, 7)
                    .padding(.bottom, 7)
                    .ignoresSafeArea(.container, edges: .bottom)

                if web.failed { offline }

                if !web.isFullscreen {
                    GlassBar(showSettings: $showSettings)
                        .padding(.bottom, roundScreen ? 0 : 14)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                if glowOn && !web.isFullscreen {
                    GlowBorder(strength: glowStrength, radius: roundScreen ? 54 : 14)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: web.isFullscreen)
        }
        .ignoresSafeArea(.keyboard)
        .sheet(isPresented: $showSettings) { SettingsView() }
    }

    private var offline: some View {
        VStack(spacing: 14) {
            Text("Couldn't load the page").font(.headline)
            Button("Try again") { web.reload() }
                .buttonStyle(.plain)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .glass(Capsule())
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black)
        .padding(.horizontal, 7)
    }
}
