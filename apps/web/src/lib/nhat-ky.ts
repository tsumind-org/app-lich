/**
 * Đọc `CHANGELOG.md` thành dữ liệu cho trang `/nhat-ky`.
 *
 * Nguồn chân lý là `CHANGELOG.md` ở gốc repo (`VERSIONING.md` mục 3);
 * `scripts/build-web-data.sh` chép nó vào `apps/web/build/data/changelog.md`
 * rồi trang dựng từ bản chép đó. Không có bản nội dung thứ hai viết tay, nên
 * trang và tệp gốc không thể lệch nhau.
 *
 * Khuôn nhận: `## [<phiên bản>] - DD/MM/YYYY` hoặc `## [Chưa phát hành]`, trong
 * mỗi mục là các nhóm `### Thêm | Sửa | Đổi | Bỏ | Bảo mật` và danh sách gạch
 * đầu dòng (một mục có thể trải nhiều dòng).
 */

/** Một nhóm thay đổi trong một bản phát hành. */
export interface ChangeGroup {
  /** Tên nhóm: Thêm, Sửa, Đổi, Bỏ, Bảo mật. */
  readonly kind: string;
  /** Các mục thay đổi, đã gộp dòng nối. */
  readonly items: readonly string[];
}

/** Một mục trong nhật ký: bản phát hành, hoặc phần chưa phát hành. */
export interface Release {
  /** Số phiên bản, hoặc `Chưa phát hành`. */
  readonly version: string;
  /** Ngày phát hành dạng `DD/MM/YYYY`; rỗng khi chưa phát hành. */
  readonly date: string;
  /** `true` khi đây là phần chưa phát hành. */
  readonly unreleased: boolean;
  readonly groups: readonly ChangeGroup[];
}

const TIEU_DE_BAN = /^##\s+\[([^\]]+)\]\s*(?:-\s*(.+))?$/;
const TIEU_DE_NHOM = /^###\s+(.+)$/;

/** Dọn khoảng trắng dư trong một mục đã gộp nhiều dòng. */
function gonDong(dong: string): string {
  return dong.replace(/\s+/g, ' ').trim();
}

/**
 * Bóc `CHANGELOG.md` thành danh sách bản phát hành, giữ nguyên thứ tự trong tệp
 * (mới nhất trên cùng theo `VERSIONING.md`).
 */
export function docNhatKy(markdown: string): readonly Release[] {
  const releases: Release[] = [];
  let banHienTai: { version: string; date: string; unreleased: boolean; groups: ChangeGroup[] } | undefined;
  let nhomHienTai: { kind: string; items: string[] } | undefined;

  const dongLai = (): void => {
    if (banHienTai && nhomHienTai && nhomHienTai.items.length > 0) {
      banHienTai.groups.push({ kind: nhomHienTai.kind, items: nhomHienTai.items });
    }
    nhomHienTai = undefined;
  };

  for (const dong of markdown.split('\n')) {
    const banMoi = TIEU_DE_BAN.exec(dong);
    if (banMoi) {
      dongLai();
      if (banHienTai) {
        releases.push(banHienTai);
      }
      const ten = (banMoi[1] ?? '').trim();
      banHienTai = {
        version: ten,
        date: (banMoi[2] ?? '').trim(),
        unreleased: /chưa phát hành/i.test(ten),
        groups: [],
      };
      continue;
    }

    if (!banHienTai) {
      continue;
    }

    const nhomMoi = TIEU_DE_NHOM.exec(dong);
    if (nhomMoi) {
      dongLai();
      nhomHienTai = { kind: (nhomMoi[1] ?? '').trim(), items: [] };
      continue;
    }

    if (!nhomHienTai) {
      continue;
    }

    const batDauMuc = /^-\s+(.*)$/.exec(dong);
    if (batDauMuc) {
      nhomHienTai.items.push(gonDong(batDauMuc[1] ?? ''));
      continue;
    }

    // Dòng nối của mục trước: trong tệp nguồn nó thụt lề hai khoảng trắng.
    const noiTiep = /^\s+\S/.test(dong);
    const mucCuoi = nhomHienTai.items.length - 1;
    if (noiTiep && mucCuoi >= 0) {
      nhomHienTai.items[mucCuoi] = gonDong(`${nhomHienTai.items[mucCuoi] ?? ''} ${dong}`);
    }
  }

  dongLai();
  if (banHienTai) {
    releases.push(banHienTai);
  }

  return releases;
}

/**
 * Bỏ dấu nháy ngược của Markdown nội dòng.
 *
 * Trang in văn bản thuần (`set:html` không được dùng với nội dung Markdown chưa
 * làm sạch), nên tên tệp và tên hàm trong nhật ký hiện ra không có dấu nháy.
 */
export function boMaNoiDong(van: string): string {
  return van.replace(/`([^`]+)`/g, '$1');
}
