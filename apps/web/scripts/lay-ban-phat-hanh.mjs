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

const REPO = 'tsumind-org/app-lich'; // GHLINK-MAY: ghép địa chỉ API lúc dựng, không hiển thị
const API = `https://api.github.com/repos/${REPO}/releases?per_page=100`; // GHLINK-MAY: gọi lúc dựng, không hiển thị
const GOC_TAI = `https://github.com/${REPO}/releases/download`; // GHLINK-MAY: đích chuyển hướng, không hiển thị

const LOAI = ['arm64', 'universal'];
const KHUON_THE = /^v\d{2}\.\d{1,2}\.\d{4}$/;

/** Dựng số liệu trang từ câu trả lời của API và nội dung SHA256SUMS.txt. */
export function dungBan(release, sums, vanTay) {
  const the = release.tag_name;
  if (release.draft || release.prerelease || !KHUON_THE.test(the)) {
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

/**
 * Bản chính thức, mới nhất trước. Bỏ qua bản thử, bản nháp và Release mang thẻ
 * lạ: có người từng bấm nhầm "Create release" cho một thẻ `-beta`.
 */
export function locBanChinhThuc(releases) {
  const so = (r) => r.tag_name.slice(1).split('.').map(Number);
  return releases
    .filter((r) => !r.draft && !r.prerelease && KHUON_THE.test(r.tag_name))
    .sort((a, b) => {
      const [x, y] = [so(a), so(b)];
      return y[0] - x[0] || y[1] - x[1] || y[2] - x[2];
    });
}

/**
 * Các dòng `_redirects`: đúng từng tệp, không có mẫu mở. Gồm cả bản cũ để liên
 * kết đã chia sẻ không chết khi ra bản mới.
 */
export function dungChuyenHuong(releases) {
  return releases
    .flatMap((r) =>
      r.assets
        .map((a) => a.name)
        .filter((ten) => ten === 'SHA256SUMS.txt' || /^tsulich_[\w.-]+\.apk$/.test(ten))
        .map((ten) => `/${r.tag_name}/${ten}`),
    )
    .map((duong) => `/tai${duong} ${GOC_TAI}${duong} 302\n`)
    .join('');
}

/** Tải, thử lại khi mạng hoặc máy chủ trục trặc thoáng qua. */
async function lay(url, headers = {}) {
  for (let lan = 1; ; lan += 1) {
    let loi;
    try {
      const dap = await fetch(url, { headers, signal: AbortSignal.timeout(20_000) });
      if (dap.ok) return dap;
      loi = new Error(`${url} trả ${dap.status}`);
    } catch (e) {
      loi = e;
    }
    if (lan === 3) throw loi;
    await new Promise((xong) => setTimeout(xong, lan * 5_000));
  }
}

async function docGitHub() {
  const token = process.env.GH_TOKEN;
  const dap = await lay(API, {
    Accept: 'application/vnd.github+json',
    ...(token ? { Authorization: `Bearer ${token}` } : {}),
  });
  const releases = locBanChinhThuc(await dap.json());
  const [moiNhat] = releases;
  if (!moiNhat) return { ban: null, chuyenHuong: '' };
  const sums = await lay(`${GOC_TAI}/${moiNhat.tag_name}/SHA256SUMS.txt`);
  const vanTay = readFileSync(
    new URL('../../../data/android/apk-signing-cert.sha256', import.meta.url),
    'utf8',
  );
  return {
    ban: dungBan(moiNhat, await sums.text(), vanTay.trim()),
    chuyenHuong: dungChuyenHuong(releases),
  };
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const { ban, chuyenHuong } =
    process.env.LAY_BAN_PHAT_HANH === '1'
      ? await docGitHub()
      : { ban: null, chuyenHuong: '' };
  const data = new URL('../build/data/', import.meta.url);
  const tepChuyenHuong = new URL('../public/_redirects', import.meta.url);
  mkdirSync(data, { recursive: true });
  writeFileSync(new URL('ban-phat-hanh.json', data), `${JSON.stringify(ban, null, 2)}\n`);
  if (ban) writeFileSync(tepChuyenHuong, chuyenHuong);
  else rmSync(tepChuyenHuong, { force: true });
  console.log(ban ? `Trang tải về: bản ${ban.phienBan}` : 'Trang tải về: chưa có bản chính thức');
}
