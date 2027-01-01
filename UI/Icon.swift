import SwiftUI

struct Icon: View {
    let name: String
    let size: CGFloat

    init(_ name: String, _ size: CGFloat = 22) {
        self.name = name
        self.size = size
    }

    var body: some View {
        Image(name)
            .resizable()
            .frame(width: size, height: size)
    }
}
