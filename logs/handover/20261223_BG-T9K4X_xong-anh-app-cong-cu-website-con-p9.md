# PHIẾU BÀN GIAO - xong ảnh app, công cụ và website; còn P9

- **Mã phiếu**: BG-T9K4X (mã tạm)
- **Từ**: agent-tsulich, máy chính - **Đến**: phiên sau
- **Thời điểm**: 23/12/2026
- **Trạng thái**: MỞ

## 1. Đã xong

| PR | Nội dung |
| --- | --- |
| #47 | Chụp lại 10 ảnh app theo màu đỏ thắm, sinh lại ảnh website và ảnh nổi bật Google Play |
| #48 | `HD-0241`: Rust 1.100.1, Flutter 3.50.3, hai action mới (thay #39, #40) |
| #49 | Astro 7.5.2, material_ui 1.14.0 (thay #41, #43); bỏ liên kết GitHub trên website, báo lỗ hổng về `security@tsumind.com`; địa chỉ ảnh kèm mã băm |

- Đóng #42: `@astrojs/check` 0.9.12 chưa nhận TypeScript 7.
- Năm phiếu `WEB` của `BG-TR6MC` mục 3 đều **đã có** trên `main` của `tsumind-org/tsumind`. Không cần giao lại.
  Trang `tsumind.com/apps/tsulich` vẫn 404 (đo 23/12), chờ phiên website chính.

## 2. Bẫy mới gặp

- **Ảnh cùng địa chỉ, nội dung mới thì người xem còn thấy ảnh cũ**: `/anh/` được đệm một tuần. Từ #49, `AppShot.astro` tự
  gắn mã băm. Ảnh nhắc ở nơi khác (dữ liệu có cấu trúc trong `index.astro`) vẫn dùng địa chỉ trần.
- **Trang `/nhat-ky` dựng từ `CHANGELOG.md`**: viết địa chỉ GitHub vào đó là nó lên website, và cổng 5n không thấy.
- Giả lập trên máy chính: `logs/STATE.md`, mục "Đã hoàn thành" 22/12.

- Còn nợ, không chặn: `apps/web/public/fonts/OFL-BeVietnamPro.txt` thiếu dòng bản quyền chính thức của phông (tệp tự ghi rõ).
- 👤 Xác nhận hộp thư `lienhe@tsumind.com` có nhận thư: website và hồ sơ cửa hàng đều dùng, nhưng `tsumind.com` chỉ công bố
  `contact@` và `security@`.

## 3. P9 - chờ chủ dự án

Cổng phiên bản phải ghim hai khoá công khai lúc dựng, cả hai chưa có và agent không được tạo (ADR-0031):

1. **Khoá ký APK** (👤 21): vân tay SHA-256 của chứng thư, dùng cho modal "Phiên bản không chính thức".
2. **Khoá updater Ed25519**: ký mô tả gói cập nhật.

Kèm một câu hỏi giấy phép: `tsuscan` đã có đúng cổng này trên cùng kiến trúc (`crates/tsuscan-integrity`, khoảng 2.000 dòng
Rust cùng phần Flutter và Kotlin), nhưng là **AGPL-3.0**, repo này là **MIT**. `MUST NOT` chép sang khi chủ dự án chưa cho
phép cấp lại theo MIT; không cho phép thì viết mới theo `APP_INTEGRITY.md`.

Hai điều phải tính khi làm:
- App hiện không có quyền mạng, và chính sách quyền riêng tư nói đúng hai quyền. P9 thêm `INTERNET` và
  `REQUEST_INSTALL_PACKAGES`, nên `/privacy`, `SECURITY.md` và hồ sơ Data safety phải sửa cùng lượt.
- Bản x86_64 còn 2,0 MB dưới ngân sách 25 MB. `tsuscan` tải bằng `reqwest` + `aws-lc-rs`; cân nhắc tải bằng
  `HttpsURLConnection` của Android và chỉ kiểm chữ ký bằng Rust.

## 4. Thứ tự sau khi có khoá

1. Phiếu `HD` cho `tsumind-org/tsumind`: đăng ký `tsulich` kênh `github` trong bản kê, và Environment `versions`
   (`APP_INTEGRITY.md` 2.1.3 điểm 5).
2. Cổng phiên bản, huy hiệu, modal không chính thức; rồi luồng cập nhật và mở lại (`BG-TQ5WN` mục 4.1, 4.2).
3. Đo lại ngân sách APK. `app-integrity.json`, workflow phát hành, rồi khối tải về trên website.
