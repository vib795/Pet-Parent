# PetParent Setup Guide

This guide will help you set up the PetParent iOS app for local development and production deployment.

## Prerequisites

- macOS 13.0 or later
- Xcode 15.0 or later
- iOS 17.0+ device or simulator
- CocoaPods or Swift Package Manager
- Node.js 18+ (for Firebase Functions)
- Firebase CLI (`npm install -g firebase-tools`)
- Apple Developer Account (for deployment)

## Quick Start (Mock Mode)

The app can run locally without Firebase setup using mock data:

```bash
cd ios/PetParentApp
open PetParentApp.xcodeproj
# Build and run (⌘+R)
```

The app will automatically detect that Firebase is not configured and use the mock backend.

## Full Setup with Firebase

### 1. Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project named "PetParent"
3. Enable the following services:
   - **Authentication** (Email/Password and Apple Sign-In)
   - **Cloud Firestore** (Native mode)
   - **Cloud Functions**
   - **Cloud Storage**
   - **Cloud Messaging (FCM)**

### 2. iOS App Configuration

1. In Firebase Console, add an iOS app:
   - Bundle ID: `com.yourcompany.petparent` (update as needed)
   - Download `GoogleService-Info.plist`

2. Add `GoogleService-Info.plist` to your Xcode project:
   ```bash
   cp GoogleService-Info.plist ios/PetParentApp/PetParentApp/
   ```

3. Install Firebase SDK:

   **Option A: Swift Package Manager (Recommended)**
   ```
   In Xcode:
   File → Add Packages
   Enter: https://github.com/firebase/firebase-ios-sdk
   Select: FirebaseAuth, FirebaseFirestore, FirebaseStorage, FirebaseMessaging
   ```

   **Option B: CocoaPods**
   ```bash
   cd ios/PetParentApp
   pod init
   # Edit Podfile to add Firebase pods
   pod install
   open PetParentApp.xcworkspace
   ```

### 3. Firebase Backend Setup

1. Login to Firebase CLI:
   ```bash
   firebase login
   ```

2. Initialize Firebase in the backend directory:
   ```bash
   cd backend
   firebase init
   # Select your Firebase project
   # Choose: Firestore, Functions, Storage
   ```

3. Deploy Firestore security rules and indexes:
   ```bash
   firebase deploy --only firestore:rules
   firebase deploy --only firestore:indexes
   firebase deploy --only storage:rules
   ```

4. Install and deploy Cloud Functions:
   ```bash
   cd functions
   npm install
   cd ..
   firebase deploy --only functions
   ```

### 4. Enable Apple Push Notifications

1. In Apple Developer Portal:
   - Go to Certificates, Identifiers & Profiles
   - Select your App ID
   - Enable Push Notifications
   - Generate APNs Auth Key

2. In Firebase Console:
   - Go to Project Settings → Cloud Messaging
   - Upload your APNs Auth Key (.p8 file)
   - Enter Team ID and Key ID

### 5. Configure StoreKit

1. Create subscription products in App Store Connect:
   - Product ID: `com.petparent.family.monthly`
   - Type: Auto-Renewable Subscription
   - Price: $3.99/month

2. Create StoreKit Configuration file for testing:
   ```bash
   In Xcode:
   File → New → File → StoreKit Configuration File
   Add your subscription product
   ```

3. Update `SubscriptionManager.swift` with your product IDs if different.

### 6. Configure Background Tasks

Background tasks are already configured in `Info.plist`. To test:

```bash
# In Terminal while app is running in simulator:
e -l objc -- (void)[[BGTaskScheduler sharedScheduler] _simulateLaunchForTaskWithIdentifier:@"com.petparent.recallcheck"]
```

### 7. Environment Variables

Create a `.env` file for configuration (do not commit):

```bash
# ios/PetParentApp/.env
USE_MOCK_BACKEND=0
FDA_API_KEY=optional
```

## Local Development with Firebase Emulators

Run Firebase services locally:

```bash
cd backend
firebase emulators:start
```

This starts:
- Firestore Emulator: http://localhost:8080
- Auth Emulator: http://localhost:9099
- Functions Emulator: http://localhost:5001
- Storage Emulator: http://localhost:9199
- Emulator UI: http://localhost:4000

Update `FirebaseService.swift` to use emulators in debug mode:

```swift
#if DEBUG
let settings = Firestore.firestore().settings
settings.host = "localhost:8080"
settings.isSSLEnabled = false
Firestore.firestore().settings = settings
#endif
```

## Running Tests

### Unit Tests
```bash
cd ios/PetParentApp
xcodebuild test \
  -scheme PetParentApp \
  -destination 'platform=iOS Simulator,name=iPhone 15'
```

### UI Tests
```bash
xcodebuild test \
  -scheme PetParentApp \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  -only-testing:PetParentAppUITests
```

### With Code Coverage
```bash
xcodebuild test \
  -scheme PetParentApp \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  -enableCodeCoverage YES
```

## Troubleshooting

### Firebase Not Configured Error
- Ensure `GoogleService-Info.plist` is in the project
- Clean build folder (⌘+Shift+K)
- Check Bundle ID matches Firebase iOS app

### Background Tasks Not Running
- Enable Background Modes in Capabilities
- Check `Info.plist` for BGTaskSchedulerPermittedIdentifiers
- Test using simulator launch command

### Push Notifications Not Received
- Ensure APNs certificate/key is uploaded to Firebase
- Check device token is being stored in Firestore
- Test on real device (push doesn't work on simulator)

### StoreKit Errors
- Ensure you're signed in with a Sandbox Apple ID
- Check StoreKit Configuration file is selected in scheme
- Clear transaction history in Settings

## Next Steps

- Review [ARCHITECTURE.md](ARCHITECTURE.md) for codebase structure
- Read [API.md](API.md) for backend API documentation
- Check [APPSTORE.md](APPSTORE.md) for submission guidelines
- Review [CONTRIBUTING.md](../CONTRIBUTING.md) for development guidelines

## Support

- GitHub Issues: https://github.com/yourusername/Pet-Parent/issues
- Email: support@petparent.app
- Documentation: https://petparent.app/docs
