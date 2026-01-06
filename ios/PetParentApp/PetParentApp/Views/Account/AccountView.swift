import SwiftUI
import SwiftData

struct AccountView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @EnvironmentObject var notificationManager: NotificationManager

    @Query(sort: \Pet.name) private var pets: [Pet]

    @State private var showingSubscriptionSettings = false
    @State private var showingSettings = false
    @State private var showingAbout = false

    var body: some View {
        NavigationStack {
            List {
                // Subscription Section
                Section {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                if subscriptionManager.subscriptionStatus == .familyPlan {
                                    Image(systemName: "crown.fill")
                                        .foregroundColor(.yellow)
                                }
                                Text(subscriptionManager.subscriptionStatus.displayName)
                                    .font(Theme.Typography.headline)
                            }

                            Text(subscriptionManager.subscriptionStatus == .familyPlan ?
                                 "All premium features unlocked" :
                                 "Limited features")
                                .font(Theme.Typography.caption)
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        if subscriptionManager.subscriptionStatus == .free {
                            Button("Upgrade") {
                                showingSubscriptionSettings = true
                            }
                            .buttonStyle(.bordered)
                            .tint(Theme.Colors.primary)
                        }
                    }
                }

                // My Pets Section
                Section("My Pets") {
                    ForEach(pets) { pet in
                        NavigationLink {
                            PetDetailView(pet: pet)
                        } label: {
                            HStack {
                                if let photoData = pet.photoData,
                                   let uiImage = UIImage(data: photoData) {
                                    Image(uiImage: uiImage)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 50, height: 50)
                                        .clipShape(Circle())
                                } else {
                                    Image(systemName: "pawprint.circle.fill")
                                        .font(.system(size: 50))
                                        .foregroundColor(Theme.Colors.primary)
                                }

                                VStack(alignment: .leading) {
                                    Text(pet.name)
                                        .font(Theme.Typography.headline)

                                    Text("\(pet.species.icon) \(pet.species.rawValue)")
                                        .font(Theme.Typography.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }

                    NavigationLink {
                        AddPetView()
                    } label: {
                        Label("Add Pet", systemImage: "plus.circle.fill")
                    }
                }

                // Settings Section
                Section("Settings") {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Label("App Settings", systemImage: "gear")
                    }

                    NavigationLink {
                        NotificationSettingsView()
                    } label: {
                        Label("Notifications", systemImage: "bell")
                    }

                    NavigationLink {
                        PrivacySettingsView()
                    } label: {
                        Label("Privacy & Data", systemImage: "lock.shield")
                    }
                }

                // Support Section
                Section("Support") {
                    NavigationLink {
                        VetReferralView()
                    } label: {
                        Label("Find a Vet", systemImage: "cross.case")
                    }

                    Link(destination: URL(string: "https://petparent.app/help")!) {
                        Label("Help & FAQ", systemImage: "questionmark.circle")
                    }

                    Link(destination: URL(string: "https://petparent.app/contact")!) {
                        Label("Contact Support", systemImage: "envelope")
                    }
                }

                // About Section
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }

                    Link(destination: URL(string: "https://petparent.app/privacy")!) {
                        Label("Privacy Policy", systemImage: "hand.raised")
                    }

                    Link(destination: URL(string: "https://petparent.app/terms")!) {
                        Label("Terms of Service", systemImage: "doc.text")
                    }
                }

                // Danger Zone
                Section {
                    Button(role: .destructive) {
                        // Export data
                    } label: {
                        Label("Export My Data", systemImage: "square.and.arrow.up")
                    }

                    Button(role: .destructive) {
                        // Delete account
                    } label: {
                        Label("Delete Account", systemImage: "trash")
                    }
                }
            }
            .navigationTitle("Account")
            .sheet(isPresented: $showingSubscriptionSettings) {
                PaywallView()
            }
        }
    }
}

struct PetDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let pet: Pet

    @State private var showingEditPet = false
    @State private var showingDeleteConfirmation = false

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                // Pet Photo
                if let photoData = pet.photoData,
                   let uiImage = UIImage(data: photoData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 200, height: 200)
                        .clipShape(Circle())
                } else {
                    Image(systemName: "pawprint.circle.fill")
                        .font(.system(size: 200))
                        .foregroundColor(Theme.Colors.primary)
                }

                // Pet Info
                VStack(spacing: Theme.Spacing.md) {
                    Text(pet.name)
                        .font(Theme.Typography.largeTitle)
                        .fontWeight(.bold)

                    HStack {
                        Text(pet.species.icon)
                        Text(pet.species.rawValue)
                    }
                    .font(Theme.Typography.title3)
                    .foregroundColor(.secondary)

                    if let age = pet.age {
                        Text(age)
                            .font(Theme.Typography.body)
                            .foregroundColor(.secondary)
                    }
                }

                // Details
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    if let breed = pet.breed {
                        DetailRow(label: "Breed", value: breed)
                    }

                    if let color = pet.color {
                        DetailRow(label: "Color", value: color)
                    }

                    if let weight = pet.weight {
                        DetailRow(label: "Weight", value: "\(Int(weight)) lbs")
                    }

                    if let microchip = pet.microchipNumber {
                        DetailRow(label: "Microchip", value: microchip)
                    }

                    if let notes = pet.notes {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Notes")
                                .font(Theme.Typography.callout)
                                .fontWeight(.medium)
                                .foregroundColor(.secondary)

                            Text(notes)
                                .font(Theme.Typography.body)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .cardStyle()

                // Actions
                VStack(spacing: Theme.Spacing.md) {
                    Button {
                        showingEditPet = true
                    } label: {
                        Text("Edit Pet")
                    }
                    .primaryButtonStyle()

                    Button(role: .destructive) {
                        showingDeleteConfirmation = true
                    } label: {
                        Text("Delete Pet")
                    }
                    .secondaryButtonStyle()
                }
                .padding(.horizontal)
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .alert("Delete Pet", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                deletePet()
            }
        } message: {
            Text("Are you sure you want to delete \(pet.name)? This action cannot be undone.")
        }
    }

    private func deletePet() {
        modelContext.delete(pet)
        dismiss()
    }
}

#Preview {
    AccountView()
        .environmentObject(SubscriptionManager())
        .environmentObject(NotificationManager())
        .modelContainer(for: [Pet.self])
}
