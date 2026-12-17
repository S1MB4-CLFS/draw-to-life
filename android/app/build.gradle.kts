plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.drawtolife.draw_to_life"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.drawtolife.draw_to_life"
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    val signingFile = System.getenv("DTL_KEYSTORE")
    signingConfigs {
        if (signingFile != null) {
            create("production") {
                storeFile = file(signingFile)
                storePassword = System.getenv("DTL_PASSWORD")
                keyAlias = "drawtolife"
                keyPassword = storePassword
            }
        }
    }
    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (signingFile == null) "debug" else "production")
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

flutter { source = "../.." }
