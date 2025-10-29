# Rewarded Ads Flutter App

A Flutter application demonstrating Google AdMob rewarded ads integration using the `google_mobile_ads` package. This app provides a simple interface to test rewarded ad functionality with Google's test ad units.

## Features

- ✅ Google AdMob SDK integration
- ✅ Rewarded ad loading and display
- ✅ Reward callback handling
- ✅ Error handling and user feedback
- ✅ Automatic ad reloading
- ✅ Material Design UI

## Prerequisites

- Flutter SDK 3.9.2 or higher
- Dart SDK compatible with Flutter version
- Android Studio / Xcode for platform-specific builds
- Active internet connection for ad loading

## Dependencies

### Required Dependencies

Add the following dependency to your `pubspec.yaml`:

```yaml
dependencies:
  google_mobile_ads: ^5.1.0
```

### Version Compatibility

| Package | Version | Notes |
|---------|---------|-------|
| `google_mobile_ads` | ^5.1.0 | Latest stable version with rewarded ad support |
| Flutter SDK | >=3.9.2 | Minimum required version |
| Android SDK | API 21+ | Minimum Android version supported |
| iOS | 12.0+ | Minimum iOS version supported |

## Installation

1. **Clone the repository:**
   ```bash
   git clone <repository-url>
   cd rewarded_ads
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure platform-specific settings** (see sections below)

4. **Run the app:**
   ```bash
   flutter run
   ```

## Android Configuration

### 1. Update AndroidManifest.xml

Add the following configuration to `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Required: Internet permission for ads -->
    <uses-permission android:name="android.permission.INTERNET" />
    
    <application
        android:label="rewarded_ads"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher">
        
        <!-- Your existing activity configuration -->
        <activity>
            <!-- ... existing activity configuration ... -->
        </activity>
        
        <!-- Required: AdMob App ID -->
        <meta-data
            android:name="com.google.android.gms.ads.APPLICATION_ID"
            android:value="ca-app-pub-3940256099942544~3347511713"/>
    </application>
</manifest>
```

### 2. Minimum SDK Version

Ensure your `android/app/build.gradle` has minimum SDK version 21:

```gradle
android {
    compileSdkVersion 34
    
    defaultConfig {
        minSdkVersion 21  // Required for Google Mobile Ads
        targetSdkVersion 34
        // ... other configuration
    }
}
```

### 3. ProGuard Configuration (if using)

If you're using ProGuard for release builds, add these rules to `android/app/proguard-rules.pro`:

```proguard
-keep class com.google.android.gms.ads.** { *; }
-dontwarn com.google.android.gms.ads.**
```

## iOS Configuration

### 1. Update Info.plist

Add the following to `ios/Runner/Info.plist`:

```xml
<dict>
    <!-- Your existing configuration -->
    
    <!-- Required: AdMob App ID -->
    <key>GADApplicationIdentifier</key>
    <string>ca-app-pub-3940256099942544~1458002511</string>
    
    <!-- Required: App Transport Security settings for ads -->
    <key>NSAppTransportSecurity</key>
    <dict>
        <key>NSAllowsArbitraryLoads</key>
        <true/>
    </dict>
</dict>
```

### 2. Minimum iOS Version

Ensure your `ios/Podfile` specifies iOS 12.0 or higher:

```ruby
platform :ios, '12.0'
```

## Test Ad Units

This app uses Google's test ad units for development:

| Platform | Ad Type | Test Ad Unit ID |
|----------|---------|-----------------|
| Android/iOS | Rewarded | `ca-app-pub-3940256099942544/5224354917` |
| Android | App ID | `ca-app-pub-3940256099942544~3347511713` |
| iOS | App ID | `ca-app-pub-3940256099942544~1458002511` |

⚠️ **Important:** Always use test ad units during development. Using production ad units during testing may result in account suspension.

## Usage

1. **Launch the app** - The AdMob SDK will initialize automatically
2. **Wait for ad loading** - The status will show "Loading ad..."
3. **Tap "Show Rewarded Ad"** - Button becomes enabled when ad is ready
4. **Watch the ad** - Complete the ad to receive rewards
5. **View rewards** - Reward information is displayed after completion

## App Architecture

```
┌─────────────────────────────────────┐
│            Main App                 │
│  ┌─────────────────────────────────┐│
│  │        Home Screen              ││
│  │  ┌─────────────────────────────┐││
│  │  │    Rewarded Ad Manager      │││
│  │  │                             │││
│  │  │  - Load ads                 │││
│  │  │  - Show ads                 │││
│  │  │  - Handle callbacks         │││
│  │  └─────────────────────────────┘││
│  └─────────────────────────────────┘│
└─────────────────────────────────────┘
           │
           ▼
┌─────────────────────────────────────┐
│       Google Mobile Ads SDK        │
└─────────────────────────────────────┘
```

## Troubleshooting

### Common Issues

#### 1. "Failed to load ad" Error

**Symptoms:**
- App shows "Ad failed to load" message
- Button remains disabled

**Solutions:**
- ✅ Check internet connection
- ✅ Verify AdMob App ID in AndroidManifest.xml/Info.plist
- ✅ Ensure you're using test ad unit IDs during development
- ✅ Check device date/time settings
- ✅ Try on a different device or emulator

#### 2. "SDK Initialization Failed"

**Symptoms:**
- App shows initialization error screen
- Cannot proceed to main interface

**Solutions:**
- ✅ Verify `google_mobile_ads` dependency version
- ✅ Run `flutter clean && flutter pub get`
- ✅ Check platform-specific configuration
- ✅ Ensure minimum SDK versions are met

#### 3. Android Build Errors

**Symptoms:**
- Build fails with Google Play Services errors
- Gradle sync issues

**Solutions:**
- ✅ Update Android Gradle Plugin to latest version
- ✅ Ensure `compileSdkVersion` is 34 or higher
- ✅ Check `minSdkVersion` is 21 or higher
- ✅ Clean and rebuild: `flutter clean && flutter build apk`

#### 4. iOS Build Errors

**Symptoms:**
- CocoaPods installation fails
- Missing framework errors

**Solutions:**
- ✅ Update CocoaPods: `sudo gem install cocoapods`
- ✅ Clean pods: `cd ios && rm -rf Pods Podfile.lock && pod install`
- ✅ Ensure iOS deployment target is 12.0+
- ✅ Check Xcode version compatibility

#### 5. "No ad inventory" Error

**Symptoms:**
- Ads fail to load intermittently
- Error message about no available ads

**Solutions:**
- ✅ This is normal with test ads - retry after a few minutes
- ✅ Test on different devices
- ✅ Check if you're in a supported region
- ✅ Verify test ad unit IDs are correct

#### 6. App Crashes on Ad Display

**Symptoms:**
- App crashes when showing rewarded ad
- Native platform errors

**Solutions:**
- ✅ Check device memory availability
- ✅ Test on physical device instead of emulator
- ✅ Verify all platform configurations are correct
- ✅ Check for conflicting plugins

### Debug Mode

Enable debug logging by adding this to your main function:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Enable debug logging (remove in production)
  if (kDebugMode) {
    MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(testDeviceIds: ['YOUR_TEST_DEVICE_ID']),
    );
  }
  
  await MobileAds.instance.initialize();
  runApp(const MyApp());
}
```

### Getting Help

If you continue to experience issues:

1. **Check the logs:** Use `flutter logs` to see detailed error messages
2. **Test on physical device:** Emulators may have limitations
3. **Verify configuration:** Double-check all platform-specific settings
4. **Update dependencies:** Ensure you're using the latest versions
5. **Consult documentation:** [Google Mobile Ads Flutter Plugin](https://pub.dev/packages/google_mobile_ads)

## Production Deployment

### Before Going Live

1. **Replace test ad units** with your production AdMob ad unit IDs
2. **Update App IDs** in AndroidManifest.xml and Info.plist
3. **Remove debug logging** and test device configurations
4. **Test thoroughly** on multiple devices and network conditions
5. **Review AdMob policies** to ensure compliance

### Production Ad Unit Setup

1. Create an AdMob account at [https://admob.google.com](https://admob.google.com)
2. Add your app to AdMob
3. Create rewarded ad units for your app
4. Replace test IDs with production IDs in your code
5. Update app store listings with appropriate content ratings

## License

This project is for educational and testing purposes. Please ensure compliance with Google AdMob policies when using in production applications.

## Support

For issues related to:
- **Flutter/Dart:** [Flutter Documentation](https://flutter.dev/docs)
- **Google Mobile Ads:** [Plugin Documentation](https://pub.dev/packages/google_mobile_ads)
- **AdMob:** [AdMob Help Center](https://support.google.com/admob)