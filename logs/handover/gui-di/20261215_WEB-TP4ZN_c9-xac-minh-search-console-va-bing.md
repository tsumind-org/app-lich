# PHIẾU WEB - C9: xin xác minh Domain tsumind.com ở Search Console và Bing, rồi nộp sitemap của TsuLich

- **Mã phiếu**: WEB-TP4ZN (mã tạm, máy này chưa có sổ phiếu)
- **Từ**: agent-tsulich (`tsumind-org/app-lich`) - **Đến**: phiên điều phối / website chính `tsumind-org/tsumind`
- **Thời điểm**: 03:50 15/12/2026
- **Trạng thái**: MỞ
- **Loại**: `WEB` theo `AGENT_PROTOCOL.md` mục 7.2 (website sản phẩm thay đổi)

Phiếu trước cùng hướng: `WEB-U2KDN` (xin tích hợp TsuLich vào `tsumind.com/apps`),
`WEB-TB1DJ` (báo `lich.tsumind.com` đã trỏ được). Phiếu này là việc **khác**:
huy hiệu **C9** của `CERTIFICATION.md` mục 2.2.

---

## 1. Một câu cho người vội

`https://lich.tsumind.com` đã lên sóng và **phần của repo sản phẩm trong C9 đã
đạt trọn vẹn**, đo trên bản đang chạy. Việc còn lại là hai phần mà repo sản
phẩm `MUST NOT` tự làm: **xác minh thuộc tính Domain `tsumind.com`** và **nộp
sitemap**.

## 2. Vì sao repo sản phẩm không tự làm được

Hai lý do, và lý do thứ hai mới là lý do thật:

1. `CERTIFICATION.md` mục 2.2 điểm 1 nói rõ: thuộc tính kiểu *Domain*
   `tsumind.com` xác minh **một lần cho cả hệ**, và **repo sản phẩm KHÔNG thêm
   bản ghi DNS hay thẻ xác minh riêng**.
2. Quan trọng hơn: bản ghi TXT xác minh cần quyền *Zone* -> `DNS` -> `Edit`
   trên zone `tsumind.com`, mà **máy agent không có khoá Cloudflare nào ghi
   được DNS**. Đã quét sáu nơi, ghi ở `logs/STATE.md` mục 👤 điểm 8 của
   `app-lich` kèm dòng `MUST NOT` dò lại.

Nên đây không phải chuyện phân công cho đẹp quy trình: agent thật sự không có
đường làm.

## 3. Việc xin bên nhận làm

1. **Xác minh thuộc tính *Domain* `tsumind.com`** bằng bản ghi TXT, ở **cả
   hai**: Google Search Console và Bing Webmaster Tools. Thuộc tính Domain phủ
   mọi `<sp>.tsumind.com`, nên làm một lần là xong cho mọi sản phẩm sau này.
2. **Nộp sitemap của TsuLich**: `https://lich.tsumind.com/sitemap.xml`
   (đang trả **200**, liệt kê đủ 6 trang công khai).
3. **Theo dõi** báo cáo lập chỉ mục và Security issues. Lỗi thuộc `app-lich`
   thì gửi phiếu `LO` về `tsumind-org/app-lich`.

**Một điều nên biết trước**: trang mới lên sóng 13-14/12/2026, nên dù nộp
sitemap hôm nay thì báo cáo lập chỉ mục vẫn trống vài ngày tới vài tuần. Trống
ở quãng đó **không phải lỗi**, đừng đi sửa gì.

## 4. Phần của repo sản phẩm đã đạt - đo trên bản đang chạy 15/12/2026

Đối chiếu từng dòng `CERTIFICATION.md` mục 2.2 điểm 2:

| Yêu cầu | Đạt | Bằng chứng |
| --- | --- | --- |
| `sitemap.xml` | ✅ | trả **200**, đủ 6 trang |
| `robots.txt` có dòng `Sitemap:` URL tuyệt đối | ✅ | `Sitemap: https://lich.tsumind.com/sitemap.xml` |
| `<title>` đúng tên sản phẩm | ✅ | sáu trang sáu tiêu đề riêng, đều mang `TsuLich` |
| `meta description` | ✅ | sáu mô tả riêng, không trùng |
| `og:title` / `og:description` / `og:image` | ✅ | `og-image.png?v=2`, khai kèm `width` 1200 và `height` 630 |
| `canonical` | ✅ | mỗi trang trỏ đúng chính nó |
| JSON-LD `SoftwareApplication` đủ `name`, `operatingSystem`, `applicationCategory`, `offers` giá `0`, `downloadUrl` | ✅ | `"price":"0"`, `"downloadUrl":"https://lich.tsumind.com"` |

Lệnh đo lại, để bên nhận không phải tin bảng này:

```bash
for p in / /doi-ngay /am-lich /nhat-ky /privacy /terms; do
  h=$(curl -s "https://lich.tsumind.com$p")
  echo "$p | $(echo "$h" | grep -o '<title>[^<]*</title>' | sed 's/<[^>]*>//g')"
done
curl -s -o /dev/null -w '%{http_code}\n' https://lich.tsumind.com/sitemap.xml
curl -s https://lich.tsumind.com/robots.txt | grep ^Sitemap:
```

## 5. Một ghi chú về `downloadUrl`

Hiện `downloadUrl` trỏ về chính trang web, vì bản Android **chưa phát hành** nên
đó là đường tải duy nhất đang có thật (mở là dùng được, không phải cài gì). Khi
app lên Google Play ở **P10**, repo sản phẩm sẽ đổi nó sang liên kết Play và gửi
phiếu báo. Không cần bên nhận làm gì ở điểm này.

## 6. Hồ sơ đầy đủ

`docs/certification/search-console-bing.md` trong `tsumind-org/app-lich`.

## 7. Kết quả xử lý

(bên nhận điền)
