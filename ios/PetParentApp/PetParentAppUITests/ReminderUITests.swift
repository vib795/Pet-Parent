import XCTest

final class ReminderUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["UI-TESTING", "SKIP-ONBOARDING"]
        app.launch()
    }

    func testCreateReminder() throws {
        // Navigate to Reminders tab
        app.tabBars.buttons["Reminders"].tap()

        // Tap add button
        app.navigationBars.buttons.matching(identifier: "plus").firstMatch.tap()

        // Fill in reminder details
        let titleField = app.textFields["Title"]
        titleField.tap()
        titleField.typeText("Annual Vaccination")

        // Select type
        app.buttons["Type"].tap()
        app.buttons["Vaccination"].tap()

        // Save
        app.navigationBars.buttons["Save"].tap()

        // Verify reminder appears in list
        XCTAssertTrue(app.staticTexts["Annual Vaccination"].exists)
    }

    func testMarkReminderComplete() throws {
        // Navigate to Reminders tab
        app.tabBars.buttons["Reminders"].tap()

        // Create a reminder first
        createTestReminder()

        // Swipe left on the reminder
        let reminderCell = app.staticTexts["Test Reminder"].firstMatch
        reminderCell.swipeLeft()

        // Tap complete
        app.buttons["Complete"].tap()

        // Verify it's marked complete (checkmark should be visible)
        XCTAssertTrue(app.images["checkmark.circle.fill"].exists)
    }

    private func createTestReminder() {
        app.navigationBars.buttons.matching(identifier: "plus").firstMatch.tap()
        let titleField = app.textFields["Title"]
        titleField.tap()
        titleField.typeText("Test Reminder")
        app.navigationBars.buttons["Save"].tap()
    }
}
