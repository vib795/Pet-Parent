import XCTest
@testable import PetParentApp

final class PosterGeneratorTests: XCTestCase {

    func testPosterGeneration() {
        // Given
        let location = Location(
            latitude: 37.7749,
            longitude: -122.4194,
            address: "San Francisco, CA"
        )

        let lostPost = LostPost(
            petName: "Buddy",
            species: "Dog",
            breed: "Golden Retriever",
            color: "Golden",
            description: "Friendly dog, answers to Buddy",
            lastSeenLocation: location,
            lastSeenDate: Date(),
            contactPhone: "(555) 123-4567",
            contactEmail: "owner@example.com",
            userId: "test-user"
        )

        let generator = PosterGenerator.shared

        // When
        let pdfData = generator.generatePoster(for: lostPost)

        // Then
        XCTAssertNotNil(pdfData, "PDF data should be generated")
        XCTAssertTrue(pdfData!.count > 0, "PDF data should not be empty")
    }

    func testQRCodeGeneration() {
        // Given
        let location = Location(
            latitude: 37.7749,
            longitude: -122.4194,
            address: "San Francisco, CA"
        )

        let lostPost = LostPost(
            petName: "Buddy",
            species: "Dog",
            description: "Friendly dog",
            lastSeenLocation: location,
            lastSeenDate: Date(),
            userId: "test-user"
        )

        let generator = PosterGenerator.shared

        // When
        let qrCode = generator.generateQRCode(for: lostPost)

        // Then
        XCTAssertNotNil(qrCode, "QR code should be generated")
    }
}
