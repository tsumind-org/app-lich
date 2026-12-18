# PHIẾU HD-TZ3MC - thêm lớp bản sắc `tsulich` vào `tokens/products/`

- **Mã phiếu**: HD-TZ3MC (mã tạm, máy LM chưa có sổ phiếu; đổi sang mã chính thức bằng
  `tsu-phieu chinh-thuc` khi phiên điều phối dựng sổ)
- **Trạng thái**: MỞ
- **Từ**: phiên `tsumind-org/app-lich` (12/12/2026 02:10, Phase P4c website) - **Đến**: phiên bộ quy
  ước `tsumind-org/tsumind-standards`
- **Ưu tiên**: vừa - website `lich.tsumind.com` đang chạy một **lớp bản sắc tạm viết tay** trong repo
  sản phẩm; lớp đó `MUST` biến mất ngay khi lớp chính thức về

## 1. Bối cảnh

Chủ dự án chọn mẫu **M1 - đỏ Tết** ngày 12/12/2026 qua tệp HTML mẫu (`AGENT_PROTOCOL.md` mục 6.5
điểm 4a), cùng lần chọn dấu hiệu **D2 - ô lịch khuyết trăng** và bố cục trang chủ mẫu C.

`DESIGN_SYSTEM.md` mục 1.2 đặt lớp bản sắc sản phẩm ở `tokens/products/<id>.json` của **repo bộ quy
ước**, và `AGENTS.md` cấm repo con sửa `.standards/`. Nhưng website thì không chờ được: nó đã dựng
xong và đang mang màu xanh lớp nền, trùng với mọi sản phẩm khác trong hệ (trái tinh thần
`PRODUCT_POLICY.md` mục 5.1 điểm 2 về phần riêng của từng sản phẩm).

Cách xử lý tạm ở `app-lich` (đã ghi rõ trong mã và `docs/ARCHITECTURE.md` mục 10.4): một khối CSS
trong `apps/web/src/styles/global.css` viết **đúng khuôn mà `scripts/build-tokens.mjs` sinh ra**
(`:root[data-product="tsulich"]` và `:root[data-product="tsulich"][data-theme="dark"]`). Khi lớp
chính thức có trong `.standards/tokens/products.css`, phiên sản phẩm chỉ việc **xoá nguyên khối
đó**; không chỗ nào khác phải sửa vì website đã đặt `data-product="tsulich"` từ Phase P4.

## 2. Việc / đề xuất cụ thể

- [ ] Thêm `tokens/products/tsulich.json` rồi chạy `node scripts/build-tokens.mjs`. Giá trị đang
      chạy thật trên website (đã kiểm tương phản với lớp nền của hệ):

| Token | Sáng | Tối |
| --- | --- | --- |
| `primary` | `#B3261E` | `#FF8A7E` |
| `primary-hover` | `#8F1D18` | `#FFB0A6` |
| `primary-active` | `#731712` | `#FFC7C0` |
| `on-primary` | `#FFFFFF` | `#2B0A07` |
| `text-link` | `#9A2019` | `#FFA59B` |
| `accent` / `highlight` | `#8F1D18` | `#FFA59B` |
| `icon-info` / `icon-nav` | `#9A2019` / `#8F1D18` | `#FFA59B` |
| `focus-ring` | `#B3261E` | `#FF8A7E` |
| `glow` | `rgba(179,38,30,.10)` | `rgba(255,138,126,.12)` |
| `primary-from` → `primary-to` | `#B3261E` → `#731712` | `#FF8A7E` → `#C74A3E` |
| `primary-shadow` | `rgba(179,38,30,.26)` | `rgba(255,138,126,.26)` |

- [ ] Khai kèm trong tệp đó: bố cục chữ ký `trinh-dien`, hoạ tiết `vong-dong-tam` (đã khai ở
      `app-lich/docs/ARCHITECTURE.md` mục 10 và chưa sản phẩm nào trong hệ dùng cặp này).
- [ ] Bo góc và phông: TsuLich đang dùng đúng lớp nền, **không xin giá trị riêng** - để trống phần
      `radius`/`font` trong tệp JSON cho khỏi sinh khác biệt không ai cần.
- [ ] Ghi vào `logs/NN1_TRACKER.md` dòng của TsuLich (bố cục `trinh-dien` + `vong-dong-tam`) để phiên
      điều phối đối chiếu toàn hệ.

## 3. Lưu ý khi làm

- **Đỏ của bản sắc `MUST` tách khỏi đỏ báo lỗi.** Lớp nền tối có `--danger: #F87171`; nếu `primary`
  tối cũng rơi vào quãng đó thì người dùng đọc nút chính thành cảnh báo. Giá trị `#FF8A7E` ở trên đã
  chọn để lệch rõ khỏi `#F87171` mà vẫn đủ tương phản trên `#0A0A0A`.
- Lớp này áp cho **cả app Flutter**: `app-lich/scripts/build-flutter-tokens.py` sinh token Dart từ
  `.standards/tokens`, nên app sẽ đổi màu theo ngay lần chạy lại script sau khi phiếu này xong. Đó
  là điều chủ dự án đã chốt ("áp cho cả website và app"), không phải tác dụng phụ ngoài ý muốn.

## 4. Kết quả xử lý (phiên bộ quy ước điền)

-
