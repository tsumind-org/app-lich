//! Đo độ bền của kết luận lịch trước sai số của chính thuật toán.
//!
//! Hai cài đặt khớp nhau (xem `doi_chieu_thuat_toan_doc_lap.rs`) chỉ nói rằng
//! hai bảng số hạng không cùng sai một kiểu. Câu hỏi thật là: **sai số còn lại
//! có đổi được câu trả lời người dùng thấy hay không** - ngày mùng 1 Tết và
//! tháng nhuận.
//!
//! Cách đo: dựng lại đúng ba quy tắc lịch âm của lõi, nhưng bơm thêm sai số vào
//! hai đại lượng mà lõi phụ thuộc, rồi xem kết luận có đổi không.
//!
//! | Đại lượng | Sai số bơm vào | Vì sao chọn mức đó |
//! | --- | --- | --- |
//! | Kinh độ mặt trời | ±0,005 độ và ±0,01 độ | 0,01 độ là biên sai số Meeus công bố cho chương 25 (bằng 14,6 phút thời gian); 0,005 độ là một nửa biên đó |
//! | Thời điểm theo giờ dân sự | ±60 giây | sai số mô hình ΔT, khoảng 6 giây ở năm 2026 và lớn dần về 2100 |
//!
//! Kết quả đã đo và chốt thành test:
//!
//! - **Không ngày Tết nào** trong 1900-2100 đổi, kể cả khi bơm sai số gấp năm lần.
//! - Tháng nhuận đổi ở **đúng hai năm**, 1917 và 1922, và chỉ khi bơm sai số
//!   kinh độ mặt trời lên đúng mức biên 0,01 độ (lật được ở 0,008 và 0,009 độ).
//!   Kết quả của lõi cho hai năm đó (nhuận tháng 2 năm 1917, nhuận tháng 5 năm
//!   1922) trùng với ghi nhận của lịch cùng thời, nên đây là rủi ro đã biết và
//!   đã kiểm, không phải rủi ro ẩn. Xem `docs/ARCHITECTURE.md` mục 5.

use tsulich_core::time_zone::{local_day_of_tt, tt_of_local_midnight};
use tsulich_core::{MAX_LUNAR_YEAR, MIN_LUNAR_YEAR, TimeZoneRule, julian, lunar_year, moon, sun};

const VN: TimeZoneRule = TimeZoneRule::Vietnam;

/// Một bộ sai số bơm vào thuật toán.
#[derive(Debug, Clone, Copy)]
struct SaiSo {
    /// Sai số kinh độ mặt trời, tính bằng độ.
    sun_degrees: f64,
    /// Sai số thời điểm (mô phỏng sai số ΔT), tính bằng giây.
    seconds: f64,
}

impl SaiSo {
    const KHONG: Self = Self {
        sun_degrees: 0.0,
        seconds: 0.0,
    };

    const fn moi(sun_degrees: f64, seconds: f64) -> Self {
        Self {
            sun_degrees,
            seconds,
        }
    }

    /// Sai số thời điểm quy ra ngày.
    fn days(self) -> f64 {
        self.seconds / 86_400.0
    }
}

/// Kết luận người dùng thấy: mùng 1 Tết (JDN) và tháng nhuận (0 = năm thường).
type KetLuan = (i64, u32);

/// Ngày (JDN) chứa kỳ Sóc thứ `k`.
fn new_moon_day(k: i64, sai: SaiSo) -> i64 {
    local_day_of_tt(moon::new_moon_tt(k) + sai.days(), VN)
}

/// Cung 30 độ của mặt trời ở nửa đêm đầu ngày `jdn`.
fn sector(jdn: i64, sai: SaiSo) -> u32 {
    let tt = tt_of_local_midnight(jdn, VN) + sai.days();
    let kinh_do = (sun::apparent_longitude(tt) + sai.sun_degrees).rem_euclid(360.0);
    (kinh_do / 30.0).floor() as u32
}

/// Ngày Đông chí của năm dương `year`.
fn solstice_day(year: i32, sai: SaiSo) -> i64 {
    let guess = julian::from_gregorian(year, 12, 21) as f64;
    // Dịch mốc kinh độ chính là dịch kinh độ tính được, dấu ngược lại.
    let tt = sun::longitude_crossing(270.0 - sai.sun_degrees, guess);
    local_day_of_tt(tt + sai.days(), VN)
}

/// Chỉ số kỳ Sóc mở đầu tháng 11 âm của năm âm `year`.
fn month11_index(year: i32, sai: SaiSo) -> i64 {
    let dong_chi = solstice_day(year, sai);
    let mut k = moon::nearest_index(tt_of_local_midnight(dong_chi, VN));

    while new_moon_day(k, sai) > dong_chi {
        k -= 1;
    }
    while new_moon_day(k + 1, sai) <= dong_chi {
        k += 1;
    }

    k
}

/// Vị trí tháng đầu tiên sau tháng 11 mà không chứa Trung khí nào.
fn leap_offset(k11: i64, sai: SaiSo) -> Option<i64> {
    (1..=12).find(|&i| {
        sector(new_moon_day(k11 + i, sai), sai) == sector(new_moon_day(k11 + i + 1, sai), sai)
    })
}

/// Số tháng mà tháng nhuận ở vị trí `offset` (tính từ tháng 11) nhân đôi.
fn number_at_offset(offset: i64) -> u32 {
    u32::try_from((9 + offset) % 12 + 1).unwrap_or(0)
}

/// Kết luận lịch của năm âm `year` dưới bộ sai số `sai`.
fn ket_luan(year: i32, sai: SaiSo) -> KetLuan {
    let k_truoc = month11_index(year - 1, sai);
    let k_nay = month11_index(year, sai);
    let k_sau = month11_index(year + 1, sai);

    // Tháng nhuận 1-10 của năm này nằm trong chuỗi mở đầu từ tháng 11 năm trước.
    let nhuan_truoc = if k_nay - k_truoc == 13 {
        leap_offset(k_truoc, sai)
    } else {
        None
    };

    // Tháng 1 là tháng thứ ba của chuỗi, dịch thêm một nếu tháng nhuận rơi vào
    // tháng 11 hoặc 12 của năm trước.
    let dich = i64::from(nhuan_truoc.is_some_and(|i| i <= 2));
    let tet = new_moon_day(k_truoc + 2 + dich, sai);

    let mut nhuan = match nhuan_truoc {
        Some(i) if i >= 3 => number_at_offset(i),
        _ => 0,
    };

    // Tháng nhuận 11 hoặc 12 của năm này nằm trong chuỗi mở đầu từ tháng 11 năm này.
    if nhuan == 0
        && k_sau - k_nay == 13
        && let Some(i) = leap_offset(k_nay, sai)
        && i <= 2
    {
        nhuan = number_at_offset(i);
    }

    (tet, nhuan)
}

/// Những năm mà kết luận đổi khi bơm một trong các bộ sai số.
fn nam_doi_ket_luan(cac_sai_so: &[SaiSo]) -> Vec<(i32, KetLuan, KetLuan, SaiSo)> {
    let mut doi = Vec::new();

    for nam in MIN_LUNAR_YEAR..=MAX_LUNAR_YEAR {
        let goc = ket_luan(nam, SaiSo::KHONG);
        for &sai in cac_sai_so {
            let moi = ket_luan(nam, sai);
            if moi != goc {
                doi.push((nam, goc, moi, sai));
            }
        }
    }

    doi
}

#[test]
fn ban_dung_lai_trong_test_khop_voi_loi_khi_khong_bom_sai_so() {
    // Bản dựng lại lệch với lõi thì mọi kết luận ở dưới là vô nghĩa.
    for nam in MIN_LUNAR_YEAR..=MAX_LUNAR_YEAR {
        let (tet, nhuan) = ket_luan(nam, SaiSo::KHONG);
        let loi = lunar_year(nam, VN).expect("năm trong dải hỗ trợ");

        assert_eq!(tet, loi.new_year_jdn(), "Tết năm âm {nam} lệch với lõi");
        assert_eq!(
            nhuan,
            loi.leap_month().unwrap_or(0),
            "tháng nhuận năm âm {nam} lệch với lõi"
        );
    }
}

#[test]
fn sai_so_do_duoc_cua_cong_thuc_khong_doi_duoc_ket_luan_nao() {
    // 0,005 độ là một nửa biên sai số Meeus công bố, 60 giây là biên sai số của
    // mô hình ΔT trong dải 1900-2100.
    let cac_sai_so = [
        SaiSo::moi(0.005, 60.0),
        SaiSo::moi(-0.005, -60.0),
        SaiSo::moi(0.005, -60.0),
        SaiSo::moi(-0.005, 60.0),
    ];

    let doi = nam_doi_ket_luan(&cac_sai_so);
    assert!(
        doi.is_empty(),
        "sai số đo được đổi kết luận ở {} chỗ: {doi:?}",
        doi.len()
    );
}

#[test]
fn o_bien_sai_so_meeus_chi_hai_nam_1917_va_1922_doi_thang_nhuan() {
    let cac_sai_so = [
        SaiSo::moi(0.01, 60.0),
        SaiSo::moi(-0.01, -60.0),
        SaiSo::moi(0.01, -60.0),
        SaiSo::moi(-0.01, 60.0),
    ];

    let doi = nam_doi_ket_luan(&cac_sai_so);

    let mut cac_nam: Vec<i32> = doi.iter().map(|(nam, ..)| *nam).collect();
    cac_nam.sort_unstable();
    cac_nam.dedup();

    assert_eq!(
        cac_nam,
        vec![1917, 1922],
        "danh sách năm mong manh đã đổi, phải rà lại docs/ARCHITECTURE.md mục 5"
    );

    // Ngày Tết của chính hai năm đó vẫn không đổi: chỉ số tháng nhuận đổi.
    for (nam, goc, moi, sai) in doi {
        assert_eq!(
            goc.0, moi.0,
            "năm {nam} đổi cả ngày Tết dưới sai số {sai:?}"
        );
    }
}

/// Sai số gấp năm lần biên Meeus: chốt danh sách năm mong manh thành số.
///
/// Mức này nằm xa ngoài sai số của thuật toán (0,05 độ là 73 phút thời gian,
/// gấp năm lần biên Meeus công bố), nên đây **không** phải cảnh báo về kết quả
/// hiện tại. Nó trả lời câu hỏi "chỗ nào mong manh nhất" bằng số
/// cụ thể, và chặn mọi thay đổi sau này làm danh sách đó dài ra.
///
/// Năm 1985 đổi ngày Tết tới **30 ngày** vì Đông chí năm 1984 rơi vào lúc 23
/// giờ 23 ngày 21/12 giờ Việt Nam, chỉ cách kỳ Sóc hôm sau khoảng 37 phút. Đây
/// đúng là năm Tết Việt Nam (21/01/1985) lệch Tết Trung Quốc (20/02/1985) một
/// tháng, xem `moc_lich_cong_bo.rs`.
#[test]
fn o_sai_so_gap_nam_lan_chi_hai_nam_1954_va_1985_doi_ngay_tet() {
    let cac_sai_so = [
        SaiSo::moi(0.05, 300.0),
        SaiSo::moi(-0.05, -300.0),
        SaiSo::moi(0.05, -300.0),
        SaiSo::moi(-0.05, 300.0),
    ];

    let doi = nam_doi_ket_luan(&cac_sai_so);

    let mut nam_doi_tet: Vec<i32> = doi
        .iter()
        .filter(|(_, goc, moi, _)| goc.0 != moi.0)
        .map(|(nam, ..)| *nam)
        .collect();
    nam_doi_tet.sort_unstable();
    nam_doi_tet.dedup();

    let mut cac_nam: Vec<i32> = doi.iter().map(|(nam, ..)| *nam).collect();
    cac_nam.sort_unstable();
    cac_nam.dedup();

    assert_eq!(
        nam_doi_tet,
        vec![1954, 1985],
        "danh sách năm đổi ngày Tết ở sai số gấp năm lần đã khác, phải rà lại docs/ARCHITECTURE.md mục 5"
    );
    assert_eq!(
        cac_nam,
        vec![1917, 1922, 1938, 1954, 1984, 1985, 1987, 2099],
        "danh sách năm mong manh ở sai số gấp năm lần đã khác, phải rà lại docs/ARCHITECTURE.md mục 5"
    );
}

#[test]
fn liet_ke_nguong_sai_so_lat_duoc_tung_nam() {
    // Dò mức sai số kinh độ mặt trời nhỏ nhất (bước 0,001 độ) đủ để đổi kết
    // luận của mỗi năm, rồi in ra những năm mong manh nhất. Con số này là thước
    // đo trực tiếp của khoảng an toàn, tính bằng đơn vị sai số của công thức.
    let mut mong_manh: Vec<(i32, f64)> = Vec::new();

    for nam in MIN_LUNAR_YEAR..=MAX_LUNAR_YEAR {
        let goc = ket_luan(nam, SaiSo::KHONG);
        let mut buoc = 1;

        while buoc <= 20 {
            let muc = f64::from(buoc) * 0.001;
            if ket_luan(nam, SaiSo::moi(muc, 0.0)) != goc
                || ket_luan(nam, SaiSo::moi(-muc, 0.0)) != goc
            {
                mong_manh.push((nam, muc));
                break;
            }
            buoc += 1;
        }
    }

    mong_manh.sort_by(|a, b| a.1.total_cmp(&b.1));
    println!("Năm mong manh nhất (năm, độ sai số lật được kết luận):");
    for (nam, muc) in mong_manh.iter().take(10) {
        println!(
            "  {nam}: {muc:.3} độ (khoảng {:.1} phút thời gian)",
            muc * 1440.0 / 0.9856
        );
    }
}
