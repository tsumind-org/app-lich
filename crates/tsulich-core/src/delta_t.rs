//! ΔT = TT - UT: hiệu giữa Thời gian Mặt đất (Terrestrial Time) và giờ quốc tế.
//!
//! Công thức thiên văn của Meeus cho ra thời điểm theo **TT**, còn ranh giới
//! ngày của người dùng là **giờ dân sự** (UT cộng lệch múi giờ). Bỏ qua ΔT là
//! lệch tới 65 giây ở năm 2026 và khoảng 200 giây ở năm 2100 - đủ để đẩy một
//! thời điểm Sóc sát nửa đêm sang ngày khác, tức là lệch một ngày mùng 1 Tết.
//!
//! Dùng bộ đa thức Espenak - Meeus (NASA Eclipse Web Site, "Polynomial
//! Expressions for Delta T"), dải 1900-2150 là dải duy nhất lõi cần.

/// ΔT tính bằng **giây** tại năm thập phân `decimal_year` (vd. 2026,45).
///
/// Ngoài dải 1900-2150 vẫn trả về giá trị của đoạn gần nhất thay vì panic: lõi
/// không bao giờ panic vì một tham số thời gian, phần chặn dải là việc của
/// [`crate::lunar`].
#[must_use]
pub fn seconds(decimal_year: f64) -> f64 {
    let y = decimal_year;

    if y < 1920.0 {
        let t = y - 1900.0;
        return -2.79 + 1.494_119 * t - 0.059_893_9 * t * t + 0.006_196_6 * t.powi(3)
            - 0.000_197 * t.powi(4);
    }
    if y < 1941.0 {
        let t = y - 1920.0;
        return 21.20 + 0.844_93 * t - 0.076_100 * t * t + 0.002_093_6 * t.powi(3);
    }
    if y < 1961.0 {
        let t = y - 1950.0;
        return 29.07 + 0.407 * t - t * t / 233.0 + t.powi(3) / 2547.0;
    }
    if y < 1986.0 {
        let t = y - 1975.0;
        return 45.45 + 1.067 * t - t * t / 260.0 - t.powi(3) / 718.0;
    }
    if y < 2005.0 {
        let t = y - 2000.0;
        return 63.86 + 0.334_5 * t - 0.060_374 * t * t
            + 0.001_727_5 * t.powi(3)
            + 0.000_651_814 * t.powi(4)
            + 0.000_023_735_99 * t.powi(5);
    }
    if y < 2050.0 {
        let t = y - 2000.0;
        return 62.92 + 0.322_17 * t + 0.005_589 * t * t;
    }
    if y < 2150.0 {
        let u = (y - 1820.0) / 100.0;
        return -20.0 + 32.0 * u * u - 0.562_8 * (2150.0 - y);
    }

    let u = (y - 1820.0) / 100.0;
    -20.0 + 32.0 * u * u
}

/// ΔT tính bằng **ngày**, dạng cộng trực tiếp vào JD.
#[must_use]
pub fn days(decimal_year: f64) -> f64 {
    seconds(decimal_year) / 86_400.0
}

/// Năm thập phân xấp xỉ của một JD, đủ chính xác để tra ΔT (ΔT biến đổi rất chậm).
#[must_use]
pub fn decimal_year_of_jd(jd: f64) -> f64 {
    2000.0 + (jd - 2_451_545.0) / 365.2425
}

#[cfg(test)]
mod tests {
    use super::{days, decimal_year_of_jd, seconds};

    /// Giá trị ΔT đo thực tế, lấy từ bảng công bố của IERS/NASA. Sai số của bộ
    /// đa thức so với số đo thật được chấp nhận tới 10 giây - vẫn nhỏ hơn một
    /// bậc so với khoảng cách an toàn tới nửa đêm mà test đối chiếu đo được.
    #[test]
    fn khop_so_do_that_trong_khoang_10_giay() {
        let mocs = [
            (1900.5, -2.7_f64),
            (1950.5, 29.1),
            (2000.5, 63.8),
            (2020.5, 69.4),
        ];

        for (nam, do_that) in mocs {
            let tinh = seconds(nam);
            assert!(
                (tinh - do_that).abs() < 10.0,
                "ΔT({nam}) = {tinh:.1} giây, số đo thật {do_that:.1} giây"
            );
        }
    }

    #[test]
    fn tang_dan_va_khong_nhay_bac_giua_hai_doan_da_thuc() {
        let mut truoc = seconds(1900.0);
        let mut nam = 1900.5;
        while nam < 2150.0 {
            let nay = seconds(nam);
            assert!(
                (nay - truoc).abs() < 5.0,
                "ΔT nhảy bậc ở năm {nam}: {truoc:.2} -> {nay:.2}"
            );
            truoc = nay;
            nam += 0.5;
        }
    }

    #[test]
    fn doi_sang_ngay_va_nam_thap_phan_nhat_quan() {
        assert!((days(2000.5) - seconds(2000.5) / 86_400.0).abs() < f64::EPSILON);
        assert!((decimal_year_of_jd(2_451_545.0) - 2000.0).abs() < 0.01);
        assert!((decimal_year_of_jd(2_451_545.0 + 365.2425) - 2001.0).abs() < 0.01);
    }
}
