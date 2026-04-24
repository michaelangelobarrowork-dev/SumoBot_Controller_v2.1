pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.11.1" apply false
    id("org.jetbrains.kotlin.android") version "2.2.20" apply false
    id("com.android.library") version "8.11.1" apply false
}

// ── Fix flutter_bluetooth_serial lStar error ─────────────────────────────────
// Patch the plugin's build.gradle on disk BEFORE Gradle reads it.
// settings.gradle.kts is evaluated first — this is the correct hook point.
gradle.beforeProject {
    if (project.name == "flutter_bluetooth_serial") {
        val buildFile = project.buildFile
        if (buildFile.exists()) {
            var text = buildFile.readText()
            var changed = false

            // Force compileSdkVersion to 33 (avoids lStar attr error)
            val compileSdkRegex = Regex("""compileSdkVersion\s+\d+""")
            if (compileSdkRegex.containsMatchIn(text)) {
                text = compileSdkRegex.replace(text, "compileSdkVersion 33")
                changed = true
            }

            // Force targetSdkVersion to 33
            val targetSdkRegex = Regex("""targetSdkVersion\s+\d+""")
            if (targetSdkRegex.containsMatchIn(text)) {
                text = targetSdkRegex.replace(text, "targetSdkVersion 33")
                changed = true
            }

            // Add namespace if missing (required by AGP 7.3+)
            if (!text.contains("namespace")) {
                text = text.replace(
                    "android {",
                    "android {\n    namespace \"io.github.edufolly.flutterbluetoothserial\""
                )
                changed = true
            }

            if (changed) {
                buildFile.writeText(text)
                logger.lifecycle("[BT-FIX] Patched flutter_bluetooth_serial: compileSdk=33, namespace added")
            }
        }
    }
}

include(":app")
