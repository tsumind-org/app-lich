import assert from 'node:assert/strict';
import test from 'node:test';
import { dungBan, dungChuyenHuong, locBanChinhThuc } from './lay-ban-phat-hanh.mjs';

const A = 'a'.repeat(64);
const B = 'b'.repeat(64);
const VAN_TAY = 'c'.repeat(64);
const ten = (loai) => `tsulich_26.12.2305_android-${loai}.apk`;
const SUMS = `${A}  ${ten('arm64')}\n${B}  ${ten('universal')}\n`;

const release = (doi = {}) => ({
  tag_name: 'v26.12.2305',
  draft: false,
  prerelease: false,
  published_at: '2026-12-23T18:00:00Z',
  assets: [
    { name: ten('arm64'), size: 22135921, digest: `sha256:${A}` },
    { name: ten('universal'), size: 59680616, digest: `sha256:${B}` },
    { name: 'SHA256SUMS.txt', size: 818, digest: `sha256:${B}` },
    { name: 'SHA256SUMS.txt.sigstore.json', size: 1, digest: `sha256:${B}` },
  ],
  ...doi,
});

test('bản hợp lệ: đường dẫn trên miền này, ngày theo giờ Việt Nam', () => {
  const ban = dungBan(release(), SUMS, VAN_TAY);
  assert.equal(ban.phienBan, '26.12.2305');
  assert.equal(ban.ngay, '24/12/2026');
  assert.deepEqual(
    ban.tep.map((t) => t.sha256),
    [A, B],
  );
  assert.ok(!JSON.stringify(ban).includes('github'));
});

test('chuyển hướng đúng ba tệp, không có mẫu mở', () => {
  const dong = dungChuyenHuong([release()]).trim().split('\n');
  assert.equal(dong.length, 3);
  for (const d of dong) {
    const [tu, toi, ma] = d.split(' ');
    assert.match(tu, /^\/tai\/v26\.12\.2305\/[\w.-]+$/);
    assert.ok(toi.endsWith(`/app-lich/releases/download${tu.slice('/tai'.length)}`));
    assert.equal(ma, '302');
  }
});

test('lọc: bỏ bản thử, nháp, Release tạo nhầm; mới nhất theo số bản', () => {
  const r = (tag_name, doi = {}) => release({ tag_name, ...doi });
  const loc = locBanChinhThuc([
    r('v26.12.2304-beta.1'), // tạo nhầm: thẻ bản thử nhưng không đánh dấu prerelease
    r('v26.9.3001'),
    r('v26.12.2306', { draft: true }),
    r('v26.12.2305'),
    r('v26.12.2307', { prerelease: true }),
  ]);
  assert.deepEqual(
    loc.map((x) => x.tag_name),
    ['v26.12.2305', 'v26.9.3001'],
  );
  assert.deepEqual(locBanChinhThuc([]), []);
});

test('từ chối bản thử, bản nháp, thẻ lạ', () => {
  for (const doi of [{ prerelease: true }, { draft: true }, { tag_name: 'v26.12.2304-beta.1' }]) {
    assert.throws(() => dungBan(release(doi), SUMS, VAN_TAY), /không phải bản chính thức/);
  }
});

test('từ chối khi thiếu tệp hoặc mã băm lệch', () => {
  assert.throws(() => dungBan(release({ assets: [] }), SUMS, VAN_TAY), /thiếu/);
  assert.throws(() => dungBan(release(), '', VAN_TAY), /thiếu/);
  assert.throws(() => dungBan(release(), SUMS.replace(A, B), VAN_TAY), /lệch/);
});
