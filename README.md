# TsuLich

> Lịch Việt âm dương xem được khi không có mạng - thuộc hệ sinh thái TsuMIND.

## Giới thiệu

**TsuLich** (tên đầy đủ: *Lịch Việt âm dương*) cho xem ngày, tháng, năm theo cả lịch dương và lịch
âm Việt Nam, kèm can chi, tiết khí và ngày lễ. Toàn bộ phép tính chạy trên thiết bị, không cần
mạng, không tài khoản, không quảng cáo. Dự án thuộc hệ sinh thái **TsuMIND**.

Lịch âm trong TsuLich tính theo múi giờ Việt Nam (UTC+7 từ năm 1968, UTC+8 trước đó), nên ngày Tết
và ngày nhuận khớp với lịch dùng ở Việt Nam - không phải lịch âm theo múi giờ Bắc Kinh.

## Tính năng

Đang xây dựng. Phạm vi bản đầu và các bản sau: xem [`docs/PLAN.md`](docs/PLAN.md).

- Xem lịch tháng, ngày, tuần, năm theo lịch dương và lịch âm
- Can chi của ngày, tháng, năm; tiết khí; ngày lễ Việt Nam
- Dữ liệu chỉ ở thiết bị, không đồng bộ lên máy chủ nào

## Yêu cầu hệ thống

- Android: đang xác định phiên bản tối thiểu ở Phase P5
- Website: trình duyệt hỗ trợ WebAssembly

## Cài đặt

Chưa phát hành. Kênh phát hành dự kiến: Google Play và trang Releases của repo này, kèm SHA-256
công bố để người dùng kiểm chứng.

## Sử dụng

Xem [`lich.tsumind.com`](https://lich.tsumind.com) (đang xây dựng).

## Phát triển

```bash
./scripts/sync-standards.sh --check   # đối chiếu bộ quy ước với bản trung tâm
./scripts/check-standards.sh          # cổng kiểm quy ước
cargo test --workspace                # test lõi lịch
```

Đọc [`AGENTS.md`](AGENTS.md) trước khi sửa bất cứ thứ gì. Kiến trúc và các quyết định:
[`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md). Mô hình đe doạ:
[`docs/THREAT_MODEL.md`](docs/THREAT_MODEL.md).

## Quy ước đặt tên

Xem [`.standards/docs/NAMING_CONVENTION.md`](.standards/docs/NAMING_CONVENTION.md).

## Giấy phép

[MIT](LICENSE).

---
© TsuMIND. Thuộc hệ sinh thái TsuMIND.
