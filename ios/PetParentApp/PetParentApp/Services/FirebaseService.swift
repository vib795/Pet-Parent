import Foundation
import CoreLocation

// Protocol for backend service - allows for mock implementation
protocol BackendServiceProtocol {
    func signIn(email: String, password: String) async throws -> User
    func signUp(email: String, password: String, name: String) async throws -> User
    func signOut() async throws
    func getCurrentUser() async -> User?

    func createLostPost(_ post: LostPost) async throws
    func updateLostPost(_ post: LostPost) async throws
    func deleteLostPost(id: UUID) async throws
    func fetchLostPosts(near location: CLLocationCoordinate2D, radius: Double) async throws -> [LostPost]

    func createFoundPost(_ post: FoundPost) async throws
    func fetchFoundPosts(near location: CLLocationCoordinate2D, radius: Double) async throws -> [FoundPost]

    func createSighting(_ sighting: Sighting, for postId: UUID) async throws
    func fetchSightings(for postId: UUID) async throws -> [Sighting]

    func sendPushNotification(to userId: String, title: String, body: String, data: [String: Any]) async throws
}

// MARK: - User Model
struct User: Codable, Identifiable {
    let id: String
    let email: String
    let name: String
    let createdAt: Date
    let fcmToken: String?
}

// MARK: - Firebase Service Implementation
class FirebaseService: BackendServiceProtocol {
    static let shared: BackendServiceProtocol = {
        // Check if we're in mock mode
        if ProcessInfo.processInfo.environment["USE_MOCK_BACKEND"] == "1" ||
           !FirebaseService.isConfigured {
            return MockBackendService()
        }
        return FirebaseService()
    }()

    private static var isConfigured: Bool {
        // Check if Firebase is configured (GoogleService-Info.plist exists)
        Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") != nil
    }

    private init() {
        // In a real app, configure Firebase here
        // FirebaseApp.configure()
    }

    // MARK: - Authentication
    func signIn(email: String, password: String) async throws -> User {
        // Firebase Auth implementation
        // let authResult = try await Auth.auth().signIn(withEmail: email, password: password)
        // return User from authResult
        throw BackendError.notImplemented
    }

    func signUp(email: String, password: String, name: String) async throws -> User {
        // Firebase Auth implementation
        throw BackendError.notImplemented
    }

    func signOut() async throws {
        // Firebase Auth sign out
        throw BackendError.notImplemented
    }

    func getCurrentUser() async -> User? {
        // Get current Firebase user
        return nil
    }

    // MARK: - Lost/Found Posts
    func createLostPost(_ post: LostPost) async throws {
        // Firestore implementation
        // Save to /lostPosts collection
        throw BackendError.notImplemented
    }

    func updateLostPost(_ post: LostPost) async throws {
        // Firestore update
        throw BackendError.notImplemented
    }

    func deleteLostPost(id: UUID) async throws {
        // Firestore delete
        throw BackendError.notImplemented
    }

    func fetchLostPosts(near location: CLLocationCoordinate2D, radius: Double) async throws -> [LostPost] {
        // Firestore geoqueries
        // Use GeoFirestore or custom geo queries
        throw BackendError.notImplemented
    }

    func createFoundPost(_ post: FoundPost) async throws {
        throw BackendError.notImplemented
    }

    func fetchFoundPosts(near location: CLLocationCoordinate2D, radius: Double) async throws -> [FoundPost] {
        throw BackendError.notImplemented
    }

    // MARK: - Sightings
    func createSighting(_ sighting: Sighting, for postId: UUID) async throws {
        throw BackendError.notImplemented
    }

    func fetchSightings(for postId: UUID) async throws -> [Sighting] {
        throw BackendError.notImplemented
    }

    // MARK: - Push Notifications
    func sendPushNotification(to userId: String, title: String, body: String, data: [String: Any]) async throws {
        // FCM implementation
        throw BackendError.notImplemented
    }
}

// MARK: - Mock Backend Service
class MockBackendService: BackendServiceProtocol {
    private var currentUser: User?
    private var lostPosts: [LostPost] = []
    private var foundPosts: [FoundPost] = []
    private var sightings: [UUID: [Sighting]] = [:]

    init() {
        // Create some mock data
        createMockData()
    }

    private func createMockData() {
        // Mock lost posts
        let mockLocation = Location(
            latitude: 37.7749,
            longitude: -122.4194,
            address: "San Francisco, CA"
        )

        let mockPost = LostPost(
            petName: "Buddy",
            species: "Dog",
            breed: "Golden Retriever",
            color: "Golden",
            description: "Friendly golden retriever, answers to Buddy. Last seen near the park.",
            lastSeenLocation: mockLocation,
            lastSeenDate: Date().addingTimeInterval(-3600 * 24), // 1 day ago
            contactPhone: "(555) 123-4567",
            contactEmail: "owner@example.com",
            userId: "mock-user-id"
        )

        lostPosts.append(mockPost)
    }

    func signIn(email: String, password: String) async throws -> User {
        let user = User(
            id: "mock-user-id",
            email: email,
            name: "Mock User",
            createdAt: Date(),
            fcmToken: nil
        )
        currentUser = user
        return user
    }

    func signUp(email: String, password: String, name: String) async throws -> User {
        let user = User(
            id: UUID().uuidString,
            email: email,
            name: name,
            createdAt: Date(),
            fcmToken: nil
        )
        currentUser = user
        return user
    }

    func signOut() async throws {
        currentUser = nil
    }

    func getCurrentUser() async -> User? {
        return currentUser
    }

    func createLostPost(_ post: LostPost) async throws {
        lostPosts.append(post)
    }

    func updateLostPost(_ post: LostPost) async throws {
        if let index = lostPosts.firstIndex(where: { $0.id == post.id }) {
            lostPosts[index] = post
        }
    }

    func deleteLostPost(id: UUID) async throws {
        lostPosts.removeAll { $0.id == id }
    }

    func fetchLostPosts(near location: CLLocationCoordinate2D, radius: Double) async throws -> [LostPost] {
        // Return all mock posts (in real implementation, filter by distance)
        return lostPosts.filter { $0.status == .active }
    }

    func createFoundPost(_ post: FoundPost) async throws {
        foundPosts.append(post)
    }

    func fetchFoundPosts(near location: CLLocationCoordinate2D, radius: Double) async throws -> [FoundPost] {
        return foundPosts.filter { $0.status == .active }
    }

    func createSighting(_ sighting: Sighting, for postId: UUID) async throws {
        if sightings[postId] != nil {
            sightings[postId]?.append(sighting)
        } else {
            sightings[postId] = [sighting]
        }
    }

    func fetchSightings(for postId: UUID) async throws -> [Sighting] {
        return sightings[postId] ?? []
    }

    func sendPushNotification(to userId: String, title: String, body: String, data: [String: Any]) async throws {
        // Mock push notification - just log
        print("Mock push notification to \(userId): \(title) - \(body)")
    }
}

// MARK: - Errors
enum BackendError: LocalizedError {
    case notImplemented
    case notAuthenticated
    case invalidCredentials
    case userNotFound
    case networkError(Error)
    case unknownError

    var errorDescription: String? {
        switch self {
        case .notImplemented:
            return "Feature not implemented. Please configure Firebase or use mock mode."
        case .notAuthenticated:
            return "User not authenticated"
        case .invalidCredentials:
            return "Invalid email or password"
        case .userNotFound:
            return "User not found"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .unknownError:
            return "An unknown error occurred"
        }
    }
}
