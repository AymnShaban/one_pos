import java.util.Properties
import java.io.FileInputStream
plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}
android {
    namespace = "com.TheOneSystem.TheOneAppPos"
    compileSdk = 36
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.TheOneSystem.TheOneAppPos"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }
    // BUILD-004: the release signing config is created only when
    // key.properties provides every value. The old unconditional
    // `as String` casts threw at configuration time, so even a debug build
    // failed on any machine (or CI) without the release keystore.
    val hasReleaseKeys = listOf("keyAlias", "keyPassword", "storeFile", "storePassword")
        .all { !(keystoreProperties[it] as String?).isNullOrBlank() }
    signingConfigs {
        if (hasReleaseKeys) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }
    buildTypes {
        release {
            signingConfig = if (hasReleaseKeys) {
                signingConfigs.getByName("release")
            } else {
                // Local / CI builds without the upload key: debug-signed so
                // `flutter run --release` works. Never upload such a build.
                logger.warn("key.properties missing or incomplete: release build is DEBUG-signed")
                signingConfigs.getByName("debug")
            }
        }
    }
}

flutter {
    source = "../.."
}

