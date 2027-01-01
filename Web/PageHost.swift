import SwiftUI
import WebKit

struct PageHost: UIViewRepresentable {
    let current: PageModel
    let awake: [PageModel]

    func makeUIView(context: Context) -> Holder { Holder() }

    func updateUIView(_ holder: Holder, context: Context) {
        for page in awake {
            guard let view = page.view else { continue }
            if view.superview !== holder { holder.addSubview(view) }
            view.isHidden = page !== current
        }
        holder.setNeedsLayout()
    }

    final class Holder: UIView {
        override func layoutSubviews() {
            super.layoutSubviews()
            for view in subviews where view.frame != bounds { view.frame = bounds }
        }
    }
}

struct PlayerHost: UIViewRepresentable {
    let page: PageModel
    let size: CGSize
    let radius: CGFloat

    func makeUIView(context: Context) -> Box { Box() }

    func updateUIView(_ box: Box, context: Context) {
        box.size = size
        box.layer.cornerRadius = radius
        box.subviews.forEach { if $0 !== page.view { $0.removeFromSuperview() } }
        if let view = page.view, view.superview !== box { box.addSubview(view) }
        box.setNeedsLayout()
    }

    final class Box: UIView {
        var size = CGSize.zero

        override init(frame: CGRect) {
            super.init(frame: frame)
            clipsToBounds = true
            backgroundColor = .black
            layer.cornerCurve = .continuous
        }

        required init?(coder: NSCoder) { nil }

        override func layoutSubviews() {
            super.layoutSubviews()
            guard let view = subviews.first, size.width > 0, bounds.width > 0 else { return }
            let scale = bounds.width / size.width
            let full = CGRect(origin: .zero, size: size)
            if view.bounds != full { view.bounds = full }
            view.transform = CGAffineTransform(scaleX: scale, y: scale)
            view.center = CGPoint(x: size.width * scale / 2, y: size.height * scale / 2)
        }
    }
}
