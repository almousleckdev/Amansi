plugins {
    id("com.android.library")
    id("org.jetbrains.kotlin.android")
}

group = "com.amansi.location_picker"
version = "1.0"

android {
    namespace = "com.amansi.location_picker"
    compileSdk = 36

    defaultConfig {
        minSdk = 24
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}
