plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    namespace = "com.ahmed.taxiapp"
    compileSdk = 35
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // The base application ID used by both rider and driver variants
        applicationId = "com.ahmed.taxiapp"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 23 // Updated to match Firebase Auth requirement
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
    
    flavorDimensions.add("app")
    productFlavors {
        create("development") {
            dimension = "app"
            applicationId = "com.ahmed.taxiapp"
            resValue("string", "app_name", "Ahmad Taxi (Dev)")
        }
        create("rider") {
            dimension = "app"
            applicationId = "com.ahmadtaxi.rider"
            resValue("string", "app_name", "Ahmad Taxi Rider")
        }
        create("driver") {
            dimension = "app"
            applicationId = "com.ahmadtaxi.driver"
            resValue("string", "app_name", "Ahmad Taxi Driver")
        }
    }
}

flutter {
    source = "../.."
}
