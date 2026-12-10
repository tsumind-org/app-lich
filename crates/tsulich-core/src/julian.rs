//! Số ngày Julius (Julian Day Number, JDN) và ngày dương lịch.
//!
//! JDN là số nguyên đếm ngày liên tục, không phụ thuộc tháng hay năm nhuận, nên
//! mọi phép tính khoảng cách ngày trong lõi đều đi qua đây. Quy ước của lõi:
//! JDN là số ngày **dân sự địa phương**, `from_gregorian(2000, 1, 1) == 2_451_545`.
//!
//! Thuật toán Fliegel - Van Flandern dùng toàn số nguyên nên không có sai số
//! dấu phẩy động, và phép chia nguyên của Rust (chặt về 0) khớp đúng với phép
//! chia của C mà công thức gốc giả định.

/// JDN của ngày 01/01/2000, dùng làm mốc đối chiếu trong test và tài liệu.
pub const JDN_2000_01_01: i64 = 2_451_545;

/// Đổi ngày dương lịch (lịch Gregorian) sang JDN.
///
/// Hàm không kiểm tra ngày có thật hay không: `from_gregorian(2026, 2, 31)` vẫn
/// trả về một số. Cần kiểm tra thì dùng [`is_valid_gregorian`].
#[must_use]
pub const fn from_gregorian(year: i32, month: u32, day: u32) -> i64 {
    let y = year as i64;
    let m = month as i64;
    let d = day as i64;
    // Dồn tháng 1 và 2 về cuối năm trước để năm nhuận chỉ nằm ở cuối chuỗi.
    let a = (m - 14) / 12;
    (1461 * (y + 4800 + a)) / 4 + (367 * (m - 2 - 12 * a)) / 12 - (3 * ((y + 4900 + a) / 100)) / 4
        + d
        - 32_075
}

/// Đổi JDN về ngày dương lịch, trả về `(năm, tháng, ngày)`.
#[must_use]
pub const fn to_gregorian(jdn: i64) -> (i32, u32, u32) {
    let mut l = jdn + 68_569;
    let n = (4 * l) / 146_097;
    l -= (146_097 * n + 3) / 4;
    let i = (4000 * (l + 1)) / 1_461_001;
    l = l - (1461 * i) / 4 + 31;
    let j = (80 * l) / 2447;
    let day = l - (2447 * j) / 80;
    l = j / 11;
    let month = j + 2 - 12 * l;
    let year = 100 * (n - 49) + i + l;
    (year as i32, month as u32, day as u32)
}

/// Ngày dương lịch có thật hay không (có xét năm nhuận).
///
/// Cách kiểm: đổi sang JDN rồi đổi ngược lại. Ngày không tồn tại luôn quay về
/// một ngày khác, nên không cần bảng số ngày của từng tháng.
#[must_use]
pub const fn is_valid_gregorian(year: i32, month: u32, day: u32) -> bool {
    if !matches!(month, 1..=12) || !matches!(day, 1..=31) {
        return false;
    }
    let (y, m, d) = to_gregorian(from_gregorian(year, month, day));
    y == year && m == month && d == day
}

/// Thứ trong tuần.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Weekday {
    /// Chủ nhật.
    Sunday,
    /// Thứ hai.
    Monday,
    /// Thứ ba.
    Tuesday,
    /// Thứ tư.
    Wednesday,
    /// Thứ năm.
    Thursday,
    /// Thứ sáu.
    Friday,
    /// Thứ bảy.
    Saturday,
}

impl Weekday {
    /// Tên thứ bằng tiếng Việt, đúng cách gọi trên lịch Việt Nam.
    #[must_use]
    pub const fn vietnamese_name(self) -> &'static str {
        match self {
            Self::Sunday => "Chủ nhật",
            Self::Monday => "Thứ hai",
            Self::Tuesday => "Thứ ba",
            Self::Wednesday => "Thứ tư",
            Self::Thursday => "Thứ năm",
            Self::Friday => "Thứ sáu",
            Self::Saturday => "Thứ bảy",
        }
    }
}

/// Thứ trong tuần của một JDN.
#[must_use]
pub const fn weekday(jdn: i64) -> Weekday {
    // JDN 2_451_545 (01/01/2000) là thứ bảy, nên (jdn + 1) rem 7 cho 0 = chủ nhật.
    match ((jdn + 1) % 7 + 7) % 7 {
        0 => Weekday::Sunday,
        1 => Weekday::Monday,
        2 => Weekday::Tuesday,
        3 => Weekday::Wednesday,
        4 => Weekday::Thursday,
        5 => Weekday::Friday,
        _ => Weekday::Saturday,
    }
}

#[cfg(test)]
mod tests {
    use super::{
        JDN_2000_01_01, Weekday, from_gregorian, is_valid_gregorian, to_gregorian, weekday,
    };

    #[test]
    fn moc_01_01_2000_dung_bang_jdn_cong_bo() {
        assert_eq!(from_gregorian(2000, 1, 1), JDN_2000_01_01);
    }

    #[test]
    fn doi_qua_roi_doi_lai_tra_ve_dung_ngay_cu_voi_moi_ngay_1900_2100() {
        let dau = from_gregorian(1900, 1, 1);
        let cuoi = from_gregorian(2100, 12, 31);

        for jdn in dau..=cuoi {
            let (y, m, d) = to_gregorian(jdn);
            assert_eq!(from_gregorian(y, m, d), jdn, "lệch ở JDN {jdn}");
        }
    }

    #[test]
    fn ngay_khong_ton_tai_bi_tu_choi() {
        assert!(!is_valid_gregorian(2026, 2, 30));
        assert!(!is_valid_gregorian(2026, 13, 1));
        assert!(!is_valid_gregorian(2026, 4, 31));
        assert!(
            !is_valid_gregorian(1900, 2, 29),
            "1900 không phải năm nhuận"
        );
    }

    #[test]
    fn ngay_co_that_duoc_chap_nhan() {
        assert!(is_valid_gregorian(2000, 2, 29), "2000 là năm nhuận");
        assert!(is_valid_gregorian(2024, 2, 29));
        assert!(is_valid_gregorian(2026, 12, 31));
    }

    #[test]
    fn thu_trong_tuan_khop_moc_da_biet() {
        assert_eq!(weekday(from_gregorian(2000, 1, 1)), Weekday::Saturday);
        assert_eq!(weekday(from_gregorian(2026, 12, 11)), Weekday::Friday);
        assert_eq!(weekday(from_gregorian(1990, 1, 1)), Weekday::Monday);
    }
}
