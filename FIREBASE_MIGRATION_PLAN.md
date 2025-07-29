# Firebase Migration Plan for Ahmed Taxi App

## 1. Firebase Configuration Setup

### Step 1: Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project named "Ahmed Taxi App"
3. Enable Analytics if needed

### Step 2: Add Apps to Firebase Project
1. Add Android app
   - Package name: `com.ahmed.taxi.rider.ahmed_taxi_rider_app`
   - Download `google-services.json` to `android/app/`

2. Add iOS app
   - Bundle ID: Look in your iOS folder for the correct Bundle ID
   - Download `GoogleService-Info.plist` to `ios/Runner/`

3. Add macOS app (if needed)
   - Bundle ID: Similar to iOS but with a different suffix
   - Download `GoogleService-Info.plist` to `macos/Runner/`

### Step 3: Configure FlutterFire
1. Run the FlutterFire CLI command:
```bash
flutterfire configure --project=ahmed-taxi-app
```
2. This will generate the `firebase_options.dart` file automatically

## 2. Update Dependencies in pubspec.yaml

The following dependencies have been added:
- firebase_core
- firebase_auth
- cloud_firestore
- firebase_database
- firebase_storage

## 3. Update Android Build Files

1. Update `android/build.gradle.kts` to add the Google services plugin:
```kotlin
buildscript {
    dependencies {
        classpath("com.google.gms:google-services:4.4.0")
    }
}
```

2. Update `android/app/build.gradle.kts` to apply the Google services plugin:
```kotlin
plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services") // Add this line
}
```

## 4. Initialize Firebase in main.dart

Update both `main_driver.dart` and `main_rider.dart` to initialize Firebase:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/firebase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await initializeFirebase();
  
  runApp(const MyApp());
}
```

## 5. Refactor Authentication

Replace the HTTP-based AuthService with Firebase authentication:

1. Create an adapter between current AuthService and FirebaseService
2. Update login/registration screens to use Firebase Auth
3. Update user profile management to use Firestore

## 6. Refactor Ride System

Replace WebSocket/Socket.IO with Firebase Realtime Database:

1. Create location tracking using Realtime Database
2. Implement ride request system with Firestore/RTDB
3. Implement real-time updates using RTDB listeners

## 7. Testing

1. Test user registration and login
2. Test driver location updates
3. Test ride requests and acceptance
4. Test ride status updates and completion

## Notes

- The `FirebaseService` class has been created to handle all Firebase operations
- Firebase provides built-in offline capabilities for better user experience
- Migration can be done incrementally, component by component
