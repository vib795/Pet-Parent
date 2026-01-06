import Foundation
import SwiftData
import UIKit

@Model
final class Pet {
    var id: UUID
    var name: String
    var species: Species
    var breed: String?
    var color: String?
    var dateOfBirth: Date?
    var weight: Double? // in pounds
    var microchipNumber: String?
    var photoData: Data?
    var notes: String?
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade, inverse: \Reminder.pet)
    var reminders: [Reminder]?

    @Relationship(deleteRule: .cascade, inverse: \PetFood.pet)
    var foods: [PetFood]?

    enum Species: String, Codable, CaseIterable {
        case dog = "Dog"
        case cat = "Cat"
        case bird = "Bird"
        case rabbit = "Rabbit"
        case other = "Other"

        var icon: String {
            switch self {
            case .dog: return "🐕"
            case .cat: return "🐈"
            case .bird: return "🦜"
            case .rabbit: return "🐰"
            case .other: return "🐾"
            }
        }
    }

    init(
        id: UUID = UUID(),
        name: String,
        species: Species,
        breed: String? = nil,
        color: String? = nil,
        dateOfBirth: Date? = nil,
        weight: Double? = nil,
        microchipNumber: String? = nil,
        photoData: Data? = nil,
        notes: String? = nil
    ) {
        self.id = id
        self.name = name
        self.species = species
        self.breed = breed
        self.color = color
        self.dateOfBirth = dateOfBirth
        self.weight = weight
        self.microchipNumber = microchipNumber
        self.photoData = photoData
        self.notes = notes
        self.createdAt = Date()
        self.updatedAt = Date()
    }

    var age: String? {
        guard let dateOfBirth = dateOfBirth else { return nil }
        let calendar = Calendar.current
        let ageComponents = calendar.dateComponents([.year, .month], from: dateOfBirth, to: Date())

        if let years = ageComponents.year, years > 0 {
            return years == 1 ? "1 year" : "\(years) years"
        } else if let months = ageComponents.month, months > 0 {
            return months == 1 ? "1 month" : "\(months) months"
        }
        return "Less than a month"
    }

    var photo: UIImage? {
        guard let photoData = photoData else { return nil }
        return UIImage(data: photoData)
    }
}
