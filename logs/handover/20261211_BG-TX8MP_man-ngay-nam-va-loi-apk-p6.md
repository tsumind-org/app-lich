# PHIẾU BÀN GIAO - màn ngày, màn năm, và lỗi lõi Rust không vào APK (P6)

- **Mã phiếu**: BG-TX8MP (mã tạm, máy này chưa có sổ phiếu)
- **Từ**: agent-tsulich (phiên P1-P6) - **Đến**: phiên sau
- **Thời điểm**: 16:20 11/12/2026
- **Trạng thái**: HOÀN THÀNH - lỗi ở mục 2 đã xử lý, xem mục 9
- **Nhánh git**: `feat/p6-man-ngay-tuan-nam`

## 1. Phiên này đã làm những gì

Năm phase, tất cả đã commit vào `main` trừ P6 còn ở nhánh:

| Phase | Việc | Trạng thái |
| --- | --- | --- |
| **P1** | Lõi lịch Rust + bộ đối chiếu 1900-2100 | **Xong** |
| **P2** | Can chi, tiết khí, ngày lễ, giờ hoàng đạo, biên API | **Xong** |
| **P3** | 4 workflow CI, `deny.toml`, dependabot, `network-egress.json` | Phần tệp **xong**; phần GitHub chờ chủ dự án (phiếu `BG-TM4VX`) |
| **P4** | Website `lich.tsumind.com` | Dựng **xong**; triển khai chờ P3 |
| **P5** | App Android + cầu nối `flutter_rust_bridge` | Mã **xong**; APK thiếu lõi, xem mục 2 |
| **P6** | Màn ngày, màn năm, khung năm tab dựng chậm | Màn hình **xong**; widget và nhắc việc cần thiết bị |

Số đo cuối phiên:

| Cổng | Kết quả |
| --- | --- |
| `cargo test --workspace` | **Xanh**, 116 test |
| `cargo clippy --workspace --all-targets -- -D warnings` | **Sạch** |
| `cargo fmt --all --check` | **Sạch** |
| `flutter analyze --fatal-infos` | **Sạch**, 0 vấn đề |
| `flutter test` | **Xanh**, 50 test |
| `npm run typecheck` (apps/web) | **0 lỗi** |
| `npm run check:budget` (apps/web) | **Đạt** - JS ban đầu 2,0 KB gzip trên ngân sách 170 KB |
| `./scripts/check-standards.sh` | **Đạt** |
| `./scripts/check-android-permissions.sh` | **Đạt** |
| `./scripts/check-apk-has-core.sh` | **ĐỎ** - mục 2 |

## 2. 🔴 Lỗi đang mở: lõi Rust không vào APK

**Việc đầu tiên của phiên sau.** Mọi việc còn lại của app đều chặn sau nó.

Đo ngày 11/12/2026, `flutter build apk --debug`:

| Bước | Kết quả |
| --- | --- |
| cargokit biên dịch lõi | **Xong** - bốn `.so` ở `apps/mobile/build/rust_lib_tsulich/build/<target>/debug/` |
| Chép sang `jniLibs/` | **Không** - `apps/mobile/build/rust_lib_tsulich/jniLibs/debug/` rỗng |
| Thư viện trong APK | **Không có** `libtsulich_ffi.so` ở ABI nào (APK có `arm64-v8a`, `armeabi-v7a`, `x86_64`) |
| `flutter build apk` | **Thoát 0**, không báo gì |

Hệ quả: app cài được, mở được, rồi sập ở lần gọi lõi lịch đầu tiên với
`Invalid argument(s): Failed to load dynamic library`.

Cổng `./scripts/check-apk-has-core.sh` đã viết và đang đỏ đúng như mong đợi; nó in luôn ba bước
kiểm. Hướng điều tra đầy đủ: `docs/ARCHITECTURE.md` mục 11.5. Tóm lại:

1. Xem task Gradle của plugin có tồn tại không:
   ```bash
   cd apps/mobile/android && ./gradlew :rust_lib_tsulich:tasks --all
   ```
   Nghi vấn chính: cargokit (bản đi kèm `flutter_rust_bridge` 2.13.0) gắn việc chép `.so` vào một
   task của `com.android.library`, mà máy này đang dùng **AGP 8.9.1 + Gradle 9.5** - mới hơn bản
   cargokit đó biết. Tên task có thể đã đổi, nên việc chép không bao giờ chạy.
2. Nếu đúng vậy, hai hướng, chọn hướng 1 trước:
   - **Hướng 1**: nâng cargokit. Kiểm bản `flutter_rust_bridge` mới (2.14.x) có cargokit mới hơn
     không. Nhớ nâng **ba chỗ cùng lúc** (crate, gói Dart, công cụ) - `scripts/build-ffi-bridge.sh`
     sẽ chặn nếu lệch.
   - **Hướng 2**: thêm một task Gradle của riêng repo, chép từ
     `build/rust_lib_tsulich/build/<target>/<profile>/libtsulich_ffi.so` sang
     `src/main/jniLibs/<abi>/`. Rẻ, không phụ thuộc cargokit, nhưng mất phần cargokit lo giúp
     (chọn target, cài target, cache). Nếu làm hướng này thì `MUST` ghi một ADR của repo.
3. Xong thì `./scripts/check-apk-has-core.sh` phải xanh, rồi mới chạy trên thiết bị.

**Lệnh dựng lại** (hai biến môi trường là bắt buộc, máy không đặt sẵn):

```bash
export JAVA_HOME="$HOME/.local/opt/jdk-21.0.13.1+2"
export PATH="$HOME/.local/opt/flutter/bin:$HOME/.cargo/bin:$PATH"
export ANDROID_HOME="$HOME/Android/Sdk"
cd apps/mobile && flutter build apk --debug
```

Lượt dựng đầu mất **1494 giây**; các lượt sau nhanh hơn nhiều vì cargokit cache theo băm của crate.

## 3. Hai việc của chủ dự án (đã gom, chưa làm)

Cả hai nằm ngoài phạm vi agent và không chặn việc ở mục 2.

1. **Phiếu `BG-TM4VX` mục 2.1**: tạo repo `tsumind-org/app-lich`, đẩy `main`, bật giám sát, áp
   ruleset. Kèm quyết định cho điểm chặn ADR-0011 (khuyên dùng: cấp token cho `tsumind-tsudev`).
2. **Phiếu `BG-TW5JK` mục 2**: duyệt giấy phép Android SDK và thêm tài khoản vào nhóm `kvm`:
   ```bash
   export JAVA_HOME="$HOME/.local/opt/jdk-21.0.13.1+2"
   export PATH="$HOME/.local/opt/flutter/bin:$PATH"
   flutter doctor --android-licenses
   sudo usermod -aG kvm "$USER"      # đăng xuất rồi đăng nhập lại
   ```

## 4. File liên quan / đang khóa

| Đường dẫn | Lý do | Còn khóa? |
| --- | --- | --- |
| (không có) | Đã nhả hết khoá | Không |

## 5. Cảnh báo cho phiên sau

- **Ba phiên bản `flutter_rust_bridge` phải bằng nhau** (crate, gói Dart, công cụ dòng lệnh); lệch
  là lỗi lúc chạy. `scripts/build-ffi-bridge.sh` kiểm trước khi sinh.
- **Hai nơi là mã sinh ra, `MUST NOT` sửa tay**: `crates/tsulich-ffi/src/frb_generated.rs` và
  `apps/mobile/lib/src/rust/`.
- **`MUST NOT` sinh lại bảng đối chiếu** trong `crates/tsulich-core/tests/doi-chieu/` để làm test
  xanh. Bảng sinh từ thuật toán thứ hai; test đỏ nghĩa là một trong hai bên sai.
- **Gradle trên máy này phải giới hạn bộ nhớ.** Mẫu của Flutter xin 12 GB trên máy 9,8 GB và
  `earlyoom` giết daemon giữa lúc dựng; Gradle báo `daemon disappeared unexpectedly`, không nói gì
  về bộ nhớ. Đã hạ xuống `-Xmx3G` trong `apps/mobile/android/gradle.properties`. Đừng nâng lại.
- **Script của repo `SHOULD NOT` đặt tên bắt đầu bằng `kiem-quyen`**: hook `quyen-guard.py` của máy
  chặn vì khớp mẫu công cụ áp quyền hệ thống.
- **`crates/tsulich-ffi` cố ý không dùng `[lints] workspace = true`**; xem `docs/ARCHITECTURE.md`
  mục 11.2 trước khi "dọn dẹp" cho giống các crate khác.
- **Ba thứ cài thêm ngoài repo** (không chạm `/usr`, không `sudo`): `~/.local/opt/flutter` (3.50.2,
  đã tắt telemetry), `~/.local/opt/jdk-21.0.13.1+2` (checksum đã đối chiếu), Node 26.15.0 qua
  `nvm` (không đổi mặc định của máy; `.nvmrc` ghim cho repo này).

## 6. Phiếu cần gửi khi máy có sổ phiếu

Máy này chưa có `tsu-phieu` nên mã phiếu đều là mã tạm và chưa gửi được phiếu liên dự án. Phiên trên
máy agent `MUST` làm ba việc:

1. `tsu-phieu chinh-thuc` cho sáu phiếu mã tạm trong `logs/handover/`.
2. Phiếu **`WEB`** đã soạn sẵn ở `~/projects/tsudev/logs/handover/20261211_WEB-TR7KQ_tsulich.md`
   (repo website chính, **chưa commit** theo đúng `AGENT_PROTOCOL.md` mục 7.2).
3. Phiếu **`KN`** cho bộ quy ước, ba mẹo dùng lại được toàn hệ:
   - Cấu hình bộ nhớ Gradle cho máy 8-16 GB (nên vào `TESTING_QUALITY.md` mục 6.1) - mẫu Flutter
     làm daemon bị OOM killer giết, và thông báo lỗi không nói gì về bộ nhớ.
   - **`flutter build apk` thoát 0 dù lõi Rust không vào APK** - đây là bẫy nghiêm trọng cho mọi
     repo dùng `flutter_rust_bridge`, và `LANGUAGE_SELECTION.md` mục 5.4 hiện chưa nói tới. Nên
     thêm một điểm 5 vào mục đó, kèm mẫu cổng `scripts/check-apk-has-core.sh`.
   - Script repo không đặt tên bắt đầu bằng `kiem-quyen` (hook máy chặn).

## 7. Bản dựng CỐ Ý giữ lại

`DISK_AND_WSL_SAFETY.md` mục 6 đòi dọn bản build khi đóng phiên. Phiên này giữ lại hai thư mục, có
lý do:

| Thư mục | Cỡ | Vì sao giữ |
| --- | --- | --- |
| `apps/mobile/build/` | 2,2 GB | **Là bằng chứng của lỗi ở mục 2**: `rust_lib_tsulich/build/<target>/debug/*.so` có đủ bốn tệp, `rust_lib_tsulich/jniLibs/` rỗng. Xoá đi thì phiên sau phải dựng lại 1494 giây trước khi thấy lại điều đó |
| `target/` | 1,0 GB | Cache của Cargo; dựng lại tốn khoảng 15 phút cho cả bốn ABI Android |

Ổ đĩa còn 290 GB trống nên không gấp. Xoá được an toàn bất cứ lúc nào bằng:

```bash
cd apps/mobile && flutter clean && cd ../.. && cargo clean
```

`apps/web/node_modules` (221 MB) giữ theo lệ thường; `npm ci` dựng lại được từ `package-lock.json`.

## 8. Trạng thái cổng kiểm

Xem bảng ở mục 1.

## 9. Kết quả xử lý (phiên sửa lỗi APK điền, 21:08 11/12/2026)

Lỗi ở mục 2 **đã sửa**, `./scripts/check-apk-has-core.sh` xanh. Phiếu xử lý: `BG-TY4RK`.

Nguyên nhân gốc **khác** giả thuyết ở mục 2. Không phải AGP 8.9.1 + Gradle 9.5: chuỗi task Gradle
chạy đúng thứ tự. cargokit lấy `package.name` của crate FFI **nguyên văn** làm tên tệp `.so` nó đi
tìm (`artifacts_provider.dart` -> `getArtifactNames()`), còn Cargo đổi `-` thành `_` khi đặt tên
tệp. Nó tìm `libtsulich-ffi.so`, tệp thật là `libtsulich_ffi.so`, danh sách artifact bị
`.where(existsSync)` lọc rỗng, nên bước chép sang `jniLibs/` tạo thư mục đích rồi chép **không tệp
nào** - và không hàm nào trên đường đó coi "không có artifact" là lỗi.

Điểm 3 của mục 2 ("`libname` phải khớp tên crate... nên khớp") vì vậy nhìn thấy đúng mà vẫn hỏng:
`libname` ở `build.gradle` chỉ dùng để đặt tên task Gradle, không quyết định tên tệp.

Khắc phục: đổi tên gói thành `tsulich_ffi`. Không chọn hướng 1 (bản `flutter_rust_bridge` mới hơn)
vì lỗi không nằm ở phiên bản cargokit, cũng không chọn hướng 2 (task Gradle riêng) vì nó dựng đường
song song cạnh một bước chép vốn sửa được. Lý do đầy đủ: `BG-TY4RK` mục 1.

Tìm thêm một lỗi thứ hai trong chính cổng kiểm: nó đòi lõi ở **mọi** thư mục trong `lib/` của APK,
trong khi AAR của gói bên thứ ba ship sẵn ABI mà bản dựng không nhằm tới. Cổng đã đổi mốc sang
`libflutter.so`. Chi tiết `BG-TY4RK` và `docs/ARCHITECTURE.md` mục 11.5b.
