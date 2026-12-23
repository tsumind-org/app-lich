# PHIẾU BÀN GIAO - xong ảnh app, công cụ và website; còn P9

- **Mã phiếu**: BG-T9K4X (mã tạm)
- **Từ**: agent-tsulich, máy chính - **Đến**: phiên sau
- **Thời điểm**: 23/12/2026
- **Trạng thái**: ĐÓNG 23/12/2026 - nhóm A xong (#52), nhóm B còn phần chờ, chuyển sang `BG-0025`

## 1. Đã xong

| PR | Nội dung |
| --- | --- |
| #47 | Chụp lại 10 ảnh app theo màu đỏ thắm, sinh lại ảnh website và ảnh nổi bật Google Play |
| #48 | `HD-0241`: Rust 1.100.1, Flutter 3.50.3, hai action mới (thay #39, #40) |
| #50 | Đóng `HD-0240`, `HD-0241`, phiếu này |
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

## 4. Uỷ quyền của chủ dự án (23/12/2026)

Nguyên văn: "Tôi ủy quyền cho phép bạn tự động thực hiện tất cả các bước cần thiết tiếp theo cho đến khi hoàn thành tất cả
task/phase mà không cần hỏi lại". Cùng ngày chủ dự án nói rõ uỷ quyền này chuyển cho phiên kế tiếp.

- **Phiên này đã dùng nó cho**: nhánh, commit, push, PR, gộp bằng `duyet-pr.py --gop`, và lượt triển khai website đi kèm.
- **Chủ dự án chưa trả lời**: hai khoá ở mục 3 và việc dùng lại mã AGPL của `tsuscan`. Hook và luật chặn của máy vẫn giữ nguyên.

## 5. Hàng đợi

**A. Làm được ngay, không chờ ai**

1. Đọc `APP_INTEGRITY.md` mục 2 và 8.1, `BG-TQ5WN` mục 4. Ghi quyết định cách tải bản kê vào `docs/ARCHITECTURE.md`.
2. Kiểm bản kê: chữ ký, hạn, chống phát lại, so phiên bản, đếm số bản chậm. Khoá công khai của bản kê đã công bố ở
   `https://tsumind.com/.well-known/tsudev/versions-jwks.json`. **Viết mới từ tài liệu**, không chép từ `tsuscan` khi chưa
   có câu trả lời.
3. Modal khoá và huy hiệu vàng/đỏ, dùng `.standards/templates/update-badge/`, kèm test ba mức. Câu chữ có nguyên văn ở mục 2.2, 2.6.
4. Phần Kotlin của luồng cài và mở lại, test trên giả lập Android 16. Đọc `BG-TQ5WN` mục 4.2 trước.
5. Khi thêm quyền mạng: sửa cùng PR `/privacy`, `SECURITY.md`, hồ sơ Data safety và cổng `scripts/check-android-permissions.sh`.
6. Đo lại ngân sách APK.
7. Phiếu `HD` cho `tsumind-org/tsumind`: đăng ký `tsulich` kênh `github`, Environment `versions` (`APP_INTEGRITY.md` 2.1.3 điểm 5).

**B. Chờ khoá**: ghim vân tay chứng thư (modal không chính thức) và khoá updater (cập nhật một chạm); `app-integrity.json`;
workflow phát hành; khối tải về trên website. Bản release hiện ký bằng khoá debug nên chưa phát hành được.

**C. Sau P9**: P10 (nộp Google Play). Việc 👤 khác: `logs/STATE.md` điểm 6 (xoay token Cloudflare khoảng 12/01/2027), 11, 12.

## 6. Cách làm đã kiểm trên máy này

- **Gộp PR**: `duyet-pr.py` (`AGENT_PROTOCOL.md` 6.3.1), chạy **đứng riêng**, không `cd`, không ống. PR chạm workflow cần `--da-ra`;
  PR có dòng bản quyền cần thêm `--ra-doc-lap` từ một lượt rà của subagent opus.
- **CI** một lượt khoảng 6 phút, triển khai website 6 đến 9 phút. Ruleset đòi nhánh mới nhất, nên gom việc nhỏ vào một PR.
- **Giả lập**: cần khoảng 3 GB RAM trống. `./gradlew --stop` dừng cả daemon cùng phiên bản của phiên khác, nên xem ai bật trước.
  Lệnh: `sg kvm -c "$ANDROID_HOME/emulator/emulator -avd tsulich_a36_x86_64 -no-window -no-audio -no-snapshot -gpu swiftshader_indirect"`.
- **Email trên website** bị Cloudflare mã hoá trong mã nguồn trang: `curl | grep` không thấy địa chỉ không có nghĩa là trang thiếu.

## 7. Chưa kiểm

- APK dựng bằng Rust 1.100.1 chưa chạy trên thiết bị nào; mới có test trên Linux và dựng thành công.
- Ảnh ở #47 chụp trước #48 và trước khi nâng `material_ui` 1.14.0; chưa so lại giao diện sau khi nâng.

## 8. Prompt mở phiên sau

```
Đọc AGENTS.md, logs/STATE.md và phiếu BG-T9K4X trong logs/handover/. Làm tiếp P9 theo hàng đợi mục 5 của phiếu, bắt đầu từ
nhóm A, trong phạm vi uỷ quyền ở mục 4. Khoá file vào logs/LOCKS.md trước khi sửa. Trả lời bằng tiếng Việt.
```
