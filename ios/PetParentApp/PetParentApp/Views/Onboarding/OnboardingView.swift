import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var notificationManager: NotificationManager
    @State private var currentPage = 0
    @State private var showingAddPet = false

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentPage) {
                WelcomePage()
                    .tag(0)

                PermissionsPage(notificationManager: notificationManager)
                    .tag(1)

                AddFirstPetPage(showingAddPet: $showingAddPet)
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))

            // Navigation Buttons
            HStack {
                if currentPage > 0 {
                    Button("Back") {
                        withAnimation {
                            currentPage -= 1
                        }
                    }
                    .secondaryButtonStyle()
                }

                Spacer()

                if currentPage < 2 {
                    Button("Next") {
                        withAnimation {
                            currentPage += 1
                        }
                    }
                    .primaryButtonStyle()
                } else {
                    Button("Get Started") {
                        completeOnboarding()
                    }
                    .primaryButtonStyle()
                }
            }
            .padding()
        }
        .sheet(isPresented: $showingAddPet) {
            AddPetView(isOnboarding: true) {
                completeOnboarding()
            }
        }
    }

    private func completeOnboarding() {
        appState.hasCompletedOnboarding = true
    }
}

struct WelcomePage: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()

            Image(systemName: "pawprint.fill")
                .font(.system(size: 100))
                .foregroundColor(Theme.Colors.primary)

            Text("Welcome to PetParent")
                .font(Theme.Typography.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)

            Text("Your all-in-one companion for pet care, safety, and peace of mind")
                .font(Theme.Typography.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.xl)

            Spacer()

            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                FeatureRow(icon: "mappin.and.ellipse", text: "Lost & found pet alerts")
                FeatureRow(icon: "bell.fill", text: "Smart vet reminders")
                FeatureRow(icon: "shield.fill", text: "Food safety recall alerts")
                FeatureRow(icon: "heart.fill", text: "All your pets in one place")
            }
            .padding()

            Spacer()
        }
        .padding()
    }
}

struct PermissionsPage: View {
    @ObservedObject var notificationManager: NotificationManager
    @State private var locationPermissionGranted = false
    @State private var isRequestingNotifications = false

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()

            Image(systemName: "lock.shield.fill")
                .font(.system(size: 80))
                .foregroundColor(Theme.Colors.primary)

            Text("Permissions")
                .font(Theme.Typography.largeTitle)
                .fontWeight(.bold)

            Text("PetParent needs a few permissions to provide the best experience")
                .font(Theme.Typography.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Spacer()

            VStack(spacing: Theme.Spacing.lg) {
                PermissionCard(
                    icon: "bell.fill",
                    title: "Notifications",
                    description: "Get alerted about nearby lost pets and reminders",
                    isGranted: notificationManager.isAuthorized,
                    action: {
                        isRequestingNotifications = true
                        Task {
                            await notificationManager.requestAuthorization()
                            isRequestingNotifications = false
                        }
                    }
                )

                PermissionCard(
                    icon: "location.fill",
                    title: "Location",
                    description: "Find lost pets and receive local alerts",
                    isGranted: locationPermissionGranted,
                    action: {
                        // Request location permission
                        locationPermissionGranted = true
                    }
                )
            }

            Spacer()

            Text("Your privacy is important. We only use your data to improve your experience.")
                .font(Theme.Typography.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding()
        }
        .padding()
    }
}

struct AddFirstPetPage: View {
    @Binding var showingAddPet: Bool

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()

            Image(systemName: "plus.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(Theme.Colors.primary)

            Text("Add Your First Pet")
                .font(Theme.Typography.largeTitle)
                .fontWeight(.bold)

            Text("Let's get started by adding your first furry friend!")
                .font(Theme.Typography.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Spacer()

            Button {
                showingAddPet = true
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Add Pet")
                }
            }
            .primaryButtonStyle()
            .padding()

            Spacer()
        }
        .padding()
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(Theme.Colors.primary)
                .frame(width: 30)

            Text(text)
                .font(Theme.Typography.body)

            Spacer()
        }
    }
}

struct PermissionCard: View {
    let icon: String
    let title: String
    let description: String
    let isGranted: Bool
    let action: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(Theme.Colors.primary)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(Theme.Typography.headline)

                Text(description)
                    .font(Theme.Typography.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            if isGranted {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                    .font(.title2)
            } else {
                Button("Allow") {
                    action()
                }
                .font(Theme.Typography.callout)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.Colors.primary)
                .foregroundColor(.white)
                .cornerRadius(Theme.CornerRadius.small)
            }
        }
        .padding()
        .cardStyle()
    }
}

#Preview {
    OnboardingView()
        .environmentObject(AppState())
        .environmentObject(NotificationManager())
}
