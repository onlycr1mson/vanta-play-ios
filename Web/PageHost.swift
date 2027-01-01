import SwiftUI
import WebKit

struct PageHost: UIViewRepresentable {
    let current: PageModel
    let awake: [PageModel]

    func makeUIView(context: Context) -> Holder { Holder() }

    func updateUIView(_ holder: Holder, context: Context) {
        for page in awake {
            guard let view = page.view, view.superview !== holder else { continue }
            view.isHidden = true
            holder.addSubview(view)
        }
        holder.setNeedsLayout()
        if let view = current.view { holder.show(view, place: current.spot.flatMap { Spot.allCases.firstIndex(of: $0) } ?? Spot.allCases.count) }
    }

    final class Holder: UIView {
        private weak var front: UIView?
        private var place = 0

        func show(_ next: UIView, place nextPlace: Int) {
            guard next !== front else { return }
            let old = front
            let side: CGFloat = nextPlace > place ? 1 : -1
            front = next
            place = nextPlace
            next.isHidden = false
            bringSubviewToFront(next)
            guard let old, !UIAccessibility.isReduceMotionEnabled else {
                subviews.forEach { $0.isHidden = $0 !== next }
                return
            }
            next.alpha = 0
            next.transform = CGAffineTransform(translationX: 44 * side, y: 0)
            UIView.animate(withDuration: 0.34, delay: 0, usingSpringWithDamping: 0.9, initialSpringVelocity: 0, options: [.allowUserInteraction, .beginFromCurrentState]) {
                next.alpha = 1
                next.transform = .identity
                old.alpha = 0
                old.transform = CGAffineTransform(translationX: -44 * side, y: 0)
            } completion: { _ in
                for view in self.subviews where view !== self.front {
                    view.isHidden = true
                    view.alpha = 1
                    view.transform = .identity
                }
            }
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            let middle = CGPoint(x: bounds.midX, y: bounds.midY)
            for view in subviews where view.bounds.size != bounds.size || view.center != middle {
                view.bounds.size = bounds.size
                view.center = middle
            }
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
