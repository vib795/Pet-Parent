# PetParent iOS App 🐾

A production-quality iOS app for pet parents featuring lost pet alerts, vet reminders, food safety recalls, and more.

## Features

### 🚨 Lost & Found Alerts
- Post lost or found pet alerts with geofencing
- Generate printable PDF posters with QR codes
- Report sightings with location and photos
- Real-time push notifications for nearby alerts
- Interactive map and list views

### 💉 Vet Reminders
- Smart reminder scheduling for vaccinations, medications, and appointments
- Pre-built templates for common pet care schedules
- Local push notifications with snooze and mark-done
- Calendar-style view of upcoming reminders
- Unlimited reminders on Family Plan

### 🍖 Pet Food Safety Alerts
- Automatic recall monitoring via FDA official API
- Daily background refresh for new recalls
- Smart matching against your pet's food brands
- Push notifications for potentially affected products
- Detailed recall information and recommendations

### 💳 Subscription (StoreKit 2)
- **Family Plan**: $3.99/month
  - Unlimited reminders (vs. 10 on free tier)
  - Extended alert radius (up to 50 miles vs. 5 miles)
  - Premium poster templates
  - Multi-pet and household member support
- Secure payment via Apple's StoreKit 2
- Restore purchases across devices

### 🏥 Vet Referral Directory
- Location-based vet search
- Call, directions, and appointment requests
- Lead capture for referral revenue

## Tech Stack

- **iOS 17+** with Swift 5.9+
- **SwiftUI** + MVVM architecture
- **SwiftData** for local persistence
- **StoreKit 2** for subscriptions
- **MapKit** for location features
- **PDFKit** for poster generation
- **UNUserNotificationCenter** for local notifications
- **BGTaskScheduler** for background refresh
- **Firebase** (Auth, Firestore, Cloud Functions, FCM) for backend
- **async/await** networking
- **GitHub Actions** CI/CD

## Quick Start

### Prerequisites
- Xcode 15.0+
- iOS 17.0+ device or simulator
- CocoaPods or Swift Package Manager
- Firebase account (for backend features)

### Local Development (Mock Mode)

The app works locally without Firebase setup using mock data:

```bash
cd ios/PetParentApp
open PetParentApp.xcodeproj
# Build and run (Cmd+R)
```

### Full Setup with Firebase

See [docs/SETUP.md](docs/SETUP.md) for complete setup instructions.

## Project Structure

```
Pet-Parent/
├── ios/PetParentApp/          # iOS application
│   ├── PetParentApp/          # Main app code
│   │   ├── App/               # App entry point
│   │   ├── Models/            # SwiftData models
│   │   ├── ViewModels/        # MVVM view models
│   │   ├── Views/             # SwiftUI views
│   │   ├── Services/          # Business logic services
│   │   ├── Utilities/         # Helper utilities
│   │   └── Resources/         # Assets, localization
│   ├── PetParentAppTests/     # Unit tests
│   └── PetParentAppUITests/   # UI tests
├── backend/                   # Firebase backend
│   ├── functions/             # Cloud Functions
│   ├── firestore/             # Firestore rules & indexes
│   └── storage/               # Storage rules
├── docs/                      # Documentation
│   ├── SETUP.md              # Setup instructions
│   ├── ARCHITECTURE.md       # Technical architecture
│   ├── API.md                # API documentation
│   └── APPSTORE.md           # App Store submission guide
└── .github/workflows/         # CI/CD pipelines
```

## Running Tests

```bash
cd ios/PetParentApp
xcodebuild test -scheme PetParentApp -destination 'platform=iOS Simulator,name=iPhone 15'
```

## CI/CD

GitHub Actions automatically:
- Builds the app on every PR
- Runs unit and UI tests
- Runs SwiftLint for code quality
- Generates test coverage reports

## Privacy & Security

- Minimal PII storage
- End-to-end encryption for sensitive data
- GDPR-compliant data deletion
- Privacy Manifest included
- No ad tracking
- Open source for transparency

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## License

MIT License - See [LICENSE](LICENSE) for details.

## Support

- Documentation: [docs/](docs/)
- Issues: [GitHub Issues](https://github.com/yourusername/Pet-Parent/issues)
- Email: support@petparent.app

## Roadmap

- [ ] Apple Watch companion app
- [ ] Widgets for quick actions
- [ ] Siri shortcuts integration
- [ ] Multi-language support
- [ ] Pet health tracking
- [ ] Community features

---

Made with ❤️ for pet parents everywhere
