import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var subscriptionManager: SubscriptionManager

    @Query(sort: \Pet.createdAt) private var pets: [Pet]
    @Query(filter: #Predicate<Reminder> { !$0.isCompleted && $0.dueDate <= Date().addingTimeInterval(7 * 24 * 3600) },
           sort: \Reminder.dueDate) private var upcomingReminders: [Reminder]

    @State private var showingAddPet = false
    @State private var showingPaywall = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    // Welcome Header
                    welcomeHeader

                    // Quick Actions
                    quickActionsSection

                    // Nearby Alerts
                    nearbyAlertsSection

                    // Upcoming Reminders
                    upcomingRemindersSection
                }
                .padding()
            }
            .navigationTitle("Home")
            .background(Color(UIColor.systemGroupedBackground))
            .sheet(isPresented: $showingAddPet) {
                AddPetView()
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
        }
    }

    private var welcomeHeader: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Welcome to PetParent")
                .font(Theme.Typography.largeTitle)
                .fontWeight(.bold)

            if pets.isEmpty {
                Text("Add your first pet to get started")
                    .font(Theme.Typography.body)
                    .foregroundColor(.secondary)
            } else {
                Text("You have \(pets.count) \(pets.count == 1 ? "pet" : "pets")")
                    .font(Theme.Typography.body)
                    .foregroundColor(.secondary)
            }

            // Subscription badge
            HStack {
                Image(systemName: subscriptionManager.subscriptionStatus == .familyPlan ? "crown.fill" : "person.fill")
                    .foregroundColor(subscriptionManager.subscriptionStatus == .familyPlan ? .yellow : .gray)
                Text(subscriptionManager.subscriptionStatus.displayName)
                    .font(Theme.Typography.caption)
                    .foregroundColor(.secondary)

                if subscriptionManager.subscriptionStatus == .free {
                    Button("Upgrade") {
                        showingPaywall = true
                    }
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.primary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .cardStyle()
    }

    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Quick Actions")
                .font(Theme.Typography.title2)
                .fontWeight(.semibold)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Theme.Spacing.md) {
                QuickActionCard(
                    icon: "exclamationmark.triangle.fill",
                    title: "Report Lost",
                    color: .red
                ) {
                    appState.selectedTab = .lostFound
                }

                QuickActionCard(
                    icon: "checkmark.circle.fill",
                    title: "Report Found",
                    color: .green
                ) {
                    appState.selectedTab = .lostFound
                }

                QuickActionCard(
                    icon: "bell.badge.fill",
                    title: "Add Reminder",
                    color: .blue
                ) {
                    appState.selectedTab = .reminders
                }

                QuickActionCard(
                    icon: "shield.checkered",
                    title: "Check Recalls",
                    color: .orange
                ) {
                    appState.selectedTab = .safety
                }
            }
        }
    }

    private var nearbyAlertsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                Text("Nearby Alerts")
                    .font(Theme.Typography.title2)
                    .fontWeight(.semibold)
                Spacer()
                NavigationLink("View All") {
                    // Navigate to lost/found tab
                }
                .font(Theme.Typography.callout)
            }

            // Placeholder for nearby alerts
            VStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "location.circle")
                    .font(.system(size: 48))
                    .foregroundColor(.secondary)
                Text("No alerts in your area")
                    .font(Theme.Typography.body)
                    .foregroundColor(.secondary)
                Text("We'll notify you when a lost pet is reported nearby")
                    .font(Theme.Typography.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.xl)
            .cardStyle()
        }
    }

    private var upcomingRemindersSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                Text("Upcoming Reminders")
                    .font(Theme.Typography.title2)
                    .fontWeight(.semibold)
                Spacer()
                NavigationLink("View All") {
                    // Navigate to reminders tab
                }
                .font(Theme.Typography.callout)
            }

            if upcomingReminders.isEmpty {
                VStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: "calendar.badge.checkmark")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    Text("No upcoming reminders")
                        .font(Theme.Typography.body)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.xl)
                .cardStyle()
            } else {
                ForEach(upcomingReminders.prefix(3)) { reminder in
                    ReminderRowView(reminder: reminder)
                }
            }
        }
    }
}

struct QuickActionCard: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 32))
                    .foregroundColor(color)

                Text(title)
                    .font(Theme.Typography.callout)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 100)
            .cardStyle()
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HomeView()
        .environmentObject(AppState())
        .environmentObject(SubscriptionManager())
        .environmentObject(NotificationManager())
        .modelContainer(for: [Pet.self, Reminder.self])
}
