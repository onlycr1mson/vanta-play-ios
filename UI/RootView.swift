import SwiftUI

struct RootView: View {
    @EnvironmentObject private var pages: Pages
    @EnvironmentObject private var options: Options
    @State private var showTabs = false
    @State private var showSettings = false

    var body: some View {
        GeometryReader { geo in
            let low = max(geo.safeAreaInsets.bottom - 12, 12)
            ZStack(alignment: .bottom) {
                (pages.full ? Color.black : Color.page).ignoresSafeArea()

                PageHost(current: pages.current, awake: pages.awake)
                    .padding(.bottom, pages.current.onShorts && !pages.full ? low + 64 : 0)
                    .ignoresSafeArea(.container, edges: pages.full ? .all : .bottom)

                if pages.current.failed {
                    offline
                } else if !pages.current.loaded {
                    ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
                }

                if !pages.full {
                    GlassBar(showTabs: $showTabs, showSettings: $showSettings)
                        .padding(.bottom, low)
                        .ignoresSafeArea(.container, edges: .bottom)
                        .transition(.opacity)
                }

                if options.border != "off" && !pages.full {
                    GlowBorder(look: options.border, strength: options.borderLight)
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                        .transition(.opacity)
                }
            }
            .onChange(of: geo.size.width > geo.size.height) { _, wide in pages.turned(wide: wide) }
        }
        .ignoresSafeArea(.keyboard)
        .statusBarHidden(pages.full)
        .persistentSystemOverlays(pages.full ? .hidden : .automatic)
        .onChange(of: options.pageJSON) { pages.styleAll() }
        .sheet(isPresented: $showTabs) { TabsView() }
        .sheet(isPresented: $showSettings) { SettingsView() }
    }

    private var offline: some View {
        VStack(spacing: 14) {
            Text("Couldn't load the page").font(.headline)
            Button("Try again") { pages.current.reload() }
                .buttonStyle(.plain)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .glass(Capsule())
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.page)
    }
}
