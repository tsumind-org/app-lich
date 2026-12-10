# STATE.md - Trạng thái project TsuLich

> Agent đọc file này ở đầu mỗi phiên và cập nhật ở cuối mỗi phiên.
> Quy trình: `.standards/docs/AGENT_PROTOCOL.md`. Kế hoạch phase: `docs/PLAN.md`.

> Rà sâu gần nhất: chưa có (repo chưa lên GitHub, xem P3).

## Hàng đợi task (làm từ trên xuống)

- [ ] **P1** Lõi Rust `crates/tsulich-core`: chuyển đổi âm - dương, tháng nhuận, Đông chí.
      Dựng `Cargo.toml` workspace, crate `tsulich-core` với `#![forbid(unsafe_code)]`.
      Bắt buộc có bộ dữ liệu đối chiếu 1900-2100 (ngày Tết, tháng nhuận) chạy trong test.
- [ ] **P2** Can chi, tiết khí, ngày lễ Việt Nam, giờ hoàng đạo; API FFI (tên không trùng từ khoá Dart).
- [ ] **P3** Tạo repo `tsumind-org/app-lich`, CI, cổng kiểm, bảo mật repo.
      **Chặn**: cần chủ dự án quyết chuyện tài khoản duyệt, xem `docs/PLAN.md`.
- [ ] **P4** Website `lich.tsumind.com`.
- [ ] **P5** App Flutter, khung + màn lịch tháng.

## Đang thực hiện

| Task | Agent | Bắt đầu |
| --- | --- | --- |
| (không có) | | |

## Đã hoàn thành (mới nhất trên cùng)

- 11/12/2026 - **P0 xong**: khởi tạo dự án theo bộ quy ước `v13.79.0`. Đồng bộ `.standards/`
  (325 tệp, toàn vẹn khớp `MANIFEST.sha256`), cấu trúc hình trạng B, `docs/ARCHITECTURE.md`,
  `docs/THREAT_MODEL.md`, `docs/PLAN.md` (P0-P11), `.tsu/project.json`. Cổng kiểm **đạt**.
  Hai commit tách riêng `.standards/` theo `SYNC.md` mục 3.2. Phiếu `BG-T6EW2`.

## Quyết định quan trọng

- 11/12/2026 - Chủ dự án chốt 4 điểm: phạm vi **lõi lịch trước, sổ tay ghi chú sau**; định hướng
  **Chỉ Android** (Website -> Android, ADR-0009 mục 2.1); dùng tài khoản `nguyentrangtinhsu`;
  bộ định danh `TsuLich` / `com.tsumind.tsulich` / `lich.tsumind.com` / repo `app-lich`.
- 11/12/2026 - Stack theo `LANGUAGE_SELECTION.md` mục 5.2, toàn bộ mức ⭐, không ngoại lệ:
  lõi Rust dùng chung cho Flutter (`flutter_rust_bridge`) và web (WASM). Lý do và phương án đã
  loại: `docs/ARCHITECTURE.md` mục 3.
- 11/12/2026 - Tự cài đặt thuật toán lịch âm theo múi giờ Việt Nam thay vì dùng thư viện lịch âm
  Trung Quốc. Lý do: lệch múi giờ làm sai mùng 1 Tết. Chi tiết `docs/ARCHITECTURE.md` mục 5.
- 11/12/2026 - Mã dự án `PRJ-0101` không cấp tuần tự. Lý do và phiếu `XD-TTEBS`:
  `docs/ARCHITECTURE.md` mục 9.

## Sự cố bảo mật

- (chưa có)
