plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// SHA-256 chứng thư ký bản phát hành, ghim vào app lúc dựng. Một nguồn duy nhất:
// workflow phát hành đối chiếu chứng thư của APK đã ký với đúng tệp này.
val vanTayChungThu = rootProject.file("../../../data/android/apk-signing-cert.sha256").readText().trim()
require(Regex("[0-9a-f]{64}").matches(vanTayChungThu)) { "Vân tay chứng thư sai khuôn" }

// ABI đang được dựng, theo `flutter build apk --target-platform`. Flutter luôn cho
// cả ba ABI vào APK; thư viện của gói bên thứ ba và lõi Rust vì vậy lọt vào cả ABI
// không có `libflutter.so`, máy đó cài được app rồi sập ngay khi mở.
val abiDangDung: List<String> = (findProperty("target-platform") as String?).orEmpty()
    .split(",")
    .mapNotNull {
        mapOf("android-arm" to "armeabi-v7a", "android-arm64" to "arm64-v8a", "android-x64" to "x86_64")[it]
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
        // `--split-per-abi` tự chia, đặt thêm bộ lọc ở đây là xung đột cấu hình.
        if (abiDangDung.isNotEmpty() && findProperty("split-per-abi")?.toString() != "true") {
            ndk {
                abiFilters.clear()
                abiFilters.addAll(abiDangDung)
            }
        }
        buildConfigField("String", "VAN_TAY_CHUNG_THU", "\"$vanTayChungThu\"")
    }

    // Hai kênh phân phối, cùng tên gói và cùng khoá ký (docs/ARCHITECTURE.md mục 13).
    // `tructiep` là mặc định, khai ở `default-flavor` của pubspec.yaml.
    flavorDimensions += "kenh"
    productFlavors {
        create("tructiep") { dimension = "kenh" }
        create("play") { dimension = "kenh" }
    }

    buildFeatures {
        buildConfig = true
    }

    // Test đơn vị chạy trên JVM của máy dựng, không cần thiết bị.
    // `isReturnDefaultValues` để lớp `android.*` chưa cài đặt trả giá trị mặc
    // định thay vì ném lỗi; test ở đây cố ý chỉ chạm logic thuần.
    testOptions {
        unitTests.isReturnDefaultValues = true
    }

    buildTypes {
        release {
            // Ký debug để `flutter run --release` chạy được trên máy phát triển.
            // Bản phát hành được workflow ký LẠI bằng khoá thật trong Environment
            // `release`; bản ký debug tự hiện "Phiên bản không chính thức".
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
