plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android") 
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services") // Firebase plugin
}

android {
    namespace = "com.company.my_app"
    compileSdk = 36 // or use flutter.compileSdkVersion if defined elsewhere
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile> {
        kotlinOptions {
            jvmTarget = "17"
        }
    }

    defaultConfig {
        applicationId = "com.lul.WildGuard" // ✅ Match this with Firebase project settings
        namespace = "com.lul.WildGuard"
        minSdk = 23
        targetSdk = 36 // or use flutter.targetSdkVersion
        versionCode = 1 // or use flutter.versionCode
        versionName = "1.0" // or use flutter.versionName
        multiDexEnabled = true
    }

    buildTypes {
        getByName("release") {
            signingConfig = signingConfigs.getByName("debug")
            ndk {
                // Use Kotlin list syntax
                abiFilters.addAll(listOf("x86", "armeabi-v7a"))
            }            
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation(platform("com.google.firebase:firebase-bom:33.12.0"))
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.firebase:firebase-auth")
    implementation("com.google.firebase:firebase-database")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
