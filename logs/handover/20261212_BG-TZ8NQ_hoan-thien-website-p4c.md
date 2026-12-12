# PHIẾU BÀN GIAO - hoàn thiện website lich.tsumind.com (P4c)

- **Mã phiếu**: BG-TZ8NQ (mã tạm, máy này chưa có sổ phiếu)
- **Từ**: agent-tsulich (phiên P4c - hoàn thiện website) - **Đến**: phiên sau
- **Thời điểm**: 03:00 12/12/2026
- **Trạng thái**: HOÀN THÀNH
- **Nhánh git**: `feat/p4c-hoan-thien-website` (bốn commit, chưa gộp vào `main`)

Phiếu này khép phần **ảnh app** còn mở của `BG-TV2HC` mục 3 và phần **website** của Phase P7.

## 1. Chủ dự án đã chốt ba lựa chọn giao diện

Hỏi bằng một tệp HTML mẫu chứa cả chín phương án, vẽ bằng HTML/CSS thật kèm ảnh chụp app nhúng
`data:` (`AGENT_PROTOCOL.md` mục 6.5 điểm 4a). Tệp đã đưa vào Downloads và mở trên trình duyệt:
`tsumind-mau-app-lich-website-20261212-0147.html`.

| Nhóm | Chốt | Nghĩa là gì |
| --- | --- | --- |
| Bố cục trang chủ | **C** - giữ hero, ảnh ở khối riêng | Hero vẫn là lịch tương tác (điểm phân biệt bố cục của sản phẩm trong hệ); ảnh app nằm ở khối tính năng và khối nền tảng |
| Màu bản sắc | **M1** - đỏ Tết `#B3261E` | Áp cho **cả website và app**; phần app làm ở P7 sau khi lớp chính thức về |
| Dấu hiệu | **D2** - ô lịch khuyết trăng | Tờ lịch hai gáy + vầng trăng khuyết; dùng cho favicon, icon app, ảnh chia sẻ |

Tệp mẫu là tệp tạm, `MUST NOT` commit; dọn bằng `.standards/scripts/mau-giao-dien.sh --don`.

## 2. Việc đã làm xong

| Việc | Tệp chính |
| --- | --- |
| **10 ảnh chụp thật** của app đang chạy (5 màn x nền sáng/tối), đã cắt thanh hệ điều hành | `assets/store/android/*.png` (1080x2144) |
| Script sinh ảnh website từ ảnh gốc | `scripts/build-web-images.py` → `apps/web/public/anh/*.webp|png` (540x1072) |
| Thành phần ảnh app: khung điện thoại CSS, `<picture>` đổi theo giao diện máy | `apps/web/src/components/AppShot.astro` |
| Khối tính năng xếp **so le chữ - ảnh** (4 khối) và khối nền tảng 3 ảnh | `apps/web/src/pages/index.astro`, `src/styles/global.css` |
| **Trang `/nhat-ky`** dựng từ `CHANGELOG.md` + bộ bóc tách | `src/pages/nhat-ky.astro`, `src/lib/nhat-ky.ts`, `scripts/build-web-data.sh` |
| **Dấu hiệu + bộ tài sản nhận diện** bắt buộc | `scripts/sinh-tai-san-nhan-dien.py`, `assets/brand/`, `apps/web/public/favicon.*`, `apple-touch-icon.png` |
| Ảnh chia sẻ vẽ lại, nạp dấu hiệu từ chính script trên | `apps/web/scripts/sinh-og-image.py`, `og-image.png` (dùng `?v=2` ở thẻ OG) |
| **Lớp bản sắc đỏ Tết** (tạm, đúng khuôn `build-tokens.mjs`) | `apps/web/src/styles/global.css` |
| Hai cổng CI mới | `scripts/check-brand-assets.py`, `check-logo-nen.py` trong `standards.yml` |
| Sửa lỗi app phát hiện khi chụp ảnh | `apps/mobile/lib/features/calendar/month_grid.dart` |
| Cache ảnh một tuần | `apps/web/public/_headers` |

### Số đo cuối phiên

| Cổng | Kết quả |
| --- | --- |
| `npm run build` (apps/web) | **Dựng được**, 7 trang |
| `npm run typecheck` (`astro check`) | **0 lỗi** (20 tệp) |
| `npm run check:budget` | **ĐẠT** - JS ban đầu trang chủ **2,0 KB** gzip, tổng mọi tệp JS 5,7 KB, wasm 28,3 KB nạp theo nhu cầu |
| `node scripts/kiem-og-image.mjs` | **Đạt** (1200x630) |
| `python3 -I scripts/check-brand-assets.py` | **ĐẠT** - `.ico` đủ 7 lớp, 4 tệp PNG đúng cỡ, 2 SVG không có chữ |
| `check-logo-nen.py` | **0 vi phạm** (2 logo + 12 tệp CSS) |
| `check-nen-tang-dung.py` | **0 dòng vi phạm** (17 tệp) |
| `./scripts/check-standards.sh` | **Đạt** (16 lưu ý, đều là mã phiếu tạm) |
| `flutter analyze --fatal-infos` | **Sạch**, 0 vấn đề |
| `flutter test` | **Xanh**, 50 test |
| `gitleaks detect` | **Không rò rỉ** (17 commit) |

Ảnh website: 237 KB WebP + 444 KB PNG dự phòng cho cả 10 ảnh; đều nằm ngoài khung hình đầu và nạp
chậm nên **không vào ngân sách JavaScript**.

Kiểm bằng mắt trên bản dựng thật (`python3 -m http.server` trên `dist/`, chụp bằng Firefox
headless): nền sáng, nền tối (`ui.systemUsesDarkTheme`), và bề ngang 390 điểm - không trang nào
tràn ngang.

## 3. Việc dang dở + bước tiếp theo CỤ THỂ

- [ ] **Xoá lớp bản sắc tạm** trong `apps/web/src/styles/global.css` (khối
      `:root[data-product='tsulich']`) ngay khi phiếu `HD-TZ3MC` xong ở repo bộ quy ước. Kiểm bằng:
      `grep -c tsulich .standards/tokens/products.css` khác 0 thì lớp chính thức đã về.
- [ ] **Chạy lại `scripts/build-flutter-tokens.py`** sau bước trên để **app** cũng đổi sang đỏ Tết -
      chủ dự án chốt màu cho cả hai nơi, hiện mới áp được cho website.
- [ ] **Icon app Android** (`ic_launcher`, bản maskable, vùng an toàn `BRAND_ASSETS.md` mục 15.2
      điểm 3) - P7. Dấu hiệu đã có bản gốc, chỉ cần thêm đường sinh trong
      `scripts/sinh-tai-san-nhan-dien.py`.
- [ ] **Ảnh hồ sơ Google Play**: ảnh nổi bật 1024x500 và tối thiểu 2 ảnh điện thoại - P10, nguồn ảnh
      đã có sẵn ở `assets/store/android/`.
- [ ] **Video giới thiệu 30-90 giây** (`PRODUCT_POLICY.md` mục 5) - P9. Chặn vì hai lý do: máy không
      có `ffmpeg` nên không xuất được WebM cạnh MP4, và video `MUST` tự lưu trữ (R2 hoặc GitHub
      Release) mà repo GitHub chưa có.
- [ ] **Đo LCP/CLS thật** và **`schedule` dựng lại website hằng tháng** - P9, cùng bước triển khai.
- [ ] Khi phát hành bản đầu tiên: xem lại trang `/nhat-ky`. Hiện nó in nguyên `CHANGELOG.md` nên có
      cả dòng kỹ thuật (tên script, tên cổng). Lúc đã có mục phiên bản thật thì mục "Đang làm" sẽ
      lùi xuống dưới và trang tự hợp với người dùng hơn.

## 4. File liên quan / đang khóa

| Đường dẫn | Lý do | Còn khóa? |
| --- | --- | --- |
| (không có) | Đã nhả hết khoá trong `logs/LOCKS.md` | Không |

## 5. Cảnh báo và quyết định quan trọng

- **`MUST NOT` sửa tay tệp sinh ra**: `apps/web/public/anh/*`, `apps/web/public/favicon.*`,
  `apple-touch-icon.png`, `og-image.png`, `assets/brand/*`. Sửa tay là lần chạy script tiếp theo ghi
  đè mất, và `check-brand-assets.py` không bắt được chuyện đó.
- **Bản gốc của dấu hiệu là hình học trong `scripts/sinh-tai-san-nhan-dien.py`**, không phải tệp
  SVG. Muốn đổi hình thì sửa hằng `HINH_HOC` rồi chạy lại script - cả SVG lẫn PNG sinh lại cùng lúc.
- **Lớp bản sắc tạm `MUST` xoá, không được để quên**: nó là bản sao của dữ liệu sẽ nằm ở bộ quy ước,
  và hai bản sao sẽ trôi khỏi nhau. Việc đã ghi ở `logs/STATE.md` và `AGENTS.md` mục B.4.
- **`check-logo-nen.py` phải chạy kèm `--bo-qua 'apps/web/public/anh/*'`** (mẫu khớp **đường dẫn
  tương đối đầy đủ**, không phải tên tệp): thư mục đó là ảnh chụp màn hình, không phải logo.
- **Chụp ảnh app mới thì xem lại từng ảnh.** Giả lập hay ANR ngay sau một lượt dựng nặng và hộp
  thoại "isn't responding" của hệ sẽ lọt vào ảnh; trong phiên này đã dính hai lần.
- **Đỏ bản sắc nền tối `MUST` tách khỏi `--danger: #F87171`** của lớp nền; đang dùng `#FF8A7E`.
- Mọi cảnh báo của `BG-TY4RK` mục 5 vẫn còn hiệu lực.

## 6. Trạng thái cổng kiểm

- [x] `./scripts/check-standards.sh` đạt
- [x] Lint và test đạt (50 test Flutter, `analyze --fatal-infos` sạch, `astro check` 0 lỗi)
- [x] Cổng ngân sách, cổng tài sản nhận diện, cổng logo, cổng nền tảng đều đạt
- [x] `git status` sạch ngoài phạm vi bàn giao

## 7. Phiếu đã gửi đi trong phiên

| Phiếu | Nơi nhận | Việc |
| --- | --- | --- |
| `HD-TZ3MC` | `~/projects/tsumind/std-standards/logs/handover/` | Thêm `tokens/products/tsulich.json` (đỏ Tết), kèm bảng màu sáng/tối đã đo |
| `WEB-TR7KQ` mục **6b** (bổ sung vào phiếu đang mở) | `~/projects/tsudev/logs/handover/` | Sản phẩm đã có dấu hiệu, màu bản sắc và ảnh đại diện mới `og-image.png?v=2` |

Cả hai nơi nhận đều **chưa commit** - đúng mục 7.2: phiếu đặt vào repo nhận, phiên của repo đó tự
commit khi xử lý.

## 8. Kết quả xử lý (agent nhận điền sau khi thực hiện)

- 13/12/2026, phiên P6 + P7 nhận phiếu. Bốn việc của mục 3 đã làm xong trong phiên tiếp theo:
  icon app Android, phông tự lưu trữ, ảnh hồ sơ Google Play (ảnh nổi bật 1024x500 + icon 512), và
  bộ máy widget + nhắc việc. Chi tiết: phiếu `BG-U3PQW`.
- Hai việc của mục 3 **vẫn mở** vì chặn ở ngoài phạm vi phiên: xoá lớp bản sắc tạm (chờ
  `HD-TZ3MC`), và video giới thiệu (máy không có `ffmpeg`, chưa có nơi tự lưu trữ).
- Mọi cảnh báo mục 5 đã tuân thủ. Riêng điều "chụp ảnh app mới thì xem lại từng ảnh" lại đúng một
  lần nữa trong phiên này.
