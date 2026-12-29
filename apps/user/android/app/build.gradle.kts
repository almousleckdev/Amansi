import java.util.Properties

plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    id("dev.flutter.flutter-gradle-plugin")
}

fun loadProperties(file: File): Properties =
    Properties().apply {
        if (file.exists()) file.inputStream().use { load(it) }
    }

val localProperties = loadProperties(rootProject.file("local.properties"))
val signingProperties = loadProperties(rootProject.file("key.properties"))

fun signingValue(name: String, environmentName: String): String? =
    signingProperties.getProperty(name) ?: System.getenv(environmentName)

android {
    namespace = "com.amansi.user"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "com.amansi.user"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["MAPS_API_KEY"] =
            localProperties.getProperty("MAPS_API_KEY") ?: System.getenv("MAPS_API_KEY") ?: ""
    }

    val releaseStoreFile = signingValue("storeFile", "ANDROID_KEYSTORE_PATH")

    signingConfigs {
        if (releaseStoreFile != null) {
            create("release") {
                storeFile = file(releaseStoreFile)
                storePassword = signingValue("storePassword", "ANDROID_KEYSTORE_PASSWORD")
                keyAlias = signingValue("keyAlias", "ANDROID_KEY_ALIAS")
                keyPassword = signingValue("keyPassword", "ANDROID_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
            signingConfig =
                if (releaseStoreFile != null) signingConfigs.getByName("release")
                else signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

val requirePlacesKey by tasks.registering(Exec::class) {
    commandLine(
        "/bin/sh",
        file("../../tool/require_places_key.sh").path,
        providers.gradleProperty("dart-defines").getOrElse(""),
    )
}

tasks.matching { it.name == "preReleaseBuild" }.configureEach { dependsOn(requirePlacesKey) }

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
