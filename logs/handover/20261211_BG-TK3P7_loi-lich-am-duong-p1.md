# PHIẾU BÀN GIAO - lõi lịch âm dương Rust (P1)

- **Mã phiếu**: BG-TK3P7 (mã tạm, máy này chưa có sổ phiếu; đổi sang mã chính thức bằng
  `tsu-phieu chinh-thuc` khi phiên điều phối dựng sổ)
- **Từ**: agent-tsulich (phiên P1) - **Đến**: phiên P2
- **Thời điểm**: 01:20 11/12/2026
- **Trạng thái**: HOÀN THÀNH
- **Nhánh git**: `feat/p1-loi-lich-am-duong` (repo cục bộ, chưa có remote)

## 1. Việc đã làm xong

- Workspace Cargo ở gốc repo + `rust-toolchain.toml` ghim `1.97.1` (bộ công cụ và đích wasm,
  Android đều đã có trên máy, không cần tải thêm).
- `crates/tsulich-core`, 7 mô-đun, **không phụ thuộc crate ngoài**, `#![forbid(unsafe_code)]`:
  `julian` (JDN, thứ trong tuần), `delta_t` (ΔT Espenak - Meeus), `sun` (kinh độ biểu kiến, dò
  thời điểm qua một kinh độ), `moon` (thời điểm Sóc thật, Meeus chương 49 đủ bảng), `time_zone`
  (`TimeZoneRule::Vietnam` và `Fixed`, cầu TT ↔ ngày dân sự), `lunar` (bảng tháng, tháng nhuận,
  chuyển đổi hai chiều, Đông chí), `error`.
- Bộ dữ liệu đối chiếu `crates/tsulich-core/tests/doi-chieu/tet-va-thang-nhuan-1900-2100.tsv`
  (201 dòng) + `README.md` nói rõ bảng ở đâu ra và khi nào được sinh lại.
- Bốn tầng test (**54 test**, xanh cả debug và release):
  `doi_chieu_bang_du_lieu.rs` (201/201 năm), `doi_chieu_thuat_toan_doc_lap.rs` (73 412 ngày so với
  thuật toán cài đặt độc lập), `moc_lich_cong_bo.rs` (Tết 1960-2030, thứ của Tết, ba năm lịch Việt
  khác lịch Trung Quốc), `do_ben_voi_sai_so.rs` (bơm sai số rồi xem kết luận có đổi).
- Công cụ sinh bảng `crates/tsulich-core/examples/sinh_bang_doi_chieu.rs` (chỉ in ra màn hình,
  cờ lạ thì in cách dùng ra stderr và thoát 2 theo `TESTING_QUALITY.md` mục 7).
- `docs/ARCHITECTURE.md` mục 5 viết lại: cài đặt, bốn tầng đối chiếu, rủi ro **đã đo**, hai ngày
  biên không quyết được, việc còn mở. `docs/PLAN.md`, `CHANGELOG.md`, `logs/STATE.md` đã cập nhật.

## 2. Việc dang dở + bước tiếp theo CỤ THỂ

Không có việc dang dở của P1. Bước tiếp theo là P2:

- [ ] Can chi (năm, tháng, ngày, giờ) - chu kỳ 60. Mốc kiểm: ngày 01/01/2000 là **Mậu Ngọ**,
      năm 2026 là **Bính Ngọ**. Can chi ngày tính thẳng từ JDN nên không cần lịch âm.
- [ ] 24 tiết khí: đã có `sun::longitude_crossing`, chỉ cần bảng tên và hàm trả tiết khí của một
      ngày. Lưu ý Trung khí là bội số 30 độ, Tiết là bội số 15 độ lẻ.
- [ ] Ngày lễ Việt Nam: lễ dương (01/01, 30/04, 01/05, 02/09) và lễ âm (Tết, Rằm tháng Giêng,
      Giỗ Tổ 10/3 âm, Vu Lan 15/7 âm, Trung thu 15/8 âm, Tết Hàn thực, Tết Trùng cửu...).
      `MUST` tách dữ liệu lễ ra khỏi mã tính toán.
- [ ] Giờ hoàng đạo: 12 giờ địa chi theo can chi ngày, bảng tra chuẩn.
- [ ] API FFI: mô-đun riêng, tên **không trùng từ khoá Dart** (`on`, `in`, `is`, `if`, `default`,
      `class`, `new`, `switch`, `final`, `var`, `void`, `this`, `super`, `with`, `show`, `hide`,
      `sync`, `async`, `await`, `yield`, `required`, `covariant`, `extension`, `late`, `mixin`,
      `part`, `rethrow`, `typedef`, `operator`, `assert`, `enum`, `extends`, `implements`).
      `MUST` có test liệt kê danh sách từ khoá và khẳng định không tên nào trùng.
- [ ] Biên FFI `MUST` bọc `catch_unwind` (`TESTING_QUALITY.md` mục 5) và CI `MUST` chạy một
      example gây panic qua biên FFI - example đó thuộc P2, chưa có.

## 3. File liên quan / đang khóa

| Đường dẫn | Lý do | Còn khóa? |
| --- | --- | --- |
| (không có) | P1 đã nhả hết khoá | Không |

## 4. Yêu cầu gửi agent đang giữ khóa (nếu có)

Không có. `logs/LOCKS.md` trống.

## 5. Cảnh báo và quyết định quan trọng

- **Tên trong mã là tiếng Anh.** Phiếu `BG-T6EW2` gợi ý tên hàm tiếng Việt (`thoi_diem_soc`,
  `duong_sang_am`); `NAMING_CONVENTION.md` mục 7.1 bắt buộc tiếng Anh nên đã làm theo bộ quy ước.
  Chú thích, tài liệu, thông báo lỗi vẫn tiếng Việt. Đừng đổi lại.
- **Đừng sinh lại bảng đối chiếu để làm test xanh.** Bảng sinh từ thuật toán thứ hai; test đỏ
  nghĩa là một trong hai bên sai, phải tìm ra bên nào. Quy tắc này ghi ở README của thư mục.
- **Ba danh sách năm trong `do_ben_voi_sai_so.rs` được chốt thành `assert_eq!`.** Sửa phần thiên
  văn của lõi mà danh sách đổi là tín hiệu thật, `MUST` rà `docs/ARCHITECTURE.md` mục 5.3 - 5.5
  trước khi sửa test.
- **Hai ngày biên 09/12/2072 và 15/11/2077** lệch so với họ công thức 1988 vì cách tính ΔT. Không
  chạm Tết hay tháng nhuận. Chi tiết `docs/ARCHITECTURE.md` mục 5.4.
- **`local_day_of_tt` và `tt_of_local_midnight`** là hai hàm duy nhất được phép cắt ngày. Mọi chỗ
  khác `MUST NOT` tự cộng `offset/24` rồi làm tròn, vì sẽ bỏ qua ΔT.
- **Hiệu năng**: `solar_to_lunar` dựng lại bảng tháng mỗi lần gọi (khoảng 270 micro giây mỗi ngày
  ở bản release). Màn lịch tháng `SHOULD` gọi `lunar_year` một lần rồi tra bảng, đừng gọi
  `solar_to_lunar` cho từng ô ngày. Nếu P5 cần nhanh hơn thì thêm bộ đệm theo năm, không đổi
  thuật toán.
- **Máy chưa có `akb` và `tsu-phieu`**, nên mã phiếu là mã tạm và hai sự cố của P1 chỉ ghi ở
  `logs/STATE.md`. Phiên trên máy agent `MUST` ghi hai mục AKB (`lesson` bẫy chỉ số kỳ Sóc,
  `lesson` wasm chỉ có `panic = "abort"`).
- **Chưa đối chiếu với bản lịch in** trọn dải 1900-2100. Danh sách năm cần rà tay trước khi phát
  hành: 1917, 1922, 1938, 1954, 1984, 1985, 1987, 2072, 2077, 2099.

## 6. Trạng thái cổng kiểm

| Cổng | Kết quả |
| --- | --- |
| `cargo test --workspace` | **Xanh** (54 test, 25 giây) |
| `cargo test --release --workspace` | **Xanh** |
| `cargo clippy --workspace --all-targets -- -D warnings` | **Sạch** |
| `cargo fmt --all --check` | **Sạch** |
| `cargo build --target wasm32-unknown-unknown` | **Dựng được** |
| `./scripts/check-standards.sh` | **Đạt** (9 lưu ý: 7 thuộc `.standards/` của upstream, 2 là mã phiếu tạm) |
| `./scripts/sync-standards.sh --check` | Khớp bản trung tâm v13.79.0 |

## 7. Việc cần chủ dự án quyết

Không có việc mới. Điểm chặn tài khoản duyệt của P3 vẫn mở, xem `docs/PLAN.md` mục "Điểm chặn
đang mở"; P2 không phụ thuộc điểm đó.
