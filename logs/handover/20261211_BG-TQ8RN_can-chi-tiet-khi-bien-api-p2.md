# PHIẾU BÀN GIAO - can chi, tiết khí, ngày lễ, biên API (P2)

- **Mã phiếu**: BG-TQ8RN (mã tạm, máy này chưa có sổ phiếu; đổi sang mã chính thức bằng
  `tsu-phieu chinh-thuc` khi phiên điều phối dựng sổ)
- **Từ**: agent-tsulich (phiên P2) - **Đến**: phiên P3
- **Thời điểm**: 02:05 11/12/2026
- **Trạng thái**: HOÀN THÀNH
- **Nhánh git**: `feat/p2-can-chi-tiet-khi` (repo cục bộ, chưa có remote)

## 1. Việc đã làm xong

- `sexagenary`: can chi năm, tháng, ngày, giờ; chu kỳ 60; tên con vật; khoảng giờ của mười hai
  canh giờ. Mốc đối chiếu lấy từ ngoài: 1984 Giáp Tý, 2026 Bính Ngọ, ngày 01/01/2000 Mậu Ngọ,
  tháng 11 âm năm 1999 Bính Tý.
- `solar_term`: 24 tiết khí, phân biệt Trung khí và Tiết, tiết khí đang hiệu lực, tiết khí bắt đầu
  trong ngày, ngày bắt đầu của một tiết khí. Test kiểm **mọi năm 1900-2100 có đúng 24 tiết khí**,
  và Đông chí tính bằng hai đường cho cùng một ngày.
- `lucky_hour`: giờ hoàng đạo theo bảng tra 6 dòng, cả sáu dòng đối chiếu với bảng của lịch in.
- `holiday`: 20 ngày lễ dương + 14 ngày lễ âm trong hai bảng hằng tách khỏi phần tính toán; lễ âm
  không bao giờ rơi vào tháng nhuận; Tất niên là ngày cuối tháng 12 âm (29 hay 30 đều đúng).
- `api`: biên cho app Flutter và website. `day_info_vietnam`, `month_info_vietnam`,
  `lunar_to_solar_vietnam`, `lunar_year_info_vietnam`, `solar_term_days_vietnam`,
  `supported_years`, `panic_guard_self_check`. Kiểu phẳng, chặn panic bằng `catch_unwind`.
- `tests/api_ten_an_toan_voi_dart.rs`: quét chính mã nguồn `src/api.rs`, đổi mỗi tên sang dạng
  `lowerCamelCase` của Dart rồi so với 66 từ khoá Dart 3.
- `examples/panic_qua_bien_api.rs`: CI chạy để chứng minh lớp chặn panic còn hoạt động.
- `CalendarError::InternalPanic` thêm mới cho lớp chặn.
- `docs/ARCHITECTURE.md` thêm mục 5.6 (can chi, tiết khí, lễ, giờ hoàng đạo) và 5.7 (biên API).

## 2. Việc dang dở + bước tiếp theo CỤ THỂ

Không có việc dang dở của P2. Bước tiếp theo là P3:

- [ ] Tạo repo `tsumind-org/app-lich`, **chặn**: xem mục 7.
- [ ] PR đầu **chỉ** chứa `.standards/` (`SYNC.md` mục 3.2). Lịch sử cục bộ hiện có ba commit
      (`chore(standards)`, `feat(init)`, `feat(core)`) nên PR đầu phải tách lại theo mốc
      `58cf2f3` khi đẩy lên.
- [ ] CI: workflow `standards.yml` (cổng quy ước) + `ci.yml` (Rust). Job Rust `MUST` chạy
      `cargo fmt --check`, `cargo clippy --workspace --all-targets -- -D warnings`,
      `cargo test --workspace`, `cargo build --target wasm32-unknown-unknown`, và
      `cargo run --release -p tsulich-core --example panic_qua_bien_api`.
- [ ] Mọi workflow chạy cho `pull_request` `MUST` có `workflow_dispatch:` (`GIT_WORKFLOW.md` 4.6).
- [ ] Cache theo `Cargo.lock`, `concurrency` huỷ run cũ, `timeout-minutes` cho mọi job
      (`GIT_WORKFLOW.md` 4.7).
- [ ] Bật Secret Scanning, Dependabot, ruleset `main` theo `SECURITY_BASELINE.md`.
- [ ] `cargo deny` và `cargo machete` theo `docs/ARCHITECTURE.md` mục 3: lõi **không** phụ thuộc
      crate ngoài nên hai cổng này chạy rất nhanh, nhưng vẫn phải có cấu hình.

## 3. File liên quan / đang khóa

| Đường dẫn | Lý do | Còn khóa? |
| --- | --- | --- |
| (không có) | P2 đã nhả hết khoá | Không |

## 4. Yêu cầu gửi agent đang giữ khóa (nếu có)

Không có. `logs/LOCKS.md` trống.

## 5. Cảnh báo và quyết định quan trọng

- **`cargo test` không phát hiện bẫy `panic = "abort"`** (`TESTING_QUALITY.md` mục 5): Cargo bỏ qua
  thiết lập `panic` khi dựng test. Vì vậy CI `MUST` chạy example `panic_qua_bien_api` ở bản
  **release**. Bỏ bước này là bỏ cả lớp chặn mà không ai thấy.
- **Đích `wasm32-unknown-unknown` chỉ có `panic = "abort"`**, nên `compile_error!` trong `lib.rs`
  miễn trừ `target_family = "wasm"`. Đừng gỡ miễn trừ đó, website sẽ không dựng được.
- **Giờ hoàng đạo là bảng tra dân gian**, không phải thiên văn. Đừng "tính lại cho đúng hơn".
- **Lõi không tự suy ra lịch nghỉ lễ.** Số ngày nghỉ Tết và Quốc khánh do Chính phủ ấn định hằng
  năm; phần đó thuộc lớp giao diện.
- **Màn lịch tháng gọi `month_info_vietnam`**, đừng gọi `day_info_vietnam` cho từng ô ngày.
- Can chi **ngày** đúng cả ngoài dải 1900-2100 vì nó chỉ đếm theo JDN; can chi **năm** và **tháng**
  thì phụ thuộc lịch âm nên vẫn bị dải chặn.

## 6. Trạng thái cổng kiểm

| Cổng | Kết quả |
| --- | --- |
| `cargo test --workspace` | **Xanh** (94 test) |
| `cargo test --release --workspace` | **Xanh** (94 test) |
| `cargo clippy --workspace --all-targets -- -D warnings` | **Sạch** |
| `cargo fmt --all --check` | **Sạch** |
| `cargo build --target wasm32-unknown-unknown` | **Dựng được** |
| `cargo run --release --example panic_qua_bien_api` | **Thoát 0** |
| `./scripts/check-standards.sh` | **Đạt** (10 lưu ý: 7 thuộc `.standards/` của upstream, 3 là mã phiếu tạm) |

## 7. Việc cần chủ dự án quyết trước P3

ADR-0011 bắt buộc người duyệt khác người push cuối trên nhánh mặc định. Máy chỉ có **một** tài khoản
GitHub hoạt động (`nguyentrangtinhsu`). Ba hướng ở `docs/PLAN.md` mục "Điểm chặn đang mở".
Ngoài ra token `gh` trên máy này đã hỏng (`gh auth status` vẫn thoát 0 nhưng gọi API thì lỗi), nên
P3 còn cần chủ dự án cấp lại token.
