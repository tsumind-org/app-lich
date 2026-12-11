# `rust_lib_tsulich` - lớp keo dựng lõi Rust cho app

Plugin Flutter cục bộ, **không phải mã sản phẩm**. Việc duy nhất của nó: gọi
[cargokit](https://github.com/irondash/cargokit) trong lúc Gradle dựng APK, để
biên dịch `crates/tsulich-ffi` cho từng ABI Android rồi gói thư viện động vào
APK.

| Tệp | Việc |
| --- | --- |
| `android/build.gradle` | Khai `manifestDir` trỏ tới `crates/tsulich-ffi` và `libname = tsulich_ffi` |
| `cargokit/` | Mã của cargokit, đi kèm `flutter_rust_bridge`. **Không sửa tay** |
| `pubspec.yaml` | Chỉ khai nền tảng **android**; `ios/`, `macos/`, `linux/`, `windows/` đã gỡ theo ADR-0009 mục 2.4 |

Sinh lại cầu nối sau khi đổi `crates/tsulich-ffi/src/api/`:

```bash
./scripts/build-ffi-bridge.sh
```

`MUST NOT` sửa `apps/mobile/lib/src/rust/` và `crates/tsulich-ffi/src/frb_generated.rs`
bằng tay: lần sinh kế tiếp ghi đè toàn bộ.
