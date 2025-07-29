# Firebase Integration Setup

## Android Setup

The Android project has been configured with three product flavors:

1. **development**: Base version with package name `com.ahmed.taxiapp`
2. **rider**: Rider app with package name `com.ahmadtaxi.rider`
3. **driver**: Driver app with package name `com.ahmadtaxi.driver`

## Running the app

**⚠️ RECOMMENDED: Use macOS for development and testing at this time ⚠️**

The Firebase integration has been thoroughly tested on macOS. While we're still resolving some Android package structure issues, we recommend using macOS for development and testing.

## Troubleshooting Firebase Integration

If you're experiencing issues with Firebase initialization, follow these steps:

1. **Access the Firebase Debug Screen**:
   - From the login screen, tap on the "Firebase Debug Screen" button (amber text) to open a diagnostic tool
   - This screen will show you the status of Firebase initialization, Auth, Firestore, and Realtime Database
   - It also provides test buttons to verify Firebase services are working correctly

2. **Common Android Issues**:
   - **Manifest Issues**: Make sure the AndroidManifest.xml files in each flavor directory are correctly set up
   - **Package Name Mismatch**: Ensure package names in build.gradle.kts match the ones in your Firebase console project
   - **Google Services JSON**: Verify that the correct google-services.json file is in each flavor directory

3. **Initialization Problems**:
   - If Firebase fails to initialize, check the logs for detailed error messages
   - Make sure firebase_options.dart has the correct configuration for each platform
   - The app includes fallback initialization if the platform-specific options fail

4. **Authentication Errors**:
   - Firebase Auth requires a minimum Android SDK level of 23
   - Make sure you're using the Firebase Auth adapter rather than the legacy AuthService

### To run the rider app:

```bash
# RECOMMENDED: For macOS:
flutter run --flavor rider -t lib/main_rider.dart -d macos

# For Android emulator (may require additional configuration):
flutter run --flavor rider -t lib/main_rider.dart -d <emulator-id>
# Example: flutter run --flavor rider -t lib/main_rider.dart -d emulator-5554
```

### To run the driver app:

```bash
# RECOMMENDED: For macOS:
flutter run --flavor driver -t lib/main_driver.dart -d macos

# For Android emulator (may require additional configuration):
flutter run --flavor driver -t lib/main_driver.dart -d <emulator-id>
# Example: flutter run --flavor driver -t lib/main_driver.dart -d emulator-5554
```

Where `<emulator-id>` is the ID of your Android emulator (e.g., emulator-5554).

To list available emulators, run:

```bash
flutter emulators
```

## Android Troubleshooting

If your app crashes on Android startup, try these solutions:

### Firebase Initialization Crash

If the app crashes during Firebase initialization:

1. **Check the AndroidManifest.xml files**:
   ```bash
   # First, clean the project
   flutter clean
   cd android && ./gradlew clean && cd ..
   flutter pub get
   ```

2. **Verify google-services.json**:
   - Make sure each flavor has the correct google-services.json file
   - The package name in google-services.json must match the applicationId in build.gradle.kts

3. **Test using the Debug Screen**:
   - The app includes a Firebase Debug Screen to diagnose initialization issues
   - Access it from the login screen (amber text button at the bottom)

4. **Run with verbose logging**:
   ```bash
   flutter run --flavor rider -t lib/main_rider.dart -v
   ```

### Common Android Issues

1. **Package Name Issues**:
   - Ensure the package name in AndroidManifest.xml matches the applicationId in build.gradle.kts
   - Ensure the package name in google-services.json matches both of these

2. **Activity Not Found**:
   - If you see MainActivity not found errors, ensure you're using `.MainActivity` (with dot) in the manifest
   - Avoid using the full package name to prevent activity alias issues

3. **Google Maps API Key**:
   - Ensure the Google Maps API key is correctly set up for both debug and release builds

4. **Clean Build Files**:
   - Sometimes a clean build fixes issues with flavors:
   ```bash
   flutter clean
   cd android && ./gradlew clean && cd ..
   flutter pub get
   flutter run --flavor rider -t lib/main_rider.dart
   ```

To launch an emulator, run:

```bash
flutter emulators --launch <emulator-id>
```

### To build an APK for the rider app:

```bash
flutter build apk --flavor rider -t lib/main_rider.dart
```

### To build an APK for the driver app:

```bash
flutter build apk --flavor driver -t lib/main_driver.dart
```

## Firebase Setup

Firebase has been fully configured for both the rider and driver apps:

1. Firebase Core, Auth, Firestore, and Realtime Database packages have been added
2. Firebase initialization is done in both main_rider.dart and main_driver.dart
3. Firebase services have been implemented with adapters for smooth transition
4. Separate google-services.json files are configured for each flavor

## Implementation Details

1. Authentication uses Firebase Auth via AuthFirebaseAdapter
2. Ride requests use Firebase Realtime Database via RideFirebaseAdapter
3. User profiles and ride history use Firestore for persistent storage
4. Firebase Authentication ensures secure user management

## Testing Firebase Authentication

1. Register a new user using the registration screen
2. Login with the registered credentials
3. Check that the Firebase Auth session is maintained across app restarts

## Note on iOS Configuration

For iOS, you'll need to:

1. Add GoogleService-Info.plist to the iOS/Runner directory
2. Configure Firebase for iOS in XCode with appropriate Bundle IDs

## Troubleshooting

If you encounter any issues:

1. Ensure you're using the correct flavor when running the app
2. Check Firebase Console to confirm user registration and authentication
3. Verify Firestore rules allow read/write access for your app
4. Check that google-services.json files are correctly placed in their respective directories

### Application Crashes on Launch

If the application starts and immediately crashes:

1. Check that you've updated the authentication code to use Firebase:
   - Make sure login_screen.dart and register_screen.dart are using AuthFirebaseAdapter instead of AuthService
   - Verify that Firebase is properly initialized in both main_rider.dart and main_driver.dart

2. Verify Firebase initialization by checking the logs. The app should log:
   ```
   Initializing Firebase
   Firebase initialized successfully
   ```

3. Run with verbose logging to see Firebase errors:
   ```bash
   flutter run --flavor rider -t lib/main_rider.dart -d macos --verbose
   ```

### Android-specific issues:

1. If you encounter ClassNotFoundException for MainActivity, try cleaning the project:

```bash
flutter clean
cd android && ./gradlew clean && cd ..
flutter pub get
```

2. If you have issues with package names in Android manifests, ensure the activity name in the manifest matches the package structure:

```
android:name=".MainActivity" 
```

3. For minSdkVersion issues, ensure it's set to at least 23 to support Firebase Auth:

```
# in android/app/build.gradle.kts
minSdk = 23
```

4. **Important Note:** If you continue to face issues with the Android build related to package names and MainActivity not found, we recommend using macOS for development and debugging until the Android configuration issues are fully resolved:

```bash
# Run on macOS instead of Android
flutter run --flavor rider -t lib/main_rider.dart -d macos
flutter run --flavor driver -t lib/main_driver.dart -d macos
```
