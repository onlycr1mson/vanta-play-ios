import SwiftUI

struct TopBar: View {
    @EnvironmentObject private var pages: Pages
    @Binding var searching: Bool

    var body: some View {
        VStack(spacing: 8) {
            GlassGroup {
                HStack(spacing: 8) {
                    if pages.current.canGoBack && !pages.current.atRoot {
                        GlassButton(icon: "back", label: "Back", size: 44) { pages.current.view?.goBack() }
                    } else {
                        Button { pages.select(.home) } label: {
                            Image("logo")
                                .resizable()
                                .frame(width: 26, height: 26)
                                .frame(width: 44, height: 44)
                        }
                        .buttonStyle(.plain)
                        .glass(Circle())
                        .accessibilityLabel("Home")
                    }
                    Button { searching = true } label: {
                        HStack(spacing: 10) {
                            Icon("search", 18)
                            Text(pages.current.searchText ?? "Search")
                                .font(.system(size: 16))
                                .lineLimit(1)
                            Spacer(minLength: 0)
                        }
                        .foregroundStyle(.white.opacity(pages.current.searchText == nil ? 0.6 : 1))
                        .padding(.horizontal, 16)
                        .frame(height: 44)
                        .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .glass(Capsule())
                    .accessibilityLabel("Search")
                }
            }
            .padding(.horizontal, 18)
            if pages.current.onHome { TopicsRow() }
        }
    }
}
