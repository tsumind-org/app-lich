/**
 * `sitemap.xml` viết tay, không dùng tích hợp ngoài.
 *
 * Trang này ít và cố định, nên thêm một phụ thuộc chỉ để sinh vài dòng XML là
 * đổi lấy rủi ro chuỗi cung ứng mà không được gì (`PRODUCT_POLICY.md` mục 5.1
 * điểm 6 - gọn gàng, tối giản).
 */
import type { APIRoute } from 'astro';

const SITE = 'https://lich.tsumind.com';

/** Mọi đường dẫn công khai, kèm mức ưu tiên. */
const PAGES = [
  { path: '/', priority: '1.0' },
  { path: '/doi-ngay', priority: '0.8' },
  { path: '/am-lich', priority: '0.7' },
  { path: '/tai-ve', priority: '0.8' },
  { path: '/nhat-ky', priority: '0.5' },
  { path: '/privacy', priority: '0.3' },
  { path: '/terms', priority: '0.3' },
] as const;

export const GET: APIRoute = () => {
  const today = new Date().toISOString().slice(0, 10);
  const urls = PAGES.map(
    (page) =>
      `  <url>\n    <loc>${SITE}${page.path}</loc>\n` +
      `    <lastmod>${today}</lastmod>\n    <priority>${page.priority}</priority>\n  </url>`,
  ).join('\n');

  return new Response(
    '<?xml version="1.0" encoding="UTF-8"?>\n' +
      `<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n${urls}\n</urlset>\n`,
    { headers: { 'Content-Type': 'application/xml; charset=utf-8' } },
  );
};
