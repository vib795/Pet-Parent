import XCTest
@testable import PetParentApp

final class ReminderTests: XCTestCase {

    func testReminderIsOverdue() {
        // Given
        let pastDate = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        let reminder = Reminder(
            title: "Vet Visit",
            type: .vetVisit,
            dueDate: pastDate
        )

        // Then
        XCTAssertTrue(reminder.isOverdue, "Reminder with past due date should be overdue")
        XCTAssertFalse(reminder.isCompleted, "New reminder should not be completed")
    }

    func testReminderNotOverdueWhenCompleted() {
        // Given
        let pastDate = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        let reminder = Reminder(
            title: "Vet Visit",
            type: .vetVisit,
            dueDate: pastDate
        )

        // When
        reminder.markComplete()

        // Then
        XCTAssertFalse(reminder.isOverdue, "Completed reminder should not be overdue")
        XCTAssertTrue(reminder.isCompleted, "Reminder should be completed")
        XCTAssertNotNil(reminder.completedAt, "Completed at date should be set")
    }

    func testReminderIsDueSoon() {
        // Given
        let soonDate = Calendar.current.date(byAdding: .day, value: 3, to: Date())!
        let reminder = Reminder(
            title: "Vet Visit",
            type: .vetVisit,
            dueDate: soonDate
        )

        // Then
        XCTAssertTrue(reminder.isDueSoon, "Reminder due in 3 days should be due soon")
    }

    func testReminderNotDueSoon() {
        // Given
        let futureDate = Calendar.current.date(byAdding: .day, value: 10, to: Date())!
        let reminder = Reminder(
            title: "Vet Visit",
            type: .vetVisit,
            dueDate: futureDate
        )

        // Then
        XCTAssertFalse(reminder.isDueSoon, "Reminder due in 10 days should not be due soon")
    }

    func testRecurringReminderCreatesNextOccurrence() {
        // Given
        let today = Date()
        let recurrence = Reminder.RecurrenceRule(frequency: .monthly, interval: 1)
        let reminder = Reminder(
            title: "Monthly Medication",
            type: .medication,
            dueDate: today,
            recurrence: recurrence
        )

        // When
        reminder.markComplete()

        // Then
        XCTAssertFalse(reminder.isCompleted, "Recurring reminder should create next occurrence")

        let expectedDate = Calendar.current.date(byAdding: .month, value: 1, to: today)!
        let calendar = Calendar.current
        let reminderComponents = calendar.dateComponents([.year, .month, .day], from: reminder.dueDate)
        let expectedComponents = calendar.dateComponents([.year, .month, .day], from: expectedDate)

        XCTAssertEqual(reminderComponents.year, expectedComponents.year)
        XCTAssertEqual(reminderComponents.month, expectedComponents.month)
        XCTAssertEqual(reminderComponents.day, expectedComponents.day)
    }
}
