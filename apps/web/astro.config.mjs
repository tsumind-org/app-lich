// @ts-check
import { defineConfig } from 'astro/config';

/**
 * Website sản phẩm `lich.tsumind.com`.
 *
 * Tĩnh hoàn toàn: không máy chủ, không biểu mẫu gửi dữ liệu, không SDK theo dõi
 * (`PRODUCT_POLICY.md` mục 5.1 điểm 6). Lõi lịch chạy bằng WebAssembly **trong
 * máy người dùng**, nên không có một yêu cầu mạng nào để xem lịch.
 */
export default defineConfig({
  site: 'https://lich.tsumind.com',
  trailingSlash: 'never',
  build: {
    // KHÔNG nhúng CSS vào HTML: nhúng thì CSP phải mở 'unsafe-inline' cho
    // style-src. Một tệp CSS riêng qua HTTP/2 rẻ hơn cái giá đó.
    inlineStylesheets: 'never',
    format: 'file',
  },
  // Phần tương tác là một hòn đảo nhỏ nạp sau khung hình đầu; không framework
  // giao diện nào, nên không có runtime nào đi kèm.
  vite: {
    build: {
      // Tệp .wasm luôn là tài sản riêng, không bao giờ nhúng base64 vào JS:
      // nhúng vào sẽ phá mất phần nạp chậm và phình bó JavaScript ban đầu.
      assetsInlineLimit: 0,
    },
  },
});
