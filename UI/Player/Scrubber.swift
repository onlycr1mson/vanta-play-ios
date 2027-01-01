import SwiftUI

struct Scrubber: View {
    @EnvironmentObject private var player: Player
    @EnvironmentObject private var library: Library
    @ObservedObject var clock: Clock
    let touch: () -> Void
    @State private var held: Double?

    private var length: Double { player.state.length }
    private var at: Double { held ?? clock.at }

    var body: some View {
        if player.state.live {
            HStack {
                Text("LIVE")
                    .font(.system(size: 12, weight: .bold))
                    .padding(.horizontal, 10)
                    .frame(height: 28)
                    .background(.red, in: Capsule())
                Spacer()
            }
        } else {
            HStack(spacing: 10) {
                Text(Links.time(at)).monospacedDigit()
                track
                Text(Links.time(length)).monospacedDigit()
            }
            .font(.system(size: 12, weight: .semibold))
            .padding(.horizontal, 14)
            .frame(height: 38)
            .glass(Capsule())
        }
    }

    private var track: some View {
        GeometryReader { geo in
            let wide = geo.size.width
            let part = length > 0 ? min(max(at / length, 0), 1) : 0
            ZStack(alignment: .leading) {
                Capsule().fill(.white.opacity(0.25)).frame(height: held == nil ? 4 : 8)
                if let a = player.loopA, length > 0 {
                    let b = player.loopB ?? length
                    Capsule().fill(.yellow.opacity(0.6)).frame(width: max(wide * (b - a) / length, 2), height: 8).offset(x: wide * a / length)
                }
                Capsule().fill(.red).frame(width: wide * part, height: held == nil ? 4 : 8)
                ForEach(library.moments.filter { $0.video == player.state.id }) { moment in
                    Circle().fill(.white).frame(width: 6, height: 6).offset(x: length > 0 ? wide * moment.at / length - 3 : 0)
                }
                Circle().fill(.red).frame(width: held == nil ? 12 : 18).offset(x: wide * part - (held == nil ? 6 : 9))
            }
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged {
                        held = min(max($0.location.x / wide, 0), 1) * length
                        touch()
                    }
                    .onEnded { _ in
                        if let held { player.seek(held) }
                        held = nil
                        touch()
                    }
            )
            .animation(.snappy(duration: 0.15), value: held == nil)
        }
        .accessibilityElement()
        .accessibilityLabel("Position")
        .accessibilityValue("\(Links.time(at)) of \(Links.time(length))")
        .accessibilityAdjustableAction { player.skip($0 == .increment ? 10 : -10) }
    }
}
