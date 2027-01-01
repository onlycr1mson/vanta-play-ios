import SwiftUI

struct RootView: View {
    @EnvironmentObject private var pages: Pages
    @EnvironmentObject private var player: Player
    @EnvironmentObject private var options: Options
    @Environment(\.scenePhase) private var phase
    @State private var showLibrary = CommandLine.arguments.contains("-tabs")
    @State private var showSettings = CommandLine.arguments.contains("-settings")
    @State private var searching = false

    var body: some View {
        GeometryReader { geo in
            let inset = geo.safeAreaInsets
            let screen = CGSize(
                width: geo.size.width + inset.leading + inset.trailing,
                height: geo.size.height + inset.top + inset.bottom
            )
            let low = max(inset.bottom - 12, 14)
            let open = player.mode == .open
            let modal = open ? player.page.modal : pages.current.modal

            ZStack(alignment: .top) {
                Color.page

                PageHost(current: pages.current, awake: pages.awake)
                    .padding(.leading, inset.leading)
                    .padding(.trailing, inset.trailing)
                    .padding(.bottom, pages.current.onShorts ? low + 66 : 0)

                if pages.current.failed { offline } else if !pages.current.loaded && pages.started { ProgressView().frame(maxHeight: .infinity) }

                if !open && !modal {
                    TopBar(searching: $searching)
                        .padding(.top, inset.top + 4)
                        .padding(.horizontal, inset.leading)
                        .offset(y: pages.current.scrolledAway ? -(inset.top + 110) : 0)
                        .animation(.snappy(duration: 0.3), value: pages.current.scrolledAway)
                        .transition(.opacity)
                }

                if player.mode != .off {
                    PlayerLayer(screen: screen, inset: inset, low: low).transition(.opacity)
                }

                if !player.full && !modal {
                    GlassBar(showLibrary: $showLibrary, showSettings: $showSettings)
                        .padding(.bottom, low)
                        .frame(maxHeight: .infinity, alignment: .bottom)
                        .transition(.opacity)
                }

                if searching {
                    SearchView(shown: $searching).padding(.top, inset.top + 4).transition(.opacity)
                }

                if !pages.started && !pages.current.failed {
                    LoadingScreen(progress: pages.current.progress).transition(.opacity)
                }

                if options.border != "off" && !player.full {
                    GlowBorder(look: options.border, strength: options.borderLight, size: options.borderSize, inset: options.borderIn)
                        .allowsHitTesting(false)
                        .transition(.opacity)
                }
            }
            .frame(width: screen.width, height: screen.height)
            .ignoresSafeArea()
            .animation(.spring(response: 0.4, dampingFraction: 0.86), value: player.mode)
            .animation(.easeInOut(duration: 0.25), value: player.full)
            .animation(.easeOut(duration: 0.2), value: modal)
            .animation(.easeOut(duration: 0.2), value: searching)
            .animation(.easeOut(duration: 0.4), value: pages.started)
            .onChange(of: geo.size.width > geo.size.height) { _, wide in player.turned(wide: wide) }
            .onChange(of: inset.top, initial: true) { setRoom(inset, low) }
        }
        .ignoresSafeArea(.keyboard)
        .statusBarHidden(player.full)
        .persistentSystemOverlays(player.full ? .hidden : .automatic)
        .onChange(of: options.pageJSON) { pages.styleAll() }
        .onChange(of: options.autoplay) { player.tell() }
        .onChange(of: phase) { old, new in
            if old == .active && new == .inactive { player.leaving() }
            if new == .active { player.returned() }
        }
        .task {
            let a = CommandLine.arguments
            if a.contains("-results") { pages.browse(Links.search("minecraft build")) }
            if a.contains("-shorts") { pages.select(.shorts) }
            if a.contains("-search") { try? await Task.sleep(for: .seconds(8)); searching = true }
            if a.contains("-video") {
                pages.play(URL(string: "https://m.youtube.com/watch?v=aqz-KE-bpKQ")!)
                try? await Task.sleep(for: .seconds(9))
                player.fake()
                if a.contains("-mini") { try? await Task.sleep(for: .seconds(1)); player.minimize() }
                if a.contains("-full") { try? await Task.sleep(for: .seconds(1)); player.toggleFull() }
            }
        }
        .sheet(isPresented: $showLibrary) { LibraryView() }
        .sheet(isPresented: $showSettings) { SettingsView() }
    }

    private func setRoom(_ inset: EdgeInsets, _ low: CGFloat) {
        pages.setRoom(top: inset.top + 58, home: 42, bottom: low + 66)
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
