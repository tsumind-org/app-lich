//! Can chi: chu kỳ 60 của năm, tháng, ngày và giờ.
//!
//! Mười **Can**: Giáp, Ất, Bính, Đinh, Mậu, Kỷ, Canh, Tân, Nhâm, Quý.
//! Mười hai **Chi**: Tý, Sửu, Dần, Mão, Thìn, Tị, Ngọ, Mùi, Thân, Dậu, Tuất, Hợi.
//!
//! Can chi **ngày** đếm liên tục theo số ngày Julius, không phụ thuộc lịch âm,
//! nên đây là phần duy nhất của lõi cho ra kết quả đúng kể cả ngoài dải
//! 1900-2100. Can chi **năm** và **tháng** thì tính theo năm, tháng âm lịch.

use crate::julian;

/// Mười Can (Thiên can).
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Stem {
    /// Giáp.
    Giap,
    /// Ất.
    At,
    /// Bính.
    Binh,
    /// Đinh.
    Dinh,
    /// Mậu.
    Mau,
    /// Kỷ.
    Ky,
    /// Canh.
    Canh,
    /// Tân.
    Tan,
    /// Nhâm.
    Nham,
    /// Quý.
    Quy,
}

/// Mười hai Chi (Địa chi).
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Branch {
    /// Tý.
    Ty,
    /// Sửu.
    Suu,
    /// Dần.
    Dan,
    /// Mão.
    Mao,
    /// Thìn.
    Thin,
    /// Tị.
    Ti,
    /// Ngọ.
    Ngo,
    /// Mùi.
    Mui,
    /// Thân.
    Than,
    /// Dậu.
    Dau,
    /// Tuất.
    Tuat,
    /// Hợi.
    Hoi,
}

/// Tên mười Can, đúng thứ tự chu kỳ.
const STEM_NAMES: [&str; 10] = [
    "Giáp", "Ất", "Bính", "Đinh", "Mậu", "Kỷ", "Canh", "Tân", "Nhâm", "Quý",
];

/// Tên mười hai Chi, đúng thứ tự chu kỳ.
const BRANCH_NAMES: [&str; 12] = [
    "Tý", "Sửu", "Dần", "Mão", "Thìn", "Tị", "Ngọ", "Mùi", "Thân", "Dậu", "Tuất", "Hợi",
];

/// Mười hai con vật ứng với mười hai Chi.
const BRANCH_ANIMALS: [&str; 12] = [
    "Chuột", "Trâu", "Hổ", "Mèo", "Rồng", "Rắn", "Ngựa", "Dê", "Khỉ", "Gà", "Chó", "Lợn",
];

impl Stem {
    /// Can ứng với vị trí `index` trong chu kỳ 10 (lấy phần dư, nhận cả số âm).
    #[must_use]
    pub const fn from_index(index: i64) -> Self {
        match index.rem_euclid(10) {
            0 => Self::Giap,
            1 => Self::At,
            2 => Self::Binh,
            3 => Self::Dinh,
            4 => Self::Mau,
            5 => Self::Ky,
            6 => Self::Canh,
            7 => Self::Tan,
            8 => Self::Nham,
            _ => Self::Quy,
        }
    }

    /// Vị trí trong chu kỳ 10, `0` là Giáp.
    #[must_use]
    pub const fn index(self) -> u32 {
        self as u32
    }

    /// Tên Can bằng tiếng Việt.
    #[must_use]
    pub const fn vietnamese_name(self) -> &'static str {
        STEM_NAMES[self as usize]
    }
}

impl Branch {
    /// Chi ứng với vị trí `index` trong chu kỳ 12 (lấy phần dư, nhận cả số âm).
    #[must_use]
    pub const fn from_index(index: i64) -> Self {
        match index.rem_euclid(12) {
            0 => Self::Ty,
            1 => Self::Suu,
            2 => Self::Dan,
            3 => Self::Mao,
            4 => Self::Thin,
            5 => Self::Ti,
            6 => Self::Ngo,
            7 => Self::Mui,
            8 => Self::Than,
            9 => Self::Dau,
            10 => Self::Tuat,
            _ => Self::Hoi,
        }
    }

    /// Vị trí trong chu kỳ 12, `0` là Tý.
    #[must_use]
    pub const fn index(self) -> u32 {
        self as u32
    }

    /// Tên Chi bằng tiếng Việt.
    #[must_use]
    pub const fn vietnamese_name(self) -> &'static str {
        BRANCH_NAMES[self as usize]
    }

    /// Con vật ứng với Chi này.
    #[must_use]
    pub const fn animal_name(self) -> &'static str {
        BRANCH_ANIMALS[self as usize]
    }

    /// Giờ bắt đầu và giờ kết thúc của canh giờ này, dạng 24 giờ.
    ///
    /// Giờ Tý là `(23, 1)`: bắt đầu 23 giờ hôm trước và kết thúc 1 giờ hôm sau.
    #[must_use]
    pub const fn hour_range(self) -> (u32, u32) {
        let bat_dau = (self as u32 * 2 + 23) % 24;
        (bat_dau, (bat_dau + 2) % 24)
    }
}

/// Một cặp Can Chi.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct StemBranch {
    /// Can.
    pub stem: Stem,
    /// Chi.
    pub branch: Branch,
}

impl StemBranch {
    /// Ghép Can và Chi từ hai vị trí trong chu kỳ.
    #[must_use]
    pub const fn from_indexes(stem_index: i64, branch_index: i64) -> Self {
        Self {
            stem: Stem::from_index(stem_index),
            branch: Branch::from_index(branch_index),
        }
    }

    /// Tên đầy đủ, ví dụ `"Bính Ngọ"`.
    #[must_use]
    pub fn vietnamese_name(self) -> String {
        format!(
            "{} {}",
            self.stem.vietnamese_name(),
            self.branch.vietnamese_name()
        )
    }

    /// Vị trí trong chu kỳ 60, `0` là Giáp Tý.
    ///
    /// Chỉ 60 trong 120 cặp Can Chi tồn tại (Can và Chi luôn cùng chẵn hoặc cùng
    /// lẻ), nên hàm trả `None` cho cặp không thể có.
    #[must_use]
    pub const fn cycle_index(self) -> Option<u32> {
        let stem = self.stem as i64;
        let branch = self.branch as i64;
        if (stem - branch).rem_euclid(2) != 0 {
            return None;
        }

        // Giải hệ: i ≡ stem (mod 10), i ≡ branch (mod 12) trong chu kỳ 60.
        let mut i = 0;
        while i < 60 {
            if i % 10 == stem && i % 12 == branch {
                return Some(i as u32);
            }
            i += 1;
        }
        None
    }
}

/// Can chi của **năm âm lịch** `lunar_year`.
#[must_use]
pub const fn year(lunar_year: i32) -> StemBranch {
    // Năm 1984 là Giáp Tý, mốc thường dùng để kiểm: (1984 + 6) % 10 = 0.
    StemBranch::from_indexes(lunar_year as i64 + 6, lunar_year as i64 + 8)
}

/// Can chi của **tháng âm lịch** `lunar_month` trong năm âm `lunar_year`.
///
/// Tháng nhuận dùng chung can chi với tháng chính nó nhân đôi, đúng như lịch in.
#[must_use]
pub const fn month(lunar_year: i32, lunar_month: u32) -> StemBranch {
    // Tháng 11 âm luôn là tháng Tý: (11 + 1) % 12 = 0.
    let nam = lunar_year as i64;
    let thang = lunar_month as i64;
    StemBranch::from_indexes(nam * 12 + thang + 3, thang + 1)
}

/// Can chi của **ngày** có số ngày Julius `jdn`.
#[must_use]
pub const fn day(jdn: i64) -> StemBranch {
    StemBranch::from_indexes(jdn + 9, jdn + 1)
}

/// Can chi của **canh giờ** chứa giờ `hour` (0-23) trong ngày `jdn`.
///
/// Chi của giờ do chính giờ quyết định; Can của giờ đếm từ Can của ngày: ngày
/// Giáp và Kỷ mở đầu bằng giờ Giáp Tý, ngày Ất và Canh bằng giờ Bính Tý, và tiếp
/// như vậy.
#[must_use]
pub const fn hour(jdn: i64, hour: u32) -> StemBranch {
    let chi = ((hour as i64 + 1) / 2) % 12;
    let can_ngay = day(jdn).stem as i64;
    StemBranch::from_indexes(can_ngay * 2 + chi, chi)
}

/// Can chi của ngày dương lịch, dạng chuỗi sẵn để hiển thị.
#[must_use]
pub fn day_name(year: i32, month_of_year: u32, day_of_month: u32) -> String {
    day(julian::from_gregorian(year, month_of_year, day_of_month)).vietnamese_name()
}

#[cfg(test)]
mod tests {
    use super::{Branch, Stem, StemBranch, day, day_name, hour, month, year};
    use crate::julian;

    #[test]
    fn can_chi_nam_khop_moc_da_biet() {
        assert_eq!(year(1984).vietnamese_name(), "Giáp Tý");
        assert_eq!(year(2000).vietnamese_name(), "Canh Thìn");
        assert_eq!(year(2020).vietnamese_name(), "Canh Tý");
        assert_eq!(year(2024).vietnamese_name(), "Giáp Thìn");
        assert_eq!(year(2025).vietnamese_name(), "Ất Tị");
        assert_eq!(year(2026).vietnamese_name(), "Bính Ngọ");
        assert_eq!(year(1945).vietnamese_name(), "Ất Dậu");
        assert_eq!(year(1975).vietnamese_name(), "Ất Mão");
    }

    #[test]
    fn can_chi_nam_lap_lai_dung_sau_60_nam() {
        for nam in 1900..2041 {
            assert_eq!(year(nam), year(nam + 60), "chu kỳ 60 lệch ở năm {nam}");
            assert_ne!(year(nam), year(nam + 1));
            assert_ne!(year(nam), year(nam + 30));
        }
    }

    #[test]
    fn can_chi_thang_11_am_luon_la_thang_ty() {
        for nam in 1900..=2100 {
            assert_eq!(
                month(nam, 11).branch,
                Branch::Ty,
                "tháng 11 âm năm {nam} phải là tháng Tý"
            );
            assert_eq!(
                month(nam, 1).branch,
                Branch::Dan,
                "tháng 1 âm phải là tháng Dần"
            );
        }
    }

    #[test]
    fn can_chi_thang_khop_moc_da_biet() {
        // Ngày 01/01/2000 thuộc tháng 11 âm năm 1999, lịch in ghi tháng Bính Tý.
        assert_eq!(month(1999, 11).vietnamese_name(), "Bính Tý");
    }

    /// Mốc duy nhất cần lấy từ ngoài: ngày 01/01/2000 là ngày **Mậu Ngọ** theo
    /// lịch in. Can chi ngày là một chuỗi đếm liên tục, nên một mốc đúng là đủ
    /// ghim toàn bộ chuỗi; các test còn lại kiểm phần cấu trúc (đi một bước mỗi
    /// ngày, lặp lại sau 60 ngày).
    #[test]
    fn can_chi_ngay_khop_moc_lich_in() {
        assert_eq!(day_name(2000, 1, 1), "Mậu Ngọ");

        // Suy ra từ chính mốc đó: 60 ngày sau phải lặp lại, một ngày sau phải
        // đi đúng một bước.
        assert_eq!(day_name(2000, 3, 1), "Mậu Ngọ");
        assert_eq!(day_name(2000, 1, 2), "Kỷ Mùi");
        assert_eq!(day_name(1999, 12, 31), "Đinh Tị");
    }

    #[test]
    fn can_chi_ngay_di_mot_buoc_moi_ngay_va_lap_lai_sau_60_ngay() {
        let dau = julian::from_gregorian(1900, 1, 1);

        for jdn in dau..dau + 1000 {
            assert_eq!(day(jdn), day(jdn + 60), "chu kỳ 60 ngày lệch ở JDN {jdn}");
            let hom_nay = day(jdn);
            let hom_sau = day(jdn + 1);
            assert_eq!(
                hom_sau.stem.index(),
                (hom_nay.stem.index() + 1) % 10,
                "Can ngày không đi đúng một bước ở JDN {jdn}"
            );
            assert_eq!(
                hom_sau.branch.index(),
                (hom_nay.branch.index() + 1) % 12,
                "Chi ngày không đi đúng một bước ở JDN {jdn}"
            );
        }
    }

    #[test]
    fn can_gio_dem_tu_can_ngay() {
        // Ngày Giáp mở đầu bằng giờ Giáp Tý.
        let ngay_giap = (julian::from_gregorian(2026, 1, 1)..)
            .find(|&jdn| day(jdn).stem == Stem::Giap)
            .expect("luôn có ngày Giáp trong 10 ngày tới");

        assert_eq!(hour(ngay_giap, 23).vietnamese_name(), "Giáp Tý");
        assert_eq!(hour(ngay_giap, 0).vietnamese_name(), "Giáp Tý");
        assert_eq!(hour(ngay_giap, 1).vietnamese_name(), "Ất Sửu");
        assert_eq!(hour(ngay_giap, 12).vietnamese_name(), "Canh Ngọ");
    }

    #[test]
    fn canh_gio_phu_kin_24_gio_khong_ho() {
        let mut da_gap = [false; 12];

        for gio in 0..24 {
            let chi = hour(0, gio).branch;
            da_gap[chi.index() as usize] = true;
            let (bat_dau, ket_thuc) = chi.hour_range();
            let trong_khoang = if bat_dau < ket_thuc {
                (bat_dau..ket_thuc).contains(&gio)
            } else {
                gio >= bat_dau || gio < ket_thuc
            };
            assert!(trong_khoang, "giờ {gio} không nằm trong canh giờ {chi:?}");
        }

        assert!(
            da_gap.iter().all(|&x| x),
            "có canh giờ không ứng với giờ nào"
        );
    }

    #[test]
    fn chu_ky_60_chi_nhan_cap_can_chi_co_that() {
        assert_eq!(StemBranch::from_indexes(0, 0).cycle_index(), Some(0));
        assert_eq!(
            StemBranch {
                stem: Stem::Giap,
                branch: Branch::Suu
            }
            .cycle_index(),
            None,
            "Giáp Sửu không tồn tại trong chu kỳ 60"
        );

        let mut da_gap = [false; 60];
        for i in 0..60_i64 {
            let cap = StemBranch::from_indexes(i, i);
            let vi_tri = cap
                .cycle_index()
                .expect("cặp sinh từ cùng chỉ số luôn có thật");
            assert!(!da_gap[vi_tri as usize], "vị trí {vi_tri} bị trùng");
            da_gap[vi_tri as usize] = true;
        }
        assert!(da_gap.iter().all(|&x| x), "chu kỳ 60 không phủ kín");
    }

    #[test]
    fn con_vat_khop_chi() {
        assert_eq!(Branch::Ty.animal_name(), "Chuột");
        assert_eq!(
            Branch::Mao.animal_name(),
            "Mèo",
            "lịch Việt dùng Mèo, không phải Thỏ"
        );
        assert_eq!(Branch::Ngo.animal_name(), "Ngựa");
    }
}
