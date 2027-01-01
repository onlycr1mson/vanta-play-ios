import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var options: Options
    @EnvironmentObject private var pages: Pages
    @Environment(\.dismiss) private var dismiss
    @StateObject private var updates = Updates()
    @State private var confirmClear = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                SheetTitle("Settings") {
                    GlassButton(icon: "xmark", label: "Close") { dismiss() }
                }
                look
                playback
                tabs
                app
            }
            .padding(.bottom, 30)
        }
        .padding(.horizontal, 16)
        .scrollIndicators(.hidden)
        .presentationCornerRadius(40)
        .presentationBackground(Color.page)
        .alert("Sign out and clear data?", isPresented: $confirmClear) {
            Button("Clear", role: .destructive) {
                pages.clearData()
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This also closes your extra tabs.")
        }
    }

    private var look: some View {
        SetGroup("Look", "paintpalette.fill") {
            SetDots(title: "Accent colour", note: "The selected tab and topic chips", pick: $options.accent)
            SetPick(title: "Border", note: "The light around the screen. Hidden in fullscreen", choices: [
                ("rainbow", "Rainbow"), ("red", "Red"), ("purple", "Purple"), ("green", "Green"), ("white", "White"), ("off", "Off")
            ], pick: $options.border)
            if options.border != "off" {
                SetSlide(title: "Border brightness", value: $options.borderLight)
            }
            SetSwitch(title: "Hide Shorts", note: "Removes the Shorts tab and Shorts in lists", on: $options.noShorts)
        }
    }

    private var playback: some View {
        SetGroup("Playback", "play.fill") {
            SetSwitch(title: "Fullscreen when I turn my phone", note: "Works while a video is open", on: $options.rotateFull)
            SetPick(title: "Video quality", note: "Or the closest one the video has", choices: [
                ("auto", "Auto"), ("hd2160", "4K"), ("hd1440", "1440p"), ("hd1080", "1080p"), ("hd720", "720p"), ("large", "480p"), ("medium", "360p")
            ], pick: $options.quality)
            SetPick(title: "Speed", note: "Every video starts at this speed", choices: [
                ("0.75", "0.75x"), ("1", "Normal"), ("1.25", "1.25x"), ("1.5", "1.5x"), ("1.75", "1.75x"), ("2", "2x")
            ], pick: $options.speed)
            SetSwitch(title: "Never ask to continue", note: "Answers \"Continue watching?\" for you", on: $options.keepGoing)
        }
    }

    private var tabs: some View {
        SetGroup("Tabs", "square.on.square") {
            SetSwitch(title: "Bring my tabs back", note: "Reopens your extra tabs when the app starts", on: $options.keepTabs)
        }
    }

    private var app: some View {
        SetGroup("App", "iphone") {
            SetPick(title: "Open on", note: "The first page when the app starts", choices: [
                ("home", "Home"), ("shorts", "Shorts"), ("subs", "Subs"), ("you", "You")
            ], pick: $options.start)
            SetAction(
                title: "Vanta Play \(updates.version)",
                note: updates.text.isEmpty ? "Build \(updates.build)" : updates.text,
                button: updates.ready ? "Get it" : "Check"
            ) {
                if updates.ready { UIApplication.shared.open(Updates.page) } else { Task { await updates.check() } }
            }
            .disabled(updates.busy)
            SetAction(title: "YouTube account", note: "Signs out and clears saved data", button: "Sign out") { confirmClear = true }
        }
    }
}
