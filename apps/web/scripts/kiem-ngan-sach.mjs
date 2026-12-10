/**
 * Cổng ngân sách của website (`LANGUAGE_SELECTION.md` mục 5.1).
 *
 * Kiểm ba thứ trên bản dựng thật trong `dist/`:
 *
 * 1. **JavaScript ban đầu ≤ 170 KB gzip** cho mỗi trang. "Ban đầu" là những tệp
 *    mà HTML trỏ tới trực tiếp; lõi WebAssembly nạp theo nhu cầu nên không tính.
 *    Mô-đun mà chính các tệp đó `import` thêm không nằm trong con số này, nên
 *    script in thêm **tổng mọi tệp JS** của bản dựng làm ngưỡng trên thật.
 * 2. **Không mã JavaScript nội dòng.** CSP của trang không mở `unsafe-inline`
 *    cho script, nên một khối `<script>` nội dòng là trang hỏng im lặng ở
 *    production. Khối dữ liệu (`application/json`, `application/ld+json`) không
 *    phải mã chạy được nên không tính.
 * 3. **Lõi WebAssembly không bị nạp sẵn.** Có `modulepreload` hay `preload` trỏ
 *    tới tệp wasm là mất phần nạp chậm, và khung hình đầu phải chờ 29 KB vô ích.
 *
 * Thoát 0 nếu đạt, 1 nếu trượt.
 */
import { gzipSync } from 'node:zlib';
import { readFileSync, readdirSync, statSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const DIST = resolve(fileURLToPath(new URL('../dist', import.meta.url)));

/** Ngân sách JavaScript ban đầu, tính bằng byte sau khi nén gzip. */
const NGAN_SACH_JS = 170 * 1024;

/** Liệt kê mọi tệp trong một thư mục, đệ quy. */
function liet_ke(thuMuc) {
  const ketQua = [];

  for (const ten of readdirSync(thuMuc)) {
    const duong = join(thuMuc, ten);
    if (statSync(duong).isDirectory()) {
      ketQua.push(...liet_ke(duong));
    } else {
      ketQua.push(duong);
    }
  }

  return ketQua;
}

/** Kích thước sau khi nén gzip. */
function coGzip(duong) {
  return gzipSync(readFileSync(duong), { level: 9 }).length;
}

const tatCa = liet_ke(DIST);
const trangHtml = tatCa.filter((duong) => duong.endsWith('.html'));
const loi = [];
const bangKe = [];

for (const trang of trangHtml) {
  const html = readFileSync(trang, 'utf8');
  const ten = trang.slice(DIST.length + 1);

  // 1. JavaScript ban đầu: mọi `<script src=...>` mà HTML trỏ tới.
  const nguon = [...html.matchAll(/<script[^>]*\ssrc="([^"]+)"/g)].map((cap) => cap[1]);
  let tongJs = 0;

  for (const duongDan of nguon) {
    if (!duongDan || duongDan.startsWith('http')) {
      loi.push(`${ten}: nạp script từ máy chủ ngoài (${duongDan}) - CSP chặn, và ADR-0008 cấm`);
      continue;
    }
    const tep = join(DIST, duongDan.replace(/^\//, ''));
    try {
      tongJs += coGzip(tep);
    } catch {
      loi.push(`${ten}: trỏ tới ${duongDan} nhưng bản dựng không có tệp đó`);
    }
  }

  bangKe.push({ ten, tongJs, soScript: nguon.length });

  if (tongJs > NGAN_SACH_JS) {
    loi.push(
      `${ten}: JavaScript ban đầu ${(tongJs / 1024).toFixed(1)} KB gzip, vượt ngân sách 170 KB`,
    );
  }

  // 2. Mã nội dòng: thẻ `<script>` không có `src` và không phải khối dữ liệu.
  for (const cap of html.matchAll(/<script([^>]*)>([\s\S]*?)<\/script>/g)) {
    const thuocTinh = cap[1] ?? '';
    const than = (cap[2] ?? '').trim();
    const laDuLieu = /type="application\/(ld\+)?json"/.test(thuocTinh);

    if (!thuocTinh.includes('src=') && than.length > 0 && !laDuLieu) {
      loi.push(`${ten}: có mã JavaScript nội dòng, CSP không cho phép`);
    }
  }

  // 3. Lõi WebAssembly không được nạp sẵn.
  for (const cap of html.matchAll(/<link[^>]*rel="(modulepreload|preload)"[^>]*>/g)) {
    const the = cap[0];
    if (the.includes('wasm')) {
      loi.push(`${ten}: nạp sẵn lõi WebAssembly (${the}) - phải để nạp theo nhu cầu`);
    }
  }
}

if (trangHtml.length === 0) {
  loi.push('Không thấy trang HTML nào trong dist/ - chạy `npm run build` trước');
}

for (const dong of bangKe.sort((a, b) => b.tongJs - a.tongJs)) {
  console.log(
    `${dong.ten.padEnd(20)} ${String((dong.tongJs / 1024).toFixed(1)).padStart(6)} KB gzip JS ` +
      `(${dong.soScript} tệp)`,
  );
}

const tongMoiTepJs = tatCa
  .filter((duong) => duong.endsWith('.js'))
  .reduce((tong, duong) => tong + coGzip(duong), 0);
console.log(
  `${'tổng mọi tệp JS'.padEnd(20)} ${String((tongMoiTepJs / 1024).toFixed(1)).padStart(6)} KB gzip ` +
    '(ngưỡng trên, gồm cả phần nạp theo nhu cầu)',
);

if (tongMoiTepJs > NGAN_SACH_JS) {
  loi.push(
    `tổng mọi tệp JS ${(tongMoiTepJs / 1024).toFixed(1)} KB gzip, vượt ngân sách 170 KB`,
  );
}

const wasm = tatCa.filter((duong) => duong.endsWith('.wasm'));
for (const tep of wasm) {
  console.log(
    `${tep.slice(DIST.length + 1).padEnd(20)} ${String((coGzip(tep) / 1024).toFixed(1)).padStart(6)} KB gzip wasm (nạp theo nhu cầu)`,
  );
}

if (loi.length > 0) {
  console.error(`\nTRƯỢT ngân sách (${loi.length} lỗi):`);
  for (const dong of loi) {
    console.error(`  - ${dong}`);
  }
  process.exit(1);
}

console.log('\nĐẠT: ngân sách JavaScript, CSP và phần nạp chậm đều đúng.');
