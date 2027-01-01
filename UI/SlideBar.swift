import SwiftUI

struct SlideBar: View {
    let spots: [Spot]
    let selected: Spot?
    let accent: Color
    let pick: (Spot) -> Void

    @State private var finger: CGFloat?
    @State private var over: Int?

    var body: some View {
        GeometryReader { geo in
            let cell = geo.size.width / CGFloat(max(spots.count, 1))
            let index = over ?? spots.firstIndex { $0 == selected }
            ZStack(alignment: .leading) {
                if let index {
                    Capsule()
                        .fill(finger == nil ? accent : .white.opacity(0.22))
                        .overlay(Capsule().stroke(.white.opacity(finger == nil ? 0 : 0.35), lineWidth: 1))
                        .frame(width: cell)
                        .scaleEffect(finger == nil ? 1 : 1.14)
                        .offset(x: pillX(index, cell, geo.size.width))
                }
                HStack(spacing: 0) {
                    ForEach(Array(spots.enumerated()), id: \.element) { place, spot in
                        label(spot, on: place == index)
                            .frame(width: cell)
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel(spot.title)
                            .accessibilityAddTraits(spot == selected ? [.isButton, .isSelected] : .isButton)
                            .accessibilityAction { pick(spot) }
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .leading)
            .contentShape(Capsule())
            .gesture(slide(cell))
            .animation(.spring(response: 0.28, dampingFraction: 0.78), value: index)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: finger == nil)
        }
        .frame(height: 48)
        .padding(4)
        .glass(Capsule())
        .sensoryFeedback(.selection, trigger: over) { _, new in new != nil }
    }

    private func label(_ spot: Spot, on: Bool) -> some View {
        VStack(spacing: 2) {
            Icon(on ? spot.rawValue + "-on" : spot.rawValue)
            Text(spot.title).font(.system(size: 10, weight: .medium))
        }
        .foregroundStyle(.white.opacity(on ? 1 : 0.75))
        .scaleEffect(on && finger != nil ? 1.14 : 1)
    }

    private func pillX(_ index: Int, _ cell: CGFloat, _ width: CGFloat) -> CGFloat {
        guard let finger else { return CGFloat(index) * cell }
        return min(max(finger - cell / 2, 0), width - cell)
    }

    private func slide(_ cell: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { move in
                finger = move.location.x
                over = min(max(Int(move.location.x / cell), 0), spots.count - 1)
            }
            .onEnded { _ in
                if let over { pick(spots[over]) }
                finger = nil
                over = nil
            }
    }
}
