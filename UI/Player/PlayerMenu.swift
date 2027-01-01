import SwiftUI

struct PlayerMenu: View {
    @EnvironmentObject private var player: Player
    @EnvironmentObject private var options: Options

    private var state: PlayState { player.state }

    var body: some View {
        Menu {
            Menu("Quality") {
                choices(state.levels, state.quality) { player.quality($0) }
            }
            Menu("Speed") {
                choices(Options.speeds.map { Choice(id: $0.0, name: $0.1) }, state.speed) { player.speed($0) }
            }
            if !state.captions.isEmpty {
                Menu("Captions") {
                    choices([Choice(id: "", name: "Off")] + state.captions, state.caption) { player.caption($0) }
                }
            }
            Menu("Sound") {
                Section("Sound") { choices(Options.sounds.map { Choice(id: $0.0, name: $0.1) }, options.sound) { options.sound = $0 } }
                Section("Volume boost") { choices(Options.boosts.map { Choice(id: $0.0, name: $0.1) }, options.boost) { options.boost = $0 } }
            }
            Menu("Loop a part") {
                Button("Start here") { player.loopStart() }
                Button("End here") { player.loopEnd() }
                if player.loopA != nil { Button("Stop looping", role: .destructive) { player.clearLoop() } }
            }
            Menu(sleepTitle) {
                Button("Off") { player.sleep(minutes: 0) }
                ForEach([10, 20, 30, 45, 60], id: \.self) { time in
                    Button("\(time) minutes") { player.sleep(minutes: time) }
                }
                Button("End of this video") { player.sleepAtEnd() }
            }
            Section {
                Button("Save this moment") { player.saveMoment() }
                Button("Copy link") { UIPasteboard.general.url = URL(string: "https://youtu.be/\(state.id)") }
                Button("Copy link at this time") {
                    UIPasteboard.general.url = URL(string: "https://youtu.be/\(state.id)?t=\(Int(player.clock.at))")
                }
            }
        } label: {
            Icon("settings", 19)
                .frame(width: 40, height: 40)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .glass(Circle())
        .accessibilityLabel("Video settings")
    }

    private var sleepTitle: String {
        if player.stopAtEnd { return "Sleep timer: end of video" }
        guard let at = player.sleepAt else { return "Sleep timer" }
        return "Sleep timer: \(at.formatted(date: .omitted, time: .shortened))"
    }

    private func choices(_ list: [Choice], _ now: String, pick: @escaping (String) -> Void) -> some View {
        Picker("", selection: Binding(get: { now }, set: { pick($0) })) {
            ForEach(list) { Text($0.name).tag($0.id) }
        }
        .pickerStyle(.inline)
        .labelsHidden()
    }
}
