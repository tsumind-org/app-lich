//! Đối chiếu lõi với bảng dữ liệu đã chốt trong repo.
//!
//! Bảng `doi-chieu/tet-va-thang-nhuan-1900-2100.tsv` sinh bằng thuật toán thứ
//! hai (`tests/support/oracle.rs`), không phải bằng lõi, và đã rà tay với ngày
//! Tết công bố của các năm gần đây (xem `moc_lich_cong_bo.rs`). Test này là
//! **điều kiện nghiệm thu của Phase P1**: sai một dòng là chặn commit.

use tsulich_core::{MAX_LUNAR_YEAR, MIN_LUNAR_YEAR, SolarDate, TimeZoneRule, lunar_year};

const BANG: &str = include_str!("doi-chieu/tet-va-thang-nhuan-1900-2100.tsv");
const VN: TimeZoneRule = TimeZoneRule::Vietnam;

/// Một dòng của bảng đối chiếu.
struct Dong {
    nam_am: i32,
    tet_ngay: u32,
    tet_thang: u32,
    thang_nhuan: u32,
}

/// Đọc bảng, bỏ dòng chú thích và dòng tiêu đề.
fn doc_bang() -> Vec<Dong> {
    BANG.lines()
        .filter(|dong| !dong.starts_with('#') && !dong.starts_with("nam_am"))
        .filter(|dong| !dong.trim().is_empty())
        .map(|dong| {
            let o: Vec<&str> = dong.split('\t').collect();
            assert_eq!(o.len(), 4, "dòng sai số cột: {dong}");
            Dong {
                nam_am: o[0].parse().expect("cột nam_am phải là số"),
                tet_ngay: o[1].parse().expect("cột tet_ngay phải là số"),
                tet_thang: o[2].parse().expect("cột tet_thang phải là số"),
                thang_nhuan: o[3].parse().expect("cột thang_nhuan phải là số"),
            }
        })
        .collect()
}

#[test]
fn bang_du_lieu_phu_kin_dai_ho_tro_khong_thieu_khong_trung_nam() {
    let bang = doc_bang();
    let so_nam = usize::try_from(MAX_LUNAR_YEAR - MIN_LUNAR_YEAR + 1).expect("dải năm hợp lệ");

    assert_eq!(bang.len(), so_nam, "bảng phải có đúng {so_nam} dòng");

    for (i, dong) in bang.iter().enumerate() {
        let mong_doi = MIN_LUNAR_YEAR + i32::try_from(i).expect("chỉ số dòng hợp lệ");
        assert_eq!(dong.nam_am, mong_doi, "bảng nhảy năm ở dòng {}", i + 1);
    }
}

#[test]
fn moi_ngay_tet_1900_2100_khop_bang_du_lieu() {
    for dong in doc_bang() {
        let nam = lunar_year(dong.nam_am, VN).expect("năm trong dải hỗ trợ");
        let tet = SolarDate::from_jdn(nam.new_year_jdn());

        assert_eq!(
            (tet.day, tet.month, tet.year),
            (dong.tet_ngay, dong.tet_thang, dong.nam_am),
            "mùng 1 Tết năm âm {}: lõi ra {:02}/{:02}/{}, bảng ghi {:02}/{:02}/{}",
            dong.nam_am,
            tet.day,
            tet.month,
            tet.year,
            dong.tet_ngay,
            dong.tet_thang,
            dong.nam_am
        );
    }
}

#[test]
fn moi_thang_nhuan_1900_2100_khop_bang_du_lieu() {
    for dong in doc_bang() {
        let nam = lunar_year(dong.nam_am, VN).expect("năm trong dải hỗ trợ");
        let lo = nam.leap_month().unwrap_or(0);

        assert_eq!(
            lo, dong.thang_nhuan,
            "tháng nhuận năm âm {}: lõi ra {lo}, bảng ghi {}",
            dong.nam_am, dong.thang_nhuan
        );
    }
}

#[test]
fn nam_nhuan_co_13_thang_nam_thuong_co_12_thang() {
    for dong in doc_bang() {
        let nam = lunar_year(dong.nam_am, VN).expect("năm trong dải hỗ trợ");
        let mong_doi = if dong.thang_nhuan == 0 { 12 } else { 13 };

        assert_eq!(
            nam.months.len(),
            mong_doi,
            "năm âm {} có {} tháng, mong đợi {mong_doi}",
            dong.nam_am,
            nam.months.len()
        );
    }
}
