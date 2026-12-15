//! Biên API cho app Flutter và website: một tầng mỏng, đặt tên an toàn, chặn panic.
//!
//! # Ba ràng buộc của tầng này
//!
//! 1. **Tên không trùng từ khoá Dart** (`LANGUAGE_SELECTION.md` mục 5.4 điểm 3).
//!    `flutter_rust_bridge` đổi tên trùng từ khoá Dart thành dạng có hậu tố `_`
//!    (`on` thành `on_`), làm API Dart khó đọc và lệch tài liệu. Test
//!    `tests/api_ten_an_toan_voi_dart.rs` quét chính tệp này và chặn nếu có tên
//!    trùng, kể cả sau khi đổi sang dạng `camelCase` của Dart.
//! 2. **Chặn panic** (`TESTING_QUALITY.md` mục 5, phiếu KN-0021). Mọi hàm ở đây
//!    đi qua [`guarded`], nên một lỗi nội bộ của lõi thành
//!    [`CalendarError::InternalPanic`] chứ không làm sập app. Lớp chặn này chỉ
//!    chạy khi bản dựng dùng `panic = "unwind"`; `lib.rs` có `compile_error!`
//!    chặn bản dựng đặt `panic = "abort"`.
//! 3. **Kiểu dữ liệu phẳng**: chỉ số nguyên, số thực, `bool`, `String` và `Vec`
//!    của chúng. Không generic, không lifetime, không trait object - để cầu nối
//!    sinh mã được mà không cần kiểu trung gian.
//!
//! Kết quả tuần tự hoá thành JSON ở [`json`]: hai cầu nối (`tsulich-wasm` cho
//! website, `tsulich-ffi` cho app) dùng chung mô-đun đó, nên hợp đồng dữ liệu
//! chỉ có một bản sự thật.
//!
//! Múi giờ **không** ẩn trong tầng này: tên hàm nói rõ đang dùng quy tắc nào.
//! Hàm `*_vietnam` dùng [`TimeZoneRule::Vietnam`]; muốn múi giờ khác thì gọi
//! thẳng [`crate::lunar`].

pub mod json;

use std::panic::{self, AssertUnwindSafe};

use crate::error::CalendarError;
use crate::holiday::{self, DayContext};
use crate::julian;
use crate::lucky_hour;
use crate::lunar::{self, LunarDate, LunarMonth, SolarDate};
use crate::sexagenary;
use crate::solar_term::{self, SolarTerm};
use crate::time_zone::TimeZoneRule;

/// Quy tắc múi giờ của mọi hàm `*_vietnam` trong mô-đun này.
const VIETNAM: TimeZoneRule = TimeZoneRule::Vietnam;

/// Thông tin một ngày, đủ để vẽ một ô lịch hoặc một trang chi tiết.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct CalendarDay {
    /// Năm dương lịch.
    pub solar_year: i32,
    /// Tháng dương lịch, 1-12.
    pub solar_month: u32,
    /// Ngày dương lịch.
    pub solar_day: u32,
    /// Năm âm lịch.
    pub lunar_year: i32,
    /// Tháng âm lịch, 1-12.
    pub lunar_month: u32,
    /// Ngày âm lịch, 1-30.
    pub lunar_day: u32,
    /// Tháng âm này là tháng nhuận hay không.
    pub lunar_leap: bool,
    /// Số ngày của tháng âm này: 29 hoặc 30.
    pub lunar_month_day_count: u32,
    /// Thứ trong tuần, ví dụ `"Thứ sáu"`.
    pub weekday_name: String,
    /// Can chi của năm âm, ví dụ `"Bính Ngọ"`.
    pub year_stem_branch: String,
    /// Can chi của tháng âm.
    pub month_stem_branch: String,
    /// Can chi của ngày.
    pub day_stem_branch: String,
    /// Tiết khí đang có hiệu lực, ví dụ `"Đại tuyết"`.
    pub solar_term_name: String,
    /// Tiết khí có bắt đầu đúng trong ngày này hay không.
    pub solar_term_starts_today: bool,
    /// Sáu giờ hoàng đạo, ví dụ `"Tý (23-01)"`.
    pub lucky_hour_names: Vec<String>,
    /// Tên các dịp lễ rơi vào ngày này.
    pub holiday_names: Vec<String>,
    /// Có phải ngày nghỉ lễ theo Bộ luật Lao động hay không.
    pub public_holiday: bool,
}

/// Một ngày dương lịch, dạng phẳng cho cầu nối.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct SolarDay {
    /// Năm dương lịch.
    pub solar_year: i32,
    /// Tháng dương lịch, 1-12.
    pub solar_month: u32,
    /// Ngày dương lịch.
    pub solar_day: u32,
}

/// Tóm tắt một năm âm lịch.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct LunarYearSummary {
    /// Năm âm lịch.
    pub lunar_year: i32,
    /// Tháng nhuận, `0` nếu năm thường.
    pub leap_month: u32,
    /// Số tháng của năm: 12 hoặc 13.
    pub month_count: u32,
    /// Số ngày của năm.
    pub day_count: u32,
    /// Ngày dương lịch của mùng 1 Tết.
    pub new_year_day: SolarDay,
}

/// Một tiết khí và ngày nó bắt đầu.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SolarTermDay {
    /// Tên tiết khí.
    pub term_name: String,
    /// Đây có phải Trung khí (mốc quyết định tháng nhuận) hay không.
    pub major_term: bool,
    /// Ngày dương lịch bắt đầu tiết khí.
    pub start_day: SolarDay,
}

/// Dải năm âm lịch mà lõi đã kiểm chứng.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct SupportedYears {
    /// Năm âm nhỏ nhất.
    pub min_year: i32,
    /// Năm âm lớn nhất.
    pub max_year: i32,
}

impl From<SolarDate> for SolarDay {
    fn from(value: SolarDate) -> Self {
        Self {
            solar_year: value.year,
            solar_month: value.month,
            solar_day: value.day,
        }
    }
}

/// Chạy một phép tính của lõi trong lớp chặn panic.
///
/// Đặt riêng một hàm để mọi đường vào API đi qua đúng một chỗ, và để
/// [`panic_guard_self_check`] kiểm được chính lớp chặn.
fn guarded<T>(work: impl FnOnce() -> Result<T, CalendarError>) -> Result<T, CalendarError> {
    panic::catch_unwind(AssertUnwindSafe(work)).unwrap_or(Err(CalendarError::InternalPanic))
}

/// Dải năm âm lịch mà lõi đã kiểm chứng bằng bộ dữ liệu đối chiếu.
#[must_use]
pub fn supported_years() -> SupportedYears {
    SupportedYears {
        min_year: lunar::MIN_LUNAR_YEAR,
        max_year: lunar::MAX_LUNAR_YEAR,
    }
}

/// Thông tin đầy đủ của một ngày dương lịch, theo lịch Việt Nam.
///
/// # Lỗi
///
/// Trả lỗi khi ngày không tồn tại hoặc ngoài dải hỗ trợ, xem [`CalendarError`].
pub fn day_info_vietnam(
    solar_year: i32,
    solar_month: u32,
    solar_day: u32,
) -> Result<CalendarDay, CalendarError> {
    guarded(|| {
        let duong = SolarDate::new(solar_year, solar_month, solar_day)?;
        let am = lunar::solar_to_lunar(duong, VIETNAM)?;
        let thang = lunar_month_of(am)?;
        Ok(build_day(duong, am, thang.day_count))
    })
}

/// Thông tin mọi ngày của một tháng dương lịch, theo lịch Việt Nam.
///
/// Dùng hàm này cho màn lịch tháng: nó dựng bảng tháng âm một lần rồi tra, thay
/// vì tính lại cho từng ô ngày.
///
/// # Lỗi
///
/// Trả lỗi khi tháng không hợp lệ hoặc ngoài dải hỗ trợ.
pub fn month_info_vietnam(
    solar_year: i32,
    solar_month: u32,
) -> Result<Vec<CalendarDay>, CalendarError> {
    guarded(|| {
        let dau = SolarDate::new(solar_year, solar_month, 1)?;
        let so_ngay = days_in_solar_month(solar_year, solar_month).ok_or(
            CalendarError::SolarDateOutOfRange {
                year: solar_year,
                month: solar_month,
                day: 1,
            },
        )?;
        let cuoi = SolarDate::new(solar_year, solar_month, so_ngay)?;

        let (gioi_han_dau, gioi_han_cuoi) = lunar::supported_solar_jdn_range(VIETNAM);
        if dau.to_jdn() < gioi_han_dau || cuoi.to_jdn() > gioi_han_cuoi {
            return Err(CalendarError::SolarDateOutOfRange {
                year: solar_year,
                month: solar_month,
                day: 1,
            });
        }

        let cac_thang = lunar_months_covering(dau.to_jdn(), cuoi.to_jdn())?;
        let mut ket_qua = Vec::with_capacity(so_ngay as usize);

        for ngay in 1..=so_ngay {
            let duong = SolarDate::new(solar_year, solar_month, ngay)?;
            let jdn = duong.to_jdn();
            let (thang, nam_am) = cac_thang
                .iter()
                .find(|(thang, _)| jdn >= thang.start_jdn && jdn <= thang.end_jdn())
                .ok_or(CalendarError::SolarDateOutOfRange {
                    year: solar_year,
                    month: solar_month,
                    day: ngay,
                })?;

            // `find` đã chặn `jdn >= start_jdn` nên hiệu luôn >= 0 và vừa `u32`.
            // Không vừa nghĩa là ngày đó thật sự ngoài dải, và đây là chỗ có sẵn
            // kênh lỗi để nói ra - `unwrap_or(1)` cũ thì trả về "mùng 1".
            let ngay_am = u32::try_from(jdn - thang.start_jdn + 1).map_err(|_| {
                CalendarError::SolarDateOutOfRange {
                    year: solar_year,
                    month: solar_month,
                    day: ngay,
                }
            })?;
            let am = LunarDate::new(*nam_am, thang.number, ngay_am, thang.leap);
            ket_qua.push(build_day(duong, am, thang.day_count));
        }

        Ok(ket_qua)
    })
}

/// Đổi một ngày âm lịch sang ngày dương lịch, theo lịch Việt Nam.
///
/// # Lỗi
///
/// Trả lỗi khi ngày âm đó không tồn tại hoặc năm ngoài dải hỗ trợ.
pub fn lunar_to_solar_vietnam(
    lunar_year: i32,
    lunar_month: u32,
    lunar_day: u32,
    lunar_leap: bool,
) -> Result<SolarDay, CalendarError> {
    guarded(|| {
        let am = LunarDate::new(lunar_year, lunar_month, lunar_day, lunar_leap);
        Ok(lunar::lunar_to_solar(am, VIETNAM)?.into())
    })
}

/// Tóm tắt một năm âm lịch, theo lịch Việt Nam.
///
/// # Lỗi
///
/// Trả lỗi khi năm ngoài dải hỗ trợ.
pub fn lunar_year_info_vietnam(lunar_year: i32) -> Result<LunarYearSummary, CalendarError> {
    guarded(|| {
        let nam = lunar::lunar_year(lunar_year, VIETNAM)?;
        Ok(LunarYearSummary {
            lunar_year,
            leap_month: nam.leap_month().unwrap_or(0),
            // Bảng tháng có 12 hoặc 13 phần tử nên cửa này không thể trượt;
            // con số 12 dự phòng cũ che đúng cái năm nhuận bị dựng hỏng.
            month_count: u32::try_from(nam.months.len()).expect("một năm âm có 12 hoặc 13 tháng"),
            day_count: nam.day_count(),
            new_year_day: SolarDate::from_jdn(nam.new_year_jdn()).into(),
        })
    })
}

/// Hai mươi bốn tiết khí của một năm dương lịch, theo lịch Việt Nam.
///
/// # Lỗi
///
/// Trả lỗi khi năm ngoài dải hỗ trợ.
pub fn solar_term_days_vietnam(solar_year: i32) -> Result<Vec<SolarTermDay>, CalendarError> {
    guarded(|| {
        if !(lunar::MIN_LUNAR_YEAR..=lunar::MAX_LUNAR_YEAR).contains(&solar_year) {
            return Err(CalendarError::LunarYearOutOfRange {
                year: solar_year,
                min: lunar::MIN_LUNAR_YEAR,
                max: lunar::MAX_LUNAR_YEAR,
            });
        }

        let mut ket_qua: Vec<SolarTermDay> = SolarTerm::ALL
            .iter()
            .map(|term| SolarTermDay {
                term_name: term.vietnamese_name().to_owned(),
                major_term: term.is_major(),
                start_day: SolarDate::from_jdn(solar_term::start_day(*term, solar_year, VIETNAM))
                    .into(),
            })
            .collect();

        ket_qua.sort_by_key(|term| (term.start_day.solar_month, term.start_day.solar_day));

        Ok(ket_qua)
    })
}

/// Kiểm chính lớp chặn panic ở biên API.
///
/// Trả `true` nếu một panic bên trong lõi bị giữ lại và đổi thành
/// [`CalendarError::InternalPanic`]. Example `panic_qua_bien_api` gọi hàm này
/// trong CI để lớp chặn không bao giờ hỏng âm thầm (`TESTING_QUALITY.md` mục 5).
#[must_use]
pub fn panic_guard_self_check() -> bool {
    let ket_qua: Result<(), CalendarError> =
        guarded(|| panic!("panic cố ý để kiểm lớp chặn ở biên API"));
    ket_qua == Err(CalendarError::InternalPanic)
}

/// Số ngày của một tháng dương lịch, hoặc `None` khi tháng đó không tính được.
///
/// Trả `None` thay vì một con số dự phòng: một tháng không tính được mà nhận
/// giá trị 30 là **im lặng sai**, và người gọi không còn cách nào biết.
///
/// Ba cửa trả `None`, và chỉ cửa đầu đổi được kết luận:
///
/// - **tháng ngoài 1-12**. Hàm tự lọc thay vì tin người gọi đã lọc: một hàm
///   chỉ đúng khi người gọi nhớ giữ bất biến là một hàm chờ ngày hỏng.
/// - **`year.checked_add(1)` tràn** ở tháng 12 năm `i32::MAX`, và đây là ca đã
///   hỏng thật. Bản debug panic tại chỗ cộng, lớp chặn ở biên nuốt thành
///   [`CalendarError::InternalPanic`]; bản release **cuộn vòng** rồi đi tiếp
///   bằng số rác mà `unwrap_or(30)` cũ che mất. Hai bản dựng kết luận khác
///   nhau trên cùng một đầu vào.
/// - **`u32::try_from`** - ở mã hiện tại cửa này **không bao giờ mở**: hiệu hai
///   số Julian của hai mốc đầu tháng liền nhau luôn nằm trong 28-31, kể cả ở
///   `i32::MIN`, vì phép trừ là cục bộ quanh chính năm đó. Lượt rà độc lập đã
///   quét dày `[-20000, 200]` và quét thưa toàn dải `i32`, không một ca ngoại
///   lệ. Nhưng `MUST NOT` đọc đó thành "cửa thừa": nó là **lưới đỡ thứ hai cho
///   chính `checked_add` ở trên**. Đổi `checked_add` thành `wrapping_add` hay
///   `saturating_add` thì cả hai đều cho hiệu âm, và chính cửa này chặn lại,
///   nên hai đột biến đó **sống sót cả bộ test** - hành vi y hệt, không phải
///   lỗi, nhưng đừng gỡ cửa này rồi tưởng không mất gì.
fn days_in_solar_month(year: i32, month: u32) -> Option<u32> {
    if !(1..=12).contains(&month) {
        return None;
    }

    let (nam_sau, thang_sau) = if month == 12 {
        (year.checked_add(1)?, 1)
    } else {
        (year, month + 1)
    };
    let so_ngay =
        julian::from_gregorian(nam_sau, thang_sau, 1) - julian::from_gregorian(year, month, 1);
    u32::try_from(so_ngay).ok()
}

/// Tháng âm chứa một ngày âm đã biết.
fn lunar_month_of(am: LunarDate) -> Result<LunarMonth, CalendarError> {
    lunar::lunar_year(am.year, VIETNAM)?
        .months
        .into_iter()
        .find(|thang| thang.number == am.month && thang.leap == am.leap)
        .ok_or(CalendarError::InvalidLunarDate {
            year: am.year,
            month: am.month,
            day: am.day,
            leap: am.leap,
        })
}

/// Các tháng âm phủ kín đoạn `[tu, den]`, kèm năm âm của từng tháng.
fn lunar_months_covering(tu: i64, den: i64) -> Result<Vec<(LunarMonth, i32)>, CalendarError> {
    let dau = lunar::solar_to_lunar(SolarDate::from_jdn(tu), VIETNAM)?;
    let cuoi = lunar::solar_to_lunar(SolarDate::from_jdn(den), VIETNAM)?;

    let mut ket_qua = Vec::new();
    for nam_am in dau.year..=cuoi.year {
        for thang in lunar::lunar_year(nam_am, VIETNAM)?.months {
            ket_qua.push((thang, nam_am));
        }
    }

    Ok(ket_qua)
}

/// Dựng thông tin một ngày từ ngày dương, ngày âm và độ dài tháng âm.
fn build_day(duong: SolarDate, am: LunarDate, lunar_month_day_count: u32) -> CalendarDay {
    let jdn = duong.to_jdn();
    let tiet_khi = solar_term::current(jdn, VIETNAM);
    let ngu_canh = DayContext {
        solar: duong,
        lunar: am,
        lunar_month_day_count,
    };

    CalendarDay {
        solar_year: duong.year,
        solar_month: duong.month,
        solar_day: duong.day,
        lunar_year: am.year,
        lunar_month: am.month,
        lunar_day: am.day,
        lunar_leap: am.leap,
        lunar_month_day_count,
        weekday_name: julian::weekday(jdn).vietnamese_name().to_owned(),
        year_stem_branch: sexagenary::year(am.year).vietnamese_name(),
        month_stem_branch: sexagenary::month(am.year, am.month).vietnamese_name(),
        day_stem_branch: sexagenary::day(jdn).vietnamese_name(),
        solar_term_name: tiet_khi.vietnamese_name().to_owned(),
        solar_term_starts_today: solar_term::starting_on(jdn, VIETNAM).is_some(),
        lucky_hour_names: lucky_hour::descriptions(jdn),
        holiday_names: holiday::of_day(ngu_canh)
            .iter()
            .map(|le| le.name.to_owned())
            .collect(),
        public_holiday: holiday::is_public_holiday(ngu_canh),
    }
}

#[cfg(test)]
mod tests {
    use super::{
        day_info_vietnam, days_in_solar_month, lunar_to_solar_vietnam, lunar_year_info_vietnam,
        month_info_vietnam, panic_guard_self_check, solar_term_days_vietnam, supported_years,
    };
    use crate::error::CalendarError;

    #[test]
    fn lop_chan_panic_o_bien_api_hoat_dong() {
        assert!(
            panic_guard_self_check(),
            "lớp chặn panic ở biên API không giữ được panic"
        );
    }

    #[test]
    fn thong_tin_mot_ngay_day_du_va_dung() {
        // 17/02/2026 là mùng 1 Tết Bính Ngọ.
        let ngay = day_info_vietnam(2026, 2, 17).expect("ngày trong dải hỗ trợ");

        assert_eq!(
            (
                ngay.lunar_year,
                ngay.lunar_month,
                ngay.lunar_day,
                ngay.lunar_leap
            ),
            (2026, 1, 1, false)
        );
        assert_eq!(ngay.year_stem_branch, "Bính Ngọ");
        assert_eq!(ngay.weekday_name, "Thứ ba");
        assert!(ngay.public_holiday);
        assert!(
            ngay.holiday_names
                .iter()
                .any(|ten| ten == "Mùng 1 Tết Nguyên đán")
        );
        assert_eq!(ngay.lucky_hour_names.len(), 6);
        assert!(!ngay.solar_term_name.is_empty());
        assert!((29..=30).contains(&ngay.lunar_month_day_count));
    }

    #[test]
    fn thong_tin_ca_thang_khop_voi_thong_tin_tung_ngay() {
        let thang = month_info_vietnam(2026, 2).expect("tháng trong dải hỗ trợ");
        assert_eq!(thang.len(), 28, "tháng 2 năm 2026 có 28 ngày");

        for ngay in &thang {
            let rieng = day_info_vietnam(ngay.solar_year, ngay.solar_month, ngay.solar_day)
                .expect("ngày trong dải hỗ trợ");
            assert_eq!(
                *ngay, rieng,
                "ô ngày {} lệch khi tính riêng",
                ngay.solar_day
            );
        }
    }

    #[test]
    fn so_ngay_cua_moi_thang_duong_dung_ke_ca_thang_2_nam_nhuan() {
        assert_eq!(month_info_vietnam(2024, 2).expect("hợp lệ").len(), 29);
        assert_eq!(month_info_vietnam(2026, 1).expect("hợp lệ").len(), 31);
        assert_eq!(month_info_vietnam(2026, 4).expect("hợp lệ").len(), 30);
        assert_eq!(month_info_vietnam(2026, 12).expect("hợp lệ").len(), 31);
    }

    #[test]
    fn doi_am_sang_duong_qua_bien_api() {
        let tet = lunar_to_solar_vietnam(2026, 1, 1, false).expect("ngày có thật");
        assert_eq!(
            (tet.solar_day, tet.solar_month, tet.solar_year),
            (17, 2, 2026)
        );

        assert!(matches!(
            lunar_to_solar_vietnam(2026, 6, 1, true),
            Err(CalendarError::InvalidLunarDate { .. })
        ));
    }

    #[test]
    fn tom_tat_nam_am_dung_so_thang_va_so_ngay() {
        let thuong = lunar_year_info_vietnam(2026).expect("năm trong dải hỗ trợ");
        assert_eq!(thuong.leap_month, 0);
        assert_eq!(thuong.month_count, 12);
        assert!((353..=355).contains(&thuong.day_count));

        let nhuan = lunar_year_info_vietnam(2025).expect("năm trong dải hỗ trợ");
        assert_eq!(nhuan.leap_month, 6);
        assert_eq!(nhuan.month_count, 13);
        assert!((383..=385).contains(&nhuan.day_count));
    }

    #[test]
    fn danh_sach_tiet_khi_du_24_va_xep_theo_ngay() {
        let cac_tiet = solar_term_days_vietnam(2026).expect("năm trong dải hỗ trợ");
        assert_eq!(cac_tiet.len(), 24);
        assert_eq!(cac_tiet.iter().filter(|t| t.major_term).count(), 12);

        for cap in cac_tiet.windows(2) {
            let truoc = &cap[0].start_day;
            let sau = &cap[1].start_day;
            assert!(
                (truoc.solar_month, truoc.solar_day) < (sau.solar_month, sau.solar_day),
                "danh sách tiết khí không xếp theo ngày"
            );
        }
    }

    #[test]
    fn ngoai_dai_ho_tro_tra_loi_chu_khong_panic() {
        let dai = supported_years();
        assert_eq!((dai.min_year, dai.max_year), (1900, 2100));

        assert!(day_info_vietnam(1800, 1, 1).is_err());
        assert!(day_info_vietnam(2200, 1, 1).is_err());
        assert!(day_info_vietnam(2026, 2, 30).is_err());
        assert!(month_info_vietnam(2026, 13).is_err());
        assert!(lunar_year_info_vietnam(2101).is_err());
        assert!(solar_term_days_vietnam(1899).is_err());
    }

    /// Tháng thường: hiệu hai số Julian cho đúng số ngày.
    #[test]
    fn thang_trong_dai_cho_dung_so_ngay() {
        assert_eq!(days_in_solar_month(2026, 1), Some(31));
        assert_eq!(days_in_solar_month(2026, 2), Some(28));
        assert_eq!(days_in_solar_month(2024, 2), Some(29), "2024 là năm nhuận");
        assert_eq!(days_in_solar_month(2026, 4), Some(30));
        assert_eq!(
            days_in_solar_month(1900, 2),
            Some(28),
            "1900 chia hết 100, không nhuận"
        );
        assert_eq!(
            days_in_solar_month(2000, 2),
            Some(29),
            "2000 chia hết 400, có nhuận"
        );
    }

    /// Vế `month == 12` ĐÚNG: phải bắc sang tháng 1 năm sau, không phải tháng 13.
    #[test]
    fn thang_muoi_hai_bac_sang_nam_sau() {
        assert_eq!(days_in_solar_month(2026, 12), Some(31));
        assert_eq!(days_in_solar_month(2026, 11), Some(30));
    }

    /// Tháng ngoài 1-12 trả `None`, không tính bừa sang tháng 13.
    ///
    /// Người gọi duy nhất đã lọc tháng trước đó, nên ca này canh chính phép lọc
    /// của hàm - thứ giữ cho hàm đúng khi mai kia có người gọi thứ hai.
    #[test]
    fn thang_ngoai_dai_tra_none() {
        assert_eq!(days_in_solar_month(2026, 0), None);
        assert_eq!(days_in_solar_month(2026, 13), None);
        assert_eq!(days_in_solar_month(2026, u32::MAX), None);
    }

    /// Cửa `None` duy nhất chạm tới: `year.checked_add(1)` tràn ở `i32::MAX`
    /// tháng 12.
    ///
    /// Đây là ca đã hỏng thật. Trước khi sửa, bản debug panic tại chỗ cộng và
    /// lớp chặn ở biên đổi thành [`CalendarError::InternalPanic`], còn bản
    /// release cuộn vòng rồi đi tiếp - hai bản dựng kết luận khác nhau.
    #[test]
    fn nam_lon_nhat_thang_muoi_hai_tra_none() {
        assert_eq!(days_in_solar_month(i32::MAX, 12), None);
    }

    /// Vế `month == 12` SAI ở `i32::MAX` thì không tràn, nên vẫn `Some`.
    ///
    /// Ca này canh đúng vế: nếu ai đó "sửa" bằng cách trả `None` cho mọi năm
    /// cực đoan thì phép sửa quá tay đó bị bắt ở đây.
    #[test]
    fn nam_lon_nhat_thang_khac_muoi_hai_van_tinh_duoc() {
        assert_eq!(days_in_solar_month(i32::MAX, 11), Some(30));
        assert_eq!(days_in_solar_month(i32::MAX, 1), Some(31));
    }

    /// Số ngày của một tháng hợp lệ LUÔN nằm trong 28-31, ở mọi năm tính được.
    ///
    /// Ca này chống lưng cho câu khẳng định trong chú thích rằng cửa
    /// `u32::try_from` không bao giờ mở. Không có nó thì câu đó chỉ là lời tôi
    /// nói, và một đột biến đổi `.ok()` thành con số dự phòng sẽ sống sót mà
    /// không ai biết vì sao.
    #[test]
    fn so_ngay_luon_trong_28_31_o_moi_nam_tinh_duoc() {
        let nam = [
            i32::MIN,
            i32::MIN + 1,
            -4713,
            -1,
            0,
            1,
            1899,
            1900,
            2100,
            2101,
            i32::MAX / 2,
            i32::MAX - 1,
        ];

        for n in nam {
            for t in 1..=12_u32 {
                let so_ngay = days_in_solar_month(n, t)
                    .unwrap_or_else(|| panic!("năm {n} tháng {t} phải tính được"));
                assert!(
                    (28..=31).contains(&so_ngay),
                    "năm {n} tháng {t} cho {so_ngay} ngày, ngoài 28-31"
                );
            }
        }

        assert_eq!(
            days_in_solar_month(i32::MAX, 12),
            None,
            "đúng một cặp (năm, tháng) không tính được, và nó nằm ngoài vòng lặp trên"
        );
    }

    /// `i32::MIN` không chạm cửa nào: phép trừ Julian là cục bộ quanh năm đó.
    ///
    /// Đã đo chứ không suy đoán - bản đầu của giàn thử này khẳng định ngược lại
    /// và bị chính nó bắt.
    #[test]
    fn nam_nho_nhat_van_tinh_duoc() {
        assert_eq!(days_in_solar_month(i32::MIN, 1), Some(31));
        assert_eq!(days_in_solar_month(i32::MIN, 12), Some(31));
    }

    /// Người gọi `MUST` đổi `None` thành lỗi tường minh, không phải lỗi nội bộ.
    ///
    /// Nhắm vào **đúng biến thể lỗi**: trước khi sửa, bản release đã trả sẵn
    /// `SolarDateOutOfRange` nhờ `unwrap_or(30)` đỡ hộ, nên một phép khẳng định
    /// `is_err()` sẽ xanh ở cả hai phía của phép sửa - tức là đồ trang trí.
    #[test]
    fn nguoi_goi_doi_none_thanh_loi_tuong_minh() {
        assert_eq!(
            month_info_vietnam(i32::MAX, 12),
            Err(CalendarError::SolarDateOutOfRange {
                year: i32::MAX,
                month: 12,
                day: 1,
            })
        );
    }
}
