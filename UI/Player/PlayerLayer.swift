import SwiftUI

struct PlayerLayer: View {
    @EnvironmentObject private var player: Player
    @EnvironmentObject private var options: Options
    let screen: CGSize
    let inset: EdgeInsets
    let low: CGFloat
    @AppStorage("miniLeft") private var left = false
    @AppStorage("miniTop") private var up = false
    @State private var drag = CGSize.zero

    var body: some View {
        let full = player.full
        let open = player.mode == .open
        let page = full ? CGRect(origin: .zero, size: screen) : CGRect(
            x: inset.leading, y: inset.top,
            width: screen.width - inset.leading - inset.trailing, height: screen.height - inset.top
        )
        let shape = player.state.height > 0 ? player.state.height / page.width : 9 / 16
        let spot = open ? page : mini(min(max(shape, 0.4), 1.2))

        ZStack {
            if open { (full ? Color.black : Color.page).transition(.opacity) }

            PlayerHost(page: player.page, size: page.size, radius: open ? 0 : 20)
                .frame(width: spot.width, height: spot.height)
                .allowsHitTesting(open)
                .overlay { if !open { MiniControls() } }
                .overlay {
                    if !open {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(.white.opacity(0.18), lineWidth: 1)
                            .allowsHitTesting(false)
                    }
                }
                .shadow(color: .black.opacity(open ? 0 : 0.6), radius: 16, y: 6)
                .position(x: spot.midX + (open ? 0 : drag.width), y: spot.midY + (open ? 0 : drag.height))
                .gesture(move, including: open ? .subviews : .all)

            if open {
                let high = full ? screen.height : page.width * shape
                PlayerControls(inset: full ? inset : EdgeInsets())
                    .frame(width: page.width, height: high)
                    .position(x: page.midX, y: page.minY + high / 2)
                    .transition(.opacity)
            }
        }
        .frame(width: screen.width, height: screen.height)
    }

    private func mini(_ shape: CGFloat) -> CGRect {
        let wide = options.miniWidth
        let high = wide * shape
        return CGRect(
            x: left ? 16 : screen.width - wide - 16,
            y: up ? inset.top + 110 : screen.height - low - 66 - high,
            width: wide, height: high
        )
    }

    private var move: some Gesture {
        DragGesture()
            .onChanged { drag = $0.translation }
            .onEnded { end in
                let (x, y) = (end.predictedEndTranslation.width, end.predictedEndTranslation.height)
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    if abs(x) > 90 { left = x < 0 }
                    if abs(y) > 140 { up = y < 0 }
                    drag = .zero
                }
            }
    }
}

struct MiniControls: View {
    @EnvironmentObject private var player: Player

    var body: some View {
        Color.clear
            .contentShape(Rectangle())
            .onTapGesture { withAnimation(.spring(response: 0.4, dampingFraction: 0.86)) { player.expand() } }
            .accessibilityElement()
            .accessibilityLabel("Open \(player.state.title)")
            .accessibilityAddTraits(.isButton)
            .overlay(alignment: .topTrailing) {
                GlassButton(icon: "close", label: "Close video", size: 34) { withAnimation { player.close() } }.padding(6)
            }
            .overlay(alignment: .bottomLeading) {
                GlassButton(icon: player.state.paused ? "play" : "pause", label: player.state.paused ? "Play" : "Pause", size: 38) {
                    player.toggle()
                }
                .padding(6)
            }
    }
}
