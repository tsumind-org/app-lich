# PHIẾU BÀN GIAO - app Android Flutter (P5)

- **Mã phiếu**: BG-TW5JK (mã tạm, máy này chưa có sổ phiếu)
- **Từ**: agent-tsulich (phiên P5) - **Đến**: chủ dự án, rồi phiên P6
- **Thời điểm**: 15:30 11/12/2026
- **Trạng thái**: ĐÓNG (25/12/2026) - đã chạy trên máy thật 18/12/2026, `logs/STATE.md` điểm 3
- **Nhánh git**: `feat/p5-app-flutter`

## 1. Việc đã làm xong

### Cầu nối lõi Rust vào app

- `crates/tsulich-ffi`: biên `flutter_rust_bridge` 2.13.0, 7 hàm, trả JSON cùng hợp đồng với cầu
  nối WebAssembly của website.
- `crates/tsulich-core/src/api/json.rs`: phần tuần tự hoá **gom về lõi**, hai cầu nối dùng chung nên
  app và website không thể lệch hợp đồng. Cổng chặn:
  `crates/tsulich-ffi/tests/hop_dong_json_giong_cau_noi_web.rs` so từng chuỗi của hai cầu nối.
- `scripts/build-ffi-bridge.sh`: sinh lại cầu nối, **kiểm ba phiên bản** `flutter_rust_bridge`
  (crate, gói Dart, công cụ dòng lệnh) phải bằng nhau và thoát 4 nếu lệch.
- `apps/mobile/rust_builder/`: plugin cargokit, đã gỡ `ios/`, `macos/`, `linux/`, `windows/` theo
  ADR-0009 mục 2.4 và chỉ khai nền tảng `android`.

### App Flutter

- Khung ba tab (`IndexedStack` nên đổi tab không tính lại tháng), chủ đề Sáng/Tối dựng từ token của
  hệ, một locale `vi` duy nhất.
- Màn lịch tháng: lưới bảy cột, bấm ngày để xem chi tiết (can chi, tiết khí, 6 giờ hoàng đạo, ngày
  lễ), chuyển tháng, về hôm nay.
- Màn đổi ngày hai chiều, có hộp chọn tháng nhuận, lỗi hiện nguyên văn thông báo tiếng Việt của lõi.
- Màn cài đặt: 3 cài đặt hiển thị lưu trong thiết bị, thông tin phiên bản, hai liên kết ngoài đều
  qua modal xác nhận.
- `lib/theme/design_tokens.dart` sinh từ `.standards/tokens/design-tokens.json` bằng
  `scripts/build-flutter-tokens.py`, kèm cổng `--kiem` và test đối chiếu lại tệp JSON.

### Cổng kiểm mới

| Cổng | Việc | Đã thử âm |
| --- | --- | --- |
| `crates/tsulich-ffi/tests/ten_an_toan_voi_dart.rs` | Quét **cả** mã Rust và mã Dart đã sinh, so với 66 từ khoá Dart 3 | Có (bộ quét theo chữ ký hàm, bắt được cả sau khi `cargo fmt` gộp dòng) |
| `crates/tsulich-ffi/tests/khong_unsafe_trong_ma_nguoi_viet.rs` | `unsafe` chỉ được ở `frb_generated.rs` | Có |
| `scripts/check-android-permissions.sh` | Rà quyền trên manifest **đã gộp**, danh sách cho phép rỗng | Có: bơm `INTERNET` ⇒ thoát 1; quyền có `tools:node="remove"` ⇒ bỏ qua đúng; cờ lạ ⇒ thoát 2 |
| `scripts/build-flutter-tokens.py --kiem` | Token Dart không trôi khỏi bộ quy ước | Có: cờ lạ ⇒ thoát 2 |

Job `flutter` thêm vào `.github/workflows/ci.yml` (có cache Gradle theo `TESTING_QUALITY.md` mục
6.1); `pub` thêm vào `dependabot.yml`; cổng nền tảng đã dừng mở rộng sang `apps/mobile/lib`.

## 2. Việc cần chủ dự án làm (hai việc, gom một khối)

Cả hai nằm ngoài phạm vi agent và **chặn** phần "chạy được trên giả lập" của tiêu chí P5.

```bash
# 1. Chấp nhận giấy phép Android SDK.
#    Đây là chấp nhận điều khoản pháp lý của Google thay chủ dự án, thuộc nhóm Q
#    của AGENT_PROTOCOL mục 6.5 điểm 2, nên agent KHÔNG tự gõ.
export JAVA_HOME="$HOME/.local/opt/jdk-21.0.13.1+2"
export PATH="$HOME/.local/opt/flutter/bin:$PATH"
flutter doctor --android-licenses

# 2. Thêm tài khoản vào nhóm kvm để mở được giả lập Android.
#    Cần sudo, nên chủ dự án tự gõ (uỷ quyền của chủ dự án giữ nguyên rào chắn này).
sudo usermod -aG kvm "$USER"
#    Đăng xuất rồi đăng nhập lại để nhóm có hiệu lực, kiểm bằng:
groups | tr ' ' '\n' | grep kvm
```

Sau hai bước đó, phiên sau chạy được:

```bash
cd apps/mobile
flutter emulators --create --name tsulich-test
flutter emulators --launch tsulich-test
flutter run
```

## 3. Việc dang dở + bước tiếp theo CỤ THỂ

- [ ] **Chạy thật trên Android** (`LANGUAGE_SELECTION.md` mục 5.4 điểm 2, `MUST`). Test Rust và test
      widget chạy trên Linux **không** phát hiện bẫy nền tảng Android. Đây là Phase P8, nhưng một
      lần chạy sớm ở P6 sẽ rẻ hơn nhiều so với để dồn tới P8.
- [ ] **Đo ngân sách**: khởi động nguội ≤ 1,5 giây, APK ≤ 25 MB mỗi ABI
      (`LANGUAGE_SELECTION.md` mục 5.1). Chưa đo được vì chưa chạy thiết bị.
- [ ] **P6**: màn ngày/tuần/năm, widget màn hình chính, nhắc việc tại chỗ.
- [ ] **Cân nhắc gói `tsumind_ui`** của hệ ở P6: gói đó hiện chủ yếu là huy hiệu Pro
      (`TsuBadge`), mục tài khoản (`TsuAccountTile`) và kiểm quyền lợi JWS - ba thứ TsuLich **không
      có** (không bán gì theo ADR-0030, không tài khoản theo ADR-0008). Thêm vào bây giờ là thêm 4
      phụ thuộc mật mã vào chuỗi cung ứng mà không dùng một dòng nào. Đã ghi thành dòng P6b trong
      `docs/PLAN.md`.

## 4. File liên quan / đang khóa

| Đường dẫn | Lý do | Còn khóa? |
| --- | --- | --- |
| (không có) | P5 đã nhả hết khoá | Không |

## 5. Cảnh báo và quyết định quan trọng

- **Ba phiên bản `flutter_rust_bridge` phải bằng nhau**: crate (`Cargo.lock`), gói Dart
  (`pubspec.yaml`), công cụ (`flutter_rust_bridge_codegen`). Lệch nhau là lỗi **lúc chạy** chứ
  không phải lúc biên dịch. `scripts/build-ffi-bridge.sh` kiểm trước khi sinh.
- **`crates/tsulich-ffi` là crate duy nhất không dùng `[lints] workspace = true`.** Lý do:
  `forbid(unsafe_code)` của workspace không cho `#[allow]` ở bất kỳ đâu, kể cả cho mã sinh ra. Crate
  này hạ xuống `deny` và chỉ miễn đúng mô-đun `frb_generated`. Đừng "dọn dẹp" cho giống các crate
  khác: cổng `khong_unsafe_trong_ma_nguoi_viet.rs` đang giữ ranh giới đó.
- **Hai nơi là mã sinh ra, `MUST NOT` sửa tay**: `crates/tsulich-ffi/src/frb_generated.rs` và
  `apps/mobile/lib/src/rust/`. Sinh lại bằng `./scripts/build-ffi-bridge.sh`.
- **Flutter 3.50 tách Material ra gói `material_ui` riêng.** `import 'package:flutter/material.dart'`
  không còn đúng; và `material_ui` đã xuất `GlobalMaterialLocalizations.delegates` nên nhập thêm
  `flutter_localizations` sẽ trùng tên.
- **Test widget đặt màn hình 1000x2600.** Màn hình test mặc định 800x600 nhỏ hơn lưới lịch cộng thẻ
  chi tiết, nên `ListView` không dựng phần dưới và `find.text` không thấy nó - test đỏ vì lý do sai.
- **`flutter create` của Flutter 3.50 thêm `material_ui: ^1.1.0`** trong khi bản mới nhất là 1.13.0.
  Đã nâng.
- **Bản release đang ký bằng khoá debug** (mẫu của Flutter). `MUST NOT` phát hành bản này. Khoá ký
  thật thuộc nhóm D-06 ngoài phạm vi agent, cấu hình ở P9.
- **`isMinifyEnabled` và `isShrinkResources` đã bật** cho bản release kèm `proguard-rules.pro` giữ
  lớp keo FFI. Nếu app dựng xong mà sập ngay lần gọi lõi đầu tiên ở bản release, đó là chỗ phải xem
  trước tiên.
- **Máy này đã cài thêm ba thứ ngoài repo** (không chạm `/usr`, không cần `sudo`):
  `~/.local/opt/flutter` (3.50.2, đã tắt telemetry theo ADR-0008),
  `~/.local/opt/jdk-21.0.13.1+2` (Temurin, checksum đã đối chiếu), và Node 26.15.0 qua `nvm` (không
  đổi mặc định của máy). `.nvmrc` ghim Node cho repo này.

## 6. Trạng thái cổng kiểm

| Cổng | Kết quả |
| --- | --- |
| `cargo test --workspace` | **Xanh** (116 test) |
| `cargo clippy --workspace --all-targets -- -D warnings` | **Sạch** |
| `cargo fmt --all --check` | **Sạch** |
| `flutter analyze --fatal-infos` | **Sạch** (0 vấn đề) |
| `flutter test` | **Xanh** (35 test) |
| `python3 scripts/build-flutter-tokens.py --kiem` | **Đạt** |
| `./scripts/check-android-permissions.sh <manifest>` | **Đạt** (0 quyền) |
| `check-nen-tang-dung.py` (web + app + README) | **Đạt** (36 tệp) |
| `flutter build apk --debug` | **Đang chạy lần đầu** - kết quả ghi ở mục 7 |
| `./scripts/check-standards.sh` | Xem mục 7 |

## 7. Kết quả dựng APK lần đầu

Mục này điền sau khi lượt `flutter build apk --debug` đầu tiên xong. Lượt đó là lần đầu cargokit
biên dịch lõi Rust cho ba ABI Android trên máy này, nên nó phải tải thêm ba bộ thư viện chuẩn của
Rust và chạy NDK - lâu hơn hẳn các lượt sau.
