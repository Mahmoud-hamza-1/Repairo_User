plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android Gradle plugin.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.repairo_app_new"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.repairo_app_new"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

// عند كل build: نسخ الشعار من assets إلى موارد أندرويد (شاشة التشغيل الأصلية)
val flutterRoot = projectDir.parentFile.parentFile
val splashSource = flutterRoot.resolve("assets/images/Repairo_User_Logo.png")
val syncSplashLogo = tasks.register<Copy>("syncSplashLogo") {
    description = "Sync Repairo_User_Logo.png into drawable-nodpi for native splash"
    from(splashSource)
    into(layout.projectDirectory.dir("src/main/res/drawable-nodpi"))
    rename { "splash_user_logo.png" }
    onlyIf { splashSource.exists() }
}

tasks.named("preBuild").configure {
    dependsOn(syncSplashLogo)
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
    implementation("androidx.core:core-splashscreen:1.0.1")
}