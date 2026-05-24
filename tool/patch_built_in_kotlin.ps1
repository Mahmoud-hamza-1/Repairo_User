# Patches Flutter plugin Android build files to use AGP built-in Kotlin.
# Re-run after `flutter pub get` if warnings about KGP reappear.
$ErrorActionPreference = "Stop"
$pubCache = if ($env:PUB_CACHE) { $env:PUB_CACHE } else { Join-Path $env:LOCALAPPDATA "Pub\Cache\hosted\pub.dev" }

function Patch-VideoPlayerAndroid {
    $dir = Get-ChildItem -Path $pubCache -Directory -Filter "video_player_android-*" |
        Sort-Object Name -Descending | Select-Object -First 1
    if (-not $dir) { Write-Warning "video_player_android not found in pub cache"; return }
    $file = Join-Path $dir.FullName "android\build.gradle.kts"
    $content = @'
import org.jetbrains.kotlin.gradle.dsl.JvmTarget

group = "io.flutter.plugins.videoplayer"
version = "1.0-SNAPSHOT"

buildscript {
    repositories {
        google()
        mavenCentral()
    }

    dependencies {
        classpath("com.android.tools.build:gradle:8.13.1")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

plugins {
    id("com.android.library")
}

kotlin {
    compilerOptions {
        jvmTarget = JvmTarget.fromTarget(JavaVersion.VERSION_17.toString())
    }
}

android {
    namespace = "io.flutter.plugins.videoplayer"
    compileSdk = flutter.compileSdkVersion

    defaultConfig {
        minSdk = 24
        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
    }

    lint {
        checkAllWarnings = true
        warningsAsErrors = true
        disable.addAll(setOf("AndroidGradlePluginVersion", "InvalidPackage", "GradleDependency", "NewerVersionAvailable"))
        baseline = file("lint-baseline.xml")
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    dependencies {
        val exoplayerVersion = "1.9.2"
        implementation("androidx.media3:media3-exoplayer:${exoplayerVersion}")
        implementation("androidx.media3:media3-exoplayer-hls:${exoplayerVersion}")
        implementation("androidx.media3:media3-exoplayer-dash:${exoplayerVersion}")
        implementation("androidx.media3:media3-exoplayer-rtsp:${exoplayerVersion}")
        implementation("androidx.media3:media3-exoplayer-smoothstreaming:${exoplayerVersion}")
        testImplementation("junit:junit:4.13.2")
        testImplementation("androidx.test:core:1.7.0")
        testImplementation("org.mockito:mockito-core:5.23.0")
        testImplementation("org.robolectric:robolectric:4.16")
        testImplementation("androidx.media3:media3-test-utils:${exoplayerVersion}")
    }

    testOptions {
        unitTests {
            isIncludeAndroidResources = true
            isReturnDefaultValues = true
            all {
                it.outputs.upToDateWhen { false }
                it.testLogging {
                    events("passed", "skipped", "failed", "standardOut", "standardError")
                    showStandardStreams = true
                }
                it.jvmArgs("-Xmx4G")
            }
        }
    }
}
'@
    Set-Content -Path $file -Value $content -Encoding UTF8
    Write-Host "Patched $($dir.Name)"
}

function Patch-RecordAndroid {
    $dir = Get-ChildItem -Path $pubCache -Directory -Filter "record_android-*" |
        Sort-Object Name -Descending | Select-Object -First 1
    if (-not $dir) { Write-Warning "record_android not found in pub cache"; return }
    $file = Join-Path $dir.FullName "android\build.gradle"
    $content = @'
plugins {
    id 'com.android.library'
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

android {
    namespace = 'com.llfbandit.record'
    compileSdk = flutter.compileSdkVersion

    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }

    sourceSets {
        main.java.srcDirs += 'src/main/kotlin'
    }

    defaultConfig {
        minSdk = 23
    }
}
'@
    Set-Content -Path $file -Value $content -Encoding UTF8
    Write-Host "Patched $($dir.Name)"
}

Patch-VideoPlayerAndroid
Patch-RecordAndroid
Write-Host "Done. Run: flutter run"
