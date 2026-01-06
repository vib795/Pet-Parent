# PetParent Project Structure & Build Instructions

## Complete Directory Structure

```
Pet-Parent/
├── README.md                          # Main project documentation
├── LICENSE                            # MIT License
├── CONTRIBUTING.md                    # Contribution guidelines
│
├── .github/
│   └── workflows/
│       └── ios-ci.yml                # GitHub Actions CI/CD pipeline
│
├── .swiftlint.yml                    # SwiftLint configuration
├── .swiftformat                      # SwiftFormat configuration
│
├── scripts/
│   └── build.sh                      # Build automation script
│
├── docs/
│   ├── SETUP.md                      # Detailed setup guide
│   ├── ARCHITECTURE.md               # Technical architecture docs
│   ├── API.md                        # API documentation
│   ├── APPSTORE.md                   # App Store submission guide
│   └── PROJECT_STRUCTURE.md          # This file
│
├── ios/PetParentApp/                 # iOS application
│   ├── Package.swift                 # Swift Package Manager manifest
│   ├── PetParentApp/                 # Main app source
│   │   ├── App/
│   │   │   ├── PetParentApp.swift            # App entry point
│   │   │   └── ContentView.swift             # Root view
│   │   │
│   │   ├── Models/
│   │   │   ├── Pet.swift                     # Pet entity
│   │   │   ├── Reminder.swift                # Reminder entity
│   │   │   ├── RecallItem.swift              # Recall data
│   │   │   └── LostPost.swift                # Lost/found posts
│   │   │
│   │   ├── Services/
│   │   │   ├── NotificationManager.swift     # Notifications
│   │   │   ├── SubscriptionManager.swift     # StoreKit 2
│   │   │   ├── BackgroundTaskManager.swift   # Background tasks
│   │   │   ├── RecallService.swift           # FDA API
│   │   │   ├── FirebaseService.swift         # Firebase integration
│   │   │   └── PosterGenerator.swift         # PDF generation
│   │   │
│   │   ├── Views/
│   │   │   ├── Home/
│   │   │   │   └── HomeView.swift
│   │   │   ├── Onboarding/
│   │   │   │   └── OnboardingView.swift
│   │   │   ├── Pet/
│   │   │   │   └── AddPetView.swift
│   │   │   ├── Reminders/
│   │   │   │   ├── RemindersView.swift
│   │   │   │   └── AddReminderView.swift
│   │   │   ├── LostFound/
│   │   │   │   ├── LostFoundView.swift
│   │   │   │   ├── CreateLostPostView.swift
│   │   │   │   └── CreateFoundPostView.swift
│   │   │   ├── Safety/
│   │   │   │   ├── SafetyView.swift
│   │   │   │   ├── AddPetFoodView.swift
│   │   │   │   └── RecallDetailView.swift
│   │   │   ├── Account/
│   │   │   │   ├── AccountView.swift
│   │   │   │   ├── SettingsView.swift
│   │   │   │   └── VetReferralView.swift
│   │   │   └── Subscription/
│   │   │       └── PaywallView.swift
│   │   │
│   │   ├── Utilities/
│   │   │   └── Theme.swift                   # Design system
│   │   │
│   │   ├── Info.plist                        # App configuration
│   │   ├── PetParentApp.entitlements         # App capabilities
│   │   └── PrivacyInfo.xcprivacy            # Privacy manifest
│   │
│   ├── PetParentAppTests/                    # Unit tests
│   │   ├── RecallMatchingTests.swift
│   │   ├── ReminderTests.swift
│   │   ├── SubscriptionTests.swift
│   │   └── PosterGeneratorTests.swift
│   │
│   └── PetParentAppUITests/                  # UI tests
│       ├── OnboardingUITests.swift
│       ├── ReminderUITests.swift
│       └── LostPetUITests.swift
│
└── backend/                                   # Firebase backend
    ├── firebase.json                         # Firebase config
    ├── firestore/
    │   ├── firestore.rules                   # Security rules
    │   └── firestore.indexes.json            # Database indexes
    ├── storage/
    │   └── storage.rules                     # Storage security
    └── functions/
        ├── package.json                      # Node dependencies
        └── index.js                          # Cloud Functions
```

## Creating the Xcode Project

Since `.xcodeproj` files are complex binary/XML formats, you'll need to create the Xcode project manually. Here's how:

### Method 1: Create New Xcode Project (Recommended)

1. **Open Xcode**
   ```bash
   open -a Xcode
   ```

2. **Create New Project**
   - File → New → Project
   - Choose "iOS" → "App"
   - Click "Next"

3. **Configure Project**
   - Product Name: `PetParentApp`
   - Team: Select your team
   - Organization Identifier: `com.yourcompany`
   - Bundle Identifier: `com.yourcompany.petparent`
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Storage: **SwiftData**
   - Include Tests: ✓
   - Click "Next"

4. **Save Location**
   - Navigate to: `Pet-Parent/ios/`
   - Replace the generated `PetParentApp` folder
   - Click "Create"

5. **Copy Source Files**
   ```bash
   # The source files are already in the correct location
   # Just make sure they're added to the Xcode project
   ```

6. **Add Files to Xcode**
   - Right-click on `PetParentApp` folder in Xcode
   - Add Files to "PetParentApp"...
   - Select all Swift files in the repo
   - Ensure "Copy items if needed" is UNCHECKED
   - Click "Add"

7. **Configure Project Settings**

   **General Tab:**
   - Display Name: `PetParent`
   - Bundle Identifier: `com.yourcompany.petparent`
   - Version: `1.0.0`
   - Build: `1`
   - Deployment Target: `iOS 17.0`

   **Signing & Capabilities:**
   - Automatically manage signing: ✓
   - Team: Select your team
   - Add Capability: Push Notifications
   - Add Capability: Background Modes
     - Background fetch: ✓
     - Remote notifications: ✓
   - Add Capability: App Groups
     - Group: `group.com.petparent.app`

   **Build Settings:**
   - Swift Language Version: `Swift 5`
   - Enable SwiftUI: `Yes`

8. **Add Package Dependencies**
   - File → Add Packages...
   - Enter: `https://github.com/firebase/firebase-ios-sdk`
   - Dependency Rule: Up to Next Major Version `10.20.0`
   - Add to Project: `PetParentApp`
   - Select packages:
     - FirebaseAuth
     - FirebaseFirestore
     - FirebaseStorage
     - FirebaseMessaging
   - Click "Add Package"

9. **Configure Info.plist**
   - The Info.plist file is already in the repo
   - Verify all usage descriptions are present

10. **Add Entitlements**
    - Project navigator → Select target
    - Signing & Capabilities → + Capability
    - The .entitlements file is already configured

### Method 2: Use Swift Package Manager

Alternatively, build using SPM directly:

```bash
cd ios/PetParentApp
swift build
swift test
```

Note: This creates a library, not a full iOS app bundle.

## Building the Project

### Using Xcode

1. **Open project**:
   ```bash
   cd ios/PetParentApp
   open PetParentApp.xcodeproj
   ```

2. **Select simulator**: iPhone 15 (or your device)

3. **Build**: `⌘ + B`

4. **Run**: `⌘ + R`

### Using Command Line

```bash
cd ios/PetParentApp

# Build
xcodebuild build \
  -scheme PetParentApp \
  -destination 'platform=iOS Simulator,name=iPhone 15'

# Test
xcodebuild test \
  -scheme PetParentApp \
  -destination 'platform=iOS Simulator,name=iPhone 15'
```

### Using Build Script

```bash
# From project root
./scripts/build.sh all
```

## Common Build Issues

### Issue: "No such module 'FirebaseAuth'"

**Solution**: Add Firebase SDK via SPM (see step 8 above)

### Issue: "Command SwiftLint not found"

**Solution**:
```bash
brew install swiftlint
```

### Issue: "Missing GoogleService-Info.plist"

**Solution**: Either:
1. Add real `GoogleService-Info.plist` from Firebase Console
2. Run in mock mode (app will auto-detect and use mock backend)

### Issue: Build fails with signing errors

**Solution**:
1. Select your team in Signing & Capabilities
2. Or disable signing for simulator builds:
   ```bash
   CODE_SIGN_IDENTITY="" CODE_SIGNING_REQUIRED=NO
   ```

## Running Tests

### Unit Tests
```bash
xcodebuild test \
  -scheme PetParentApp \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  -only-testing:PetParentAppTests
```

### UI Tests
```bash
xcodebuild test \
  -scheme PetParentApp \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  -only-testing:PetParentAppUITests
```

### With Coverage
```bash
xcodebuild test \
  -scheme PetParentApp \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  -enableCodeCoverage YES
```

## Code Quality

### SwiftLint
```bash
cd ios/PetParentApp
swiftlint
swiftlint --fix  # Auto-fix issues
```

### SwiftFormat
```bash
swiftformat ios/PetParentApp/PetParentApp
```

## Firebase Backend Setup

See [SETUP.md](SETUP.md#3-firebase-backend-setup) for detailed Firebase configuration.

**Quick start**:
```bash
cd backend

# Install Firebase CLI
npm install -g firebase-tools

# Login
firebase login

# Initialize
firebase init

# Deploy
firebase deploy
```

## Environment Modes

### Mock Mode (Default)
- No Firebase required
- Mock data for all features
- Perfect for local development

### Firebase Mode
- Requires `GoogleService-Info.plist`
- Real backend integration
- Requires Firebase project

## CI/CD

GitHub Actions automatically:
- Builds on every push
- Runs tests
- Runs SwiftLint
- Generates coverage reports

See `.github/workflows/ios-ci.yml`

## Deployment

See [APPSTORE.md](APPSTORE.md) for complete App Store submission guide.

## Troubleshooting

### Build Errors

1. **Clean build folder**: `⌘ + Shift + K`
2. **Delete derived data**:
   ```bash
   rm -rf ~/Library/Developer/Xcode/DerivedData
   ```
3. **Reset package caches**:
   ```bash
   rm -rf ~/Library/Caches/org.swift.swiftpm
   ```

### Runtime Errors

Check console logs in Xcode for detailed error messages.

### Firebase Issues

Start Firebase emulators for local testing:
```bash
cd backend
firebase emulators:start
```

## Next Steps

1. ✅ Create Xcode project (follow steps above)
2. ✅ Build and run app
3. ⬜ Set up Firebase (optional)
4. ⬜ Configure StoreKit for testing
5. ⬜ Add your own features!

## Resources

- [Xcode Documentation](https://developer.apple.com/documentation/xcode)
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui)
- [SwiftData Documentation](https://developer.apple.com/documentation/swiftdata)
- [Firebase iOS Documentation](https://firebase.google.com/docs/ios/setup)

## Support

Need help? Check:
- [SETUP.md](SETUP.md) - Setup instructions
- [ARCHITECTURE.md](ARCHITECTURE.md) - Technical details
- [GitHub Issues](https://github.com/yourusername/Pet-Parent/issues)
- Email: support@petparent.app
