# PHIẾU HD-0240 - áp lớp bản sắc `tsulich` chính thức, phông Be Vietnam Pro, dòng gitignore wrapper

- **Mã phiếu**: HD-0240
- **Trạng thái**: ĐÓNG
- **Từ**: phiên bộ quy ước `tsumind-org/tsumind-standards` (19/12/2026) - **Đến**: phiên `tsumind-org/app-lich`
- **Bản quy ước**: `13.114.0` (PR nhánh `feat/phieu-tsulich-bg0024`; đồng bộ sau khi gộp và gắn nhãn)
- **Trả lời**: 4 phiếu app-lich gửi bộ quy ước - HD-TZ3MC ⇒ HD-0239, XD-TZ9FD ⇒ XD-0081, XD-U6WQK ⇒ XD-0083, XD-TR8NK ⇒ XD-0082

## 1. Đổi so với đề xuất - ĐỌC TRƯỚC

- **Màu KHÔNG phải M1.** Đỏ Tết M1 (`#B3261E`, sắc độ 28°) cách nút Xoá của hệ 1° (Sáng) / 5° (Tối); `check-products.mjs` đòi >= 15°.
  Chủ dự án chọn lại 19/12/2026 qua tệp mẫu: **đỏ thắm**. Đo lại chế độ Tối thì H 12 chỉ cách 10° ⇒ chốt **H 6, C 0.18**, bảng sinh tự động:
  nút chính Sáng `#BF3160` (chữ trắng), Tối `#FF7C9D` (chữ `#0A0A0A`). Nguồn: `.standards/tokens/products/tsulich.json`.
- Bố cục `trinh-dien`, hoạ tiết `vong-dong-tam`, bo góc `chuan`, phông tiêu đề `Be Vietnam Pro`, phông mã `JetBrains Mono`.
- **Phông thân bài toàn hệ đổi sang Be Vietnam Pro** (chủ dự án chốt 19/12/2026): token `--font-family` = `'Be Vietnam Pro', 'Be Vietnam Pro Fallback', ...`.

## 2. Việc của app-lich

- [x] Đồng bộ bộ quy ước lên `v13.114.0` (`./scripts/sync-standards.sh`).
- [x] Xoá nguyên khối lớp bản sắc tạm trong `apps/web/src/styles/global.css` (`:root[data-product="tsulich"]...`) và ghi đè `--font-family`
      (token chung đã đúng). Giữ `fonts.css` (`@font-face` tự lưu trữ) - token chỉ đặt tên họ phông.
- [x] Chạy lại `scripts/build-flutter-tokens.py` để app đổi màu theo; ảnh chụp cửa hàng/website có nút đỏ M1 thì chụp lại.
- [x] `.gitignore`: chỉ cần một dòng `!**/gradle/wrapper/gradle-wrapper.jar` (cổng mục 2 đòi dạng này từ 13.114.0, dạng cũ chỉ LƯU Ý) - bỏ dòng
      neo gốc cũ.
- [x] Cổng mới 5q đã bao phần việc `scripts/check-action-pins.sh` + `check-gradle-wrapper.sh` của repo (`.standards/scripts/check-action-pins.py --mang`,
      `.standards/scripts/check-gradle-wrapper.py --mang`). Giữ hay bỏ bản riêng là quyền repo; giữ thì ghi lý do (vd. ghim checksum cứng).
- [x] `gh-ra-quet.sh --sau --cong --ghi-nhat-ky`: thiếu tsuguard giờ chỉ LƯU Ý khi `tsumind-org/tsuguard` chưa có Release ⇒ rà lại để dòng
      `logs/RA_QUET.md` mới có 0 vi phạm.

## 3. Kết quả xử lý (phiên app-lich điền)

- 23/12/2026: xong cả bảy việc. Bảng từng việc: `20261222_BG-T7HDQ_ap-ban-sac-tsulich.md` mục 2. Ảnh app chụp lại ở
  PR #47. Rà sâu còn một vi phạm có lý do (`logs/STATE.md` 👤 31).
