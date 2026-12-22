# PHIẾU BÀN GIAO - áp lớp bản sắc tsulich chính thức

- **Mã phiếu**: BG-T7HDQ (mã tạm, máy chưa có `tsu-phieu`)
- **Từ**: agent-tsulich, máy chính - **Đến**: phiên sau
- **Thời điểm**: 22/12/2026
- **Trạng thái**: MỞ

## 1. Hai PR xếp chồng, gộp đúng thứ tự

| Thứ tự | Nhánh | Nội dung |
| --- | --- | --- |
| 1 | `chore/dong-bo-quy-uoc-13.114.1` (PR #45) | chỉ gói đồng bộ, 13.112.0 lên 13.114.1 |
| 2 | `feat/hd-0240-ban-sac-tsulich` | `HD-0240`: màu, phông, `.gitignore`, tài liệu |

Repo gộp kiểu squash, nên sau khi gộp PR 1 phải đưa nhánh 2 lên `main` mới:
`git rebase --onto origin/main chore/dong-bo-quy-uoc-13.114.1 feat/hd-0240-ban-sac-tsulich`.

## 2. Kết quả từng việc của HD-0240

Phiếu `HD-0240` nằm ở PR #44 của phiên khác, chưa vào `main`. Khi nó vào thì chép bảng này sang mục 3 của phiếu.

| Việc | Kết quả |
| --- | --- |
| Đồng bộ `v13.114.0` trở lên | xong, ghim `v13.114.1` |
| Xoá lớp tạm và ghi đè phông trong `global.css` | xong, giữ `fonts.css` |
| App đổi màu | xong, nhưng phải **sửa script** chứ không chỉ chạy lại: nó chưa từng đọc `products/` |
| Màu widget | xong, có test chặn trôi |
| Chụp lại ảnh app | **chưa** - `logs/STATE.md` 👤 30 |
| `.gitignore` một dòng wrapper | xong |
| Cổng 5q | đạt; giữ hai script riêng của repo, lý do ở `logs/STATE.md` mục "Đã hoàn thành" |
| `gh-ra-quet.sh` 0 vi phạm | **chưa chạy được** - `logs/STATE.md` 👤 31 |

## 3. Chờ chủ dự án

Màu dấu hiệu (👤 29), hai tài khoản `gh` hỏng token (👤 31), khoá ký phát hành (👤 21).

## 4. Hàng đợi

1. `HD-0241` (hạn 17/01/2027): Rust 1.97.1 lên 1.100.1; CI còn ghim Flutter 3.50.2 trong khi máy đã có
   3.50.3. Nhớ chạy lại bộ đối chiếu 1900-2100.
2. Chín phiếu liên dự án ở `BG-TR6MC` mục 3. Bốn phiếu gửi bộ quy ước (`HD-TZ3MC`, `XD-TZ9FD`,
   `XD-U6WQK`, `XD-TR8NK`) **đã tới nơi và đã được trả lời** qua `HD-0240`; năm phiếu `WEB` chưa kiểm.
3. Sáu việc ở `BG-TW2QK` mục 3, bắt đầu bằng phiếu `HD` xin mục `tsulich` trong bản kê.
4. Năm PR Dependabot đang mở (#39 tới #43). #42 nâng TypeScript 6 lên 7, bản lớn, cần rà riêng.
