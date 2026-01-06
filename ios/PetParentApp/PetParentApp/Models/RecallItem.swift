import Foundation
import SwiftData

@Model
final class RecallItem {
    var id: UUID
    var recallNumber: String
    var productDescription: String
    var brandName: String
    var productType: String
    var reason: String
    var recallDate: Date
    var distributionPattern: String?
    var firmName: String?
    var status: String
    var affectsUserPets: Bool
    var notifiedUser: Bool
    var sourceURL: String?
    var rawJSON: String? // Store original API response
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        recallNumber: String,
        productDescription: String,
        brandName: String,
        productType: String,
        reason: String,
        recallDate: Date,
        distributionPattern: String? = nil,
        firmName: String? = nil,
        status: String,
        sourceURL: String? = nil,
        rawJSON: String? = nil
    ) {
        self.id = id
        self.recallNumber = recallNumber
        self.productDescription = productDescription
        self.brandName = brandName
        self.productType = productType
        self.reason = reason
        self.recallDate = recallDate
        self.distributionPattern = distributionPattern
        self.firmName = firmName
        self.status = status
        self.affectsUserPets = false
        self.notifiedUser = false
        self.sourceURL = sourceURL
        self.rawJSON = rawJSON
        self.createdAt = Date()
        self.updatedAt = Date()
    }

    var severityLevel: SeverityLevel {
        let reasonLower = reason.lowercased()
        if reasonLower.contains("death") || reasonLower.contains("fatal") {
            return .critical
        } else if reasonLower.contains("illness") || reasonLower.contains("sick") {
            return .high
        } else if reasonLower.contains("contamination") || reasonLower.contains("foreign") {
            return .medium
        }
        return .low
    }

    enum SeverityLevel: String {
        case critical = "Critical"
        case high = "High"
        case medium = "Medium"
        case low = "Low"

        var color: String {
            switch self {
            case .critical: return "red"
            case .high: return "orange"
            case .medium: return "yellow"
            case .low: return "blue"
            }
        }
    }
}

@Model
final class PetFood {
    var id: UUID
    var brandName: String
    var productName: String
    var productType: FoodType
    var notes: String?
    var createdAt: Date
    var updatedAt: Date

    var pet: Pet?

    enum FoodType: String, Codable, CaseIterable {
        case dryFood = "Dry Food"
        case wetFood = "Wet Food"
        case treats = "Treats"
        case supplements = "Supplements"
        case other = "Other"

        var icon: String {
            switch self {
            case .dryFood: return "🍖"
            case .wetFood: return "🥫"
            case .treats: return "🦴"
            case .supplements: return "💊"
            case .other: return "🍽️"
            }
        }
    }

    init(
        id: UUID = UUID(),
        brandName: String,
        productName: String,
        productType: FoodType,
        notes: String? = nil,
        pet: Pet? = nil
    ) {
        self.id = id
        self.brandName = brandName
        self.productName = productName
        self.productType = productType
        self.notes = notes
        self.pet = pet
        self.createdAt = Date()
        self.updatedAt = Date()
    }

    /// Check if this food matches a recall item
    func matches(recall: RecallItem) -> Bool {
        let brandMatch = recall.brandName.lowercased().contains(brandName.lowercased()) ||
                        brandName.lowercased().contains(recall.brandName.lowercased())

        let productMatch = recall.productDescription.lowercased().contains(productName.lowercased()) ||
                          productName.lowercased().contains(recall.productDescription.lowercased())

        let typeMatch = recall.productType.lowercased().contains("pet food") ||
                       recall.productType.lowercased().contains("dog food") ||
                       recall.productType.lowercased().contains("cat food") ||
                       recall.productType.lowercased().contains("animal food")

        return typeMatch && (brandMatch || productMatch)
    }
}
