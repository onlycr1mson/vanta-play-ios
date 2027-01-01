import SwiftUI

struct PlayerControls: View {
    @EnvironmentObject private var player: Player
    let inset: EdgeInsets
    @State private var shown = true
    @State private var touched = Date()

    private var state: PlayState { player.state }

    var body: some View {
        ZStack {
            if state.active {
                Color.black.opacity(shown ? 0.38 : 0.001)
                    .contentShape(Rectangle())
                    .gesture(taps)
                    .simultaneousGesture(swipe)
                GlassGroup { buttons }
                    .opacity(shown ? 1 : 0)
                    .allowsHitTesting(shown)
            } else {
                VStack {
                    HStack {
                        GlassButton(icon: "down", label: "Minimise", size: 40, action: minimize)
                        Spacer()
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
            }
        }
        .animation(.easeOut(duration: 0.2), value: shown)
        .task(id: touched) {
            try? await Task.sleep(for: .seconds(3.5))
            if !Task.isCancelled, !state.paused { shown = false }
        }
        .onChange(of: state.paused) { touched = Date() }
        .onChange(of: state.id) {
            shown = true
            touched = Date()
        }
    }

    private var buttons: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                GlassButton(icon: "down", label: "Minimise", size: 40, action: minimize)
                VStack(alignment: .leading, spacing: 1) {
                    Text(state.title).font(.system(size: 14, weight: .semibold)).lineLimit(1)
                    Text([state.by, player.dislikes].filter { !$0.isEmpty }.joined(separator: " · "))
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.75))
                        .lineLimit(1)
                }
                .shadow(color: .black.opacity(0.6), radius: 4)
                Spacer(minLength: 0)
                PlayerMenu()
            }
            Spacer(minLength: 0)
            HStack(spacing: player.full ? 34 : 16) {
                GlassButton(icon: "back10", label: "Back 10 seconds", size: 44) { act { player.skip(-10) } }
                GlassButton(icon: state.paused ? "play" : "pause", label: state.paused ? "Play" : "Pause", size: 60) {
                    act { player.toggle() }
                }
                GlassButton(icon: "skip10", label: "Forward 10 seconds", size: 44) { act { player.skip(10) } }
                GlassButton(icon: "next", label: "Next video", size: 44) { act { player.next() } }
            }
            Spacer(minLength: 0)
            HStack(spacing: 10) {
                Scrubber(clock: player.clock) { touched = Date() }
                GlassButton(icon: "mini", label: "Mini player outside the app", size: 38) { act { player.page.run("pip(true)") } }
                GlassButton(icon: player.full ? "shrink" : "grow", label: player.full ? "Leave fullscreen" : "Fullscreen", size: 38) {
                    act { player.toggleFull() }
                }
            }
        }
        .padding(.leading, max(inset.leading, 20))
        .padding(.trailing, max(inset.trailing, 20))
        .padding(.top, player.full ? max(inset.top, 14) : 8)
        .padding(.bottom, player.full ? max(inset.bottom, 14) : 8)
    }

    private var taps: some Gesture {
        SpatialTapGesture(count: 2)
            .onEnded { tap in
                let wide = UIScreen.main.bounds.width
                player.skip(tap.location.x < wide / 2 ? -10 : 10)
            }
            .exclusively(before: TapGesture().onEnded {
                shown.toggle()
                touched = Date()
            })
    }

    private var swipe: some Gesture {
        DragGesture(minimumDistance: 30)
            .onEnded { end in
                guard abs(end.translation.height) > abs(end.translation.width) else { return }
                if end.translation.height > 50 {
                    if player.full { player.toggleFull() } else { minimize() }
                } else if end.translation.height < -50, !player.full {
                    player.toggleFull()
                }
            }
    }

    private func act(_ work: () -> Void) {
        touched = Date()
        work()
    }

    private func minimize() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.86)) { player.minimize() }
    }
}
