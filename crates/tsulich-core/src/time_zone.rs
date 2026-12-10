//! Múi giờ dùng để cắt ngày, và cầu nối giữa thời điểm thiên văn với ngày dân sự.
//!
//! Lõi **không** tự biết mình đang tính lịch cho nước nào: mọi hàm công khai
//! nhận một [`TimeZoneRule`] từ bên ngoài. Đây là ràng buộc `MUST` của
//! `AGENTS.md` phần B.5, vì lịch âm Việt Nam khác lịch âm Trung Quốc **chỉ** ở
//! múi giờ dùng để xác định thời điểm Sóc và Trung khí.

use crate::delta_t;
use crate::julian;

/// JDN ngày 01/01/1968, mốc Việt Nam đổi từ UTC+8 sang UTC+7.
pub const VIETNAM_OFFSET_CHANGE_JDN: i64 = julian::from_gregorian(1968, 1, 1);

/// Quy tắc lệch múi giờ dùng để cắt ngày.
#[derive(Debug, Clone, Copy, PartialEq)]
pub enum TimeZoneRule {
    /// Lệch cố định, tính bằng giờ (vd. `Fixed(7.0)` cho UTC+7, `Fixed(8.0)` cho
    /// lịch âm Trung Quốc).
    Fixed(f64),
    /// Quy tắc Việt Nam: **UTC+8** trước 01/01/1968, **UTC+7** từ ngày đó.
    ///
    /// Đây là quy ước của bộ lịch "Lịch Việt Nam thế kỷ XX-XXI" và là lý do Tết
    /// năm 1968 ở miền Bắc (UTC+7) sớm hơn miền Nam (UTC+8) một ngày.
    Vietnam,
}

impl TimeZoneRule {
    /// Lệch múi giờ (giờ) đang có hiệu lực tại thời điểm `jd_ut` (JD theo UT).
    #[must_use]
    pub fn offset_hours(self, jd_ut: f64) -> f64 {
        match self {
            Self::Fixed(gio) => gio,
            Self::Vietnam => {
                // Mốc đổi tính theo ngày dân sự, nên so ở nửa đêm UTC+8 của 01/01/1968.
                let moc = VIETNAM_OFFSET_CHANGE_JDN as f64 - 0.5 - 8.0 / 24.0;
                if jd_ut < moc { 8.0 } else { 7.0 }
            }
        }
    }
}

/// Ngày dân sự địa phương (JDN) chứa thời điểm `jd_tt` (JD theo TT).
#[must_use]
pub fn local_day_of_tt(jd_tt: f64, tz: TimeZoneRule) -> i64 {
    let jd_ut = jd_tt - delta_t::days(delta_t::decimal_year_of_jd(jd_tt));
    let jd_local = jd_ut + tz.offset_hours(jd_ut) / 24.0;
    // JD kết thúc bằng ,5 là nửa đêm, nên cộng 0,5 rồi lấy phần nguyên dưới.
    (jd_local + 0.5).floor() as i64
}

/// Thời điểm (JD theo TT) của **nửa đêm đầu ngày** `jdn` tại múi giờ `tz`.
#[must_use]
pub fn tt_of_local_midnight(jdn: i64, tz: TimeZoneRule) -> f64 {
    let jd_local = jdn as f64 - 0.5;
    // Lệch múi giờ tra theo chính thời điểm đó: sai số một ngày ở sát mốc 1968
    // không đổi kết quả, vì mốc nằm cách mọi thời điểm Sóc của năm 1968 nhiều ngày.
    let jd_ut = jd_local - tz.offset_hours(jd_local) / 24.0;
    jd_ut + delta_t::days(delta_t::decimal_year_of_jd(jd_ut))
}

#[cfg(test)]
mod tests {
    use super::{TimeZoneRule, VIETNAM_OFFSET_CHANGE_JDN, local_day_of_tt, tt_of_local_midnight};
    use crate::julian;

    #[test]
    fn quy_tac_viet_nam_doi_dung_mot_lan_vao_01_01_1968() {
        let truoc = julian::from_gregorian(1967, 12, 31) as f64;
        let sau = julian::from_gregorian(1968, 1, 2) as f64;

        assert!((TimeZoneRule::Vietnam.offset_hours(truoc) - 8.0).abs() < f64::EPSILON);
        assert!((TimeZoneRule::Vietnam.offset_hours(sau) - 7.0).abs() < f64::EPSILON);
    }

    #[test]
    fn lech_co_dinh_khong_phu_thuoc_thoi_diem() {
        let tz = TimeZoneRule::Fixed(7.0);
        assert!((tz.offset_hours(0.0) - 7.0).abs() < f64::EPSILON);
        assert!((tz.offset_hours(2_500_000.0) - 7.0).abs() < f64::EPSILON);
    }

    #[test]
    fn nua_dem_dia_phuong_doi_qua_doi_lai_tra_ve_dung_ngay() {
        let tz = TimeZoneRule::Fixed(7.0);
        let mut jdn = julian::from_gregorian(1900, 1, 1);
        let cuoi = julian::from_gregorian(2100, 12, 31);

        while jdn <= cuoi {
            let tt = tt_of_local_midnight(jdn, tz);
            // Nửa đêm thuộc chính ngày đó, và một giây trước đó thuộc ngày trước.
            assert_eq!(local_day_of_tt(tt + 1e-6, tz), jdn, "lệch ở JDN {jdn}");
            assert_eq!(local_day_of_tt(tt - 1e-6, tz), jdn - 1, "lệch ở JDN {jdn}");
            jdn += 1;
        }
    }

    #[test]
    fn moc_doi_mui_gio_nam_dung_cho_ngay_01_01_1968() {
        assert_eq!(
            VIETNAM_OFFSET_CHANGE_JDN,
            julian::from_gregorian(1968, 1, 1)
        );
    }
}
