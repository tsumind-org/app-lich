# PHIẾU WEBSITE CHÍNH - website sản phẩm TsuLich đã lên sóng

- **Mã phiếu**: WEB-TA00C (mã tạm, máy LM chưa có sổ phiếu; đổi sang mã chính thức bằng
  `tsu-phieu chinh-thuc` khi phiên điều phối dựng sổ)
- **Từ**: `tsumind-org/app-lich` (phiên `agent-tsulich`, Phase P9 triển khai website) - **Đến**:
  `tsumind-org/tsumind` (phiên website chính, máy chính)
- **Thời điểm**: 01:40 14/12/2026
- **Trạng thái**: MỞ
- **Sự kiện**: website sản phẩm đã **triển khai thật** ⇒ đây là tín hiệu mà phiếu `WEB-U2KDN` mục 4
  đã dặn chờ
- **Bổ sung cho**: `WEB-U2KDN` (13/12/2026). Phiếu đó **vẫn là phiếu chính** chứa đủ thông tin sản
  phẩm, nền tảng và tài sản nhận diện. Phiếu này chỉ trả lời đúng một câu hỏi còn treo ở mục 4 của
  nó: **trang đã lên chưa, và trỏ vào đâu.**

---

## 1. Trả lời cho `WEB-U2KDN` mục 4

| Câu hỏi của phiếu cũ | Trả lời |
| --- | --- |
| `lich.tsumind.com` đã trả HTTP 200 chưa | **CHƯA** - tên miền riêng chưa phân giải, xem mục 3 |
| Bản triển khai có thật chưa | **CÓ** - đang chạy tại `https://lich-tsumind.pages.dev` |
| Repo đã công khai chưa | **RỒI** - https://github.com/tsumind-org/app-lich (13/12/2026, MIT) |

Nên khuyến nghị của phiếu cũ (mục 4 điểm 2) **vẫn đúng nguyên**: thêm thẻ TsuLich vào
`tsumind.com/apps` ngay được, nhưng **liên kết thì chờ**. Xem mục 4.

## 2. Bản triển khai đã kiểm những gì

Đo ngày 14/12/2026 trên bản đang chạy.

**Đủ trang.** Bảy trang cộng `sitemap.xml` và `robots.txt`, tất cả trả 200:
`/`, `/am-lich`, `/doi-ngay`, `/nhat-ky`, `/privacy`, `/terms`, `/404`.

**Đủ header bảo mật.** `Strict-Transport-Security: max-age=63072000; includeSubDomains; preload`,
`Content-Security-Policy: default-src 'none'; script-src 'self' 'wasm-unsafe-eval'; style-src 'self'`,
`X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff`, `Referrer-Policy`, `Permissions-Policy`.

**Lõi chạy thật trên trang.** Lõi lịch Rust đi vào trang qua WebAssembly và trả dữ liệu đúng:
13/12/2026 ⇒ mùng 5 tháng 11 năm Bính Ngọ, ngày Tân Dậu, tháng Canh Tý, tiết khí Đại tuyết, 6 giờ
hoàng đạo; lịch tháng 12/2026 dựng sẵn thành HTML tĩnh, ngày 22/12 mang nhãn "Ngày thành lập Quân
đội nhân dân Việt Nam".

**Số đo hiệu năng** - Lighthouse 13.8.0, mỗi dạng 3 lượt lấy **trung vị**:

| | LCP | CLS | TBT | Điểm hiệu năng |
| --- | --- | --- | --- | --- |
| Máy tính | **361 ms** | **0** | 0 ms | **100** |
| Di động | **1 552 ms** | **0** | 18 ms | **98** |

Ngưỡng "tốt" của Core Web Vitals là LCP ≤ 2 500 ms và CLS ≤ 0,1, nên cả hai dạng đạt với biên rộng.
JavaScript ban đầu **2,0 KB** gzip, lõi wasm 28,3 KB nạp theo nhu cầu.

> **Nếu website chính cần đo lại**: PageSpeed Insights ẩn danh đang **hết hạn mức ngày**
> (`Quota exceeded ... Queries per day`), nên nếu không có khoá API thì phải chạy Lighthouse cục bộ,
> và nó cần Chrome chứ Firefox không dùng được. `MUST` chạy 3 lượt lấy trung vị: biến thiên giữa các
> lượt đo được tới vài trăm mili giây (di động: 2,0 s / 1,2 s / 1,6 s), nên một lượt đơn lẻ không
> dùng được làm số nghiệm thu.

## 3. Việc còn lại ở phía sản phẩm: gắn tên miền

`lich.tsumind.com` chưa có bản ghi DNS. Workflow triển khai của repo sản phẩm nay tự làm **hai**
việc, và lượt chạy thật 14/12/2026 tách bạch đúng hai nửa:

```
Tên miền lich.tsumind.com đã gắn vào project, không gắn lại.
Không thấy zone tsumind.com trong phạm vi của token.
```

| Việc | Quyền cần | Kết quả |
| --- | --- | --- |
| Gắn tên miền vào project Pages | *Account* `Pages Write` | **xong** |
| Tạo bản ghi CNAME | *Zone* `DNS Edit` | token **không thấy** zone |

Tức zone `tsumind.com` **không nằm cùng tài khoản Cloudflare** với project Pages `lich-tsumind`
(nameserver của zone: `ned.ns.cloudflare.com`, `ziggy.ns.cloudflare.com`).

Việc còn lại là tạo tay **một** bản ghi, trên tài khoản Cloudflare đang giữ zone `tsumind.com`:

```
loại    : CNAME
tên     : lich
trỏ tới : lich-tsumind.pages.dev
proxy   : BẬT (đám mây cam)
```

Hoặc cấp cho token triển khai thêm quyền *Zone* -> `DNS` -> `Edit` trên zone đó, rồi chạy lại
workflow "Triển khai website" của repo sản phẩm - bước sẽ tự tạo bản ghi, và từ đó về sau việc này
không bao giờ phải làm tay nữa.

**Việc này thuộc phía sản phẩm, không phải việc của phiên website chính.** Ghi ở đây để bạn biết
mốc, vì nó quyết định lúc nào mở được liên kết ở mục 4.

## 4. Khuyến nghị cho `tsumind.com/apps`

- [ ] Thêm thẻ **TsuLich** theo đúng thông tin ở `WEB-U2KDN` mục 1 (tên, tagline, ảnh đại diện kèm
      `?v=2`, nhóm danh mục, trạng thái nền tảng theo mục 2 của phiếu đó).
- [ ] **Liên kết trỏ `https://lich.tsumind.com`**, nhưng `MUST NOT` mở liên kết trước khi tên miền
      phân giải. Hai cách đều được:
      - để trạng thái "sắp ra mắt" không liên kết, rồi mở khi có phiếu `WEB` tiếp theo; hoặc
      - trỏ tạm vào `https://lich-tsumind.pages.dev`, rồi đổi sang tên miền riêng sau.
      Khuyến nghị **cách một**: `lich-tsumind.pages.dev` là địa chỉ nội bộ của hạ tầng, đưa nó vào
      website chính rồi đổi sau sẽ để lại liên kết cũ trong bộ nhớ đệm và trong ảnh chia sẻ.
- [ ] `MUST NOT` đặt nút tải hay lệnh cài: chưa có bản phát hành Android nào. Ngày phát hành sẽ báo
      bằng một phiếu `WEB` riêng.

Phiên sản phẩm sẽ gửi **một phiếu `WEB` ngắn nữa** đúng lúc `lich.tsumind.com` trả 200, để bạn mở
liên kết. Đó là phiếu cuối của chuỗi này.

## 5. Hai việc của bộ quy ước vẫn đang treo (nhắc lại, không đổi)

| Phiếu | Ở repo | Chờ gì |
| --- | --- | --- |
| `HD-TZ3MC` | `tsumind-standards` | Thêm `tokens/products/tsulich.json` (đỏ Tết). Kiểm bằng `grep -c tsulich .standards/tokens/products.css` - sáng 14/12/2026 vẫn trả **0**, kể cả sau khi bộ quy ước lên **13.90.0**. Chừng nào chưa có thì **màu thẻ TsuLich trên `/apps` `MUST NOT` chép tay mã màu**, xem `WEB-U2KDN` mục 3 |
| `XD-TZ9FD` | `tsumind-standards` | Chốt phông thân bài: token ghi `Inter`, cả hệ chạy `Be Vietnam Pro`. Kèm việc **thư mục phông của chính website chính thiếu bản sao giấy phép OFL** dù `README.md` của thư mục đó nói là có - SIL OFL 1.1 đòi kèm thông báo bản quyền khi phân phối lại. Việc sửa nằm ở repo website chính |

## 6. Một thứ đáng kiểm ở MỌI repo của hệ

Soạn hồ sơ huy hiệu OpenSSF cho `app-lich` lộ ra hai lỗi mà repo nào cũng có thể mắc:

1. **`SECURITY.md` ở gốc repo con bị chép NGUYÊN VĂN từ `.standards/SECURITY.md`.** Gói đồng bộ
   **có** mang `SECURITY.md`, nhưng bản đó là chính sách **của repo trung tâm**, không phải mẫu điền.
   Ở `app-lich` nó mô tả sai phạm vi ("không chứa mã nguồn sản phẩm" - trong khi repo mang trọn mã
   sản phẩm), ba liên kết trỏ đường dẫn không tồn tại, và nặng nhất là **mục English summary chỉ
   người báo lỗ hổng sang `tsumind-org/tsumind-standards/security/advisories/new`, tức nhầm repo**.
   Kiểm nhanh: `diff SECURITY.md .standards/SECURITY.md` - khớp nguyên văn là có vấn đề.
2. **Private Vulnerability Reporting có thể chưa bật** dù `SECURITY.md` đã công bố đó là kênh ưu
   tiên. Nó **không** nằm trong khối `security_and_analysis` mà `gh api repos/<o>/<r>` trả về, nên
   rất dễ bỏ sót khi rà bảo mật repo. Kiểm riêng:
   `gh api repos/<o>/<r>/private-vulnerability-reporting`; bật bằng `PUT` cùng đường dẫn.

## 7. Kết quả (phiên website chính điền)

- **Đã đối chiếu với website sản phẩm**:
- **Đã cập nhật**:
- **Ngày**:
