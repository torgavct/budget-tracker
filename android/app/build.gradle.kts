plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    id("kotlin-android")
    // Flutter plugin måste alltid ligga sist
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.costtrack"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    defaultConfig {
        applicationId = "com.example.costtrack"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    // 🔑 Viktigt för Firebase (måste ligga här inne!)
    buildFeatures {
        buildConfig = true
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Firebase BoM styr versionerna
    implementation(platform("com.google.firebase:firebase-bom:34.3.0"))

    // Firebase moduler
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.firebase:firebase-auth")
}
