# PetParent API Documentation

## Backend Architecture

PetParent uses Firebase for backend services. This document describes the API endpoints, data models, and integration patterns.

## Authentication

### Sign Up
```swift
let user = try await FirebaseService.shared.signUp(
    email: "user@example.com",
    password: "securePassword123",
    name: "John Doe"
)
```

### Sign In
```swift
let user = try await FirebaseService.shared.signIn(
    email: "user@example.com",
    password: "securePassword123"
)
```

### Sign Out
```swift
try await FirebaseService.shared.signOut()
```

## Firestore Collections

### Users Collection
**Path**: `/users/{userId}`

```json
{
  "id": "user123",
  "email": "user@example.com",
  "name": "John Doe",
  "createdAt": "2024-01-01T00:00:00Z",
  "fcmToken": "device_token_here"
}
```

**Security Rules**:
- Read: Authenticated users
- Write: Owner only

### Lost Posts Collection
**Path**: `/lostPosts/{postId}`

```json
{
  "id": "post123",
  "petName": "Buddy",
  "species": "Dog",
  "breed": "Golden Retriever",
  "color": "Golden",
  "description": "Friendly dog with collar",
  "lastSeenLocation": {
    "latitude": 37.7749,
    "longitude": -122.4194,
    "address": "San Francisco, CA",
    "geohash": "9q8yy"
  },
  "lastSeenDate": "2024-01-15T14:30:00Z",
  "contactPhone": "(555) 123-4567",
  "contactEmail": "owner@example.com",
  "photoURLs": ["https://storage.../photo1.jpg"],
  "alertRadius": 10.0,
  "status": "active",
  "userId": "user123",
  "microchipNumber": "123456789",
  "reward": 100.0,
  "createdAt": "2024-01-15T14:35:00Z",
  "updatedAt": "2024-01-15T14:35:00Z"
}
```

**Security Rules**:
- Read: Public
- Create: Authenticated users (own posts only)
- Update/Delete: Owner only

**Indexes**:
- `(status, lastSeenDate DESC)`
- `(status, species, lastSeenDate DESC)`

### Found Posts Collection
**Path**: `/foundPosts/{postId}`

```json
{
  "id": "found123",
  "petDescription": "Small brown dog",
  "species": "Dog",
  "breed": "Terrier Mix",
  "foundLocation": {
    "latitude": 37.7749,
    "longitude": -122.4194,
    "address": "San Francisco, CA",
    "geohash": "9q8yy"
  },
  "foundDate": "2024-01-15T10:00:00Z",
  "currentLocation": "At SF Animal Shelter",
  "contactPhone": "(555) 987-6543",
  "photoURLs": ["https://storage.../found1.jpg"],
  "status": "active",
  "userId": "user456",
  "createdAt": "2024-01-15T10:30:00Z"
}
```

### Sightings Subcollection
**Path**: `/lostPosts/{postId}/sightings/{sightingId}`

```json
{
  "id": "sighting123",
  "location": {
    "latitude": 37.7750,
    "longitude": -122.4195,
    "address": "Near Golden Gate Park"
  },
  "sightingDate": "2024-01-16T09:00:00Z",
  "description": "Saw the dog near the park entrance",
  "photoURL": "https://storage.../sighting1.jpg",
  "reportedBy": "user789",
  "createdAt": "2024-01-16T09:05:00Z"
}
```

**Security Rules**:
- Read: Public
- Create: Authenticated users
- Update/Delete: Not allowed (immutable)

### FCM Tokens Collection
**Path**: `/fcmTokens/{userId}`

```json
{
  "token": "fcm_device_token",
  "location": {
    "latitude": 37.7749,
    "longitude": -122.4194
  },
  "geohash": "9q8yy",
  "updatedAt": "2024-01-15T12:00:00Z"
}
```

**Security Rules**:
- Read/Write: Owner only

## Cloud Functions

### onLostPostCreated
**Trigger**: Firestore onCreate `/lostPosts/{postId}`

**Purpose**: Send push notifications to nearby users

**Algorithm**:
1. Extract location and radius from post
2. Generate geohash query bounds
3. Query FCM tokens within bounds
4. Filter by exact distance
5. Send multicast FCM message

### onSightingCreated
**Trigger**: Firestore onCreate `/lostPosts/{postId}/sightings/{sightingId}`

**Purpose**: Notify post owner of sighting

**Flow**:
1. Get parent lost post
2. Extract owner user ID
3. Fetch owner's FCM token
4. Send push notification

### updateUserLocation (Callable)
**Input**:
```json
{
  "latitude": 37.7749,
  "longitude": -122.4194
}
```

**Output**:
```json
{
  "success": true
}
```

**Purpose**: Update user's location and geohash for geoqueries

### storeFCMToken (Callable)
**Input**:
```json
{
  "token": "fcm_device_token"
}
```

**Output**:
```json
{
  "success": true
}
```

**Purpose**: Store user's FCM token for push notifications

### cleanupOldPosts (Scheduled)
**Schedule**: Every 24 hours

**Purpose**: Delete resolved posts older than 30 days

## Cloud Storage

### Structure
```
/pets/{userId}/{petId}/{filename}
/lostPosts/{postId}/{filename}
/foundPosts/{postId}/{filename}
/sightings/{sightingId}/{filename}
```

### Security Rules
- Read: Public
- Write: Authenticated users, max 5MB, images only

### Upload Example
```swift
let storageRef = Storage.storage().reference()
let photoRef = storageRef.child("lostPosts/\(postId)/\(UUID().uuidString).jpg")

let metadata = StorageMetadata()
metadata.contentType = "image/jpeg"

let uploadTask = photoRef.putData(imageData, metadata: metadata)
let downloadURL = try await uploadTask.downloadURL()
```

## External APIs

### FDA OpenFDA API

**Endpoint**: `https://api.fda.gov/animal/event.json`

**Query Parameters**:
- `search`: Filter query
- `limit`: Number of results (default 100)
- `sort`: Sort field and direction

**Example Request**:
```
GET https://api.fda.gov/animal/event.json?
    search=serious_ae_count:[1 TO *]&
    limit=100&
    sort=receivedate:desc
```

**Response**:
```json
{
  "meta": {
    "disclaimer": "...",
    "terms": "...",
    "last_updated": "2024-01-15"
  },
  "results": [
    {
      "safetyreportid": "12345",
      "receivedate": "20240115",
      "drug": [
        {
          "brand_name": "Pet Food Brand",
          "manufacturer": {
            "name": "Company Name"
          }
        }
      ],
      "reaction": [
        {
          "veddra_term_name": "Vomiting"
        }
      ],
      "animal": {
        "species": "Dog"
      }
    }
  ]
}
```

**Rate Limits**:
- 240 requests per minute
- 120,000 requests per day

**Error Handling**:
- 404: Not found
- 429: Rate limit exceeded
- 500: Server error

## Push Notifications

### Payload Structure

**Lost Pet Alert**:
```json
{
  "notification": {
    "title": "🚨 Lost Pet Alert Nearby",
    "body": "Buddy was last seen near San Francisco, CA"
  },
  "data": {
    "type": "lostPet",
    "postId": "post123",
    "petName": "Buddy"
  }
}
```

**Sighting Alert**:
```json
{
  "notification": {
    "title": "👀 New Sighting Reported",
    "body": "Someone reported seeing Buddy near Golden Gate Park"
  },
  "data": {
    "type": "sighting",
    "postId": "post123",
    "sightingId": "sighting123"
  }
}
```

## Error Handling

### Error Codes

| Code | Description |
|------|-------------|
| `auth/invalid-credential` | Invalid email/password |
| `auth/user-not-found` | User does not exist |
| `auth/email-already-in-use` | Email already registered |
| `permission-denied` | Insufficient permissions |
| `not-found` | Document not found |
| `already-exists` | Document already exists |
| `failed-precondition` | Operation precondition failed |
| `unauthenticated` | User not authenticated |

### Error Response
```swift
do {
    try await FirebaseService.shared.createLostPost(post)
} catch let error as NSError {
    if error.domain == "FIRFirestoreErrorDomain" {
        switch error.code {
        case 7: // Permission denied
            print("Permission denied")
        default:
            print("Firestore error: \(error)")
        }
    }
}
```

## Best Practices

### Geoqueries
1. Always include geohash in location documents
2. Use appropriate radius for queries
3. Filter results by exact distance
4. Cache query bounds for reuse

### Real-time Updates
```swift
let listener = db.collection("lostPosts")
    .whereField("status", isEqualTo: "active")
    .addSnapshotListener { snapshot, error in
        guard let documents = snapshot?.documents else { return }
        // Update UI
    }
```

### Batch Operations
```swift
let batch = db.batch()
batch.updateData(["status": "resolved"], forDocument: postRef)
batch.deleteDocument(sightingRef)
try await batch.commit()
```

### Pagination
```swift
let query = db.collection("lostPosts")
    .limit(to: 20)
    .start(afterDocument: lastDocument)
```

## Rate Limits

### Firebase
- Firestore: 1 write/second per document
- Storage: 1 upload/second per connection
- FCM: 1000 messages/second per project

### Recommendations
- Implement exponential backoff
- Cache frequently accessed data
- Use batch operations where possible

## Monitoring

### Cloud Functions Logs
```bash
firebase functions:log
```

### Firestore Usage
- Monitor in Firebase Console
- Set up billing alerts
- Optimize queries and indexes

## Testing

### Emulator Suite
```bash
firebase emulators:start
```

**Emulator URLs**:
- Firestore: localhost:8080
- Auth: localhost:9099
- Functions: localhost:5001
- Storage: localhost:9199

### Integration Tests
```swift
let app = FirebaseApp.configure(options: testOptions)
let db = Firestore.firestore(app: app)
// Run tests
```

## Support

For API issues:
- Check Firebase Console logs
- Review security rules
- Verify indexes
- Contact support@petparent.app
