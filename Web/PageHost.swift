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
