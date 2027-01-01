import SwiftUI

struct SearchView: View {
    @EnvironmentObject private var pages: Pages
    @EnvironmentObject private var library: Library
    @EnvironmentObject private var options: Options
    @Binding var shown: Bool
    @State private var text = ""
    @State private var kind = ""
    @State private var ideas: [String] = []
    @FocusState private var typing: Bool

    private let kinds = [
        ("Video", "EgIQAQ=="), ("Short", "EgIQCQ=="), ("Live", "EgJAAQ=="), ("Playlist", "EgIQAw=="), ("Channel", "EgIQAg==")
    ]

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                HStack(spacing: 10) {
                    Icon("search", 18).foregroundStyle(.white.opacity(0.6))
                    TextField("Search or paste a link", text: $text)
                        .focused($typing)
                        .submitLabel(.search)
                        .autocorrectionDisabled()
                        .onSubmit { go(text) }
                    if !text.isEmpty {
                        Button { text = "" } label: { Icon("close", 14).frame(width: 30, height: 44) }
                            .buttonStyle(.press)
                            .accessibilityLabel("Clear")
                    }
                }
                .padding(.leading, 16)
                .padding(.trailing, 8)
                .frame(height: 44)
                .glass(Capsule())
                GlassButton(icon: "close", label: "Close search", size: 44) { shown = false }
            }
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(kinds, id: \.0) { name, code in
                        Button(name) { kind = kind == code ? "" : code }
                            .buttonStyle(.press)
                            .font(.system(size: 14, weight: .medium))
                            .padding(.horizontal, 14)
                            .frame(height: 36)
                            .background { if kind == code { Capsule().fill(options.accentColor) } }
                            .glass(Capsule())
                            .accessibilityAddTraits(kind == code ? .isSelected : [])
                    }
                }
            }
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(text.isEmpty ? library.searches : ideas, id: \.self) { idea in
                        row(idea)
                    }
                }
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .padding(.horizontal, 18)
        .background {
            Rectangle().fill(.ultraThinMaterial).overlay(Color.black.opacity(0.55)).ignoresSafeArea()
        }
        .onAppear {
            text = pages.current.searchText ?? ""
            typing = true
        }
        .task(id: text) { await suggest() }
    }

    private func row(_ idea: String) -> some View {
        HStack(spacing: 14) {
            Button { go(idea) } label: {
                HStack(spacing: 14) {
                    Icon(text.isEmpty ? "clock" : "search", 18).foregroundStyle(Color.soft)
                    Text(idea).font(.system(size: 16)).lineLimit(1)
                    Spacer(minLength: 0)
                }
                .frame(height: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.press)
            if text.isEmpty {
                Button { library.searches.removeAll { $0 == idea } } label: {
                    Icon("close", 13).foregroundStyle(Color.soft).frame(width: 44, height: 48)
                }
                .buttonStyle(.press)
                .accessibilityLabel("Remove \(idea)")
            }
        }
    }

    private func go(_ raw: String) {
        let query = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return }
        shown = false
        if let link = URL(string: query), link.scheme != nil, PageModel.staysInside(link) { return pages.browse(link) }
        library.searched(query)
        pages.browse(Links.search(query, kind: kind))
    }

    private func suggest() async {
        guard !text.isEmpty else {
            ideas = []
            return
        }
        try? await Task.sleep(for: .milliseconds(150))
        var parts = URLComponents(string: "https://suggestqueries.google.com/complete/search")!
        parts.queryItems = [("client", "firefox"), ("ds", "yt"), ("oe", "utf8"), ("q", text)].map { URLQueryItem(name: $0.0, value: $0.1) }
        guard !Task.isCancelled, let (data, _) = try? await URLSession.shared.data(from: parts.url!), !Task.isCancelled,
              let list = try? JSONSerialization.jsonObject(with: data) as? [Any], list.count > 1 else { return }
        ideas = Array((list[1] as? [String] ?? []).prefix(10))
    }
}
