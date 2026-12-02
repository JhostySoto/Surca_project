import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firebase solo se activa si existe android/app/google-services.json. Ese
// archivo lo descarga cada integrante desde la consola de Firebase.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}

// La llave de subida a Google Play se configura en android/key.properties (no se sube a Git).
val archivoLlave = rootProject.file("key.properties")
val llave = Properties().apply {
    if (archivoLlave.exists()) archivoLlave.inputStream().use { load(it) }
}

android {
    namespace = "ec.edu.uide.surca"
    // Android 17 (API 37).
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Queda fijo desde la primera subida a Google Play.
        applicationId = "ec.edu.uide.surca"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = 37
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (archivoLlave.exists()) {
            create("release") {
                storeFile = file(llave.getProperty("storeFile"))
                storePassword = llave.getProperty("storePassword")
                keyAlias = llave.getProperty("keyAlias")
                keyPassword = llave.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Sin key.properties se firma con la llave de desarrollo: sirve para probar,
            // pero Google Play no acepta esa versión.
            signingConfig = signingConfigs.getByName(if (archivoLlave.exists()) "release" else "debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
