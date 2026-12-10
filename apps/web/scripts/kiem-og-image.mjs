/**
 * Kiểm `public/og-image.png` còn đúng 1200x630 - cỡ mà hồ sơ Open Graph và
 * trang `tsumind.com/apps` đòi (`BRAND_ASSETS.md` mục 12).
 *
 * Đọc kích thước thẳng từ khối IHDR của tệp PNG, không cần thư viện ngoài.
 */
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const duongDan = fileURLToPath(new URL('../public/og-image.png', import.meta.url));

/** Đọc kích thước PNG từ khối IHDR. */
function docKichThuocPng(duong) {
  const boDem = readFileSync(duong);

  if (boDem.subarray(0, 8).toString('hex') !== '89504e470d0a1a0a') {
    throw new Error(`${duong} không phải tệp PNG`);
  }

  return { rong: boDem.readUInt32BE(16), cao: boDem.readUInt32BE(20) };
}

const { rong, cao } = docKichThuocPng(duongDan);

if (rong !== 1200 || cao !== 630) {
  console.error(`og-image.png phải là 1200x630, đang là ${rong}x${cao}`);
  process.exit(1);
}

console.log(`og-image.png: ${rong}x${cao} - đạt`);
