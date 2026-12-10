# PHIẾU BÀN GIAO - khởi tạo dự án TsuLich (P0)

- **Mã phiếu**: BG-T6EW2 (mã tạm, máy này chưa có sổ phiếu; đổi sang mã chính thức bằng
  `tsu-phieu chinh-thuc` khi phiên điều phối dựng sổ)
- **Từ**: agent-tsulich (phiên P0) - **Đến**: phiên P1
- **Thời điểm**: 00:40 11/12/2026
- **Trạng thái**: HOÀN THÀNH
- **Nhánh git**: `main` (repo cục bộ, chưa có remote)

## 1. Việc đã làm xong

- Kéo bộ quy ước về máy: `~/projects/tsumind/std-standards` (v13.79.0, 325/325 tệp khớp
  `MANIFEST.sha256`, khớp `origin/main` `8beff97`).
- Khởi tạo `~/projects/tsumind/app-lich` theo `PROJECT_STRUCTURE.md` **hình trạng B**.
- Đồng bộ `.standards/` bằng `scripts/sync-standards.sh` (toàn vẹn đã xác minh).
- `docs/ARCHITECTURE.md`: stack, phương án đã loại, phân loại dữ liệu, 6 câu hỏi hạn mức 0 đồng,
  quyết định thuật toán lịch âm, lý do mã `PRJ-0101`.
- `docs/THREAT_MODEL.md`: STRIDE bản đầu, 6 bề mặt tấn công.
- `docs/PLAN.md`: P0-P11 chia theo phiên, kế hoạch huy hiệu (ADR-0012).
- `.tsu/project.json`, `AGENTS.md` phần B, `README.md`, `LICENSE`, `.env.example`, `CHANGELOG.md`,
  `.gitignore` (base + rust + node + mobile), `logs/STATE.md`, `logs/LOCKS.md`.
- Tác giả commit đặt theo ADR-0032: `Tsu MIND <75172546+nguyentrangtinhsu@users.noreply.github.com>`
  (ID 75172546 đã đối chiếu bằng `gh api users/nguyentrangtinhsu --jq .id`). Đặt ở **phạm vi repo**,
  chưa sửa `~/.gitconfig` toàn cục vì việc đó ảnh hưởng các dự án khác trên máy.
- Hai commit: `chore(standards)` (243 tệp) và `feat(init)` (17 tệp), tách theo `SYNC.md` mục 3.2.
- `./scripts/check-standards.sh`: **đạt cổng kiểm** (7 lưu ý, đều ở `.standards/` của upstream).

## 2. Việc dang dở + bước tiếp theo CỤ THỂ

- [ ] **P1 - lõi Rust.** Tạo `Cargo.toml` workspace ở gốc repo với member `crates/tsulich-core`.
      Crate `tsulich-core` mở đầu bằng `#![forbid(unsafe_code)]`, **không** phụ thuộc `std::fs`,
      `std::net`, không gọi API hệ điều hành.
- [ ] Cài đặt theo thứ tự này, mỗi bước có test riêng:
      1. `jdn(ngay, thang, nam) -> i64` và `tu_jdn(jdn) -> (ngay, thang, nam)` (Julian Day Number).
      2. `thoi_diem_soc(k: i64) -> f64` (New Moon thứ k từ 1900-01-06), thuật toán Meeus.
      3. `kinh_do_mat_troi(jdn: f64) -> f64` để tìm Trung khí.
      4. `thang_11_am(nam, mui_gio) -> i64` - tháng chứa Đông chí (kinh độ 270 độ).
      5. `thang_nhuan(nam, mui_gio)` - khi có 13 tháng Sóc giữa hai tháng 11; tháng nhuận là tháng
         đầu tiên **không** chứa Trung khí.
      6. `duong_sang_am(...)` và `am_sang_duong(...)`.
- [ ] **Múi giờ là tham số, không viết cứng.** Dùng `+7.0` từ 01/01/1968, `+8.0` trước đó.
      Hàm chọn múi giờ theo ngày đặt riêng để test được.
- [ ] **Bộ dữ liệu đối chiếu (điều kiện nghiệm thu P1).** Tạo `crates/tsulich-core/tests/doi-chieu/`
      chứa bảng ngày mùng 1 Tết và tháng nhuận cho **1900-2100**, so với nguồn độc lập. Test chạy
      toàn bảng. Không có bảng này thì P1 chưa xong.
- [ ] Dải hỗ trợ 1900-2100: ngoài dải trả lỗi tường minh, **không** panic, **không** tính bừa.

## 3. File liên quan / đang khóa

| Đường dẫn | Lý do | Còn khóa? |
| --- | --- | --- |
| (không có) | P0 đã nhả hết khoá | Không |

## 4. Yêu cầu gửi agent đang giữ khóa (nếu có)

Không có. `logs/LOCKS.md` trống.

## 5. Cảnh báo và quyết định quan trọng

- **Lịch âm Việt Nam khác lịch âm Trung Quốc** ở múi giờ tính Sóc và Trung khí. Dùng thẳng một
  crate "chinese lunar calendar" sẽ sai mùng 1 Tết ở một số năm. Đây là lý do P1 tự cài đặt.
  Sai một ngày là người dùng mất Tết, nên bộ đối chiếu là bắt buộc, không phải tuỳ chọn.
- **Máy này là máy LM** của liên kết sao lưu LK-0001, không phải máy chính TsuMIND. Bố cục ADR-0010
  (`~/projects/<org>/<kind>-<slug>`) **chưa** được áp cho các dự án cũ trên máy: `~/projects` vẫn
  còn `tsudev/`, `tsudev-cwico/`, `tsugamelabs/`. Dự án này là dự án **đầu tiên** trên máy theo bố
  cục mới. Đừng nhầm đó là lỗi và đi đổi tên các thư mục cũ - việc đó theo `PROJECTS_MIGRATION.md`.
- **umask của máy là 0002**, mọi tệp sinh ra đều `g+w`. Một số cổng của hệ chỉ tin thư mục không ai
  khác ghi được. Gặp lỗi kiểu "là symlink hoặc người khác ghi được" thì `chmod -R g-w,o-w`.
- **Hook `quyen-guard.py` trên máy này cần Python >= 3.13.** Đã cài CPython 3.13.18 ở
  `~/.local/opt/cpython-3.13.18` và trỏ hook sang đó. Nếu lệnh Bash chứa `*`, `?`, `[`, `{` bị từ
  chối với lý do `AttributeError` thì hook đã bị đưa về `python3` (3.12): xem memory
  `lk0001-bo-quy-uoc-tsumind-tren-may-lm`.
- **Em-dash bị cấm tuyệt đối** (`AGENTS.md` mục 7.1), áp cho cả câu trả lời của agent trong hội
  thoại, không chỉ tệp. Cổng kiểm đã bắt lỗi này một lần ở phiên P0. Nghi ngờ thì gõ `-`.
- **Agent không tự viết `Co-Authored-By`** (ADR-0032 mục 2.1): quy tắc máy cấm đồng tác giả AI.

## 6. Trạng thái cổng kiểm

| Cổng | Kết quả |
| --- | --- |
| `./scripts/check-standards.sh` | **Đạt** (7 lưu ý, đều thuộc `.standards/` của upstream) |
| `./scripts/sync-standards.sh --check` | Khớp bản trung tâm v13.79.0 |
| `cargo test` | Chưa có mã Rust (P1) |

## 7. Việc cần chủ dự án quyết trước P3

ADR-0011 bắt buộc người duyệt khác người push cuối trên nhánh mặc định của mọi repo. Máy chỉ có
**một** tài khoản GitHub hoạt động (`nguyentrangtinhsu`); `tsumind-tsudev` chưa đăng nhập. Ba hướng
đã nêu ở `docs/PLAN.md` mục "Điểm chặn đang mở". P1, P2, P5 không phụ thuộc việc này.
