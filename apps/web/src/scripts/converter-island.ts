/**
 * Hòn đảo tương tác của trang đổi ngày.
 *
 * Nạp lõi WebAssembly ở lần bấm đầu tiên, không nạp sẵn: người mở trang chỉ để
 * đọc thì không tải một byte wasm nào.
 */
import { type CalendarDay, describeLunarDate, twoDigits } from '../lib/lich';

/** Hình dạng phần lõi mà trang này dùng. */
interface ConverterCore {
  dayInfo(year: number, month: number, day: number): string;
  lunarToSolar(year: number, month: number, day: number, leap: boolean): string;
}

let corePromise: Promise<ConverterCore> | undefined;

/** Nạp lõi WebAssembly đúng một lần. */
async function loadCore(): Promise<ConverterCore> {
  if (!corePromise) {
    corePromise = (async () => {
      const mo_dun = await import('../../build/wasm/tsulich_wasm.js');
      await mo_dun.default();
      return { dayInfo: mo_dun.dayInfo, lunarToSolar: mo_dun.lunarToSolar };
    })();
  }
  return corePromise;
}

const solarForm = document.querySelector<HTMLFormElement>('[data-form="solar-to-lunar"]');
const lunarForm = document.querySelector<HTMLFormElement>('[data-form="lunar-to-solar"]');

solarForm?.addEventListener('submit', (event) => {
  event.preventDefault();
  void convertSolarToLunar(solarForm);
});

lunarForm?.addEventListener('submit', (event) => {
  event.preventDefault();
  void convertLunarToSolar(lunarForm);
});

/** Đổi ngày dương sang ngày âm và in kết quả. */
async function convertSolarToLunar(form: HTMLFormElement): Promise<void> {
  const data = new FormData(form);
  const year = Number(data.get('year'));
  const month = Number(data.get('month'));
  const day = Number(data.get('day'));

  if (!Number.isInteger(year) || !Number.isInteger(month) || !Number.isInteger(day)) {
    showError(form, 'Nhập đủ ngày, tháng, năm bằng số.');
    return;
  }

  try {
    const core = await loadCore();
    const result = JSON.parse(core.dayInfo(year, month, day)) as CalendarDay;
    showResult(
      form,
      `${result.weekday}, ngày ${twoDigits(day)}/${twoDigits(month)}/${year} là ` +
        `${describeLunarDate(result)}. Ngày ${result.dayStemBranch}, tiết khí ${result.solarTerm}.` +
        (result.holidays.length > 0 ? ` Dịp: ${result.holidays.join(', ')}.` : ''),
    );
  } catch (error) {
    showError(form, message(error));
  }
}

/** Đổi ngày âm sang ngày dương và in kết quả. */
async function convertLunarToSolar(form: HTMLFormElement): Promise<void> {
  const data = new FormData(form);
  const year = Number(data.get('year'));
  const month = Number(data.get('month'));
  const day = Number(data.get('day'));
  const leap = data.get('leap') !== null;

  if (!Number.isInteger(year) || !Number.isInteger(month) || !Number.isInteger(day)) {
    showError(form, 'Nhập đủ ngày, tháng, năm bằng số.');
    return;
  }

  try {
    const core = await loadCore();
    const solar = JSON.parse(core.lunarToSolar(year, month, day, leap)) as {
      year: number;
      month: number;
      day: number;
    };
    const detail = JSON.parse(core.dayInfo(solar.year, solar.month, solar.day)) as CalendarDay;
    showResult(
      form,
      `Ngày ${day} tháng ${month}${leap ? ' nhuận' : ''} năm âm ${year} là ` +
        `${detail.weekday}, ngày ${twoDigits(solar.day)}/${twoDigits(solar.month)}/${solar.year} ` +
        `dương lịch. Ngày ${detail.dayStemBranch}.`,
    );
  } catch (error) {
    showError(form, message(error));
  }
}

/** In kết quả thành công. */
function showResult(form: HTMLFormElement, text: string): void {
  const output = form.querySelector<HTMLElement>('[data-output]');
  if (output) {
    output.hidden = false;
    output.classList.remove('result--error');
    output.textContent = text;
  }
}

/** In lỗi, vẫn bằng tiếng Việt như lõi trả về. */
function showError(form: HTMLFormElement, text: string): void {
  const output = form.querySelector<HTMLElement>('[data-output]');
  if (output) {
    output.hidden = false;
    output.classList.add('result--error');
    output.textContent = text.charAt(0).toUpperCase() + text.slice(1);
  }
}

/** Lấy thông báo từ lỗi mà lõi ném ra. */
function message(error: unknown): string {
  if (typeof error === 'string') {
    return error;
  }
  if (error instanceof Error) {
    return error.message;
  }
  return 'Không đổi được ngày này.';
}
