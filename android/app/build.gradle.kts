import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// google-services.json không commit (android/.gitignore); thiếu file thì bỏ plugin để build vẫn chạy.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}

// Khoá ký chỉ có ở máy phát hành và CI (android/key.properties, không commit — ADR-E10 mục 5).
val keyProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

android {
    namespace = "vn.travelconnect.app"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications yêu cầu (TASK-152).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Tên gói phát hành: không đổi được sau lần đầu lên Play (ADR-E08).
        applicationId = "vn.travelconnect.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 26
        targetSdk = 36
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
        }
        create("staging") {
            dimension = "env"
            applicationIdSuffix = ".staging"
        }
        create("prod") {
            dimension = "env"
        }
    }

    // Màn log lắc máy: cầu nối đọc cảm biến chỉ có ở dev và staging, prod nhận bản rỗng cùng tên lớp.
    sourceSets {
        getByName("dev") { kotlin.srcDir("src/debugTools/kotlin") }
        getByName("staging") { kotlin.srcDir("src/debugTools/kotlin") }
        getByName("prod") { kotlin.srcDir("src/noDebugTools/kotlin") }
    }

    signingConfigs {
        if (!keyProperties.isEmpty) {
            create("upload") {
                storeFile = rootProject.file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Không có key.properties thì ký khoá debug để build thử trên máy; CD từ chối phát hành bản đó.
            signingConfig = signingConfigs.findByName("upload") ?: signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}
