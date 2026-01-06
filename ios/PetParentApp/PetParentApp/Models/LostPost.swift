import Foundation
import SwiftData
import CoreLocation

@Model
final class LostPost {
    var id: UUID
    var petName: String
    var species: String
    var breed: String?
    var color: String?
    var description: String
    var lastSeenLocation: Location
    var lastSeenDate: Date
    var contactPhone: String?
    var contactEmail: String?
    var photoData: Data?
    var additionalPhotos: [Data]?
    var alertRadius: Double // in miles
    var status: PostStatus
    var userId: String
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade, inverse: \Sighting.lostPost)
    var sightings: [Sighting]?

    var microchipNumber: String?
    var reward: Double?
    var posterURL: String?
    var qrCodeData: Data?

    enum PostStatus: String, Codable {
        case active = "Active"
        case resolved = "Resolved"
        case expired = "Expired"

        var color: String {
            switch self {
            case .active: return "red"
            case .resolved: return "green"
            case .expired: return "gray"
            }
        }
    }

    init(
        id: UUID = UUID(),
        petName: String,
        species: String,
        breed: String? = nil,
        color: String? = nil,
        description: String,
        lastSeenLocation: Location,
        lastSeenDate: Date,
        contactPhone: String? = nil,
        contactEmail: String? = nil,
        photoData: Data? = nil,
        additionalPhotos: [Data]? = nil,
        alertRadius: Double = 5.0,
        userId: String,
        microchipNumber: String? = nil,
        reward: Double? = nil
    ) {
        self.id = id
        self.petName = petName
        self.species = species
        self.breed = breed
        self.color = color
        self.description = description
        self.lastSeenLocation = lastSeenLocation
        self.lastSeenDate = lastSeenDate
        self.contactPhone = contactPhone
        self.contactEmail = contactEmail
        self.photoData = photoData
        self.additionalPhotos = additionalPhotos
        self.alertRadius = alertRadius
        self.status = .active
        self.userId = userId
        self.microchipNumber = microchipNumber
        self.reward = reward
        self.createdAt = Date()
        self.updatedAt = Date()
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(
            latitude: lastSeenLocation.latitude,
            longitude: lastSeenLocation.longitude
        )
    }

    func markResolved() {
        status = .resolved
        updatedAt = Date()
    }
}

@Model
final class FoundPost {
    var id: UUID
    var petDescription: String
    var species: String
    var breed: String?
    var color: String?
    var foundLocation: Location
    var foundDate: Date
    var currentLocation: String // Where pet is being kept
    var contactPhone: String?
    var contactEmail: String?
    var photoData: Data?
    var additionalPhotos: [Data]?
    var status: LostPost.PostStatus
    var userId: String
    var createdAt: Date
    var updatedAt: Date

    var microchipNumber: String?
    var notes: String?

    init(
        id: UUID = UUID(),
        petDescription: String,
        species: String,
        breed: String? = nil,
        color: String? = nil,
        foundLocation: Location,
        foundDate: Date,
        currentLocation: String,
        contactPhone: String? = nil,
        contactEmail: String? = nil,
        photoData: Data? = nil,
        additionalPhotos: [Data]? = nil,
        userId: String,
        microchipNumber: String? = nil,
        notes: String? = nil
    ) {
        self.id = id
        self.petDescription = petDescription
        self.species = species
        self.breed = breed
        self.color = color
        self.foundLocation = foundLocation
        self.foundDate = foundDate
        self.currentLocation = currentLocation
        self.contactPhone = contactPhone
        self.contactEmail = contactEmail
        self.photoData = photoData
        self.additionalPhotos = additionalPhotos
        self.status = .active
        self.userId = userId
        self.microchipNumber = microchipNumber
        self.notes = notes
        self.createdAt = Date()
        self.updatedAt = Date()
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(
            latitude: foundLocation.latitude,
            longitude: foundLocation.longitude
        )
    }
}

@Model
final class Sighting {
    var id: UUID
    var location: Location
    var sightingDate: Date
    var description: String
    var photoData: Data?
    var reportedBy: String
    var createdAt: Date

    var lostPost: LostPost?

    init(
        id: UUID = UUID(),
        location: Location,
        sightingDate: Date,
        description: String,
        photoData: Data? = nil,
        reportedBy: String,
        lostPost: LostPost? = nil
    ) {
        self.id = id
        self.location = location
        self.sightingDate = sightingDate
        self.description = description
        self.photoData = photoData
        self.reportedBy = reportedBy
        self.lostPost = lostPost
        self.createdAt = Date()
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(
            latitude: location.latitude,
            longitude: location.longitude
        )
    }
}

// MARK: - Location Model
struct Location: Codable {
    var latitude: Double
    var longitude: Double
    var address: String?
    var city: String?
    var state: String?
    var zipCode: String?

    init(latitude: Double, longitude: Double, address: String? = nil, city: String? = nil, state: String? = nil, zipCode: String? = nil) {
        self.latitude = latitude
        self.longitude = longitude
        self.address = address
        self.city = city
        self.state = state
        self.zipCode = zipCode
    }

    var displayName: String {
        if let city = city, let state = state {
            return "\(city), \(state)"
        } else if let address = address {
            return address
        }
        return String(format: "%.4f, %.4f", latitude, longitude)
    }
}
