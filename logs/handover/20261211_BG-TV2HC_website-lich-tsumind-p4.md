# PHIẾU BÀN GIAO - website lich.tsumind.com (P4)

- **Mã phiếu**: BG-TV2HC (mã tạm, máy này chưa có sổ phiếu)
- **Từ**: agent-tsulich (phiên P4) - **Đến**: phiên P5
- **Thời điểm**: 03:55 11/12/2026
- **Trạng thái**: HOÀN THÀNH phần dựng; phần triển khai chờ P3 và chủ dự án
- **Nhánh git**: `feat/p4-website-lich`

## 1. Việc đã làm xong

- `crates/tsulich-wasm`: cầu nối WebAssembly, phụ thuộc ngoài duy nhất là `wasm-bindgen 0.2.130`
  (lõi `tsulich-core` vẫn không phụ thuộc gì). Trả JSON dạng chuỗi, 6 hàm cho website.
- `scripts/build-wasm.sh`: dựng wasm rồi sinh lớp keo JS; tự tải `wasm-bindgen` dòng lệnh **đúng
  phiên bản đọc từ Cargo.lock**, có đối chiếu checksum, cache ở `~/.cache/tsulich/`.
- `scripts/build-web-data.sh`: sinh dữ liệu tháng dựng sẵn + chép lớp token từ `.standards/tokens`.
- `apps/web`: Astro 7.5.0 + TypeScript `strict` (`astro/tsconfigs/strictest`), 6 trang
  (`/`, `/doi-ngay`, `/am-lich`, `/privacy`, `/terms`, `404`) + `sitemap.xml`, `robots.txt`,
  `_headers` (CSP chặt, HSTS, Permissions-Policy), `og-image.png` 1200x630, `favicon.svg`.
- Hai hòn đảo tương tác: lịch tháng (chuyển tháng, chọn ngày) và đổi ngày hai chiều. Cả hai nạp lõi
  WebAssembly **theo nhu cầu**.
- `apps/web/scripts/kiem-ngan-sach.mjs`: cổng ngân sách đọc bản dựng thật.
- Job `web` trong `.github/workflows/ci.yml`; cổng `check-nen-tang-dung.py` trong `standards.yml`;
  `npm` thêm vào `dependabot.yml`.
- `docs/ARCHITECTURE.md` mục 10 khai bố cục website theo `PRODUCT_POLICY.md` mục 5.1 điểm 3.
- Phiếu `WEB-TR7KQ` đã đặt ở `~/projects/tsudev/logs/handover/` (repo website chính), **chưa
  commit** theo đúng mục 7.2.

## 2. Số đo (bản dựng 11/12/2026)

| Chỉ số | Ngân sách | Đo được |
| --- | --- | --- |
| JavaScript ban đầu, trang chủ | ≤ 170 KB gzip | **2,0 KB** |
| Tổng mọi tệp JS | ≤ 170 KB gzip | **5,6 KB** |
| Lõi wasm (nạp theo nhu cầu) | - | 28,5 KB gzip |
| CSS / HTML trang chủ | - | 5,6 KB / 5,3 KB gzip |
| `astro check` | 0 lỗi | **0 lỗi** |

## 3. Việc dang dở + bước tiếp theo CỤ THỂ

- [ ] **Đo LCP và CLS thật** bằng Lighthouse sau khi triển khai (P9). Chưa có bản triển khai nên
      chưa đo được; hai chỉ số này là tiêu chí nghiệm thu của P4 nên P9 `MUST` quay lại chốt.
- [ ] **Triển khai Cloudflare Pages/Workers**: cần repo trên GitHub (phiếu `BG-TM4VX`) và secret
      `CLOUDFLARE_API_TOKEN` trong Environment `production` (`SECURITY_BASELINE.md` mục 12.6 tầng 0).
      Deploy `MUST` chạy từ CI chứ không từ máy: bản dựng cần Rust, mà Cloudflare Pages không có.
- [ ] **CI dựng lại website hằng tháng** (tháng dựng sẵn sẽ cũ): thêm `schedule` vào workflow deploy
      khi làm P9.
- [ ] **Ảnh và video app** (`PRODUCT_POLICY.md` mục 5): chờ app chạy được, sau P6.
- [ ] **Lớp bản sắc màu + phông tự lưu trữ**: P7, kèm tệp HTML mẫu cho chủ dự án chọn.

## 4. File liên quan / đang khóa

| Đường dẫn | Lý do | Còn khóa? |
| --- | --- | --- |
| (không có) | P4 đã nhả hết khoá | Không |

## 5. Cảnh báo và quyết định quan trọng

- **Node 26.15.0 ghim ở `.nvmrc`.** Astro 7.5.0 đòi Node >= 22.23.4 còn máy đang mặc định 22.23.2.
  Đã `nvm install 26.15.0` nhưng **không** đổi mặc định của máy (các dự án khác giữ nguyên). Trước
  khi chạy lệnh npm của repo này: `nvm use` ở gốc repo.
- **`apps/web/build/` là bản dựng, không commit.** Ba thứ sinh ra ở đó: lớp keo wasm, dữ liệu tháng,
  bản chép lớp token. Tên thư mục là `build` có chủ đích: cổng kiểm quy ước nhận ra đó là bản dựng
  nên không báo "mã nguồn bị ignore".
- **Đừng commit tệp `.wasm`.** Repo này dựng từ CI có Rust nên không cần. Nếu sau này đổi sang
  triển khai từ môi trường không có Rust thì `MUST` thêm cổng CI "artifact khớp mã nguồn" như repo
  website chính đang làm, chứ không commit suông.
- **CSP đã chặt tới mức không có `unsafe-inline` cho cả script và style.** Thêm một thẻ `<style>`
  trong component Astro hay một `<script>` nội dòng là trang **hỏng im lặng trên production** mà ở
  máy vẫn chạy. Cổng `kiem-ngan-sach.mjs` chặn trước, đừng gỡ bước đó khỏi CI.
- **Lịch tháng dựng sẵn theo đồng hồ máy dựng.** Không dựng lại định kỳ thì trang hiện tháng cũ cho
  người không bật JavaScript. Phần có JavaScript tự so với ngày thật và nạp lõi để vẽ lại.
- **Không có bản sắc màu riêng** nên website đang mang màu xanh lớp nền của hệ, trùng với
  `tsumind.com`. Đây là trạng thái tạm đã ghi ở `docs/ARCHITECTURE.md` mục 10.4, không phải lỗi.

## 6. Trạng thái cổng kiểm

| Cổng | Kết quả |
| --- | --- |
| `cargo test --workspace` | **Xanh** (100 test, gồm 6 test của cầu nối wasm) |
| `cargo clippy --workspace --all-targets -- -D warnings` | **Sạch** |
| `cargo fmt --all --check` | **Sạch** |
| `npm run build` (apps/web) | **Dựng được**, 6 trang |
| `npm run typecheck` | **0 lỗi** |
| `npm run check:budget` | **Đạt** |
| `node scripts/kiem-og-image.mjs` | **Đạt** (1200x630) |
| `check-nen-tang-dung.py` | **Đạt** (20 tệp, 0 vi phạm) |
| `check-logo-nen.py` | **Đạt** |
| `./scripts/check-standards.sh` | **Đạt** (12 lưu ý: 7 upstream, 5 mã phiếu tạm) |

## 7. Việc cần chủ dự án quyết

Không có việc mới. Hai việc cũ vẫn mở, xem phiếu `BG-TM4VX` mục 7.
