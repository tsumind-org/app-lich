# Hồ sơ Google Play - TsuLich

Tệp này là **bản soạn trước** của mọi trường trong Play Console, theo
`.standards/docs/STORE_SUBMISSION.md` mục 2 điểm 1: mỗi trường một dòng, có **nguồn trong repo**
chứng minh giá trị đó đúng. Phiên nộp duyệt đi lần lượt theo bảng này, không nghĩ lại từ đầu.

> **Đã tạo app và điền ngày 25/12/2026, chưa gửi duyệt.** Chủ dự án cho phép điền trước mốc 26/12/2026 cho riêng TsuLich.
> Giá trị đã khai và phần còn thiếu: `logs/store/google-play.md`.
> Gói nộp là artifact `google-play` của lượt phát hành, biến thể `play` (`docs/ARCHITECTURE.md` mục 13).
>
> **Khoá ký**: ở bước Play App Signing chọn **dùng khoá có sẵn**, 👤 tự tải khoá lên. Để Google tạo khoá mới thì app cài từ
> Play tự báo "Phiên bản không chính thức".
>
> **Ngày đối chiếu chính sách Play**: 25/12/2026, kết quả ở mục 9. Phiên nộp `MUST` mở lại các trang đó và ghi ngày mới.

## 1. Định danh ứng dụng

| Trường | Giá trị | Nguồn trong repo |
| --- | --- | --- |
| Tên ứng dụng (30 ký tự) | `TsuLich - Lịch âm dương` (23) | `docs/ARCHITECTURE.md` mục 1; `apps/mobile/android/app/src/main/AndroidManifest.xml` `android:label` |
| Tên gói | `com.tsumind.tsulich` | `apps/mobile/android/app/build.gradle.kts` `applicationId` |
| Ngôn ngữ mặc định | `Tiếng Việt (vi-VN)` | ADR-0021; app có đúng một locale `vi` (`apps/mobile/lib/app.dart`) |
| Danh mục | `Năng suất` (Productivity) | Google xếp thẻ "Lịch" và "Sổ tay" ở danh mục này |
| Thẻ | Lịch, Sổ tay, Năng suất, Công cụ | tính năng thật của app |
| Loại | Ứng dụng (không phải trò chơi) | - |
| Miễn phí hay trả phí | **Miễn phí** | ADR-0030: hệ không bán gì |

## 2. Nội dung hồ sơ trên cửa hàng

| Trường | Giá trị | Giới hạn |
| --- | --- | --- |
| Mô tả ngắn | `Lịch âm dương Việt Nam: đổi ngày, can chi, tiết khí, ngày lễ. Không cần mạng.` | 80 ký tự (dùng 77) |
| Mô tả đầy đủ | xem mục 2.1 | 4000 ký tự |
| Biểu tượng ứng dụng | `assets/store/play/icon-512.png` (512x512, nền đặc) | `BRAND_ASSETS.md` mục 12.1 |
| Ảnh nổi bật | `assets/store/play/anh-noi-bat-1024x500.png` | 1024x500, bắt buộc |
| Ảnh chụp điện thoại | `assets/store/android/sang-1-hom-nay.png`, `sang-2-lich-thang.png`, `sang-3-nam.png`, `sang-4-doi-ngay.png`, `sang-5-cai-dat.png` (1080x2144) | tối thiểu 2, tối đa 8 |
| Ảnh chụp nền tối | `assets/store/android/toi-*.png` - **để dành**, Play chỉ cho một bộ | - |
| Video giới thiệu | **chưa có** - P9, cần `ffmpeg` và nơi tự lưu trữ | tuỳ chọn |
| Email liên hệ | `lienhe@tsumind.com` | `apps/web/src/layouts/Base.astro` chân trang |
| Website | `https://lich.tsumind.com` | `docs/ARCHITECTURE.md` mục 10 |
| Chính sách quyền riêng tư | `https://tsumind.com/privacy/tsulich` (đang chạy từ 25/12/2026, `XD-0099`) | `STORE_SUBMISSION.md` mục 3; nội dung theo `apps/web/src/pages/privacy.astro` |

### 2.1. Mô tả đầy đủ (bản soạn)

```
TsuLich là lịch âm dương Việt Nam. Mọi phép tính chạy ngay trong máy bạn: không cần mạng,
không tài khoản, không quảng cáo, không thu thập dữ liệu.

LÀM ĐƯỢC GÌ
- Lịch tháng âm dương: mỗi ô có ngày dương lớn, ngày âm nhỏ bên dưới, ngày lễ in đỏ.
- Xem một ngày: can chi năm, tháng, ngày; tiết khí; sáu giờ hoàng đạo; ngày lễ.
- Đổi ngày hai chiều, dải 1900-2100, có cả tháng nhuận.
- Cả năm âm lịch trong một màn: ngày Tết, có tháng nhuận hay không, số ngày, đủ 24 tiết khí.
- Widget màn hình chính: ngày âm của hôm nay ngay trên màn hình chính.
- Nhắc trước ngày mùng 1, ngày rằm và ngày lễ Việt Nam.
- Sổ tay ghi chú mã hoá trong máy, có lời nhắc lặp theo ngày âm hoặc ngày dương.

LỊCH ÂM VIỆT NAM, KHÔNG PHẢI LỊCH ÂM TRUNG QUỐC
Hai lịch dùng cùng bộ quy tắc nhưng cắt ngày theo hai múi giờ khác nhau: Việt Nam UTC+7
(trước 01/01/1968 là UTC+8), Trung Quốc UTC+8. Có năm hai nước ăn Tết lệch nhau: năm 1985
lệch hẳn một tháng, năm 2007 lệch một ngày. TsuLich tự tính theo giờ Việt Nam.

ĐỘ CHÍNH XÁC
Toàn bộ dải 1900-2100 đã được đối chiếu với một thuật toán cài đặt độc lập trên hơn 73 nghìn
ngày, và đối chiếu tay với ngày Tết in trên lịch Việt Nam từ 1960 đến 2030.

QUYỀN RIÊNG TƯ
TsuLich không có tài khoản, không quảng cáo, không bán gì. App không gửi dữ liệu nào của bạn ra ngoài.
Quyền hiện thông báo và quyền đặt lại lời nhắc sau khi khởi động lại máy chỉ phục vụ phần nhắc
việc. Quyền mạng chỉ để kiểm có bản mới. Không quyền nào đọc dữ liệu của bạn.

Mã nguồn mở, giấy phép AGPL-3.0. Thuộc hệ sinh thái TsuMIND.
```

Nguồn từng con số: `docs/ARCHITECTURE.md` mục 5 (múi giờ, các năm lệch),
`crates/tsulich-core/tests/doi-chieu/` (73 412 ngày), `LICENSE` (AGPL-3.0).

## 3. An toàn dữ liệu (Data safety) - **phần quan trọng nhất**

| Câu hỏi | Trả lời | Bằng chứng |
| --- | --- | --- |
| App có thu thập hoặc chia sẻ dữ liệu người dùng không? | **Không** | `network-egress.json`; `check-network-egress.sh` xanh trong CI; bản Play chỉ gọi mạng để đọc bản kê phiên bản (`TaiVe.kt`), không gửi dữ liệu người dùng |
| App có **lưu** dữ liệu người dùng tự tạo không? | **Có, chỉ trong thiết bị** - sổ tay ghi chú và lời nhắc tự đặt | `apps/mobile/lib/models/ghi_chu.dart`, `apps/mobile/lib/services/kho_ghi_chu.dart` |
| Dữ liệu đó có được mã hoá khi lưu không? | **Có** - AES-256-GCM, khoá trong Android Keystore, không rời thiết bị | `apps/mobile/android/app/src/main/kotlin/com/tsumind/tsulich/KhoAnToan.kt` |
| Dữ liệu có được mã hoá khi truyền không? | Có - mọi kết nối là HTTPS, và không mang dữ liệu người dùng | `usesCleartextTraffic="false"` trong `AndroidManifest.xml`; `LuatCapNhat.duocTai` chỉ nhận `https` |
| Người dùng có xoá được dữ liệu không? | Có - xoá từng ghi chú ngay trong app, hoặc gỡ app là hết sạch | `apps/mobile/lib/features/notes/` |
| App có thư viện quảng cáo hay phân tích không? | **Không** | `apps/mobile/pubspec.yaml` - 5 phụ thuộc, không gói nào gọi mạng |
| App có tính năng AI tạo sinh không? | **Không** | toàn bộ phép tính là thuật toán thiên văn trong `crates/tsulich-core/` |

**Vì sao sổ tay ghi chú KHÔNG làm đổi câu trả lời "không thu thập"**: khung của
Google Play định nghĩa *thu thập* (collect) là dữ liệu **rời khỏi thiết bị** sang
máy chủ của nhà phát triển hay bên thứ ba. Ghi chú của TsuLich không rời thiết
bị: mã mạng duy nhất (`TaiVe.kt`) không chạm tới nó, cổng `check-network-egress.sh` chặn ngay
lượt CI nếu có. Dữ liệu xử lý hoàn toàn trên máy (*on-device processing only*)
không phải khai trong Data safety.

Nhưng im lặng về nó thì sai theo hướng khác: người đọc sẽ hiểu là app không lưu
gì cả. Nên **ba dòng mới ở bảng trên và mục "Sổ tay ghi chú" trong chính sách
quyền riêng tư `MUST` nói rõ là có ghi chú và ghi chú được mã hoá.**

`MUST` giữ tờ khai này khớp từng dòng với `apps/web/src/pages/privacy.astro`
(`STORE_SUBMISSION.md` mục 3).

## 4. Quyền - khai báo và lý do

Danh sách lấy từ **manifest đã gộp** của bản dựng, không phải tệp nguồn
(`./scripts/check-android-permissions.sh`).

| Quyền | Có ở bản phát hành? | Lý do khai với Play |
| --- | --- | --- |
| `android.permission.POST_NOTIFICATIONS` | Có | Hiện lời nhắc ngày rằm, mùng 1, ngày lễ, và lời nhắc người dùng tự đặt trong sổ tay. App xin khi người dùng bật tính năng, không xin lúc khởi động. Không có quyền này thì phần còn lại của app vẫn chạy đủ |
| `android.permission.RECEIVE_BOOT_COMPLETED` | Có | Báo thức của `AlarmManager` mất hết khi tắt nguồn; quyền này để đặt lại lời nhắc mà không bắt người dùng mở app |
| `com.tsumind.tsulich.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | Có | Quyền **tự khai của chính app** (tiền tố là `applicationId`), do `androidx.core` thêm. Không xin gì của hệ, **không hiện trên Play Console** |
| `android.permission.INTERNET` | Có | Đọc bản kê phiên bản đã ký ở `tsumind.com`. Quyền thường, không phải khai biểu mẫu |
| `android.permission.REQUEST_INSTALL_PACKAGES` | **Không** | Chỉ bản tải trực tiếp có. Biến thể `play` không có quyền này và không có mã cài gói; cổng: `check-android-permissions.sh --kenh play`, `packaging/tools/kiem_aab.py` |

**Không có quyền nhạy cảm nào** (`SCHEDULE_EXACT_ALARM`, vị trí, danh bạ, máy ảnh, bộ nhớ, SMS,
nhật ký cuộc gọi), nên **không phải** điền biểu mẫu khai báo quyền nhạy cảm và không cần video
minh hoạ. Lý do không xin `SCHEDULE_EXACT_ALARM`: `docs/ARCHITECTURE.md` mục 11.7.

## 5. Xếp hạng nội dung (IARC)

| Câu hỏi của biểu mẫu | Trả lời |
| --- | --- |
| Bạo lực, máu me, nội dung tình dục, ngôn từ thô tục | Không |
| Ma tuý, rượu bia, thuốc lá | Không |
| Cờ bạc (thật hoặc mô phỏng) | Không |
| Mua hàng trong ứng dụng | Không |
| Chia sẻ vị trí của người dùng với người khác | Không |
| Cho phép người dùng tương tác hoặc trao đổi với nhau | Không |
| Nội dung do người dùng tạo và hiển thị cho người khác | Không |
| Quảng cáo | Không |

Dự kiến xếp hạng: **3+ / mọi lứa tuổi**. App không có nội dung nào thuộc nhóm hạn chế.

## 6. Quyền truy cập app (cho người duyệt)

> Mọi tính năng đều dùng được ngay sau khi cài, **không cần tài khoản**, không có nội dung nào bị
> khoá sau đăng nhập hay mã mời. Xem lịch, đổi ngày, sổ tay và nhắc việc đều chạy không cần mạng.

Chọn: "Toàn bộ hoặc một phần app bị hạn chế" ⇒ **Không**.

## 7. Những dòng `MUST` kiểm lại trước khi bấm gửi

- [ ] Chạy `./scripts/check-android-permissions.sh --kenh play` trên manifest của bản **release**, dán kết quả
      vào `logs/store/google-play.md`. Bản nộp Play `MUST NOT` có `REQUEST_INSTALL_PACKAGES` - chứng
      minh bằng số đo, không bằng lời.
- [ ] Ảnh chụp **không chứa dữ liệu thật của người dùng**: bộ ảnh hiện tại chụp trên giả lập sạch,
      thanh trạng thái ở chế độ trình diễn (đồng hồ 10:00, pin đầy, không thông báo).
- [ ] Mô tả **không hứa tính năng chưa có**: bản soạn ở mục 2.1 chỉ kể tính năng đã chạy thật. Có
      bỏ tính năng nào trước khi phát hành thì `MUST` sửa cả mô tả.
- [ ] `https://tsumind.com/privacy/tsulich` trả 200 và khớp mục 3. Bản Play mở đúng địa chỉ này từ Cài đặt.
- [ ] Ngôn ngữ hồ sơ chỉ tiếng Việt, mặc định `vi-VN` (ADR-0021).
- [ ] Không có câu chữ hay lựa chọn "do AI thực hiện"; người khai là chủ dự án
      (`STORE_SUBMISSION.md` mục 3).
- [ ] 👤 chủ dự án tự đăng nhập, tự nhập 2FA, và tự bấm nút gửi duyệt cùng mọi tuyên bố pháp lý
      (`STORE_SUBMISSION.md` mục 2 điểm 2 và 5).

## 8. Nhật ký nộp duyệt

Ghi vào `logs/store/google-play.md` khi nộp: ngày, mã hồ sơ, phiên bản, trạng thái. Lý do từ chối
(nếu có) chép **nguyên văn** kèm cách sửa, để phiên sau không lặp lỗi.

## 9. Đối chiếu chính sách của Google (25/12/2026)

Trang trợ giúp ở `support.google.com/googleplay/android-developer/answer/<mã>`.

| Mã trang | Google đòi | TsuLich |
| --- | --- | --- |
| 10787469 | "Thu thập" là gửi dữ liệu người dùng ra khỏi máy; dữ liệu chỉ xử lý trong máy không phải khai. App không thu thập vẫn phải nộp tờ khai và có chính sách. IP phải khai khi dùng để suy ra vị trí | Khớp mục 3: không thu thập, không chia sẻ. Bản kê không dùng IP |
| 10144311 | Chính sách ở địa chỉ công khai, không phải PDF, có liên kết trong app; nêu tên app hoặc nhà phát triển, đầu mối liên hệ, cách giữ và xoá dữ liệu | Nội dung đủ. **Còn thiếu**: trang trên `tsumind.com` |
| 9888379 | Không tự cập nhật ngoài Play, không tải mã chạy từ nơi khác | Biến thể `play` không có mã tải và cài gói (`ARCHITECTURE.md` mục 13) |
| 11926878 | App mới nhắm API 36 trở lên từ 31/08/2026 | `targetSdk` 36 (mặc định của Flutter 3.50.3) |
| 9866151 | Icon 512x512 PNG 32-bit, tối đa 1 MB; ảnh nổi bật 1024x500 không alpha; 2-8 ảnh chụp, cạnh dài không quá 2,3 lần cạnh ngắn | Đạt. Icon đang là PNG 24-bit: Play không nhận thì xuất lại có kênh alpha |
| 9898842 | Tên tối đa 30 ký tự; không emoji, không khoe thứ hạng, không lời khen ẩn danh | Đạt |
| 9859455 | Khai: chính sách, quảng cáo, quyền truy cập app, đối tượng, xếp hạng nội dung, an toàn dữ liệu | Mục 3, 5, 6 và bảng dưới |
| 14151465 | Tài khoản **cá nhân** tạo sau 13/11/2023: thử kín ít nhất 12 người, liên tục 14 ngày, rồi mới xin phát hành chính thức | **Áp dụng**: trang tổng quan của app ghi đòi 12 người, 14 ngày |
| 9842756 | Đổi khoá ký trước khi có bản ở kênh thử mở hoặc chính thức. Google khuyên khoá tải lên khác khoá ký | Đổi khoá **trước** lần tải gói đầu tiên |

Các tờ khai mục 1-6 chưa có:

| Tờ khai | Trả lời |
| --- | --- |
| Quảng cáo | Không |
| Đối tượng | 13-15, 16-17, 18 trở lên. Chọn nhóm dưới 13 thì phải theo chính sách Gia đình |
| Tư cách người bán | Có, kế thừa từ tài khoản. Ô điều khoản dịch vụ để trống |
| Thành phần do AI tạo (17262077) | "Không gắn nhãn": ảnh chụp là app thật, biểu tượng và ảnh nổi bật do script trong repo vẽ |
| Tự động bảo vệ | Tắt: tính năng này chèn mã của Google vào app |
| Tính năng tài chính (13849271) | "Ứng dụng của tôi không cung cấp tính năng tài chính nào" |
| Tính năng sức khoẻ (14738291) | "Ứng dụng của tôi không cung cấp tính năng sức khoẻ nào" |
| ID quảng cáo (6048248) | Không dùng; gói không có quyền `AD_ID` |

Ứng dụng của chính phủ: "Không". Play Console không hiện tờ khai tin tức cho app này.
