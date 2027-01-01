import SwiftUI

struct TopicsRow: View {
    @EnvironmentObject private var pages: Pages
    @EnvironmentObject private var library: Library
    @EnvironmentObject private var options: Options
    @State private var editing = false
    @State private var adding = false
    @State private var fresh = ""

    private var chips: [PageModel.Chip] {
        pages.current.chips.filter { !library.hiddenChips.contains($0.name) }
    }

    private var empty: Bool { pages.current.chips.isEmpty && library.topics.isEmpty }

    private var hidden: Int {
        pages.current.chips.filter { library.hiddenChips.contains($0.name) }.count
    }

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                if !empty { small(library.foldedChips ? "fold" : "back", library.foldedChips ? "Show topics" : "Hide topics") {
                    library.foldedChips.toggle()
                    editing = false
                } }
                if library.foldedChips && !empty {
                    Text("Topics").font(.system(size: 14)).foregroundStyle(Color.soft)
                } else {
                    row
                }
            }
            .padding(.horizontal, 18)
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
        .frame(height: 36)
        .animation(.snappy(duration: 0.25), value: editing)
        .animation(.snappy(duration: 0.25), value: library.foldedChips)
        .animation(.snappy(duration: 0.25), value: library.hiddenChips)
        .alert("Add a topic", isPresented: $adding) {
            TextField("New topic", text: $fresh)
            Button("Add") {
                let name = fresh.trimmingCharacters(in: .whitespaces)
                if !name.isEmpty, !library.topics.contains(name) { library.topics.append(String(name.prefix(40))) }
                fresh = ""
            }
            Button("Cancel", role: .cancel) { fresh = "" }
        }
    }

    @ViewBuilder
    private var row: some View {
        ForEach(chips) { chip in
            pill(chip.name, on: chip.on, remove: chip.name == "All" ? nil : { library.hiddenChips.append(chip.name) }) {
                pages.current.run("chip(\(quoted(chip.name)))")
            }
        }
        ForEach(library.topics, id: \.self) { topic in
            pill(topic, mine: true, remove: { library.topics.removeAll { $0 == topic } }) {
                pages.browse(Links.search(topic))
            }
        }
        small("plus", "Add a topic") { adding = true }
        if empty { Text("Add a topic").font(.system(size: 14)).foregroundStyle(Color.soft) }
        if !chips.isEmpty || !library.topics.isEmpty {
            Button(editing ? "Done" : "Edit") { editing.toggle() }
                .buttonStyle(.press)
                .font(.system(size: 14, weight: .medium))
                .padding(.horizontal, 14)
                .frame(height: 36)
                .glass(Capsule())
        }
        if hidden > 0 {
            Button("Show \(hidden) hidden") { library.hiddenChips = [] }
                .buttonStyle(.press)
                .font(.system(size: 13))
                .foregroundStyle(Color.soft)
                .padding(.horizontal, 6)
                .frame(height: 36)
        }
    }

    private func pill(_ name: String, on: Bool = false, mine: Bool = false, remove: (() -> Void)?, open: @escaping () -> Void) -> some View {
        Button {
            if editing, let remove { remove() } else { open() }
        } label: {
            HStack(spacing: 6) {
                Text(name).font(.system(size: 14, weight: .medium))
                if editing && remove != nil { Icon("close", 11) }
            }
            .padding(.horizontal, 14)
            .frame(height: 36)
            .background { if on || mine { Capsule().fill(options.accentColor.opacity(on ? 1 : 0.4)) } }
            .contentShape(Capsule())
        }
        .buttonStyle(.press)
        .glass(Capsule())
        .accessibilityLabel(editing && remove != nil ? "Remove \(name)" : name)
    }

    private func small(_ icon: String, _ label: String, action: @escaping () -> Void) -> some View {
        GlassButton(icon: icon, label: label, size: 36, action: action)
    }

    private func quoted(_ text: String) -> String {
        let data = try? JSONEncoder().encode(text)
        return data.flatMap { String(data: $0, encoding: .utf8) } ?? "\"\""
    }
}
