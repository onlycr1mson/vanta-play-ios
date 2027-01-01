import SwiftUI

struct GlassBar: View {
    @EnvironmentObject private var web: WebModel
    @Binding var showSettings: Bool
    @Namespace private var pill

    var body: some View {
        GlassGroup {
            HStack(spacing: 8) {
                HStack(spacing: 0) {
                    ForEach(PlayTab.allCases) { tab in
                        tabButton(tab)
                    }
                }
                .padding(4)
                .glass(Capsule())

                if web.isWatching {
                    roundButton("pip.enter", "Mini player") { web.miniPlayer() }
                }
                roundButton("gearshape.fill", "Settings") { showSettings = true }
            }
        }
        .frame(maxWidth: 480)
        .padding(.horizontal, 16)
        .animation(.snappy, value: web.tab)
        .animation(.snappy, value: web.isWatching)
    }

    private func tabButton(_ tab: PlayTab) -> some View {
        Button {
            web.open(tab)
        } label: {
            VStack(spacing: 2) {
                Image(systemName: tab.icon).font(.system(size: 17, weight: .semibold))
                Text(tab.title).font(.system(size: 10, weight: .medium))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background {
                if web.tab == tab {
                    Capsule()
                        .fill(.white.opacity(0.16))
                        .matchedGeometryEffect(id: "pill", in: pill)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func roundButton(_ icon: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold))
                .frame(width: 48, height: 48)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .glass(Circle())
        .accessibilityLabel(label)
    }
}
