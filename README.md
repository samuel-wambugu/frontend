# GBV Application Frontend

Flutter mobile application for the GBV safety platform.

## Requirements

- Flutter 3.x
- Android Studio / Xcode
- Running backend API

## Setup

1. Install dependencies:

```bash
flutter pub get
```

2. Configure API base URL in the frontend API config file to point to your backend server.
3. Add Firebase app configuration files before expecting real push delivery:

```text
frontend/android/app/google-services.json
frontend/ios/Runner/GoogleService-Info.plist
```

4. Run the app and sign in on each physical device. The app now attempts to request notification permission and sync the device FCM token to the backend automatically after login and on app startup.

5. Run the app:

```bash
flutter run
```

## Core Capabilities

- Emergency alert trigger and contact notification workflows
- Voice recording upload for backend analysis
- Incident reporting with evidence
- Sensor data submission and anomaly retrieval
- Push notification support via Firebase Messaging

## Authentication

The backend uses JWT for mobile API authentication:

- Login endpoint: `/api/auth/login/`
- Refresh endpoint: `/api/auth/refresh/`

Store `access` and `refresh` tokens securely on the device and refresh access tokens before expiration.
