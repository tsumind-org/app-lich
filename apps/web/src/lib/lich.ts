/**
 * Kiểu dữ liệu và hàm thuần dùng chung cho cả lúc dựng tĩnh và lúc chạy trong
 * trình duyệt.
 *
 * Mọi số liệu lịch đều do lõi Rust tính; tệp này **không** chứa một phép tính
 * lịch nào, chỉ mô tả hình dạng dữ liệu và xếp nó vào lưới bảy cột.
 */

/** Một ngày, đúng hình dạng JSON mà lõi trả về. */
export interface CalendarDay {
  readonly solarYear: number;
  readonly solarMonth: number;
  readonly solarDay: number;
  readonly lunarYear: number;
  readonly lunarMonth: number;
  readonly lunarDay: number;
  readonly lunarLeap: boolean;
  readonly lunarMonthDayCount: number;
  readonly weekday: string;
  readonly yearStemBranch: string;
  readonly monthStemBranch: string;
  readonly dayStemBranch: string;
  readonly solarTerm: string;
  readonly solarTermStartsToday: boolean;
  readonly luckyHours: readonly string[];
  readonly holidays: readonly string[];
  readonly publicHoliday: boolean;
}

/** Tóm tắt một năm âm lịch. */
export interface LunarYearSummary {
  readonly lunarYear: number;
  readonly leapMonth: number;
  readonly monthCount: number;
  readonly dayCount: number;
  readonly newYear: { readonly year: number; readonly month: number; readonly day: number };
}

/** Một tiết khí và ngày bắt đầu. */
export interface SolarTermDay {
  readonly name: string;
  readonly major: boolean;
  readonly day: { readonly year: number; readonly month: number; readonly day: number };
}

/** Dữ liệu năm dựng sẵn lúc build. */
export interface YearData {
  readonly solarYear: number;
  readonly lunarYear: LunarYearSummary;
  readonly solarTerms: readonly SolarTermDay[];
  readonly supported: { readonly minYear: number; readonly maxYear: number };
}

/** Mốc dựng của bản tĩnh. */
export interface BuildStamp {
  readonly builtAt: string;
  readonly solarYear: number;
  readonly solarMonth: number;
  readonly solarDay: number;
}

/** Tên bảy thứ, bắt đầu từ thứ hai như lịch Việt Nam in. */
export const WEEKDAY_NAMES = [
  'Thứ hai',
  'Thứ ba',
  'Thứ tư',
  'Thứ năm',
  'Thứ sáu',
  'Thứ bảy',
  'Chủ nhật',
] as const;

/** Tên bảy thứ dạng ngắn cho tiêu đề cột. */
export const WEEKDAY_SHORT = ['Hai', 'Ba', 'Tư', 'Năm', 'Sáu', 'Bảy', 'CN'] as const;

/**
 * Số ô trống phải chèn trước ngày 1 để tháng rơi đúng cột.
 *
 * Lịch Việt Nam in bắt đầu tuần từ thứ hai, nên chủ nhật là cột thứ bảy.
 */
export function leadingEmptyCells(firstDayOfMonth: CalendarDay): number {
  const index = WEEKDAY_NAMES.indexOf(firstDayOfMonth.weekday as (typeof WEEKDAY_NAMES)[number]);
  return index < 0 ? 0 : index;
}

/** Ngày này có phải chủ nhật hay không. */
export function isSunday(day: CalendarDay): boolean {
  return day.weekday === 'Chủ nhật';
}

/** Nhãn ngắn cho ô lịch: mùng 1 ghi cả tháng âm, các ngày khác chỉ ghi số. */
export function lunarLabel(day: CalendarDay): string {
  if (day.lunarDay === 1) {
    return `1/${day.lunarMonth}${day.lunarLeap ? ' nhuận' : ''}`;
  }
  return String(day.lunarDay);
}

/** Tên tháng dương dạng "Tháng 12 năm 2026". */
export function solarMonthTitle(year: number, month: number): string {
  return `Tháng ${month} năm ${year}`;
}

/** Ngày âm đầy đủ dạng "Mùng 3 tháng 11 năm Bính Ngọ". */
export function describeLunarDate(day: CalendarDay): string {
  const dayPart = day.lunarDay <= 10 ? `Mùng ${day.lunarDay}` : `Ngày ${day.lunarDay}`;
  const monthPart = `tháng ${day.lunarMonth}${day.lunarLeap ? ' nhuận' : ''}`;
  return `${dayPart} ${monthPart} năm ${day.yearStemBranch}`;
}

/** Hai chữ số, thêm 0 ở trước khi cần. */
export function twoDigits(value: number): string {
  return String(value).padStart(2, '0');
}
