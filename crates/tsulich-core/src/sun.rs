//! Vị trí mặt trời: kinh độ biểu kiến và thời điểm đi qua một kinh độ.
//!
//! Lịch âm cần mặt trời ở hai chỗ:
//!
//! 1. **Đông chí** (kinh độ 270 độ) xác định tháng 11 âm.
//! 2. **Trung khí** (kinh độ là bội số của 30 độ) xác định tháng nhuận: tháng
//!    nhuận là tháng đầu tiên không chứa Trung khí nào.
//!
//! Dùng công thức Meeus, *Astronomical Algorithms*, chương 25 (phương pháp độ
//! chính xác thấp). Sai số kinh độ khoảng **0,01 độ**, tương đương **15 phút**
//! thời gian. Mức này đủ dùng vì kết luận của lõi chỉ là "Trung khí nằm trong
//! tháng nào", và bộ test `doi-chieu` đo khoảng cách nhỏ nhất từ mọi Trung khí
//! 1900-2100 tới ranh giới tháng rồi chặn nếu khoảng cách đó tụt xuống dưới
//! một giờ.

use std::f64::consts::PI;

/// Số độ mặt trời đi được trong một ngày (trung bình), dùng cho bước lặp.
const MEAN_MOTION_DEGREES_PER_DAY: f64 = 360.0 / 365.256_363;

/// Đổi độ sang radian.
fn radians(degrees: f64) -> f64 {
    degrees * PI / 180.0
}

/// Đưa một góc về dải `[0, 360)`.
#[must_use]
pub fn normalize_degrees(degrees: f64) -> f64 {
    degrees.rem_euclid(360.0)
}

/// Đưa một hiệu góc về dải `[-180, 180)` để biết đang thiếu hay đã quá mốc.
fn signed_difference(degrees: f64) -> f64 {
    (degrees + 180.0).rem_euclid(360.0) - 180.0
}

/// Kinh độ biểu kiến của mặt trời (độ, dải `[0, 360)`) tại thời điểm `jd_tt`.
///
/// "Biểu kiến" nghĩa là đã trừ quang sai (aberration) và cộng tiến động chính
/// (nutation), tức là kinh độ nhìn thấy từ Trái Đất - đúng đại lượng mà định
/// nghĩa tiết khí dùng.
#[must_use]
pub fn apparent_longitude(jd_tt: f64) -> f64 {
    let t = (jd_tt - 2_451_545.0) / 36_525.0;

    // Kinh độ trung bình của mặt trời.
    let mean_longitude = 280.466_46 + 36_000.769_83 * t + 0.000_303_2 * t * t;
    // Dị thường trung bình.
    let mean_anomaly = radians(357.529_11 + 35_999.050_29 * t - 0.000_153_7 * t * t);
    // Phương trình tâm sai (equation of the center).
    let center = (1.914_602 - 0.004_817 * t - 0.000_014 * t * t) * mean_anomaly.sin()
        + (0.019_993 - 0.000_101 * t) * (2.0 * mean_anomaly).sin()
        + 0.000_289 * (3.0 * mean_anomaly).sin();
    // Kinh độ nút lên của mặt trăng, dùng cho số hạng tiến động chính.
    let moon_node = radians(125.04 - 1934.136 * t);

    normalize_degrees(mean_longitude + center - 0.005_69 - 0.004_78 * moon_node.sin())
}

/// Cung 30 độ chứa mặt trời: `0` là `[0, 30)`, `9` là `[270, 300)`.
///
/// Mỗi lần số này đổi là mặt trời vừa đi qua một Trung khí.
#[must_use]
pub fn major_term_index(jd_tt: f64) -> u32 {
    // Kinh độ đã nằm trong [0, 360) nên phép chia luôn cho 0..=11.
    (apparent_longitude(jd_tt) / 30.0).floor() as u32
}

/// Thời điểm (JD theo TT) mặt trời đi qua kinh độ `target_degrees`, tìm từ
/// phỏng đoán `jd_tt_guess`.
///
/// Lặp theo kiểu Newton với đạo hàm là tốc độ trung bình: mỗi vòng cắt sai số
/// khoảng 30 lần, nên 40 vòng là dư thừa an toàn chứ không phải để chờ hội tụ.
#[must_use]
pub fn longitude_crossing(target_degrees: f64, jd_tt_guess: f64) -> f64 {
    let mut jd = jd_tt_guess;

    for _ in 0..40 {
        let lech = signed_difference(apparent_longitude(jd) - target_degrees);
        if lech.abs() < 1e-9 {
            break;
        }
        jd -= lech / MEAN_MOTION_DEGREES_PER_DAY;
    }

    jd
}

#[cfg(test)]
mod tests {
    use super::{apparent_longitude, longitude_crossing, major_term_index, normalize_degrees};
    use crate::julian;

    /// Giờ xuân phân, hạ chí, thu phân và đông chí đã công bố (giờ UT).
    ///
    /// Thời điểm tính ra theo TT nên phải trừ ΔT mới so được với giờ UT. Lệch đo
    /// được là 0,6 - 10 phút, nằm trong biên 0,01 độ (14,6 phút) mà Meeus công
    /// bố cho phương pháp chương 25.
    ///
    /// Test này để bắt **lỗi cài đặt thô** (sai dấu, sai một hệ số lớn, quên
    /// chuyển độ sang radian): lỗi như vậy đẩy lệch lên hàng giờ hoặc hàng ngày.
    /// Nó **không** đo được sai số thật của công thức, vì chính các giờ công bố
    /// ở đây chỉ ghi tới phút. Phần đánh giá sai số nằm ở
    /// `tests/do_ben_voi_sai_so.rs`, làm bằng cách bơm sai số vào thuật toán.
    #[test]
    fn thoi_diem_tiet_khi_lon_khop_so_cong_bo_trong_12_phut() {
        let mocs = [
            // (kinh độ, năm, tháng, ngày, giờ UT, phút UT)
            (0.0, 2000, 3, 20, 7, 35),
            (90.0, 2000, 6, 21, 1, 48),
            (180.0, 2000, 9, 22, 17, 28),
            (270.0, 2000, 12, 21, 13, 37),
            (270.0, 2020, 12, 21, 10, 2),
            (270.0, 2024, 12, 21, 9, 20),
        ];

        for (kinh_do, nam, thang, ngay, gio, phut) in mocs {
            let cong_bo = julian::from_gregorian(nam, thang, ngay) as f64 - 0.5
                + f64::from(gio) / 24.0
                + f64::from(phut) / 1440.0;
            let tinh_tt = longitude_crossing(kinh_do, cong_bo);
            let tinh_ut =
                tinh_tt - crate::delta_t::days(crate::delta_t::decimal_year_of_jd(tinh_tt));
            let lech_phut = (tinh_ut - cong_bo).abs() * 1440.0;

            println!("kinh độ {kinh_do:5.1} năm {nam}: lệch {lech_phut:5.2} phút");
            assert!(
                lech_phut < 12.0,
                "kinh độ {kinh_do} năm {nam}: lệch {lech_phut:.1} phút so với số công bố"
            );
        }
    }

    #[test]
    fn kinh_do_luon_nam_trong_dai_0_360_va_tang_dan_theo_ngay() {
        let mut jd = julian::from_gregorian(2026, 1, 1) as f64;
        let mut truoc = apparent_longitude(jd);

        for _ in 0..360 {
            jd += 1.0;
            let nay = apparent_longitude(jd);
            assert!((0.0..360.0).contains(&nay));
            let buoc = (nay - truoc).rem_euclid(360.0);
            assert!(
                (0.95..1.03).contains(&buoc),
                "bước một ngày phải quanh 1 độ, nhận {buoc:.4}"
            );
            truoc = nay;
        }
    }

    #[test]
    fn cung_30_do_khop_voi_kinh_do_vua_tinh() {
        let jd = julian::from_gregorian(2026, 6, 15) as f64;
        let cung = major_term_index(jd);
        let kinh_do = apparent_longitude(jd);
        assert_eq!(cung, (kinh_do / 30.0).floor() as u32);
        assert!(cung <= 11);
    }

    #[test]
    fn chuan_hoa_goc_ve_dai_0_360() {
        assert!((normalize_degrees(-10.0) - 350.0).abs() < 1e-9);
        assert!((normalize_degrees(370.0) - 10.0).abs() < 1e-9);
    }
}
