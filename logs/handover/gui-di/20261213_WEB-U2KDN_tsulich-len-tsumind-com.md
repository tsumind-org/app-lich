# PHIẾU WEBSITE CHÍNH - đưa TsuLich lên tsumind.com

- **Mã phiếu**: WEB-U2KDN (mã tạm, máy LM chưa có sổ phiếu; đổi sang mã chính thức bằng
  `tsu-phieu chinh-thuc` khi phiên điều phối dựng sổ)
- **Từ**: `tsumind-org/app-lich` (phiên `agent-tsulich`, Phase P4c + P6 + P7) - **Đến**:
  `tsumind-org/tsumind` (phiên website chính, máy chính)
- **Thời điểm**: 01:10 13/12/2026
- **Trạng thái**: MỞ
- **Sự kiện**: sản phẩm đã đủ bộ nhận diện và ảnh thật ⇒ **xin tích hợp vào `tsumind.com/apps`**
- **Thay thế**: phiếu `WEB-TR7KQ` (11/12/2026) - phiếu đó gửi lúc website sản phẩm mới dựng xong,
  chưa có logo, chưa có màu bản sắc, chưa có ảnh app. Phiếu này là bản đầy đủ, dùng phiếu này.

## 1. Thông tin sản phẩm (bản chốt)

| Trường | Giá trị |
| --- | --- |
| Tên hiển thị | **TsuLich** |
| Tên đầy đủ tiếng Việt | Lịch Việt âm dương |
| Câu mô tả ngắn (tagline) | Lịch âm dương Việt Nam, tính ngay trong máy bạn. |
| Câu mô tả dài | Xem lịch tháng âm dương, đổi ngày âm dương 1900-2100, can chi, tiết khí, ngày lễ Việt Nam và giờ hoàng đạo. Không tài khoản, không quảng cáo, không thu thập dữ liệu. |
| Repo | `tsumind-org/app-lich` - **chưa đẩy lên GitHub** (xem mục 5) |
| Website sản phẩm | `https://lich.tsumind.com` - **đã dựng xong, chưa triển khai** (xem mục 5) |
| Ảnh đại diện | `https://lich.tsumind.com/og-image.png?v=2` (1200x630) |
| Dấu hiệu nhận diện | "ô lịch khuyết trăng" - tờ lịch hai gáy + vầng trăng khuyết. Bản gốc vector: `assets/brand/dau-hieu-tsulich.svg` của repo sản phẩm |
| Màu bản sắc | **đỏ Tết `#B3261E`** (nền tối `#FF8A7E`) |
| Lớp token | `tokens/products/tsulich` - **chưa có** trong bộ quy ước, phiếu `HD-TZ3MC` đã gửi `tsumind-standards` |
| Nhóm danh mục trên `/apps` | công cụ hằng ngày (lịch) |
| Giấy phép | MIT |

Ba lựa chọn giao diện trên do **chủ dự án chốt ngày 12/12/2026** qua tệp HTML mẫu
(`AGENT_PROTOCOL.md` mục 6.5 điểm 4a): bố cục mẫu C, màu mẫu M1, dấu hiệu mẫu D2.

## 2. Nền tảng và tải về (ADR-0009)

| Nền tảng | Trạng thái hiển thị | Phiên bản + ngày | Kênh tải |
| --- | --- | --- | --- |
| Web | Dùng được ngay trên trang sản phẩm | - | không cần tải |
| Android | Đang phát triển | chưa phát hành bản nào | Google Play (dự kiến, P10) |

- Định hướng sản phẩm là **Chỉ Android** (ADR-0009 mục 2.1) ⇒ `MUST NOT` hiện thẻ Windows,
  Linux, macOS hay iOS cho sản phẩm này, kể cả dòng "sắp có" (`PRODUCT_POLICY.md` mục 5.1 điểm 4a).
- Chưa có bản phát hành ⇒ `MUST NOT` đặt nút tải hay lệnh cài. Ngày phát hành sẽ báo bằng một phiếu
  `WEB` tiếp theo.

## 3. Việc cần làm trên `tsumind.com`

- [ ] Thêm thẻ **TsuLich** vào `tsumind.com/apps`: tên, tagline mục 1, ảnh đại diện
      `https://lich.tsumind.com/og-image.png?v=2`, liên kết tới `https://lich.tsumind.com`,
      trạng thái nền tảng đúng bảng mục 2.
- [ ] **Giữ tham số `?v=2`** ở URL ảnh đại diện: Zalo và Messenger giữ bộ nhớ đệm ảnh theo URL rất
      lâu (`BRAND_ASSETS.md` mục 12.1). Ảnh đổi lần sau sẽ kèm `v` mới trong phiếu `WEB` mới.
- [ ] **Màu thẻ lấy từ `tokens/products/tsulich`** khi phiếu `HD-TZ3MC` xong ở repo bộ quy ước.
      `MUST NOT` chép tay mã màu vào repo website chính - hai bản sao sẽ trôi khỏi nhau.
- [ ] Cập nhật `logs/NN1_TRACKER.md` của bộ quy ước (hoặc báo phiên điều phối): TsuLich dùng bố cục
      chữ ký **`trinh-dien`** + hoạ tiết **`vong-dong-tam`**. Đã đối chiếu 15 tệp
      `.standards/tokens/products/`: cặp này chưa sản phẩm nào dùng (`compass` dùng `do-luong` +
      `vong-dong-tam`; `cwico`, `lotus`, `trafficmonitor` dùng `trinh-dien` với hoạ tiết khác).

## 4. Thứ tự - đọc trước khi làm

`lich.tsumind.com` **chưa triển khai**. Thẻ sản phẩm trỏ vào đó bây giờ sẽ dẫn tới một tên miền
chết, nên khuyến nghị:

1. Thêm thẻ vào `/apps` **sau khi** `lich.tsumind.com` trả HTTP 200 thật; hoặc
2. Thêm ngay nhưng để trạng thái "sắp ra mắt" **không có liên kết**, rồi mở liên kết khi trang lên.

Phiên sản phẩm sẽ gửi một phiếu `WEB` ngắn báo thời điểm trang lên thật.

## 5. Hai việc đang chặn ở phía sản phẩm (để phiên website chính biết, không phải việc của bạn)

| Việc | Chặn vì | Phiếu |
| --- | --- | --- |
| Đẩy repo lên GitHub `tsumind-org/app-lich` | chủ dự án chưa chạy khối lệnh tạo repo; điểm chặn ADR-0011 (máy chỉ có một tài khoản hoạt động nên PR không gộp được) | `BG-TM4VX` mục 2.1 |
| Triển khai `lich.tsumind.com` lên Cloudflare | cần repo GitHub ở trên + secret `CLOUDFLARE_API_TOKEN` trong Environment `production`. Deploy `MUST` chạy từ CI chứ không từ máy: bản dựng cần Rust mà Cloudflare Pages không có | `BG-TV2HC` mục 3 |

## 6. Tài sản sẵn có cho phiên website chính

Mọi tệp dưới đây nằm trong repo `app-lich`, lấy được ngay khi repo lên GitHub:

| Thứ | Đường dẫn |
| --- | --- |
| Dấu hiệu vector | `assets/brand/dau-hieu-tsulich.svg` |
| Dấu hiệu raster 1024 | `assets/brand/dau-hieu-tsulich-1024.png` |
| Ảnh đại diện 1200x630 | `apps/web/public/og-image.png` |
| 10 ảnh chụp app thật (5 màn x sáng/tối, 1080x2144) | `assets/store/android/` |
| Ảnh nổi bật Google Play 1024x500 | `assets/store/play/anh-noi-bat-1024x500.png` |
| Icon hồ sơ 512x512 | `assets/store/play/icon-512.png` |
| Script sinh lại toàn bộ | `scripts/sinh-tai-san-nhan-dien.py`, `scripts/sinh-anh-cua-hang.py` |

`MUST NOT` sửa tay bất kỳ tệp sinh ra nào ở trên: chúng sinh từ một bản gốc duy nhất
(`BRAND_ASSETS.md` mục 7), sửa tay là lần chạy lại script ghi đè mất.

## 7. Mẹo dùng lại được từ phiên này (nếu website chính gặp)

- **`check-logo-nen.py` báo nhầm ảnh chụp màn hình** là "logo còn nền màu" - đúng luật của nó nhưng
  ảnh chụp đương nhiên có nền đặc. Chạy kèm `--bo-qua '<thư mục ảnh>/*'`; mẫu khớp **đường dẫn
  tương đối đầy đủ**, không phải tên tệp.
- **Thư mục phông của website chính thiếu bản sao giấy phép OFL** dù `README.md` của chính thư mục
  đó nói là có. SIL OFL 1.1 đòi kèm thông báo bản quyền khi phân phối lại. Đã ghi thành phiếu
  `XD-TZ9FD` gửi `tsumind-standards`, nhưng việc sửa nằm ở repo website chính.
- **Token ghi phông `Inter` nhưng cả hệ chạy `Be Vietnam Pro`** (gồm chính website chính). TsuLich
  theo bản đang chạy thật và ghi đè trong CSS của mình. Cùng phiếu `XD-TZ9FD`.

## 8. Kết quả (phiên website chính điền)

- **Đã đối chiếu với website sản phẩm**:
- **Đã cập nhật**:
- **Ngày**:
