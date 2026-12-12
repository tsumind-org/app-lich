plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.tsumind.tsulich"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Định danh gói đã chốt từ Phase P0 và KHÔNG đổi về sau
        // (docs/ARCHITECTURE.md mục 2, bẫy TSUMIND_MIGRATION 0.5.1).
        applicationId = "com.tsumind.tsulich"
        // Ghim minSdk thay vì theo mặc định của Flutter: `rust_builder` phải khai
        // đúng con số này, lệch nhau thì Gradle báo lỗi khó hiểu lúc gộp.
        // 24 (Android 7.0) phủ gần như toàn bộ thiết bị đang dùng.
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Test đơn vị chạy trên JVM của máy dựng, không cần thiết bị.
    // `isReturnDefaultValues` để lớp `android.*` chưa cài đặt trả giá trị mặc
    // định thay vì ném lỗi; test ở đây cố ý chỉ chạm logic thuần.
    testOptions {
        unitTests.isReturnDefaultValues = true
    }

    buildTypes {
        release {
            // Khoá ký thật nằm ngoài phạm vi agent (SECURITY_BASELINE nhóm D-06)
            // và được cấu hình ở Phase P9 cùng cổng APP_INTEGRITY 8.1. Tới lúc
            // đó bản release vẫn ký bằng khoá debug để `flutter run --release`
            // chạy được; KHÔNG phát hành bản ký bằng khoá này.
            signingConfig = signingConfigs.getByName("debug")

            // Ngân sách APK <= 25 MB mỗi ABI (LANGUAGE_SELECTION.md mục 5.1):
            // cắt mã và tài nguyên không dùng tới.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

dependencies {
    // Chỉ cho test đơn vị JVM: không vào APK.
    testImplementation("junit:junit:4.13.2")
    // Bản `org.json` thật: bản trong android.jar của test đơn vị chỉ là khung
    // rỗng, mọi phương thức ném UnsupportedOperationException.
    testImplementation("org.json:json:20250517")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
