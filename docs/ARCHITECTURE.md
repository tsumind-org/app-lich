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

## 5. Thuật toán lịch âm - quyết định, cài đặt và rủi ro đã đo

Lịch âm Việt Nam **không** trùng lịch âm Trung Quốc. Khác biệt nằm ở múi giờ dùng để xác định
thời điểm Sóc (New Moon) và Trung khí:

- Việt Nam: **UTC+7** từ 01/01/1968; trước đó dùng **UTC+8**.
- Trung Quốc: UTC+8.

Hệ quả thật, đã chốt thành test trong `crates/tsulich-core/tests/moc_lich_cong_bo.rs`:

| Năm | Lịch Việt Nam | Lịch âm tính ở UTC+8 | Vì sao |
| --- | --- | --- | --- |
| 1968 | Tết 29/01 | 30/01 | Kỳ Sóc lúc 23 giờ 29 ngày 29/01 giờ UTC+7, đã sang 00 giờ 29 ngày 30/01 ở UTC+8 |
| **1985** | **Tết 21/01** | **20/02** | Đông chí 1984 lúc 23 giờ 23 ngày 21/12 giờ UTC+7, đã sang 22/12 ở UTC+8 ⇒ hai nước đặt tháng 11 âm vào hai tháng khác nhau, Tết lệch **một tháng** |
| 2007 | Tết 17/02 | 18/02 | Kỳ Sóc lúc 23 giờ 14 ngày 17/02 giờ UTC+7, biên 46 phút |

Một thư viện lịch âm "Trung Quốc" dùng thẳng sẽ **sai** vào đúng những ngày người dùng quan tâm
nhất, và năm 1985 thì sai cả tháng.

### 5.1. Quyết định và cài đặt

Tự cài đặt trong `crates/tsulich-core` theo thuật toán thiên văn, tham số múi giờ **đưa vào từ
ngoài** (`TimeZoneRule`) chứ không viết cứng:

1. Mùng 1 âm là **ngày dân sự chứa thời điểm Sóc**, cắt theo múi giờ truyền vào.
2. Tháng 11 âm là tháng chứa **Đông chí** (kinh độ mặt trời 270 độ).
3. Năm có 13 tháng Sóc giữa hai tháng 11 ⇒ có tháng nhuận; tháng nhuận là tháng đầu tiên **không
   chứa Trung khí** (kinh độ mặt trời qua bội số của 30 độ).

| Mô-đun | Việc | Nguồn công thức |
| --- | --- | --- |
| `julian` | JDN ↔ ngày dương lịch, thứ trong tuần | Fliegel - Van Flandern, toàn số nguyên |
| `delta_t` | ΔT = TT - UT | đa thức Espenak - Meeus (NASA) |
| `sun` | kinh độ biểu kiến mặt trời, dò thời điểm qua một kinh độ | Meeus 1998 chương 25 |
| `moon` | thời điểm Sóc thật | Meeus 1998 chương 49 (25 số hạng tuần hoàn + 14 số hạng nhiễu hành tinh) |
| `time_zone` | quy tắc múi giờ, cầu TT ↔ ngày dân sự | ADR của dự án, xem bảng trên |
| `lunar` | bảng tháng, tháng nhuận, chuyển đổi hai chiều | ba quy tắc ở trên |
| `sexagenary` | can chi năm, tháng, ngày, giờ | chu kỳ 60, mốc ở mục 5.6 |
| `solar_term` | 24 tiết khí, Trung khí và Tiết | kinh độ mặt trời bội số 15 độ |
| `lucky_hour` | giờ hoàng đạo | bảng tra của lịch Việt Nam, mục 5.6 |
| `holiday` | ngày lễ, ngày kỷ niệm, lễ truyền thống | Bộ luật Lao động 2019 điều 112 và lịch in |
| `api` | biên cho app Flutter và website | mục 5.7 |
| `api::json` | tuần tự hoá JSON, dùng chung cho hai cầu nối | mục 5.7 |

Dải hỗ trợ: **năm âm 1900-2100**. Ngoài dải trả lỗi tường minh (`CalendarError`), không panic,
không tính bừa. Crate `#![forbid(unsafe_code)]`, không phụ thuộc crate ngoài, dựng được cho cả
`wasm32-unknown-unknown` và các đích Android.

### 5.2. Bốn tầng đối chiếu (điều kiện nghiệm thu P1)

| Tầng | Đối chiếu với gì | Kết quả |
| --- | --- | --- |
| `doi_chieu_bang_du_lieu.rs` | bảng `tests/doi-chieu/tet-va-thang-nhuan-1900-2100.tsv` | 201/201 năm khớp ngày Tết và tháng nhuận |
| `doi_chieu_thuat_toan_doc_lap.rs` | thuật toán thứ hai (họ công thức Meeus 1988, dạng bộ "Lịch Việt Nam thế kỷ XX-XXI" dùng), so **từng ngày** | 73 412 ngày khớp, trừ 2 kỳ Sóc đã ghi nhận ở mục 5.4 |
| `moc_lich_cong_bo.rs` | mốc ngoài dự án: Tết 1960-2030, thứ trong tuần của Tết, ba năm ở bảng trên | khớp toàn bộ |
| `do_ben_voi_sai_so.rs` | chính sai số của thuật toán | xem mục 5.3 |

Bảng TSV sinh bằng **thuật toán thứ hai**, không phải bằng lõi, nên test là so hai nguồn khác
nhau. Chi tiết: `crates/tsulich-core/tests/doi-chieu/README.md`.

### 5.3. Rủi ro đã đo, không phải rủi ro ước lượng

Sai số công bố của công thức mặt trời chương 25 là **0,01 độ**, tương đương 14,6 phút thời gian;
sai số mô hình ΔT trong dải này khoảng vài giây tới vài chục giây. Bơm đúng các mức sai số đó vào
thuật toán rồi xem kết luận có đổi:

| Mức sai số bơm vào | Ngày Tết đổi | Tháng nhuận đổi |
| --- | --- | --- |
| ±0,005 độ + ±60 giây | không năm nào | không năm nào |
| ±0,01 độ + ±60 giây (biên Meeus) | không năm nào | **1917** (lật ở 0,008 độ), **1922** (lật ở 0,009 độ) |
| ±0,05 độ + ±300 giây (gấp 5 lần biên) | 1954, 1985 | 1917, 1922, 1938, 1954, 1984, 1985, 1987, 2099 |

Kết quả của lõi cho 1917 (nhuận tháng 2) và 1922 (nhuận tháng 5) trùng với ghi nhận của lịch cùng
thời, nên hai năm mong manh này là rủi ro **đã biết và đã kiểm**. Mọi danh sách ở bảng trên được
chốt thành `assert_eq!` trong test: thay đổi nào làm danh sách dài ra sẽ đỏ cổng kiểm.

Khoảng cách hẹp nhất đo được giữa mốc thiên văn và ranh giới ngày trên toàn dải: kỳ Sóc **10 giây**
(tháng 10 âm năm 2077), Trung khí **10 phút** (năm âm 2033), Đông chí **1,8 phút** (năm 1980). Ba
con số này cũng được chốt thành test.

### 5.4. Hai ngày biên không quyết được bằng thuật toán

Hai kỳ Sóc rơi sát nửa đêm tới mức hai họ công thức cho hai ngày khác nhau:

| Tháng âm | Lõi | Thuật toán 1988 | Khoảng cách tới nửa đêm |
| --- | --- | --- | --- |
| tháng 11 năm 2072 | mùng 1 là 09/12/2072 | 10/12/2072 | khoảng 1 phút |
| tháng 10 năm 2077 | mùng 1 là 15/11/2077 | 16/11/2077 | 10 giây |

Nguyên nhân là ΔT: lõi dùng mô hình ΔT hiện hành (khoảng 150 giây ở năm 2072), họ công thức 1988
dùng số hiệu chỉnh nhỏ hơn nhiều. Ở khoảng cách vài chục giây thì **không công thức nào quyết
được**, vì ΔT của cuối thế kỷ 21 phụ thuộc tốc độ tự quay của Trái Đất - đại lượng chỉ đo được chứ
không dự báo trước tới từng giây. Hai tháng này không chạm ngày Tết hay tháng nhuận của bất kỳ năm
nào trong dải.

### 5.5. Việc còn mở

- **Chưa đối chiếu trọn dải với bản lịch in.** Máy làm việc không có bản số hoá nào của bộ "Lịch
  Việt Nam thế kỷ XX-XXI", và sản phẩm không được gọi mạng để lấy dữ liệu (ADR-0008). Phần đã đối
  chiếu tay là 1960-2030. Trước khi phát hành, `MUST` rà hai nhóm năm ở mục 5.3 và 5.4 với một bản
  lịch in: 1917, 1922, 1938, 1954, 1984, 1985, 1987, 2072, 2077, 2099.
- **Nâng độ chính xác kinh độ mặt trời** (chuỗi VSOP87 rút gọn thay cho chương 25) sẽ đưa sai số
  từ 0,01 độ xuống dưới 0,001 độ và xoá hẳn hai năm mong manh 1917, 1922. Chỉ làm khi có nhu cầu
  thật, và điều kiện nghiệm thu là bảng ở mục 5.2 và 5.3 không đổi một dòng.

### 5.6. Can chi, tiết khí, ngày lễ, giờ hoàng đạo

Bốn phần này **không** phải phép tính thiên văn mới, mà là quy ước đếm và bảng tra. Mỗi phần có một
mốc lấy từ ngoài để ghim:

| Phần | Cách tính | Mốc đối chiếu lấy từ ngoài |
| --- | --- | --- |
| Can chi năm | chu kỳ 60 theo năm âm | 1984 Giáp Tý, 2024 Giáp Thìn, 2026 Bính Ngọ, 1945 Ất Dậu |
| Can chi tháng | can theo năm và tháng âm, chi cố định (tháng 11 âm luôn là tháng Tý) | tháng 11 âm năm 1999 là Bính Tý |
| Can chi ngày | đếm liên tục theo JDN, không qua lịch âm | ngày 01/01/2000 là Mậu Ngọ |
| Can chi giờ | chi theo canh giờ, can đếm từ can của ngày | ngày Giáp mở đầu bằng giờ Giáp Tý |
| 24 tiết khí | kinh độ mặt trời qua bội số 15 độ | Lập xuân 04/02/2026, Xuân phân 20/03/2026, Hạ chí 21/06/2026, Thu phân 23/09/2026, Đông chí 22/12/2026 |
| Giờ hoàng đạo | bảng tra 6 dòng theo chi của ngày | sáu dòng đều đối chiếu với bảng của lịch in |

Giờ hoàng đạo là **dữ liệu tra cứu dân gian**, không phải kết quả thiên văn: lõi chép đúng bảng mà
lịch in dùng và `MUST NOT` suy diễn thêm.

Ngày lễ: dữ liệu nằm trong hai bảng hằng (lễ dương và lễ âm), tách hẳn khỏi phần tính toán. Lõi chỉ
biết **ngày nào là ngày gì**; **số ngày nghỉ** của một dịp do Chính phủ ấn định hằng năm (Tết Âm
lịch nghỉ 5 ngày nhưng chọn ngày nào là quyết định từng năm, Quốc khánh nghỉ 2 ngày và ngày thứ hai
kề 02/09 cũng vậy), nên lõi `MUST NOT` tự suy ra lịch nghỉ - phần đó thuộc lớp giao diện, lấy từ
cấu hình cập nhật được.

### 5.7. Biên API cho app và website (`crates/tsulich-core/src/api.rs`)

Một tầng mỏng, ba ràng buộc `MUST`:

1. **Tên không trùng từ khoá Dart** (`LANGUAGE_SELECTION.md` mục 5.4 điểm 3). Test
   `tests/api_ten_an_toan_voi_dart.rs` **quét chính mã nguồn** của biên API, đổi mỗi tên sang dạng
   `lowerCamelCase` của Dart rồi so với 66 từ khoá Dart 3. Thêm hàm hay trường mới là test tự thấy,
   không ai phải nhớ cập nhật danh sách.
2. **Chặn panic** (`TESTING_QUALITY.md` mục 5, phiếu KN-0021). Mọi hàm đi qua một lớp
   `catch_unwind`; lỗi nội bộ thành `CalendarError::InternalPanic` chứ không làm sập app. Lớp chặn
   chỉ chạy khi bản dựng dùng `panic = "unwind"`, nên `lib.rs` có `compile_error!` chặn bản dựng
   `panic = "abort"` (trừ đích WebAssembly, chỉ có `abort`). `cargo test` **không** phát hiện được
   bẫy này vì Cargo bỏ qua thiết lập `panic` khi dựng test, nên CI `MUST` chạy
   `cargo run --release --example panic_qua_bien_api`.
3. **Kiểu dữ liệu phẳng**: chỉ số nguyên, số thực, `bool`, `String` và `Vec` của chúng. Không
   generic, không lifetime, không trait object.

Múi giờ **không** ẩn trong tầng này: tên hàm nói rõ quy tắc đang dùng (`day_info_vietnam`). Màn lịch
tháng `SHOULD` gọi `month_info_vietnam` một lần thay vì gọi `day_info_vietnam` cho từng ô ngày.

## 6. Phân loại dữ liệu (`SECURITY_BASELINE.md` mục 2)

| Dữ liệu | Mức | Ghi chú |
| --- | --- | --- |
| Dữ liệu lịch, tiết khí, can chi, ngày lễ | **D0** | Kết quả tính toán, công khai, không có gì riêng tư |
| Cài đặt người dùng (hiển thị, cỡ chữ) | **D1** | Chỉ trong thiết bị |
| Ghi chú và sự kiện người dùng tự tạo (từ P11) | **D2** | Người dùng tự tạo; app **không thu thập, không truyền đi**. Mã hoá khi lưu bằng kho khoá của hệ điều hành - xem mục 11.8 |
| Danh sách mốc nhắc đã tính sẵn (từ P11) | **D2** | Mỗi mốc mang tiêu đề và nội dung của ghi chú, nên nó **thừa kế mức của ghi chú** chứ không phải D1 như trước P11. Cùng lớp mã hoá, cùng tệp khuôn |

- **Không có D3.** Không mật khẩu, không token phiên, không khoá API trong sản phẩm - vì sản phẩm
  không có tài khoản (ADR-0008).
- Không thu thập trường dữ liệu cá nhân nào ⇒ không phát sinh nghĩa vụ đăng ký xử lý dữ liệu cá
  nhân theo Luật 91/2025/QH15 và NĐ 356/2025/ND-CP. Đối chiếu lại khi thêm tính năng chạm dữ liệu.
- Ghi chú D2 `MUST` dùng `EncryptedSharedPreferences`/Keystore trên Android
  (`LANGUAGE_SELECTION.md` mục 4), không để ở bộ nhớ ngoài không mã hoá.
- **Bẫy đã trả giá ở P11**: mã hoá đúng một kho là chưa đủ. Dữ liệu D2 chảy sang
  đâu thì chỗ đó cũng lên D2. Danh sách mốc nhắc là ví dụ: trước P11 nó là D1 và
  nằm ở `SharedPreferences` thường, hoàn toàn hợp lệ; thêm một nguồn mốc mang
  chữ người dùng là nó thành D2 ngay, mà không dòng mã nào ở kho đó đổi. Phase
  sau thêm nguồn dữ liệu nào `MUST` rà lại **đường đi** của nó, không chỉ chỗ
  lưu đầu tiên.

## 7. Mạng: không có, trừ hai việc đã khai (ADR-0008)

Sản phẩm chỉ dùng mạng cho E1-E5 của ADR-0008: **kiểm phiên bản** và **tải gói đã ký**. Không tài
khoản, không telemetry, không báo lỗi qua mạng, không phông chữ hay script từ CDN bên thứ ba.

Khai báo ở `network-egress.json` theo mẫu `templates/network-egress.json`; cổng
`scripts/check-network-egress.sh` chặn mọi đích đến không khai.

**Một mục `scan_exclude`**: `apps/mobile/rust_builder/cargokit/**`. Lý do: cargokit là **công cụ
dựng** (nó biên dịch lõi Rust trong lúc Gradle dựng APK), và mã của nó có lời gọi tới
`sh.rustup.rs` để tự cài Rust khi máy dựng chưa có. Hai địa chỉ đó là đường mạng của **máy dựng**,
không phải của sản phẩm: không một byte nào của `build_tool/` đi vào APK.

Từ P9 APK có quyền `INTERNET`. Mọi lời gọi mạng nằm trong hai tệp Kotlin: `TaiVe.kt` đọc bản kê, `TaiGoi.kt` tải gói cập nhật (chỉ bản tải trực
tiếp). Chi tiết ở mục 12 và 13.

**Chặn sao lưu của hệ điều hành** (ADR-0008 mục 2.2): manifest đặt `allowBackup="false"` và
`fullBackupContent="false"`; Android 12 trở lên đọc
`android/app/src/main/res/xml/data_extraction_rules.xml`, loại trừ cả `cloud-backup` và
`device-transfer` trên mọi domain.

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

## 10. Website sản phẩm `lich.tsumind.com`

Khai theo `PRODUCT_POLICY.md` mục 5.1 điểm 3: mỗi website sản phẩm `MUST` ghi rõ bố cục của mình để
phiên điều phối đối chiếu toàn hệ, và `MUST NOT` trùng bố cục với sản phẩm khác.

| Mục | Giá trị |
| --- | --- |
| Kiểu hero | **Bản chạy thử tương tác**: lịch tháng thật nằm ngay đầu trang, cạnh thẻ chi tiết ngày hôm nay. Không ảnh chụp trong hero, không video nền (chủ dự án chốt mẫu C ngày 12/12/2026) |
| Hoạ tiết chữ ký | **Vòng đồng tâm** (`vong-dong-tam`) vẽ bằng CSS ở góc hero, nhắc chu kỳ tuần trăng |
| Bố cục chữ ký | **Trình diễn** (`trinh-dien`) - sản phẩm tự là hình minh hoạ |
| Thứ tự khối | hero (lịch + chi tiết ngày) → năm âm lịch hiện tại (Tết, tháng nhuận, số ngày, tiết khí) → làm được gì (4 khối xếp so le chữ - ảnh chụp app) → nền tảng (3 ảnh app, sáng và tối) → quyền riêng tư → câu hỏi thường gặp |
| Điểm nhấn | Lịch dùng được **ngay, không cần bấm gì**, kể cả khi tắt JavaScript |
| Trang | `/`, `/doi-ngay`, `/am-lich`, `/tai-ve`, `/nhat-ky`, `/privacy`, `/terms`, `404`, `sitemap.xml` |

Cặp `trinh-dien` + `vong-dong-tam` chưa sản phẩm nào trong hệ dùng (đã đối chiếu 15 tệp
`.standards/tokens/products/`: `compass` dùng `do-luong` + `vong-dong-tam`, `cwico` và `lotus` và
`trafficmonitor` dùng `trinh-dien` với hoạ tiết khác).

### 10.1. Lõi đi vào website qua WebAssembly

```
crates/tsulich-core  (thuật toán, không phụ thuộc gì)
        │
crates/tsulich-wasm  (cầu nối, phụ thuộc duy nhất: wasm-bindgen)
        │  scripts/build-wasm.sh
apps/web/src/wasm/   (lớp keo JS + tệp .wasm, KHÔNG commit - là bản dựng)
```

- Cầu nối trả **JSON dạng chuỗi** chứ không dựng đối tượng từng trường: mã sinh ra nhỏ hơn nhiều, và
  phía TypeScript đã có kiểu riêng kiểm tại biên (`apps/web/src/lib/lich.ts`).
- Tháng hiện tại được **dựng sẵn thành HTML tĩnh** lúc build, bằng **đúng hàm** mà trình duyệt gọi
  (`cargo run -p tsulich-wasm --example sinh_du_lieu_web`). Nhờ vậy khung hình đầu không cần một dòng
  JavaScript nào, và HTML dựng sẵn không thể lệch với phần chạy trong trình duyệt.
- Lõi WebAssembly **nạp theo nhu cầu**: chỉ khi người dùng chuyển tháng, đổi ngày, hoặc khi đồng hồ
  máy cho thấy tháng dựng sẵn đã cũ. Cổng `apps/web/scripts/kiem-ngan-sach.mjs` chặn mọi
  `modulepreload` trỏ tới tệp wasm.
- Website vì thế `MUST` được dựng lại theo lịch (CI hằng tháng) để tháng dựng sẵn không bị cũ.

### 10.2. Ngân sách đo được (bản dựng 12/12/2026)

| Chỉ số | Ngân sách | Đo được |
| --- | --- | --- |
| JavaScript ban đầu, trang chủ | ≤ 170 KB gzip | **2,0 KB** |
| Tổng mọi tệp JS của bản dựng | ≤ 170 KB gzip | **5,7 KB** |
| Lõi WebAssembly (nạp theo nhu cầu) | không vào ngân sách JS | 28,5 KB gzip |
| CSS | - | 5,6 KB gzip |
| HTML trang chủ | - | 5,3 KB gzip |

LCP và CLS chưa đo bằng Lighthouse trên máy thật (chưa có bản triển khai). Với một trang tĩnh
14 KB gzip, không ảnh hero, mọi ảnh và khung đều khai `width`/`height`, hai chỉ số đó đạt ngưỡng là
điều chờ đợi được - nhưng `MUST` đo thật ở Phase P9 trước khi phát hành.

### 10.3. Bảo mật và quyền riêng tư của trang

- CSP không `unsafe-inline` cho script **và** cho style: mọi mã JavaScript nằm trong tệp riêng, mọi
  CSS nằm trong một tệp riêng (`inlineStylesheets: 'never'`). `wasm-unsafe-eval` là mức tối thiểu để
  WebAssembly chạy được, nó không mở lại `eval()` của JavaScript.
- Khai báo đầy đủ ở `apps/web/public/_headers`: HSTS, `nosniff`, `frame-ancestors 'none'`,
  `form-action 'none'`, `Permissions-Policy` tắt hết cảm biến.
- Không biểu mẫu gửi dữ liệu, không cookie, không script hay phông chữ của bên thứ ba
  (`default-src 'none'` là mặc định, `connect-src 'self'`).
- Phông chữ: **tự lưu trữ** ở `apps/web/public/fonts/` (Be Vietnam Pro, nét 400/500/600/700, subset
  `latin` + `vietnamese`), khai ở `src/styles/fonts.css`. `MUST NOT` nạp từ Google Fonts hay CDN nào
  (ADR-0008) - `style-src` của production chặn host ngoài nên bản `@import` sẽ im lặng không nạp gì.
  Ba tệp của khung hình đầu được `preload`; `@font-face` dự phòng có `size-adjust` và ba override đo
  thật nên chữ không đổi bề rộng lúc phông thật tới. Chi tiết và mâu thuẫn `Inter` với
  `Be Vietnam Pro` của bộ quy ước: mục 10.7.
- Ảnh: `img-src 'self' data:` - mọi ảnh trên trang là tệp của chính trang, không ảnh nhúng từ đâu.

### 10.4. Lớp bản sắc màu: một nguồn ở bộ quy ước

Nguồn duy nhất là `.standards/tokens/products/tsulich.json` (phiếu `HD-0240`, từ 13.114.0). Chủ dự án
chọn **đỏ thắm** ngày 19/12/2026: nút chính Sáng `#BF3160`, Tối `#FF7C9D`. Mẫu M1 đỏ Tết `#B3261E`
chọn ngày 12/12 bị thay vì cách màu nút Xoá của hệ chỉ 1-5° sắc độ, trong khi cổng đòi từ 15°.

| Nơi dùng | Lấy màu bằng cách nào | Cổng chặn trôi |
| --- | --- | --- |
| Website | `build/tokens/products.css` chép từ `.standards/` lúc dựng; `global.css` không ghi đè | dựng lại là đúng |
| App | `scripts/build-flutter-tokens.py` đè `products/tsulich.json` lên `design-tokens.json` | `--kiem` trong CI và `design_tokens_test.dart` |
| Widget | `widget_nhan` khai tay ở `values/` và `values-night/colors.xml` | `design_tokens_test.dart` |
| `theme-color` trong `Base.astro` | khai tay, bằng `primary` bản Sáng | không có |

Trước 22/12/2026 script Flutter **chỉ đọc lớp nền**, nên app mang màu xanh chung của hệ dù website đã có
bản sắc riêng.

**Dấu hiệu giữ đỏ Tết `#B3261E`** (chủ dự án chốt 22/12/2026): logo, favicon, icon app, `og-image.png` và
ảnh cửa hàng có chủ đích khác màu nút. `MUST NOT` "sửa cho khớp" theo `products/tsulich.json`.

### 10.5. Ảnh chụp app: một bản gốc, một script, dùng lại cho cửa hàng

`PRODUCT_POLICY.md` mục 5 đòi ảnh thật của app đang chạy, mỗi tính năng một ảnh, ảnh Sáng/Tối theo
giao diện đang chọn, định dạng nén hiện đại kèm PNG dự phòng, có `width`/`height`, `loading="lazy"`
cho ảnh ngoài khung hình đầu.

```
giả lập Android (tsulich_a36_x86_64, chế độ trình diễn: đồng hồ 10:00, pin đầy, không thông báo)
        │  adb exec-out screencap, cắt bỏ thanh trạng thái và thanh điều hướng
assets/store/android/*.png        1080x2144, bản gốc, dùng lại cho hồ sơ Google Play
        │  scripts/build-web-images.py  (LANCZOS về 540, WebP q82 + PNG 256 màu)
apps/web/public/anh/*.webp|png    540x1072, ảnh website
        │  src/components/AppShot.astro  (<picture> + khung điện thoại vẽ bằng CSS)
trang chủ
```

- Ảnh **sáng và tối** cùng tên, khác tiền tố (`sang-`, `toi-`). `AppShot.astro` chọn bằng
  `media="(prefers-color-scheme: dark)"` - đúng truy vấn mà `public/giao-dien.js` dùng để đặt
  `data-theme`, nên ảnh và giao diện không thể lệch nhau.
- Máy dựng **không có bộ mã hoá AVIF** (không `avifenc`, Pillow không có plugin), nên bộ đôi là
  **WebP + PNG** chứ không phải AVIF + PNG. Tổng 10 ảnh: 239 KB WebP, 454 KB PNG dự phòng; ảnh nằm
  ngoài khung hình đầu và nạp chậm nên không vào ngân sách JavaScript.
- Khung điện thoại **vẽ bằng CSS** (`.phone`), không dùng ảnh khung máy của hãng nào.
- `check-logo-nen.py` chạy với `--bo-qua 'apps/web/public/anh/*'`: thư mục đó là ảnh chụp màn hình,
  không phải logo; ảnh chụp đương nhiên có nền đặc nên cổng sẽ báo nhầm cả 20 tệp.

### 10.6. Dấu hiệu nhận diện, bộ tài sản bắt buộc và icon app

Chủ dự án chọn dấu hiệu **"ô lịch khuyết trăng"** (mẫu D2) ngày 12/12/2026: tờ lịch hai gáy, bên
trong là vầng trăng khuyết - dương lịch và âm lịch trong một hình.

`BRAND_ASSETS.md` mục 7 đòi **một bản gốc, một script, mọi bản sinh ra từ đó**. Máy này không có
trình dựng SVG (không `cairosvg`, không `rsvg-convert`), nên bản gốc **không phải tệp SVG** mà là
**hình học khai trong `scripts/sinh-tai-san-nhan-dien.py`** (hằng `HINH_HOC`); script sinh ra cả tệp
SVG lẫn mọi tệp PNG từ đúng bộ số đó, nên hai bên không thể trôi khỏi nhau.

| Sinh ra | Cỡ |
| --- | --- |
| `assets/brand/dau-hieu-tsulich.svg` | vector, bản gốc của sản phẩm |
| `assets/brand/dau-hieu-tsulich-1024.png` | 1024, nguồn raster để sinh icon |
| `apps/web/public/favicon.svg` | vector |
| `apps/web/public/favicon.ico` | **nhiều lớp** 16/24/32/48/64/128/256 |
| `apps/web/public/favicon-96x96.png` | 96 |
| `apps/web/public/apple-touch-icon.png` | 180, nền đặc |
| `apps/web/public/og-image.png` | 1200x630, nạp dấu hiệu từ chính script trên |

Cổng `scripts/check-brand-assets.py` (chỉ thư viện chuẩn, chạy trong CI) đọc thẳng phần đầu tệp:
`.ico` phải đủ bảy lớp, PNG phải đúng cỡ, SVG không được có `<text>`. Bản kiểm mẫu trong bộ quy ước
chỉ dò tên tệp nên vẫn xanh với một ảnh 256 đổi đuôi - đúng thứ mục 6 cấm.

Bộ icon app Android cũng sinh từ chính bản gốc đó (20 tệp PNG + 2 tệp XML + 1 tệp màu):

| Lớp | Tệp | Ghi chú |
| --- | --- | --- |
| Legacy (API < 26) | `mipmap-*/ic_launcher.png` 48-192 | ô vuông bo góc nền trắng, launcher vẽ nguyên tệp |
| Launcher tròn (API 25) | `mipmap-*/ic_launcher_round.png` | ô tròn nền trắng |
| Adaptive lớp trước | `mipmap-*/ic_launcher_foreground.png` 108-432 | nền trong suốt, thu vừa vùng an toàn |
| Adaptive lớp đơn sắc | `mipmap-*/ic_launcher_monochrome.png` | icon theo chủ đề của Android 13+ |
| Khai adaptive | `mipmap-anydpi-v26/ic_launcher*.xml` | `background` + `foreground` + `monochrome` |
| Màu nền | `values/ic_launcher_background.xml` | `#FFFFFF` |

**Vùng an toàn đo bằng máy, không đoán** (`BRAND_ASSETS.md` mục 15.2 điểm 3): script vẽ dấu hiệu một
lần ở cỡ 256, quét từng điểm ảnh có `alpha >= 32` để tìm điểm xa tâm nhất, rồi thu hình sao cho bán
kính nội dung đúng bằng 33/108 cạnh - vòng tròn mà mặt nạ của mọi launcher đều chừa lại. Ngưỡng 32
trùng ngưỡng mà cổng `check-logo-nen.py` dùng, nên hai bên không thể hiểu khác nhau về "có nội dung".

### 10.7. Phông thân bài: Be Vietnam Pro

Từ 13.114.0 token chung `--font-family` là `Be Vietnam Pro` (chủ dự án chốt 19/12/2026, trả lời phiếu
`XD-TZ9FD`), nên `global.css` không còn ghi đè. `fonts.css` vẫn giữ `@font-face` tự lưu trữ vì token chỉ
đặt tên họ phông. Đây là phông **thiết kế gốc cho tiếng Việt**: tổ hợp hai dấu (Ầ Ặ Ữ Ể) đúng vị trí.

Giấy phép của bản TsuLich: `apps/web/public/fonts/OFL-BeVietnamPro.txt` - nguyên văn OFL 1.1 kèm
chuỗi băm SHA-256 từng tệp và một ghi chú trung thực rằng dòng bản quyền của thượng nguồn chưa trích
được trên máy không mạng.

### 10.8. Trang tải về `/tai-ve`

- `apps/web/scripts/lay-ban-phat-hanh.mjs` hỏi GitHub bản chính thức mới nhất lúc **triển khai**
  (`LAY_BAN_PHAT_HANH=1`), đối chiếu mã băm trong `SHA256SUMS.txt` với mã GitHub tự tính, rồi ghi số liệu cho trang.
  Lệch hay thiếu thì lượt triển khai dừng, trang cũ còn nguyên. Dựng ở máy và ở CI không gọi mạng: trang hiện trạng
  thái chưa có bản.
- Nút dẫn `/tai/<thẻ>/<tệp>` trên miền này; `public/_redirects` (sinh ra, không commit) chuyển đúng từng tệp
  của mọi bản chính thức tới nơi lưu.
- Phát hành xong thì chạy tay `trien-khai-web.yml`, không thì chờ lượt dựng hằng đêm.
- Ngay sau khi triển khai, `/tai/...` có thể lúc 302 lúc 404 trong một, hai phút vì bản mới chưa tới hết các máy biên
  của Cloudflare (đo 23/12/2026). Gọi lại vài lượt trước khi kết luận là hỏng.

### 10.9. Việc còn mở của website

1. **Video giới thiệu 30-90 giây** (`PRODUCT_POLICY.md` mục 5). Chưa làm được: máy không có `ffmpeg`
   nên không xuất được bản WebM cạnh MP4, và video `MUST` tự lưu trữ trên R2 hoặc GitHub Release -
   cả hai đều cần repo GitHub đã có (phiếu `BG-TM4VX`). Để P9 cùng bước triển khai.
2. **Đo LCP và CLS thật** bằng Lighthouse sau khi triển khai (P9). Workflow triển khai đã có; chỉ
   còn chờ secret.
3. **CI dựng lại website hằng tháng** để tháng dựng sẵn không cũ - thêm `schedule` vào workflow
   triển khai khi làm P9. Chưa thêm bây giờ vì chưa có bước triển khai, dựng lại mà không triển khai
   thì không tới được người dùng.
4. **Phông tự lưu trữ** (P7): trang đang dùng bộ phông hệ thống của lớp nền; `MUST NOT` nạp từ
   Google Fonts hay CDN nào (ADR-0008).


## 11. App Android `apps/mobile`

### 11.1. Lõi đi vào app qua `flutter_rust_bridge`

```
crates/tsulich-core        (thuật toán, không phụ thuộc gì, forbid unsafe)
        │  api::json  (hợp đồng JSON, một bản sự thật)
        ├──────────────────────────────┐
crates/tsulich-ffi                crates/tsulich-wasm
  flutter_rust_bridge 2.13.0        wasm-bindgen 0.2.130
        │  cargokit (rust_builder)         │
apps/mobile  (Flutter)              apps/web  (Astro)
```

Ba phiên bản `flutter_rust_bridge` **phải bằng nhau**: crate trong `Cargo.lock`, gói Dart trong
`apps/mobile/pubspec.yaml`, và công cụ `flutter_rust_bridge_codegen`. Lệch nhau là lỗi **lúc chạy**,
không phải lúc biên dịch, nên `scripts/build-ffi-bridge.sh` kiểm cả ba trước khi sinh và thoát 4 nếu
lệch.

Hai nơi là mã sinh ra và `MUST NOT` sửa tay: `crates/tsulich-ffi/src/frb_generated.rs` và
`apps/mobile/lib/src/rust/`. Sinh lại bằng `./scripts/build-ffi-bridge.sh`.

### 11.2. Ngoại lệ `unsafe` duy nhất của dự án

`LANGUAGE_SELECTION.md` mục 5.2 điểm 3 cho phép `unsafe` **chỉ ở mô-đun FFI riêng**. Mã do
`flutter_rust_bridge_codegen` sinh ra buộc phải có `unsafe` để đi qua biên C ABI, nên:

- `tsulich-core` và `tsulich-wasm`: `unsafe_code = "forbid"` (lint của workspace).
- `tsulich-ffi`: hạ xuống `"deny"` ở `Cargo.toml`, và `#[allow(unsafe_code)]` chỉ đặt trên đúng
  mô-đun `frb_generated`.
- Cổng chặn nới ranh giới: `crates/tsulich-ffi/tests/khong_unsafe_trong_ma_nguoi_viet.rs` quét mọi
  tệp `.rs` của crate và trượt nếu thấy `unsafe` hay `allow(unsafe_code)` ngoài tệp sinh ra. Một
  test thứ hai trượt khi tệp sinh ra **không còn** `unsafe`, để ngoại lệ được gỡ khi không cần nữa.

Quy ước đòi mỗi khối `unsafe` có chú thích `// SAFETY:`. Mã sinh ra không có, và sửa tay thì mất ở
lần sinh kế tiếp. Phần an toàn được bảo đảm bằng hai thứ khác: biên API của lõi bọc `catch_unwind`
nên panic không vượt biên FFI, và `flutter_rust_bridge` sinh cả hai phía từ cùng một mô tả nên chữ
ký Rust và Dart không thể lệch.

### 11.3. Cấu trúc app

| Thư mục | Việc |
| --- | --- |
| `lib/models/` | Kiểu dữ liệu đọc từ JSON của lõi |
| `lib/services/` | `CalendarService` (interface) và `RustCalendarService` (cài đặt qua cầu nối) |
| `lib/features/day/` | Màn một ngày: chi tiết, tuần trong năm, đi tới ngày khác |
| `lib/features/calendar/` | Màn lịch tháng: lưới bảy cột, thẻ chi tiết ngày |
| `lib/features/year/` | Màn một năm: tóm tắt năm âm, 24 tiết khí |
| `lib/features/convert/` | Màn đổi ngày hai chiều |
| `lib/features/settings/` | Màn cài đặt |
| `lib/theme/` | `design_tokens.dart` (sinh ra) và `app_theme.dart` |
| `lib/l10n/` | `app_vi.arb`, một locale duy nhất |
| `lib/widgets/` | Khung ba trạng thái, modal ra ngoài app |
| `rust_builder/` | Plugin cargokit dựng lõi Rust lúc build APK. Không phải mã sản phẩm |

**Năm tab, dựng chậm.** `IndexedStack` giữ trạng thái của từng tab, nhưng nó dựng **mọi** con ngay
lần đầu - đưa cả năm màn vào thì cả năm cùng gọi lõi lúc mở app, trong khi ngân sách khởi động nguội
là 1,5 giây. `HomeShell` vì vậy chỉ dựng tab người dùng đã mở (`_visited`), và giữ nó từ đó về sau.
Cổng chặn: test `app_test.dart` đếm số lời gọi lõi và khẳng định chỉ màn mở đầu gọi.

**Màn lịch tháng gọi lõi một lần cho cả tháng** rồi tra bảng cho từng ô, không gọi `dayInfo` cho
từng ngày. Test cũng khẳng định điều này bằng bộ đếm.

Giao diện chỉ biết `CalendarService`, không biết lõi nằm ở thư viện động nào. Nhờ vậy test widget
chạy được với một bản cài đặt giả (`test/services/fake_calendar_service.dart`) mà không cần nạp thư
viện Rust - thứ không có trong môi trường test Flutter trên máy chủ.

### 11.4. Quyết định bắt buộc theo bộ quy ước

| Quy ước | Cách làm | Cổng chặn |
| --- | --- | --- |
| Tên FFI không trùng từ khoá Dart (`LANGUAGE_SELECTION.md` 5.4.3) | Tên hàm kết thúc bằng `_json`; tham số là `solar_year`, `lunar_leap`... | `crates/tsulich-ffi/tests/ten_an_toan_voi_dart.rs` quét **cả** mã Rust và mã Dart đã sinh |
| Quyền Android tối thiểu (5.4.4) | Bốn quyền, mỗi quyền có lý do ở mục 11.7 và 12.4 | `scripts/check-android-permissions.sh` đọc manifest **đã gộp**, so với danh sách cho phép |
| Giao diện theo hệ điều hành (`PRODUCT_POLICY.md` 1) | `themeMode: ThemeMode.system`, không có nút đổi giao diện | Test `app_test.dart` khẳng định không có mục "Giao diện" trong Cài đặt |
| Chỉ tiếng Việt (ADR-0021) | Một tệp `app_vi.arb`, `locale: Locale('vi')` cố định | Không có tệp ARB nào khác |
| Không tài khoản (ADR-0008) | Không có mục tài khoản trong Cài đặt | Test `app_test.dart` |
| Mọi lối ra ngoài app qua modal (`PRODUCT_POLICY.md` 3.9) | `showLeaveAppDialog` nêu rõ địa chỉ | Test `app_test.dart` |
| Vùng chạm ≥ 48 dp (`ACCESSIBILITY.md`) | `minimumSize: Size(0, 48)` cho nút | Test `design_tokens_test.dart` |
| Không viết hoa toàn bộ chữ tiếng Việt (`ACCESSIBILITY.md` mục 6) | Tiêu đề nhóm cài đặt dùng `letterSpacing` + đậm, không `toUpperCase()`; website bỏ `text-transform: uppercase` | Rà tay; dấu tiếng Việt viết hoa bị cắt ở một số phông |
| Token giao diện không tự đặt màu | Sinh từ `.standards/tokens/design-tokens.json` | `scripts/build-flutter-tokens.py --kiem` + `design_tokens_test.dart` |

### 11.5. Bẫy đã gỡ: tên gói Rust có gạch ngang làm lõi không vào APK

Lỗi đo được ngày 11/12/2026 và đã khắc phục cùng ngày. Giữ lại cả mục này vì nó là bẫy **im lặng**
và sẽ quay lại nếu ai đó "dọn dẹp" tên gói cho giống hai crate còn lại.

**Hiện tượng.** `flutter build apk --debug` thoát 0, không một lời cảnh báo. cargokit biên dịch lõi
xong, các `.so` nằm đủ ở `build/rust_lib_tsulich/build/<target>/debug/`, nhưng
`build/rust_lib_tsulich/jniLibs/debug/<abi>/` chỉ có thư mục rỗng và APK không có
`libtsulich_ffi.so` ở ABI nào. App cài được, mở được, rồi sập ở lần gọi lõi lịch đầu tiên với
`Invalid argument(s): Failed to load dynamic library`.

**Nguyên nhân gốc.** cargokit lấy `package.name` của crate FFI **nguyên văn** để dựng tên tệp thư
viện mà nó đi tìm sau khi biên dịch:

```
build_tool/lib/src/artifacts_provider.dart
  getArtifactNames(libraryName: environment.crateInfo.packageName, ...)
    -> ['lib' + libraryName + '.so']        // libtsulich-ffi.so
  ...
  .where((element) => File(element.path).existsSync())   // lọc sạch, còn danh sách rỗng
```

Cargo thì đổi `-` thành `_` khi đặt tên tệp, nên tệp thật là `libtsulich_ffi.so`. Hai tên không khớp
⇒ `.where(existsSync)` loại hết ⇒ `build_gradle.dart` vẫn `createSync` thư mục đích rồi chép **không
tệp nào**, và không hàm nào trong chuỗi đó coi "không có artifact" là lỗi.

Giả thuyết ban đầu của phiếu `BG-TX8MP` là cargokit không theo được AGP 8.9.1 + Gradle 9.5. **Sai.**
Chuỗi task Gradle hoạt động đúng: `cargokitCargoBuildTsulich_ffiDebug` chạy, `mergeDebugNativeLibs`
phụ thuộc nó đúng thứ tự, và `jniLibs.srcDir` được khai đúng. Chỉ có tên tệp là sai.

**Khắc phục.** Đổi `package.name` của crate FFI thành `tsulich_ffi` (gạch dưới). Đây là cấu hình mà
cargokit mong đợi - mọi mẫu của `flutter_rust_bridge` đều đặt tên gói kiểu `rust_lib_myapp`, không
gạch ngang.

Đã **loại** hai phương án khác:

| Phương án | Vì sao loại |
| --- | --- |
| Vá `artifacts_provider.dart` (thêm `replaceAll('-', '_')`) | `apps/mobile/rust_builder/cargokit/` là bản **chép** từ cargokit, mỗi tệp còn ghi rõ "copied from Cargokit". Nâng `flutter_rust_bridge` là chép lại cả thư mục ⇒ bản vá mất im lặng và lỗi quay lại |
| Thêm task Gradle riêng của repo để tự chép `.so` | Để nguyên bước chép hỏng của cargokit rồi dựng một đường song song cạnh nó: hai thứ cùng một việc, và mất phần cargokit lo giúp (chọn target, cài target, cache theo băm crate) |

Khai tên gói bằng gạch dưới trong khi thư mục vẫn là `crates/tsulich-ffi/` là **cố ý**: đổi tên thư
mục sẽ làm các phiếu bàn giao đã lưu ở `logs/handover/` ghi sai đường dẫn, mà phiếu là bản ghi lịch
sử. Lý do đầy đủ nằm ngay trong chú thích đầu `crates/tsulich-ffi/Cargo.toml`.

**Cổng chặn.** `scripts/check-ffi-lib-name.sh` đối chiếu bốn nơi khai tên thư viện và trượt nếu tên
gói có gạch ngang:

| Nơi khai | Giá trị |
| --- | --- |
| `crates/tsulich-ffi/Cargo.toml` `package.name` | `tsulich_ffi` |
| `apps/mobile/rust_builder/android/build.gradle` `libname` | `tsulich_ffi` |
| `scripts/check-apk-has-core.sh` `TEN_THU_VIEN` | `libtsulich_ffi.so` |
| `apps/mobile/lib/src/rust/frb_generated.dart` `stem` | `tsulich_ffi` |

Cổng này chạy trong một giây, còn `scripts/check-apk-has-core.sh` chỉ trả lời sau một lượt dựng APK
(khoảng 25 phút) - nên cả hai đều cần, và cổng APK vẫn là cổng cuối vì nó đọc chính tệp sẽ phát hành.

Lưu ý `libname` ở `build.gradle` **không** quyết định tên tệp: cargokit chỉ dùng nó để đặt tên task
Gradle (`plugin.gradle` dòng 156). Nó không phải chỗ sửa được lỗi này.

### 11.5b. ABI nào phải có lõi: mốc là `libflutter.so`

Danh sách thư mục trong `lib/` của APK **không** phải danh sách ABI mà app chạy được. Nó là hợp của
hai thứ: các ABI bản dựng nhằm tới, và các ABI mà AAR của gói Flutter bên thứ ba ship sẵn
(`libdartjni.so` của `jni`, `libdatastore_shared_counter.so` của `shared_preferences` đều có đủ bốn
ABI dù bản dựng xin ABI nào). Hai tập này lệch nhau theo cả hai chiều, đo được ngay trong một ngày:

| Lượt dựng 11/12/2026 | `lib/` trong APK | Có `libflutter.so` | cargokit dựng |
| --- | --- | --- | --- |
| Lượt đầu (16:00) | arm64-v8a, armeabi-v7a, x86_64 | **chỉ** arm64-v8a | arm64, x86, x64 |
| Sau khi sửa (20:27) | arm64-v8a, armeabi-v7a, x86_64 | cả ba | arm64, **armv7**, x86, x64 |

Ở lượt đầu, `lib/armeabi-v7a/` chỉ chứa thư viện của gói bên thứ ba; không có engine Flutter nên
máy armeabi-v7a **không chạy được** app đó, và cargokit cũng không dựng target ấy. Ở lượt sau,
cargokit dựng cả x86 nhưng Gradle không đóng `lib/x86/` vào APK - tức `jniLibs/` cũng không phải
danh sách ABI của APK.

Vì vậy `scripts/check-apk-has-core.sh` lấy `libflutter.so` làm mốc: ABI nào có engine thì app chạy
được ở ABI đó và `MUST` có lõi lịch. Không ABI nào có engine thì cổng đỏ.

**ABI có thư mục mà không có engine cũng là lỗi** (sửa 23/12/2026). Trước đó cổng chỉ in LƯU Ý. Nhưng
Android chọn ABI theo thư mục trong `lib/`, nên APK "arm64" còn `lib/armeabi-v7a/` vẫn **cài được**
trên máy 32-bit rồi sập khi mở. Đo cùng ngày: APK dựng bằng `--target-platform android-arm64` mang
lõi Rust của cả ba ABI, vì Flutter luôn đặt `abiFilters` đủ ba. `app/build.gradle.kts` nay đặt lại bộ
lọc theo đúng `--target-platform`, và cổng đỏ khi còn ABI mồ côi.

### 11.6. Widget màn hình chính

Widget chạy trong tiến trình của **launcher**, không phải của app, nên nó
`MUST NOT` và không thể gọi lõi Rust: lõi đi qua cầu nối của Flutter, mà Flutter
engine chỉ sống khi app mở.

```
app mở  →  lõi Rust tính 60 ngày  →  MethodChannel  →  SharedPreferences riêng
                                                            │
                                      AppWidgetProvider đọc và vẽ ô widget
```

- Dữ liệu là JSON `{"YYYY-MM-DD": {ngayDuong, thu, amLich, canChi, ngayLe}}`.
- Hết quãng 60 ngày, widget hiện lời nhắc **mở app** chứ `MUST NOT` tự suy ra
  ngày âm. Sai một ngày là người dùng mất Tết.
- `updatePeriodMillis="0"`: không hẹn giờ định kỳ. Widget chỉ cần vẽ lại khi
  sang ngày mới, mà `ACTION_DATE_CHANGED` của hệ đã báo sẵn - hẹn giờ là đánh
  thức máy vô ích.
- Màu widget khai tay ở `res/values/colors.xml` và bản `-night`: `RemoteViews`
  không đọc được token Dart. Đây là **bản sao có chủ đích**, đã ghi ở `AGENTS.md`
  mục B.4.
- **Chữ mẫu trong `layout/widget_lich.xml`**: bộ chọn widget của launcher dựng
  thẳng tệp layout (`previewLayout`), không chạy một dòng mã nào. Không có
  `android:text` thì người dùng thấy một ô trắng trơn và không đoán được widget
  hiện cái gì - đo được trên giả lập 13/12/2026. Lúc chạy thật `WidgetLich.kt`
  đặt lại **mọi** ô, kể cả nhánh "chưa có dữ liệu", nên chữ mẫu không bao giờ ra
  tới màn hình chính.
- `android:label` của receiver quyết định tên trong bộ chọn widget. Thiếu nó thì
  launcher lấy tên app, nên người dùng thấy "TsuLich" thay vì "Lịch hôm nay".

### 11.7. Nhắc việc tại chỗ

Từ **P11** có **hai nguồn mốc**, gộp lại rồi đẩy sang hệ điều hành bằng đúng
một đường.

| Nhắc gì | Nguồn | Mức |
| --- | --- | --- |
| Ngày mùng 1 âm lịch | `lunarDay == 1` của lõi | D1 |
| Ngày rằm | `lunarDay == 15` của lõi | D1 |
| Ngày lễ Việt Nam | danh sách `holidays` của lõi | D1 |
| Lời nhắc người dùng tự đặt (giỗ, sinh nhật, hẹn) | sổ tay ghi chú, mục 11.9 | **D2** |

**Hệ quả của nguồn thứ hai, và đây là phần dễ bỏ sót nhất của cả P11**: từ lúc
một mốc mang chữ người dùng gõ, **cả danh sách mốc** lên D2. Trước P11 danh
sách nằm ở `SharedPreferences` thường và đúng là đủ; sau P11 nó `MUST` nằm
trong `KhoAnToan.TEP_MOC_NHAC`. Kho cũ được dọn sạch đúng một lần khi app nâng
cấp (`NhacViec.donKhoCu`), nếu không thì mốc của bản cũ nằm lại đó không khoá,
mãi mãi.

Thông báo của mốc D2 đặt `VISIBILITY_PRIVATE`, nên màn hình khoá chỉ hiện tên
app chứ không phơi "Giỗ ông nội". Mốc D1 giữ `VISIBILITY_PUBLIC`: "Rằm tháng
11" trên màn hình khoá là đúng và có ích.

**Một báo thức mỗi lần, không phải một báo thức mỗi mốc.** App tính sẵn danh
sách mốc của 120 ngày rồi ghi vào kho riêng; Kotlin đặt báo thức cho mốc gần
nhất, khi nó nổ thì hiện thông báo rồi đặt tiếp mốc sau. Danh sách dài bao nhiêu
cũng được mà không chạm giới hạn số báo thức của hệ.

**Hai hàm tra khác nhau, dùng nhầm là hiện sai lời nhắc.** `mocKeTiep` (mốc đầu
tiên có `khi > now`) dùng để **đặt** báo thức. `mocDenHan` (mốc muộn nhất có
`khi <= now` và chưa quá 12 giờ) dùng để **hiện** thông báo. Lúc báo thức nổ,
`now` đã bằng hoặc muộn hơn `khi` của chính mốc đó, nên `mocKeTiep` bỏ qua nó và
trả mốc sau - người dùng sẽ đọc "rằm tháng 12" vào đúng hôm trước rằm tháng 11.
Ngưỡng 12 giờ để máy tắt nguồn vài ngày rồi bật lại không nhắc lại một loạt mốc
đã vô nghĩa.

**Hai quyền, và một quyền cố ý không xin:**

| Quyền | Vì sao |
| --- | --- |
| `POST_NOTIFICATIONS` | Android 13+ bắt buộc để hiện thông báo. App xin khi người dùng **bật** tính năng nhắc việc hoặc bấm cập nhật (mục 12.3), không xin lúc khởi động |
| `RECEIVE_BOOT_COMPLETED` | báo thức của `AlarmManager` mất hết khi tắt nguồn; đây là cách duy nhất đặt lại mà không bắt người dùng mở app |
| ~~`SCHEDULE_EXACT_ALARM`~~ | **không xin**: lời nhắc mức ngày không cần chính xác tới phút. Dùng `setWindow` cửa sổ 15 phút - đỡ hao pin và không phải khai riêng với Google Play, nơi quyền này bị gỡ khỏi app không có lý do chính đáng |

Cổng `scripts/check-android-permissions.sh` có thêm danh sách **`QUYEN_CAM`**:
`SCHEDULE_EXACT_ALARM` và `USE_EXACT_ALARM` xuất hiện trong manifest đã gộp là
đỏ ngay, kể cả khi một gói bên thứ ba chèn vào.

Hồ sơ Data safety của Google Play **vẫn khai "không thu thập dữ liệu"**: cả hai
quyền đều không đọc dữ liệu nào của người dùng, và ghi chú D2 không rời thiết bị
nên không phải "thu thập" theo khung của Play (`docs/store/google-play.md` mục 3).

### 11.8. Sổ tay ghi chú và kho mã hoá (P11)

Ghi chú là thứ **duy nhất** trong app mang chữ người dùng gõ, tức **D2** mà mục
6 bắt buộc mã hoá bằng kho khoá của hệ điều hành.

**Chọn tự bọc Keystore, không dùng `androidx.security:security-crypto`.** Hai
đường đều hợp lệ theo `LANGUAGE_SELECTION.md` mục 4. Lý do chọn đường tự bọc:

1. `EncryptedSharedPreferences` kéo theo **Tink**, một phụ thuộc lớn so với
   ngân sách APK 25 MB mỗi ABI.
2. Google đã **ngừng phát triển** gói đó.
3. Phần việc cần ở đây nhỏ và đứng yên: một khoá AES-256, hai tệp. Tự bọc thì
   không thêm phụ thuộc nào phải ghim phiên bản và rà bản quyền.

**Khuôn tệp**: `[1 byte phiên bản][12 byte IV][bản mã, đã gồm thẻ xác thực 16
byte]`. IV do chính `Cipher` sinh - Keystore bật
`setRandomizedEncryptionRequired(true)` theo mặc định và **cấm** truyền IV vào
lúc mã hoá, nên không dòng nào trong app tự chế số ngẫu nhiên. Ghi ra tệp tạm
rồi đổi tên, để mất nguồn giữa chừng không bỏ lại một tệp nửa vời.

**Ba điều cố ý không làm:**

| Không làm gì | Vì sao |
| --- | --- |
| Không `setUserAuthenticationRequired` | lời nhắc phải nổ được khi màn hình đang khoá, mà receiver lúc đó cần đọc được tiêu đề |
| Không sao lưu | `data_extraction_rules.xml` đã loại trừ toàn bộ (ADR-0008 mục 2.2); khoá Keystore vốn không rời máy, nên hai điều này nhất quán chứ không phải lỗ hổng |
| Không nuốt lỗi "kho hỏng" | khoá mất (gỡ app rồi cài lại, khôi phục từ máy khác) thì ghi chú cũ không cứu được. Hiện sổ tay trống ở ca đó khiến người dùng tưởng mình chưa từng ghi gì - **sai lệch nặng hơn một dòng báo lỗi khó nghe**. Màn sổ tay hiện thẳng khối báo lỗi kèm nút bắt đầu lại |

**Mã hoá chạy trên luồng nền.** Keystore và `fd.sync()` có thể chờ hàng trăm
mili giây; đo được một lượt **ANR thật** trên giả lập khi chúng chạy trên luồng
giao diện, đúng lúc dịch vụ `com.android.keychain` của hệ cũng đang nghẽn. Mọi
việc chạm `KhoAnToan` đi qua `MainActivity.chayNen`: một luồng duy nhất (hai
lượt ghi cùng lúc vào một tệp là hỏng tệp), trả lời Dart trên luồng chính.

**Ba bẫy lịch của lời nhắc lặp hằng năm**, cả ba đều làm lời nhắc nổ sai ngày mà
không báo lỗi gì, nên cả ba có test riêng ở
`test/services/moc_ghi_chu_test.dart`:

1. **Giỗ ngày 30 âm.** Tháng âm có 29 hoặc 30 ngày tuỳ năm. Năm mà tháng đó chỉ
   có 29 ngày thì lõi ném lỗi, và phép tra lùi về ngày 29 - đúng tập quán làm
   giỗ vào ngày cuối tháng.
2. **Tháng nhuận trùng tháng giỗ.** Mốc neo luôn lưu `lunarLeap = false` và phép
   tra cũng luôn hỏi tháng **thường**: giỗ không nhảy sang tháng nhuận.
3. **Sinh nhật 29/02.** `DateTime(2027, 2, 29)` **không** báo lỗi mà tự trôi
   sang 01/03, nên phải tự kẹp về 28/02 ở năm thường.

### 11.9. Việc còn mở của app

1. ~~Chưa chạy trên thiết bị hoặc giả lập thật.~~ **Đã chạy 11/12/2026** trên giả lập
   `tsulich_a36_x86_64` (Android 36, x86_64, KVM). Chủ dự án đã nhận giấy phép Android SDK và cấp
   quyền `kvm`. Cả năm tab dựng đúng và lõi lịch trả dữ liệu thật (11/12/2026 ⇒ mùng 3 tháng 11 năm
   Bính Ngọ, ngày Kỷ Mùi, tiết khí Đại tuyết, Tết 2026 ngày 17/02, năm thường 354 ngày). Không có
   dòng `Failed to load dynamic library` nào và không ngoại lệ Dart nào trong `logcat`. Yêu cầu
   `MUST` của `LANGUAGE_SELECTION.md` mục 5.4 điểm 2 **đã đạt**.

   ~~Còn thiếu: chạy trên máy thật.~~ **Đã chạy 18/12/2026** trên Samsung Galaxy M32 5G
   (SM-M325FV, Android 13, SDK 33), bản release. Nhánh `arm64-v8a` chạy dưới `zygote64`, nhánh
   `armeabi-v7a` cài riêng và chạy dưới `zygote` 32-bit (`primaryCpuAbi=armeabi-v7a`). Cả hai cho
   đúng từng chữ mà lõi trả trên Linux (`in_json_mot_ngay`) với 18/12/2026, Tết 1968 (29/01), Tết
   1985 (21/01), 31/01/1900 và 31/12/2100; 30/01/1900 báo "ngoài dải" chứ không sập.
2. ~~Widget màn hình chính và nhắc việc tại chỗ.~~ **Xong 13/12/2026**, xem mục 11.6 và 11.7.
3. ~~Khoá ký phát hành.~~ **Đã tạo 23/12/2026**, xem mục 12.2. Bản release dựng trên máy vẫn ký debug.
4. ~~Ngân sách khởi động nguội ≤ 1,5 giây và APK ≤ 25 MB mỗi ABI.~~ **Đạt, đo 18/12/2026** trên
   máy thật ở điểm 1, bản release. Khởi động nguội đo bằng `am start -W -S` (dừng hẳn tiến trình
   trước mỗi lượt), 10 lượt mỗi ABI: trung vị **~600 ms** (`arm64-v8a`, 574-702) và **~655 ms**
   (`armeabi-v7a`, 554-873); lần mở đầu sau khi cài 968-1 026 ms. `TotalTime` ở đây **là** thời
   điểm khung Flutter đầu tiên, không phải màn chờ: Flutter hoãn lần vẽ đầu của Activity tới khi có
   khung đầu (`FlutterActivityAndFragmentDelegate.delayFirstAndroidViewDraw`). Một lượt lẻ 3 635 ms
   ở lần đầu `armeabi-v7a` **không lặp lại** qua bốn lần cài lại (968-1 026 ms) - nhiều khả năng
   là tiến trình `zygote` 32-bit khởi động lần đầu kể từ khi bật máy; ghi lại để khỏi ai đo lại
   rồi hoảng. APK: 21,6 / 19,2 / 23,0 MB (`arm64-v8a` / `armeabi-v7a` / `x86_64`).
   Số giả lập 11/12/2026 (26,4 giây, bản debug JIT, render phần mềm) bỏ đi, không dùng.
5. **Ô lịch tháng cắt chữ - chỉ lộ trên máy thật, đã sửa 18/12/2026.** Ô có tỉ lệ cố định 0,78, mà
   ở bề ngang 384 dp (1080 px, 450 dpi) trừ lề 16 dp mỗi bên, ô chỉ cao ~65 dp trong khi ba dòng
   chữ cần ~71 dp. Dòng tên ngày lễ bị cắt **nửa dưới**, mất luôn dấu ba chấm nằm trên đường chân
   chữ, nên ô hiện "Ngày", "Lễ Gi" - đúng kiểu lỗi mà chú thích ở `_DayCell` muốn tránh. Test cũ
   không thấy vì dựng màn 1000 px ngang. Sửa: chiều cao hàng = **lớn hơn** của tỉ lệ cũ và chiều
   cao chữ đo bằng `TextPainter` theo đúng kiểu chữ và hệ số cỡ chữ của máy; số ngày thu nhỏ bằng
   `FittedBox` thay vì tràn khi cỡ chữ lớn (một ô ghi "2" thay cho "22" là sai ngày).
   `test/features/month_grid_test.dart` dựng đúng khung máy đó ở cỡ chữ 1,0 / 1,3 / 2,0; cả ba
   **đỏ** trên mã cũ và xanh trên mã mới. Đã nhìn lại trên máy ở cỡ 1,0 và 1,3.

## 12. Cổng phiên bản và cập nhật một chạm (P9)

Theo `.standards/docs/APP_INTEGRITY.md` mục 2 và 8.1.

### 12.1. Ai làm việc gì

| Lớp | Việc | Tệp |
| --- | --- | --- |
| Rust | Kiểm chữ ký, hạn, chống phát lại, so phiên bản, đếm số bản chậm, kiểm mô tả gói. Thuần, không I/O | `crates/tsulich-integrity/`, qua `crates/tsulich-ffi/src/api/update.rs` |
| Kotlin | Tải byte, đệm bản kê, tính SHA-256, tự kiểm chứng thư, giao gói cho Android, mở lại app | `TaiVe.kt`, `TaiGoi.kt`, `PhanPhoi.kt`, `ChungThu.kt`, `BoCaiDat.kt`, `MoLai.kt`, `LuatCapNhat.kt`, `KenhCapNhat.kt` |
| Dart | Lịch kiểm, trạng thái, modal, huy hiệu | `lib/services/cong_phien_ban.dart`, `lib/features/update/` |

**Vì sao tải bằng `HttpsURLConnection` chứ không bằng `reqwest` trong Rust**: một bộ TLS thứ hai làm
APK `x86_64` chạm trần 25 MB (bản trước P9 đã 23,0 MB), và `rustls` trên Android cần cầu nối riêng
để đọc kho chứng chỉ của hệ. Đường tải không phải biên tin cậy: tin cậy nằm ở chữ ký, và chữ ký kiểm
trên đúng các byte nhận được.

**Lịch kiểm**: lúc mở app (áp bản đệm trước, rồi hỏi mạng), khi quay lại sau ít nhất 30 phút, và mỗi
6 giờ. Không mạng, chữ ký sai, hết hạn hay không có mục `tsulich` ⇒ **không khoá**: sự cố phía máy
chủ không được chặn người dùng xem lịch.

### 12.2. Khoá

| Khoá | Dùng cho | Khoá riêng ở đâu | Phần công khai |
| --- | --- | --- | --- |
| `tsu-versions-2026b` | Bản kê phiên bản chung của hệ | Website chính giữ | `data/versions/jwks.json` |
| `tsulich-updater-2026` | Mô tả gói cập nhật của TsuLich | GitHub Environment `release` | `data/updater/jwks.json` |
| Khoá ký APK | Chữ ký APK, Android buộc giữ suốt đời app | GitHub Environment `release` | `data/android/apk-signing-cert.sha256` |

Khoá công khai ghim trong mã (`keys.rs`, `BuildConfig.VAN_TAY_CHUNG_THU`), test giữ khớp với tệp ở
`data/`. Environment `release` chỉ nhận thẻ `v*` và cần người duyệt. Sao lưu:
`scripts/sao-luu-khoa-ky.sh`. **Mất khoá ký APK là không cập nhật được nữa cho mọi máy đã cài** -
người dùng phải gỡ app và mất sổ tay.

Đổi khoá updater: phát hành một bản ghim **cả hai** khoá trước, rồi mới chuyển nơi ký.

### 12.3. Một lượt cập nhật

1. Lõi kiểm mô tả gói: chữ ký, đúng sản phẩm, đúng kiến trúc, phiên bản đúng bằng bản trong bản kê và
   mới hơn bản đang chạy.
2. Kotlin tải gói, dừng khi vượt kích thước khai, so SHA-256.
3. Đọc APK vừa tải: đúng tên gói, `versionCode` lớn hơn, đúng chứng thư ghim.
4. Lưu bản nháp ghi chú và tab đang mở, vì Android dừng tiến trình khi cài đè. Không lưu được ⇒ dừng,
   trừ khi người dùng đã xuất bản nháp đó ra tệp. Kho đang đọc hỏng thì không bao giờ tự ghi đè.
5. Băm lại trên chính luồng ghi vào phiên `PackageInstaller`, rồi `commit`.
6. Mở lại: app thử tự mở, nhưng Android 13 và 16 đều đã đo là chặn mở màn hình từ nền, nên đường thật là thông
   báo "chạm để mở lại". App xin quyền thông báo ngay trước bước 5; từ chối thì vẫn cài, và câu ở bước cài đã dặn
   mở lại từ màn hình chính.

Lỗi ở bất kỳ bước nào ⇒ xoá gói, về modal, bản đang dùng còn nguyên.

### 12.4. Quyền

| Quyền | Vì sao |
| --- | --- |
| `INTERNET` | Hai việc ở mục 7, không gì khác |
| `REQUEST_INSTALL_PACKAGES` | Cập nhật ngay trong app. Android hỏi người dùng một lần. **Chỉ kênh tải trực tiếp**: bản Google Play (P10) `MUST` gỡ quyền này và mã cài gói, vì Play cấm app tự cập nhật ngoài cơ chế của Play |

### 12.5. Giới hạn biết trước

- Bản debug bỏ qua tự kiểm chứng thư (`BuildConfig.DEBUG`), nếu không thì không ai phát triển được. Bản
  release dựng trên máy và ký bằng khoá debug **sẽ** hiện "Phiên bản không chính thức" - đúng thiết kế.
- Tự kiểm chứng thư nằm trong chính app nên người sửa APK gỡ được. Nó không phải cơ chế chống bẻ khoá.

### 12.6. Giấy phép

Phần cài đặt và mở lại dựa trên mã của Lotus Share, TsuScan và TsuTmyLink - cùng một chủ bản quyền là
TsuMIND, nên phần dùng lại ở đây được cấp theo **AGPL-3.0-only** như toàn bộ repo (ADR-0046 của bộ quy ước). Lotus Share là
bản fork, nhưng các tệp dùng lại đều do TsuMIND viết mới, đã đối chiếu lịch sử git ngày 23/12/2026. Phụ thuộc mới của lõi chỉ
gồm giấy phép đã có trong danh sách cho phép của `deny.toml`.

Màn "Giấy phép phần mềm" dùng `showLicensePage` của Flutter. Flutter tự gom gói Dart; TsuLich, thư viện Rust và thư
viện Android do `scripts/sinh-giay-phep-app.py` sinh vào `apps/mobile/assets/giay-phep/`, CI đỏ khi tệp cũ. Danh sách
Android khai tay trong script: thêm plugin Flutter thì `MUST` rà lại.

### 12.7. Nghiệm thu trên thiết bị (23/12/2026)

Giả lập Android 16 (API 36, x86_64), hai bản release `26.12.2301` và `26.12.2302` dựng từ một **bản sao
tạm** của repo, thay ba thứ: khoá ghim (vectơ thử công khai của RFC 8032), địa chỉ tải (máy chủ thử
trên máy dựng), vân tay chứng thư debug. Mã sản phẩm không có đường vòng nào cho việc thử.

| Ca | Kết quả |
| --- | --- |
| Bản cũ mở lên | Modal khoá, đúng hai nút |
| Bản kê ghi bản cũ hơn bản đang chạy | Không khoá, không cài |
| Mô tả gói sai chữ ký; mô tả ký đúng nhưng khác phiên bản | Từ chối, không tải gói |
| Gói sai SHA-256 | Tải xong thì bỏ, không cài |
| Huỷ khi đang tải | Về modal, không sót tệp tạm |
| Rời app khi đang tải | Tải tiếp, quay lại mới hỏi quyền cài |
| Bấm CANCEL ở màn xác nhận của Android | Về modal, không sót phiên cài |
| Bấm HOME ở màn xác nhận | Trong khoảng 60 giây sau khi quay lại thì về modal, phiên bị bỏ |
| Xuất dữ liệu từ modal | Ra tệp JSON đủ ghi chú |
| Cập nhật thật khi đang gõ dở một ghi chú | Lên `26.12.2302`; ghi chú cũ và chữ đang gõ còn đủ; mở đúng tab |
| Mở lại | Android 16 chặn tự mở; thông báo "chạm để mở lại" hiện và mở được |
| Bản release đúng từ repo, ký debug | "Phiên bản không chính thức", đúng hai nút |
| Bản kê thật ở `https://tsumind.com` | Tải qua HTTPS, chữ ký khớp khoá ghim, lưu bản đệm |
| Phím và cử chỉ Quay lại khi đang khoá | App xuống nền, mở lại vẫn khoá, chữ đang gõ còn đủ (`APP_INTEGRITY.md` mục 2.2) |
| Như trên, ép đi đường `onBackPressed` của Android 15 trở xuống | Như trên |
| Hệ huỷ app lúc đang chọn nơi lưu tệp xuất | Xoá tệp rỗng, báo "Chưa lưu được dữ liệu"; chọn đè bản sao lưu cũ thì bản đó còn nguyên |

Hai bẫy của Flutter đã gặp ở phím Quay lại, đều làm mất chữ đang gõ, nay có test giữ:

- `Navigator` riêng của modal báo cho hệ là app không cần xử lý Quay lại. App mở từ widget hay thông báo
  khi đó bị huỷ activity. `LopKhoaCapNhat` chặn báo hiệu đó.
- Cử chỉ vuốt được đưa cho **mọi** quan sát viên, nên hiệu ứng chuyển màn mặc định của Android đóng luôn màn
  dưới modal. `app_theme.dart` vì vậy dùng `FadeForwardsPageTransitionsBuilder`.

**Dung lượng** bản release: `arm64` 22,1 MB, `x86_64` 23,5 MB (trước P9: 21,6 và 23,0).

**Máy thật, bản ký thật** (23/12/2026, Galaxy M32, Android 13, arm64): `26.12.2301-beta.1` lên `26.12.2302-beta.1`.

| Ca | Kết quả |
| --- | --- |
| Có mạng / không mạng | Khoá đúng / không khoá |
| Cập nhật thật, có sẵn một ghi chú | Lên bản mới, ghi chú còn đủ |
| Google Play Protect | Lần đầu gặp gói lạ thì chen màn "Nên quét ứng dụng"; quét xong báo có vẻ an toàn, cài tiếp được |
| Tự mở lại, hai lượt | **Bị chặn** (`Background activity start`), về màn hình chính |
| Như trên, đã cấp quyền thông báo | Thông báo "chạm để mở lại" hiện và mở được |

Cùng máy, `26.12.2303-beta.1` lên `26.12.2304-beta.1`, là lượt đầu có xin quyền thông báo trước khi cài:

| Ca | Kết quả |
| --- | --- |
| Cho phép thông báo | Lên bản mới; thông báo "chạm để mở lại" hiện sau khoảng 10 giây và mở được |
| Không cho phép | Vẫn lên bản mới; không có thông báo, mở từ màn hình chính bình thường |
| Play Protect quét 77 giây | Vượt hạn 60 giây của phiên cài mà không bị huỷ, vì hệ đã bắt đầu cài |

Hai ca đầu cho cùng kết quả trên máy ảo Android 16.

Bản chính thức `26.12.2305` trên cùng máy, 25/12/2026:

| Ca | Kết quả |
| --- | --- |
| Cài đè lên `26.12.2304-beta.1` bằng `adb install -r` | Lên bản mới, mở thẳng vào lịch, không khoá |
| Gỡ app, tải từ `lich.tsumind.com/tai-ve` bằng Edge rồi cài | Cài và mở được; SHA-256 của tệp trên máy khớp bản phát hành. Edge cảnh báo "Tệp có thể có hại" trước khi tải |
| Khởi động nguội, 3 lần mỗi ca | Cài đè: 1425, 916, 858 ms. Cài mới: 703, 641, 687 ms |

Chưa thử ở lượt này: nút "Cập nhật ngay" (bản thử được mời lên `26.12.2501-beta.1`, không lên `26.12.2305`), và ghi chú còn đủ sau khi
cài đè (sổ tay trống sau khi cài, không xem được trước đó vì app đang khoá).

Tài liệu trước đây ghi Android 14 trở xuống tự mở được. Phép đo này bác bỏ điều đó với Android 13; Android 14 chưa đo.

Cùng ngày, máy ảo Android 16 với bản ký thật: cập nhật trọn vẹn, cài đặt giữ nguyên.

### 12.8. Phát hành

`.github/workflows/release.yml` chạy khi đẩy thẻ `v<phiên bản>`:

1. Thẻ nằm trên `main`, khớp `pubspec.yaml` và `appVersion`; cổng "đã nối" với bản kê (chỉ
   nhắc, chưa chặn, cho tới khi có bản chính thức đầu tiên); cổng CI đầy đủ.
2. Dựng hai APK, `arm64` và `universal`, bằng bản Rust ghim, ở job **không có bí mật nào** và không dùng cache.
3. Job `ky` (Environment `release`, chờ duyệt): kiểm lại tên gói, phiên bản và cờ gỡ lỗi, ký, đối chiếu vân
   tay ghim, rồi ký mô tả gói. Hai khoá chỉ có ở job này. Người duyệt là chủ dự án: Environment chỉ có một
   người duyệt và cấm người đẩy thẻ tự duyệt. Agent `MUST NOT` dùng quyền quản trị để bỏ qua cổng này. Duyệt trong một ngày, vì APK
   chưa ký chỉ giữ chừng đó. Mã băm đi từ job dựng sang job ký, rồi sang job tạo Release, qua đầu ra của job
   chứ không qua artifact, nên artifact bị ghi đè giữa chừng thì dừng. SBOM đến từ job chạy mã bên thứ ba nên
   chỉ được nhận đúng một tệp, đúng tên.
4. SBOM, `SHA256SUMS`, chứng thực nguồn gốc, Release **nháp**, quét VirusTotal.
5. Bản thử quét sạch thì tự công bố. Bản ổn định luôn chờ người công bố; bản thử cũng vậy khi thiếu `VT_API_KEY`,
   vì không quét được. Sau đó bản kê được nâng và kiểm lại; không nâng được thì tự mở Issue.

**Mỗi `YY.M.DDNN` chỉ phát hành một lần**, kể cả bản thử. `versionCode` chỉ lấy từ `YY.M.DDNN`, còn app chỉ nhận
gói có mã lớn hơn. Phát hành `26.12.2401-beta.1` rồi `26.12.2401` là khoá người dùng bản thử mà không cho họ
đường cập nhật; bản sau phải là `26.12.2402`. Workflow từ chối thẻ vi phạm.

Bản thử ghi đủ hậu tố trong mã (`26.12.2401-beta.1`), để cổng phiên bản biết mình là bản thử
(`APP_INTEGRITY.md` mục 2.1.4).

## 13. Hai biến thể phân phối (P10)

Google Play cấm app tự cập nhật ngoài cơ chế của Play, nên app dựng thành hai biến thể (product flavor) từ
cùng một mã, cùng tên gói `com.tsumind.tsulich` và cùng khoá ký:

| | `tructiep` (mặc định) | `play` |
| --- | --- | --- |
| Phát ở | `lich.tsumind.com/tai-ve` | Google Play |
| Dựng | `flutter build apk` | `flutter build appbundle --flavor play` |
| Nút "Cập nhật ngay" | Tải gói đã ký, kiểm, giao cho trình cài | Lưu chữ đang gõ rồi mở trang TsuLich trong Google Play |
| `REQUEST_INSTALL_PACKAGES`, mã tải và cài gói | Có | **Không có trong gói** |
| Kênh trong bản kê | `github` | `play` |
| Đường mạng | Bản kê và gói cập nhật | Chỉ bản kê |

Mã khác nhau nằm ở `android/app/src/tructiep/` và `src/play/`, mỗi bên một lớp `PhanPhoi` cùng các hàm công khai.
Phần dùng chung ở `src/main/` không được nhắc tới `BoCaiDat`, `MoLai`, `TaiGoi`: làm vậy thì bản `play` không biên
dịch được. Phía Dart đọc `appFlavor` một lần ở `main.dart`.

**Mỗi kênh một `latest`.** Bản Play chờ Google duyệt nên thường ra sau. Lấy số của kênh kia là khoá người dùng Play
khi chưa có bản để cập nhật. Bản kê chưa có kênh `play` thì bản Play không bị khoá.

**Không dùng thư viện In-App Updates của Google**, dù `APP_INTEGRITY.md` mục 2.7 gợi ý `IMMEDIATE`: đó là thư viện
đóng, app theo AGPL-3.0 và không nhận SDK bên thứ ba (ADR-0008). Mở trang trong Play tốn thêm một chạm.

**Bản Play không mời người dùng tải APK ngoài Play**: không có "Tải thủ công", không có mục Website trong Cài đặt, và
modal "Phiên bản không chính thức" chỉ về Play. Liên kết Quyền riêng tư của bản Play mở `tsumind.com/privacy/tsulich`, vì
menu của `lich.tsumind.com` có trang Tải về. `MUST NOT` nộp Play khi trang đó chưa trả 200 (`XD-0099`).

**Khoá ký trên Play.** App so chứng thư của chính nó với vân tay ghim (mục 12.2). Khi bật Play App Signing `MUST` chọn
dùng khoá ký có sẵn của TsuLich, không để Google tạo khoá mới: khoá mới làm mọi máy cài từ Play hiện "Phiên bản
không chính thức", và người dùng không chuyển qua lại được giữa hai kênh.

Cổng giữ ranh giới: `check-android-permissions.sh --kenh play` trong CI, và `packaging/tools/kiem_aab.py` soi manifest cùng
mã dex của đúng gói sắp ký. Workflow phát hành ký gói `.aab` ở job `ky`, để ở artifact `google-play` của lượt chạy
trong 30 ngày, không đưa vào Release.
