# PHIẾU BÀN GIAO - lõi Rust đã vào APK, nguyên nhân là tên gói có gạch ngang

- **Mã phiếu**: BG-TY4RK (mã tạm, máy này chưa có sổ phiếu)
- **Từ**: agent-tsulich (phiên sửa lỗi lõi không vào APK) - **Đến**: phiên sau
- **Thời điểm**: 21:05 11/12/2026
- **Trạng thái**: HOÀN THÀNH
- **Nhánh git**: `fix/p6b-loi-rust-vao-apk`, đã gộp fast-forward vào `main` (bốn commit)

Phiếu này đóng việc đỏ ở `BG-TX8MP` mục 2.

## 1. Việc đã làm xong

**Lỗi đã sửa: APK không chứa lõi Rust.** `./scripts/check-apk-has-core.sh` giờ **xanh**.

Nguyên nhân gốc **không** phải giả thuyết trong `BG-TX8MP` (cargokit không theo được AGP 8.9.1 +
Gradle 9.5). Chuỗi task Gradle hoạt động đúng: `cargokitCargoBuildTsulich_ffiDebug` chạy,
`mergeDebugNativeLibs` phụ thuộc nó đúng thứ tự, `jniLibs.srcDir` khai đúng. Sai ở **tên tệp**:

```
cargokit/build_tool/lib/src/artifacts_provider.dart
  getArtifactNames(libraryName: environment.crateInfo.packageName, ...)
    -> ['lib' + libraryName + '.so']                      // libtsulich-ffi.so
  .where((element) => File(element.path).existsSync())     // lọc rỗng
```

cargokit lấy `package.name` **nguyên văn**, Cargo thì đổi `-` thành `_` khi đặt tên tệp. Tệp thật là
`libtsulich_ffi.so`, cargokit tìm `libtsulich-ffi.so`, danh sách artifact rỗng ⇒ `build_gradle.dart`
vẫn `createSync` thư mục đích rồi chép **không tệp nào**, và không hàm nào trên đường đó coi "không
có artifact" là lỗi. Nên `flutter build apk` thoát 0.

`libname` ở `rust_builder/android/build.gradle` **không** liên quan: cargokit chỉ dùng nó để đặt tên
task Gradle (`plugin.gradle` dòng 156). Đó là lý do hướng điều tra ở `BG-TX8MP` điểm 3 nhìn thấy
"khớp" mà vẫn hỏng.

| Thay đổi | Tệp |
| --- | --- |
| `package.name` đổi `tsulich-ffi` ⇒ `tsulich_ffi`, kèm chú thích 17 dòng nêu lý do và cấm đổi lại | `crates/tsulich-ffi/Cargo.toml` |
| Cập nhật tên gói | `Cargo.lock` |
| **Cổng mới**: đối chiếu bốn nơi khai tên thư viện, trả lời trong một giây | `scripts/check-ffi-lib-name.sh` |
| Cổng APK lấy `libflutter.so` làm mốc ABI thay vì mọi thư mục trong `lib/` | `scripts/check-apk-has-core.sh` |
| Cổng mới chạy **trước** bước dựng APK; bỏ cảnh báo "đang đỏ" đã hết hiệu lực | `.github/workflows/ci.yml` |
| Mục 11.5 viết lại thành bản ghi nguyên nhân gốc; thêm mục 11.5b về mốc ABI; bỏ điểm 0 ở mục 11.6 | `docs/ARCHITECTURE.md` |
| Mục "Bẫy đã mất một phiên để tìm" | `apps/mobile/rust_builder/README.md` |
| Dòng Sửa và dòng Thêm | `CHANGELOG.md` |
| Đóng việc đỏ, hai quyết định mới, mẹo thứ ba cho phiếu `KN` | `logs/STATE.md` |

Thư mục vẫn là `crates/tsulich-ffi/` (gạch ngang) **cố ý**: đổi tên thư mục sẽ làm đường dẫn trong
sáu phiếu bàn giao đã lưu ghi sai, mà phiếu là bản ghi lịch sử. Lý do đầy đủ nằm ngay trong chú
thích đầu `Cargo.toml` của crate đó.

### Hai phương án đã loại

| Phương án | Vì sao loại |
| --- | --- |
| Vá `artifacts_provider.dart` thêm `replaceAll('-', '_')` | `apps/mobile/rust_builder/cargokit/` là bản **chép**, mỗi tệp còn ghi "copied from Cargokit". Nâng `flutter_rust_bridge` là chép lại cả thư mục ⇒ bản vá mất im lặng, lỗi quay lại |
| Thêm task Gradle riêng tự chép `.so` (hướng 2 của `BG-TX8MP`) | Để nguyên bước chép hỏng của cargokit rồi dựng đường song song cạnh nó; mất phần cargokit lo chọn target, cài target và cache theo băm crate |

### Lỗi thứ hai tìm thêm được: cổng APK đòi sai ABI

`lib/` của APK **không** phải danh sách ABI mà app chạy được. Nó là hợp của ABI bản dựng nhằm tới và
ABI mà AAR của gói bên thứ ba ship sẵn (`libdartjni.so` của `jni`,
`libdatastore_shared_counter.so` của `shared_preferences`). Đo được cả hai chiều lệch trong một ngày:

| Lượt dựng | `lib/` trong APK | Có `libflutter.so` | cargokit dựng |
| --- | --- | --- | --- |
| 16:00 (của `BG-TX8MP`) | arm64-v8a, armeabi-v7a, x86_64 | **chỉ** arm64-v8a | arm64, x86, x64 |
| 20:27 (sau khi sửa) | arm64-v8a, armeabi-v7a, x86_64 | cả ba | arm64, **armv7**, x86, x64 |

Ở lượt 16:00, `lib/armeabi-v7a/` chỉ có thư viện của gói bên thứ ba - không engine Flutter nên máy
armeabi-v7a không chạy được app đó. Cổng phiên bản cũ đòi lõi ở mọi thư mục trong `lib/` nên **sẽ
vẫn đỏ** sau khi sửa tên gói, ở một ABI mà app vốn không chạy được. Đã đổi mốc sang `libflutter.so`.
Lượt 20:27 cũng cho thấy chiều lệch còn lại: cargokit dựng x86 nhưng Gradle không đóng `lib/x86/`
vào APK.

### Số đo cuối phiên

| Cổng | Kết quả |
| --- | --- |
| `./scripts/check-apk-has-core.sh` | **XANH** - `libtsulich_ffi.so` ở cả arm64-v8a, armeabi-v7a, x86_64 |
| `./scripts/check-ffi-lib-name.sh` | **Đạt** (cổng mới) |
| `cargo test --workspace` | **Xanh**, 116 test |
| `cargo clippy --workspace --all-targets -- -D warnings` | **Sạch** |
| `cargo fmt --all --check` | **Sạch** |
| `flutter analyze --fatal-infos` | **Sạch**, 0 vấn đề |
| `flutter test` | **Xanh**, 50 test |
| `./scripts/check-standards.sh` | **Đạt** (15 lưu ý, đều là mã phiếu tạm) |
| `./scripts/check-android-permissions.sh` | **Đạt** |

Bốn nhánh cổng đều **đã thử âm** bằng APK thật đã gỡ bớt tệp và bằng tên gói đổi tạm:

| Thử âm | Mong đợi | Kết quả |
| --- | --- | --- |
| Tên gói đổi về `tsulich-ffi` | `check-ffi-lib-name.sh` đỏ, nêu cả bốn chỗ lệch | Đúng, thoát 1 |
| Gỡ `lib/armeabi-v7a/libtsulich_ffi.so` | `check-apk-has-core.sh` đỏ | Đúng, thoát 1 |
| Gỡ cả engine và lõi ở armeabi-v7a | xanh kèm LƯU Ý, không đòi lõi ở ABI đó | Đúng, thoát 0 |
| Gỡ `libflutter.so` ở mọi ABI | đỏ, "bản dựng hỏng" | Đúng, thoát 1 |

Lượt dựng lại mất khoảng **27 phút**: đổi tên gói làm băm crate đổi nên cargokit dựng lại cả bốn ABI.

## 2. Việc dang dở + bước tiếp theo CỤ THỂ

Không có việc dang dở từ phiên này. Hàng đợi tiếp theo giữ nguyên như `logs/STATE.md`:

- [ ] **P6 phần còn lại**: widget màn hình chính, nhắc việc tại chỗ. Cả hai **chặn** vì cần thiết bị
      thật (widget cần `AppWidgetProvider`, nhắc việc cần `AlarmManager`), chờ hai việc của chủ dự
      án ở phiếu `BG-TW5JK` mục 2.
- [ ] **P7** Tài sản nhận diện: logo, favicon, icon, phông tự lưu trữ, lớp bản sắc màu.

Việc **mở ra được** sau phiếu này: chạy app thật trên thiết bị hoặc giả lập (P8). Trước phiếu này
việc đó vô nghĩa vì app sập ở lần gọi lõi đầu tiên; giờ APK đã có lõi nên chỉ còn chờ chủ dự án
duyệt giấy phép SDK và quyền `kvm`.

## 3. File liên quan / đang khóa

| Đường dẫn | Lý do | Còn khóa? |
| --- | --- | --- |
| (không có) | Đã nhả hết khoá trong `logs/LOCKS.md` | Không |

## 4. Yêu cầu gửi agent đang giữ khóa (nếu có)

Không có.

## 5. Cảnh báo và quyết định quan trọng

- **`MUST NOT` đổi `package.name` của `crates/tsulich-ffi` về gạch ngang** cho "giống hai crate còn
  lại". Đó chính là lỗi vừa sửa. Chú thích trong `Cargo.toml` và
  `./scripts/check-ffi-lib-name.sh` canh chỗ này.
- **`MUST NOT` vá tệp nào trong `apps/mobile/rust_builder/cargokit/`.** Đó là bản chép, nâng
  `flutter_rust_bridge` sẽ chép lại và bản vá mất không ai thấy.
- **Tên gói crate mới cho cargokit `MUST` dùng gạch dưới** nếu sau này thêm crate FFI thứ hai.
- Mọi cảnh báo của `BG-TX8MP` mục 5 vẫn còn hiệu lực: ba phiên bản `flutter_rust_bridge` phải bằng
  nhau; hai nơi là mã sinh ra không sửa tay; không sinh lại bảng đối chiếu để làm test xanh;
  `-Xmx3G` trong `gradle.properties` đừng nâng lại; script không đặt tên bắt đầu bằng `kiem-quyen`;
  `crates/tsulich-ffi` cố ý không dùng `[lints] workspace = true`.

## 6. Trạng thái cổng kiểm

- [x] `./scripts/check-standards.sh` đạt
- [x] Lint và test đạt (116 test Rust, 50 test Flutter, clippy và analyze sạch)
- [x] `git status` sạch ngoài phạm vi bàn giao

## 7. Bản dựng còn giữ lại

| Thư mục | Cỡ | Vì sao giữ |
| --- | --- | --- |
| `apps/mobile/build/` | khoảng 2,3 GB | Chứa APK vừa dựng, là bằng chứng cổng xanh. Dựng lại mất 27 phút |
| `target/` | khoảng 1,0 GB | Cache Cargo |

Xoá an toàn bất cứ lúc nào: `cd apps/mobile && flutter clean && cd ../.. && cargo clean`.

## 8. Chạy thật trên Android (làm thêm trong cùng phiên)

Chủ dự án đã nhận giấy phép Android SDK và cấp quyền `kvm`, nên phiên này chạy luôn bước kiểm thật
thay vì để sang P8. **Yêu cầu `MUST` của `LANGUAGE_SELECTION.md` mục 5.4 điểm 2 đã đạt.**

Cài thêm vào `~/Android/Sdk` (không chạm `/usr`, không `sudo`): gói `emulator` 37.3.10 và ảnh
`system-images;android-36;default;x86_64` (2,0 GB). Cố ý **không** lấy bản `google_apis`: dự án
không có tài khoản (ADR-0008) và không gọi mạng, nên Play services là phụ thuộc thừa.

Máy ảo `tsulich_a36_x86_64` (pixel_6, Android 36, x86_64, KVM dùng được ngay nhờ ACL của
`systemd-logind`, không phải đăng xuất). Cài `app-debug.apk` rồi mở app:

| Màn | Lõi trả về | Đúng? |
| --- | --- | --- |
| Hôm nay | 11/12/2026 ⇒ mùng 3 tháng 11 năm Bính Ngọ; ngày Kỷ Mùi, tháng Canh Tý, năm Bính Ngọ; tiết khí Đại tuyết; 6 giờ hoàng đạo; tuần 50 | Có |
| Lịch tháng | lưới tháng 12/2026 có số âm từng ô, mùng 1 tháng 11 rơi vào 09/12 | Có |
| Năm | Tết 2026 ngày 17/02; năm thường, không tháng nhuận; 354 ngày, 12 tháng âm; đủ 24 tiết khí kèm nhãn Trung khí | Có |
| Đổi ngày | hai chiều, ô tháng nhuận, ghi dải 1900-2100 | Dựng đúng |
| Cài đặt | - | Dựng đúng |

`logcat`: **không** dòng `Failed to load dynamic library` nào, **không** ngoại lệ Dart nào. Ba dòng
`dlopen failed` trong log là `libcom.android.media.swcodec.apexcodecs.so` của chính máy ảo, PID khác
app. Thư viện nạp thẳng từ APK (`base.apk!/lib/x86_64/`) vì AGP đặt `extractNativeLibs=false`, nên
thư mục `lib/x86_64/` của app đã cài rỗng là **đúng**, không phải dấu hiệu lỗi.

### Chưa làm được, để P8

- **Chạy trên máy thật.** Giả lập x86_64 không chứng minh nhánh `arm64-v8a` và `armeabi-v7a` của
  lõi chạy đúng, dù hai nhánh ấy đã có trong APK. Cắm một máy Android bật gỡ lỗi USB là đủ.
- **Ngân sách khởi động nguội ≤ 1,5 giây và APK ≤ 25 MB mỗi ABI.** Số đo trên giả lập (26,4 giây
  tới khung đầu) **không dùng được**: bản debug chạy JIT trên giả lập render bằng phần mềm
  (`swiftshader_indirect`). Phải đo bản release trên máy thật.

## 9. Kết quả xử lý (agent nhận điền sau khi thực hiện)

- 12/12/2026, phiên P4c (hoàn thiện website) nhận phiếu: **không có việc nào của phiếu này còn phải
  làm**. Ba cảnh báo ở mục 5 đã tuân thủ nguyên vẹn (không đổi `package.name`, không chạm
  `cargokit/`, `-Xmx3G` giữ nguyên).
- Dùng lại bản dựng mà phiếu giữ ở mục 7: giả lập `tsulich_a36_x86_64` + APK debug để **chụp 10 ảnh
  thật của app** cho website. Nhờ đó khép luôn việc "ảnh và video app" còn mở của phiếu `BG-TV2HC`
  (phần ảnh; phần video để P9 vì cần nơi tự lưu trữ).
- Phát hiện thêm một lỗi hiển thị khi chụp ảnh: nhãn ngày lễ trong ô lịch bị cắt không dấu ba chấm.
  Đã sửa trong cùng phiên (`apps/mobile/lib/features/calendar/month_grid.dart`), 50 test Flutter
  xanh, `flutter analyze --fatal-infos` sạch. Chi tiết: phiếu `BG-TZ8NQ`.
