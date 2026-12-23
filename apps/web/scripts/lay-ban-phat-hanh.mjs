/**
 * Lấy bản chính thức mới nhất cho trang `/tai-ve`, chạy trước mỗi lần dựng.
 *
 * Mặc định KHÔNG gọi mạng: ghi `null`, trang nói chưa có bản chính thức. Chỉ
 * lượt triển khai đặt `LAY_BAN_PHAT_HANH=1`, và khi đó mọi điều bất thường là
 * dừng - thà giữ trang cũ còn hơn công bố mã băm sai.
 *
 * Ra hai tệp, đều không commit:
 * - `build/data/ban-phat-hanh.json`: số liệu cho trang.
 * - `public/_redirects`: `/tai/<thẻ>/<tệp>` trên miền này chuyển tới tệp đính
 *   kèm Release. Trang chỉ hiện địa chỉ trên miền này (`PRODUCT_POLICY.md` 3.10).
 */
import { mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const REPO = 'tsumind-org/app-lich';
const API = `https://api.github.com/repos/${REPO}/releases/latest`; // GHLINK-MAY: gọi lúc dựng, không hiển thị
const GOC_TAI = `https://github.com/${REPO}/releases/download`; // GHLINK-MAY: đích chuyển hướng, không hiển thị

const LOAI = ['arm64', 'universal'];

/** Dựng số liệu trang từ câu trả lời của API và nội dung SHA256SUMS.txt. */
export function dungBan(release, sums, vanTay) {
  const the = release.tag_name;
  if (release.draft || release.prerelease || !/^v\d{2}\.\d{1,2}\.\d{4}$/.test(the)) {
    throw new Error(`Release ${the} không phải bản chính thức`);
  }
  if (!/^[0-9a-f]{64}$/.test(vanTay)) {
    throw new Error('vân tay chứng thư ký sai dạng');
  }
  const phienBan = the.slice(1);
  const bam = new Map(
    sums
      .split('\n')
      .map((dong) => /^([0-9a-f]{64}) [ *](\S+)$/.exec(dong))
      .filter(Boolean)
      .map((cap) => [cap[2], cap[1]]),
  );
  const tep = LOAI.map((loai) => {
    const ten = `tsulich_${phienBan}_android-${loai}.apk`;
    const dinhKem = release.assets.find((a) => a.name === ten);
    const sha256 = bam.get(ten);
    if (!dinhKem || !sha256) {
      throw new Error(`thiếu ${ten} hoặc mã băm của nó`);
    }
    // GitHub tự tính `digest` lúc nhận tệp; lệch là tệp đã bị thay sau khi ký.
    if (dinhKem.digest !== `sha256:${sha256}`) {
      throw new Error(`mã băm ${ten} lệch giữa SHA256SUMS và GitHub`);
    }
    return { loai, ten, url: `/tai/${the}/${ten}`, kichThuoc: dinhKem.size, sha256 };
  });
  const ngay = new Intl.DateTimeFormat('en-GB', {
    timeZone: 'Asia/Ho_Chi_Minh',
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
  }).format(new Date(release.published_at));
  return { phienBan, ngay, vanTay, tep, sums: `/tai/${the}/SHA256SUMS.txt` };
}

/** Các dòng `_redirects`: đúng từng tệp, không có mẫu mở. */
export function dungChuyenHuong(ban) {
  return [...ban.tep.map((t) => t.url), ban.sums]
    .map((url) => `${url} ${GOC_TAI}${url.slice('/tai'.length)} 302\n`)
    .join('');
}

async function lay(url, headers = {}) {
  const dap = await fetch(url, { headers, signal: AbortSignal.timeout(20_000) });
  if (dap.status === 404) return null;
  if (!dap.ok) throw new Error(`${url} trả ${dap.status}`);
  return dap;
}

async function banMoiNhat() {
  const token = process.env.GH_TOKEN;
  const dap = await lay(API, {
    Accept: 'application/vnd.github+json',
    ...(token ? { Authorization: `Bearer ${token}` } : {}),
  });
  // 404 là repo chưa có Release chính thức nào.
  if (!dap) return null;
  const release = await dap.json();
  const sums = await lay(`${GOC_TAI}/${release.tag_name}/SHA256SUMS.txt`);
  if (!sums) throw new Error('Release không có SHA256SUMS.txt');
  const vanTay = readFileSync(
    new URL('../../../data/android/apk-signing-cert.sha256', import.meta.url),
    'utf8',
  );
  return dungBan(release, await sums.text(), vanTay.trim());
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const ban = process.env.LAY_BAN_PHAT_HANH === '1' ? await banMoiNhat() : null;
  const data = new URL('../build/data/', import.meta.url);
  const chuyenHuong = new URL('../public/_redirects', import.meta.url);
  mkdirSync(data, { recursive: true });
  writeFileSync(new URL('ban-phat-hanh.json', data), `${JSON.stringify(ban, null, 2)}\n`);
  if (ban) writeFileSync(chuyenHuong, dungChuyenHuong(ban));
  else rmSync(chuyenHuong, { force: true });
  console.log(ban ? `Trang tải về: bản ${ban.phienBan}` : 'Trang tải về: chưa có bản chính thức');
}
