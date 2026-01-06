# PetParent Firebase Backend

This directory contains the Firebase backend configuration for the PetParent iOS app.

## Overview

The backend provides:
- **Authentication** - User sign-up/sign-in
- **Firestore Database** - Lost/found posts, sightings
- **Cloud Storage** - Pet photos, posters
- **Cloud Functions** - Geofenced notifications, background jobs
- **Cloud Messaging** - Push notifications

## Project Structure

```
backend/
├── firebase.json              # Firebase configuration
├── firestore/
│   ├── firestore.rules       # Security rules
│   └── firestore.indexes.json # Database indexes
├── storage/
│   └── storage.rules         # Storage security rules
└── functions/
    ├── package.json          # Node.js dependencies
    └── index.js              # Cloud Functions code
```

## Prerequisites

- Node.js 18+
- Firebase CLI: `npm install -g firebase-tools`
- Firebase account

## Setup

### 1. Install Firebase CLI

```bash
npm install -g firebase-tools
```

### 2. Login to Firebase

```bash
firebase login
```

### 3. Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Name: "PetParent" (or your preferred name)
4. Follow the setup wizard

### 4. Initialize Firebase

```bash
cd backend
firebase init

# Select:
# - Firestore
# - Functions
# - Storage

# When prompted:
# - Use existing project: Select your PetParent project
# - Firestore rules: firestore/firestore.rules
# - Firestore indexes: firestore/firestore.indexes.json
# - Functions language: JavaScript
# - Functions directory: functions
# - Install dependencies: Yes
# - Storage rules: storage/storage.rules
```

### 5. Install Dependencies

```bash
cd functions
npm install
cd ..
```

## Development

### Local Emulators

Run Firebase services locally:

```bash
firebase emulators:start
```

This starts:
- **Firestore**: http://localhost:8080
- **Auth**: http://localhost:9099
- **Functions**: http://localhost:5001
- **Storage**: http://localhost:9199
- **Emulator UI**: http://localhost:4000

### Test with iOS App

Configure the iOS app to use emulators:

```swift
#if DEBUG
// In FirebaseService.swift
let settings = Firestore.firestore().settings
settings.host = "localhost:8080"
settings.isSSLEnabled = false
Firestore.firestore().settings = settings
#endif
```

## Deployment

### Deploy All

```bash
firebase deploy
```

### Deploy Specific Components

```bash
# Firestore rules only
firebase deploy --only firestore:rules

# Firestore indexes only
firebase deploy --only firestore:indexes

# Cloud Functions only
firebase deploy --only functions

# Storage rules only
firebase deploy --only storage:rules
```

## Cloud Functions

### Available Functions

1. **onLostPostCreated** (Firestore Trigger)
   - Triggered when lost post is created
   - Sends push notifications to nearby users
   - Uses GeoFire for geospatial queries

2. **onSightingCreated** (Firestore Trigger)
   - Triggered when sighting is reported
   - Notifies post owner

3. **updateUserLocation** (Callable)
   - Updates user location for geoqueries
   - Stores geohash

4. **storeFCMToken** (Callable)
   - Stores FCM token for push notifications

5. **cleanupOldPosts** (Scheduled)
   - Runs daily
   - Deletes resolved posts older than 30 days

### Testing Functions

```bash
# Invoke a callable function
firebase functions:shell

# In the shell:
updateUserLocation({latitude: 37.7749, longitude: -122.4194})
```

### View Logs

```bash
firebase functions:log
```

## Firestore Database

### Collections

- `/users/{userId}` - User profiles
- `/lostPosts/{postId}` - Lost pet posts
- `/foundPosts/{postId}` - Found pet posts
- `/lostPosts/{postId}/sightings/{sightingId}` - Sighting reports
- `/fcmTokens/{userId}` - FCM device tokens

### Security Rules

Rules ensure:
- Only authenticated users can write
- Users can only edit their own data
- Posts are publicly readable
- Sightings are immutable

Test rules:
```bash
firebase emulators:start --only firestore
# Visit http://localhost:4000/firestore for Rules Playground
```

### Indexes

Required indexes are defined in `firestore.indexes.json`:
- `(status, lastSeenDate)` - For querying active posts
- `(status, species, lastSeenDate)` - For filtering by species

Deploy indexes:
```bash
firebase deploy --only firestore:indexes
```

## Cloud Storage

### Bucket Structure

```
/pets/{userId}/{petId}/photo.jpg
/lostPosts/{postId}/photo1.jpg
/lostPosts/{postId}/photo2.jpg
/foundPosts/{postId}/photo.jpg
/sightings/{sightingId}/photo.jpg
```

### Security Rules

- All files publicly readable
- Only authenticated users can write
- Max file size: 5MB
- Only image files allowed

## Push Notifications

### Setup

1. Generate APNs Auth Key in Apple Developer Portal
2. Upload to Firebase Console:
   - Project Settings → Cloud Messaging
   - Upload APNs Auth Key (.p8)
   - Enter Team ID and Key ID

### Sending Notifications

Handled automatically by Cloud Functions:
- Lost post → Nearby users notified
- Sighting → Post owner notified

## Monitoring

### Firebase Console

Monitor in real-time:
- Database usage: https://console.firebase.google.com/
- Functions logs
- Storage usage
- Authentication activity

### Alerts

Set up alerts for:
- High database reads/writes
- Function errors
- Storage quota exceeded

## Cost Management

### Free Tier Limits

- **Firestore**: 50K reads, 20K writes per day
- **Functions**: 125K invocations per month
- **Storage**: 5GB
- **Auth**: Unlimited

### Optimization Tips

- Use Firestore indexes wisely
- Cache frequently accessed data
- Batch operations when possible
- Delete old data (automated via cleanupOldPosts)

## Security

### Best Practices

- ✅ Use security rules to protect data
- ✅ Validate input in Cloud Functions
- ✅ Use Firebase App Check (optional)
- ✅ Enable audit logging
- ✅ Rotate service account keys

### Service Account

Protect your service account key:
```bash
# Never commit to git
echo "service-account.json" >> .gitignore
```

## Troubleshooting

### "Permission denied" errors
- Check Firestore security rules
- Verify user is authenticated
- Test in emulator Rules Playground

### Functions not triggering
- Check function logs: `firebase functions:log`
- Verify trigger configuration
- Check function region matches database region

### Storage upload fails
- Check storage rules
- Verify file size < 5MB
- Ensure file is an image

### Geoqueries not working
- Install geofire-common: `npm install geofire-common`
- Verify geohash is stored
- Check radius calculation

## Resources

- [Firebase Documentation](https://firebase.google.com/docs)
- [Firestore Documentation](https://firebase.google.com/docs/firestore)
- [Cloud Functions Documentation](https://firebase.google.com/docs/functions)
- [GeoFire Documentation](https://github.com/firebase/geofire-js)

## Support

For backend issues:
- Check Firebase Console logs
- Review security rules
- Test with emulators
- Contact: support@petparent.app
