# Frontend Setup Instructions

## Prerequisites
- Flutter SDK 3.0+
- Android Studio / Xcode (for mobile development)
- VS Code (recommended)

## Installation Steps

1. Install Flutter dependencies:
```bash
flutter pub get
```

2. Configure API endpoint:
Edit `lib/utils/api_config.dart` and update:
```dart
static const String baseUrl = 'http://your-backend-url:8000/api';
```

3. Run the app:
```bash
flutter run
```

## Platform-Specific Setup

### Android
1. Update `android/app/build.gradle`:
   - Set `minSdkVersion` to 24 (Android 7.0+)
   - Add required permissions in `AndroidManifest.xml`

2. Add Google Maps API key (if using maps):
   - Get key from Google Cloud Console
   - Add to `android/app/src/main/AndroidManifest.xml`

### iOS
1. Update `ios/Podfile`:
   - Set platform to iOS 12+
   
2. Add capabilities in Xcode:
   - Location Services
   - Microphone
   - Notifications

3. Update `Info.plist` with permission descriptions

## Firebase Setup

1. Create Firebase project
2. Download configuration files:
   - `google-services.json` (Android) → `android/app/`
   - `GoogleService-Info.plist` (iOS) → `ios/Runner/`

3. Follow FlutterFire CLI setup:
```bash
flutter pub global activate flutterfire_cli
flutterfire configure
```

## Building

### Debug Build
```bash
flutter build apk --debug
```

### Release Build
```bash
flutter build apk --release  # Android
flutter build ios --release  # iOS
```

## Troubleshooting

### Common Issues

1. **Dependency conflicts**: Run `flutter clean && flutter pub get`
2. **Build errors**: Check Flutter doctor: `flutter doctor -v`
3. **Permission issues**: Verify permissions in platform manifests
