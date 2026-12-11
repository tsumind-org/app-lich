# `apps/mobile` - app Android TsuLich

Lớp giao diện của TsuLich trên Android. Mọi phép tính lịch nằm ở lõi Rust
(`crates/tsulich-core`) và vào đây qua `flutter_rust_bridge`; app này chỉ hiển thị và nhận nhập.

Kiến trúc, các quyết định và việc còn mở: [`docs/ARCHITECTURE.md`](../../docs/ARCHITECTURE.md)
mục 11. Đọc [`AGENTS.md`](../../AGENTS.md) trước khi sửa.

## Chạy

Cần Flutter (phiên bản ở `pubspec.yaml`), JDK 17 trở lên, Android SDK và NDK.

```bash
flutter pub get
flutter analyze --fatal-infos    # cảnh báo và info đều chặn
flutter test
flutter run                      # cần thiết bị hoặc giả lập
```

## Hai nơi là mã sinh ra

`MUST NOT` sửa tay, vì lần sinh kế tiếp ghi đè toàn bộ:

| Đường dẫn | Sinh bằng |
| --- | --- |
| `lib/src/rust/` | `./scripts/build-ffi-bridge.sh` (từ gốc repo) |
| `lib/l10n/generated/` | `flutter gen-l10n` (từ `lib/l10n/app_vi.arb`) |
| `lib/theme/design_tokens.dart` | `python3 scripts/build-flutter-tokens.py` (từ `.standards/tokens/`) |

Hai tệp đầu nằm trong `.gitignore`. Tệp token **được commit** vì `flutter analyze` cần nó có sẵn;
cổng `scripts/build-flutter-tokens.py --kiem` và `test/theme/design_tokens_test.dart` chặn nó trôi
khỏi bộ quy ước.

## Những thứ app này cố ý KHÔNG có

| Không có | Vì sao |
| --- | --- |
| Tài khoản, đăng nhập | ADR-0008: dữ liệu tuyệt đối ở thiết bị |
| Nút đổi giao diện Sáng/Tối | `PRODUCT_POLICY.md` mục 1: đi theo hệ điều hành |
| Quảng cáo, mua trong app | ADR-0030 |
| Quyền Android nào | Xem lịch không cần quyền gì; cổng `scripts/check-android-permissions.sh` giữ danh sách cho phép ở mức rỗng |
| Sao lưu đám mây của hệ điều hành | ADR-0008 mục 2.2: `allowBackup="false"` + `data_extraction_rules.xml` |
| Tệp chuỗi tiếng Anh | ADR-0021: sản phẩm chỉ làm tiếng Việt |

Thêm bất kỳ mục nào ở bảng trên là đảo một quyết định đã chốt, nên `MUST` qua chủ dự án
(`AGENT_PROTOCOL.md` mục 6.5 điểm 2).

## Test

Test widget dùng `test/services/fake_calendar_service.dart` thay cho lõi thật: môi trường test
Flutter trên máy chủ không nạp được thư viện động của Rust. Số liệu trong bản giả **lấy từ lõi
thật**; cập nhật bằng:

```bash
cargo run -p tsulich-wasm --example in_json_mot_ngay -- 2026 12 11
```
