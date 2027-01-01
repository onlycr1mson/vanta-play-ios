import SwiftUI

struct GlowBorder: View {
    let strength: Double
    let radius: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var spin = false

    private let colors: [Color] = [.red, .orange, .yellow, .green, .cyan, .purple, .pink, .red]

    var body: some View {
        GeometryReader { geo in
            let side = hypot(geo.size.width, geo.size.height)
            AngularGradient(colors: colors, center: .center)
                .frame(width: side, height: side)
                .rotationEffect(.degrees(spin ? 360 : 0))
                .position(x: geo.size.width / 2, y: geo.size.height / 2)
                .mask {
                    ZStack {
                        ring.strokeBorder(lineWidth: 8).blur(radius: 7)
                        ring.strokeBorder(lineWidth: 2.5)
                    }
                }
        }
        .opacity(strength)
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.linear(duration: 9).repeatForever(autoreverses: false)) {
                spin = true
            }
        }
    }

    private var ring: RoundedRectangle {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
    }
}
