import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing (Play Store): credentials live in
// flutter/android/key.properties, which is git-ignored and never
// committed. Create it from key.properties.example and generate the
// keystore with:
//   keytool -genkeypair -v -keystore upload-keystore.jks -keyalg RSA \
//     -keysize 2048 -validity 10000 -alias upload
// (run from flutter/android; keep the keystore and both passwords safe —
// losing them means you cannot sign future updates with the same key.)
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.bachvi.hormuzescape"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.bachvi.hormuzescape"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = keystoreProperties["storeFile"]?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

// Fail loudly if someone builds a release without the keystore set up,
// instead of silently signing with the debug key.
tasks.named("bundleRelease") {
    doFirst {
        if (!keystorePropertiesFile.exists()) {
            throw org.gradle.api.GradleException(
                "Release signing is not set up: flutter/android/key.properties is missing. " +
                "Copy key.properties.example to key.properties, fill in your keystore passwords, " +
                "and generate the keystore (see the comment at the top of android/app/build.gradle.kts)."
            )
        }
    }
}
tasks.named("assembleRelease") {
    doFirst {
        if (!keystorePropertiesFile.exists()) {
            throw org.gradle.api.GradleException(
                "Release signing is not set up: flutter/android/key.properties is missing. " +
                "Copy key.properties.example to key.properties, fill in your keystore passwords, " +
                "and generate the keystore (see the comment at the top of android/app/build.gradle.kts)."
            )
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
