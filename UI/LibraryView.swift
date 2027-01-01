import SwiftUI

struct LibraryView: View {
    @EnvironmentObject private var pages: Pages
    @EnvironmentObject private var library: Library
    @EnvironmentObject private var options: Options
    @Environment(\.dismiss) private var dismiss
    @State private var part = "Tabs"

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 8) {
                ForEach(["Tabs", "Queue", "Moments"], id: \.self) { name in
                    Button(name) { part = name }
                        .buttonStyle(.plain)
                        .font(.system(size: 15, weight: .semibold))
                        .padding(.horizontal, 16)
                        .frame(height: 40)
                        .background(part == name ? options.accentColor : .white.opacity(0.08), in: Capsule())
                        .accessibilityAddTraits(part == name ? .isSelected : [])
                }
                Spacer()
                if part == "Tabs" {
                    GlassButton(icon: "plus", label: "New tab", size: 40) {
                        pages.add()
                        dismiss()
                    }
                }
            }
            .padding(.top, 26)
            switch part {
            case "Queue": QueueList { dismiss() }
            case "Moments": MomentList { dismiss() }
            default: TabGrid { dismiss() }
            }
        }
        .padding(.horizontal, 18)
        .presentationDetents([.medium, .large])
        .glassSheet()
    }
}

struct TabGrid: View {
    @EnvironmentObject private var pages: Pages
    let done: () -> Void

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                TabCard(page: pages.roots[0], on: pages.roots[0] === pages.current, close: nil) { open(pages.roots[0]) }
                ForEach(pages.extras) { page in
                    TabCard(page: page, on: page === pages.current, close: { pages.close(page) }) { open(page) }
                }
            }
            Text("Hold a video to open it in a new tab or add it to the queue.")
                .font(.footnote)
                .foregroundStyle(Color.soft)
                .padding(.vertical, 10)
        }
        .scrollIndicators(.hidden)
    }

    private func open(_ page: PageModel) {
        pages.show(page)
        done()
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
                Color.card2
                    .aspectRatio(16 / 9, contentMode: .fit)
                    .overlay { picture }
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                Text(page.name)
                    .font(.system(size: 13, weight: .medium))
                    .lineLimit(1)
                    .padding(.horizontal, 4)
            }
            .padding(8)
            .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(options.accentColor, lineWidth: on ? 2 : 0)
            }
        }
        .buttonStyle(.plain)
        .overlay(alignment: .topTrailing) {
            if let close {
                Button(action: close) {
                    Icon("close", 13)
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
        if let id = Links.video(page.url) {
            Thumb(id: id)
        } else {
            Icon(page.spot == .home ? "home-on" : "play", 28).foregroundStyle(Color.soft)
        }
    }
}

struct Thumb: View {
    let id: String

    var body: some View {
        AsyncImage(url: Links.picture(id)) { $0.resizable().scaledToFill() } placeholder: { Color.card2 }
    }
}

struct QueueList: View {
    @EnvironmentObject private var library: Library
    @EnvironmentObject private var player: Player
    let done: () -> Void

    var body: some View {
        if library.queue.isEmpty {
            Empty(text: "Hold a video and pick Add to queue. The queue plays before YouTube's own next video.")
        } else {
            List {
                ForEach(library.queue) { clip in
                    Button {
                        if let place = library.queue.firstIndex(of: clip) { player.playQueue(place) }
                        done()
                    } label: {
                        ClipRow(id: clip.id, title: clip.title.isEmpty ? "Loading" : clip.title, note: clip.by)
                    }
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                }
                .onDelete { library.queue.remove(atOffsets: $0) }
                .onMove { library.queue.move(fromOffsets: $0, toOffset: $1) }
                Button("Clear the queue", role: .destructive) { library.queue = [] }
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }
}

struct MomentList: View {
    @EnvironmentObject private var library: Library
    @EnvironmentObject private var player: Player
    let done: () -> Void

    var body: some View {
        if library.moments.isEmpty {
            Empty(text: "Open a video's settings and pick Save this moment. It shows up here, and as a dot on the video's bar.")
        } else {
            List {
                ForEach($library.moments) { $moment in
                    VStack(alignment: .leading, spacing: 6) {
                        Button {
                            player.open(Links.watch(moment.video, at: moment.at))
                            done()
                        } label: {
                            ClipRow(id: moment.video, title: moment.title, note: Links.time(moment.at))
                        }
                        TextField("Add a note", text: $moment.note)
                            .font(.system(size: 14))
                            .foregroundStyle(Color.soft)
                    }
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                }
                .onDelete { library.moments.remove(atOffsets: $0) }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }
}

struct ClipRow: View {
    let id: String
    let title: String
    let note: String

    var body: some View {
        HStack(spacing: 12) {
            Color.card2
                .frame(width: 112, height: 63)
                .overlay { Thumb(id: id) }
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 14, weight: .medium)).lineLimit(2)
                Text(note).font(.system(size: 12)).foregroundStyle(Color.soft).lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
    }
}

struct Empty: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 15))
            .foregroundStyle(Color.soft)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 30)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
