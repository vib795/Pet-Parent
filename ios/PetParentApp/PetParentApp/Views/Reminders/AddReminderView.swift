import SwiftUI
import SwiftData

struct AddReminderView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var notificationManager: NotificationManager

    @Query(sort: \Pet.name) private var pets: [Pet]

    @State private var title = ""
    @State private var type: Reminder.ReminderType = .vaccination
    @State private var dueDate = Date()
    @State private var notes = ""
    @State private var selectedPet: Pet?
    @State private var isRecurring = false
    @State private var recurrenceFrequency: Reminder.RecurrenceRule.Frequency = .monthly
    @State private var recurrenceInterval = 1

    var body: some View {
        NavigationStack {
            Form {
                Section("Reminder Details") {
                    TextField("Title", text: $title)

                    Picker("Type", selection: $type) {
                        ForEach(Reminder.ReminderType.allCases, id: \.self) { type in
                            HStack {
                                Image(systemName: type.icon)
                                Text(type.rawValue)
                            }
                            .tag(type)
                        }
                    }

                    DatePicker("Due Date", selection: $dueDate, in: Date()...)

                    if !pets.isEmpty {
                        Picker("Pet", selection: $selectedPet) {
                            Text("No Pet").tag(nil as Pet?)
                            ForEach(pets) { pet in
                                Text(pet.name).tag(pet as Pet?)
                            }
                        }
                    }
                }

                Section("Recurrence") {
                    Toggle("Recurring Reminder", isOn: $isRecurring)

                    if isRecurring {
                        Picker("Frequency", selection: $recurrenceFrequency) {
                            ForEach([
                                Reminder.RecurrenceRule.Frequency.daily,
                                .weekly,
                                .monthly,
                                .yearly
                            ], id: \.self) { frequency in
                                Text(frequency.rawValue).tag(frequency)
                            }
                        }

                        Stepper("Every \(recurrenceInterval) \(frequencyUnit)",
                               value: $recurrenceInterval,
                               in: 1...365)
                    }
                }

                Section("Notes") {
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                // Template Section
                Section {
                    Text("Quick Templates")
                        .font(Theme.Typography.headline)

                    Button {
                        applyTemplate(.vaccination)
                    } label: {
                        TemplateRow(icon: "syringe", title: "Annual Vaccination", description: "Recurring yearly")
                    }

                    Button {
                        applyTemplate(.fleaTick)
                    } label: {
                        TemplateRow(icon: "ant", title: "Monthly Flea & Tick", description: "Recurring monthly")
                    }

                    Button {
                        applyTemplate(.heartworm)
                    } label: {
                        TemplateRow(icon: "heart.text.square", title: "Monthly Heartworm", description: "Recurring monthly")
                    }
                }
            }
            .navigationTitle("Add Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveReminder()
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
    }

    private var frequencyUnit: String {
        switch recurrenceFrequency {
        case .daily: return recurrenceInterval == 1 ? "day" : "days"
        case .weekly: return recurrenceInterval == 1 ? "week" : "weeks"
        case .monthly: return recurrenceInterval == 1 ? "month" : "months"
        case .yearly: return recurrenceInterval == 1 ? "year" : "years"
        }
    }

    private func applyTemplate(_ templateType: Reminder.ReminderType) {
        type = templateType

        switch templateType {
        case .vaccination:
            title = "Annual Vaccination"
            isRecurring = true
            recurrenceFrequency = .yearly
            recurrenceInterval = 1
        case .fleaTick:
            title = "Flea & Tick Prevention"
            isRecurring = true
            recurrenceFrequency = .monthly
            recurrenceInterval = 1
        case .heartworm:
            title = "Heartworm Prevention"
            isRecurring = true
            recurrenceFrequency = .monthly
            recurrenceInterval = 1
        default:
            break
        }
    }

    private func saveReminder() {
        let recurrence = isRecurring ? Reminder.RecurrenceRule(
            frequency: recurrenceFrequency,
            interval: recurrenceInterval
        ) : nil

        let reminder = Reminder(
            title: title,
            notes: notes.isEmpty ? nil : notes,
            type: type,
            dueDate: dueDate,
            recurrence: recurrence,
            pet: selectedPet
        )

        modelContext.insert(reminder)

        // Schedule notification
        Task {
            do {
                try await notificationManager.scheduleReminderNotification(for: reminder)
            } catch {
                print("Failed to schedule notification: \(error)")
            }
        }

        dismiss()
    }
}

struct TemplateRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(Theme.Colors.primary)
                .frame(width: 30)

            VStack(alignment: .leading) {
                Text(title)
                    .font(Theme.Typography.body)
                    .foregroundColor(.primary)

                Text(description)
                    .font(Theme.Typography.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    AddReminderView()
        .environmentObject(NotificationManager())
        .modelContainer(for: [Reminder.self, Pet.self])
}
