# Chính sách bảo mật - TsuLich

> Chính sách của **repo này** (`tsumind-org/app-lich`, sản phẩm TsuLich).
> Chính sách chung của hệ sinh thái TsuMIND: [`.standards/SECURITY.md`](.standards/SECURITY.md).
> Yêu cầu kỹ thuật chi tiết: [`.standards/docs/SECURITY_BASELINE.md`](.standards/docs/SECURITY_BASELINE.md).
> Mô hình đe doạ của chính sản phẩm: [`docs/THREAT_MODEL.md`](docs/THREAT_MODEL.md).

## 1. Phạm vi

Repo chứa **mã nguồn sản phẩm** TsuLich: lõi lịch Rust (`crates/`), app Android Flutter
(`apps/mobile/`), website `lich.tsumind.com` (`apps/web/`), tài sản nhận diện và kịch bản dựng.

Repo **không chứa** secret, khoá ký, hay dữ liệu cá nhân. Token triển khai production nằm trong
GitHub Environment `production`, không nằm trong repo và không nằm trên máy của ai
([ADR-0003](.standards/docs/adr/0003-pham-vi-token-theo-tai-khoan-nhom-quyen.md) mục 4.1). Nếu bạn tìm thấy bất kỳ secret nào trong repo này, kể
cả trong lịch sử git, đó là **sự cố**: báo ngay theo mục 3.

Đặc điểm đáng biết khi đánh giá rủi ro, cả ba đều kiểm được trong mã:

- App **không có tài khoản, không telemetry, không báo lỗi qua mạng**. App chỉ gọi mạng cho hai
  việc: đọc bản kê phiên bản đã ký và tải gói cập nhật đã ký. Đường mạng được phép khai ở [`network-egress.json`](network-egress.json) và có cổng CI kiểm.
- Mọi phép tính lịch chạy **trong thiết bị**; dữ liệu không rời máy người dùng, trừ khi chính họ
  xuất ra tệp.
- App xin đúng **bốn** quyền Android (hiện thông báo, chạy lại sau khi khởi động máy, mạng, cài bản
  cập nhật), có cổng CI chặn quyền thừa.
- Bản cập nhật chỉ được cài khi qua đủ năm lớp: chữ ký Ed25519 của bản kê, chữ ký Ed25519 của mô tả
  gói, SHA-256, chứng thư ký APK đã ghim, và không hạ cấp
  ([`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) mục 12).

## 2. Phiên bản được hỗ trợ

| Phiên bản TsuLich | Trạng thái | Nhận cập nhật bảo mật |
| --- | --- | --- |
| `main` (chưa phát hành) | Đang phát triển | Có - vá thẳng trên `main` |
| Bản phát hành | Chưa có bản nào | - |

Khi có bản phát hành đầu tiên, chỉ **bản mới nhất** nhận cập nhật bảo mật. Người dùng app Android
nhận bản vá qua kênh phát hành (Google Play hoặc trang Releases của repo này).

## 3. Báo cáo lỗ hổng

**KHÔNG mở Issue công khai cho lỗ hổng bảo mật.**

1. Ưu tiên: **GitHub Private Vulnerability Reporting** tại
   https://github.com/tsumind-org/app-lich/security/advisories/new - kênh riêng tư, miễn phí, đã
   bật cho repo này.
2. Nếu không dùng được kênh trên: gửi thư tới địa chỉ liên hệ công bố tại https://tsumind.com,
   tiêu đề bắt đầu bằng `[SECURITY] app-lich`.

Trong báo cáo xin ghi rõ: thành phần bị ảnh hưởng (lõi, app, hay website), phiên bản hoặc mã
commit, bước tái hiện, tác động đánh giá được, và (nếu có) bản vá đề xuất. **Không đính kèm secret
thật** - hãy che bớt trước khi gửi.

**Sai ngày âm không phải lỗ hổng bảo mật.** Một ngày hiển thị sai là lỗi chức năng nghiêm trọng
nhưng công khai được: mở Issue thường theo [`CONTRIBUTING.md`](CONTRIBUTING.md) mục "Báo lỗi", kèm
ngày dương, ngày âm app hiện, ngày âm bạn cho là đúng và nguồn đối chiếu.

## 4. Cam kết phản hồi

| Mốc | Thời hạn |
| --- | --- |
| Xác nhận đã nhận báo cáo | 72 giờ |
| Đánh giá sơ bộ + phân mức độ | 7 ngày |
| Bản vá cho lỗ hổng Nghiêm trọng/Cao | 14 ngày |
| Bản vá cho lỗ hổng Trung bình/Thấp | 60 ngày |
| Công bố (sau khi đã có bản vá) | Thống nhất với người báo cáo |

## 5. Phân mức độ

Dùng **CVSS v3.1**. Quy đổi:

| Mức | Điểm CVSS | Ví dụ áp vào dự án này |
| --- | --- | --- |
| Nghiêm trọng | 9.0 - 10.0 | Thực thi mã trên thiết bị người dùng qua lõi lịch; rò rỉ token triển khai |
| Cao | 7.0 - 8.9 | Vượt quyền trong chuỗi phát hành; XSS lưu trữ trên `lich.tsumind.com` |
| Trung bình | 4.0 - 6.9 | XSS phản xạ; lỗi bộ nhớ chỉ kích hoạt được bằng đầu vào người dùng tự nhập |
| Thấp | 0.1 - 3.9 | Thiếu header bảo mật; lộ phiên bản thành phần |

## 6. Phạm vi được thử nghiệm

**Được phép**: đọc mã nguồn, phân tích tĩnh, dựng và chạy bản sao cục bộ của chính bạn, thử nghiệm
trên thiết bị của chính bạn.

**Không được phép**: tấn công từ chối dịch vụ nhằm `lich.tsumind.com`, gửi thư rác, tấn công kỹ
nghệ xã hội nhân sự TsuMIND, truy cập hay làm rò rỉ dữ liệu của người khác.

## 7. Sự cố lộ secret

Một secret đã bị commit = **secret đã lộ**, kể cả khi commit bị xoá ngay sau đó. Quy trình bắt buộc
theo đúng thứ tự tại [`.standards/docs/SECURITY_BASELINE.md`](.standards/docs/SECURITY_BASELINE.md)
mục 9. Tóm tắt:

1. **Thu hồi hoặc xoay khoá ngay** ở nhà cung cấp. Đây là bước đầu tiên, không phải bước xoá lịch
   sử git.
2. Rà nhật ký truy cập xem khoá đã bị dùng chưa.
3. Xoá khỏi lịch sử git (`git filter-repo`), buộc mọi bản sao clone lại.
4. Ghi sự cố vào [`logs/STATE.md`](logs/STATE.md) và báo cáo theo mục 3.

## 8. Công cụ bảo mật đang bật cho repo này

| Công cụ | Vai trò | Chi phí |
| --- | --- | --- |
| GitHub Secret Scanning + Push Protection | Chặn secret ngay khi push | 0 đồng (repo Public) |
| GitHub Private Vulnerability Reporting | Kênh báo lỗ hổng riêng tư | 0 đồng |
| GitHub Dependabot | Cảnh báo và vá phụ thuộc (Cargo, npm, pub, GitHub Actions) | 0 đồng |
| GitHub CodeQL | Phân tích tĩnh Rust và GitHub Actions | 0 đồng (repo Public) |
| OpenSSF Scorecard | Chấm điểm thực hành bảo mật hằng tuần, công khai | 0 đồng |
| gitleaks | Quét secret ở diễn biến PR và toàn bộ lịch sử | 0 đồng (mã nguồn mở) |
| cargo-deny | Giấy phép, cảnh báo RUSTSEC và chuỗi cung ứng Rust | 0 đồng |
| `scripts/check-standards.sh` + 7 cổng riêng của repo | Cổng kiểm chạy cục bộ và trên CI | 0 đồng |

## English summary

- **Scope**: this repository holds the product source of TsuLich (a Vietnamese lunisolar calendar):
  a Rust calendar core, an Android Flutter app and the `lich.tsumind.com` website. It contains no
  secrets, signing keys or personal data; the production deployment token lives only in the GitHub
  `production` environment. The app has no accounts and sends no telemetry; it uses the network only
  to read a signed version manifest and to download signed updates, and keeps every calculation on
  the device.
- **Supported versions**: there is no release yet; security fixes land on `main`. Once released,
  only the latest release receives security fixes.
- **Reporting a vulnerability**: do NOT open a public issue. Use GitHub private vulnerability
  reporting at https://github.com/tsumind-org/app-lich/security/advisories/new, or the contact
  address published on https://tsumind.com with a subject starting with `[SECURITY] app-lich`.
  Include the affected component, version or commit, reproduction steps and impact, and redact any
  real secret. Reports in English or Vietnamese are both welcome.
- **A wrong lunar date is not a security vulnerability**: it is a serious functional bug, but it is
  safe to discuss in public. Open a normal issue as described in CONTRIBUTING.md.
- **Response**: acknowledgement within 72 hours, initial assessment within 7 days, fix within 14
  days (critical/high) or 60 days (medium/low); disclosure is coordinated with the reporter.
- **Tools enabled**: secret scanning with push protection, private vulnerability reporting,
  Dependabot, CodeQL, OpenSSF Scorecard, gitleaks, cargo-deny and the `scripts/check-standards.sh`
  gate, all running on every pull request.
