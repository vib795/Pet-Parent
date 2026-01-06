import SwiftUI

struct SettingsView: View {
    @AppStorage("alertRadius") private var alertRadius: Double = 5.0
    @AppStorage("useMetricUnits") private var useMetricUnits = false
    @AppStorage("autoCheckRecalls") private var autoCheckRecalls = true

    var body: some View {
        Form {
            Section("Alert Settings") {
                VStack(alignment: .leading) {
                    Text("Default Alert Radius")
                        .font(Theme.Typography.callout)

                    HStack {
                        Text("\(Int(alertRadius)) miles")
                        Spacer()
                    }

                    Slider(value: $alertRadius, in: 1...50, step: 1)
                }
            }

            Section("Units") {
                Toggle("Use Metric Units", isOn: $useMetricUnits)
            }

            Section("Safety") {
                Toggle("Auto-check Recalls Daily", isOn: $autoCheckRecalls)
            }
        }
        .navigationTitle("App Settings")
    }
}

struct NotificationSettingsView: View {
    @AppStorage("lostPetAlerts") private var lostPetAlerts = true
    @AppStorage("reminderAlerts") private var reminderAlerts = true
    @AppStorage("recallAlerts") private var recallAlerts = true
    @AppStorage("sightingAlerts") private var sightingAlerts = true

    var body: some View {
        Form {
            Section {
                Text("Manage which notifications you receive from PetParent")
                    .font(Theme.Typography.caption)
                    .foregroundColor(.secondary)
            }

            Section("Alerts") {
                Toggle("Lost Pet Alerts", isOn: $lostPetAlerts)
                Toggle("Reminder Alerts", isOn: $reminderAlerts)
                Toggle("Recall Alerts", isOn: $recallAlerts)
                Toggle("Sighting Alerts", isOn: $sightingAlerts)
            }

            Section {
                Text("You can also manage notifications in your device Settings app")
                    .font(Theme.Typography.caption)
                    .foregroundColor(.secondary)

                Button("Open Settings App") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
            }
        }
        .navigationTitle("Notifications")
    }
}

struct PrivacySettingsView: View {
    @AppStorage("shareLocation") private var shareLocation = true
    @AppStorage("showContactInfo") private var showContactInfo = true
    @AppStorage("analytics") private var analytics = false

    var body: some View {
        Form {
            Section("Privacy") {
                Toggle("Share Location for Alerts", isOn: $shareLocation)

                Toggle("Show Contact Info on Posts", isOn: $showContactInfo)

                Toggle("Privacy-Friendly Analytics", isOn: $analytics)

                Text("We never sell your data or use it for advertising")
                    .font(Theme.Typography.caption)
                    .foregroundColor(.secondary)
            }

            Section("Data Management") {
                Button("Export My Data") {
                    // Export user data
                }

                Button("Delete All Data", role: .destructive) {
                    // Delete all local data
                }
            }

            Section {
                Link("Privacy Policy", destination: URL(string: "https://petparent.app/privacy")!)
                Link("Data Processing Agreement", destination: URL(string: "https://petparent.app/dpa")!)
            }
        }
        .navigationTitle("Privacy & Data")
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
