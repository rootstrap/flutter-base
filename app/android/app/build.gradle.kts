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

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val releaseSigningConfigured = keystorePropertiesFile.exists()
if (releaseSigningConfigured) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

// An app bundle (.aab) is what gets uploaded to Google Play, so building one without the release
// keys is a mistake outside CI (GitHub Actions and most CI services set CI=true). APKs still fall
// back to the debug keys, so `flutter run --release` works without a keystore.
val buildingReleaseBundle =
    gradle.startParameter.taskNames.any { task ->
        task.substringAfterLast(':').let { it.startsWith("bundle") && it.endsWith("Release") }
    }
if (buildingReleaseBundle && !releaseSigningConfigured && System.getenv("CI") != "true") {
    throw GradleException(
        "Release app bundles must be signed with the release keys: create android/key.properties " +
            "(see docs/development/bootstrap-customization.md). Set CI=true to build one with the debug keys.",
    )
}

val baseApplicationId = requiredBuildProperty("flutter.applicationId")
val appName = requiredBuildProperty("flutter.appName")

android {
    namespace = requiredBuildProperty("flutter.namespace")
    compileSdk = requiredBuildProperty("flutter.compileSdkVersion").toInt()
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = baseApplicationId
        minSdk = requiredBuildProperty("flutter.minSdkVersion").toInt()
        targetSdk = requiredBuildProperty("flutter.targetSdkVersion").toInt()
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Same environments as the iOS schemes: `flutter run --flavor dev|qa|prod`. The Dart entrypoint
    // is still chosen with -t (see docs/architecture/overview.md#environments-and-flavors).
    flavorDimensions += "environment"
    productFlavors {
        create("dev") { dimension = "environment" }
        create("qa") { dimension = "environment" }
        create("prod") { dimension = "environment" }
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
            // R8: removes unused code and resources from release builds.
            isMinifyEnabled = true
            isShrinkResources = true
        }
    }
}

// Application ID and launcher label of each variant, matching the iOS build configurations:
//   prod: <id> "<name>" (release, profile), <id>.debug "<name> Debug" (debug)
//   dev:  <id>.dev / <id>.debug.dev "<name> Dev"; qa: <id>.qa / <id>.debug.qa "<name> QA"
androidComponents {
    onVariants { variant ->
        val flavor = variant.flavorName ?: "prod"
        val isDebug = variant.buildType == "debug"
        val debugSuffix = if (isDebug) ".debug" else ""
        val flavorSuffix = if (flavor == "prod") "" else ".$flavor"
        variant.applicationId.set(baseApplicationId + debugSuffix + flavorSuffix)

        val label =
            when (flavor) {
                "dev" -> "$appName Dev"
                "qa" -> "$appName QA"
                else -> if (isDebug) "$appName Debug" else appName
            }
        variant.manifestPlaceholders.put("appLabel", label)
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
