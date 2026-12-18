# AGENTS.md - app-lich (TsuLich)

> **ĐỌC FILE NÀY ĐẦU TIÊN trong mọi phiên làm việc mới.**

## Phần A - Quy ước chung của hệ sinh thái (KHÔNG SỬA Ở ĐÂY)

Toàn bộ quy ước chung nằm trong bản sao chỉ-đọc tại
[`.standards/AGENTS.md`](.standards/AGENTS.md). `MUST` đọc file đó trước.

Bản quy ước repo này đang dùng: xem [`.standards-version`](.standards-version).

| Cần gì | Đọc file nào |
| --- | --- |
| Điểm vào, nguyên tắc chung | `.standards/AGENTS.md` |
| **Tên TsuMIND + tên miền `https://tsumind.com` (ưu tiên, `MUST`)** | `.standards/docs/NAMING_CONVENTION.md` mục 21 |
| Quy trình phiên, khóa file, bàn giao | `.standards/docs/AGENT_PROTOCOL.md` |
| Tiếng Việt khi trao đổi, phiếu trao đổi liên dự án (WEB/KN/XD/HD/LO) | `.standards/docs/AGENT_PROTOCOL.md` mục 6.4, 7.2 |
| Bảo mật bắt buộc | `.standards/docs/SECURITY_BASELINE.md` |
| Token nền tảng, deploy production (tầng 0-3) | `.standards/docs/SECURITY_BASELINE.md` mục 12.6, `.standards/docs/adr/0003-*.md` |
| Quy tắc `.gitignore` | `.standards/docs/GITIGNORE_POLICY.md` |
| Nhánh, commit, PR, phát hành | `.standards/docs/GIT_WORKFLOW.md` |
| Đường mạng của sản phẩm (không tài khoản) | `.standards/docs/adr/0008-du-lieu-tuyet-doi-o-thiet-bi.md` |
| Giao diện và token | `.standards/docs/DESIGN_SYSTEM.md` |
| **Hỏi chủ dự án chọn giao diện**: một tệp HTML chứa mọi mẫu, Downloads + tự mở trình duyệt | `.standards/docs/AGENT_PROTOCOL.md` mục 6.5 điểm 4a, `.standards/scripts/mau-giao-dien.sh` |
| Bảng bản ghi, bộ chọn số bản ghi | `.standards/docs/DATA_TABLE.md` |
| Logo, favicon, icon ứng dụng | `.standards/docs/BRAND_ASSETS.md` |
| tsumind.com, ảnh đại diện, trang hồ sơ | `.standards/docs/ECOSYSTEM_IDENTITY.md` |
| Cấu trúc thư mục | `.standards/docs/PROJECT_STRUCTURE.md` |
| Chọn ngôn ngữ, framework | `.standards/docs/LANGUAGE_SELECTION.md` |
| Hạ tầng 0 đồng | `.standards/docs/FREE_TIER_STACK.md` |
| Trình soạn thảo nội dung | `.standards/docs/RICH_TEXT_EDITOR.md` |
| Tìm kiếm và lọc tiếng Việt | `.standards/docs/SEARCH_AND_FILTER.md` |
| Kiểm thử và chất lượng mã | `.standards/docs/TESTING_QUALITY.md` |
| Khả năng truy cập | `.standards/docs/ACCESSIBILITY.md` |

`MUST` trao đổi với chủ dự án bằng tiếng Việt (mục 6.4) và gửi phiếu trao đổi liên dự án khi có sự kiện ở bảng mục 7.2 -
website sản phẩm thay đổi ⇒ phiếu `WEB` cho website chính `tsumind-org/tsumind`.

`MUST NOT` sửa bất kỳ file nào trong `.standards/`. Cần đổi quy ước thì mở đề
xuất tại repo `tsumind-standards` theo `.standards/docs/SYNC.md` mục 1.

## Phần B - Riêng của repo này

> Phần này KHÔNG thuộc bộ quy ước chung. Điền theo thực tế của repo.

### B.1. Repo này là gì

- **Hình trạng**: **B - monorepo** (`PROJECT_STRUCTURE.md` mục 2). Ba ranh giới build riêng: lõi Rust,
  app Flutter, website Astro.
- **Loại**: app di động (Android) + website sản phẩm
- **Stack**: lõi **Rust** (`crates/`) → app **Flutter/Dart** qua `flutter_rust_bridge`, → website
  **TypeScript `strict` + Astro** qua WASM. Chi tiết và phương án đã loại: `docs/ARCHITECTURE.md`
- **Thứ tự nền tảng** (ADR-0009 mục 2.1 dòng "Chỉ Android"): **Website → Android**. Không có bản máy
  tính, nên **không** qua cổng Windows mục 2.3. Linux/macOS/iOS: dừng - chưa có lịch. Đang ở: lõi (P1-P2)
- **Đường mạng** (ADR-0008): chỉ E1-E5, khai ở `network-egress.json`; không tài khoản/telemetry/báo lỗi qua mạng
- **Website sản phẩm** (`PRODUCT_POLICY.md` 5.1): `lich.tsumind.com`; bố cục khai ở `docs/ARCHITECTURE.md`
- **Mức phân loại dữ liệu cao nhất**: **D1** hiện tại; lên **D2** từ P11 (ghi chú người dùng). Không có D3
- **Người liên hệ khi có sự cố**: chủ dự án
- **Token nền tảng** (`SECURITY_BASELINE.md` 12.6): **tầng 0** - deploy production qua CI + Environment
  `production`. Không tạo tệp `.env` token riêng cho repo này

### B.2. Chạy trong 5 phút

```bash
./scripts/sync-standards.sh --check   # đối chiếu bộ quy ước với bản trung tâm
./scripts/check-standards.sh          # cổng kiểm quy ước
cargo test --workspace                # test lõi lịch (từ P1)
```

Lưu ý máy Linux Mint: umask là 0002 nên mọi tệp sinh ra đều `g+w`. Một số cổng của hệ chỉ tin thư mục
không ai khác ghi được - gặp lỗi kiểu "người khác ghi được" thì `chmod -R g-w,o-w` cây repo.

### B.3. Ranh giới sở hữu file

| Vùng | Chủ sở hữu |
| --- | --- |
| `crates/tsulich-core/` | Phiên P1, P2 - lõi thuần, không I/O, không API nền tảng |
| `crates/tsulich-store/` | Phiên P11 - lưu trữ cục bộ, mã hoá |
| `apps/mobile/` | Phiên P5, P6, P8 - Flutter |
| `apps/web/` | Phiên P4 - Astro |
| `assets/brand/` | Phiên P7 |
| `docs/`, `logs/` | Mọi phiên, nhưng `MUST` khoá file vào `logs/LOCKS.md` trước khi sửa |

### B.4. Điểm lệch chuẩn đã biết

> Mỗi dòng `MUST` có lý do và kế hoạch xử lý. Không có kế hoạch thì không phải
> điểm lệch, mà là nợ chưa ghi nhận.

| Lệch ở đâu | Vì sao | Kế hoạch |
| --- | --- | --- |
| `.tsu/project.json` id = `PRJ-0101`, không tuần tự từ `0008` | Bản đồ máy `~/.local/share/tsumind/projects-map.tsv` chưa tồn tại; quét 41 kho gương không repo nào có `.tsu/project.json` ⇒ cấp tuần tự sẽ trùng mã máy chính cấp sau này, mà mã là bất biến | Phiếu `XD` gửi phiên điều phối hợp nhất bản đồ khi máy chính áp ADR-0010. Chi tiết: `docs/ARCHITECTURE.md` mục 9 |
| Lớp bản sắc màu `tsulich` viết tay trong `apps/web/src/styles/global.css`, không ở `tokens/products/` | `DESIGN_SYSTEM.md` 1.2 đặt lớp này ở repo bộ quy ước mà repo con `MUST NOT` sửa `.standards/`; chờ phiếu thì website mang màu xanh trùng mọi sản phẩm khác | Phiếu `HD-TZ3MC` soạn 12/12/2026 nhưng tới 18/12 vẫn chưa tới người nhận (chỉ nằm trên máy LM); giao qua phiếu `BG-TR6MC` mục 3. Khối tạm viết đúng khuôn `build-tokens.mjs` sinh ra, nên lớp chính thức về là **xoá khối** - đã ghi việc vào `logs/STATE.md`. Chi tiết: `docs/ARCHITECTURE.md` mục 10.4 |
| Màu widget khai tay ở `android/.../res/values/colors.xml`, không sinh từ token | `RemoteViews` của widget không đọc được token Dart mà `build-flutter-tokens.py` sinh ra; widget chạy trong tiến trình launcher | Giữ bản sao có chủ đích, 5 màu, khai cạnh nhau ở một tệp kèm chú thích nguồn. Khi lớp bản sắc chính thức về (phiếu `HD-TZ3MC`) thì cập nhật cùng lượt với `build-flutter-tokens.py`. Chi tiết: `docs/ARCHITECTURE.md` mục 11.6 |
| Ảnh website là WebP + PNG, không có AVIF | Máy dựng không có bộ mã hoá AVIF (`avifenc` không có, Pillow không có plugin AVIF) | `PRODUCT_POLICY.md` mục 5 cho "AVIF/WebP + PNG dự phòng" nên bản hiện tại đã hợp lệ; thêm AVIF khi máy dựng có bộ mã hoá, chỉ sửa `scripts/build-web-images.py` |
| Chưa bật ruleset bắt buộc người duyệt trên `main` | Máy chỉ có **một** tài khoản GitHub hoạt động; ADR-0011 đòi người duyệt khác người push cuối ⇒ một tài khoản thì không gộp được PR | Chủ dự án chọn một trong ba hướng ở `docs/PLAN.md` mục "Điểm chặn đang mở" trước P3 |

### B.5. Việc riêng của repo cần biết trước khi sửa

- **Lịch âm Việt Nam khác lịch âm Trung Quốc** ở múi giờ tính Sóc và Trung khí: VN dùng **UTC+7** từ
  01/01/1968, trước đó **UTC+8**; Trung Quốc UTC+8. Dùng thẳng một thư viện "lịch âm Trung Quốc" sẽ
  sai mùng 1 Tết ở một số năm. `MUST NOT` viết cứng múi giờ trong lõi - truyền vào từ ngoài.
- **Sai một ngày là người dùng mất Tết.** Mọi thay đổi trong `crates/tsulich-core` `MUST` chạy lại bộ
  dữ liệu đối chiếu 1900-2100 trước khi commit.
- **Bẫy Rust + Flutter trên Android** (`LANGUAGE_SELECTION.md` mục 5.4): tên trong API FFI không được
  trùng từ khoá Dart (`on`, `in`, `is`, `default`, `class`, `new`...); plugin Flutter tự chèn quyền vào
  manifest đã gộp - `MUST` rà trước phát hành.
- Test Rust chạy trên Linux **không** phát hiện bẫy nền tảng Android. P8 bắt buộc chạy thật trên thiết bị.
- **Ảnh và tài sản nhận diện đều sinh bằng script, `MUST NOT` sửa tay**: ảnh website từ
  `scripts/build-web-images.py` (nguồn `assets/store/android/`), dấu hiệu và favicon từ
  `scripts/sinh-tai-san-nhan-dien.py`, ảnh chia sẻ từ `apps/web/scripts/sinh-og-image.py`. Sửa tay
  một tệp sinh ra là lần chạy lại tiếp theo ghi đè mất, và cổng `scripts/check-brand-assets.py`
  không bắt được chuyện đó.
- Chụp ảnh app mới: chạy giả lập, bật chế độ trình diễn của SystemUI (đồng hồ 10:00, pin đầy, ẩn
  thông báo), cắt bỏ thanh trạng thái và thanh điều hướng (y 130 tới 2274 trên khung 1080x2400), rồi
  **xem lại từng ảnh** - giả lập hay ANR và hộp thoại của hệ sẽ lọt vào ảnh.
