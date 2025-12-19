import java.util.Properties
import java.io.FileNotFoundException

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
} else {
    throw FileNotFoundException("Keystore properties file not found at ${keystorePropertiesFile.absolutePath}")
}

android {
    namespace = "com.mht.unimate"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Kotlin DSL syntax
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        // Kotlin uses double quotes for strings
        jvmTarget = "1.8"
    }

    defaultConfig {
        applicationId = "com.mht.unimate"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
    }

    signingConfigs {
        create("release") {
            val keystorePath = keystoreProperties["storeFile"] as String
            // Resolve path relative to android/app/ directory (where this build.gradle.kts is)
            // From android/app/, ../../ goes to project root
            val keystoreFile = file(keystorePath)
            
            if (!keystoreFile.exists()) {
                throw FileNotFoundException("Keystore file not found at ${keystoreFile.absolutePath}. Expected at: ${file("../../upload-keystore.jks").absolutePath}")
            }
            
            keyAlias = keystoreProperties["keyAlias"] as String? ?: "mykey"
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = keystoreFile
            storePassword = keystoreProperties["storePassword"] as String
        }
    }

    buildTypes {
        getByName("release") {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
        getByName("debug") {
            // Explicitly use debug signing for debug builds
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")

    // Firebase BoM
    implementation(platform("com.google.firebase:firebase-bom:34.6.0"))

    // Firebase Analytics
    implementation("com.google.firebase:firebase-analytics")
}
