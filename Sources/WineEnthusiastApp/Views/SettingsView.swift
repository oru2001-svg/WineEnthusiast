import SwiftUI

struct SettingsView: View {
    @AppStorage("preferredServingTemperature") private var preferredServingTemperature: Double = 60
    @AppStorage("showReadyToDrinkBadge") private var showReadyToDrinkBadge = true
    @AppStorage("notificationsEnabled") private var notificationsEnabled = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Preferences") {
                    Toggle("Highlight wines ready to drink", isOn: $showReadyToDrinkBadge)
                    Stepper(value: $preferredServingTemperature, in: 40...70, step: 1) {
                        Text("Preferred serving temperature: \(Int(preferredServingTemperature))°F")
                    }
                }

                Section("Notifications") {
                    Toggle("Remind me before wines reach their peak", isOn: $notificationsEnabled)
                    if notificationsEnabled {
                        Text("Notifications are simulated in this sample app. Integrate with UserNotifications to make them live.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Data Management") {
                    Button {
                        // placeholder for future import/export actions
                    } label: {
                        Label("Export cellar data", systemImage: "square.and.arrow.up")
                    }
                    .disabled(true)
                    Button {
                    } label: {
                        Label("Import cellar data", systemImage: "square.and.arrow.down")
                    }
                    .disabled(true)
                    Text("Hook these actions up to CloudKit or your storage provider of choice to sync your collection across devices.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("About") {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("WineEnthusiast")
                            .font(.headline)
                        Text("A personal take on CellarTracker built with SwiftUI.")
                        Text("Version 0.1")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView()
}
