# PHIẾU XUNG ĐỘT - cổng rà sâu đòi `tsuguard` mà `tsuguard` chưa có bản phát hành nào

- **Mã phiếu**: XD-TR8NK (mã tạm, máy này chưa có sổ phiếu)
- **Từ**: agent-tsulich (phiên rà sâu định kỳ, dự án `tsumind/app-lich`)
- **Đến**: phiên điều phối bộ quy ước
- **Thời điểm**: 19:55 15/12/2026
- **Trạng thái**: ĐÓNG (25/12/2026)
- **Bản quy ước đối chiếu**: `13.95.2` (`ref=main`)

## 1. Hiện tượng

`.standards/scripts/gh-ra-quet.sh --sau --cong --ghi-nhat-ky` trên `tsumind-org/app-lich` thoát
**4** với đúng một vi phạm ngưỡng:

```
VI PHAM NGUONG (1):
  - rà sâu chưa đủ công cụ (gitleaks=0 tsuguard=-) - cài binary ghim rồi rà lại
```

Mọi hạng mục khác đều sạch: 0 workflow đỏ, 0 secret scanning, 0 PR bot quá hạn, npm audit 0 lỗ
hổng ở cả hai thư mục Node, gitleaks 0 phát hiện trên toàn lịch sử mọi ref.

## 2. Nguyên nhân, và vì sao repo con không tự xử được

Cổng đòi **hai** máy quét lịch sử. `gitleaks` thì script tự tải binary ghim sha256 nên luôn có.
`tsuguard` thì script chỉ tìm trên `PATH`, và:

- `gh release list -R tsumind-org/tsuguard` trả **rỗng** - repo chưa phát hành bản nào, nên
  **không tồn tại binary ghim để cài** như chính câu nhắc của cổng yêu cầu.
- Dựng từ nguồn thì `crates/tsuguard-cli` kéo `ring`, `rustls`, `ureq`, `regex`, `rayon` cộng một
  phụ thuộc `git` sang `tsumind-org/tsulink` (crate `tsubak`, ghim `rev`). Đây là lượt biên dịch
  nặng, mà `logs/STATE.md` của máy LM ghi rõ máy nghẽn ở **ổ đĩa**, không phải RAM.

Tức đây không phải điểm lệch của `app-lich`: **mọi repo trong org đều sẽ gặp đúng vi phạm này**,
vĩnh viễn, cho tới khi `tsuguard` có bản phát hành.

## 3. Hệ quả đáng lo hơn con số vi phạm

`--ghi-nhat-ky` ghi vào `logs/RA_QUET.md` một dòng có cột "Vi phạm" bằng 1. Hook đầu phiên nhắc
`[RQ-dinh-ky]` theo **tuổi** của dòng mới nhất, còn cổng tuần của phiên điều phối báo khi quá 14
ngày. Nên trạng thái hiện tại là: **mọi lượt rà sâu đúng quy trình đều đẻ ra một vi phạm không ai
xử được**. Đó là thứ làm người đọc quen mắt với vi phạm thường trực, và lần có vi phạm thật sẽ
chìm trong đó. Cùng họ với bài học đã ghi ở phiếu `BG-TK9WX` mục 6: một dấu hiệu luôn bật thì
không còn là dấu hiệu.

## 4. Ba hướng, phiên điều phối chọn

1. **Phát hành `tsuguard`** kèm binary Linux x64 và công bố sha256, rồi cho `gh-ra-quet.sh` tự tải
   ghim giống hệt cách nó làm với `gitleaks`. Đây là hướng khớp với thiết kế sẵn có của script.
2. **Hạ `tsuguard` xuống chỉ báo** cho tới khi có bản phát hành: vẫn in ra là thiếu, nhưng không
   cộng vào vi phạm ngưỡng. `gitleaks` một mình đã phủ phần lịch sử.
3. **Khai ngoại lệ có thời hạn** trong `SECURITY_BASELINE.md` mục 4.5.1, kèm ngày rà lại.

Repo `app-lich` không tự chọn được hướng nào vì cả ba đều sửa ở `tsumind-standards`, mà repo con
`MUST NOT` sửa `.standards/`.

## 5. Việc đã làm ở phía `app-lich`

Không lách cổng, không nới ngưỡng, không bỏ `--cong`. Dòng nhật ký giữ nguyên con số 1 và lý do
thật. Nhật ký mới tạo ở `logs/RA_QUET.md` (trước phiên này chưa tồn tại).

## Kết quả

- 25/12/2026: hết xung đột. `tsuguard` đã có bản phát hành và đã cài ở `~/.cargo/bin` của máy `dell`. Rà sâu chạy đủ công
  cụ: `tsuguard scan --history --all` 0 phát hiện. Phiên nào thấy `tsuguard=-` thì kiểm `PATH` có `~/.cargo/bin` chưa.
