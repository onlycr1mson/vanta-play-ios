import SwiftUI

struct LoadingScreen: View {
    let progress: Double
    @State private var start = Date()

    private let red = Color(red: 1, green: 0, blue: 0)

    var body: some View {
        GeometryReader { geo in
            let wide = min(geo.size.width * 0.5, 340)
            let at = min(max(progress, 0.04), 1)
            ZStack {
                Color.page
                VStack(spacing: 0) {
                    TimelineView(.animation) { time in
                        let clock = time.date.timeIntervalSince(start)
                        Image("logo")
                            .resizable()
                            .frame(width: 112, height: 112)
                            .scaleEffect(grow(clock))
                            .opacity(min(clock / 0.3, 1))
                    }
                    .padding(.bottom, 36)
                    ZStack(alignment: .leading) {
                        Capsule().fill(.white.opacity(0.16)).frame(height: 4)
                        Capsule().fill(.white.opacity(0.2)).frame(width: wide * min(at + 0.14, 1), height: 4)
                        Capsule().fill(red).frame(width: wide * at, height: 4)
                        Circle().fill(red).frame(width: 14, height: 14).offset(x: wide * at - 7)
                    }
                    .frame(width: wide, height: 4)
                    Text(at < 0.35 ? "Starting" : "Loading")
                        .font(.system(size: 14))
                        .foregroundStyle(Color.soft)
                        .padding(.top, 18)
                }
            }
            .animation(.easeOut(duration: 0.35), value: progress)
        }
        .ignoresSafeArea()
    }

    private func grow(_ clock: Double) -> Double {
        guard clock < 0.6 else { return 1 + 0.025 * (1 - cos((clock - 0.6) * 2.618)) }
        let t = clock / 0.6 - 1
        return 0.6 + 0.4 * (1 + 2.56 * t * t * t + 1.56 * t * t)
    }
}
