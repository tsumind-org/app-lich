# TsuLich

> Lịch Việt âm dương xem được khi không có mạng - thuộc hệ sinh thái TsuMIND.

[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/tsumind-org/app-lich/badge)](https://scorecard.dev/viewer/?uri=github.com/tsumind-org/app-lich)
[![CI](https://github.com/tsumind-org/app-lich/actions/workflows/ci.yml/badge.svg)](https://github.com/tsumind-org/app-lich/actions/workflows/ci.yml)
[![Giấy phép: MIT](https://img.shields.io/badge/Gi%E1%BA%A5y%20ph%C3%A9p-MIT-blue.svg)](LICENSE)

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

Chưa phát hành. Kênh phát hành dự kiến: Google Play và trang Releases của repo này, kèm SHA-256
công bố để người dùng kiểm chứng.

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

## Giấy phép

[MIT](LICENSE).

---
© TsuMIND. Thuộc hệ sinh thái TsuMIND.
