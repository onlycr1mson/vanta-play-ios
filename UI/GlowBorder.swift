import SwiftUI

struct GlowBorder: UIViewRepresentable {
    let look: String
    let strength: Double
    let size: Double
    let inset: Double

    func makeUIView(context: Context) -> GlowView { GlowView() }

    func updateUIView(_ view: GlowView, context: Context) {
        view.alpha = strength
        view.show(look)
        view.shape(size, inset)
    }
}

final class GlowView: UIView {
    private let colours = CAGradientLayer()
    private let ring = CALayer()
    private var look = ""
    private var drawn = CGSize.zero
    private var thick: CGFloat = 6
    private var inset: CGFloat = 5

    private static let sets: [String: [UIColor]] = [
        "rainbow": [0, 0.08, 0.16, 0.36, 0.52, 0.76, 0.9, 1].map {
            UIColor(hue: $0, saturation: 0.85, brightness: 1, alpha: 1)
        },
        "red": [.init(red: 1, green: 0.15, blue: 0.2, alpha: 1), .init(red: 1, green: 0.45, blue: 0.45, alpha: 1), .init(red: 1, green: 0.15, blue: 0.2, alpha: 1)],
        "purple": [.init(red: 0.78, green: 0.49, blue: 1, alpha: 1), .init(red: 1, green: 0.44, blue: 0.69, alpha: 1), .init(red: 0.78, green: 0.49, blue: 1, alpha: 1)],
        "green": [.init(red: 0.2, green: 0.9, blue: 0.45, alpha: 1), .init(red: 0.65, green: 0.91, blue: 0.74, alpha: 1), .init(red: 0.2, green: 0.9, blue: 0.45, alpha: 1)],
        "white": [.white, .white]
    ]

    private static let screenRadius: CGFloat = {
        let key = "_displayCornerRadius"
        guard UIScreen.main.responds(to: NSSelectorFromString(key)) else { return 55 }
        return UIScreen.main.value(forKey: key) as? CGFloat ?? 55
    }()

    init() {
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        isAccessibilityElement = false
        colours.type = .conic
        colours.startPoint = CGPoint(x: 0.5, y: 0.5)
        colours.endPoint = CGPoint(x: 0.5, y: 0)
        layer.addSublayer(colours)
        layer.mask = ring
    }

    required init?(coder: NSCoder) { nil }

    func show(_ next: String) {
        guard next != look else { return }
        look = next
        colours.colors = (Self.sets[next] ?? Self.sets["rainbow"]!).map(\.cgColor)
        colours.removeAllAnimations()
        guard next != "white", !UIAccessibility.isReduceMotionEnabled else { return }
        let spin = CABasicAnimation(keyPath: "transform.rotation.z")
        spin.fromValue = 0
        spin.toValue = CGFloat.pi * 2
        spin.duration = 10
        spin.repeatCount = .infinity
        spin.isRemovedOnCompletion = false
        spin.preferredFrameRateRange = CAFrameRateRange(minimum: 15, maximum: 30, preferred: 30)
        colours.add(spin, forKey: "spin")
    }

    func shape(_ size: Double, _ room: Double) {
        guard thick != size || inset != room else { return }
        thick = size
        inset = room
        drawn = .zero
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > 0, bounds.size != drawn else { return }
        drawn = bounds.size
        let side = hypot(bounds.width, bounds.height)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        colours.bounds = CGRect(x: 0, y: 0, width: side, height: side)
        colours.position = CGPoint(x: bounds.midX, y: bounds.midY)
        ring.frame = bounds
        ring.contentsScale = UIScreen.main.scale
        ring.contents = ringImage().cgImage
        CATransaction.commit()
    }

    private func ringImage() -> UIImage {
        UIGraphicsImageRenderer(bounds: bounds).image { context in
            let away = inset + thick / 2
            let radius = max(Self.screenRadius - away, 10)
            let path = UIBezierPath(roundedRect: bounds.insetBy(dx: away, dy: away), cornerRadius: radius)
            UIColor.white.setStroke()
            context.cgContext.setShadow(offset: .zero, blur: 16 * UIScreen.main.scale, color: UIColor.white.cgColor)
            path.lineWidth = thick
            path.stroke()
            path.stroke()
            context.cgContext.setShadow(offset: .zero, blur: 0, color: nil)
            path.stroke()
        }
    }
}
