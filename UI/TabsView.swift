import SwiftUI

struct TabsView: View {
    @EnvironmentObject private var pages: Pages
    @EnvironmentObject private var options: Options
    @Environment(\.dismiss) private var dismiss

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView {
            SheetTitle("Tabs") {
                GlassButton(icon: "plus", label: "New tab") {
                    pages.add()
                    dismiss()
                }
            }
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(pages.roots.filter { options.spots.contains($0.spot!) }) { page in
                    TabCard(page: page, on: page === pages.current, close: nil) { open(page) }
                }
                ForEach(pages.extras) { page in
                    TabCard(page: page, on: page === pages.current, close: { pages.close(page) }) { open(page) }
                }
            }
            Text("Hold a video on any page to open it in a new tab.")
                .font(.footnote)
                .foregroundStyle(Color.soft)
                .padding(.top, 10)
        }
        .padding(.horizontal, 16)
        .scrollIndicators(.hidden)
        .presentationDetents([.medium, .large])
        .presentationCornerRadius(40)
        .presentationBackground(Color.page)
    }

    private func open(_ page: PageModel) {
        pages.show(page)
        dismiss()
    }
}

struct TabCard: View {
    @ObservedObject var page: PageModel
    let on: Bool
    let close: (() -> Void)?
    let open: () -> Void
    @EnvironmentObject private var options: Options

    var body: some View {
        Button(action: open) {
            VStack(alignment: .leading, spacing: 8) {
                picture
                    .frame(maxWidth: .infinity)
                    .aspectRatio(16 / 9, contentMode: .fit)
                    .background(Color.card2)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                Text(page.name)
                    .font(.system(size: 13, weight: .medium))
                    .lineLimit(1)
                    .padding(.horizontal, 4)
            }
            .padding(8)
            .background(Color.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(options.accentColor, lineWidth: on ? 2 : 0)
            }
        }
        .buttonStyle(.plain)
        .overlay(alignment: .topTrailing) {
            if let close {
                Button(action: close) {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .bold))
                        .frame(width: 28, height: 28)
                        .background(.black.opacity(0.7), in: Circle())
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close tab")
            }
        }
    }

    @ViewBuilder
    private var picture: some View {
        if let id = page.videoID {
            AsyncImage(url: URL(string: "https://i.ytimg.com/vi/\(id)/mqdefault.jpg")) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                Color.card2
            }
        } else {
            Image(systemName: page.spot?.icon ?? "play.rectangle.fill")
                .font(.system(size: 24))
                .foregroundStyle(Color.soft)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

struct SheetTitle<Trailing: View>: View {
    let text: String
    let trailing: Trailing

    init(_ text: String, @ViewBuilder trailing: () -> Trailing) {
        self.text = text
        self.trailing = trailing()
    }

    var body: some View {
        HStack {
            Text(text).font(.system(size: 28, weight: .bold))
            Spacer()
            trailing
        }
        .padding(.top, 24)
        .padding(.bottom, 8)
    }
}
