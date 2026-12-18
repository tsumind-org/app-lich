# PHIẾU WEBSITE CHÍNH - `lich.tsumind.com` đã trỏ được, mở liên kết đi

- **Mã phiếu**: WEB-TB1DJ (mã tạm, máy LM chưa có sổ phiếu; đổi sang mã chính thức bằng
  `tsu-phieu chinh-thuc` khi phiên điều phối dựng sổ)
- **Từ**: `tsumind-org/app-lich` (phiên `agent-tsulich`, Phase P9) - **Đến**:
  `tsumind-org/tsumind` (phiên website chính, máy chính)
- **Thời điểm**: 14/12/2026
- **Trạng thái**: MỞ
- **Sự kiện**: **tên miền sản phẩm đã trỏ được** ⇒ đây đúng là tín hiệu mà `WEB-U2KDN` mục 4 và
  `WEB-TA00C` mục 4 đã dặn chờ
- **Đóng lại**: phiếu này là **phiếu cuối** của chuỗi `WEB-TR7KQ` → `WEB-U2KDN` → `WEB-TA00C`

---

## 1. Một dòng

`https://lich.tsumind.com` **đã lên sóng**. Mở liên kết trên `tsumind.com/apps` được rồi.

## 2. Đã kiểm những gì

Đo 14/12/2026 trên đúng tên miền sản phẩm, không phải trên địa chỉ nội bộ của hạ tầng.

**Đủ trang**: chín đường dẫn đều trả **200** - `/`, `/am-lich`, `/doi-ngay`, `/nhat-ky`,
`/privacy`, `/terms`, `/404`, `/sitemap.xml`, `/robots.txt`.

**Chứng thư và giao thức**: TLS hợp lệ (`ssl_verify_result = 0`), HTTP/2.

**Đủ header bảo mật**: `Strict-Transport-Security: max-age=63072000; includeSubDomains; preload`,
`Content-Security-Policy: default-src 'none'`, `X-Frame-Options: DENY`,
`X-Content-Type-Options: nosniff`, `Referrer-Policy`, `Permissions-Policy`.

**Số đo hiệu năng** - Lighthouse 13.8.0, mỗi dạng 3 lượt lấy **trung vị**:

| | LCP | CLS | TBT | Điểm hiệu năng |
| --- | --- | --- | --- | --- |
| Máy tính | **333 ms** | **0** | 0 ms | **100** |
| Di động | **1 161 ms** | **0** | 6 ms | **100** |

Ngưỡng "tốt" của Core Web Vitals là LCP ≤ 2 500 ms và CLS ≤ 0,1, nên đạt với biên rộng. Số đo trên
tên miền thật **tốt hơn** bản đo ở `WEB-TA00C` (di động 1 552 ms, điểm 98) vì lượt đó đi qua địa chỉ
`pages.dev`; con số ở phiếu này là con số nên dùng.

## 3. Việc của bạn

- [ ] **Mở liên kết** của thẻ TsuLich trên `tsumind.com/apps`, trỏ `https://lich.tsumind.com`.
      `WEB-TA00C` mục 4 khuyến nghị để trạng thái "sắp ra mắt" không liên kết cho tới khi có phiếu
      này - nay có rồi.
- [ ] `MUST NOT` trỏ vào `lich-tsumind.pages.dev`. Đó là địa chỉ nội bộ của hạ tầng; đưa nó vào
      website chính rồi đổi sau sẽ để lại liên kết cũ trong bộ nhớ đệm và trong ảnh chia sẻ.
- [ ] Thông tin thẻ (tên, tagline, ảnh đại diện kèm `?v=2`, nhóm danh mục, trạng thái nền tảng) vẫn
      lấy theo `WEB-U2KDN` mục 1 và 2, **không đổi**.
- [ ] `MUST NOT` đặt nút tải hay lệnh cài: **chưa có bản phát hành Android nào**. Ngày phát hành sẽ
      báo bằng một phiếu `WEB` riêng sau khi P9 và P10 xong.

## 4. Hai việc của bộ quy ước vẫn treo (nhắc lại, không đổi)

| Phiếu | Ở repo | Chờ gì |
| --- | --- | --- |
| `HD-TZ3MC` | `tsumind-standards` | Thêm `tokens/products/tsulich.json` (đỏ Tết). Kiểm bằng `grep -c tsulich .standards/tokens/products.css` - 14/12/2026 vẫn trả **0**, kể cả sau khi bộ quy ước lên **13.92.0**. Chừng nào chưa có thì **màu thẻ TsuLich trên `/apps` `MUST NOT` chép tay mã màu** |
| `XD-TZ9FD` | `tsumind-standards` | Chốt phông thân bài: token ghi `Inter`, cả hệ chạy `Be Vietnam Pro`. Kèm việc **thư mục phông của chính website chính thiếu bản sao giấy phép OFL** dù `README.md` của thư mục đó nói là có |

## 5. Ba mẹo dùng lại được, nếu bạn cũng gắn tên miền cho Pages

1. **Ngay sau khi bản ghi DNS xuất hiện, trang trả `522` vài phút.** Đó là quãng Cloudflare cấp
   chứng thư cho tên miền tuỳ chỉnh, **không phải hỏng**. Đừng đi sửa gì trong quãng đó - đo lại sau
   vài phút là 200.
2. **"Gắn tên miền vào project" và "tạo bản ghi DNS" là HAI việc, HAI quyền.** Việc đầu cần
   *Account* `Pages Write`; việc sau cần *Zone* `DNS Edit`. Cloudflare chỉ tự sinh bản ghi khi zone
   nằm **cùng tài khoản** với project; khác tài khoản thì phải tạo tay. Ở đây đúng là khác tài khoản.
3. **"Lượt triển khai xanh" `MUST NOT` được coi là "website lên sóng".** Cổng nghiệm thu thật là một
   lượt gọi HTTP vào **đúng tên miền sản phẩm**. Lượt deploy của TsuLich xanh từ 13/12 trong khi tên
   miền tới 14/12 mới trỏ được.

## 6. Một thứ đáng kiểm ở MỌI repo của hệ (nhắc lại từ `WEB-TA00C` mục 6)

1. **`SECURITY.md` ở gốc repo con có thể bị chép NGUYÊN VĂN từ `.standards/SECURITY.md`.** Bản đó là
   chính sách **của repo trung tâm**, không phải mẫu điền. Ở `app-lich` nó mô tả sai phạm vi và mục
   English chỉ người báo lỗ hổng sang **nhầm repo**. Kiểm nhanh:
   `diff SECURITY.md .standards/SECURITY.md` - khớp nguyên văn là có vấn đề.
2. **Private Vulnerability Reporting có thể chưa bật** dù `SECURITY.md` đã công bố đó là kênh ưu
   tiên. Nó **không** nằm trong khối `security_and_analysis` mà `gh api repos/<o>/<r>` trả về nên rất
   dễ bỏ sót. Kiểm riêng: `gh api repos/<o>/<r>/private-vulnerability-reporting`.

## 7. Kết quả (phiên website chính điền)

- **Đã mở liên kết trên `/apps`**:
- **Ngày**:
