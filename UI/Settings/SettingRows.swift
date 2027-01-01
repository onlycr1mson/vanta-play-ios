import SwiftUI

struct SetGroup<Content: View>: View {
    let title: String
    let icon: String
    let content: Content

    init(_ title: String, _ icon: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label {
                Text(title)
            } icon: {
                Icon(icon, 18)
            }
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.soft)
                .padding(.leading, 6)
            VStack(alignment: .leading, spacing: 20) { content }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.card, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        }
    }
}

struct SetText: View {
    let title: String
    var note = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.system(size: 16, weight: .medium))
            if !note.isEmpty {
                Text(note).font(.system(size: 13)).foregroundStyle(Color.soft)
            }
        }
    }
}

struct SetSwitch: View {
    let title: String
    let note: String
    @Binding var on: Bool
    @EnvironmentObject private var options: Options

    var body: some View {
        Toggle(isOn: $on) { SetText(title: title, note: note) }
            .tint(options.accentColor)
    }
}

struct SetPick: View {
    let title: String
    let note: String
    let choices: [(String, String)]
    @Binding var pick: String
    @EnvironmentObject private var options: Options

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SetText(title: title, note: note)
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(choices, id: \.0) { key, name in
                        Button(name) { pick = key }
                            .buttonStyle(.plain)
                            .font(.system(size: 14, weight: .medium))
                            .padding(.horizontal, 14)
                            .frame(height: 38)
                            .background(pick == key ? options.accentColor : Color.card2, in: Capsule())
                            .accessibilityAddTraits(pick == key ? .isSelected : [])
                    }
                }
                .padding(.horizontal, 16)
            }
            .scrollIndicators(.hidden)
            .padding(.horizontal, -16)
            .animation(.snappy(duration: 0.2), value: pick)
        }
    }
}

struct SetDots: View {
    let title: String
    let note: String
    @Binding var pick: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SetText(title: title, note: note)
            HStack(spacing: 6) {
                ForEach(Options.accents, id: \.0) { key, color in
                    Button { pick = key } label: {
                        Circle()
                            .fill(color)
                            .frame(width: 32, height: 32)
                            .overlay(Circle().stroke(.white, lineWidth: pick == key ? 2.5 : 0))
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(key)
                    .accessibilityAddTraits(pick == key ? .isSelected : [])
                }
            }
            .padding(.leading, -6)
        }
    }
}

struct SetSlide: View {
    let title: String
    @Binding var value: Double
    @EnvironmentObject private var options: Options

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SetText(title: title)
            Slider(value: $value, in: 0.3...1).tint(options.accentColor)
        }
    }
}

struct SetAction: View {
    let title: String
    let note: String
    let button: String
    let action: () -> Void

    var body: some View {
        HStack {
            SetText(title: title, note: note)
            Spacer()
            Button(button, action: action)
                .buttonStyle(.plain)
                .font(.system(size: 14, weight: .medium))
                .padding(.horizontal, 16)
                .frame(height: 38)
                .background(Color.card2, in: Capsule())
        }
    }
}
