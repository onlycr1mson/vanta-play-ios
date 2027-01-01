import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var options: Options
    @EnvironmentObject private var library: Library
    @EnvironmentObject private var pages: Pages
    @Environment(\.dismiss) private var dismiss
    @StateObject private var updates = Updates()
    @State private var confirmClear = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                HStack {
                    Text("Settings").font(.system(size: 28, weight: .bold))
                    Spacer()
                    GlassButton(icon: "close", label: "Close", size: 40) { dismiss() }
                }
                .padding(.top, 24)
                look
                home
                playback
                mini
                app
                youtube
            }
            .padding(.bottom, 30)
        }
        .padding(.horizontal, 18)
        .scrollIndicators(.hidden)
        .presentationDetents([.medium, .large])
        .glassSheet()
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
        SetGroup("Look", "look") {
            SetDots(title: "Accent colour", note: "The selected tab and topics", pick: $options.accent)
            SetPick(title: "Border", note: "The light around the screen. Hidden in fullscreen", choices: [
                ("rainbow", "Rainbow"), ("red", "Red"), ("purple", "Purple"), ("green", "Green"), ("white", "White"), ("off", "Off")
            ], pick: $options.border)
            if options.border != "off" {
                SetSlide(title: "Border size", value: $options.borderSize, range: 2...14)
                SetSlide(title: "Distance from the edge", note: "Turn it up if a screen protector covers the border", value: $options.borderIn, range: 0...16)
                SetSlide(title: "Border brightness", value: $options.borderLight, range: 0.3...1)
            }
        }
    }

    private var home: some View {
        SetGroup("Home and tabs", "home-on") {
            SetPick(title: "Open on", note: "The first page when the app starts", choices: [
                ("home", "Home"), ("shorts", "Shorts"), ("subs", "Subs"), ("you", "You")
            ], pick: $options.start)
            SetSwitch(title: "Focus mode", note: "Hides recommendations on Home and under videos", on: $options.focus)
            SetSwitch(title: "Hide Shorts", note: "Removes the Shorts tab and Shorts in lists", on: $options.noShorts)
            SetSwitch(title: "Bring my tabs back", note: "Reopens your extra tabs when the app starts", on: $options.keepTabs)
            if !library.hiddenChips.isEmpty {
                SetAction(title: "Hidden topics", note: library.hiddenChips.joined(separator: ", "), button: "Show all") { library.hiddenChips = [] }
            }
        }
    }

    private var playback: some View {
        SetGroup("Playback", "play") {
            SetSwitch(title: "Fullscreen when I turn my phone", note: "Works while a video is open", on: $options.rotateFull)
            SetPick(title: "Video quality", note: "Or the closest one the video has", choices: [
                ("auto", "Auto"), ("hd2160", "4K"), ("hd1440", "1440p"), ("hd1080", "1080p"), ("hd720", "720p"), ("large", "480p"), ("medium", "360p")
            ], pick: $options.quality)
            SetPick(title: "Speed", note: "Every video starts at this speed", choices: Options.speeds, pick: $options.speed)
            SetPick(title: "Sound", note: "Night evens out loud and quiet parts", choices: Options.sounds, pick: $options.sound)
            SetPick(title: "Volume boost", note: "For quiet videos. Be careful with headphones", choices: Options.boosts, pick: $options.boost)
            SetSwitch(title: "Play the next video", note: "When a video ends", on: $options.autoplay)
            SetSwitch(title: "Never ask to continue", note: "Answers \"Continue watching?\" for you", on: $options.keepGoing)
            SetSwitch(title: "Dislike counts", note: "From Return YouTube Dislike. Partly an estimate", on: $options.dislikes)
        }
    }

    private var mini: some View {
        SetGroup("Mini player", "mini") {
            SetPick(title: "Size", note: "Drag it to any corner", choices: [
                ("small", "Small"), ("medium", "Medium"), ("large", "Large")
            ], pick: $options.miniSize)
            SetSwitch(title: "Open when I leave the app", note: "While a video is playing", on: $options.leaveMini)
        }
    }

    private var app: some View {
        SetGroup("App", "phone") {
            SetAction(
                title: "Vanta Play \(updates.version)",
                note: updates.text.isEmpty ? "Build \(updates.build)" : updates.text,
                button: updates.ready ? "Get it" : "Check"
            ) {
                if updates.ready { UIApplication.shared.open(Updates.page) } else { Task { await updates.check() } }
            }
            .disabled(updates.busy)
        }
    }

    private var youtube: some View {
        SetGroup("YouTube", "account") {
            link("Account", "Your channel, membership and sign-in", "/account")
            link("Notifications", "What YouTube tells you about", "/account_notifications")
            link("Privacy", "Who sees your playlists and subscriptions", "/account_privacy")
            link("History", "Everything you've watched", "/feed/history")
            SetAction(title: "Sign out", note: "Also clears saved data", button: "Sign out") { confirmClear = true }
        }
    }

    private func link(_ title: String, _ note: String, _ path: String) -> some View {
        SetAction(title: title, note: note, button: "Open") {
            dismiss()
            pages.browse(URL(string: "https://m.youtube.com" + path)!)
        }
    }
}
