# Nhật ký thay đổi

Theo `.standards/docs/VERSIONING.md` mục 3. Ngày ghi dạng DD/MM/YYYY.

## [Chưa phát hành]

## [26.12.2501-beta.1] - 25/12/2026

### Thêm

- Chuẩn bị bản cho Google Play: bản này cập nhật qua Google Play, không có quyền cài ứng dụng.

## [26.12.2305] - 23/12/2026

Bản chính thức đầu tiên của app Android.

### Thêm

- Màn "Giấy phép phần mềm" trong Cài đặt: TsuLich và mọi thư viện bên thứ ba.
- Website có trang Tải về, kèm mã SHA-256 và cách kiểm tệp trước khi cài.

### Đổi

- Giấy phép chuyển từ MIT sang AGPL-3.0-only. Các bản tới hết `26.12.2304-beta.1` vẫn theo MIT.

## [26.12.2304-beta.1] - 23/12/2026

### Đổi

- Bản để thử cập nhật từ `26.12.2303-beta.1`. Thông báo "chạm để mở lại" chỉ hiện khi bạn cho phép TsuLich gửi
  thông báo, và có tác dụng từ lần cập nhật kế tiếp sau `26.12.2303-beta.1`.

## [26.12.2303-beta.1] - 23/12/2026

### Sửa

- Cập nhật xong app không tự mở lại trên nhiều máy mà cũng không báo gì. Nay app xin quyền thông báo lúc bấm
  cập nhật, và cài xong có thông báo để chạm mở lại.

## [26.12.2302-beta.1] - 23/12/2026

### Đổi

- Bản để thử cập nhật ngay trong app từ `26.12.2301-beta.1`; lịch và các tính năng khác không đổi.
- Gói cài được đối chiếu thêm một lượt trước khi ký và trước khi công bố.

## [26.12.2301-beta.1] - 23/12/2026

### Sửa

- Bản dựng CI của app không chạy được vì một GitHub Action bị ghim nhầm sang mã của action khác.
- Cổng chuỗi cung ứng `cargo-deny` báo đỏ ở hai chỗ không phải lỗi thật: ba crate nội bộ của
  workspace (không phát hành) bị coi là phụ thuộc thả nổi, và hai bản `syn` cùng tồn tại do một
  phụ thuộc thượng nguồn còn ghim bản cũ.
- Lời nhắc hiện sai: khi báo thức nổ, app lấy mốc **kế tiếp** thay vì mốc vừa đến hạn, nên người
  dùng sẽ đọc "rằm tháng 12" vào đúng hôm trước rằm tháng 11.
- Widget hiện một ô trắng trơn trong bộ chọn widget, và mang tên app thay vì tên widget.
- Tên ngày lễ trong ô lịch tháng bị cắt mất phần sau mà không có dấu ba chấm, nên
  "Ngày thành lập Quân đội nhân dân Việt Nam" hiện ra đúng một chữ "Ngày" như thể đó là tên thật.
  Giờ hiện một dòng kèm dấu ba chấm; bấm vào ô là thấy đủ tên ở thẻ chi tiết ngày.
- App Android sập ngay khi mở phần lịch: bản dựng thiếu thư viện lõi lịch nên lần tra ngày đầu tiên
  không có gì để gọi. Bản dựng giờ đã mang lõi cho mọi kiến trúc máy mà app chạy được.

### Đổi

- App có thêm hai quyền: mạng (kiểm bản mới, tải gói cập nhật) và cài bản cập nhật. Chính sách quyền
  riêng tư nói rõ app gửi gì khi kiểm bản mới, và khi nào kiểm.
- Website không còn dẫn tới GitHub: giấy phép MIT đọc ngay trên trang, báo lỗ hổng gửi qua email.
- Ảnh app trên website và hồ sơ cửa hàng chụp lại theo màu nhấn đỏ thắm hiện tại.
- Chính sách quyền riêng tư nói rõ **hai quyền** mà app xin và vì sao: hiện thông báo (cho phần
  nhắc việc) và chạy sau khi khởi động lại máy (để đặt lại lời nhắc). Cả hai đều không đọc dữ liệu
  của người dùng.

### Thêm

- **Cập nhật ngay trong app**: có bản mới thì app báo, bấm một lần là tải, kiểm chữ ký và cài; ghi chú,
  cài đặt và cả chữ đang gõ dở được giữ nguyên. Màn hình yêu cầu cập nhật luôn có nút Xuất dữ liệu.
- Huy hiệu vàng hoặc đỏ cạnh số phiên bản trong Cài đặt khi bản đang dùng đã cũ.
- App nhận ra khi chính nó đã bị sửa và ký lại, và chỉ đường tải bản chính thức.
- Mã nguồn mở, giấy phép MIT. Nhánh chính
  được bảo vệ: mọi thay đổi đi qua pull request có người duyệt và tám cổng kiểm tự động.
- Cổng chặn wrapper Gradle không phải bản chính thức (`scripts/check-gradle-wrapper.sh`).
- Cổng chặn ghim sai GitHub Action (`scripts/check-action-pins.sh`): mọi action phải ghim bằng mã
  commit 40 ký tự **và** mã đó phải có thật trong kho của chính action. Lỗi dạng này trước đây chỉ
  lộ ra ở lượt chạy CI đầu tiên.
- **Widget màn hình chính**: ô lịch hôm nay có ngày dương, ngày âm, can chi và tên ngày lễ, đổi
  theo nền sáng hoặc tối của máy. Bấm vào mở app. Widget không tự đoán ngày âm: hết quãng dữ liệu
  mà app ghi sẵn thì nó nhắc mở app một lần.
- **Nhắc việc tại chỗ**: báo trước ngày mùng 1, ngày rằm và ngày lễ Việt Nam, chọn được báo trước
  mấy ngày và giờ nhắc. Lời nhắc tính trong máy, không tài khoản, không gửi gì ra ngoài; app xin
  quyền thông báo đúng lúc người dùng bật tính năng chứ không xin lúc khởi động.
- **Icon app Android** sinh từ cùng bản gốc dấu hiệu: bộ adaptive (lớp trước, lớp đơn sắc cho icon
  theo chủ đề của Android 13+), bộ legacy và bộ launcher tròn, đủ năm mật độ điểm ảnh. Vùng an toàn
  đo bằng máy chứ không nhân hằng số đoán.
- **Phông tự lưu trữ** Be Vietnam Pro cho website (nét 400/500/600/700, subset latin và tiếng
  Việt), kèm phông dự phòng khớp metric nên chữ không đổi bề rộng lúc phông thật tới, và kèm nguyên
  văn giấy phép OFL 1.1.
- **Ảnh hồ sơ Google Play**: ảnh nổi bật 1024x500 và icon 512x512 (`scripts/sinh-anh-cua-hang.py`).
- Website có **trang nhật ký phiên bản** `/nhat-ky`, dựng thẳng từ `CHANGELOG.md` lúc build nên
  không có bản nội dung thứ hai phải cập nhật tay.
- Website có **ảnh chụp thật của app Android đang chạy**: bốn khối tính năng xếp so le chữ - ảnh và
  ba ảnh ở khối nền tảng, đều có bản nền sáng và nền tối đổi theo giao diện của máy. Bộ ảnh gốc ở
  `assets/store/android/` dùng lại được cho hồ sơ Google Play.
- **Dấu hiệu nhận diện TsuLich** "ô lịch khuyết trăng" và bộ tài sản bắt buộc của website
  (`favicon.ico` bảy lớp, `favicon-96x96.png`, `apple-touch-icon.png`, `og-image.png` mới), sinh từ
  một bản gốc bằng `scripts/sinh-tai-san-nhan-dien.py`.
- **Màu bản sắc đỏ thắm** cho website, app Android và widget, kèm biến thể nền tối; tách khỏi màu báo
  lỗi. Trước đó app còn mang màu xanh chung của hệ.
- Hai cổng kiểm mới trong CI: `scripts/check-brand-assets.py` (đọc phần đầu tệp, bắt được cả
  `favicon.ico` là ảnh 256 đổi đuôi) và `check-logo-nen.py` của bộ quy ước.
- `scripts/build-web-images.py`: sinh ảnh website từ ảnh chụp gốc (WebP kèm PNG dự phòng, một cỡ
  540 cho màn hình 2x).
- Cổng chặn tên thư viện lõi (`scripts/check-ffi-lib-name.sh`): đối chiếu bốn nơi khai tên và trả
  lời trong một giây, thay vì chỉ lộ ra sau một lượt dựng APK.
- App Android `apps/mobile/` (Flutter 3.50.2 + Dart `strict`): khung năm tab (hôm nay, lịch tháng,
  năm, đổi ngày, cài đặt), lưới lịch bảy cột, thẻ chi tiết ngày, tóm tắt năm âm kèm 24 tiết khí.
  Một locale `vi` duy nhất. Tab dựng chậm để giữ ngân sách khởi động nguội.
- Cầu nối `flutter_rust_bridge` (`crates/tsulich-ffi/`) và script sinh lại cầu nối có cổng kiểm ba
  phiên bản phải khớp nhau (`scripts/build-ffi-bridge.sh`).
- Token giao diện sinh từ `.standards/tokens` thành mã Dart (`scripts/build-flutter-tokens.py`), kèm
  cổng chặn trôi.
- Cổng rà quyền Android trên manifest đã gộp (`scripts/check-android-permissions.sh`), danh sách
  quyền cho phép rỗng.
- Website `lich.tsumind.com` (`apps/web/`): Astro + TypeScript `strict`, 6 trang, lịch tháng dựng
  sẵn thành HTML tĩnh nên khung hình đầu không cần JavaScript; đổi ngày hai chiều và chuyển tháng
  bằng lõi WebAssembly nạp theo nhu cầu.
- Cầu nối WebAssembly `crates/tsulich-wasm` và hai script dựng
  (`scripts/build-wasm.sh`, `scripts/build-web-data.sh`), đều ghim phiên bản và checksum công cụ.
- Cổng ngân sách website `apps/web/scripts/kiem-ngan-sach.mjs`: JS ban đầu, mã nội dòng, phần nạp
  chậm của lõi.
- Bốn workflow CI (Rust, quy ước, bảo mật, CodeQL), `deny.toml`, `dependabot.yml`, mẫu pull
  request, `CONTRIBUTING.md` và `network-egress.json` khai đường mạng theo ADR-0008.
- Can chi năm, tháng, ngày, giờ; 24 tiết khí; ngày lễ Việt Nam; giờ hoàng đạo.
- Biên API cho app Flutter và website (`crates/tsulich-core/src/api.rs`): kiểu dữ liệu phẳng,
  chặn panic bằng `catch_unwind`, tên đã kiểm không trùng từ khoá Dart bằng test quét mã nguồn.
- Example `panic_qua_bien_api` để CI chứng minh lớp chặn panic còn hoạt động.
- Lõi lịch Rust `crates/tsulich-core`: chuyển đổi âm - dương, tháng nhuận, Đông chí,
  thứ trong tuần. Thuật toán Meeus 1998 (chương 49 cho kỳ Sóc, chương 25 cho kinh độ
  mặt trời), có tính ΔT, múi giờ truyền từ ngoài vào (`TimeZoneRule`).
- Bộ dữ liệu đối chiếu lịch âm 1900-2100 (`crates/tsulich-core/tests/doi-chieu/`) và
  bốn tầng kiểm: bảng dữ liệu, thuật toán cài đặt độc lập (đối chiếu từng ngày trên
  73 412 ngày), mốc lịch đã công bố (Tết 1960-2030, ba năm lịch Việt khác lịch
  Trung Quốc), và phép đo độ bền trước sai số của chính thuật toán.
- Workspace Cargo ở gốc repo, bộ công cụ Rust ghim ở `rust-toolchain.toml`,
  `panic = "unwind"` cho bản phát hành (`TESTING_QUALITY.md` mục 5).
- Khởi tạo dự án theo bộ quy ước TsuMIND `v13.79.0`: cấu trúc hình trạng B,
  `docs/ARCHITECTURE.md`, `docs/THREAT_MODEL.md`, `docs/PLAN.md` (P0-P11).
- Chốt định danh sản phẩm: `TsuLich`, `com.tsumind.tsulich`, `lich.tsumind.com`.
