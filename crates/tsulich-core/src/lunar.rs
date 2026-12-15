//! Lịch âm Việt Nam: dựng bảng tháng, tháng nhuận, chuyển đổi âm - dương.
//!
//! # Ba quy tắc dựng nên toàn bộ mô-đun này
//!
//! 1. **Mùng 1 là ngày chứa kỳ Sóc.** Ngày dân sự (theo múi giờ truyền vào)
//!    chứa thời điểm giao hội mặt trời - mặt trăng là mùng 1 của tháng âm.
//! 2. **Tháng 11 âm là tháng chứa Đông chí** (kinh độ mặt trời 270 độ).
//! 3. **Năm có 13 kỳ Sóc giữa hai tháng 11 thì có tháng nhuận**, và tháng nhuận
//!    là tháng đầu tiên sau tháng 11 **không chứa Trung khí** nào (Trung khí là
//!    lúc kinh độ mặt trời qua bội số của 30 độ).
//!
//! Cả ba quy tắc đều phụ thuộc múi giờ, nên mọi hàm công khai nhận
//! [`TimeZoneRule`] từ bên ngoài. Lịch âm Trung Quốc dùng đúng ba quy tắc này
//! với UTC+8; đó là toàn bộ khác biệt giữa hai nước.

use crate::error::CalendarError;
use crate::julian;
use crate::moon;
use crate::sun;
use crate::time_zone::{self, TimeZoneRule};

/// Năm âm lịch nhỏ nhất đã kiểm chứng bằng bộ dữ liệu đối chiếu.
pub const MIN_LUNAR_YEAR: i32 = 1900;

/// Năm âm lịch lớn nhất đã kiểm chứng bằng bộ dữ liệu đối chiếu.
pub const MAX_LUNAR_YEAR: i32 = 2100;

/// Một ngày dương lịch.
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct SolarDate {
    /// Năm dương lịch.
    pub year: i32,
    /// Tháng dương lịch, 1-12.
    pub month: u32,
    /// Ngày trong tháng, 1-31.
    pub day: u32,
}

impl SolarDate {
    /// Tạo một ngày dương lịch, từ chối ngày không tồn tại.
    pub const fn new(year: i32, month: u32, day: u32) -> Result<Self, CalendarError> {
        if julian::is_valid_gregorian(year, month, day) {
            Ok(Self { year, month, day })
        } else {
            Err(CalendarError::InvalidSolarDate { year, month, day })
        }
    }

    /// Số ngày Julius của ngày này.
    #[must_use]
    pub const fn to_jdn(self) -> i64 {
        julian::from_gregorian(self.year, self.month, self.day)
    }

    /// Ngày dương lịch của một số ngày Julius.
    #[must_use]
    pub const fn from_jdn(jdn: i64) -> Self {
        let (year, month, day) = julian::to_gregorian(jdn);
        Self { year, month, day }
    }
}

/// Một ngày âm lịch.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct LunarDate {
    /// Năm âm lịch.
    pub year: i32,
    /// Tháng âm lịch, 1-12.
    pub month: u32,
    /// Ngày trong tháng âm, 1-30.
    pub day: u32,
    /// Tháng này là tháng nhuận hay không.
    pub leap: bool,
}

impl LunarDate {
    /// Tạo một ngày âm lịch mà **chưa** kiểm tra ngày đó có thật trong năm âm đó.
    ///
    /// Phần kiểm tra thuộc [`lunar_to_solar`], vì nó cần dựng cả bảng tháng của
    /// năm mới biết tháng nhuận có tồn tại và tháng đó đủ hay thiếu.
    #[must_use]
    pub const fn new(year: i32, month: u32, day: u32, leap: bool) -> Self {
        Self {
            year,
            month,
            day,
            leap,
        }
    }
}

/// Một tháng âm lịch.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct LunarMonth {
    /// Số tháng, 1-12.
    pub number: u32,
    /// Tháng nhuận hay không.
    pub leap: bool,
    /// Số ngày Julius của mùng 1 tháng này.
    pub start_jdn: i64,
    /// Số ngày của tháng: 29 (tháng thiếu) hoặc 30 (tháng đủ).
    pub day_count: u32,
}

impl LunarMonth {
    /// Số ngày Julius của ngày cuối tháng.
    #[must_use]
    pub const fn end_jdn(&self) -> i64 {
        self.start_jdn + self.day_count as i64 - 1
    }
}

/// Bảng tháng của một năm âm lịch, 12 hoặc 13 tháng, theo đúng thứ tự thời gian.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct LunarYear {
    /// Năm âm lịch.
    pub year: i32,
    /// Các tháng, tháng 1 đứng đầu.
    pub months: Vec<LunarMonth>,
}

impl LunarYear {
    /// Số tháng nhuận của năm, `None` nếu năm thường.
    #[must_use]
    pub fn leap_month(&self) -> Option<u32> {
        self.months.iter().find(|t| t.leap).map(|t| t.number)
    }

    /// Số ngày Julius của mùng 1 Tết.
    ///
    /// # Panics
    ///
    /// Panic khi `months` rỗng. [`lunar_year`] không bao giờ dựng bảng rỗng -
    /// mỗi năm âm có 12 hoặc 13 tháng, xem [`month_chain`] - nên chỉ một bảng
    /// ghép tay mới rỗng được. Panic ở đây là tín hiệu hỏng; JDN 0 mà bản cũ
    /// trả về là **mùng 1 Tết năm -4713**, một ngày sai trông như ngày thật.
    #[must_use]
    pub fn new_year_jdn(&self) -> i64 {
        // Bảng tháng luôn bắt đầu bằng tháng 1 không nhuận, xem `month_chain`.
        self.months
            .first()
            .expect("bảng tháng của một năm âm không bao giờ rỗng")
            .start_jdn
    }

    /// Tổng số ngày của năm âm.
    #[must_use]
    pub fn day_count(&self) -> u32 {
        self.months.iter().map(|t| t.day_count).sum()
    }
}

/// Số ngày Julius của mùng 1 tháng âm ứng với kỳ Sóc thứ `k`.
fn new_moon_day(k: i64, tz: TimeZoneRule) -> i64 {
    time_zone::local_day_of_tt(moon::new_moon_tt(k), tz)
}

/// Số ngày Julius của ngày Đông chí trong năm dương `year`.
fn winter_solstice_day(year: i32, tz: TimeZoneRule) -> i64 {
    // Đông chí luôn ở 21 hoặc 22/12, nên lấy trưa 21/12 làm phỏng đoán.
    let guess = julian::from_gregorian(year, 12, 21) as f64;
    time_zone::local_day_of_tt(sun::longitude_crossing(270.0, guess), tz)
}

/// Chỉ số kỳ Sóc mở đầu **tháng 11 âm** của năm âm `year`.
fn month11_index(year: i32, tz: TimeZoneRule) -> i64 {
    let solstice = winter_solstice_day(year, tz);
    let mut k = moon::nearest_index(time_zone::tt_of_local_midnight(solstice, tz));

    // Đưa k về kỳ Sóc cuối cùng còn rơi vào hoặc trước ngày Đông chí: đó chính
    // là tháng chứa Đông chí.
    while new_moon_day(k, tz) > solstice {
        k -= 1;
    }
    while new_moon_day(k + 1, tz) <= solstice {
        k += 1;
    }

    k
}

/// Chuỗi tháng âm liên tiếp từ tháng 11 của năm âm `year` tới trước tháng 11 của
/// năm âm `year + 1`.
///
/// Trả về 12 hoặc 13 tháng đã đánh số và đã gắn cờ nhuận. Tháng đầu chuỗi luôn
/// là tháng 11 của năm `year`.
fn month_chain(year: i32, tz: TimeZoneRule) -> Vec<LunarMonth> {
    let k_start = month11_index(year, tz);
    let k_next = month11_index(year + 1, tz);
    let count = k_next - k_start;

    // Mỗi tháng âm là 29 hoặc 30 ngày, nên cần mùng 1 của cả tháng sau cuối chuỗi.
    let starts: Vec<i64> = (0..=count).map(|i| new_moon_day(k_start + i, tz)).collect();

    let leap_offset = if count == 13 {
        first_month_without_major_term(&starts, tz)
    } else {
        None
    };

    // Duyệt theo **cặp mốc liên tiếp** chứ không theo chỉ số: `starts` có đúng
    // `count + 1` mốc, nên `windows(2)` sinh đúng `count` cặp và không còn chỗ
    // nào cho một chỉ số hụt - thứ mà hai phép `unwrap_or_default()` cũ che đi
    // bằng JDN 0 (năm -4713), tức một ngày sai thay vì một tín hiệu hỏng.
    (0..count)
        .zip(starts.windows(2))
        .map(|(i, moc)| {
            let shifted = leap_offset.is_some_and(|leap| i >= leap);
            let raw = 11 + i - i64::from(shifted);
            // Đưa về 1-12: tháng 11 của năm trước nối sang tháng 1 của năm sau.
            // `rem_euclid(12)` trả 0-11 nên tổng luôn nằm trong 1-12: cửa
            // `try_from` này không thể trượt, và nếu trượt thì phép tính đã sai
            // từ trước - `unwrap_or(1)` cũ sẽ biến cái sai đó thành "tháng 1".
            let number = u32::try_from((raw - 1).rem_euclid(12) + 1)
                .expect("(raw - 1).rem_euclid(12) + 1 luôn nằm trong 1-12");
            let (start_jdn, next_start) = (moc[0], moc[1]);

            LunarMonth {
                number,
                leap: leap_offset == Some(i),
                start_jdn,
                // Lưới đỡ thứ hai cho `new_moon_day`: hai kỳ Sóc liên tiếp cách
                // nhau 29 hoặc 30 ngày, nên hiệu luôn dương và vừa `u32`. Con số
                // 29 dự phòng cũ che đúng cái trường hợp phép tính Sóc hỏng.
                day_count: u32::try_from(next_start - start_jdn)
                    .expect("hai kỳ Sóc liên tiếp cách nhau 29 hoặc 30 ngày"),
            }
        })
        .collect()
}

/// Vị trí (tính từ tháng 11) của tháng đầu tiên không chứa Trung khí nào.
///
/// Trung khí là lúc kinh độ mặt trời qua bội số của 30 độ. Một tháng âm (29-30
/// ngày) ngắn hơn khoảng cách giữa hai Trung khí (khoảng 30,4 ngày), nên tháng
/// có chứa Trung khí khi và chỉ khi cung 30 độ của mặt trời ở mùng 1 tháng này
/// khác cung ở mùng 1 tháng sau.
///
/// Chuỗi 13 tháng chỉ ôm 12 Trung khí và tháng 11 thì chắc chắn chứa Đông chí,
/// nên vòng lặp này luôn tìm được một tháng trong 12 vị trí sau tháng 11.
fn first_month_without_major_term(starts: &[i64], tz: TimeZoneRule) -> Option<i64> {
    let term_index = |jdn: i64| sun::major_term_index(time_zone::tt_of_local_midnight(jdn, tz));

    (1..=12).find(|&i| {
        let this = starts.get(i as usize).copied();
        let next = starts.get(i as usize + 1).copied();
        match (this, next) {
            (Some(a), Some(b)) => term_index(a) == term_index(b),
            _ => false,
        }
    })
}

/// Bảng tháng của năm âm lịch `year`.
///
/// # Lỗi
///
/// Trả [`CalendarError::LunarYearOutOfRange`] khi `year` ngoài dải
/// [`MIN_LUNAR_YEAR`]-[`MAX_LUNAR_YEAR`].
pub fn lunar_year(year: i32, tz: TimeZoneRule) -> Result<LunarYear, CalendarError> {
    if !(MIN_LUNAR_YEAR..=MAX_LUNAR_YEAR).contains(&year) {
        return Err(CalendarError::LunarYearOutOfRange {
            year,
            min: MIN_LUNAR_YEAR,
            max: MAX_LUNAR_YEAR,
        });
    }

    Ok(LunarYear {
        year,
        months: months_of_lunar_year(year, tz),
    })
}

/// Dựng bảng tháng không kiểm tra dải, dùng cho cả phần nội bộ cần năm sát biên.
fn months_of_lunar_year(year: i32, tz: TimeZoneRule) -> Vec<LunarMonth> {
    // Chuỗi của năm trước chứa tháng 1-10 của năm nay (kèm tháng nhuận nếu có).
    let mut months: Vec<LunarMonth> = month_chain(year - 1, tz)
        .into_iter()
        .filter(|t| (1..=10).contains(&t.number))
        .collect();

    // Chuỗi của năm nay mở đầu bằng tháng 11, 12 của chính năm nay.
    months.extend(
        month_chain(year, tz)
            .into_iter()
            .take_while(|t| t.number >= 11),
    );

    months
}

/// Dải ngày dương lịch chuyển đổi được, dạng `(JDN đầu, JDN cuối)`.
///
/// Đầu dải là mùng 1 Tết năm [`MIN_LUNAR_YEAR`], cuối dải là ngày cuối tháng 12
/// âm của năm [`MAX_LUNAR_YEAR`].
/// # Panics
///
/// Panic khi [`months_of_lunar_year`] trả bảng rỗng, điều không xảy ra được:
/// mỗi năm âm có 12 hoặc 13 tháng. Dải `(0, 0)` mà bản cũ trả về khi bảng rỗng
/// là dải **năm -4713**, và nó nằm đúng trên đường đi của mọi phép kiểm dải -
/// tức một bảng rỗng sẽ lặng lẽ biến thành "mọi ngày đều ngoài dải".
#[must_use]
pub fn supported_solar_jdn_range(tz: TimeZoneRule) -> (i64, i64) {
    let dau = months_of_lunar_year(MIN_LUNAR_YEAR, tz)
        .first()
        .expect("năm âm nhỏ nhất luôn có bảng tháng")
        .start_jdn;
    let cuoi = months_of_lunar_year(MAX_LUNAR_YEAR, tz)
        .last()
        .expect("năm âm lớn nhất luôn có bảng tháng")
        .end_jdn();

    (dau, cuoi)
}

/// Đổi ngày dương lịch sang ngày âm lịch.
///
/// # Lỗi
///
/// - [`CalendarError::InvalidSolarDate`] khi ngày dương không tồn tại.
/// - [`CalendarError::SolarDateOutOfRange`] khi ngày đó ngoài dải
///   [`supported_solar_jdn_range`].
pub fn solar_to_lunar(date: SolarDate, tz: TimeZoneRule) -> Result<LunarDate, CalendarError> {
    if !julian::is_valid_gregorian(date.year, date.month, date.day) {
        return Err(CalendarError::InvalidSolarDate {
            year: date.year,
            month: date.month,
            day: date.day,
        });
    }

    let jdn = date.to_jdn();
    let (dau, cuoi) = supported_solar_jdn_range(tz);
    if jdn < dau || jdn > cuoi {
        return Err(CalendarError::SolarDateOutOfRange {
            year: date.year,
            month: date.month,
            day: date.day,
        });
    }

    // Một ngày dương của năm Y chỉ có thể thuộc năm âm Y (sau Tết) hoặc Y-1.
    let mut nam_am = date.year;
    let mut thang = months_of_lunar_year(nam_am, tz);
    if thang.first().is_some_and(|t| jdn < t.start_jdn) {
        nam_am -= 1;
        thang = months_of_lunar_year(nam_am, tz);
    }

    let ngoai_dai = CalendarError::SolarDateOutOfRange {
        year: date.year,
        month: date.month,
        day: date.day,
    };

    let thang = thang
        .iter()
        .find(|t| jdn >= t.start_jdn && jdn <= t.end_jdn())
        .ok_or(ngoai_dai)?;

    // `find` đã chặn `jdn >= start_jdn` nên hiệu luôn >= 0 và vừa `u32`. Và nếu
    // nó không vừa thì ngày đó thật sự ở ngoài dải: phải trả lỗi tường minh,
    // chứ không phải "mùng 1" mà `unwrap_or(1)` cũ dựng lên.
    let day = u32::try_from(jdn - thang.start_jdn + 1).map_err(|_| ngoai_dai)?;

    Ok(LunarDate {
        year: nam_am,
        month: thang.number,
        day,
        leap: thang.leap,
    })
}

/// Đổi ngày âm lịch sang ngày dương lịch.
///
/// # Lỗi
///
/// - [`CalendarError::LunarYearOutOfRange`] khi năm âm ngoài dải hỗ trợ.
/// - [`CalendarError::InvalidLunarDate`] khi tháng ngoài 1-12, khi xin tháng
///   nhuận mà năm đó không nhuận tháng ấy, hoặc khi ngày vượt số ngày của tháng.
pub fn lunar_to_solar(date: LunarDate, tz: TimeZoneRule) -> Result<SolarDate, CalendarError> {
    let nam = lunar_year(date.year, tz)?;

    let khong_ton_tai = CalendarError::InvalidLunarDate {
        year: date.year,
        month: date.month,
        day: date.day,
        leap: date.leap,
    };

    if !(1..=12).contains(&date.month) || date.day < 1 {
        return Err(khong_ton_tai);
    }

    let thang = nam
        .months
        .iter()
        .find(|t| t.number == date.month && t.leap == date.leap)
        .ok_or(khong_ton_tai)?;

    if date.day > thang.day_count {
        return Err(khong_ton_tai);
    }

    Ok(SolarDate::from_jdn(
        thang.start_jdn + i64::from(date.day) - 1,
    ))
}

/// Ngày dương lịch của mùng 1 Tết năm âm `year`.
///
/// # Lỗi
///
/// Trả [`CalendarError::LunarYearOutOfRange`] khi `year` ngoài dải hỗ trợ.
pub fn lunar_new_year(year: i32, tz: TimeZoneRule) -> Result<SolarDate, CalendarError> {
    lunar_to_solar(LunarDate::new(year, 1, 1, false), tz)
}

/// Tháng nhuận của năm âm `year`, `None` nếu năm thường.
///
/// # Lỗi
///
/// Trả [`CalendarError::LunarYearOutOfRange`] khi `year` ngoài dải hỗ trợ.
pub fn leap_month(year: i32, tz: TimeZoneRule) -> Result<Option<u32>, CalendarError> {
    Ok(lunar_year(year, tz)?.leap_month())
}

/// Ngày dương lịch của Đông chí trong năm dương `year`.
///
/// Đây là mốc xác định tháng 11 âm, nên lõi mở ra để website và app hiển thị
/// được, và để bộ test đối chiếu kiểm trực tiếp.
#[must_use]
pub fn winter_solstice(year: i32, tz: TimeZoneRule) -> SolarDate {
    SolarDate::from_jdn(winter_solstice_day(year, tz))
}

#[cfg(test)]
mod tests {
    use super::{
        LunarDate, MAX_LUNAR_YEAR, MIN_LUNAR_YEAR, SolarDate, leap_month, lunar_new_year,
        lunar_to_solar, lunar_year, solar_to_lunar, supported_solar_jdn_range, winter_solstice,
    };
    use crate::error::CalendarError;
    use crate::time_zone::TimeZoneRule;

    const VN: TimeZoneRule = TimeZoneRule::Vietnam;

    #[test]
    fn nam_ngoai_dai_tra_loi_chu_khong_panic() {
        assert_eq!(
            lunar_year(1899, VN),
            Err(CalendarError::LunarYearOutOfRange {
                year: 1899,
                min: MIN_LUNAR_YEAR,
                max: MAX_LUNAR_YEAR
            })
        );
        assert!(lunar_year(2101, VN).is_err());
        assert!(lunar_new_year(1899, VN).is_err());
        assert!(leap_month(2101, VN).is_err());
    }

    #[test]
    fn ngay_duong_khong_ton_tai_bi_tu_choi_truoc_moi_phep_tinh() {
        let ngay = SolarDate {
            year: 2026,
            month: 2,
            day: 30,
        };
        assert_eq!(
            solar_to_lunar(ngay, VN),
            Err(CalendarError::InvalidSolarDate {
                year: 2026,
                month: 2,
                day: 30
            })
        );
    }

    #[test]
    fn ngay_duong_ngoai_dai_tra_loi_rieng() {
        let truoc = SolarDate::from_jdn(supported_solar_jdn_range(VN).0 - 1);
        let sau = SolarDate::from_jdn(supported_solar_jdn_range(VN).1 + 1);

        assert!(matches!(
            solar_to_lunar(truoc, VN),
            Err(CalendarError::SolarDateOutOfRange { .. })
        ));
        assert!(matches!(
            solar_to_lunar(sau, VN),
            Err(CalendarError::SolarDateOutOfRange { .. })
        ));
    }

    #[test]
    fn xin_thang_nhuan_khong_co_thi_bi_tu_choi() {
        // Năm 2026 âm không có tháng nhuận nào.
        assert_eq!(leap_month(2026, VN), Ok(None));
        assert!(matches!(
            lunar_to_solar(LunarDate::new(2026, 6, 1, true), VN),
            Err(CalendarError::InvalidLunarDate { .. })
        ));
    }

    #[test]
    fn xin_ngay_30_cua_thang_thieu_thi_bi_tu_choi() {
        let nam = lunar_year(2026, VN).expect("năm 2026 nằm trong dải hỗ trợ");
        let thang_thieu = nam
            .months
            .iter()
            .find(|t| t.day_count == 29)
            .expect("năm âm nào cũng có tháng thiếu");

        assert!(matches!(
            lunar_to_solar(
                LunarDate::new(2026, thang_thieu.number, 30, thang_thieu.leap),
                VN
            ),
            Err(CalendarError::InvalidLunarDate { .. })
        ));
    }

    #[test]
    fn thang_ngoai_dai_1_12_bi_tu_choi() {
        assert!(matches!(
            lunar_to_solar(LunarDate::new(2026, 13, 1, false), VN),
            Err(CalendarError::InvalidLunarDate { .. })
        ));
        assert!(matches!(
            lunar_to_solar(LunarDate::new(2026, 0, 1, false), VN),
            Err(CalendarError::InvalidLunarDate { .. })
        ));
    }

    #[test]
    fn dong_chi_luon_roi_vao_cuoi_thang_12() {
        // Lịch Gregorian giữ Đông chí ở 21 hoặc 22/12 theo giờ quốc tế; cộng
        // lệch UTC+7/+8 thì đầu thế kỷ 20 có năm rơi sang 23/12 giờ Việt Nam.
        for nam in MIN_LUNAR_YEAR..=MAX_LUNAR_YEAR {
            let ngay = winter_solstice(nam, VN);
            assert_eq!(ngay.month, 12, "Đông chí năm {nam} không ở tháng 12");
            assert!(
                (20..=23).contains(&ngay.day),
                "Đông chí năm {nam} rơi vào {:02}/12, ngoài dải 20-23",
                ngay.day
            );
        }
    }
}
