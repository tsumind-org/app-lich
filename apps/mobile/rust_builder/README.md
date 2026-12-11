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

## Bẫy đã mất một phiên để tìm

`libname` ở `android/build.gradle` **không** quyết định tên tệp `.so`. cargokit chỉ dùng nó để đặt
tên task Gradle; tên tệp nó đi tìm là `lib` + `package.name` của crate **nguyên văn**. Cargo thì đổi
`-` thành `_`, nên tên gói có gạch ngang làm việc chép sang `jniLibs/` **im lặng không chép gì** và
`flutter build apk` vẫn thoát 0. Vì vậy `crates/tsulich-ffi/Cargo.toml` khai
`name = "tsulich_ffi"` và `MUST NOT` đổi lại.

Đầy đủ: `docs/ARCHITECTURE.md` mục 11.5. Cổng chặn: `./scripts/check-ffi-lib-name.sh` (một giây) và
`./scripts/check-apk-has-core.sh` (sau một lượt dựng APK).

`cargokit/` là bản **chép** từ cargokit, nên nâng `flutter_rust_bridge` nghĩa là chép lại cả thư
mục: `MUST NOT` vá tệp nào trong đó, bản vá sẽ mất mà không ai thấy.
