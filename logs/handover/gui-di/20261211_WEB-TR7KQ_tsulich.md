# PHIẾU WEBSITE CHÍNH - TsuLich: dựng mới

- **Mã phiếu**: WEB-TR7KQ (mã tạm, máy LM chưa có sổ phiếu; đổi sang mã chính thức bằng
  `tsu-phieu chinh-thuc` khi phiên điều phối dựng sổ)
- **Từ**: `tsumind-org/app-lich` (phiên `agent-tsulich`, Phase P4) - **Đến**: `tsumind-org/tsumind`
- **Thời điểm**: 03:50 11/12/2026
- **Trạng thái**: **THAY THẾ** bởi phiếu `WEB-U2KDN` (13/12/2026) - phiếu đó là bản đầy đủ, có logo,
  màu bản sắc và ảnh app thật. Giữ phiếu này làm lịch sử, **không làm theo nó**.
- **Sự kiện**: dựng mới

## 1. Thông tin sản phẩm

| Trường | Giá trị |
| --- | --- |
| Tên hiển thị | **TsuLich** |
| Tên đầy đủ tiếng Việt | Lịch Việt âm dương |
| Câu mô tả ngắn | Lịch Việt âm dương xem được khi không có mạng, dữ liệu chỉ ở thiết bị. |
| Repo | `tsumind-org/app-lich` (chưa đẩy lên GitHub, xem mục 5) |
| Website sản phẩm | `https://lich.tsumind.com` - trạng thái: **đã dựng xong ở máy, chưa triển khai** |
| Ảnh đại diện | `https://lich.tsumind.com/og-image.png` (1200x630) - **đã có** trong repo, bản chữ, bản có logo chờ Phase P7 |
| Biểu tượng + màu bản sắc | `tokens/products/tsulich` - **chưa có**, xem mục 5 |
| Nhóm danh mục trên `/apps` | công cụ hằng ngày (lịch) |

## 2. Nền tảng và tải về (ADR-0009)

| Nền tảng | Trạng thái hiển thị | Phiên bản + ngày | Kênh tải |
| --- | --- | --- | --- |
| Web | Dùng được ngay trên trang sản phẩm | - | không cần tải |
| Android | Sắp có | chưa có bản nào | Google Play (dự kiến) |

Định hướng sản phẩm là **Chỉ Android** (ADR-0009 mục 2.1), nên không có bản Windows và `MUST NOT`
hiện thẻ Windows cho sản phẩm này.

## 3. Việc cần làm trên `tsumind.com`

- [ ] **Chưa làm gì.** Phiếu này gửi sớm để phiên website chính biết sản phẩm đang tới, nhưng
      `tsumind.com/apps` `SHOULD` chờ tới khi `lich.tsumind.com` thật sự trỏ được: trang chưa triển
      khai thì thẻ sản phẩm sẽ dẫn tới một tên miền chết.
- [ ] Khi `lich.tsumind.com` lên: thêm thẻ TsuLich vào `/apps`, lấy ảnh đại diện từ
      `https://lich.tsumind.com/og-image.png`, trạng thái nền tảng ghi đúng mục 2.
- [ ] Phiên sản phẩm sẽ gửi phiếu `WEB` thứ hai khi trang lên thật và khi bản Android đầu tiên phát
      hành.

## 4. Ghi chú phát hành ngắn

Chưa phát hành bản nào cho người dùng.

## 5. Hai việc còn mở phía sản phẩm

1. **Repo chưa lên GitHub.** Tạo repo công khai thuộc nhóm "công khai lần đầu"
   (`AGENT_PROTOCOL.md` mục 6.5 điểm 2) và ruleset thuộc nhóm DỪNG (ADR-0011 mục 2.5 điểm 4), nên
   khối lệnh đã soạn sẵn chờ chủ dự án chạy - phiếu `BG-TM4VX` của repo `app-lich`.
2. **Chưa có lớp bản sắc `tokens/products/tsulich.json`.** Website đang chạy bằng lớp nền của hệ và
   đã đặt `data-product="tsulich"` nên sẽ nhận lớp riêng ngay khi có. Đề xuất để phiên điều phối
   đối chiếu trùng lặp toàn hệ (`DESIGN_SYSTEM.md` mục 1.2, ADR-0033):

   | Trường | Đề xuất | Lý do |
   | --- | --- | --- |
   | `hue` | 28 (đỏ cam, "đỏ Tết") | Dải trống: láng giềng gần nhất là `compass` 47 và `contact` 350 |
   | `chroma` | 0,19 | Đủ đậm để khác lớp nền, vẫn đạt tương phản WCAG AA ở cả Sáng và Tối |
   | `layout` | `trinh-dien` | Sản phẩm tự là hình minh hoạ: lịch thật nằm ngay hero |
   | `motif` | `vong-dong-tam` | Vòng đồng tâm nhắc chu kỳ tuần trăng |
   | `shape` | `mem` | Lịch là thứ dùng hằng ngày, bo mềm đọc thân thiện hơn |
   | `fontDisplay` | `Be Vietnam Pro` | Phông do người Việt thiết kế, dấu phụ chuẩn |

   Cặp `trinh-dien` + `vong-dong-tam` **chưa sản phẩm nào dùng** (đã đối chiếu 15 tệp
   `tokens/products/`: `compass` dùng `do-luong` + `vong-dong-tam`; `cwico`, `lotus`,
   `trafficmonitor` dùng `trinh-dien` với hoạ tiết khác).

   Theo `AGENT_PROTOCOL.md` mục 6.5 điểm 4a, lựa chọn bản sắc là nhóm **G** nên `MUST` có tệp HTML
   mẫu cho chủ dự án xem trước khi chốt. Phiên sản phẩm sẽ dựng tệp mẫu đó ở Phase P7 (cùng logo và
   phông tự lưu trữ), vì chọn màu mà chưa có logo thì đo `seed.hex` từ đâu.

## 6. Bài học rút ra khi làm website sản phẩm

- **CSP chặt được cả `style-src 'self'`**, không chỉ `script-src`: đặt `inlineStylesheets: 'never'`
  trong `astro.config.mjs` là xong, đổi lấy một request CSS mà bỏ được `unsafe-inline` cho style.
  Astro mặc định `'auto'` sẽ nhúng CSS nhỏ vào HTML và buộc phải mở `unsafe-inline`.
- **`wasm-unsafe-eval` là bắt buộc** nếu trang chạy WebAssembly. Nó chỉ cho biên dịch wasm, không mở
  lại `eval()` của JavaScript - đừng thay bằng `unsafe-eval`.
- **Khối `<script type="application/json">` và `application/ld+json` không bị `script-src` chặn**
  (chúng là khối dữ liệu, không phải mã chạy được), nên JSON-LD và dữ liệu khởi tạo vẫn nhúng được
  dưới CSP chặt.
- **Dựng sẵn nội dung động thành HTML tĩnh bằng đúng hàm mà trình duyệt gọi.** Ở đây dữ liệu tháng
  lúc build sinh bằng `cargo run --example` gọi chính hàm của cầu nối WebAssembly, nên HTML tĩnh và
  phần chạy trong trình duyệt không thể lệch nhau. Kết quả: JavaScript ban đầu **2,0 KB** gzip, lõi
  28,5 KB chỉ nạp khi người dùng chuyển tháng.
- **Cổng ngân sách nên đọc bản dựng thật, không đọc cấu hình.**
  `apps/web/scripts/kiem-ngan-sach.mjs` quét `dist/`, cộng kích thước gzip của mọi tệp mà HTML trỏ
  tới, chặn luôn mã nội dòng và `modulepreload` trỏ tới wasm. Dùng lại được cho website khác: không
  phụ thuộc Astro, chỉ đọc HTML.
- **`cp` từ `.standards/` thất bại ở lần chạy thứ hai** vì tệp nguồn là chỉ-đọc nên bản chép cũng
  chỉ-đọc. Dùng `install -m 0644` thay cho `cp`.
- **Tên thư mục bản dựng nên là `build/`**: cổng kiểm quy ước (mục "mã nguồn bị ignore") nhận
  `build/`, `dist/`, `target/` là bản dựng nên không báo nhầm khi tệp `.js`/`.d.ts` sinh ra bị
  `.gitignore` chặn.

## 6b. Cập nhật 12/12/2026 - sản phẩm đã có bản sắc riêng và ảnh thật

Phiên `app-lich` Phase P4c. Ba thứ ở mục 1 **đổi**, phiên website chính lấy theo bản này:

| Trường | Giá trị mới |
| --- | --- |
| Ảnh đại diện | `https://lich.tsumind.com/og-image.png?v=2` - **đã có dấu hiệu sản phẩm**, nền tối, màu đỏ Tết. Thêm `?v=2` vì Zalo và Messenger giữ bộ nhớ đệm ảnh theo URL rất lâu (`BRAND_ASSETS.md` mục 12.1) |
| Biểu tượng | **đã có**: dấu hiệu "ô lịch khuyết trăng", chủ dự án chọn mẫu D2 ngày 12/12/2026. Bản gốc ở `assets/brand/dau-hieu-tsulich.svg` của repo sản phẩm |
| Màu bản sắc | **đỏ Tết `#B3261E`** (nền tối `#FF8A7E`), chủ dự án chọn mẫu M1 cùng ngày. Lớp `tokens/products/tsulich` chưa có trong bộ quy ước - phiếu `HD-TZ3MC` đã gửi repo `tsumind-standards`; `tsumind.com/apps` `SHOULD` lấy màu từ đó khi có, đừng chép tay |

Thay đổi khác của website sản phẩm (không chặn việc của website chính):

- Thêm trang **`/nhat-ky`** (nhật ký phiên bản - khối bắt buộc của `PRODUCT_POLICY.md` mục 5.1
  điểm 4), dựng từ `CHANGELOG.md` nên không có bản nội dung thứ hai.
- Trang chủ nay có **ảnh chụp thật của app Android đang chạy** (4 khối tính năng xếp so le chữ -
  ảnh, 3 ảnh ở khối Nền tảng, có bản nền sáng và nền tối). Bộ ảnh gốc ở `assets/store/android/` của
  repo sản phẩm, dùng lại được cho hồ sơ Google Play.
- Bộ tài sản nhận diện bắt buộc của mục 12.1 nay **đủ**: `favicon.ico` 7 lớp, `favicon-96x96.png`,
  `apple-touch-icon.png`, `og-image.png`.

Trạng thái nền tảng ở mục 2 **giữ nguyên**: Web dùng được ngay, Android đang phát triển, chưa phát
hành bản nào nên chưa có kênh tải. Website sản phẩm vẫn **chưa triển khai** (chờ repo GitHub +
Cloudflare, phiếu `BG-TM4VX`), nên khuyến nghị ở mục 3 không đổi: đừng thêm thẻ vào `/apps` tới khi
`lich.tsumind.com` trỏ được thật.

## 7. Kết quả (phiên website chính điền)

- **Đã đối chiếu với website sản phẩm**:
- **Đã cập nhật**:
- **Ngày**:
