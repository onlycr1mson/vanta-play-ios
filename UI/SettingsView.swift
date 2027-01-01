import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var web: WebModel
    @Environment(\.dismiss) private var dismiss
    @AppStorage("glowOn") private var glowOn = true
    @AppStorage("glowStrength") private var glowStrength = 0.9
    @State private var confirmClear = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Rainbow border") {
                    Toggle("Show border", isOn: $glowOn).tint(.red)
                    if glowOn {
                        HStack {
                            Text("Brightness")
                            Slider(value: $glowStrength, in: 0.3...1)
                        }
                    }
                }
                Section {
                    Button("Reload page") {
                        web.reload()
                        dismiss()
                    }
                    Button("Sign out and clear data", role: .destructive) { confirmClear = true }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .alert("Sign out and clear data?", isPresented: $confirmClear) {
                Button("Clear", role: .destructive) {
                    web.clearData()
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            }
        }
        .presentationDetents([.medium, .large])
    }
}
