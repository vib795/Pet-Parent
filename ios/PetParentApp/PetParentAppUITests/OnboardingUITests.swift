import XCTest

final class OnboardingUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["UI-TESTING", "RESET-ONBOARDING"]
        app.launch()
    }

    func testOnboardingFlow() throws {
        // Welcome page should be visible
        XCTAssertTrue(app.staticTexts["Welcome to PetParent"].exists)

        // Tap Next
        app.buttons["Next"].tap()

        // Permissions page
        XCTAssertTrue(app.staticTexts["Permissions"].exists)

        // Allow notifications
        app.buttons["Allow"].firstMatch.tap()

        // Tap Next
        app.buttons["Next"].tap()

        // Add first pet page
        XCTAssertTrue(app.staticTexts["Add Your First Pet"].exists)

        // Tap Get Started
        app.buttons["Get Started"].tap()

        // Should see main home view
        XCTAssertTrue(app.tabBars.buttons["Home"].exists)
    }
}
