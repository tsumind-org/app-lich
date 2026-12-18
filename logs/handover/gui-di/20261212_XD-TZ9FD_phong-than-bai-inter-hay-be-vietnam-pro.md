# PHIẾU XD-TZ9FD - token ghi phông `Inter`, cả hệ đang chạy `Be Vietnam Pro`

- **Mã phiếu**: XD-TZ9FD (mã tạm, máy LM chưa có sổ phiếu)
- **Trạng thái**: MỞ
- **Từ**: phiên `tsumind-org/app-lich` (12/12/2026, Phase P7 phông tự lưu trữ) - **Đến**: phiên bộ
  quy ước `tsumind-org/tsumind-standards`
- **Ưu tiên**: vừa - không chặn ai, nhưng mỗi repo mới sẽ tự chọn một đường khác nhau

## 1. Bối cảnh

Làm phông tự lưu trữ cho `lich.tsumind.com` thì gặp hai nguồn mâu thuẫn:

| Nơi | Phông thân bài |
| --- | --- |
| `.standards/tokens/tokens.css` v4.1.0, `--font-family` | `'Inter', 'SF Pro Text', 'Segoe UI', …` |
| `DESIGN_SYSTEM.md` mục 4 dòng đầu | "Font thống nhất: **Inter**" |
| `DESIGN_SYSTEM.md` mục 4, phần "Nạp font trên web" | lấy **Be Vietnam Pro** làm ví dụ đo metric, khen nó dựng tổ hợp hai dấu đúng vị trí |
| Website chính `tsumind-org/tsumind`, `packages/ui/src/tokens.css` dòng 193 | `--font-family: 'Be Vietnam Pro', 'Be Vietnam Pro Fallback', …` |
| Website chính, `apps/frontend-main/public/fonts/` | **chỉ có** Be Vietnam Pro + JetBrains Mono; **không có tệp Inter nào** trong cả hệ |

Tức là: chữ trong token nói một đằng, bản đang chạy của chính website chính làm một nẻo. Repo sản
phẩm làm đúng token thì nạp một họ phông mà hệ không tự lưu trữ ở đâu - chỉ còn đường nhúng từ
Google Fonts, mà CSP production chặn (bài học đã ghi trong `scripts/sync-fonts.js` của website
chính).

## 2. Việc / đề xuất cụ thể

- [ ] Chốt **một** nguồn. Khuyến nghị: đổi `--font-family` trong `tokens/design-tokens.json` sang
      `Be Vietnam Pro` kèm `Be Vietnam Pro Fallback`, và sửa câu "Font thống nhất: Inter" ở
      `DESIGN_SYSTEM.md` mục 4. Lý do: Be Vietnam Pro là phông **thiết kế gốc cho tiếng Việt**, hệ
      đã tự lưu trữ sẵn, và website chính đã chạy nó nhiều tháng.
- [ ] Nếu chọn giữ Inter thì `MUST` kèm đường tự lưu trữ: bộ woff2 subset `vietnamese` + `latin`,
      đặt ở đâu, và sửa `packages/ui/src/tokens.css` của website chính cho khớp.
- [ ] **Thiếu bản sao giấy phép**: `apps/frontend-main/public/fonts/README.md` của website chính ghi
      "Bản sao giấy phép nằm cạnh file font", nhưng thư mục đó **không có tệp giấy phép nào** (chỉ
      24 tệp woff2 + README). SIL OFL 1.1 đòi kèm thông báo bản quyền khi phân phối lại. Đề nghị bổ
      sung `OFL-BeVietnamPro.txt` và `OFL-JetBrainsMono.txt` vào `scripts/sync-fonts.js` để nó tải
      kèm, và thêm một dòng kiểm vào `npm run fonts:check`.

## 3. Việc app-lich đã làm trong lúc chờ

- `apps/web/src/styles/fonts.css` khai `@font-face` cho Be Vietnam Pro (nét 400/500/600/700, subset
  `latin` + `vietnamese`), kèm `@font-face` dự phòng có `size-adjust`/`ascent-override`/
  `descent-override` đúng bộ số đã đo của website chính.
- Ghi đè `--font-family` ngay trong `global.css` kèm chú thích nêu mâu thuẫn này và số phiếu.
- Tệp woff2 chép từ website chính; kèm `public/fonts/OFL-BeVietnamPro.txt` gồm **nguyên văn OFL
  1.1** và chuỗi băm SHA-256 của từng tệp. Dòng bản quyền của thượng nguồn chưa trích được (máy
  không có mạng, woff2 đã nén nên không đọc được bảng `name`) - đã ghi rõ điều đó ngay trong tệp
  giấy phép để phiên có mạng bổ sung.

## 4. Kết quả xử lý (phiên bộ quy ước điền)

-
