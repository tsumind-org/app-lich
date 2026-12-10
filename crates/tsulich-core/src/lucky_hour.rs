//! Giờ hoàng đạo: sáu canh giờ tốt trong ngày, theo bảng tra của lịch Việt Nam.
//!
//! Bảng tra chỉ phụ thuộc **Chi của ngày**, và vì Chi chạy theo chu kỳ 12 còn
//! bảng có 6 dòng nên hai Chi đối nhau dùng chung một dòng (ngày Tý dùng chung
//! dòng với ngày Ngọ, Sửu với Mùi, và tiếp như vậy).
//!
//! Đây là **dữ liệu tra cứu dân gian**, không phải phép tính thiên văn: lõi chỉ
//! chép đúng bảng mà lịch in dùng, không suy diễn thêm.

use crate::sexagenary::{self, Branch};

/// Sáu dòng của bảng giờ hoàng đạo, mỗi dòng là Chi của sáu canh giờ tốt.
///
/// Dòng thứ `i` dùng cho ngày có Chi `i` và Chi `i + 6`.
const LUCKY_HOURS: [[u32; 6]; 6] = [
    // Ngày Tý, Ngọ: Tý, Sửu, Mão, Ngọ, Thân, Dậu
    [0, 1, 3, 6, 8, 9],
    // Ngày Sửu, Mùi: Dần, Mão, Tị, Thân, Tuất, Hợi
    [2, 3, 5, 8, 10, 11],
    // Ngày Dần, Thân: Tý, Sửu, Thìn, Tị, Mùi, Tuất
    [0, 1, 4, 5, 7, 10],
    // Ngày Mão, Dậu: Tý, Dần, Mão, Ngọ, Mùi, Dậu
    [0, 2, 3, 6, 7, 9],
    // Ngày Thìn, Tuất: Dần, Thìn, Tị, Thân, Dậu, Hợi
    [2, 4, 5, 8, 9, 11],
    // Ngày Tị, Hợi: Sửu, Thìn, Ngọ, Mùi, Tuất, Hợi
    [1, 4, 6, 7, 10, 11],
];

/// Sáu canh giờ hoàng đạo của ngày có số ngày Julius `jdn`.
#[must_use]
pub fn of_day(jdn: i64) -> [Branch; 6] {
    let chi_ngay = sexagenary::day(jdn).branch.index();
    let dong = LUCKY_HOURS[(chi_ngay % 6) as usize];

    [
        Branch::from_index(i64::from(dong[0])),
        Branch::from_index(i64::from(dong[1])),
        Branch::from_index(i64::from(dong[2])),
        Branch::from_index(i64::from(dong[3])),
        Branch::from_index(i64::from(dong[4])),
        Branch::from_index(i64::from(dong[5])),
    ]
}

/// Canh giờ chứa giờ `hour` (0-23) của ngày `jdn` có phải giờ hoàng đạo.
#[must_use]
pub fn is_lucky(jdn: i64, hour: u32) -> bool {
    let chi_gio = sexagenary::hour(jdn, hour).branch;
    of_day(jdn).contains(&chi_gio)
}

/// Mô tả sáu giờ hoàng đạo sẵn để hiển thị, ví dụ `"Tý (23-01)"`.
#[must_use]
pub fn descriptions(jdn: i64) -> Vec<String> {
    of_day(jdn)
        .iter()
        .map(|chi| {
            let (bat_dau, ket_thuc) = chi.hour_range();
            format!("{} ({bat_dau:02}-{ket_thuc:02})", chi.vietnamese_name())
        })
        .collect()
}

#[cfg(test)]
mod tests {
    use super::{descriptions, is_lucky, of_day};
    use crate::julian;
    use crate::sexagenary::{self, Branch};

    /// Tìm một ngày có Chi cho trước, quét từ 01/01/2026.
    fn ngay_co_chi(chi: Branch) -> i64 {
        let dau = julian::from_gregorian(2026, 1, 1);
        (dau..dau + 12)
            .find(|&jdn| sexagenary::day(jdn).branch == chi)
            .expect("12 ngày liên tiếp phủ đủ 12 Chi")
    }

    #[test]
    fn bang_tra_khop_lich_in_cho_ca_sau_dong() {
        let mocs: [(Branch, [Branch; 6]); 6] = [
            (
                Branch::Ty,
                [
                    Branch::Ty,
                    Branch::Suu,
                    Branch::Mao,
                    Branch::Ngo,
                    Branch::Than,
                    Branch::Dau,
                ],
            ),
            (
                Branch::Suu,
                [
                    Branch::Dan,
                    Branch::Mao,
                    Branch::Ti,
                    Branch::Than,
                    Branch::Tuat,
                    Branch::Hoi,
                ],
            ),
            (
                Branch::Dan,
                [
                    Branch::Ty,
                    Branch::Suu,
                    Branch::Thin,
                    Branch::Ti,
                    Branch::Mui,
                    Branch::Tuat,
                ],
            ),
            (
                Branch::Mao,
                [
                    Branch::Ty,
                    Branch::Dan,
                    Branch::Mao,
                    Branch::Ngo,
                    Branch::Mui,
                    Branch::Dau,
                ],
            ),
            (
                Branch::Thin,
                [
                    Branch::Dan,
                    Branch::Thin,
                    Branch::Ti,
                    Branch::Than,
                    Branch::Dau,
                    Branch::Hoi,
                ],
            ),
            (
                Branch::Ti,
                [
                    Branch::Suu,
                    Branch::Thin,
                    Branch::Ngo,
                    Branch::Mui,
                    Branch::Tuat,
                    Branch::Hoi,
                ],
            ),
        ];

        for (chi_ngay, mong_doi) in mocs {
            let jdn = ngay_co_chi(chi_ngay);
            assert_eq!(
                of_day(jdn),
                mong_doi,
                "giờ hoàng đạo của ngày {} không khớp bảng tra",
                chi_ngay.vietnamese_name()
            );
        }
    }

    #[test]
    fn hai_chi_doi_nhau_dung_chung_mot_dong() {
        for i in 0..6_i64 {
            let ngay_a = ngay_co_chi(Branch::from_index(i));
            let ngay_b = ngay_co_chi(Branch::from_index(i + 6));
            assert_eq!(
                of_day(ngay_a),
                of_day(ngay_b),
                "dòng bảng tra của Chi {i} và Chi {} phải giống nhau",
                i + 6
            );
        }
    }

    #[test]
    fn moi_ngay_co_dung_sau_gio_hoang_dao_khac_nhau() {
        let dau = julian::from_gregorian(2026, 1, 1);

        for jdn in dau..dau + 400 {
            let gio = of_day(jdn);
            let mut da_gap = [false; 12];
            for chi in gio {
                let i = chi.index() as usize;
                assert!(
                    !da_gap[i],
                    "giờ {} bị lặp ở JDN {jdn}",
                    chi.vietnamese_name()
                );
                da_gap[i] = true;
            }
            assert_eq!(da_gap.iter().filter(|&&x| x).count(), 6);
        }
    }

    #[test]
    fn kiem_tra_tung_gio_khop_voi_danh_sach_sau_gio() {
        let jdn = julian::from_gregorian(2026, 12, 11);
        let gio_tot = of_day(jdn);

        for gio in 0..24 {
            let chi = sexagenary::hour(jdn, gio).branch;
            assert_eq!(
                is_lucky(jdn, gio),
                gio_tot.contains(&chi),
                "giờ {gio} bị đánh giá khác danh sách"
            );
        }
    }

    #[test]
    fn mo_ta_gio_co_ca_ten_chi_va_khoang_gio() {
        let jdn = ngay_co_chi(Branch::Ty);
        let mo_ta = descriptions(jdn);

        assert_eq!(mo_ta.len(), 6);
        assert_eq!(mo_ta[0], "Tý (23-01)");
        assert_eq!(mo_ta[1], "Sửu (01-03)");
    }
}
