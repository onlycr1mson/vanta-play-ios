import SwiftUI

extension View {
    @ViewBuilder
    func glass<S: Shape>(_ shape: S, dark: Double = 0.45) -> some View {
        if #available(iOS 26.0, *) {
            glassEffect(.regular.tint(.black.opacity(dark)).interactive(), in: shape)
        } else {
            background(.ultraThinMaterial, in: shape)
                .background(.black.opacity(dark), in: shape)
                .overlay(shape.stroke(.white.opacity(0.15), lineWidth: 1))
        }
    }

    @ViewBuilder
    func glassSheet() -> some View {
        if #available(iOS 26.0, *) {
            background { Color.black.opacity(0.6).ignoresSafeArea() }
        } else {
            presentationCornerRadius(40).presentationBackground(.ultraThinMaterial)
        }
    }
}

struct GlassGroup<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: 8) { content }
        } else {
            content
        }
    }
}

struct GlassButton: View {
    let icon: String
    let label: String
    var size: CGFloat = 48
    var badge = 0
    var lit = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            picture
                .frame(width: size, height: size)
                .background { if lit { Circle().fill(.white.opacity(0.16)) } }
                .contentShape(Circle())
        }
        .buttonStyle(.press)
        .glass(Circle())
        .accessibilityLabel(badge > 0 ? "\(label), \(badge) open" : label)
    }

    @ViewBuilder
    private var picture: some View {
        if badge > 0 {
            Text("\(badge)")
                .font(.system(size: 13, weight: .bold))
                .frame(width: 22, height: 22)
                .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).stroke(lineWidth: 2))
        } else {
            Icon(icon, size * 0.46)
        }
    }
}
