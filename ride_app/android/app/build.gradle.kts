plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.ahmadtaxi"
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
        minSdk = 23
        targetSdk = 35
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // One fixed test key, so a new test APK installs over the old one.
    // A Play Store release needs its own private key.
    signingConfigs {
        create("testing") {
            storeFile = file("testing.keystore")
            storePassword = "android"
            keyAlias = "testing"
            keyPassword = "android"
        }
    }
    buildTypes {
        debug { signingConfig = signingConfigs.getByName("testing") }
        release { signingConfig = signingConfigs.getByName("testing") }
    }

    flavorDimensions += "app"
    productFlavors {
        create("rider") {
            dimension = "app"
            applicationId = "com.ahmadtaxi.rider"
            resValue("string", "app_name", "Ahmad Taxi")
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
