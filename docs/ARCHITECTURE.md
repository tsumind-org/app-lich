# KIẾN TRÚC TsuLich

| Mục | Giá trị |
| --- | --- |
| Tên chuẩn dự án | `tsumind/app-lich` (PRJ-0101) |
| Tên hiển thị | **TsuLich** |
| Bộ quy ước | `v13.79.0` (xem `.standards-version`) |
| Ngày khởi tạo | 11/12/2026 |

## 1. Sản phẩm là gì

Công cụ xem lịch Việt Nam: lịch dương (Gregorian) và lịch âm, chạy **hoàn toàn trên thiết bị**,
không tài khoản, không quảng cáo, không bán gì. Bản sau bổ sung sổ tay ghi chú gắn theo ngày.

Chủ dự án chốt phạm vi 11/12/2026: **lõi lịch trước, sổ tay ghi chú ở phase sau**.

## 2. Nền tảng (ADR-0009)

Định hướng sản phẩm: **Chỉ Android** - chủ dự án chốt 11/12/2026.

| Thứ tự | Nền tảng | Trạng thái |
| --- | --- | --- |
| 1 | Website giới thiệu riêng `lich.tsumind.com` | Đang phát triển |
| 2 | Android | Đang phát triển (sau website) |

- **Không** có bản máy tính. Nhờ vậy dự án đi theo dòng "Chỉ Android: Website → Android" của
  ADR-0009 mục 2.1 và **không** phải qua cổng Windows ở mục 2.3.
- Linux/macOS/iOS: **dừng** theo ADR-0009 mục 2.4. Chưa ấn định ngày.
- Theo ADR-0009 mục 2.4 điểm 2a: website, giao diện app, README, hồ sơ cửa hàng `MUST NOT`
  hiển thị thẻ/nút/ghi chú của Linux/macOS/iOS - kể cả dòng "Sắp có".
- Khả năng chuyển giữ từ đầu (mục 5.3 điểm 5): lõi nghiệp vụ không gọi API riêng của một hệ
  điều hành; Application ID `com.tsumind.tsulich` chốt sẵn, không đổi về sau.

Muốn thêm bản máy tính về sau ⇒ phải làm Windows **trước** Android theo ADR-0009, hoặc chủ dự án
duyệt một ngoại lệ ghi vào ADR-0009 mục 4. Không tự đảo.

## 3. Ngôn ngữ và framework

Chọn theo `LANGUAGE_SELECTION.md` mục 5.2 (bảng định hướng), tất cả đều là mức ⭐ - không dùng
ngoại lệ nào.

| Lớp | Chọn | Mức | Vì sao |
| --- | --- | --- | --- |
| Lõi nghiệp vụ (lịch âm, can chi, tiết khí) | **Rust** | ⭐ | Mục 5.1: mã mới làm tính toán thuần. Một lõi duy nhất dùng cho cả app và web ⇒ không bao giờ lệch kết quả giữa hai nền tảng |
| Giao diện app | **Flutter (Dart)** | ⭐ | Mặc định của hệ cho đa nền tảng; dùng chung `tsumind_ui` |
| Cầu nối lõi ↔ app | **`flutter_rust_bridge`** | ⭐ | Mục 5.2 bảng "App điện thoại" |
| Lõi cho web | **Rust → WASM** | ⭐ | Cùng mã nguồn với app |
| Website | **TypeScript `strict` + Astro** | ⭐ | Mục 5.2 bảng "Website"; Astro cho trang tĩnh nhẹ, đạt ngân sách JS ≤ 170 KB |
| Hạ tầng web | **Cloudflare Workers/Pages** | ⭐ | `FREE_TIER_STACK.md`; 0 đồng |

**Phương án đã cân nhắc và loại:**

- **Kotlin + Jetpack Compose thuần Android** (⭐ cho Android gốc): loại vì phải viết lại toàn bộ
  thuật toán lịch lần thứ hai cho website ⇒ hai bản dễ lệch nhau, đúng cái sai mà dự án này không
  được phép mắc ("hoạt động chính xác trên mọi thiết bị").
- **Dart thuần, không lõi Rust** (được phép theo mục 5.2): loại vì vẫn phải viết lại cho web, và
  mục 5.1 yêu cầu cân nhắc Rust trước cho mã tính toán mới.
- **React Native** (✅): loại vì mức thấp hơn Flutter và hệ đã có `tsumind-ui-flutter`.
- **Assembly**: không có trong bảng mục 2; mục 5.2 điểm 2 `MUST NOT` viết mới bằng C/C++, Assembly
  càng không đạt bốn tiêu chí "ngôn ngữ mạnh". Rust `#![forbid(unsafe_code)]` đã đủ nhanh: phép
  tính lịch cho một tháng là vài trăm phép dấu phẩy động.

**Ràng buộc `MUST` đang áp:**

- Rust: `#![forbid(unsafe_code)]` ở crate lõi; CI chạy `cargo clippy -- -D warnings`, `cargo deny`,
  `cargo machete`.
- Dart: `flutter analyze --fatal-infos`.
- TypeScript: `strict` + `noUncheckedIndexedAccess`; `tsc --noEmit` trong CI.
- Ngân sách (mục 5.1), vượt ⇒ chặn phát hành: khởi động nguội tới khung đầu **≤ 1,5 giây**;
  APK mỗi ABI **≤ 25 MB**; web LCP **≤ 2,5 giây**, JS ban đầu **≤ 170 KB** gzip, CLS **≤ 0,1**.

## 4. Kiến trúc lớp

Tách ba lớp theo `LANGUAGE_SELECTION.md` mục 5.2 điểm 5:

```
┌─────────────────────────────┬─────────────────────────────┐
│  apps/mobile  (Flutter)     │  apps/web  (Astro + TS)     │  ← lớp giao diện
│  Dart, chỉ hiển thị + nhập  │  TypeScript strict          │     (phụ thuộc nền tảng)
└──────────────┬──────────────┴──────────────┬──────────────┘
               │ flutter_rust_bridge         │ wasm-bindgen
┌──────────────┴─────────────────────────────┴──────────────┐
│  crates/tsulich-core  (Rust, #![forbid(unsafe_code)])     │  ← lõi thuần
│  Không I/O, không mạng, không hệ điều hành. Hàm thuần.    │     (dùng chung, có test)
└───────────────────────────────────────────────────────────┘
┌───────────────────────────────────────────────────────────┐
│  crates/tsulich-store  (Rust)   lưu trữ cục bộ, mã hoá    │  ← lớp hạ tầng
└───────────────────────────────────────────────────────────┘
```

Nguyên tắc: lõi **không** biết mình đang chạy trên Android hay trong trình duyệt. Mọi phép tính
lịch có cùng một kết quả ở mọi nơi vì chỉ có một bản mã.

## 5. Thuật toán lịch âm - quyết định và rủi ro

Lịch âm Việt Nam **không** trùng lịch âm Trung Quốc. Khác biệt nằm ở múi giờ dùng để xác định
thời điểm Sóc (New Moon) và Trung khí:

- Việt Nam: **UTC+7** từ 01/01/1968; trước đó dùng **UTC+8**.
- Trung Quốc: UTC+8.

Hệ quả thật: có năm mùng 1 Tết của hai nước lệch nhau một ngày. Một thư viện lịch âm "Trung Quốc"
dùng thẳng sẽ **sai** vào đúng những ngày người dùng quan tâm nhất.

**Quyết định:** tự cài đặt trong `crates/tsulich-core` theo thuật toán thiên văn (Jean Meeus),
tham số múi giờ **đưa vào từ ngoài** chứ không viết cứng:

1. Tính ngày Julian của thời điểm Sóc và của Trung khí theo múi giờ truyền vào.
2. Tháng 11 âm là tháng chứa **Đông chí** (kinh độ mặt trời 270°).
3. Năm có 13 tháng Sóc giữa hai tháng 11 ⇒ có tháng nhuận; tháng nhuận là tháng đầu tiên **không
   chứa Trung khí**.

**Rủi ro và cách chặn:** thuật toán này sai một ngày là người dùng mất Tết. Nên `MUST` có bộ dữ
liệu đối chiếu (ngày Tết, ngày nhuận, Đông chí) trải **1900-2100**, so với nguồn độc lập, chạy
trong CI như test chặn merge. Không có bộ đối chiếu thì không phát hành.

## 6. Phân loại dữ liệu (`SECURITY_BASELINE.md` mục 2)

| Dữ liệu | Mức | Ghi chú |
| --- | --- | --- |
| Dữ liệu lịch, tiết khí, can chi, ngày lễ | **D0** | Kết quả tính toán, công khai, không có gì riêng tư |
| Cài đặt người dùng (hiển thị, cỡ chữ) | **D1** | Chỉ trong thiết bị |
| Ghi chú và sự kiện người dùng tự tạo (phase sau) | **D2** | Người dùng tự tạo; app **không thu thập, không truyền đi**. Mã hoá khi lưu bằng kho khoá của hệ điều hành |

- **Không có D3.** Không mật khẩu, không token phiên, không khoá API trong sản phẩm - vì sản phẩm
  không có tài khoản (ADR-0008).
- Không thu thập trường dữ liệu cá nhân nào ⇒ không phát sinh nghĩa vụ đăng ký xử lý dữ liệu cá
  nhân theo Luật 91/2025/QH15 và NĐ 356/2025/ND-CP. Đối chiếu lại khi thêm tính năng chạm dữ liệu.
- Ghi chú D2 `MUST` dùng `EncryptedSharedPreferences`/Keystore trên Android
  (`LANGUAGE_SELECTION.md` mục 4), không để ở bộ nhớ ngoài không mã hoá.

## 7. Mạng: không có, trừ hai việc đã khai (ADR-0008)

Sản phẩm chỉ dùng mạng cho E1-E5 của ADR-0008: **kiểm phiên bản** và **tải gói đã ký**. Không tài
khoản, không telemetry, không báo lỗi qua mạng, không phông chữ hay script từ CDN bên thứ ba.

Khai báo ở `network-egress.json` theo mẫu `templates/network-egress.json`; cổng
`scripts/check-network-egress.sh` chặn mọi đích đến không khai.

## 8. Hạn mức 0 đồng (`FREE_TIER_STACK.md` mục 4)

Dự án **chưa thêm dịch vụ nào ngoài** những thứ hệ đã dùng. Trả lời 6 câu cho hạ tầng web:

1. **Project đã có thứ làm được việc này chưa?** Có - hệ đã dùng Cloudflare Pages/Workers cho
   website sản phẩm khác. Không thêm nhà cung cấp mới.
2. **Hạn mức và mức dùng ước lượng?** Cloudflare Pages: không giới hạn băng thông, 500 lượt build
   mỗi tháng. Website này là trang tĩnh, lõi lịch chạy bằng WASM **trong trình duyệt người dùng**
   nên không tốn request Worker cho việc tính lịch. Ước lượng dưới 5 % hạn mức.
3. **Có vùng Singapore/Tokyo?** Có - Cloudflare có PoP tại cả hai, người dùng Việt Nam vào gần.
4. **Nhà cung cấp bỏ gói miễn phí thì chuyển đi mất bao lâu?** Dưới một ngày: website là tệp tĩnh,
   đem sang GitHub Pages hoặc bất kỳ host tĩnh nào cũng chạy, không có logic phía máy chủ.
5. **Chạm dữ liệu mức nào?** D0. Website không nhận, không lưu dữ liệu người dùng; không form,
   không cookie theo dõi.
6. **Ai giữ tài khoản, khoá xoay thế nào?** Chủ dự án giữ token gốc theo ADR-0031; agent dùng token
   con. Nhóm bí mật và cách xoay theo `SECURITY_BASELINE.md` mục 12.3 (nhóm A/B agent tự xoay).

**Chi phí dự kiến: 0 đồng.** Không hạng mục nào cần trả tiền. Khoản duy nhất có thể phát sinh là
phí một lần 25 USD mở tài khoản Google Play Console - việc của chủ dự án, không phải hạ tầng.

## 9. Ghi chú về mã dự án PRJ-0101

`PROJECTS_LAYOUT.md` mục 4 yêu cầu cấp `PRJ-NNNN` tuần tự từ bản đồ máy
`~/.local/share/tsumind/projects-map.tsv`. Khi khởi tạo dự án này (11/12/2026) trên máy LM:

- Bản đồ đó **chưa tồn tại** trên máy này.
- Quét toàn bộ 41 kho gương: **không repo nào** có `.tsu/project.json`, nên không có mã nào được
  cấp thực tế. Mã duy nhất nhìn thấy là `PRJ-0001` và `PRJ-0007` trong **tệp mẫu**.

Cấp tuần tự từ `0008` sẽ gần như chắc chắn trùng với mã mà máy chính cấp cho các dự án đang có khi
nó áp ADR-0010. Nên dự án này nhận **`PRJ-0101`**, dải `01xx` tách hẳn khỏi dải `00xx` của bản đồ
dự kiến. Đánh đổi: mã mang một chút ý nghĩa, trái tinh thần "không mang nghĩa" của mục 4 - đổi lấy
việc chắc chắn không trùng một mã đã tuyên bố là bất biến.

Đã gửi phiếu `XD` cho phiên điều phối để hợp nhất bản đồ khi máy chính áp ADR-0010.
