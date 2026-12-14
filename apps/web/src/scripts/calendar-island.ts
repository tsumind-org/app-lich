/**
 * Hòn đảo tương tác của trang chủ: bấm sang tháng khác, bấm chọn một ngày.
 *
 * Nạp **sau** khung hình đầu và chỉ nạp lõi WebAssembly khi thật cần (bấm sang
 * tháng khác, hoặc đồng hồ máy cho thấy tháng dựng sẵn đã cũ). Người dùng chỉ
 * xem tháng hiện tại thì không tải một byte wasm nào.
 */
import {
  type CalendarDay,
  WEEKDAY_SHORT,
  describeLunarDate,
  isSunday,
  leadingEmptyCells,
  lunarLabel,
  solarMonthTitle,
  twoDigits,
} from '../lib/lich';

/** Hình dạng phần lõi WebAssembly mà hòn đảo này dùng. */
interface CalendarCore {
  monthInfo(year: number, month: number): string;
}

let corePromise: Promise<CalendarCore> | undefined;

/** Nạp lõi WebAssembly đúng một lần. */
async function loadCore(): Promise<CalendarCore> {
  if (!corePromise) {
    corePromise = (async () => {
      const mo_dun = await import('../../build/wasm/tsulich_wasm.js');
      await mo_dun.default();
      return { monthInfo: mo_dun.monthInfo };
    })();
  }
  return corePromise;
}

/** Trạng thái đang hiển thị. */
interface State {
  year: number;
  month: number;
  days: readonly CalendarDay[];
  selectedDay: number;
}

const root = document.querySelector<HTMLElement>('[data-calendar]');
const grid = document.querySelector<HTMLElement>('[data-calendar-grid]');
const titleEl = document.querySelector<HTMLElement>('[data-calendar-title]');
const detail = document.querySelector<HTMLElement>('[data-detail]');
const prevButton = document.querySelector<HTMLButtonElement>('[data-calendar-prev]');
const nextButton = document.querySelector<HTMLButtonElement>('[data-calendar-next]');
const todayButton = document.querySelector<HTMLButtonElement>('[data-calendar-today]');
const bootstrap = document.querySelector<HTMLScriptElement>('[data-calendar-data]');

/** Dải năm mà lõi đã kiểm chứng; trùng `tsulich_core::MIN_LUNAR_YEAR`. */
const MIN_YEAR = 1900;
const MAX_YEAR = 2100;

if (root && grid && titleEl && bootstrap?.textContent) {
  const initial = JSON.parse(bootstrap.textContent) as readonly CalendarDay[];
  const first = initial[0];

  if (first) {
    const state: State = {
      year: first.solarYear,
      month: first.solarMonth,
      days: initial,
      // Khởi tạo theo ô mà BẢN DỰNG đã đánh dấu, KHÔNG phải theo hôm nay. Trạng
      // thái phải khớp với thứ đang hiện trên màn hình; nếu không thì
      // `syncWithClock` bên dưới thấy "không có gì đổi" rồi bỏ qua, trong khi
      // DOM vẫn mang ngày dựng. Đó đúng là lỗi đã xảy ra thật - xem
      // `logs/STATE.md`, mục sự cố ngày 14/12/2026.
      selectedDay: markedDay() ?? findTodayOrFirst(initial),
    };

    enableControls();
    attachEvents(state);
    void syncWithClock(state);
  }
}

/** Bật các nút điều khiển: chúng bị ẩn khi không có JavaScript. */
function enableControls(): void {
  for (const button of [prevButton, nextButton, todayButton]) {
    if (button) {
      button.hidden = false;
    }
  }
}

/** Ngày mà bản dựng tĩnh đã đánh dấu, đọc thẳng từ DOM. */
function markedDay(): number | undefined {
  const cell = grid?.querySelector<HTMLElement>('.day-cell--today[data-day]');
  const value = cell?.dataset['day'];
  const day = value ? Number(value) : Number.NaN;
  return Number.isFinite(day) ? day : undefined;
}

/** Ngày hôm nay nếu nằm trong tháng, nếu không thì ngày 1. */
function findTodayOrFirst(days: readonly CalendarDay[]): number {
  const now = new Date();
  const match = days.find(
    (day) =>
      day.solarYear === now.getFullYear() &&
      day.solarMonth === now.getMonth() + 1 &&
      day.solarDay === now.getDate(),
  );
  return match?.solarDay ?? 1;
}

/** Gắn sự kiện cho nút và cho từng ô ngày. */
function attachEvents(state: State): void {
  prevButton?.addEventListener('click', () => {
    void moveMonth(state, -1);
  });
  nextButton?.addEventListener('click', () => {
    void moveMonth(state, 1);
  });
  todayButton?.addEventListener('click', () => {
    const now = new Date();
    void showMonth(state, now.getFullYear(), now.getMonth() + 1, now.getDate());
  });

  grid?.addEventListener('click', (event) => {
    const cell = (event.target as HTMLElement | null)?.closest<HTMLElement>('[data-day]');
    const value = cell?.dataset['day'];
    if (value) {
      selectDay(state, Number(value));
    }
  });
}

/** Nếu đồng hồ máy đã sang tháng khác bản dựng, vẽ lại cho đúng. */
async function syncWithClock(state: State): Promise<void> {
  const now = new Date();
  const year = now.getFullYear();
  const month = now.getMonth() + 1;
  const day = now.getDate();

  // Khác THÁNG: phải nạp lõi WebAssembly để tính tháng mới.
  if (state.year !== year || state.month !== month) {
    await showMonth(state, year, month, day);
    return;
  }

  // Cùng tháng nhưng khác NGÀY: số liệu cả tháng đã nằm sẵn trong trang, nên chỉ
  // cần chọn lại ngày. `MUST NOT` gọi `showMonth` ở nhánh này - nó kéo theo 28 KB
  // wasm cho một việc mà dữ liệu đã có, phá lời hứa "chỉ xem tháng hiện tại thì
  // không tải một byte wasm nào" ghi ở đầu tệp.
  //
  // Nhánh này tồn tại vì trang là HTML dựng sẵn: ngày được đánh dấu là ngày của
  // LÚC DỰNG, không phải lúc người ta mở trang. Bản dựng lại chạy hằng ngày lúc
  // nửa đêm giờ Việt Nam, nhưng người xem ở múi giờ khác - hoặc mở trang trong
  // quãng vài phút trước lượt dựng - vẫn thấy ngày cũ nếu thiếu nhánh này.
  if (state.selectedDay !== day && state.days.some((item) => item.solarDay === day)) {
    selectDay(state, day);
  }
}

/** Đi tới tháng trước hoặc tháng sau. */
async function moveMonth(state: State, step: number): Promise<void> {
  let year = state.year;
  let month = state.month + step;

  if (month < 1) {
    month = 12;
    year -= 1;
  } else if (month > 12) {
    month = 1;
    year += 1;
  }

  await showMonth(state, year, month, 1);
}

/** Vẽ một tháng, lấy số liệu từ lõi WebAssembly. */
async function showMonth(state: State, year: number, month: number, day: number): Promise<void> {
  if (year < MIN_YEAR || year > MAX_YEAR) {
    announce(`Lõi lịch chỉ tính từ năm ${MIN_YEAR} đến ${MAX_YEAR}.`);
    return;
  }

  try {
    const core = await loadCore();
    const days = JSON.parse(core.monthInfo(year, month)) as readonly CalendarDay[];
    state.year = year;
    state.month = month;
    state.days = days;
    state.selectedDay = Math.min(day, days.length);
    render(state);
  } catch (error) {
    announce(error instanceof Error ? error.message : 'Không tính được tháng này.');
  }
}

/** Chọn một ngày trong tháng đang hiển thị. */
function selectDay(state: State, day: number): void {
  state.selectedDay = day;
  renderSelection(state);
  renderDetail(state);
}

/** Vẽ lại toàn bộ lưới và thẻ chi tiết. */
function render(state: State): void {
  if (!grid || !titleEl) {
    return;
  }

  titleEl.textContent = solarMonthTitle(state.year, state.month);
  grid.setAttribute('aria-label', titleEl.textContent);

  const parts: string[] = WEEKDAY_SHORT.map(
    (name) => `<div class="calendar__weekday" role="columnheader">${name}</div>`,
  );

  const first = state.days[0];
  const empties = first ? leadingEmptyCells(first) : 0;
  for (let i = 0; i < empties; i += 1) {
    parts.push(
      '<div class="day-cell day-cell--empty" role="gridcell" aria-hidden="true" data-empty><span></span></div>',
    );
  }

  for (const day of state.days) {
    const classes = ['day-cell'];
    if (day.publicHoliday) {
      classes.push('day-cell--holiday');
    }
    if (isSunday(day)) {
      classes.push('day-cell--sunday');
    }
    if (day.solarDay === state.selectedDay) {
      classes.push('day-cell--today');
    }

    const holiday = day.holidays[0];
    parts.push(
      `<button class="${classes.join(' ')}" type="button" role="gridcell" data-day="${day.solarDay}" aria-pressed="${day.solarDay === state.selectedDay}">` +
        `<span class="day-cell__solar">${day.solarDay}</span>` +
        `<span class="day-cell__lunar">${escapeHtml(lunarLabel(day))}</span>` +
        (holiday ? `<span class="day-cell__holiday">${escapeHtml(holiday)}</span>` : '') +
        '</button>',
    );
  }

  grid.innerHTML = parts.join('');
  renderDetail(state);
}

/** Cập nhật viền ô đang chọn mà không vẽ lại cả lưới. */
function renderSelection(state: State): void {
  for (const cell of grid?.querySelectorAll<HTMLElement>('[data-day]') ?? []) {
    const chosen = Number(cell.dataset['day']) === state.selectedDay;
    cell.classList.toggle('day-cell--today', chosen);
    cell.setAttribute('aria-pressed', String(chosen));
  }
}

/** Ghi thẻ chi tiết theo ngày đang chọn. */
function renderDetail(state: State): void {
  const day = state.days.find((item) => item.solarDay === state.selectedDay);
  if (!detail || !day) {
    return;
  }

  setText(detail, 'weekday', day.weekday);
  setText(detail, 'solar', `${twoDigits(day.solarDay)}/${twoDigits(day.solarMonth)}`);
  setText(detail, 'lunar', describeLunarDate(day));
  setText(detail, 'dayStemBranch', day.dayStemBranch);
  setText(detail, 'monthStemBranch', day.monthStemBranch);
  setText(detail, 'yearStemBranch', day.yearStemBranch);
  setText(detail, 'solarTerm', day.solarTerm);
  setList(detail, 'luckyHours', day.luckyHours);
  setList(detail, 'holidays', day.holidays);

  const block = detail.querySelector<HTMLElement>('[data-field="holidayBlock"]');
  if (block) {
    block.hidden = day.holidays.length === 0;
  }
}

/** Ghi chữ vào một ô có `data-field`. */
function setText(scope: HTMLElement, field: string, value: string): void {
  const node = scope.querySelector<HTMLElement>(`[data-field="${field}"]`);
  if (node) {
    node.textContent = value;
  }
}

/** Ghi danh sách vào một ô có `data-field`. */
function setList(scope: HTMLElement, field: string, values: readonly string[]): void {
  const node = scope.querySelector<HTMLElement>(`[data-field="${field}"]`);
  if (node) {
    node.replaceChildren(
      ...values.map((value) => {
        const item = document.createElement('li');
        item.textContent = value;
        return item;
      }),
    );
  }
}

/** Báo lỗi ngay trong thẻ chi tiết, không dùng `alert`. */
function announce(message: string): void {
  if (detail) {
    setText(detail, 'lunar', message);
  }
}

/** Thoát ký tự cho phần HTML ghép bằng chuỗi. */
function escapeHtml(value: string): string {
  return value
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}
