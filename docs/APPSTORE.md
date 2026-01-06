# App Store Submission Guide

This guide covers the requirements and steps for submitting PetParent to the Apple App Store.

## Pre-Submission Checklist

### 1. App Store Connect Setup

- [ ] Create App Store Connect account
- [ ] Add app listing with unique Bundle ID
- [ ] Configure app metadata
- [ ] Set up pricing and availability
- [ ] Create app subscription group
- [ ] Add subscription product ($3.99/month Family Plan)

### 2. App Store Assets

**App Icon**
- [ ] 1024x1024 PNG (no transparency)
- [ ] All required sizes in Assets.xcassets

**Screenshots** (Required for iPhone and iPad)
- [ ] 6.7" iPhone (1290 x 2796 pixels) - iPhone 15 Pro Max
- [ ] 6.5" iPhone (1284 x 2778 pixels)
- [ ] 5.5" iPhone (1242 x 2208 pixels)
- [ ] 12.9" iPad Pro (2048 x 2732 pixels)
- Minimum: 3 screenshots, Maximum: 10

**App Previews** (Optional but recommended)
- [ ] 6.7" iPhone video preview
- [ ] 12.9" iPad Pro video preview
- Max duration: 30 seconds
- Format: M4V, MP4, MOV

### 3. Metadata

**Required Information**:
```
App Name: PetParent
Subtitle: Lost Pet Alerts & Care Reminders
Category: Lifestyle
Secondary Category: Health & Fitness

Description:
PetParent is your all-in-one companion for pet care and safety. Get instant alerts about lost pets in your area, never miss a vet appointment with smart reminders, and stay informed about pet food recalls.

Features:
• Lost & Found Alerts - Post and receive notifications about lost and found pets in your area
• Smart Reminders - Schedule vaccinations, medications, and vet visits with recurring reminders
• Safety Alerts - Automatic pet food recall monitoring from official FDA sources
• Poster Generator - Create professional lost pet posters with QR codes
• Vet Directory - Find nearby veterinarians and request appointments
• Family Plan - Share pet care across household members with premium features

Keywords: pet, dog, cat, lost pet, vet, reminder, veterinarian, pet care, animal, safety

Support URL: https://petparent.app/support
Privacy Policy URL: https://petparent.app/privacy
```

### 4. Privacy & Permissions

**App Privacy Details** (to declare in App Store Connect):

| Data Type | Usage | Linked to User | Tracking |
|-----------|-------|----------------|----------|
| Location | App Functionality | Yes | No |
| Email Address | Account Creation | Yes | No |
| Phone Number | Contact Info (Optional) | Yes | No |
| Photos | Pet Identification | Yes | No |
| Name | Account Creation | Yes | No |

**Usage Descriptions** (already in Info.plist):
- [x] Location When In Use
- [x] Location Always
- [x] Camera
- [x] Photo Library
- [x] Photo Library Add
- [x] User Tracking (with disclaimer)

### 5. Age Rating

**Age Rating Quiz Answers**:
- Alcohol, Tobacco, or Drug Use or References: None
- Contests: None
- Gambling: None
- Horror/Fear Themes: None
- Mature/Suggestive Themes: None
- Medical/Treatment Information: Yes (Minor Medical/Treatment Information)
- Profanity or Crude Humor: None
- Sexual Content or Nudity: None
- Unrestricted Web Access: No
- Violence: None

**Result**: Rated 4+

### 6. In-App Purchases

**Subscription Configuration**:

```
Product ID: com.petparent.family.monthly
Reference Name: Family Plan Monthly
Subscription Duration: 1 month
Price: $3.99 (Tier 4)
Subscription Group: PetParent Subscriptions

Localized Description:
Unlock all premium features with the Family Plan:
• Unlimited reminders
• Extended 50-mile alert radius
• Premium poster templates
• Multiple pets and household sharing
• Priority support

Privacy Policy URL: https://petparent.app/privacy
```

### 7. Export Compliance

- [ ] Does your app use encryption? **YES**
- [ ] Does it use standard encryption? **YES**
- [ ] Is it exempt from regulations? **YES** (HTTPS only)

No additional documentation required for standard encryption.

### 8. Content Rights

- [ ] App contains, shows, or accesses third-party content: **YES**
- [ ] Third-party content: FDA recall data (public domain)
- [ ] Content rights: Public government data

## Build Preparation

### 1. Version & Build Number

Update in Xcode:
```
Version: 1.0.0
Build: 1
```

**Version numbering**:
- Major.Minor.Patch (e.g., 1.0.0)
- Increment build number for each submission

### 2. Build Configuration

Set build configuration to **Release**:
```
Product → Scheme → Edit Scheme → Run → Build Configuration: Release
```

### 3. Code Signing

**Requirements**:
- [ ] Apple Developer account ($99/year)
- [ ] Distribution certificate
- [ ] App Store provisioning profile

**Setup**:
1. Go to Signing & Capabilities in Xcode
2. Select your development team
3. Enable "Automatically manage signing"
4. Set provisioning profile to "App Store"

### 4. Archive Build

```
1. Select "Any iOS Device" as destination
2. Product → Archive
3. Wait for archive to complete
4. Organizer window opens automatically
```

### 5. Validate Archive

In Organizer:
```
1. Select your archive
2. Click "Validate App"
3. Choose distribution method: "App Store Connect"
4. Select signing options
5. Wait for validation
6. Fix any errors/warnings
```

### 6. Upload to App Store Connect

```
1. Click "Distribute App"
2. Choose "App Store Connect"
3. Select "Upload"
4. Choose signing method: "Automatically manage signing"
5. Review app information
6. Click "Upload"
7. Wait for "Upload Successful" message
```

## Post-Upload Steps

### 1. Process Build

Wait 10-30 minutes for build processing in App Store Connect.

### 2. Select Build

```
1. Go to App Store Connect
2. Select your app
3. Go to "App Store" tab
4. Click "+" next to "Build"
5. Select the uploaded build
```

### 3. Add Release Notes

```
What's New in Version 1.0.0:

• Lost & Found Alerts - Report and find lost pets in your area
• Smart Reminders - Never miss vet appointments or medications
• Safety First - Automatic pet food recall monitoring
• Beautiful Posters - Generate professional lost pet posters
• Find Vets - Locate nearby veterinary clinics
• Family Plan - Premium features for $3.99/month

This is our initial release! We'd love your feedback.
```

### 4. Submit for Review

```
1. Click "Add for Review"
2. Answer App Review questions:
   - Contact Information
   - Demo Account (if needed)
   - Notes for reviewer
3. Submit
```

### 5. App Review Information

**Demo Account** (create a test account):
```
Username: reviewer@petparent.app
Password: ReviewPassword123!

Instructions:
1. Complete onboarding
2. Add a test pet
3. Create a test reminder
4. View the Safety tab for recalls
5. Optionally upgrade to Family Plan (will not be charged in Sandbox)
```

**Notes for Reviewer**:
```
PetParent helps pet owners stay connected and informed.

Testing Notes:
- Background location is only used for nearby lost pet alerts when user opts in
- Push notifications can be tested by creating a lost pet post
- Food recall data is fetched from FDA's public API (https://api.fda.gov)
- Subscription can be tested using StoreKit sandbox
- Some features may show "No data" without real user content

Backend: Firebase (already configured)
Test Mode: Mock data enabled for review

Thank you for reviewing PetParent!
```

## Review Process

### Timeline
- **Average**: 1-3 days
- **First submission**: May take longer

### Common Rejection Reasons

**Performance**
- [ ] App crashes on launch
- [ ] App hangs or freezes
- [ ] Memory leaks

**Privacy**
- [ ] Missing usage descriptions
- [ ] Privacy Policy not accessible
- [ ] Excessive data collection

**Design**
- [ ] Incomplete features
- [ ] Poor user experience
- [ ] UI glitches

**Business**
- [ ] Subscription issues
- [ ] Misleading metadata
- [ ] Spam content

### Responding to Rejections

1. Read rejection reason carefully
2. Fix all mentioned issues
3. Test thoroughly
4. Resubmit with Resolution Center notes
5. Typical resolution: 1-2 days

## Post-Approval

### 1. Release Options

**Manual Release**:
- Control exact release time
- Coordinate with marketing

**Automatic Release**:
- Goes live immediately upon approval

### 2. Phased Release

Enable phased release (recommended for v1.0):
- Day 1: 1% of users
- Day 2: 2% of users
- Day 3: 5% of users
- Day 4: 10% of users
- Day 5: 20% of users
- Day 6: 50% of users
- Day 7: 100% of users

Allows you to catch critical bugs before full rollout.

### 3. Monitor Metrics

**App Store Connect Analytics**:
- Downloads
- Conversions
- Retention
- Crashes

**TestFlight**:
- Keep beta version for testing updates
- Recruit beta testers

## Updates & Maintenance

### Planning Updates

**Version numbering**:
- Bug fixes: 1.0.1
- Minor features: 1.1.0
- Major features: 2.0.0

**Update frequency**: Every 2-4 weeks recommended

### Update Checklist

- [ ] Increment version number
- [ ] Update "What's New" section
- [ ] Test all existing features
- [ ] Run full test suite
- [ ] Archive and upload
- [ ] Submit for review

## Legal Requirements

### Required Documents

1. **Privacy Policy** ✓
   - Data collection disclosure
   - Usage explanation
   - Third-party sharing (Firebase, FDA API)
   - User rights (access, deletion)

2. **Terms of Service** ✓
   - User responsibilities
   - Service availability
   - Liability limitations

3. **EULA** (Optional)
   - Standard Apple EULA is fine

### GDPR Compliance

- [ ] Data export functionality
- [ ] Data deletion functionality
- [ ] Clear consent mechanisms
- [ ] Privacy policy accessible in-app

### CCPA Compliance

- [ ] "Do Not Sell My Personal Information" (not applicable - we don't sell data)
- [ ] Data deletion requests
- [ ] Privacy policy disclosure

## Marketing

### App Store Optimization (ASO)

**Keywords Strategy**:
- Primary: pet, lost pet, pet care
- Secondary: dog, cat, vet, reminder
- Long-tail: pet food recall, lost dog alert

**A/B Testing**:
- Test different icons
- Try varied screenshots
- Experiment with descriptions

### Launch Strategy

1. **Pre-launch**:
   - Build email list
   - Social media teasers
   - Press kit

2. **Launch day**:
   - Email announcement
   - Social media posts
   - Press release

3. **Post-launch**:
   - Request reviews
   - Monitor feedback
   - Quick bug fixes

## Support Plan

### Crash Reporting
- Xcode Organizer
- Firebase Crashlytics (optional)
- Monitor daily during first week

### User Support
- Email: support@petparent.app
- Response time: < 24 hours
- FAQ page

### Review Management
- Respond to all reviews
- Thank positive reviews
- Help users with issues
- Fix bugs mentioned in reviews

## Checklist Summary

Before submission:
- [ ] All features working
- [ ] No crashes or bugs
- [ ] Tests passing
- [ ] Privacy manifest included
- [ ] All assets uploaded
- [ ] Metadata complete
- [ ] Demo account created
- [ ] Privacy policy live
- [ ] App Store screenshots
- [ ] Subscription configured

After approval:
- [ ] Monitor downloads
- [ ] Track crashes
- [ ] Respond to reviews
- [ ] Plan first update

## Resources

- [App Store Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- [App Store Connect Help](https://help.apple.com/app-store-connect/)
- [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)
- [StoreKit Documentation](https://developer.apple.com/documentation/storekit/)

## Questions?

Contact: support@petparent.app
