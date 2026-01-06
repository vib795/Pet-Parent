# PetParent Architecture Documentation

## Overview

PetParent is built using modern iOS development practices with a focus on maintainability, testability, and user privacy.

## Technology Stack

### iOS App
- **Language**: Swift 5.9+
- **Minimum Deployment**: iOS 17.0
- **UI Framework**: SwiftUI
- **Architecture**: MVVM (Model-View-ViewModel)
- **Data Persistence**: SwiftData
- **Networking**: URLSession with async/await
- **Dependency Management**: Swift Package Manager

### Backend
- **Platform**: Firebase
  - Authentication (Email, Apple Sign-In)
  - Cloud Firestore (NoSQL database)
  - Cloud Storage (images, PDFs)
  - Cloud Functions (serverless backend logic)
  - Cloud Messaging (push notifications)
- **Geolocation**: GeoFire for geospatial queries

### External APIs
- **FDA API**: openFDA for pet food recall data
- **MapKit**: Apple Maps for location services

## App Architecture

### MVVM Pattern

```
┌─────────────┐      ┌──────────────┐      ┌────────────┐
│    View     │─────▶│  ViewModel   │─────▶│   Model    │
│  (SwiftUI)  │◀─────│ (ObservableObj)◀─────│ (SwiftData)│
└─────────────┘      └──────────────┘      └────────────┘
                            │
                            │
                     ┌──────▼──────┐
                     │  Services   │
                     │  (Network,  │
                     │   Storage)  │
                     └─────────────┘
```

### Layer Responsibilities

**Views (SwiftUI)**
- User interface presentation
- User interaction handling
- Minimal business logic
- Observe ViewModels for state changes

**ViewModels**
- Business logic
- Data transformation for views
- Coordinate between services
- Published properties for view updates

**Models (SwiftData)**
- Data structures
- Persistence logic
- Validation
- Relationships

**Services**
- Network communication
- Push notifications
- Background tasks
- Third-party integrations

## Project Structure

```
PetParentApp/
├── App/
│   ├── PetParentApp.swift          # App entry point
│   └── ContentView.swift            # Root view switcher
├── Models/
│   ├── Pet.swift                    # Pet entity
│   ├── Reminder.swift               # Reminder entity
│   ├── RecallItem.swift             # Recall data
│   └── LostPost.swift               # Lost/found posts
├── ViewModels/
│   └── (Currently using @StateObject in views)
├── Views/
│   ├── Home/
│   ├── Onboarding/
│   ├── Pet/
│   ├── Reminders/
│   ├── LostFound/
│   ├── Safety/
│   ├── Account/
│   └── Subscription/
├── Services/
│   ├── NotificationManager.swift    # Local/push notifications
│   ├── SubscriptionManager.swift    # StoreKit 2 logic
│   ├── BackgroundTaskManager.swift  # Background refresh
│   ├── RecallService.swift          # FDA API client
│   ├── FirebaseService.swift        # Firebase integration
│   └── PosterGenerator.swift        # PDF generation
└── Utilities/
    └── Theme.swift                  # Design system
```

## Data Flow

### Lost Pet Alert Flow

```
1. User creates lost post
   ├─▶ Store locally in SwiftData
   ├─▶ Upload to Firestore
   └─▶ Upload photos to Storage

2. Cloud Function triggered
   ├─▶ Calculate geohash
   ├─▶ Query nearby users
   └─▶ Send FCM push notifications

3. Nearby users notified
   ├─▶ Receive push notification
   ├─▶ Fetch post details
   └─▶ View on map/list
```

### Reminder Flow

```
1. User creates reminder
   ├─▶ Store in SwiftData
   └─▶ Schedule local notification

2. Notification triggered
   ├─▶ User taps notification
   ├─▶ App opens to reminder detail
   └─▶ User marks complete

3. Recurring reminder
   ├─▶ Mark complete
   ├─▶ Calculate next occurrence
   └─▶ Schedule new notification
```

### Recall Check Flow

```
1. Background task scheduled (daily)
   ├─▶ BGTaskScheduler triggers
   └─▶ App wakes in background

2. Fetch recalls from FDA API
   ├─▶ Parse JSON response
   ├─▶ Check against user's pet foods
   └─▶ Match using brand/product keywords

3. Notify user if match found
   ├─▶ Store recall in SwiftData
   ├─▶ Schedule local notification
   └─▶ User sees alert
```

## SwiftData Models

### Relationships

```
Pet ──┬── Reminders (one-to-many)
      └── PetFoods (one-to-many)

LostPost ── Sightings (one-to-many)
```

### Queries

SwiftData uses `@Query` macro for reactive queries:

```swift
@Query(
    filter: #Predicate<Reminder> { !$0.isCompleted },
    sort: \Reminder.dueDate
) private var activeReminders: [Reminder]
```

## Service Layer

### Protocols

All services implement protocols to allow for mock implementations:

```swift
protocol BackendServiceProtocol {
    func createLostPost(_ post: LostPost) async throws
    func fetchLostPosts(...) async throws -> [LostPost]
    // ...
}
```

This enables:
- Unit testing with mocks
- Local development without Firebase
- Easy service swapping

### Error Handling

Services use custom errors conforming to `LocalizedError`:

```swift
enum BackendError: LocalizedError {
    case notAuthenticated
    case networkError(Error)
    // ...

    var errorDescription: String? { ... }
}
```

## Background Processing

### BGTaskScheduler

Registered tasks:
- `com.petparent.recallcheck`: Daily recall refresh

Implementation:
```swift
BGTaskScheduler.shared.register(
    forTaskWithIdentifier: identifier,
    using: nil
) { task in
    self.handleRecallCheck(task: task as! BGAppRefreshTask)
}
```

## Push Notifications

### Local Notifications
- Reminders
- Recall alerts
- Scheduled via UNUserNotificationCenter

### Remote Notifications (FCM)
- Lost pet alerts
- Sighting notifications
- Triggered by Cloud Functions

## Security & Privacy

### Data Storage
- Sensitive data encrypted at rest (SwiftData/SQLite)
- User can export/delete all data
- Minimal PII collection

### Network Security
- HTTPS only
- Certificate pinning (optional)
- API keys stored in Keychain

### Privacy Manifest
- Includes required API usage descriptions
- No tracking
- Optional analytics (privacy-friendly)

## Performance Optimizations

### Image Handling
- Compress photos before upload (max 5MB)
- Generate thumbnails locally
- Lazy loading in lists

### Network
- Request caching
- Batch operations
- Background upload queue

### SwiftData
- Indexed queries
- Fetch limits
- Background context for heavy operations

## Subscription Management

### StoreKit 2
- Auto-renewable subscription
- Transaction verification
- Offline entitlement grace period
- Family Sharing support (future)

### Entitlement Checks
```swift
var hasUnlimitedReminders: Bool {
    subscriptionStatus == .familyPlan
}
```

## Testing Strategy

### Unit Tests
- Business logic in services
- Model validation
- Recall matching algorithm
- Subscription entitlements

### UI Tests
- Critical user flows
- Onboarding
- Create lost post
- Add reminder

### Integration Tests
- Firebase emulator tests
- End-to-end flows

## Accessibility

### Support
- VoiceOver labels
- Dynamic Type
- Reduced Motion
- High Contrast

### Implementation
```swift
Text("Title")
    .accessibilityLabel("Descriptive label")
    .dynamicTypeSize(.medium...xxxLarge)
```

## Localization

### Current
- English (US)

### Future
- Spanish
- French
- German
- Chinese (Simplified)

## Build Configurations

### Debug
- Mock backend enabled
- Verbose logging
- Firebase emulators
- StoreKit sandbox

### Release
- Production Firebase
- Error reporting
- Analytics (opt-in)
- App Store receipts

## Deployment

### Environments
- **Development**: Local + Emulators
- **Staging**: Firebase staging project
- **Production**: Firebase production project

### CI/CD
- GitHub Actions
- Automated testing
- SwiftLint checks
- Test coverage reports

## Future Architecture Considerations

### Scalability
- Modularize features into Swift Packages
- Implement Redux/TCA for complex state
- Add offline-first sync

### Features
- Apple Watch companion
- Widgets
- Siri Shortcuts
- iPad optimization

## Performance Metrics

### App Launch
- Target: < 2 seconds cold start
- Monitor via Instruments

### Memory
- Target: < 100MB average
- Watch for SwiftData memory leaks

### Battery
- Background task optimization
- Location updates only when needed

## Documentation

All code follows Swift API Design Guidelines:
- Clear naming
- Comprehensive doc comments
- Example usage in comments

## Questions?

See [SETUP.md](SETUP.md) or open an issue on GitHub.
