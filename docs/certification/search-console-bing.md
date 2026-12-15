# C9 - Google Search Console + Bing Webmaster Tools

> Hồ sơ theo `CERTIFICATION.md` mục 2.2. Mục đích ưu tiên của chủ dự án
> (03/12/2026): **sản phẩm hiện ra khi người dùng tìm kiếm**.

- **Sản phẩm**: TsuLich - `https://lich.tsumind.com`
- **Thuộc tính**: kiểu *Domain* `tsumind.com`, **một lần cho cả hệ**. Repo sản
  phẩm `MUST NOT` thêm bản ghi DNS hay thẻ xác minh riêng (mục 2.2 điểm 1).
- **Lập hồ sơ**: 14/12/2026, sau khi `https://lich.tsumind.com` lên sóng.

## 1. Ba phần việc của C9, ai làm phần nào

| Phần | Ai làm | Trạng thái 14/12/2026 |
| --- | --- | --- |
| 1. Xác minh thuộc tính *Domain* `tsumind.com` bằng bản ghi TXT ở cả hai công cụ | phiên điều phối / repo website chính `tsumind-org/tsumind` | **ngoài repo này**. Đã gửi phiếu `WEB-TP4ZN` |
| 2. Website sản phẩm đủ điều kiện lập chỉ mục | **repo này** | ✅ **đạt**, đo trên bản sống, bảng mục 2 |
| 3. Nộp sitemap và theo dõi báo cáo lập chỉ mục | phiên điều phối | **ngoài repo này**, cùng phiếu `WEB-TP4ZN` |

Bản ghi TXT xác minh cần quyền *Zone* -> `DNS` -> `Edit` trên zone
`tsumind.com`, mà token triển khai của repo này **không** có quyền đó
(`logs/STATE.md` mục 👤 điểm 8). Nên phần 1 và phần 3 ở đây `MUST NOT` tự làm,
kể cả khi agent được uỷ quyền toàn phần: không phải vì quy trình, mà vì **máy
không có khoá nào ghi được DNS**.

## 2. Phần của repo này - đối chiếu từng dòng `CERTIFICATION.md` mục 2.2 điểm 2

Đo ngày 14/12/2026 bằng `curl` trên **bản đang chạy**, không phải trên mã nguồn.

| Yêu cầu | Đạt | Bằng chứng |
| --- | --- | --- |
| `sitemap.xml` | ✅ | `https://lich.tsumind.com/sitemap.xml` trả **200**, liệt kê đủ 6 trang công khai. Nguồn: `apps/web/src/pages/sitemap.xml.ts` |
| `robots.txt` có dòng `Sitemap:` URL tuyệt đối | ✅ | `https://lich.tsumind.com/robots.txt` trả **200**, dòng `Sitemap: https://lich.tsumind.com/sitemap.xml`. Nguồn: `apps/web/public/robots.txt` |
| `<title>` đúng tên sản phẩm | ✅ | Sáu trang sáu tiêu đề riêng, đều mang tên `TsuLich` (bảng mục 3) |
| `meta description` | ✅ | Sáu trang sáu mô tả riêng, không trang nào trùng |
| `og:title` / `og:description` / `og:image` | ✅ | `apps/web/src/layouts/Base.astro` dòng 60-66; `og:image` là `https://lich.tsumind.com/og-image.png?v=2`, khai kèm `og:image:width` 1200 và `og:image:height` 630 |
| `canonical` | ✅ | `Base.astro` dòng 25 và 47; mỗi trang trỏ đúng chính nó (bảng mục 3) |
| JSON-LD `SoftwareApplication` | ✅ | `apps/web/src/pages/index.astro` dòng 119-141, nhúng ở `Base.astro` dòng 82 |
| JSON-LD có `name` | ✅ | `"name":"TsuLich"` |
| JSON-LD có `operatingSystem` | ✅ | `"operatingSystem":"Web, Android"` |
| JSON-LD có `applicationCategory` | ✅ | `"applicationCategory":"UtilitiesApplication"` |
| JSON-LD có `offers` giá `0` | ✅ | `"offers":{"@type":"Offer","price":"0","priceCurrency":"VND"}` |
| JSON-LD có `downloadUrl` | ✅ | `"downloadUrl":"https://lich.tsumind.com"` - bản Android chưa phát hành nên đường tải duy nhất đang có là chính trang web, mở là dùng được. Đổi sang liên kết Google Play ở **P10** |

## 3. Sáu trang, đo trên bản sống 14/12/2026

| Đường dẫn | `<title>` | `canonical` |
| --- | --- | --- |
| `/` | TsuLich - Lịch âm dương Việt Nam | `https://lich.tsumind.com` |
| `/doi-ngay` | Đổi ngày âm dương - TsuLich | `https://lich.tsumind.com/doi-ngay` |
| `/am-lich` | Lịch âm Việt Nam khác gì - TsuLich | `https://lich.tsumind.com/am-lich` |
| `/nhat-ky` | Nhật ký phiên bản - TsuLich | `https://lich.tsumind.com/nhat-ky` |
| `/privacy` | Chính sách quyền riêng tư - TsuLich | `https://lich.tsumind.com/privacy` |
| `/terms` | Điều khoản sử dụng - TsuLich | `https://lich.tsumind.com/terms` |

Lệnh đo lại, để phiên sau kiểm được mà không phải tin bảng này:

```bash
for p in / /doi-ngay /am-lich /nhat-ky /privacy /terms; do
  h=$(curl -s "https://lich.tsumind.com$p")
  echo "$p | $(echo "$h" | grep -o '<title>[^<]*</title>' | sed 's/<[^>]*>//g')"
done
curl -s -o /dev/null -w '%{http_code}\n' https://lich.tsumind.com/sitemap.xml
curl -s https://lich.tsumind.com/robots.txt | grep ^Sitemap:
```

## 4. Mức đích và cách biết đã đạt

`CERTIFICATION.md` đặt mức đích: *sản phẩm hiện ra khi tìm tên; không lỗi lập
chỉ mục, không cảnh báo Safe Browsing*. Hai điều kiện sau chỉ đọc được **bên
trong** Search Console, tức sau khi phần 1 xong. Nên hồ sơ này `MUST NOT` khai
C9 là "đạt" - nó mới đạt **phần của repo sản phẩm**.

Một điều đáng nói trước: trang mới lên sóng ngày 13-14/12/2026, nên dù nộp
sitemap hôm nay thì báo cáo lập chỉ mục vẫn trống vài ngày tới vài tuần. Trống
ở quãng đó **không phải lỗi**, đừng đi sửa gì.

## 5. Việc còn lại, theo đúng thứ tự

1. 👤 hoặc phiên điều phối: xác minh *Domain* `tsumind.com` ở Google Search
   Console và Bing Webmaster Tools bằng bản ghi TXT (phiếu `WEB-TP4ZN`).
2. Phiên điều phối: nộp `https://lich.tsumind.com/sitemap.xml`.
3. Phiên điều phối: theo dõi báo cáo lập chỉ mục + Security issues; lỗi thuộc
   repo này thì gửi phiếu `LO` về `tsumind-org/app-lich`.
4. **P10**: đổi `downloadUrl` sang liên kết Google Play khi app phát hành.
