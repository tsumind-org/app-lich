//! Đối chiếu lõi với mốc lịch **đã công bố ngoài dự án**.
//!
//! Hai test kia (`doi_chieu_bang_du_lieu.rs`, `doi_chieu_thuat_toan_doc_lap.rs`)
//! so lõi với thuật toán và với bảng do chính dự án sinh ra. Tệp này so với
//! những con số nằm **ngoài** dự án: ngày Tết in trên lịch Việt Nam, và ba năm
//! nổi tiếng mà lịch âm Việt Nam khác lịch âm Trung Quốc.
//!
//! Nguồn của bảng ngày Tết 1960-2030: lịch Việt Nam đã phát hành, đối chiếu tay
//! từng năm. Phần còn lại của dải 1900-2100 chưa có bản in nào để đối chiếu trên
//! máy này - việc đó ghi trong `docs/ARCHITECTURE.md` mục 5 là việc còn mở.

use tsulich_core::{
    LunarDate, MAX_LUNAR_YEAR, MIN_LUNAR_YEAR, SolarDate, TimeZoneRule, julian, leap_month,
    lunar_new_year, lunar_to_solar, lunar_year, solar_to_lunar, supported_solar_jdn_range,
};

/// Quy tắc múi giờ của lịch Việt Nam.
const VN: TimeZoneRule = TimeZoneRule::Vietnam;

/// Quy tắc múi giờ của lịch âm Trung Quốc, để chỉ ra chỗ hai lịch khác nhau.
const TRUNG_QUOC: TimeZoneRule = TimeZoneRule::Fixed(8.0);

/// Ngày mùng 1 Tết in trên lịch Việt Nam: `(năm âm, ngày, tháng)`.
const TET_DA_CONG_BO: &[(i32, u32, u32)] = &[
    (1960, 28, 1),
    (1961, 15, 2),
    (1962, 5, 2),
    (1963, 25, 1),
    (1964, 13, 2),
    (1965, 2, 2),
    (1966, 21, 1),
    (1967, 9, 2),
    (1968, 29, 1),
    (1969, 16, 2),
    (1970, 6, 2),
    (1971, 27, 1),
    (1972, 15, 2),
    (1973, 3, 2),
    (1974, 23, 1),
    (1975, 11, 2),
    (1976, 31, 1),
    (1977, 18, 2),
    (1978, 7, 2),
    (1979, 28, 1),
    (1980, 16, 2),
    (1981, 5, 2),
    (1982, 25, 1),
    (1983, 13, 2),
    (1984, 2, 2),
    (1985, 21, 1),
    (1986, 9, 2),
    (1987, 29, 1),
    (1988, 17, 2),
    (1989, 6, 2),
    (1990, 27, 1),
    (1991, 15, 2),
    (1992, 4, 2),
    (1993, 23, 1),
    (1994, 10, 2),
    (1995, 31, 1),
    (1996, 19, 2),
    (1997, 7, 2),
    (1998, 28, 1),
    (1999, 16, 2),
    (2000, 5, 2),
    (2001, 24, 1),
    (2002, 12, 2),
    (2003, 1, 2),
    (2004, 22, 1),
    (2005, 9, 2),
    (2006, 29, 1),
    (2007, 17, 2),
    (2008, 7, 2),
    (2009, 26, 1),
    (2010, 14, 2),
    (2011, 3, 2),
    (2012, 23, 1),
    (2013, 10, 2),
    (2014, 31, 1),
    (2015, 19, 2),
    (2016, 8, 2),
    (2017, 28, 1),
    (2018, 16, 2),
    (2019, 5, 2),
    (2020, 25, 1),
    (2021, 12, 2),
    (2022, 1, 2),
    (2023, 22, 1),
    (2024, 10, 2),
    (2025, 29, 1),
    (2026, 17, 2),
    (2027, 6, 2),
    (2028, 26, 1),
    (2029, 13, 2),
    (2030, 2, 2),
];

#[test]
fn ngay_tet_1960_2030_khop_lich_viet_nam_da_phat_hanh() {
    for &(nam, ngay, thang) in TET_DA_CONG_BO {
        let tet = lunar_new_year(nam, VN).expect("năm trong dải hỗ trợ");

        assert_eq!(
            (tet.day, tet.month, tet.year),
            (ngay, thang, nam),
            "mùng 1 Tết năm {nam}: lõi ra {:02}/{:02}, lịch in ghi {ngay:02}/{thang:02}",
            tet.day,
            tet.month
        );
    }
}

#[test]
fn thang_nhuan_cua_cac_nam_gan_day_khop_lich_da_phat_hanh() {
    let da_cong_bo = [
        (1998, 5),
        (2001, 4),
        (2004, 2),
        (2006, 7),
        (2009, 5),
        (2012, 4),
        (2014, 9),
        (2017, 6),
        (2020, 4),
        (2023, 2),
        (2025, 6),
        // Năm 2033 nhuận tháng 11 - ca hiếm nhất của quy tắc tháng nhuận, và là
        // ca mà nhiều thư viện lịch âm cài sai.
        (2033, 11),
    ];

    for (nam, thang) in da_cong_bo {
        assert_eq!(
            leap_month(nam, VN),
            Ok(Some(thang)),
            "tháng nhuận năm {nam} phải là tháng {thang}"
        );
    }
}

#[test]
fn nam_1985_tet_viet_nam_som_hon_tet_trung_quoc_mot_thang() {
    // Đông chí năm 1984 rơi lúc 23 giờ 23 ngày 21/12 giờ Việt Nam (UTC+7),
    // nhưng đã là 00 giờ 23 ngày 22/12 giờ Trung Quốc (UTC+8). Kỳ Sóc kế tiếp
    // là ngày 22/12, nên hai nước đặt tháng 11 âm vào hai tháng khác nhau, và
    // Tết lệch hẳn một tháng. Đây là ca chứng minh rõ nhất rằng không thể dùng
    // một thư viện lịch âm Trung Quốc cho người Việt.
    let tet_vn = lunar_new_year(1985, VN).expect("năm trong dải hỗ trợ");
    assert_eq!((tet_vn.day, tet_vn.month, tet_vn.year), (21, 1, 1985));

    let ngay_20_02_1985 = SolarDate::new(1985, 2, 20).expect("ngày có thật");
    let theo_trung_quoc =
        solar_to_lunar(ngay_20_02_1985, TRUNG_QUOC).expect("ngày trong dải hỗ trợ");
    assert_eq!(
        (theo_trung_quoc.month, theo_trung_quoc.day),
        (1, 1),
        "20/02/1985 phải là mùng 1 Tết theo lịch âm tính ở UTC+8"
    );

    let theo_viet_nam = solar_to_lunar(ngay_20_02_1985, VN).expect("ngày trong dải hỗ trợ");
    assert_eq!(
        (theo_viet_nam.month, theo_viet_nam.day, theo_viet_nam.leap),
        (2, 1, false),
        "cùng ngày đó ở Việt Nam là mùng 1 tháng 2 âm"
    );
}

#[test]
fn nam_2007_tet_viet_nam_som_hon_tet_trung_quoc_mot_ngay() {
    // Kỳ Sóc tháng 2 năm 2007 rơi lúc 23 giờ 14 ngày 17/02 giờ Việt Nam, tức
    // 00 giờ 14 ngày 18/02 giờ Trung Quốc: biên chỉ 46 phút.
    let tet_vn = lunar_new_year(2007, VN).expect("năm trong dải hỗ trợ");
    assert_eq!((tet_vn.day, tet_vn.month), (17, 2));

    let ngay_18_02_2007 = SolarDate::new(2007, 2, 18).expect("ngày có thật");
    let theo_trung_quoc =
        solar_to_lunar(ngay_18_02_2007, TRUNG_QUOC).expect("ngày trong dải hỗ trợ");
    assert_eq!((theo_trung_quoc.month, theo_trung_quoc.day), (1, 1));
}

#[test]
fn nam_1968_tet_mien_bac_som_hon_mien_nam_mot_ngay() {
    // Miền Bắc đổi sang UTC+7 từ 01/01/1968, miền Nam còn giữ UTC+8. Kỳ Sóc rơi
    // lúc 23 giờ 29 ngày 29/01 giờ UTC+7, tức 00 giờ 29 ngày 30/01 giờ UTC+8.
    let theo_quy_tac_hien_hanh = lunar_new_year(1968, VN).expect("năm trong dải hỗ trợ");
    assert_eq!(
        (theo_quy_tac_hien_hanh.day, theo_quy_tac_hien_hanh.month),
        (29, 1),
        "lịch Việt Nam hiện hành dùng UTC+7 từ 01/01/1968, nên Tết 1968 là 29/01"
    );

    let theo_mui_gio_cu =
        lunar_new_year(1968, TimeZoneRule::Fixed(8.0)).expect("năm trong dải hỗ trợ");
    assert_eq!(
        (theo_mui_gio_cu.day, theo_mui_gio_cu.month),
        (30, 1),
        "tính bằng UTC+8 thì Tết 1968 là 30/01"
    );
}

#[test]
fn truoc_nam_1968_quy_tac_viet_nam_trung_voi_utc_8() {
    // Quy tắc Việt Nam dùng UTC+8 cho giai đoạn trước 1968, nên hai cách tính
    // phải cho cùng kết quả ở mọi năm trước đó.
    for nam in MIN_LUNAR_YEAR..1967 {
        let theo_quy_tac = lunar_new_year(nam, VN).expect("năm trong dải hỗ trợ");
        let theo_co_dinh =
            lunar_new_year(nam, TimeZoneRule::Fixed(8.0)).expect("năm trong dải hỗ trợ");
        assert_eq!(
            theo_quy_tac, theo_co_dinh,
            "năm {nam} lệch giữa hai cách tính"
        );
    }
}

#[test]
fn doi_am_sang_duong_roi_doi_lai_tra_ve_dung_ngay_cu_tren_toan_dai() {
    let (dau, cuoi) = supported_solar_jdn_range(VN);
    let mut da_kiem = 0_u32;

    for nam_am in MIN_LUNAR_YEAR..=MAX_LUNAR_YEAR {
        let nam = lunar_year(nam_am, VN).expect("năm trong dải hỗ trợ");

        for thang in &nam.months {
            for ngay in 1..=thang.day_count {
                let jdn = thang.start_jdn + i64::from(ngay) - 1;
                if jdn < dau || jdn > cuoi {
                    continue;
                }

                let duong = SolarDate::from_jdn(jdn);
                let am = solar_to_lunar(duong, VN).expect("ngày trong dải hỗ trợ");
                assert_eq!(
                    (am.year, am.month, am.day, am.leap),
                    (nam_am, thang.number, ngay, thang.leap),
                    "đổi dương sang âm sai ở {:02}/{:02}/{}",
                    duong.day,
                    duong.month,
                    duong.year
                );

                let ve_duong =
                    lunar_to_solar(LunarDate::new(am.year, am.month, am.day, am.leap), VN)
                        .expect("ngày âm vừa tính ra phải đổi lại được");
                assert_eq!(ve_duong, duong, "đổi âm sang dương không khép vòng");
                da_kiem += 1;
            }
        }
    }

    assert!(da_kiem > 73_000, "chỉ kiểm được {da_kiem} ngày");
}

#[test]
fn bang_thang_cua_moi_nam_lien_mach_khong_ho_khong_chong() {
    for nam_am in MIN_LUNAR_YEAR..=MAX_LUNAR_YEAR {
        let nam = lunar_year(nam_am, VN).expect("năm trong dải hỗ trợ");

        assert!(
            (12..=13).contains(&nam.months.len()),
            "năm {nam_am} có {} tháng",
            nam.months.len()
        );

        let so_nhuan = nam.months.iter().filter(|t| t.leap).count();
        assert!(so_nhuan <= 1, "năm {nam_am} có {so_nhuan} tháng nhuận");
        assert_eq!(
            so_nhuan,
            usize::from(nam.months.len() == 13),
            "năm {nam_am}: số tháng và cờ nhuận không khớp"
        );

        let dau = nam.months.first().expect("năm nào cũng có tháng 1");
        assert_eq!(
            (dau.number, dau.leap),
            (1, false),
            "năm {nam_am} không mở đầu bằng tháng 1"
        );

        for cap in nam.months.windows(2) {
            let (truoc, sau) = (cap[0], cap[1]);
            assert_eq!(
                truoc.end_jdn() + 1,
                sau.start_jdn,
                "năm {nam_am}: tháng {} và tháng {} không liền mạch",
                truoc.number,
                sau.number
            );
            assert!(
                (29..=30).contains(&truoc.day_count),
                "năm {nam_am} tháng {} có {} ngày",
                truoc.number,
                truoc.day_count
            );
        }

        let so_ngay = nam.day_count();
        let dai = if nam.months.len() == 13 {
            383..=385
        } else {
            353..=355
        };
        assert!(
            dai.contains(&so_ngay),
            "năm {nam_am} có {so_ngay} ngày, ngoài dải {dai:?}"
        );
    }
}

#[test]
fn mung_1_tet_luon_roi_vao_khoang_21_01_den_21_02() {
    let mut som_nhat = (2, 29);
    let mut muon_nhat = (1, 1);

    for nam in MIN_LUNAR_YEAR..=MAX_LUNAR_YEAR {
        let tet = lunar_new_year(nam, VN).expect("năm trong dải hỗ trợ");
        assert!(
            (tet.month == 1 && tet.day >= 21) || (tet.month == 2 && tet.day <= 21),
            "Tết năm {nam} rơi vào {:02}/{:02}, ngoài khoảng 21/01 - 21/02",
            tet.day,
            tet.month
        );

        som_nhat = som_nhat.min((tet.month, tet.day));
        muon_nhat = muon_nhat.max((tet.month, tet.day));
    }

    assert_eq!(som_nhat, (1, 21), "Tết sớm nhất trong dải phải là 21/01");
    assert_eq!(muon_nhat, (2, 20), "Tết muộn nhất trong dải phải là 20/02");
}

#[test]
fn thu_trong_tuan_cua_mot_so_ngay_tet_khop_lich_in() {
    // Lịch in ghi rõ thứ, nên đây là một mốc đối chiếu độc lập nữa.
    let da_cong_bo = [
        (2020, julian::Weekday::Saturday),
        (2021, julian::Weekday::Friday),
        (2022, julian::Weekday::Tuesday),
        (2023, julian::Weekday::Sunday),
        (2024, julian::Weekday::Saturday),
        (2025, julian::Weekday::Wednesday),
        (2026, julian::Weekday::Tuesday),
    ];

    for (nam, thu) in da_cong_bo {
        let tet = lunar_new_year(nam, VN).expect("năm trong dải hỗ trợ");
        assert_eq!(
            julian::weekday(tet.to_jdn()),
            thu,
            "thứ của mùng 1 Tết năm {nam} không khớp lịch in"
        );
    }
}
