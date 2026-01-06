import Foundation
import SwiftData

@Model
final class Reminder {
    var id: UUID
    var title: String
    var notes: String?
    var type: ReminderType
    var dueDate: Date
    var isCompleted: Bool
    var completedAt: Date?
    var recurrence: RecurrenceRule?
    var notificationIdentifier: String?
    var createdAt: Date
    var updatedAt: Date

    var pet: Pet?

    enum ReminderType: String, Codable, CaseIterable {
        case vaccination = "Vaccination"
        case medication = "Medication"
        case vetVisit = "Vet Visit"
        case grooming = "Grooming"
        case fleaTick = "Flea & Tick"
        case heartworm = "Heartworm"
        case other = "Other"

        var icon: String {
            switch self {
            case .vaccination: return "syringe"
            case .medication: return "pills"
            case .vetVisit: return "stethoscope"
            case .grooming: return "scissors"
            case .fleaTick: return "ant"
            case .heartworm: return "heart.text.square"
            case .other: return "bell"
            }
        }

        var color: String {
            switch self {
            case .vaccination: return "blue"
            case .medication: return "red"
            case .vetVisit: return "green"
            case .grooming: return "purple"
            case .fleaTick: return "orange"
            case .heartworm: return "pink"
            case .other: return "gray"
            }
        }
    }

    struct RecurrenceRule: Codable {
        var frequency: Frequency
        var interval: Int // Every X days/weeks/months/years

        enum Frequency: String, Codable {
            case daily = "Daily"
            case weekly = "Weekly"
            case monthly = "Monthly"
            case yearly = "Yearly"
        }

        var description: String {
            let unit: String
            switch frequency {
            case .daily: unit = interval == 1 ? "day" : "days"
            case .weekly: unit = interval == 1 ? "week" : "weeks"
            case .monthly: unit = interval == 1 ? "month" : "months"
            case .yearly: unit = interval == 1 ? "year" : "years"
            }
            return interval == 1 ? "Every \(unit)" : "Every \(interval) \(unit)"
        }
    }

    init(
        id: UUID = UUID(),
        title: String,
        notes: String? = nil,
        type: ReminderType,
        dueDate: Date,
        recurrence: RecurrenceRule? = nil,
        pet: Pet? = nil
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.type = type
        self.dueDate = dueDate
        self.isCompleted = false
        self.recurrence = recurrence
        self.pet = pet
        self.createdAt = Date()
        self.updatedAt = Date()
    }

    var isOverdue: Bool {
        !isCompleted && dueDate < Date()
    }

    var isDueToday: Bool {
        Calendar.current.isDateInToday(dueDate)
    }

    var isDueSoon: Bool {
        let calendar = Calendar.current
        let sevenDaysFromNow = calendar.date(byAdding: .day, value: 7, to: Date())!
        return dueDate <= sevenDaysFromNow && dueDate >= Date()
    }

    func markComplete() {
        isCompleted = true
        completedAt = Date()
        updatedAt = Date()

        // Create next occurrence if recurring
        if let recurrence = recurrence {
            createNextOccurrence(with: recurrence)
        }
    }

    private func createNextOccurrence(with recurrence: RecurrenceRule) {
        let calendar = Calendar.current
        var nextDate: Date?

        switch recurrence.frequency {
        case .daily:
            nextDate = calendar.date(byAdding: .day, value: recurrence.interval, to: dueDate)
        case .weekly:
            nextDate = calendar.date(byAdding: .weekOfYear, value: recurrence.interval, to: dueDate)
        case .monthly:
            nextDate = calendar.date(byAdding: .month, value: recurrence.interval, to: dueDate)
        case .yearly:
            nextDate = calendar.date(byAdding: .year, value: recurrence.interval, to: dueDate)
        }

        if let nextDate = nextDate {
            self.dueDate = nextDate
            self.isCompleted = false
            self.completedAt = nil
        }
    }
}

// MARK: - Reminder Templates
extension Reminder {
    static func vaccineTemplate(pet: Pet) -> [Reminder] {
        let now = Date()
        return [
            Reminder(
                title: "Rabies Vaccine",
                type: .vaccination,
                dueDate: Calendar.current.date(byAdding: .year, value: 1, to: now)!,
                recurrence: RecurrenceRule(frequency: .yearly, interval: 1),
                pet: pet
            ),
            Reminder(
                title: "DHPP Vaccine",
                notes: "Distemper, Hepatitis, Parvovirus, Parainfluenza",
                type: .vaccination,
                dueDate: Calendar.current.date(byAdding: .year, value: 1, to: now)!,
                recurrence: RecurrenceRule(frequency: .yearly, interval: 1),
                pet: pet
            )
        ]
    }

    static func monthlyMedicationTemplate(pet: Pet, type: ReminderType, title: String) -> Reminder {
        Reminder(
            title: title,
            type: type,
            dueDate: Calendar.current.date(byAdding: .month, value: 1, to: Date())!,
            recurrence: RecurrenceRule(frequency: .monthly, interval: 1),
            pet: pet
        )
    }
}
