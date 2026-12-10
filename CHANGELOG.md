# Nhật ký thay đổi

Theo `.standards/docs/VERSIONING.md` mục 3. Ngày ghi dạng DD/MM/YYYY.

## [Chưa phát hành]

### Thêm

- Lõi lịch Rust `crates/tsulich-core`: chuyển đổi âm - dương, tháng nhuận, Đông chí,
  thứ trong tuần. Thuật toán Meeus 1998 (chương 49 cho kỳ Sóc, chương 25 cho kinh độ
  mặt trời), có tính ΔT, múi giờ truyền từ ngoài vào (`TimeZoneRule`).
- Bộ dữ liệu đối chiếu lịch âm 1900-2100 (`crates/tsulich-core/tests/doi-chieu/`) và
  bốn tầng kiểm: bảng dữ liệu, thuật toán cài đặt độc lập (đối chiếu từng ngày trên
  73 412 ngày), mốc lịch đã công bố (Tết 1960-2030, ba năm lịch Việt khác lịch
  Trung Quốc), và phép đo độ bền trước sai số của chính thuật toán.
- Workspace Cargo ở gốc repo, bộ công cụ Rust ghim ở `rust-toolchain.toml`,
  `panic = "unwind"` cho bản phát hành (`TESTING_QUALITY.md` mục 5).
- Khởi tạo dự án theo bộ quy ước TsuMIND `v13.79.0`: cấu trúc hình trạng B,
  `docs/ARCHITECTURE.md`, `docs/THREAT_MODEL.md`, `docs/PLAN.md` (P0-P11).
- Chốt định danh sản phẩm: `TsuLich`, `com.tsumind.tsulich`, `lich.tsumind.com`.
