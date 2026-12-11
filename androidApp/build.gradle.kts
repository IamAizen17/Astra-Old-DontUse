import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    alias(libs.plugins.androidApplication)
    alias(libs.plugins.kotlinAndroid)
    alias(libs.plugins.composeCompiler)
}

val releaseStorePath = providers.gradleProperty("ASTRA_ANDROID_KEYSTORE_PATH").orNull
val releaseStorePassword = providers.gradleProperty("ASTRA_ANDROID_KEYSTORE_PASSWORD").orNull
val releaseKeyAlias = providers.gradleProperty("ASTRA_ANDROID_KEY_ALIAS").orNull
val releaseKeyPassword = providers.gradleProperty("ASTRA_ANDROID_KEY_PASSWORD").orNull
val releaseSigningConfigured = listOf(
    releaseStorePath,
    releaseStorePassword,
    releaseKeyAlias,
    releaseKeyPassword
).all { !it.isNullOrBlank() }

kotlin {
    compilerOptions {
        jvmTarget.set(JvmTarget.JVM_17)
    }
}

android {
    namespace = "com.toxxictech.astra"
    compileSdk = 36

    defaultConfig {
        applicationId = "com.toxxictech.astra"
        minSdk = 28
        targetSdk = 36
        versionCode = 1
        versionName = "0.1.0"
    }

    signingConfigs {
        create("release") {
            if (releaseSigningConfigured) {
                storeFile = file(requireNotNull(releaseStorePath))
                storePassword = releaseStorePassword
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
            }
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            if (releaseSigningConfigured) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }
}

tasks.matching { it.name == "assembleRelease" }.configureEach {
    doFirst {
        check(releaseSigningConfigured) {
            "Release APK signing is not configured. Supply ASTRA_ANDROID_KEYSTORE_PATH, ASTRA_ANDROID_KEYSTORE_PASSWORD, ASTRA_ANDROID_KEY_ALIAS, and ASTRA_ANDROID_KEY_PASSWORD Gradle properties."
        }
    }
}

dependencies {
    implementation(project(":composeApp"))
    implementation(libs.androidx.activity.compose)
}
