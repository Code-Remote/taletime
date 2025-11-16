# TaleTime v1.0.0 - Deployment Guide

**Version**: 1.0.0
**Target Platforms**: iOS 12.0+, Android 5.0+ (API 21+)
**Last Updated**: 2025-11-15

---

## 📋 Table of Contents
1. [Prerequisites](#prerequisites)
2. [Environment Setup](#environment-setup)
3. [Firebase Configuration](#firebase-configuration)
4. [iOS Deployment](#ios-deployment)
5. [Android Deployment](#android-deployment)
6. [Testing Deployment](#testing-deployment)
7. [Troubleshooting](#troubleshooting)

---

## 🔧 Prerequisites

### Required Software
- **Flutter SDK**: 3.x or higher
- **Dart SDK**: 3.x or higher
- **iOS Development**:
  - macOS 12.0 or higher
  - Xcode 14.0 or higher
  - CocoaPods 1.11 or higher
  - Valid Apple Developer Account ($99/year)
- **Android Development**:
  - Android Studio Arctic Fox or higher
  - Android SDK (API 21-33)
  - JDK 11 or higher
  - Valid Google Play Developer Account ($25 one-time)

### Verify Installation
```bash
# Check Flutter
flutter --version
flutter doctor -v

# Check Dart
dart --version

# Check iOS tools (macOS only)
xcode-select --version
pod --version

# Check Android tools
java -version
$ANDROID_HOME/tools/bin/sdkmanager --version
```

### Expected Output
```
Flutter 3.x.x • channel stable
Dart 3.x.x
Xcode 14.x
CocoaPods 1.11.x
Java 11.x.x
```

---

## 🌍 Environment Setup

### 1. Clone Repository
```bash
git clone <repository-url>
cd my-ralphy-proj
```

### 2. Install Dependencies
```bash
# Navigate to Flutter directory
cd flutter

# Get dependencies
flutter pub get

# Generate code
flutter pub run build_runner build --delete-conflicting-outputs
```

### 3. Verify Build
```bash
# Check for issues
flutter analyze

# Run tests
flutter test

# Expected: 0 errors, 329/378 tests passing
```

---

## 🔥 Firebase Configuration

TaleTime uses Firebase AI (Vertex AI) for character and story generation. Proper configuration is CRITICAL for app functionality.

### 1. Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Project name: "TaleTime" (or your choice)
4. Enable Google Analytics (optional)
5. Create project

### 2. Enable Vertex AI

1. In Firebase Console, go to "Build" > "Vertex AI in Firebase"
2. Click "Get started"
3. Upgrade to Blaze plan (pay-as-you-go)
   - **Note**: Required for AI services
   - Free tier available for testing
4. Enable Vertex AI API
5. Enable Imagen API (for image generation)

### 3. Configure iOS App

1. In Firebase Console, click "Add app" > iOS
2. Enter iOS bundle ID: `com.taletime.app`
3. Register app
4. Download `GoogleService-Info.plist`
5. Add to Xcode project:
   ```bash
   cp GoogleService-Info.plist ios/Runner/
   ```
6. Open `ios/Runner.xcworkspace` in Xcode
7. Drag `GoogleService-Info.plist` into Runner folder (check "Copy items if needed")

### 4. Configure Android App

1. In Firebase Console, click "Add app" > Android
2. Enter Android package name: `com.taletime.app`
3. Register app
4. Download `google-services.json`
5. Add to Android project:
   ```bash
   cp google-services.json android/app/
   ```

### 5. Verify Firebase Setup

```bash
# Test Firebase connection (iOS)
flutter run -d ios --release

# Test Firebase connection (Android)
flutter run -d android --release
```

Expected: App launches without Firebase errors in console.

### 6. Configure AI Models

The app uses these Firebase AI models:
- **Text Generation**: `gemini-1.5-flash`
- **Image Generation**: `imagen-3.0-generate-001` (NanoBanana)

No additional configuration required - models are accessed via Firebase SDK.

### 7. Set Up Billing Alerts (Recommended)

1. Go to Google Cloud Console > Billing
2. Set up budget alerts:
   - Alert at 50% of budget
   - Alert at 90% of budget
   - Alert at 100% of budget
3. Recommended starting budget: $50/month

### 8. API Quotas and Limits

Default quotas:
- **Gemini Flash**: 500 requests/day (free tier)
- **Imagen**: 100 images/day (free tier)

To increase:
1. Go to Google Cloud Console > IAM & Admin > Quotas
2. Search for "Vertex AI"
3. Request quota increase if needed

---

## 🍎 iOS Deployment

### Step 1: Xcode Configuration

1. **Open Project**:
   ```bash
   open ios/Runner.xcworkspace
   ```

2. **Set Bundle Identifier**:
   - Select "Runner" in project navigator
   - Change bundle identifier to: `com.taletime.app`

3. **Set Version and Build**:
   - Version: `1.0.0`
   - Build: `1`

4. **Set Deployment Target**:
   - iOS Deployment Target: `12.0`

5. **Configure Signing**:
   - Select your team
   - Enable "Automatically manage signing" (recommended)
   - Or manually configure with provisioning profile

### Step 2: App Icons and Assets

1. **Create App Icon**:
   - Design 1024x1024 PNG (no transparency)
   - Use [AppIcon.co](https://appicon.co/) to generate all sizes

2. **Add to Xcode**:
   - Open `ios/Runner/Assets.xcassets/AppIcon.appiconset`
   - Drag generated icons into appropriate slots

3. **Create Splash Screen** (Optional):
   - Design splash screen image
   - Add to `LaunchImage.imageset`

### Step 3: Update Info.plist

Edit `ios/Runner/Info.plist`:

```xml
<dict>
    <!-- App Name -->
    <key>CFBundleName</key>
    <string>TaleTime</string>
    <key>CFBundleDisplayName</key>
    <string>TaleTime</string>

    <!-- Privacy Descriptions -->
    <key>NSPhotoLibraryUsageDescription</key>
    <string>TaleTime needs access to save story images to your photo library</string>

    <!-- Supported Orientations (portrait only) -->
    <key>UISupportedInterfaceOrientations</key>
    <array>
        <string>UIInterfaceOrientationPortrait</string>
    </array>
</dict>
```

### Step 4: Build and Archive

1. **Clean Build Folder**:
   - Product > Clean Build Folder (⇧⌘K)

2. **Build for Release**:
   ```bash
   flutter build ios --release
   ```

3. **Archive in Xcode**:
   - Product > Scheme > Runner
   - Product > Destination > Any iOS Device
   - Product > Archive
   - Wait for archive to complete

4. **Validate Archive**:
   - In Organizer, select archive
   - Click "Validate App"
   - Fix any issues
   - Re-archive if needed

### Step 5: App Store Connect Setup

1. **Create App**:
   - Go to [App Store Connect](https://appstoreconnect.apple.com/)
   - Click "My Apps" > "+"
   - New App:
     - Platform: iOS
     - Name: TaleTime
     - Language: English
     - Bundle ID: com.taletime.app
     - SKU: taletime-ios-001

2. **App Information**:
   - Category: Education (Primary), Entertainment (Secondary)
   - Age Rating: 4+
   - Copyright: © 2025 TaleTime

3. **Pricing and Availability**:
   - Price: Free
   - Availability: All countries

4. **App Privacy**:
   - Data Collection: None
   - Privacy Policy URL: (if required)

5. **Screenshots** (Required sizes):
   - 6.5" Display (iPhone 14 Pro Max): 1290 x 2796
   - 5.5" Display (iPhone 8 Plus): 1242 x 2208
   - 12.9" Display (iPad Pro): 2048 x 2732

6. **App Description**:
   ```
   TaleTime - Interactive Stories for Kids

   Create magical, personalized stories with your child! TaleTime is an
   interactive storytelling app that lets children aged 3-12 become the
   hero of their own adventures.

   FEATURES:
   • Create unique characters with AI-generated images
   • Choose story settings and themes
   • Make decisions that shape the story
   • Enjoy age-appropriate content (3-5, 6-8, 9-12)
   • Save unlimited stories
   • Beautiful illustrations for every page

   SAFE & EDUCATIONAL:
   • Age-appropriate content filtering
   • No ads or in-app purchases
   • Local storage only - no data collection
   • Parental controls for settings

   Perfect for bedtime stories, road trips, or quiet time!
   ```

7. **Keywords**:
   ```
   stories, kids, children, storytelling, interactive, books, reading,
   education, creativity, imagination, AI, personalized
   ```

### Step 6: Upload to App Store

1. **Distribute App**:
   - In Xcode Organizer, click "Distribute App"
   - Choose "App Store Connect"
   - Upload
   - Wait for processing (10-60 minutes)

2. **Submit for Review**:
   - In App Store Connect, select version
   - Add all required information
   - Click "Submit for Review"

3. **Review Process**:
   - Typical review time: 1-3 days
   - Check email for updates
   - Respond to any requests

---

## 🤖 Android Deployment

### Step 1: Gradle Configuration

1. **Update build.gradle**:

   Edit `android/app/build.gradle`:
   ```gradle
   android {
       compileSdkVersion 33

       defaultConfig {
           applicationId "com.taletime.app"
           minSdkVersion 21
           targetSdkVersion 33
           versionCode 1
           versionName "1.0.0"
       }

       signingConfigs {
           release {
               keyAlias keystoreProperties['keyAlias']
               keyPassword keystoreProperties['keyPassword']
               storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
               storePassword keystoreProperties['storePassword']
           }
       }

       buildTypes {
           release {
               signingConfig signingConfigs.release
               minifyEnabled true
               shrinkResources true
           }
       }
   }
   ```

### Step 2: Create Release Keystore

1. **Generate Keystore**:
   ```bash
   keytool -genkey -v -keystore ~/taletime-release.jks \
     -keyalg RSA -keysize 2048 -validity 10000 \
     -alias taletime
   ```

2. **Enter Information**:
   - Password: (choose strong password)
   - First/Last Name: TaleTime
   - Organization: TaleTime
   - City, State, Country: (your info)

3. **Create key.properties**:

   Create `android/key.properties`:
   ```properties
   storePassword=<your-store-password>
   keyPassword=<your-key-password>
   keyAlias=taletime
   storeFile=<path-to-keystore>
   ```

   Example:
   ```properties
   storePassword=MyStr0ngP@ssw0rd
   keyPassword=MyStr0ngP@ssw0rd
   keyAlias=taletime
   storeFile=/Users/yourname/taletime-release.jks
   ```

4. **Secure Keystore**:
   - **CRITICAL**: Never commit keystore or key.properties to git
   - Store keystore in secure location
   - Backup keystore (losing it = can't update app)
   - Add to .gitignore:
     ```
     android/key.properties
     *.jks
     ```

### Step 3: App Icons and Assets

1. **Create App Icon**:
   - Design 512x512 PNG (with transparency if needed)
   - Use [Android Asset Studio](https://romannurik.github.io/AndroidAssetStudio/)

2. **Generate Mipmaps**:
   - Tool generates: mdpi, hdpi, xhdpi, xxhdpi, xxxhdpi
   - Copy to `android/app/src/main/res/mipmap-*/`

3. **Update AndroidManifest.xml**:
   ```xml
   <application
       android:label="TaleTime"
       android:icon="@mipmap/ic_launcher">
   ```

### Step 4: Build Release

1. **Clean Project**:
   ```bash
   flutter clean
   cd android
   ./gradlew clean
   cd ..
   ```

2. **Build APK** (for testing):
   ```bash
   flutter build apk --release
   ```

   Output: `build/app/outputs/flutter-apk/app-release.apk`

3. **Build App Bundle** (for Play Store):
   ```bash
   flutter build appbundle --release
   ```

   Output: `build/app/outputs/bundle/release/app-release.aab`

4. **Verify Build**:
   ```bash
   # Check APK size (should be < 50MB)
   ls -lh build/app/outputs/flutter-apk/app-release.apk

   # Check AAB size
   ls -lh build/app/outputs/bundle/release/app-release.aab
   ```

### Step 5: Google Play Console Setup

1. **Create App**:
   - Go to [Google Play Console](https://play.google.com/console)
   - Click "Create app"
   - App name: TaleTime
   - Default language: English
   - Type: App
   - Free/Paid: Free

2. **Store Listing**:
   - Short description (80 chars):
     ```
     Interactive storytelling app for kids aged 3-12. Create personalized stories!
     ```

   - Full description (4000 chars max):
     ```
     TaleTime - Where Every Child is the Hero

     Create magical, personalized stories with your child! TaleTime is an
     interactive storytelling app designed for children aged 3-12 to become
     the hero of their own adventures.

     🎨 CREATE UNIQUE CHARACTERS
     • Design your own hero with AI-generated images
     • Choose from animals, mythical creatures, people, or robots
     • Customize with traits and personality
     • See your character come to life!

     📚 INTERACTIVE STORYTELLING
     • Pick story settings: forests, castles, space, and more
     • Make choices that shape the adventure
     • Watch the story unfold across 9 beautifully illustrated pages
     • Every decision creates a new path

     🌟 AGE-APPROPRIATE CONTENT
     • Three age groups: 3-5, 6-8, 9-12 years
     • Content complexity adapts to age
     • Vocabulary and themes match development stage
     • Safe, positive stories with happy endings

     💾 SAVE & SHARE
     • Unlimited story storage on your device
     • Re-read favorite stories anytime
     • Share with family and friends
     • Build a library of adventures

     🔒 SAFE FOR KIDS
     • No ads or in-app purchases
     • No data collection - all stories stored locally
     • Age-appropriate content filtering
     • Parental controls for settings

     ✨ POWERED BY AI
     • AI-generated character images
     • Unique story content every time
     • Consistent character appearance throughout
     • Beautiful scene illustrations

     Perfect for:
     • Bedtime stories
     • Road trips and travel
     • Quiet time activities
     • Encouraging creativity and reading
     • Parent-child bonding

     Educational Benefits:
     • Enhances creativity and imagination
     • Improves decision-making skills
     • Encourages reading comprehension
     • Develops narrative understanding
     • Builds confidence through choice

     Download TaleTime today and watch your child's imagination soar!
     ```

3. **Screenshots** (Required):
   - Phone: 2-8 screenshots (1080 x 1920 minimum)
   - 7" Tablet: 2-8 screenshots (1024 x 1800 minimum)
   - 10" Tablet: 2-8 screenshots (1920 x 1200 minimum)

   Take screenshots of:
   - Age selection screen
   - Character creation
   - Story page with illustration
   - Event choice screen
   - Story library
   - Celebration screen

4. **Graphic Assets**:
   - App icon: 512 x 512 (PNG, 32-bit with alpha)
   - Feature graphic: 1024 x 500 (JPG or PNG, no alpha)
   - (Optional) Promo video on YouTube

5. **Categorization**:
   - Category: Education
   - Tags: Interactive, Stories, Kids, Reading

6. **Content Rating**:
   - Complete questionnaire
   - Target audience: Children
   - Age groups: 3-5, 6-8, 9-12
   - No violence, scary content, or inappropriate material
   - Expected rating: ESRB Everyone, PEGI 3

7. **Privacy Policy**:
   - Required for apps with child audience
   - Must clearly state no data collection
   - Host on website or use template

### Step 6: Upload and Release

1. **Create Release**:
   - Go to "Production" or "Open testing"
   - Create new release
   - Upload AAB file
   - Release name: "1.0.0 - Initial Release"

2. **Release Notes**:
   ```
   Welcome to TaleTime v1.0.0!

   🎉 Initial release features:
   • Create unique AI-generated characters
   • Interactive 9-page stories with choices
   • Age-appropriate content for 3-5, 6-8, and 9-12 year olds
   • Save unlimited stories locally
   • Beautiful illustrations on every page
   • Parental controls and safety features

   Perfect for bedtime stories and creative play!
   ```

3. **Review and Publish**:
   - Review all information
   - Click "Review release"
   - Fix any issues
   - Click "Start rollout to Production"

4. **Review Process**:
   - Typical review time: 1-7 days
   - Check Play Console for updates
   - Respond to any issues

---

## 🧪 Testing Deployment

### Pre-Deployment Testing

1. **Install from Release Build**:
   ```bash
   # iOS
   flutter install -d <ios-device-id> --release

   # Android
   flutter install -d <android-device-id> --release
   ```

2. **Test Critical Flows**:
   - [ ] Age selection and persistence
   - [ ] Character generation (all 4 types)
   - [ ] Story creation (complete 9-page flow)
   - [ ] Choice branching (pages 3 and 6)
   - [ ] Story saving and loading
   - [ ] Settings and parental verification
   - [ ] Tutorial system

3. **Test Performance**:
   - [ ] App launch time < 3 seconds
   - [ ] Character generation < 10 seconds
   - [ ] Story page generation < 10 seconds
   - [ ] Smooth animations (60fps)
   - [ ] Memory usage < 200MB

### Post-Deployment Testing

1. **TestFlight (iOS)**:
   - Invite internal testers
   - Collect feedback
   - Fix critical issues
   - Re-submit if needed

2. **Internal Testing (Android)**:
   - Create internal testing track
   - Add testers via email
   - Collect feedback
   - Promote to production when ready

---

## 🔧 Troubleshooting

### Common Build Issues

#### iOS: Signing Errors
```
Error: No signing certificate found
```
**Solution**:
1. Open Xcode
2. Select Runner target
3. Go to "Signing & Capabilities"
4. Select your team
5. Enable "Automatically manage signing"

#### Android: Keystore Not Found
```
Error: Cannot find keystore file
```
**Solution**:
1. Verify `android/key.properties` exists
2. Check `storeFile` path is absolute
3. Ensure keystore file exists at that path

#### Firebase: Configuration Missing
```
Error: GoogleService-Info.plist not found
```
**Solution**:
1. Download config file from Firebase Console
2. Add to `ios/Runner/` (iOS) or `android/app/` (Android)
3. Restart build

### Runtime Issues

#### App Crashes on Launch
**Debug Steps**:
1. Check device logs:
   ```bash
   # iOS
   flutter logs -d <device-id>

   # Android
   adb logcat
   ```
2. Verify Firebase configuration
3. Check for missing dependencies
4. Rebuild with `flutter clean`

#### AI Generation Fails
**Possible Causes**:
1. No internet connection
2. Firebase AI not enabled
3. Quota exceeded
4. Invalid API credentials

**Solution**:
1. Check Firebase Console > Vertex AI
2. Verify billing is enabled
3. Check quota limits
4. Test with fallback content

#### Images Not Loading
**Debug Steps**:
1. Check network connectivity
2. Verify Firebase Storage rules
3. Check image URLs in logs
4. Test fallback system

### Performance Issues

#### Slow AI Generation
**Optimization**:
1. Implement caching for repeated requests
2. Use batch generation when possible
3. Show loading indicators
4. Implement timeout and retry logic

#### High Memory Usage
**Solutions**:
1. Clear image cache periodically
2. Compress saved images
3. Limit concurrent AI requests
4. Dispose resources properly

---

## 📞 Support

### Developer Resources
- **Flutter Docs**: https://docs.flutter.dev
- **Firebase Docs**: https://firebase.google.com/docs
- **App Store Connect**: https://developer.apple.com/app-store-connect/
- **Google Play Console**: https://support.google.com/googleplay/android-developer

### Getting Help
- **Firebase Support**: https://firebase.google.com/support
- **Flutter Community**: https://flutter.dev/community
- **Stack Overflow**: Tag questions with `flutter`, `firebase`, `vertex-ai`

---

## ✅ Deployment Checklist

### Pre-Deployment
- [ ] All tests passing
- [ ] Firebase configured
- [ ] App icons created
- [ ] Screenshots taken
- [ ] Store listings prepared
- [ ] Privacy policy written
- [ ] Signing certificates configured

### iOS
- [ ] Xcode project configured
- [ ] Archive validated
- [ ] TestFlight tested
- [ ] App Store listing complete
- [ ] Submitted for review

### Android
- [ ] Gradle configured
- [ ] Keystore created and backed up
- [ ] Release build tested
- [ ] Play Console listing complete
- [ ] Submitted for review

### Post-Deployment
- [ ] Monitor crash reports
- [ ] Respond to reviews
- [ ] Track analytics
- [ ] Plan updates

---

**Last Updated**: 2025-11-15
**Next Review**: Upon first deployment
