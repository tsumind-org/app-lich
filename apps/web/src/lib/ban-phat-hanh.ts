/** Bản chính thức mới nhất, do `scripts/lay-ban-phat-hanh.mjs` ghi trước khi dựng. */
import duLieu from '../../build/data/ban-phat-hanh.json';

/** Một gói cài. */
export interface GoiCai {
  loai: 'arm64' | 'universal';
  ten: string;
  url: string;
  kichThuoc: number;
  sha256: string;
}

/** Số liệu của trang tải về. */
export interface BanPhatHanh {
  phienBan: string;
  ngay: string;
  vanTay: string;
  tep: GoiCai[];
  sums: string;
}

/** `null` khi chưa có bản chính thức nào. */
export const banPhatHanh = duLieu as unknown as BanPhatHanh | null;

/** Dung lượng dạng "22,1 MB". */
export function dungLuong(byte: number): string {
  return `${(byte / 1e6).toFixed(1).replace('.', ',')} MB`;
}
