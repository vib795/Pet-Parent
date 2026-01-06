import XCTest
@testable import PetParentApp

final class SubscriptionTests: XCTestCase {

    var subscriptionManager: SubscriptionManager!

    @MainActor
    override func setUp() {
        super.setUp()
        subscriptionManager = SubscriptionManager()
    }

    @MainActor
    func testFreeUserHasLimitedReminders() {
        // Given - Free subscription
        subscriptionManager.subscriptionStatus = .free

        // Then
        XCTAssertEqual(subscriptionManager.maxReminders, 10)
        XCTAssertFalse(subscriptionManager.hasUnlimitedReminders)
    }

    @MainActor
    func testFamilyPlanHasUnlimitedReminders() {
        // Given - Family Plan subscription
        subscriptionManager.subscriptionStatus = .familyPlan

        // Then
        XCTAssertTrue(subscriptionManager.hasUnlimitedReminders)
        XCTAssertEqual(subscriptionManager.maxReminders, Int.max)
    }

    @MainActor
    func testFreeUserHasLimitedAlertRadius() {
        // Given
        subscriptionManager.subscriptionStatus = .free

        // Then
        XCTAssertEqual(subscriptionManager.maxAlertRadius, 5.0)
    }

    @MainActor
    func testFamilyPlanHasExtendedAlertRadius() {
        // Given
        subscriptionManager.subscriptionStatus = .familyPlan

        // Then
        XCTAssertEqual(subscriptionManager.maxAlertRadius, 50.0)
    }

    @MainActor
    func testCanAddReminderWhenUnderLimit() {
        // Given
        subscriptionManager.subscriptionStatus = .free
        let currentCount = 5

        // When
        let canAdd = subscriptionManager.canAddReminder(currentCount: currentCount)

        // Then
        XCTAssertTrue(canAdd, "Should be able to add reminder when under limit")
    }

    @MainActor
    func testCannotAddReminderWhenAtLimit() {
        // Given
        subscriptionManager.subscriptionStatus = .free
        let currentCount = 10

        // When
        let canAdd = subscriptionManager.canAddReminder(currentCount: currentCount)

        // Then
        XCTAssertFalse(canAdd, "Should not be able to add reminder when at limit")
    }

    @MainActor
    func testFamilyPlanCanAlwaysAddReminder() {
        // Given
        subscriptionManager.subscriptionStatus = .familyPlan
        let currentCount = 100

        // When
        let canAdd = subscriptionManager.canAddReminder(currentCount: currentCount)

        // Then
        XCTAssertTrue(canAdd, "Family plan should always be able to add reminders")
    }
}
