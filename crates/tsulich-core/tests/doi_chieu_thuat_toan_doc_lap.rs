//! Đối chiếu lõi với một thuật toán cài đặt độc lập, trên **từng ngày** của dải
//! 1900-2100, kèm phép đo biên an toàn của thuật toán.
//!
//! Hai họ công thức khớp nhau không chứng minh cả hai đều đúng, nên test này
//! còn đo **khoảng cách từ mỗi mốc thiên văn tới ranh giới ngày** mà kết luận
//! của lõi phụ thuộc vào. Nếu khoảng cách đó luôn lớn hơn sai số của công thức
//! nhiều bậc, thì sai số không thể đổi được kết luận - đó mới là bằng chứng.

#[path = "support/oracle.rs"]
mod oracle;

use tsulich_core::time_zone::{local_day_of_tt, tt_of_local_midnight};
use tsulich_core::{
    MAX_LUNAR_YEAR, MIN_LUNAR_YEAR, SolarDate, TimeZoneRule, julian, lunar_year, moon, sun,
    supported_solar_jdn_range, winter_solstice,
};

const VN: TimeZoneRule = TimeZoneRule::Vietnam;

#[test]
fn hai_thuat_toan_khop_ngay_tet_va_thang_nhuan_moi_nam() {
    for nam in MIN_LUNAR_YEAR..=MAX_LUNAR_YEAR {
        let loi = lunar_year(nam, VN).expect("năm trong dải hỗ trợ");
        let tet = SolarDate::from_jdn(loi.new_year_jdn());

        let (o_ngay, o_thang, o_nam) = oracle::lunar_new_year(nam);
        assert_eq!(
            (tet.day, tet.month, tet.year),
            (o_ngay, o_thang, o_nam),
            "ngày Tết năm âm {nam} lệch giữa hai thuật toán"
        );

        assert_eq!(
            loi.leap_month().unwrap_or(0),
            oracle::leap_month(nam).unwrap_or(0),
            "tháng nhuận năm âm {nam} lệch giữa hai thuật toán"
        );
    }
}

/// Hai cài đặt khớp từng ngày, trừ hai kỳ Sóc đã biết và đã ghi nhận.
///
/// Hai chỗ lệch duy nhất trên 73 412 ngày là hai kỳ Sóc rơi **sát nửa đêm**:
///
/// | Tháng âm | Lõi | Thuật toán đối chiếu | Khoảng cách tới nửa đêm |
/// | --- | --- | --- | --- |
/// | tháng 11 năm 2072 | mùng 1 là 09/12/2072 | 10/12/2072 | khoảng 1 phút |
/// | tháng 10 năm 2077 | mùng 1 là 15/11/2077 | 16/11/2077 | 10 giây |
///
/// Chênh lệch đến từ cách xử lý ΔT: lõi dùng mô hình ΔT hiện hành (khoảng 150
/// giây ở năm 2072), thuật toán 1988 dùng một số hiệu chỉnh nhỏ hơn nhiều. Với
/// khoảng cách tới nửa đêm chỉ vài chục giây, **không công thức nào quyết được**:
/// ΔT của cuối thế kỷ 21 phụ thuộc tốc độ tự quay của Trái Đất, là đại lượng chỉ
/// đo được chứ không dự báo được tới từng giây.
///
/// Hai tháng này **không** chạm ngày Tết hay tháng nhuận của bất kỳ năm nào
/// (test `hai_thuat_toan_khop_ngay_tet_va_thang_nhuan_moi_nam` đi qua trọn dải).
/// Chi tiết và việc cần làm: `docs/ARCHITECTURE.md` mục 5.
#[test]
fn hai_thuat_toan_khop_tung_ngay_tru_hai_ky_soc_da_ghi_nhan() {
    let (dau, cuoi) = supported_solar_jdn_range(VN);
    let mut da_kiem = 0_u32;
    let mut ngay_lech = 0_u32;
    let mut thang_lech: Vec<(i32, u32, bool)> = Vec::new();

    for nam_am in MIN_LUNAR_YEAR..=MAX_LUNAR_YEAR {
        let nam = lunar_year(nam_am, VN).expect("năm trong dải hỗ trợ");

        for thang in &nam.months {
            for ngay in 1..=thang.day_count {
                let jdn = thang.start_jdn + i64::from(ngay) - 1;
                if jdn < dau || jdn > cuoi {
                    continue;
                }

                let (y, m, d) = julian::to_gregorian(jdn);
                let doi_chieu = oracle::solar_to_lunar(d, m, y);
                da_kiem += 1;

                if (ngay, thang.number, nam_am, thang.leap) != doi_chieu {
                    ngay_lech += 1;
                    let khoa = (nam_am, thang.number, thang.leap);
                    if !thang_lech.contains(&khoa) {
                        thang_lech.push(khoa);
                    }
                }
            }
        }
    }

    // Con số này chặn trường hợp vòng lặp bị rỗng mà test vẫn xanh.
    println!("Đã đối chiếu {da_kiem} ngày");
    assert!(da_kiem > 73_000, "chỉ kiểm được {da_kiem} ngày");

    assert_eq!(
        thang_lech,
        vec![(2072, 11, false), (2077, 10, false)],
        "danh sách tháng lệch giữa hai thuật toán đã đổi, phải rà lại docs/ARCHITECTURE.md mục 5"
    );
    assert_eq!(
        ngay_lech, 60,
        "số ngày lệch phải đúng bằng hai tháng âm (30 + 30 ngày)"
    );
}

// Ba phép đo dưới đây **không** đặt ngưỡng an toàn - việc đó thuộc
// `do_ben_voi_sai_so.rs`, nơi bơm sai số vào thuật toán rồi xem kết luận có đổi
// không. Ở đây chốt chính con số đo được thành test, để mọi thay đổi trong phần
// thiên văn của lõi (đổi bảng số hạng, đổi mô hình ΔT, đổi cách dò nghiệm) đều
// lộ ra ngay thay vì âm thầm dịch một ranh giới ngày.

/// Khoảng cách nhỏ nhất từ một kỳ Sóc tới nửa đêm địa phương: **10 giây**, ở
/// kỳ Sóc mở đầu tháng 10 âm năm 2077.
///
/// Mùng 1 âm là ngày dân sự chứa kỳ Sóc, nên đây là biên hẹp nhất của ngày mùng
/// 1 trên toàn dải. Sai số của lõi ở đại lượng này gồm sai số công thức Sóc
/// (dưới vài giây) và sai số mô hình ΔT (vài giây tới vài chục giây).
#[test]
fn bien_hep_nhat_cua_ky_soc_dung_bang_so_da_do() {
    let dau = moon::nearest_index(tt_of_local_midnight(julian::from_gregorian(1899, 1, 1), VN));
    let cuoi = moon::nearest_index(tt_of_local_midnight(
        julian::from_gregorian(2101, 12, 31),
        VN,
    ));

    let mut nho_nhat = f64::MAX;
    let mut nam_nho_nhat = 0;

    for k in dau..=cuoi {
        let tt = moon::new_moon_tt(k);
        let ngay = local_day_of_tt(tt, VN);
        let truoc = tt_of_local_midnight(ngay, VN);
        let sau = tt_of_local_midnight(ngay + 1, VN);
        let bien = (tt - truoc).min(sau - tt) * 1440.0;

        if bien < nho_nhat {
            nho_nhat = bien;
            nam_nho_nhat = julian::to_gregorian(ngay).0;
        }
    }

    println!("Biên hẹp nhất của kỳ Sóc: {nho_nhat:.2} phút (năm {nam_nho_nhat})");
    assert_eq!(nam_nho_nhat, 2077, "năm có kỳ Sóc sát nửa đêm nhất đã đổi");
    assert!(
        (0.15..0.20).contains(&nho_nhat),
        "biên hẹp nhất của kỳ Sóc là {nho_nhat:.2} phút, số đã ghi nhận là 0,17 phút"
    );
}

/// Khoảng cách nhỏ nhất từ một Trung khí tới mùng 1 của tháng âm: **10 phút**,
/// ở năm âm 2033 (năm nhuận tháng 11, ca khó nhất của quy tắc tháng nhuận).
#[test]
fn bien_hep_nhat_cua_trung_khi_dung_bang_so_da_do() {
    let mut nho_nhat = f64::MAX;
    let mut nam_nho_nhat = 0;

    for nam_am in MIN_LUNAR_YEAR..=MAX_LUNAR_YEAR {
        let nam = lunar_year(nam_am, VN).expect("năm trong dải hỗ trợ");

        for thang in &nam.months {
            let nua_dem = tt_of_local_midnight(thang.start_jdn, VN);
            let kinh_do = sun::apparent_longitude(nua_dem);
            // Trung khí gần nhất về hai phía của mùng 1 tháng này.
            let moc = (kinh_do / 30.0).round() * 30.0;
            let thoi_diem = sun::longitude_crossing(moc, nua_dem);
            let bien = (thoi_diem - nua_dem).abs() * 1440.0;

            if bien < nho_nhat {
                nho_nhat = bien;
                nam_nho_nhat = nam_am;
            }
        }
    }

    println!("Biên hẹp nhất của Trung khí: {nho_nhat:.2} phút (năm âm {nam_nho_nhat})");
    assert_eq!(
        nam_nho_nhat, 2033,
        "năm có Trung khí sát mùng 1 nhất đã đổi"
    );
    assert!(
        (9.5..10.5).contains(&nho_nhat),
        "biên hẹp nhất của Trung khí là {nho_nhat:.2} phút, số đã ghi nhận là 10,0 phút"
    );
}

/// Khoảng cách nhỏ nhất từ Đông chí tới nửa đêm địa phương: **1,8 phút**, ở năm
/// 1980.
///
/// Đông chí xác định tháng 11 âm. Biên hẹp ở đây không tự động thành rủi ro:
/// kết luận chỉ đổi khi đúng ngày đó cũng là mùng 1 của một tháng âm, và
/// `do_ben_voi_sai_so.rs` cho thấy năm 1980 không nằm trong danh sách mong manh.
#[test]
fn bien_hep_nhat_cua_dong_chi_dung_bang_so_da_do() {
    let mut nho_nhat = f64::MAX;
    let mut nam_nho_nhat = 0;

    for nam in (MIN_LUNAR_YEAR - 1)..=MAX_LUNAR_YEAR {
        let jdn = winter_solstice(nam, VN).to_jdn();
        let thoi_diem = sun::longitude_crossing(270.0, jdn as f64);
        let truoc = tt_of_local_midnight(jdn, VN);
        let sau = tt_of_local_midnight(jdn + 1, VN);
        let bien = (thoi_diem - truoc).min(sau - thoi_diem) * 1440.0;

        if bien < nho_nhat {
            nho_nhat = bien;
            nam_nho_nhat = nam;
        }
    }

    println!("Biên hẹp nhất của Đông chí: {nho_nhat:.2} phút (năm {nam_nho_nhat})");
    assert_eq!(
        nam_nho_nhat, 1980,
        "năm có Đông chí sát nửa đêm nhất đã đổi"
    );
    assert!(
        (1.7..1.9).contains(&nho_nhat),
        "biên hẹp nhất của Đông chí là {nho_nhat:.2} phút, số đã ghi nhận là 1,79 phút"
    );
}
