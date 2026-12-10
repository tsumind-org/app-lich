//! Thuật toán lịch âm thứ hai, cài đặt độc lập, dùng làm nguồn đối chiếu.
//!
//! # Vì sao cần hai cài đặt
//!
//! Lõi `tsulich-core` dùng Meeus *Astronomical Algorithms* (1998): chương 49
//! cho kỳ Sóc thật (25 số hạng tuần hoàn + 14 số hạng nhiễu hành tinh) và
//! chương 25 cho kinh độ biểu kiến mặt trời, có tính ΔT.
//!
//! Mô-đun này cài đặt **họ công thức khác**: Meeus *Astronomical Formulae for
//! Calculators* (1988), đúng dạng mà bộ lịch "Lịch Việt Nam thế kỷ XX-XXI"
//! dùng để in bảng lịch âm Việt Nam - mốc kỷ nguyên khác (1900 thay vì 2000),
//! bảng số hạng ngắn hơn, số hiệu chỉnh ΔT khác, và vòng dò tháng nhuận viết
//! theo lối khác.
//!
//! Hai họ công thức trùng nhau trên toàn dải 1900-2100 là bằng chứng mạnh rằng
//! lỗi không nằm ở một trong hai bảng số hạng. Phần **chính sách** thì cố ý
//! dùng chung: quy tắc múi giờ Việt Nam (UTC+8 trước 01/01/1968, UTC+7 từ đó)
//! là đầu vào của bài toán, không phải phần cần đối chiếu.
//!
//! Mô-đun chỉ phục vụ test và công cụ sinh bảng, không nằm trong sản phẩm.

#![allow(dead_code, reason = "mỗi tệp test chỉ dùng một phần của mô-đun này")]
#![allow(
    unreachable_pub,
    reason = "mô-đun được nhiều crate test nạp qua #[path], nên API phải là pub"
)]

use std::f64::consts::PI;

use tsulich_core::julian;

/// Đổi độ sang radian.
const DR: f64 = PI / 180.0;

/// Mốc kỷ nguyên của công thức 1988: JD 2_415_021 là 31/12/1899.
const EPOCH_1900: f64 = 2_415_021.076_998_695;

/// Độ dài tuần trăng dùng trong họ công thức 1988.
const SYNODIC: f64 = 29.530_588_853;

/// Lệch múi giờ (giờ) của Việt Nam tại ngày `jdn`.
///
/// Dùng chung chính sách với lõi: đây là đầu vào của bài toán lịch, không phải
/// phần đang đối chiếu.
#[must_use]
pub fn vietnam_tz_hours(jdn: i64) -> f64 {
    if jdn < julian::from_gregorian(1968, 1, 1) {
        8.0
    } else {
        7.0
    }
}

/// Ngày (JDN) chứa kỳ Sóc thứ `k`, theo công thức 1988.
///
/// `k = 0` là kỳ Sóc đầu năm 1900 theo mốc `EPOCH_1900`.
#[must_use]
pub fn new_moon_day(k: i64) -> i64 {
    let kf = k as f64;
    let t = kf / 1236.85;
    let t2 = t * t;
    let t3 = t2 * t;

    let mut jd1 = 2_415_020.759_33 + 29.530_588_68 * kf + 0.000_117_8 * t2 - 0.000_000_155 * t3;
    jd1 += 0.000_33 * ((166.56 + 132.87 * t - 0.009_173 * t2) * DR).sin();

    let m = 359.2242 + 29.105_356_08 * kf - 0.000_033_3 * t2 - 0.000_003_47 * t3;
    let mpr = 306.0253 + 385.816_918_06 * kf + 0.010_730_6 * t2 + 0.000_012_36 * t3;
    let f = 21.2964 + 390.670_506_46 * kf - 0.001_652_8 * t2 - 0.000_002_39 * t3;

    let mut c1 = (0.1734 - 0.000_393 * t) * (m * DR).sin() + 0.0021 * (2.0 * m * DR).sin();
    c1 -= 0.4068 * (mpr * DR).sin();
    c1 += 0.0161 * (2.0 * mpr * DR).sin();
    c1 -= 0.0004 * (3.0 * mpr * DR).sin();
    c1 += 0.0104 * (2.0 * f * DR).sin();
    c1 -= 0.0051 * ((m + mpr) * DR).sin();
    c1 -= 0.0074 * ((m - mpr) * DR).sin();
    c1 += 0.0004 * ((2.0 * f + m) * DR).sin();
    c1 -= 0.0004 * ((2.0 * f - m) * DR).sin();
    c1 -= 0.0006 * ((2.0 * f + mpr) * DR).sin();
    c1 += 0.0010 * ((2.0 * f - mpr) * DR).sin();
    c1 += 0.0005 * ((2.0 * mpr + m) * DR).sin();

    let deltat = if t < -11.0 {
        0.001 + 0.000_839 * t + 0.000_226_1 * t2 - 0.000_008_45 * t3 - 0.000_000_081 * t * t3
    } else {
        -0.000_278 + 0.000_265 * t + 0.000_262 * t2
    };

    let jd_new = jd1 + c1 - deltat;
    // Múi giờ tra theo chính ngày vừa tính, nên lấy xấp xỉ rồi chốt lại một lần.
    let uoc_luong = (jd_new + 0.5 + 8.0 / 24.0).floor() as i64;
    let tz = vietnam_tz_hours(uoc_luong);
    (jd_new + 0.5 + tz / 24.0).floor() as i64
}

/// Kinh độ mặt trời (radian, dải `[0, 2π)`) tại thời điểm `jd` theo UT.
#[must_use]
pub fn sun_longitude(jd: f64) -> f64 {
    let t = (jd - 2_451_545.0) / 36_525.0;
    let t2 = t * t;

    let m = 357.529_10 + 35_999.050_30 * t - 0.000_155_9 * t2 - 0.000_000_48 * t * t2;
    let l0 = 280.466_45 + 36_000.769_83 * t + 0.000_303_2 * t2;

    let mut dl = (1.914_600 - 0.004_817 * t - 0.000_014 * t2) * (m * DR).sin();
    dl += (0.019_993 - 0.000_101 * t) * (2.0 * m * DR).sin();
    dl += 0.000_290 * (3.0 * m * DR).sin();

    ((l0 + dl) * DR).rem_euclid(2.0 * PI)
}

/// Cung 30 độ của mặt trời tại nửa đêm đầu ngày `jdn`, giá trị 0-11.
#[must_use]
pub fn sun_sector(jdn: i64) -> u32 {
    let tz = vietnam_tz_hours(jdn);
    let jd = jdn as f64 - 0.5 - tz / 24.0;
    (sun_longitude(jd) / PI * 6.0).floor() as u32
}

/// Ngày mùng 1 tháng 11 âm của năm âm `year`.
#[must_use]
pub fn lunar_month11(year: i32) -> i64 {
    let off = julian::from_gregorian(year, 12, 31) as f64 - EPOCH_1900;
    let k = (off / SYNODIC).floor() as i64;
    let nm = new_moon_day(k);
    if sun_sector(nm) >= 9 {
        new_moon_day(k - 1)
    } else {
        nm
    }
}

/// Vị trí tháng nhuận tính từ tháng 11 (1 = tháng ngay sau tháng 11).
#[must_use]
pub fn leap_month_offset(month11: i64) -> i64 {
    let k = ((month11 as f64 - EPOCH_1900) / SYNODIC + 0.5).floor() as i64;
    let mut i = 1_i64;
    let mut arc = sun_sector(new_moon_day(k + i));

    loop {
        let last = arc;
        i += 1;
        arc = sun_sector(new_moon_day(k + i));
        if arc == last || i >= 14 {
            break;
        }
    }

    i - 1
}

/// Ngày âm lịch của một ngày dương lịch: `(ngày, tháng, năm, nhuận)`.
#[must_use]
pub fn solar_to_lunar(day: u32, month: u32, year: i32) -> (u32, u32, i32, bool) {
    let day_number = julian::from_gregorian(year, month, day);

    // Bản JavaScript gốc đoán chỉ số kỳ Sóc bằng một phép chia rồi chỉ lùi tối
    // đa một bước. Khi kỳ Sóc thật chậm hơn kỳ Sóc trung bình gần một ngày thì
    // phép đoán lệch hai bước và hàm trả về "ngày 0" (đo được ở 19/04/1939).
    // Ở đây dò thẳng cho tới đúng tháng chứa `day_number`; phần công thức thiên
    // văn giữ nguyên, nên tính độc lập với lõi không bị ảnh hưởng.
    let mut k = ((day_number as f64 - EPOCH_1900) / SYNODIC).floor() as i64;
    while new_moon_day(k) > day_number {
        k -= 1;
    }
    while new_moon_day(k + 1) <= day_number {
        k += 1;
    }
    let month_start = new_moon_day(k);

    let mut a11 = lunar_month11(year);
    let mut b11 = a11;
    let mut lunar_year = year;
    if a11 >= month_start {
        a11 = lunar_month11(year - 1);
    } else {
        lunar_year = year + 1;
        b11 = lunar_month11(year + 1);
    }

    let lunar_day = u32::try_from(day_number - month_start + 1).unwrap_or(1);
    let diff = (month_start - a11) / 29;
    let mut leap = false;
    let mut lunar_month = diff + 11;

    if b11 - a11 > 365 {
        let leap_offset = leap_month_offset(a11);
        if diff >= leap_offset {
            lunar_month = diff + 10;
            if diff == leap_offset {
                leap = true;
            }
        }
    }

    if lunar_month > 12 {
        lunar_month -= 12;
    }
    if lunar_month >= 11 && diff < 4 {
        lunar_year -= 1;
    }

    (
        lunar_day,
        u32::try_from(lunar_month).unwrap_or(1),
        lunar_year,
        leap,
    )
}

/// Ngày dương lịch của mùng 1 Tết năm âm `year`, dạng `(ngày, tháng, năm)`.
#[must_use]
pub fn lunar_new_year(year: i32) -> (u32, u32, i32) {
    // Mùng 1 Tết luôn nằm trong khoảng 21/01 - 21/02, nên quét đoạn đó là đủ.
    let dau = julian::from_gregorian(year, 1, 20);
    let cuoi = julian::from_gregorian(year, 2, 22);

    for jdn in dau..=cuoi {
        let (y, m, d) = julian::to_gregorian(jdn);
        let (ld, lm, ly, leap) = solar_to_lunar(d, m, y);
        if ld == 1 && lm == 1 && ly == year && !leap {
            return (d, m, y);
        }
    }

    (0, 0, 0)
}

/// Số tháng mà tháng nhuận ở vị trí `offset` (tính từ tháng 11) nhân đôi.
#[must_use]
fn number_at_offset(offset: i64) -> u32 {
    u32::try_from((9 + offset) % 12 + 1).unwrap_or(1)
}

/// Tháng nhuận của năm âm `year`, `None` nếu năm thường.
///
/// Tháng nhuận 1-10 của năm `year` nằm trong chuỗi tháng mở đầu từ tháng 11 của
/// năm `year - 1`; tháng nhuận 11 hoặc 12 thì nằm trong chuỗi mở đầu từ tháng 11
/// của chính năm `year`. Phải xét cả hai chuỗi, nếu không sẽ bỏ sót những năm
/// nhuận tháng 11 (vd. theo quy tắc hiện hành là năm 2033).
#[must_use]
pub fn leap_month(year: i32) -> Option<u32> {
    let a11 = lunar_month11(year - 1);
    let b11 = lunar_month11(year);

    if b11 - a11 > 365 {
        let offset = leap_month_offset(a11);
        if offset >= 3 {
            return Some(number_at_offset(offset));
        }
    }

    let c11 = lunar_month11(year + 1);
    if c11 - b11 > 365 {
        let offset = leap_month_offset(b11);
        if offset <= 2 {
            return Some(number_at_offset(offset));
        }
    }

    None
}
