import SwiftUI
import SwiftData

struct RemindersView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @EnvironmentObject var notificationManager: NotificationManager

    @Query(sort: \Reminder.dueDate) private var allReminders: [Reminder]
    @State private var showingAddReminder = false
    @State private var showingPaywall = false
    @State private var selectedFilter: ReminderFilter = .all

    enum ReminderFilter: String, CaseIterable {
        case all = "All"
        case upcoming = "Upcoming"
        case overdue = "Overdue"
        case completed = "Completed"
    }

    var filteredReminders: [Reminder] {
        switch selectedFilter {
        case .all:
            return allReminders
        case .upcoming:
            return allReminders.filter { !$0.isCompleted && !$0.isOverdue }
        case .overdue:
            return allReminders.filter { $0.isOverdue }
        case .completed:
            return allReminders.filter { $0.isCompleted }
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Filter Picker
                Picker("Filter", selection: $selectedFilter) {
                    ForEach(ReminderFilter.allCases, id: \.self) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                // Subscription limit warning
                if !subscriptionManager.hasUnlimitedReminders {
                    let activeCount = allReminders.filter { !$0.isCompleted }.count
                    if activeCount >= subscriptionManager.maxReminders {
                        limitWarningBanner
                    }
                }

                // Reminders List
                if filteredReminders.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(filteredReminders) { reminder in
                            ReminderRowView(reminder: reminder)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        deleteReminder(reminder)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                                .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                    if !reminder.isCompleted {
                                        Button {
                                            markComplete(reminder)
                                        } label: {
                                            Label("Complete", systemImage: "checkmark")
                                        }
                                        .tint(.green)
                                    }
                                }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Reminders")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        if canAddReminder() {
                            showingAddReminder = true
                        } else {
                            showingPaywall = true
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddReminder) {
                AddReminderView()
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer()

            Image(systemName: "calendar.badge.checkmark")
                .font(.system(size: 64))
                .foregroundColor(.secondary)

            Text("No \(selectedFilter.rawValue.lowercased()) reminders")
                .font(Theme.Typography.title2)
                .fontWeight(.semibold)

            Text("Create a reminder to keep track of vet appointments, medications, and more")
                .font(Theme.Typography.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.xl)

            Button {
                if canAddReminder() {
                    showingAddReminder = true
                } else {
                    showingPaywall = true
                }
            } label: {
                Text("Add Reminder")
            }
            .primaryButtonStyle()
            .padding(.horizontal, Theme.Spacing.xl)

            Spacer()
        }
    }

    private var limitWarningBanner: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.orange)

            VStack(alignment: .leading, spacing: 4) {
                Text("Reminder Limit Reached")
                    .font(Theme.Typography.callout)
                    .fontWeight(.semibold)

                Text("Upgrade to Family Plan for unlimited reminders")
                    .font(Theme.Typography.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Button("Upgrade") {
                showingPaywall = true
            }
            .font(Theme.Typography.caption)
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.xs)
            .background(Theme.Colors.primary)
            .foregroundColor(.white)
            .cornerRadius(Theme.CornerRadius.small)
        }
        .padding()
        .background(Color.orange.opacity(0.1))
    }

    private func canAddReminder() -> Bool {
        let activeCount = allReminders.filter { !$0.isCompleted }.count
        return subscriptionManager.canAddReminder(currentCount: activeCount)
    }

    private func markComplete(_ reminder: Reminder) {
        reminder.markComplete()
        try? modelContext.save()
    }

    private func deleteReminder(_ reminder: Reminder) {
        modelContext.delete(reminder)
        try? modelContext.save()
    }
}

struct ReminderRowView: View {
    let reminder: Reminder

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            // Icon
            Image(systemName: reminder.type.icon)
                .font(.title2)
                .foregroundColor(Color(reminder.type.color))
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(reminder.title)
                    .font(Theme.Typography.headline)
                    .strikethrough(reminder.isCompleted)

                if let pet = reminder.pet {
                    Text(pet.name)
                        .font(Theme.Typography.caption)
                        .foregroundColor(.secondary)
                }

                HStack(spacing: 8) {
                    Text(formatDate(reminder.dueDate))
                        .font(Theme.Typography.caption)
                        .foregroundColor(reminder.isOverdue && !reminder.isCompleted ? .red : .secondary)

                    if let recurrence = reminder.recurrence {
                        Text("• \(recurrence.description)")
                            .font(Theme.Typography.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Spacer()

            if reminder.isCompleted {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
            } else if reminder.isOverdue {
                Image(systemName: "exclamationmark.circle.fill")
                    .foregroundColor(.red)
            } else if reminder.isDueSoon {
                Image(systemName: "clock.fill")
                    .foregroundColor(.orange)
            }
        }
        .padding(.vertical, 8)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        if Calendar.current.isDateInToday(date) {
            return "Today"
        } else if Calendar.current.isDateInTomorrow(date) {
            return "Tomorrow"
        } else {
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
    }
}

#Preview {
    RemindersView()
        .environmentObject(SubscriptionManager())
        .environmentObject(NotificationManager())
        .modelContainer(for: [Reminder.self, Pet.self])
}
