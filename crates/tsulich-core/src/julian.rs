//! Số ngày Julius (Julian Day Number, JDN) và ngày dương lịch.
//!
//! JDN là số nguyên đếm ngày liên tục, không phụ thuộc tháng hay năm nhuận, nên
//! mọi phép tính khoảng cách ngày trong lõi đều đi qua đây. Quy ước của lõi:
//! JDN là số ngày **dân sự địa phương**, `from_gregorian(2000, 1, 1) == 2_451_545`.
//!
//! Thuật toán Fliegel - Van Flandern dùng toàn số nguyên nên không có sai số
//! dấu phẩy động.
//!
//! # Phép chia: công thức gốc giả định số không âm
//!
//! Công thức gốc viết bằng C cho **lịch dương từ năm -4800 trở đi**, nên mọi
//! tử số trong đó đều không âm và phép chia chặt về 0 của C trùng với phép chia
//! sàn. Ngoài miền đó hai phép chia **khác nhau**, và lõi này nhận cả năm âm
//! lẫn JDN âm, nên mỗi phép chia ở đây phải nói rõ nó muốn phép chia nào:
//!
//! - chỗ nào tử số có thể âm mà công thức muốn **làm tròn xuống** thì dùng
//!   [`i64::div_euclid`];
//! - chỗ duy nhất muốn chặt về 0 là `a = (m - 14) / 12` trong [`from_gregorian`],
//!   vì nó cần `-1` cho tháng 1 và tháng 2 chứ không phải `-2`.
//!
//! Trước 16/12/2026 cả hai hàm dùng phép chia chặt cho mọi chỗ, nên
//! [`from_gregorian`] sai từ năm -4800 trở về trước và [`to_gregorian`] trả số
//! rác với `jdn < -68_569`. Chi tiết: `logs/STATE.md` mục 👤 điểm 15.

/// JDN của ngày 01/01/2000, dùng làm mốc đối chiếu trong test và tài liệu.
pub const JDN_2000_01_01: i64 = 2_451_545;

/// JDN nhỏ nhất [`to_gregorian`] nhận: 01/01 của năm [`i32::MIN`].
pub const MIN_JDN: i64 = -784_350_575_245;

/// JDN lớn nhất [`to_gregorian`] nhận: 31/12 của năm [`i32::MAX`].
pub const MAX_JDN: i64 = 784_354_017_364;

/// Đổi ngày dương lịch (lịch Gregorian) sang JDN.
///
/// Hàm không kiểm tra ngày có thật hay không: `from_gregorian(2026, 2, 31)` vẫn
/// trả về một số. Cần kiểm tra thì dùng [`is_valid_gregorian`].
///
/// Đúng cho **mọi** năm `i32`: hai phép chia có tử số âm được dùng
/// [`i64::div_euclid`], xem phần đầu mô-đun.
#[must_use]
pub const fn from_gregorian(year: i32, month: u32, day: u32) -> i64 {
    let y = year as i64;
    let m = month as i64;
    let d = day as i64;
    // Dồn tháng 1 và 2 về cuối năm trước để năm nhuận chỉ nằm ở cuối chuỗi.
    // Đây là chỗ DUY NHẤT muốn phép chia chặt về 0: tử số luôn trong -13..=-2
    // và kết quả phải là -1 cho tháng 1, tháng 2. Chia sàn sẽ cho -2.
    let a = (m - 14) / 12;
    // `y + 4800 + a` âm khi năm < -4800, `y + 4900 + a` âm khi năm < -4900:
    // cả hai muốn làm tròn xuống.
    (1461 * (y + 4800 + a)).div_euclid(4) + (367 * (m - 2 - 12 * a)) / 12
        - (3 * (y + 4900 + a).div_euclid(100)).div_euclid(4)
        + d
        - 32_075
}

/// Đổi JDN về ngày dương lịch, trả về `(năm, tháng, ngày)`.
///
/// # Miền xác định
///
/// `jdn` phải nằm trong [`MIN_JDN`]-[`MAX_JDN`], tức dải JDN của những năm vừa
/// `i32`. Trong miền đó kết quả luôn có tháng 1-12, ngày 1-31, và năm vừa
/// `i32`, nên ba phép ép kiểu cuối hàm không thể cắt mất gì.
///
/// # Panics
///
/// Panic khi `jdn` ngoài miền trên. Panic ở **cả hai bản dựng**, và đó là điểm
/// chính: bản cũ không kiểm miền nên `jdn` quá lớn làm `4 * l` tràn, rồi bản
/// debug panic còn bản release cuộn vòng và trả về một ngày **trông như thật**
/// (`from_jdn(i64::MAX)` trả `-4713-11-23`). Hai bản dựng kết luận khác nhau
/// trên cùng một đầu vào là đúng họ lỗi đã sửa ở PR #27.
#[must_use]
pub const fn to_gregorian(jdn: i64) -> (i32, u32, u32) {
    assert!(
        MIN_JDN <= jdn && jdn <= MAX_JDN,
        "JDN ngoài miền xác định của to_gregorian (năm phải vừa i32)"
    );

    // Mọi phép chia dưới đây có tử số âm khi `jdn < -68_569`, và tất cả đều
    // muốn làm tròn xuống - xem phần đầu mô-đun.
    let mut l = jdn + 68_569;
    let n = (4 * l).div_euclid(146_097);
    l -= (146_097 * n + 3).div_euclid(4);
    let i = (4000 * (l + 1)).div_euclid(1_461_001);
    l = l - (1461 * i).div_euclid(4) + 31;
    let j = (80 * l).div_euclid(2447);
    let day = l - (2447 * j).div_euclid(80);
    l = j.div_euclid(11);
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
        JDN_2000_01_01, MAX_JDN, MIN_JDN, Weekday, from_gregorian, is_valid_gregorian,
        to_gregorian, weekday,
    };

    /// Thuật toán **khác** để đối chiếu: công thức Richards, toàn phép chia sàn.
    ///
    /// Lõi dùng Fliegel - Van Flandern. Hai công thức có cách dồn tháng và hằng
    /// số khác hẳn nhau, nên chúng khớp nhau là bằng chứng độc lập chứ không
    /// phải một phép tính tự soi gương.
    fn richards_to_gregorian(jdn: i64) -> (i64, i64, i64) {
        let a = jdn + 32_044;
        let b = (4 * a + 3).div_euclid(146_097);
        let c = a - (146_097 * b).div_euclid(4);
        let d = (4 * c + 3).div_euclid(1461);
        let e = c - (1461 * d).div_euclid(4);
        let m = (5 * e + 2).div_euclid(153);

        (
            100 * b + d - 4800 + m.div_euclid(10),
            m + 3 - 12 * m.div_euclid(10),
            e - (153 * m + 2).div_euclid(5) + 1,
        )
    }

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

    #[test]
    fn moc_mien_xac_dinh_la_dung_bien_cua_nam_i32() {
        assert_eq!(to_gregorian(MIN_JDN), (i32::MIN, 1, 1));
        assert_eq!(to_gregorian(MAX_JDN), (i32::MAX, 12, 31));
        assert_eq!(from_gregorian(i32::MIN, 1, 1), MIN_JDN);
        assert_eq!(from_gregorian(i32::MAX, 12, 31), MAX_JDN);
    }

    #[test]
    #[should_panic(expected = "JDN ngoài miền xác định")]
    fn jdn_duoi_mien_thi_panic_chu_khong_tra_so_rac() {
        let _ = to_gregorian(MIN_JDN - 1);
    }

    #[test]
    #[should_panic(expected = "JDN ngoài miền xác định")]
    fn jdn_tren_mien_thi_panic_chu_khong_tra_so_rac() {
        let _ = to_gregorian(MAX_JDN + 1);
    }

    #[test]
    #[should_panic(expected = "JDN ngoài miền xác định")]
    fn jdn_lon_nhat_cua_i64_thi_panic_o_ca_hai_ban_dung() {
        // Bản cũ: debug panic vì `4 * l` tràn, còn release cuộn vòng rồi trả
        // `(-4713, 11, 23)` - một ngày TRÔNG NHƯ THẬT. Đây là ca canh chính chỗ
        // hai bản dựng từng kết luận khác nhau trên cùng một đầu vào.
        let _ = to_gregorian(i64::MAX);
    }

    #[test]
    fn ca_do_duoc_o_state_diem_15_nay_doi_dung() {
        // Bản cũ trả `(-19999, 4294967289, 4294967266)`: hai phép ép kiểu `as u32`
        // biến tháng và ngày âm thành số khổng lồ.
        assert_eq!(to_gregorian(from_gregorian(-20_000, 4, 1)), (-20_000, 4, 1));
    }

    #[test]
    fn vong_tron_dung_ca_o_nhung_nam_truoc_cong_nguyen() {
        // Dải mà `logs/STATE.md` 👤 điểm 15 đã đo 174 513 ca hỏng. Mỗi năm thử
        // bốn mốc: đầu năm, hai bên biên tháng 2, và cuối năm.
        for nam in -20_000..=200 {
            for (thang, ngay) in [(1, 1), (2, 28), (3, 1), (12, 31)] {
                let jdn = from_gregorian(nam, thang, ngay);
                assert_eq!(
                    to_gregorian(jdn),
                    (nam, thang, ngay),
                    "lệch ở {ngay:02}/{thang:02}/{nam}"
                );
            }
        }
    }

    #[test]
    fn khop_thuat_toan_doi_chieu_doc_lap_tren_ca_mien_xac_dinh() {
        // Dày ở hai biên miền - nơi phép ép kiểu và phép tràn số sẽ lộ ra - và
        // thưa đều ở khoảng giữa.
        let mut moc: Vec<i64> = Vec::new();
        moc.extend(MIN_JDN..MIN_JDN + 2_000);
        moc.extend(MAX_JDN - 2_000..=MAX_JDN);
        moc.extend((-3_000_000..=3_000_000).step_by(997));
        moc.extend((MIN_JDN..MAX_JDN).step_by(7_919_191));

        for jdn in moc {
            let (y, m, d) = to_gregorian(jdn);
            assert_eq!(
                (i64::from(y), i64::from(m), i64::from(d)),
                richards_to_gregorian(jdn),
                "lệch với thuật toán đối chiếu ở JDN {jdn}"
            );
            assert!((1..=12).contains(&m), "JDN {jdn} cho tháng {m}");
            assert!((1..=31).contains(&d), "JDN {jdn} cho ngày {d}");
        }
    }
}
