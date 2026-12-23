# TsuLich

> Lịch Việt âm dương xem được khi không có mạng - thuộc hệ sinh thái TsuMIND.

[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/tsumind-org/app-lich/badge)](https://scorecard.dev/viewer/?uri=github.com/tsumind-org/app-lich)
[![CI](https://github.com/tsumind-org/app-lich/actions/workflows/ci.yml/badge.svg)](https://github.com/tsumind-org/app-lich/actions/workflows/ci.yml)
[![Giấy phép: AGPL-3.0](https://img.shields.io/badge/Gi%E1%BA%A5y%20ph%C3%A9p-AGPL--3.0-blue.svg)](LICENSE)

## Giới thiệu

**TsuLich** (tên đầy đủ: *Lịch Việt âm dương*) cho xem ngày, tháng, năm theo cả lịch dương và lịch
âm Việt Nam, kèm can chi, tiết khí và ngày lễ. Toàn bộ phép tính chạy trên thiết bị, không cần
mạng, không tài khoản, không quảng cáo. Dự án thuộc hệ sinh thái **TsuMIND**.

Lịch âm trong TsuLich tính theo múi giờ Việt Nam (UTC+7 từ năm 1968, UTC+8 trước đó), nên ngày Tết
và ngày nhuận khớp với lịch dùng ở Việt Nam - không phải lịch âm theo múi giờ Bắc Kinh.

## Tính năng

Lõi lịch và website đã chạy được; app Android đang làm. Phạm vi từng phase: xem
[`docs/PLAN.md`](docs/PLAN.md).

- Lịch tháng âm dương, đổi ngày hai chiều trong dải **1900-2100** (có tháng nhuận)
- Can chi năm, tháng, ngày, giờ; 24 tiết khí; ngày lễ Việt Nam; giờ hoàng đạo
- Dữ liệu chỉ ở thiết bị, không đồng bộ lên máy chủ nào
- Một lõi Rust duy nhất dùng cho cả app và website (qua WebAssembly), nên hai nền tảng không bao
  giờ ra hai kết quả khác nhau

## Yêu cầu hệ thống

- Android: **7.0** trở lên (`minSdk 24`)
- Website: trình duyệt hỗ trợ WebAssembly

## Cài đặt

Tải gói cài Android ở https://lich.tsumind.com/tai-ve, kèm mã SHA-256 và cách kiểm tệp. App tự báo khi có bản
mới. Google Play: dự kiến ở phase P10.

## Sử dụng

Xem [`lich.tsumind.com`](https://lich.tsumind.com) (đang xây dựng).

## Phát triển

Cần Rust (phiên bản ghim ở `rust-toolchain.toml`) và Node (phiên bản ghim ở `.nvmrc`).

```bash
./scripts/sync-standards.sh --check   # đối chiếu bộ quy ước với bản trung tâm
./scripts/check-standards.sh          # cổng kiểm quy ước

cargo test --workspace                # lõi lịch, gồm bộ đối chiếu 1900-2100
cargo clippy --workspace --all-targets -- -D warnings
cargo run --release -p tsulich-core --example panic_qua_bien_api   # lớp chặn panic ở biên API

cd apps/web && npm ci && npm run build   # website (tự dựng lõi sang WebAssembly)
npm run typecheck && npm run check:budget

cd apps/mobile && flutter pub get        # app Android
flutter analyze --fatal-infos && flutter test
```

Đổi biên FFI (`crates/tsulich-ffi/src/api/`) thì `MUST` sinh lại cầu nối:

```bash
./scripts/build-ffi-bridge.sh
```

Thay đổi chạm `crates/tsulich-core` `MUST` chạy lại trọn bộ dữ liệu đối chiếu 1900-2100 và
`MUST NOT` sinh lại bảng trong `crates/tsulich-core/tests/doi-chieu/` để làm test xanh - xem
[`CONTRIBUTING.md`](CONTRIBUTING.md).

Đọc [`AGENTS.md`](AGENTS.md) trước khi sửa bất cứ thứ gì. Kiến trúc và các quyết định:
[`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md). Mô hình đe doạ:
[`docs/THREAT_MODEL.md`](docs/THREAT_MODEL.md).

## Quy ước đặt tên

Xem [`.standards/docs/NAMING_CONVENTION.md`](.standards/docs/NAMING_CONVENTION.md).

## English summary

**TsuLich** (full name *Lịch Việt âm dương*, "Vietnamese lunisolar calendar") shows any date in both
the Gregorian and the Vietnamese lunar calendar, together with the sexagenary cycle (can chi), the
24 solar terms (tiết khí), Vietnamese holidays and the auspicious hours. Everything is computed on
the device and works offline; the app goes online only to check for and download signed updates. No account, no advertising, no telemetry. It is part of the TsuMIND
ecosystem.

The lunar calendar is computed in Vietnamese local time (UTC+7 since 1968, UTC+8 before that), so
Tết and the leap months match the calendar actually used in Vietnam rather than the Beijing-time
Chinese lunar calendar. A single Rust core serves both the Android app (via `flutter_rust_bridge`)
and the website (via WebAssembly), so the two platforms can never disagree.

| | |
| --- | --- |
| Website | https://lich.tsumind.com |
| Android | 7.0 or newer (`minSdk 24`); download at https://lich.tsumind.com/tai-ve |
| Date range | 1900-2100, leap months included |
| License | [AGPL-3.0-only](LICENSE), see [NOTICE](NOTICE) |
| Security policy | [SECURITY.md](SECURITY.md) - private vulnerability reporting is enabled |
| Contributing | [CONTRIBUTING.md](CONTRIBUTING.md) |
| Architecture | [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) |
| Threat model | [docs/THREAT_MODEL.md](docs/THREAT_MODEL.md) |

**Reporting bugs and asking questions in English is welcome**, in the issue tracker at
https://github.com/tsumind-org/app-lich/issues. Day-to-day project documentation, commit messages
and code comments are written in Vietnamese (identifiers in code are English); the documents listed
above carry an English section.

Build from source: Rust (version pinned in `rust-toolchain.toml`) and Node (pinned in `.nvmrc`) are
the only prerequisites for the core and the website; the Android app additionally needs Flutter and
the Android SDK. See the *Phát triển* section above for the exact commands, and `CONTRIBUTING.md`
for the four gates every change must pass.

## Giấy phép

[AGPL-3.0-only](LICENSE). Các bản tới hết `26.12.2304-beta.1` phát hành theo MIT, xem [NOTICE](NOTICE).

---
© TsuMIND. Thuộc hệ sinh thái TsuMIND.
