//! Thời điểm Sóc (new moon): mốc bắt đầu mỗi tháng âm.
//!
//! Dùng Meeus, *Astronomical Algorithms*, chương 49 - công thức cho **pha mặt
//! trăng thật** (true phase), gồm bảng 25 số hạng tuần hoàn và 14 số hạng nhiễu
//! hành tinh. Sai số dưới vài giây thời gian trong dải 1900-2100, nhỏ hơn bốn
//! bậc so với khoảng cách nhỏ nhất từ Sóc tới nửa đêm mà bộ test đối chiếu đo
//! được.
//!
//! Ngày mùng 1 âm lịch là **ngày dân sự chứa thời điểm Sóc**, nên sai một giờ
//! ở đây có thể thành sai một ngày mùng 1 Tết. Đó là lý do mô-đun này không
//! dùng công thức rút gọn.

use std::f64::consts::PI;

/// Độ dài trung bình của một tuần trăng (tháng giao hội), tính bằng ngày.
pub const SYNODIC_MONTH_DAYS: f64 = 29.530_588_861;

/// Đổi độ sang radian.
fn radians(degrees: f64) -> f64 {
    degrees * PI / 180.0
}

/// Thời điểm Sóc thứ `k` theo TT (JD).
///
/// `k = 0` là kỳ Sóc ngày 06/01/2000; `k` âm đi về quá khứ. Mỗi đơn vị `k` là
/// một tuần trăng.
#[must_use]
pub fn new_moon_tt(k: i64) -> f64 {
    let k = k as f64;
    let t = k / 1236.85;
    let t2 = t * t;
    let t3 = t2 * t;
    let t4 = t3 * t;

    // Thời điểm Sóc trung bình.
    let mean = 2_451_550.097_66 + SYNODIC_MONTH_DAYS * k + 0.000_154_37 * t2 - 0.000_000_150 * t3
        + 0.000_000_000_73 * t4;

    // Hệ số lệch tâm quỹ đạo Trái Đất, nhân vào các số hạng có dị thường mặt trời.
    let e = 1.0 - 0.002_516 * t - 0.000_007_4 * t2;

    // Dị thường trung bình của mặt trời.
    let m = radians(2.5534 + 29.105_356_70 * k - 0.000_001_4 * t2 - 0.000_000_11 * t3);
    // Dị thường trung bình của mặt trăng.
    let mp = radians(
        201.5643 + 385.816_935_28 * k + 0.010_758_2 * t2 + 0.000_012_38 * t3 - 0.000_000_058 * t4,
    );
    // Khoảng cách tới nút lên của mặt trăng.
    let f = radians(
        160.7108 + 390.670_502_84 * k - 0.001_611_8 * t2 - 0.000_002_27 * t3 + 0.000_000_011 * t4,
    );
    // Kinh độ nút lên của quỹ đạo mặt trăng.
    let omega = radians(124.7746 - 1.563_755_88 * k + 0.002_067_2 * t2 + 0.000_002_15 * t3);

    let correction = -0.407_20 * mp.sin()
        + 0.172_41 * e * m.sin()
        + 0.016_08 * (2.0 * mp).sin()
        + 0.010_39 * (2.0 * f).sin()
        + 0.007_39 * e * (mp - m).sin()
        - 0.005_14 * e * (mp + m).sin()
        + 0.002_08 * e * e * (2.0 * m).sin()
        - 0.001_11 * (mp - 2.0 * f).sin()
        - 0.000_57 * (mp + 2.0 * f).sin()
        + 0.000_56 * e * (2.0 * mp + m).sin()
        - 0.000_42 * (3.0 * mp).sin()
        + 0.000_42 * e * (m + 2.0 * f).sin()
        + 0.000_38 * e * (m - 2.0 * f).sin()
        - 0.000_24 * e * (2.0 * mp - m).sin()
        - 0.000_17 * omega.sin()
        - 0.000_07 * (mp + 2.0 * m).sin()
        + 0.000_04 * (2.0 * mp - 2.0 * f).sin()
        + 0.000_04 * (3.0 * m).sin()
        + 0.000_03 * (mp + m - 2.0 * f).sin()
        + 0.000_03 * (2.0 * mp + 2.0 * f).sin()
        - 0.000_03 * (mp + m + 2.0 * f).sin()
        + 0.000_03 * (mp - m + 2.0 * f).sin()
        - 0.000_02 * (mp - m - 2.0 * f).sin()
        - 0.000_02 * (3.0 * mp + m).sin()
        + 0.000_02 * (4.0 * mp).sin();

    // Nhiễu do các hành tinh: 14 số hạng, đơn vị ngày.
    let a1 = radians(299.77 + 0.107_408 * k - 0.009_173 * t2);
    let a2 = radians(251.88 + 0.016_321 * k);
    let a3 = radians(251.83 + 26.651_886 * k);
    let a4 = radians(349.42 + 36.412_478 * k);
    let a5 = radians(84.66 + 18.206_239 * k);
    let a6 = radians(141.74 + 53.303_771 * k);
    let a7 = radians(207.14 + 2.453_732 * k);
    let a8 = radians(154.84 + 7.306_860 * k);
    let a9 = radians(34.52 + 27.261_239 * k);
    let a10 = radians(207.19 + 0.121_824 * k);
    let a11 = radians(291.34 + 1.844_379 * k);
    let a12 = radians(161.72 + 24.198_154 * k);
    let a13 = radians(239.56 + 25.513_099 * k);
    let a14 = radians(331.55 + 3.592_518 * k);

    let planetary = 0.000_325 * a1.sin()
        + 0.000_165 * a2.sin()
        + 0.000_164 * a3.sin()
        + 0.000_126 * a4.sin()
        + 0.000_110 * a5.sin()
        + 0.000_062 * a6.sin()
        + 0.000_060 * a7.sin()
        + 0.000_056 * a8.sin()
        + 0.000_047 * a9.sin()
        + 0.000_042 * a10.sin()
        + 0.000_040 * a11.sin()
        + 0.000_037 * a12.sin()
        + 0.000_035 * a13.sin()
        + 0.000_023 * a14.sin();

    mean + correction + planetary
}

/// Chỉ số `k` của kỳ Sóc gần thời điểm `jd_tt` nhất.
#[must_use]
pub fn nearest_index(jd_tt: f64) -> i64 {
    ((jd_tt - 2_451_550.097_66) / SYNODIC_MONTH_DAYS).round() as i64
}

#[cfg(test)]
mod tests {
    use super::{SYNODIC_MONTH_DAYS, nearest_index, new_moon_tt};
    use crate::julian;

    /// Ví dụ 49.a trong sách Meeus: kỳ Sóc tháng 02/1977 ứng với `k = -283`.
    ///
    /// Sóc **trung bình** của ví dụ là JDE 2443192,94102; cộng đủ bảng số hạng
    /// tuần hoàn và nhiễu hành tinh thì ra Sóc **thật** JDE 2443192,65118, tức
    /// 3 giờ 37 phút ngày 18/02/1977 - khớp giờ Sóc đã công bố cho kỳ này.
    /// Lệch quá 1e-4 ngày (khoảng 9 giây) là dấu hiệu sai một số hạng trong bảng.
    #[test]
    fn khop_vi_du_49a_cua_meeus() {
        let tinh = new_moon_tt(-283);
        let sach = 2_443_192.651_18;
        assert!(
            (tinh - sach).abs() < 1e-4,
            "tính được {tinh:.5}, sách ghi {sach:.5}"
        );

        // Phần lẻ của JD: 0,5 là nửa đêm, nên 0,65118 là 3 giờ 37 phút sáng.
        let gio = (tinh - 2_443_192.5) * 24.0;
        assert!((gio - 3.63).abs() < 0.03, "ra {gio:.3} giờ ngày 18/02/1977");
    }

    #[test]
    fn soc_thu_khong_la_ngay_06_01_2000() {
        let jd = new_moon_tt(0);
        let jdn = (jd + 0.5).floor() as i64;
        assert_eq!(julian::to_gregorian(jdn), (2000, 1, 6));
    }

    #[test]
    fn khoang_cach_hai_ky_soc_lien_tiep_luon_quanh_mot_tuan_trang() {
        let mut truoc = new_moon_tt(-1300);
        for k in -1299..1300 {
            let nay = new_moon_tt(k);
            let khoang = nay - truoc;
            assert!(
                (29.18..29.84).contains(&khoang),
                "k = {k}: khoảng cách {khoang:.4} ngày nằm ngoài dải tuần trăng thật"
            );
            truoc = nay;
        }
    }

    #[test]
    fn chi_so_gan_nhat_quay_lai_dung_ky_soc() {
        for k in [-1200_i64, -283, 0, 7, 1200] {
            let jd = new_moon_tt(k);
            assert_eq!(nearest_index(jd), k);
            assert_eq!(nearest_index(jd + SYNODIC_MONTH_DAYS * 0.4), k);
            assert_eq!(nearest_index(jd - SYNODIC_MONTH_DAYS * 0.4), k);
        }
    }
}
