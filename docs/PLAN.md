# KẾ HOẠCH TsuLich

Mỗi Phase là **một phiên agent**: mở phiên → đọc `logs/STATE.md` + phiếu bàn giao mới nhất trong
`logs/handover/` → làm → cập nhật STATE + viết phiếu → đóng phiên. Chia như vậy để một phiên không
phải nạp lại ngữ cảnh của phase khác.

Thứ tự bám ADR-0009: **website trước Android**. Không đảo.

## Bảng phase

| Phase | Việc | Phụ thuộc | Nghiệm thu |
| --- | --- | --- | --- |
| **P0** ✅ | Chốt định danh, khởi tạo khung repo, `ARCHITECTURE.md`, `PLAN.md`, `THREAT_MODEL.md`, đồng bộ `.standards/` | - | Xong 11/12/2026 |
| **P1** ✅ | Lõi Rust `tsulich-core`: âm↔dương, tháng nhuận, Đông chí. **Bộ dữ liệu đối chiếu 1900-2100** | P0 | Xong 11/12/2026: 54 test xanh (debug + release), 201/201 năm khớp bảng đối chiếu, 73 412 ngày khớp thuật toán cài đặt độc lập, `clippy --all-targets -D warnings` sạch, dựng được cho `wasm32` và Android |
| **P2** ✅ | Can chi, tiết khí, ngày lễ VN, giờ hoàng đạo. API FFI đặt tên không trùng từ khoá Dart | P1 | Xong 11/12/2026: 94 test xanh (debug + release); test quét mã nguồn biên API, không tên nào trùng 66 từ khoá Dart 3; example `panic_qua_bien_api` thoát 0 ở bản release |
| **P3** ✅ | Repo GitHub `tsumind-org/app-lich` + CI + cổng kiểm + bảo mật repo | P0 | 11/12/2026 phần tệp xong. 13/12/2026 **phần GitHub xong**: repo công khai `tsumind-org/app-lich`, `main` đã đẩy, Dependabot + Secret Scanning + Push Protection bật, ruleset `protect-default-branch` áp đúng mẫu ADR-0011 (0 bypass, 1 người duyệt, người duyệt khác người push cuối, chỉ squash, 8 status check). Lượt CI đầu tiên lộ **6 lỗi** chỉ tồn tại trên runner, đã sửa hết qua PR #4 và thêm 3 cổng mới |
| **P4** 🔸 | Website `lich.tsumind.com`: Astro + lõi WASM, xem lịch ngay trang chủ, có hình/video giới thiệu | P2 (phần dựng); P3 cho deploy | 11/12/2026 **dựng xong**: 6 trang, JS ban đầu **2,0 KB** gzip (ngân sách 170 KB), lõi wasm 28,5 KB nạp theo nhu cầu, `astro check` 0 lỗi, cổng ngân sách + cổng nền tảng đạt. 14/12/2026 **đã lên sóng ở đúng `https://lich.tsumind.com`** và đo xong LCP/CLS trên chính tên miền đó bằng Lighthouse 13.8.0, mỗi dạng 3 lượt lấy trung vị: máy tính **LCP 333 ms / CLS 0 / điểm 100**, di động **LCP 1 161 ms / CLS 0 / điểm 100** - cả hai đạt ngưỡng Core Web Vitals (LCP ≤ 2 500 ms, CLS ≤ 0,1) với biên rộng. Chín trang và tài nguyên đều 200, chứng thư TLS hợp lệ, đủ bộ header bảo mật. **Còn mở duy nhất**: video giới thiệu 30-90 giây (máy dựng không có `ffmpeg` để xuất WebM cạnh MP4) |
| **P4c** ✅ | Hoàn thiện website: ảnh chụp app thật, trang nhật ký phiên bản, bản sắc màu, dấu hiệu nhận diện | P6 (cần app chạy được) | 12/12/2026 **xong**: 7 trang (thêm `/nhat-ky` dựng từ `CHANGELOG.md`), 10 ảnh chụp thật từ app đang chạy (4 khối tính năng so le chữ - ảnh, 3 ảnh khối nền tảng, có bản sáng và tối), lớp bản sắc đỏ Tết, bộ tài sản nhận diện đủ `BRAND_ASSETS.md` mục 12.1 kèm hai cổng CI mới. JS ban đầu vẫn **2,0 KB** gzip |
| **P5** ✅ | App Flutter: khung, i18n một locale `vi`, điều hướng, màn lịch tháng | P2 | 11/12/2026 **dựng xong**: `flutter analyze --fatal-infos` **sạch**, **35 test** Flutter xanh, cầu nối `flutter_rust_bridge` sinh được, cổng quyền Android đã thử âm. 11/12/2026 **đã chạy trên giả lập** (Android 36 x86_64): cả năm tab dựng đúng, lõi Rust trả dữ liệu thật, `logcat` sạch. Giấy phép SDK và quyền `kvm` chủ dự án đã cấp |
| **P6** ✅ | App: màn ngày/tuần/năm, widget màn hình chính, nhắc việc tại chỗ, cài đặt | P5 | 11/12/2026 **màn ngày và màn năm xong** (50 test Flutter xanh, `analyze --fatal-infos` sạch, khung đổi sang dựng chậm để giữ ngân sách khởi động). 13/12/2026 **xong nốt**: widget màn hình chính (ô lịch hôm nay, đổi theo nền sáng/tối, không tự đoán ngày âm khi hết dữ liệu) và nhắc việc tại chỗ (mùng 1, rằm, ngày lễ; `setWindow` nên **không** xin `SCHEDULE_EXACT_ALARM`). **66 test** Flutter xanh, `analyze --fatal-infos` sạch |
| **P6b** | Gói `tsumind_ui` dùng chung của hệ | P6 | Cân nhắc sau khi app có đủ màn: gói hiện chủ yếu là huy hiệu Pro và tài khoản, hai thứ TsuLich không có (ADR-0030, ADR-0008) |
| **P7** ✅ | Tài sản nhận diện: logo, favicon, icon maskable, ảnh chụp cửa hàng, **phông tự lưu trữ**, **lớp bản sắc `tokens/products/tsulich.json`** | P5 | 12/12/2026 **phần website xong** (làm trong P4c): chủ dự án chọn dấu hiệu D2 và màu M1 qua tệp HTML mẫu; `favicon.ico` 7 lớp, `favicon-96x96`, `apple-touch-icon`, `og-image` mới, bản gốc ở `assets/brand/`; `check-logo-nen.py` và `check-brand-assets.py` xanh trong CI. 12/12/2026 **xong nốt**: bộ icon app Android (adaptive + đơn sắc + legacy + tròn, 5 mật độ, vùng an toàn đo bằng máy), phông tự lưu trữ Be Vietnam Pro kèm giấy phép OFL, ảnh nổi bật 1024x500 và icon 512 cho Google Play. 22/12/2026 **đã áp lớp bản sắc chính thức** cho web, app, widget (`HD-0240`). **Còn lại**: chụp lại ảnh app (`logs/STATE.md` 👤 30). Dấu hiệu giữ đỏ Tết, chủ dự án chốt 22/12/2026 |
| **P8** ✅ | **Kiểm trên thiết bị Android thật qua adb** + rà manifest đã gộp + đo ngân sách | P6 | 11/12/2026 phần giả lập (Android 36 x86_64). **18/12/2026 xong trên máy thật**: Samsung Galaxy M32 5G (SM-M325FV, Android 13 / SDK 33), bản **release** dựng từ `main`. Phủ **cả hai nhánh ARM** của lõi: `arm64-v8a` (tiến trình `zygote64`) và `armeabi-v7a` (tiến trình `zygote` 32-bit); cả hai trả đúng dữ liệu lõi trên Linux cho 18/12/2026 và bốn mốc biên (Tết 1968, Tết 1985, 31/01/1900, 31/12/2100); ngày ngoài dải báo lỗi chứ không sập; `logcat` 0 lỗi nạp thư viện, 0 ngoại lệ. **Khởi động nguội** (`am start -W -S`, 10 lượt): trung vị **~600 ms** arm64, **~655 ms** v7a; lần đầu sau khi cài 968-1 026 ms - **ĐẠT** ≤ 1,5 s. **APK** 21,6 / 19,2 / 23,0 MB - **ĐẠT** ≤ 25 MB. Manifest đã gộp: 3 quyền, đạt. Máy thật lộ một lỗi giả lập không thấy - ô lịch tháng cắt chữ tên ngày lễ - đã sửa cùng PR, xem `docs/ARCHITECTURE.md` mục 11.9 điểm 5. **Không** phủ `relaunch.device_check` của P9: máy là Android 13, mốc đòi 15+ |
| **P9** 🔸 | Ký, đóng gói, bản kê phiên bản, cập nhật một chạm, cổng egress | P8 | 23/12/2026 **phần app xong**: cổng phiên bản, cập nhật một chạm, hai khoá ký; nghiệm thu trên Android 16 ở `ARCHITECTURE.md` mục 12.7. **Bản chính thức đầu tiên `26.12.2305` đã công bố**, bản kê đã nâng, `/tai-ve` có nút tải. **Còn**: thử bản chính thức trên điện thoại thật (24/12/2026, cần chủ dự án nối máy) |
| **P10** 🔸 | Hồ sơ pháp lý `/privacy`, `/terms`; nộp Google Play Console. Biến thể `play` | P9 | 25/12/2026 **phần mã xong** (PR #69): hai biến thể `tructiep` và `play`, gói `.aab` ký ở workflow phát hành (`ARCHITECTURE.md` mục 13). **Còn**, chi tiết ở "Phase P10b" bên dưới |
| **P11** ✅ | Sổ tay ghi chú đầy đủ (chủ dự án chốt làm sau lõi lịch) | P10 trên giấy, thực tế **không phụ thuộc** | 15/12/2026 **xong**: ghi chú D2 mã hoá bằng AES-256-GCM với khoá trong Android Keystore (tự bọc, không thêm phụ thuộc nào); lời nhắc người dùng tự đặt lặp theo **cả âm lẫn dương lịch**, ba bẫy lịch đều có test riêng; chấm ghi chú trên lưới lịch tháng kèm nhãn đọc màn hình. **104 test** Flutter xanh, `analyze --fatal-infos` sạch. Kiểm trên giả lập: tệp `so_tay.bin` 0600 không chứa chữ người dùng gõ, quét cả thư mục riêng cũng không thấy, khởi động lại thì ghi chú trở lại đúng, và **một lời nhắc đã nổ thật** với `vis=PRIVATE`. Chính sách quyền riêng tư và hồ sơ Data safety đã sửa: vẫn khai "không thu thập" (ghi chú không rời thiết bị) nhưng nói rõ **có** sổ tay và sổ tay **được mã hoá** |

## Phase P10b - ⏰ Play Console (sau 25/12/2026)

Quy trình ở `STORE_SUBMISSION.md` mục 4.1.1. Chủ dự án cho phép điền hồ sơ từ 25/12/2026.

- [x] `https://tsumind.com/privacy/tsulich` trả 200 (phiếu `XD-0099`, repo website chính): 25/12/2026.
- [x] Bản Play trỏ liên kết Quyền riêng tư sang địa chỉ trên, vì menu của `lich.tsumind.com` có trang Tải về.
- [x] Một lượt phát hành **bản thử** sau khi biến thể `play` vào `main`: `v26.12.2501-beta.1`, lượt `51698563722`. Gói ở artifact
  `google-play` của lượt đó.
- [x] Đối chiếu `docs/store/google-play.md` với trang chính sách của Google: 25/12/2026, mục 9 của tệp đó.
- [x] Tạo app và điền hồ sơ: 25/12/2026, `logs/store/google-play.md`.
- [x] Điền địa chỉ quyền riêng tư, lưu chính thức tờ An toàn dữ liệu: 25/12/2026.
- [x] Play App Signing bằng **khoá có sẵn**, trước lần tải gói đầu tiên: 25/12/2026, vân tay đã đối chiếu.
- [ ] Thử kín với ít nhất 12 người trong 14 ngày liên tục, rồi xin phát hành chính thức. 👤 đưa danh sách khoảng tháng 02/2027.
- [ ] Bản đã duyệt: nâng kênh `play` trong bản kê, thêm `play` vào `channels` của `app-integrity.json`.

> **Ghi chú về thứ tự P10 và P11**: bảng ban đầu đặt P11 phụ thuộc P10. Thực tế P11 **không**
> phụ thuộc P10 về kỹ thuật, và P10 lại chặn sau P9 (ký) vốn chờ khoá ký ngoài phạm vi agent.
> Làm P11 trước là đúng: nó là phase lớn duy nhất không chờ ai, và nó **đổi nội dung hồ sơ P10**
> (Data safety phải khai có ghi chú được mã hoá), nên làm sau P10 sẽ phải sửa lại hồ sơ vừa nộp.

Rủi ro thiên văn còn mở sau P1 (hai năm mong manh ở biên sai số, hai ngày biên không quyết được
bằng thuật toán, và việc rà với bản lịch in): `docs/ARCHITECTURE.md` mục 5.3 - 5.5. `MUST` xử lý
trước P9 (ký, đóng gói).

Ngân sách bắt buộc của mọi phase có mã app: khởi động nguội ≤ 1,5 giây, APK ≤ 25 MB mỗi ABI.

## Điểm chặn đang mở - cần chủ dự án quyết trước P3

ADR-0011 bắt buộc **1 người duyệt** trên nhánh mặc định của **mọi** repo, 0 bypass, và **người duyệt
phải khác người push cuối**. Trên máy này hiện chỉ có **một** tài khoản hoạt động
(`nguyentrangtinhsu`); `tsumind-tsudev` chưa đăng nhập. Với một tài khoản, PR không thể gộp vào
`main` - không token nào vượt được, vì đây là ràng buộc của chính GitHub ruleset.

Ba hướng, chủ dự án chọn một:

1. **Cấp token `tsumind-tsudev`** (đẩy/PR) và giữ `nguyentrangtinhsu` làm người duyệt - đúng ADR-0032
   và ADR-0011. Đây là hướng bộ quy ước thiết kế sẵn.
2. **Chủ dự án tự duyệt tay** PR đầu trên web, agent làm phần còn lại.
3. **Chưa bật ruleset** cho repo mới tới khi có tài khoản thứ hai - trái ADR-0011, cần chủ dự án
   duyệt ngoại lệ ghi vào ADR.

P1, P2 và P5 **không** phụ thuộc điểm chặn này; làm được ngay.

## Kế hoạch huy hiệu (ADR-0012)

> Khuôn bảng theo `CERTIFICATION.md` mục 3.

| Mã | Huy hiệu | Trạng thái | Hồ sơ | Hạn | Người làm |
| --- | --- | --- | --- | --- | --- |
| C1 | OpenSSF Best Practices | **soạn xong 13/12/2026, chờ 👤 nộp** - 67 tiêu chí: 61 Met, 4 N/A, 2 Unmet (cả hai đều SUGGESTED, không chặn `passing`). Ba điều kiện trước khi nộp đã xong trong cùng phiên: repo công khai, mục tiếng Anh ở `README`/`CONTRIBUTING`/`SECURITY`, và **Private Vulnerability Reporting đã bật**. 👤 chỉ cần đăng nhập bestpractices.dev bằng `tsumind-dev`, thêm dự án, rồi điền theo tệp JSON | `docs/certification/openssf-best-practices.{md,json}` | trước P9 | agent soạn + điền, 👤 đăng nhập |
| C2 | OpenSSF Scorecard | **đã bật** 13/12/2026 - `.github/workflows/scorecard.yml`, chạy hằng tuần, công khai điểm qua OIDC. Điểm đầu tiên: **6,9/10** (đo 13/12/2026 trên `49b4d92`). Ba mục kéo điểm xuống là **Maintained 0** (repo mới dưới 90 ngày, tự khỏi theo thời gian), **CII-Best-Practices 0** (tự khỏi khi C1 được cấp) và **Code-Review 1/10** (mới 3 PR có người duyệt trên mẫu 30, tự khỏi khi repo tích đủ PR). Không mục nào đòi sửa mã | tab Security + scorecard.dev | đích >= 7 | agent |
| C3 | Chữ ký + chứng thực bản phát hành | khoá ký đã tạo 23/12/2026 theo uỷ quyền của chủ dự án; `v26.12.2305` công bố 23/12/2026, chữ ký và chứng thực nguồn gốc đã kiểm lại | `docs/ARCHITECTURE.md` mục 12.2 | P9 | agent dựng CI |
| C8 | Google Play - Data safety, IARC | **đã soạn** - từng trường có nguồn trong repo | `docs/store/google-play.md` | P10 | agent soạn, 👤 nộp |
| C9 | Search Console + Bing (Domain `tsumind.com`) | **phần của repo sản phẩm XONG 15/12/2026** - đối chiếu từng dòng `CERTIFICATION.md` mục 2.2 điểm 2 trên bản đang chạy, 12/12 yêu cầu đạt. Hai phần còn lại (xác minh thuộc tính Domain bằng bản ghi TXT, và nộp sitemap) `MUST NOT` làm ở repo này: mục 2.2 điểm 1 cấm repo sản phẩm thêm thẻ xác minh riêng, và máy không có khoá nào ghi được DNS. Phiếu `WEB-TP4ZN` đã gửi | `docs/certification/search-console-bing.md` | phần repo: xong | phiên điều phối xác minh + nộp |
| C10 | Nhãn hiệu | không áp dụng: có phí (nguyên tắc chi phí 0) | - | - | - |
| C11 | Quyền tác giả | không áp dụng: có phí (nguyên tắc chi phí 0) | - | - | - |

Bảng cũ (giữ để đối chiếu khi nào đủ điều kiện):

| Huy hiệu / chứng nhận | Khi nào đủ điều kiện | Phase |
| --- | --- | --- |
| OpenSSF Best Practices (passing) | Sau P3: có CI, test, `SECURITY.md`, giấy phép | P3 |
| OpenSSF Scorecard | Sau P3: repo public có workflow | P3 |
| Google Play - Data safety | P10: khai "không thu thập dữ liệu" (đúng thật, ADR-0008) | P10 |
| Play - Teacher Approved / hạng tuổi | P10: app không quảng cáo, không mua bán | P10 |
| Bản quyền tác giả phần mềm (Cục Bản quyền) | Sau khi phát hành bản đầu | Sau P10 |

Hồ sơ bằng chứng đặt tại `docs/certification/`. Trả lời biểu mẫu **trung thực, có bằng chứng** -
không khai "có" cho điều chưa làm.
