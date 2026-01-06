import XCTest
@testable import PetParentApp

final class RecallMatchingTests: XCTestCase {

    func testRecallMatchesBrand() {
        // Given
        let food = PetFood(
            brandName: "Purina",
            productName: "Pro Plan",
            productType: .dryFood
        )

        let recall = RecallItem(
            recallNumber: "TEST-001",
            productDescription: "Dog Food",
            brandName: "Purina",
            productType: "Pet Food",
            reason: "Contamination",
            recallDate: Date(),
            status: "Active"
        )

        // When
        let matches = food.matches(recall: recall)

        // Then
        XCTAssertTrue(matches, "Recall should match food brand")
    }

    func testRecallMatchesProduct() {
        // Given
        let food = PetFood(
            brandName: "BlueBuff",
            productName: "Wilderness Chicken",
            productType: .wetFood
        )

        let recall = RecallItem(
            recallNumber: "TEST-002",
            productDescription: "Wilderness Chicken Recipe",
            brandName: "Blue Buffalo",
            productType: "Pet Food",
            reason: "Metal contamination",
            recallDate: Date(),
            status: "Active"
        )

        // When
        let matches = food.matches(recall: recall)

        // Then
        XCTAssertTrue(matches, "Recall should match food product name")
    }

    func testRecallDoesNotMatch() {
        // Given
        let food = PetFood(
            brandName: "Purina",
            productName: "Pro Plan",
            productType: .dryFood
        )

        let recall = RecallItem(
            recallNumber: "TEST-003",
            productDescription: "Cat Treats",
            brandName: "Fancy Feast",
            productType: "Pet Food",
            reason: "Contamination",
            recallDate: Date(),
            status: "Active"
        )

        // When
        let matches = food.matches(recall: recall)

        // Then
        XCTAssertFalse(matches, "Recall should not match different brand")
    }

    func testRecallSeverityLevel() {
        // Given
        let criticalRecall = RecallItem(
            recallNumber: "TEST-004",
            productDescription: "Dog Food",
            brandName: "Test Brand",
            productType: "Pet Food",
            reason: "May cause death",
            recallDate: Date(),
            status: "Active"
        )

        let highRecall = RecallItem(
            recallNumber: "TEST-005",
            productDescription: "Dog Food",
            brandName: "Test Brand",
            productType: "Pet Food",
            reason: "May cause illness",
            recallDate: Date(),
            status: "Active"
        )

        let mediumRecall = RecallItem(
            recallNumber: "TEST-006",
            productDescription: "Dog Food",
            brandName: "Test Brand",
            productType: "Pet Food",
            reason: "Foreign material contamination",
            recallDate: Date(),
            status: "Active"
        )

        // Then
        XCTAssertEqual(criticalRecall.severityLevel, .critical)
        XCTAssertEqual(highRecall.severityLevel, .high)
        XCTAssertEqual(mediumRecall.severityLevel, .medium)
    }
}
