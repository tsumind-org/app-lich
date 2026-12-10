# Nhật ký thay đổi

Theo `.standards/docs/VERSIONING.md` mục 3. Ngày ghi dạng DD/MM/YYYY.

## [Chưa phát hành]

### Thêm

- Bốn workflow CI (Rust, quy ước, bảo mật, CodeQL), `deny.toml`, `dependabot.yml`, mẫu pull
  request, `CONTRIBUTING.md` và `network-egress.json` khai đường mạng theo ADR-0008.
- Can chi năm, tháng, ngày, giờ; 24 tiết khí; ngày lễ Việt Nam; giờ hoàng đạo.
- Biên API cho app Flutter và website (`crates/tsulich-core/src/api.rs`): kiểu dữ liệu phẳng,
  chặn panic bằng `catch_unwind`, tên đã kiểm không trùng từ khoá Dart bằng test quét mã nguồn.
- Example `panic_qua_bien_api` để CI chứng minh lớp chặn panic còn hoạt động.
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
