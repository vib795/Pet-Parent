import XCTest

final class LostPetUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["UI-TESTING", "SKIP-ONBOARDING"]
        app.launch()
    }

    func testNavigateToLostAndFound() throws {
        // Tap Lost & Found tab
        app.tabBars.buttons["Lost & Found"].tap()

        // Verify we're on the Lost & Found screen
        XCTAssertTrue(app.navigationBars["Lost & Found"].exists)
    }

    func testToggleBetweenListAndMapView() throws {
        // Navigate to Lost & Found
        app.tabBars.buttons["Lost & Found"].tap()

        // Initially on list view
        let listButton = app.buttons["List"]
        let mapButton = app.buttons["Map"]

        // Switch to map view
        mapButton.tap()

        // Verify map is displayed (map would have specific elements)
        // This is a simplified check

        // Switch back to list
        listButton.tap()
    }

    func testCreateLostPostButtonExists() throws {
        // Navigate to Lost & Found
        app.tabBars.buttons["Lost & Found"].tap()

        // Tap the add button
        app.navigationBars.buttons.matching(identifier: "plus").firstMatch.tap()

        // Verify menu appears with options
        XCTAssertTrue(app.buttons["Report Lost Pet"].exists)
        XCTAssertTrue(app.buttons["Report Found Pet"].exists)
    }
}
