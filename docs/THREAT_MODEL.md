# MÔ HÌNH ĐE DOẠ TsuLich (STRIDE)

Bản đầu - 11/12/2026. `MUST` cập nhật trước khi viết mã cho mỗi tính năng chạm dữ liệu, mạng hoặc
quyền (`LANGUAGE_SELECTION.md` mục 5.2 điểm 5).

## 0. Bề mặt tấn công

Sản phẩm không có máy chủ, không tài khoản, và chỉ nhận từ mạng hai loại tệp đã ký: bản kê phiên
bản và gói cập nhật (A1). Nhờ vậy phần lớn lớp đe
doạ của một app thông thường **không tồn tại ở đây**. Những gì còn lại:

| # | Bề mặt | Dữ liệu |
| --- | --- | --- |
| A1 | Kênh cập nhật (kiểm phiên bản + tải gói đã ký, E1-E5 ADR-0008) | D0 |
| A2 | Lưu trữ cục bộ trên thiết bị (cài đặt, ghi chú từ P11) | D1, D2 |
| A3 | Deep link `tsulich://` | Đầu vào không tin cậy |
| A4 | Tệp người dùng nhập/xuất (sao lưu `.tsubak` từ P11) | D2, đầu vào không tin cậy |
| A5 | Chuỗi cung ứng: crate Rust, package Dart, npm của website | Mã chạy với toàn quyền app |
| A6 | Lõi WASM chạy trong trình duyệt người dùng (website) | D0 |

## 1. S - Giả mạo (Spoofing)

| Đe doạ | Mức | Giảm thiểu |
| --- | --- | --- |
| Kẻ tấn công phát bản cập nhật giả, người dùng cài mã độc | **Cao** | Bản kê phiên bản có **chữ ký**; updater `MUST` xác minh chữ ký **trước** khi cài (`APP_INTEGRITY.md`). Kênh cập nhật không xác minh là đường thẳng phát tán mã độc |
| Bản kê cũ còn đúng chữ ký bị phát lại để giấu bản vá | Vừa | Bản kê có hạn tối đa 7 ngày; app giữ bản mới nhất từng thấy và từ chối bản cũ hơn (`gate.rs`) |
| Bản kê bị chiếm để khoá app của mọi người | Vừa | Ký bằng khoá do website chính giữ, riêng với khoá ký gói; bản kê không cài được gì, và modal khoá luôn có Xuất dữ liệu |
| App giả mạo tên "TsuLich" trên cửa hàng ngoài | Vừa | Chỉ phát hành qua Google Play + Release GitHub có SHA-256 công bố; website chỉ dẫn tới hai kênh đó |
| Trang web giả `lich-tsumind.com` | Thấp | Chỉ công bố đúng `lich.tsumind.com`; HSTS |

Không có đăng nhập ⇒ không có giả mạo danh tính người dùng.

## 2. T - Sửa đổi (Tampering)

| Đe doạ | Mức | Giảm thiểu |
| --- | --- | --- |
| Bản Google Play lọt mã tự cài gói, hoặc bản gỡ lỗi bị ký nhầm | Vừa | Mã đó chỉ có ở biến thể `tructiep`; `kiem_aab.py` soi manifest và dex của đúng gói sắp ký, mã băm đi qua đầu ra của job (`ARCHITECTURE.md` mục 13) |
| Gói cập nhật bị sửa trên đường truyền | **Cao** | Chỉ HTTPS, kiểm máy chủ ở từng chặng chuyển hướng; chữ ký mô tả gói + SHA-256 + chứng thư ghim kiểm trước khi cài |
| Tệp gói bị tráo giữa lúc kiểm và lúc cài | Vừa | Tệp nằm trong vùng riêng của app; băm lại trên chính luồng ghi vào phiên cài, lệch thì huỷ phiên (`BoCaiDat.kt`) |
| Ép cài bản cũ có lỗ hổng | **Cao** | Lõi từ chối mô tả gói không mới hơn bản đang chạy hoặc khác bản trong bản kê; Kotlin so `versionCode`; Android cũng chặn hạ cấp |
| APK bị sửa rồi ký lại phát tán | Vừa | App so chứng thư ký của chính nó với vân tay ghim lúc dựng, lệch thì hiện "Phiên bản không chính thức". Người sửa APK gỡ được bước này: nó bảo vệ người dùng khỏi bản sửa cẩu thả, không phải chống bẻ khoá |
| Sửa dữ liệu ghi chú trên thiết bị bởi app khác (P11) | Vừa | Lưu trong vùng riêng của app; mã hoá bằng Android Keystore / `EncryptedSharedPreferences` |
| Tệp sao lưu `.tsubak` bị sửa rồi nạp lại (P11) | Vừa | Tệp mang **số phiên bản + tên thuật toán** (crypto-agility, mục 5.2 điểm 6); kiểm toàn vẹn trước khi nạp; từ chối tệp không khớp |
| Phụ thuộc bị chiếm (A5) | **Cao** | Lockfile; ghim phiên bản/SHA; `cargo deny`, `cargo audit`; Dependabot; SBOM; chứng thực nguồn gốc dựng |

## 3. R - Phủ nhận (Repudiation)

Không có giao dịch, không có hành vi nhiều người dùng ⇒ **không áp dụng**. Không ghi nhật ký hành
vi người dùng (ADR-0008: không telemetry).

## 4. I - Lộ thông tin (Information disclosure)

| Đe doạ | Mức | Giảm thiểu |
| --- | --- | --- |
| **Sao lưu đám mây tự động của Android đẩy ghi chú lên Google Drive** (P11) | **Cao** | `android:allowBackup="false"` + loại khỏi Auto Backup. `INSTALL_LOCATIONS.md` yêu cầu tắt sao lưu đám mây - đây đúng là ca đó: người dùng không hề biết ghi chú riêng của mình đã ra khỏi thiết bị |
| Ghi chú lộ qua ảnh chụp màn hình ở màn hình gần đây | Vừa | `FLAG_SECURE` cho màn có nội dung ghi chú (P11) |
| Tệp Xuất dữ liệu nằm ngoài vùng mã hoá | Vừa | Chỉ ghi khi người dùng tự bấm và tự chọn nơi lưu; trang quyền riêng tư nói rõ tệp không mã hoá |
| Ghi dữ liệu D2 ra log | Vừa | `MUST NOT` ghi nội dung ghi chú ra log; cấm `print`/`debugPrint` nội dung; cổng clean codebase chặn |
| Rò qua mạng | Thấp | Chỉ gửi tên app, phiên bản, kênh; User-Agent đặt cố định để không lộ đời máy. Không có đích đến nào ngoài E1-E5 đã khai; cổng `check-network-egress.sh` chặn đích lạ |
| Website đặt cookie/theo dõi | Thấp | Không analytics bên thứ ba, không cookie, không phông chữ từ CDN ngoài |

## 5. D - Từ chối dịch vụ (Denial of service)

| Đe doạ | Mức | Giảm thiểu |
| --- | --- | --- |
| Dữ liệu cục bộ hỏng làm app crash khi mở | Vừa | Lõi Rust `#![forbid(unsafe_code)]`; đọc dữ liệu hỏng trả `Result`, **không** panic; test với tệp hỏng |
| Năm/ngày ngoài dải hỗ trợ gây treo hoặc sai | Vừa | Dải hỗ trợ **1900-2100** khai rõ; ngoài dải trả lỗi tường minh, không tính bừa |
| Tệp `.tsubak` cố tình dựng méo (P11) | Vừa | **Fuzz** bộ phân tích định dạng bằng `cargo-fuzz` (mục 5.2 điểm 2 `MUST`) |

Không có máy chủ ⇒ không có DoS phía dịch vụ.

## 6. E - Leo thang đặc quyền (Elevation of privilege)

| Đe doạ | Mức | Giảm thiểu |
| --- | --- | --- |
| **Plugin Flutter tự chèn quyền vào manifest** (vd. `FOREGROUND_SERVICE`) | **Cao** | Kiểm manifest **đã gộp** (`merged_manifests/` hoặc `aapt dump permissions`) trước phát hành; quyền không dùng ⇒ gỡ bằng `tools:node="remove"`, ghi lý do vào `ARCHITECTURE.md`. Đây là bẫy đã gặp thật, `LANGUAGE_SELECTION.md` 5.4 điểm 4 |
| Deep link `tsulich://` dẫn tới hành vi ngoài ý muốn | Vừa | Kiểm tham số bằng lược đồ; danh sách trắng hành động; không bao giờ nhận đường dẫn tệp tuỳ ý từ deep link |
| Mở liên kết ra ngoài app | Thấp | Modal xác nhận + danh sách trắng URL (`PRODUCT_POLICY.md` 3.9) |

**Quyền Android:** `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED` (nhắc việc; quyền đầu còn để báo "chạm để mở lại" sau cập nhật), `INTERNET` (kiểm
phiên bản, tải gói) và `REQUEST_INSTALL_PACKAGES` (cài gói đã kiểm, chỉ kênh tải trực tiếp). **Không** xin quyền lịch hệ thống, danh bạ, vị trí, bộ nhớ.

## 7. Điều đã quyết để giảm đe doạ từ gốc

1. **Không tài khoản, không máy chủ, không telemetry** (ADR-0008) - xoá sạch cả lớp đe doạ phía
   dịch vụ, rò dữ liệu hàng loạt và lạm quyền quản trị.
2. **Lõi Rust không `unsafe`, không I/O** - lỗi quản lý bộ nhớ, loại lỗ hổng nghiêm trọng nhất
   trong phần mềm hệ thống, không thể xảy ra ở lớp tính toán.
3. **Dải năm hữu hạn, khai rõ** - không có đầu vào vô hạn cho thuật toán thiên văn.
4. **Định dạng tệp mang số phiên bản + tên thuật toán** - đổi thuật toán mật mã về sau không làm vỡ
   dữ liệu cũ, và theo dõi được mật mã hậu lượng tử (ML-KEM/ML-DSA) khi thư viện Rust ổn định.

## 8. Cảnh báo quét mã đang mở, có lý do

Các cảnh báo Scorecard mức cao đang mở quá 7 ngày, đối chiếu 25/12/2026. Không cảnh báo nào sửa bằng mã được:

| Cảnh báo | Vì sao còn mở | Khi nào hết |
| --- | --- | --- |
| `MaintainedID` | Scorecard chấm 0 cho repo dưới 90 ngày tuổi; repo tạo 13/12/2026 | sau 13/03/2027 |
| `BinaryArtifactsID` | `gradle-wrapper.jar` nằm trong repo có chủ đích: CI chạy thẳng `./gradlew`. `scripts/check-gradle-wrapper.sh` trong CI so checksum với bản Gradle công bố | còn mở chừng nào còn commit wrapper |
| `BranchProtectionID` | Scorecard chấm 8/10 vì `main` chỉ đòi một người duyệt và không đòi code owner. Repo có một chủ sở hữu; ruleset vẫn bắt PR, người duyệt khác người đẩy cuối và mọi check xanh | khi có thêm người bảo trì |
