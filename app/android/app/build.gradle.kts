import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

/**
 * Project identity and SDK levels live in android/build.properties.
 * The identity keys are written by the project initializer (`melos run init`).
 */
val buildProperties =
    Properties().apply {
        val file = rootProject.file("build.properties")
        if (file.exists()) {
            file.reader(Charsets.UTF_8).use { load(it) }
        }
    }

fun requiredBuildProperty(key: String): String {
    val value = buildProperties.getProperty(key)?.trim()
    if (value.isNullOrEmpty()) {
        throw GradleException("Missing '$key' in android/build.properties")
    }
    return value
}

/**
 * The values passed with --dart-define / --dart-define-from-file, decoded so native configuration can
 * use them, for example: manifestPlaceholders["mapsApiKey"] = dartDefines["MAPS_API_KEY"] ?: ""
 */
@Suppress("unused")
val dartDefines: Map<String, String> =
    (project.findProperty("dart-defines") as String?)
        ?.split(",")
        ?.mapNotNull { entry ->
            val pair = String(Base64.getDecoder().decode(entry), Charsets.UTF_8).split("=", limit = 2)
            if (pair.size == 2) pair[0] to pair[1] else null
        }?.toMap()
        ?: emptyMap()

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val releaseSigningConfigured = keystorePropertiesFile.exists()
if (releaseSigningConfigured) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

android {
    namespace = requiredBuildProperty("flutter.namespace")
    compileSdk = requiredBuildProperty("flutter.compileSdkVersion").toInt()
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = requiredBuildProperty("flutter.applicationId")
        minSdk = requiredBuildProperty("flutter.minSdkVersion").toInt()
        targetSdk = requiredBuildProperty("flutter.targetSdkVersion").toInt()
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // Added to (not replacing) the placeholders the Flutter plugin sets.
        manifestPlaceholders["appLabel"] = requiredBuildProperty("flutter.appName")
    }

    signingConfigs {
        if (releaseSigningConfigured) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = keystoreProperties.getProperty("storeFile")?.let { file(it) }
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            // Signed with android/key.properties when present. Without it, the debug keys are
            // used so `flutter build apk --release` works in the template and in CI.
            signingConfig =
                if (releaseSigningConfigured) {
                    signingConfigs.getByName("release")
                } else {
                    signingConfigs.getByName("debug")
                }
        }
        debug {
            applicationIdSuffix = ".debug"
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
