//! 24 tiết khí: mốc chia năm theo vị trí mặt trời, không theo tháng âm.
//!
//! Mỗi tiết khí là lúc kinh độ biểu kiến của mặt trời qua một bội số của 15 độ.
//! Mười hai mốc ở bội số của **30 độ** là **Trung khí** - chính là phần quyết
//! định tháng nhuận ở [`crate::lunar`]; mười hai mốc còn lại gọi là **Tiết**.
//!
//! Ngày của tiết khí phụ thuộc múi giờ, nên hàm nhận [`TimeZoneRule`] từ ngoài.

use crate::julian;
use crate::sun;
use crate::time_zone::{self, TimeZoneRule};

/// Một trong 24 tiết khí.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum SolarTerm {
    /// Xuân phân, kinh độ 0 độ.
    XuanPhan,
    /// Thanh minh, 15 độ.
    ThanhMinh,
    /// Cốc vũ, 30 độ.
    CocVu,
    /// Lập hạ, 45 độ.
    LapHa,
    /// Tiểu mãn, 60 độ.
    TieuMan,
    /// Mang chủng, 75 độ.
    MangChung,
    /// Hạ chí, 90 độ.
    HaChi,
    /// Tiểu thử, 105 độ.
    TieuThu,
    /// Đại thử, 120 độ.
    DaiThu,
    /// Lập thu, 135 độ.
    LapThu,
    /// Xử thử, 150 độ.
    XuThu,
    /// Bạch lộ, 165 độ.
    BachLo,
    /// Thu phân, 180 độ.
    ThuPhan,
    /// Hàn lộ, 195 độ.
    HanLo,
    /// Sương giáng, 210 độ.
    SuongGiang,
    /// Lập đông, 225 độ.
    LapDong,
    /// Tiểu tuyết, 240 độ.
    TieuTuyet,
    /// Đại tuyết, 255 độ.
    DaiTuyet,
    /// Đông chí, 270 độ.
    DongChi,
    /// Tiểu hàn, 285 độ.
    TieuHan,
    /// Đại hàn, 300 độ.
    DaiHan,
    /// Lập xuân, 315 độ.
    LapXuan,
    /// Vũ thủy, 330 độ.
    VuThuy,
    /// Kinh trập, 345 độ.
    KinhTrap,
}

/// Tên 24 tiết khí, xếp theo kinh độ tăng dần từ 0 độ.
const TERM_NAMES: [&str; 24] = [
    "Xuân phân",
    "Thanh minh",
    "Cốc vũ",
    "Lập hạ",
    "Tiểu mãn",
    "Mang chủng",
    "Hạ chí",
    "Tiểu thử",
    "Đại thử",
    "Lập thu",
    "Xử thử",
    "Bạch lộ",
    "Thu phân",
    "Hàn lộ",
    "Sương giáng",
    "Lập đông",
    "Tiểu tuyết",
    "Đại tuyết",
    "Đông chí",
    "Tiểu hàn",
    "Đại hàn",
    "Lập xuân",
    "Vũ thủy",
    "Kinh trập",
];

impl SolarTerm {
    /// Cả 24 tiết khí, xếp theo kinh độ tăng dần từ 0 độ (Xuân phân).
    pub const ALL: [Self; 24] = [
        Self::XuanPhan,
        Self::ThanhMinh,
        Self::CocVu,
        Self::LapHa,
        Self::TieuMan,
        Self::MangChung,
        Self::HaChi,
        Self::TieuThu,
        Self::DaiThu,
        Self::LapThu,
        Self::XuThu,
        Self::BachLo,
        Self::ThuPhan,
        Self::HanLo,
        Self::SuongGiang,
        Self::LapDong,
        Self::TieuTuyet,
        Self::DaiTuyet,
        Self::DongChi,
        Self::TieuHan,
        Self::DaiHan,
        Self::LapXuan,
        Self::VuThuy,
        Self::KinhTrap,
    ];

    /// Tiết khí ứng với cung 15 độ thứ `index` (lấy phần dư 24).
    #[must_use]
    pub const fn from_index(index: i64) -> Self {
        Self::ALL[index.rem_euclid(24) as usize]
    }

    /// Vị trí trong vòng 24 tiết khí, `0` là Xuân phân.
    #[must_use]
    pub const fn index(self) -> u32 {
        self as u32
    }

    /// Kinh độ mặt trời của tiết khí này, tính bằng độ.
    #[must_use]
    pub const fn longitude_degrees(self) -> u32 {
        self as u32 * 15
    }

    /// Tên tiếng Việt.
    #[must_use]
    pub const fn vietnamese_name(self) -> &'static str {
        TERM_NAMES[self as usize]
    }

    /// Đây có phải **Trung khí** (kinh độ là bội số của 30 độ) hay không.
    ///
    /// Trung khí là mốc quyết định tháng nhuận: tháng âm không chứa Trung khí
    /// nào thì thành tháng nhuận.
    #[must_use]
    pub const fn is_major(self) -> bool {
        self.longitude_degrees().is_multiple_of(30)
    }
}

/// Tiết khí đang có hiệu lực tại nửa đêm đầu ngày `jdn`.
#[must_use]
pub fn current(jdn: i64, tz: TimeZoneRule) -> SolarTerm {
    let tt = time_zone::tt_of_local_midnight(jdn, tz);
    let cung = (sun::apparent_longitude(tt) / 15.0).floor() as i64;
    SolarTerm::from_index(cung)
}

/// Tiết khí **bắt đầu** trong ngày `jdn`, `None` nếu ngày đó không có tiết khí nào.
#[must_use]
pub fn starting_on(jdn: i64, tz: TimeZoneRule) -> Option<SolarTerm> {
    let hom_nay = current(jdn, tz);
    if hom_nay == current(jdn - 1, tz) {
        None
    } else {
        Some(hom_nay)
    }
}

/// Ngày (JDN) bắt đầu tiết khí `term` trong năm dương `year`.
#[must_use]
pub fn start_day(term: SolarTerm, year: i32, tz: TimeZoneRule) -> i64 {
    // Mặt trời ở kinh độ khoảng 280 độ vào 01/01, nên quãng đường còn lại chia
    // cho tốc độ trung bình là phỏng đoán đủ tốt cho bước lặp ở `sun`.
    let kinh_do = f64::from(term.longitude_degrees());
    let ngay_uoc_luong = (kinh_do - 280.0).rem_euclid(360.0) / 0.985_647;
    let guess = julian::from_gregorian(year, 1, 1) as f64 + ngay_uoc_luong;

    time_zone::local_day_of_tt(sun::longitude_crossing(kinh_do, guess), tz)
}

#[cfg(test)]
mod tests {
    use super::{SolarTerm, current, start_day, starting_on};
    use crate::julian;
    use crate::time_zone::TimeZoneRule;

    const VN: TimeZoneRule = TimeZoneRule::Vietnam;

    #[test]
    fn hai_muoi_bon_tiet_khi_cach_nhau_dung_15_do() {
        for (i, term) in SolarTerm::ALL.iter().enumerate() {
            assert_eq!(term.index() as usize, i, "thứ tự ALL lệch ở {i}");
            assert_eq!(term.longitude_degrees(), i as u32 * 15);
        }

        let so_trung_khi = SolarTerm::ALL.iter().filter(|t| t.is_major()).count();
        assert_eq!(so_trung_khi, 12, "phải có đúng 12 Trung khí");
    }

    #[test]
    fn bon_tiet_khi_lon_dung_vi_tri() {
        assert_eq!(SolarTerm::XuanPhan.longitude_degrees(), 0);
        assert_eq!(SolarTerm::HaChi.longitude_degrees(), 90);
        assert_eq!(SolarTerm::ThuPhan.longitude_degrees(), 180);
        assert_eq!(SolarTerm::DongChi.longitude_degrees(), 270);
        assert!(SolarTerm::DongChi.is_major());
        assert!(
            !SolarTerm::LapXuan.is_major(),
            "Lập xuân là Tiết, không phải Trung khí"
        );
    }

    #[test]
    fn ngay_tiet_khi_khop_lich_in() {
        // Ngày tiết khí trên lịch Việt Nam (giờ UTC+7).
        let mocs = [
            (SolarTerm::LapXuan, 2026, 2, 4),
            (SolarTerm::XuanPhan, 2026, 3, 20),
            (SolarTerm::HaChi, 2026, 6, 21),
            (SolarTerm::ThuPhan, 2026, 9, 23),
            (SolarTerm::DongChi, 2026, 12, 22),
            (SolarTerm::DongChi, 2024, 12, 21),
            (SolarTerm::ThanhMinh, 2026, 4, 5),
        ];

        for (term, nam, thang, ngay) in mocs {
            let tinh = julian::to_gregorian(start_day(term, nam, VN));
            assert_eq!(
                tinh,
                (nam, thang, ngay),
                "{} năm {nam}: lõi ra {:02}/{:02}, lịch in ghi {ngay:02}/{thang:02}",
                term.vietnamese_name(),
                tinh.2,
                tinh.1
            );
        }
    }

    #[test]
    fn moi_nam_co_dung_24_tiet_khi_khong_thieu_khong_trung() {
        for nam in 1900..=2100 {
            let dau = julian::from_gregorian(nam, 1, 1);
            let cuoi = julian::from_gregorian(nam, 12, 31);
            let mut dem = 0;
            let mut da_gap = [false; 24];

            for jdn in dau..=cuoi {
                if let Some(term) = starting_on(jdn, VN) {
                    dem += 1;
                    let i = term.index() as usize;
                    assert!(
                        !da_gap[i],
                        "năm {nam} có hai lần {}",
                        term.vietnamese_name()
                    );
                    da_gap[i] = true;
                }
            }

            assert_eq!(dem, 24, "năm {nam} có {dem} tiết khí");
        }
    }

    #[test]
    fn tiet_khi_dang_hieu_luc_khop_voi_tiet_khi_vua_bat_dau() {
        let dau = julian::from_gregorian(2026, 1, 1);

        for jdn in dau..dau + 365 {
            if let Some(term) = starting_on(jdn, VN) {
                assert_eq!(current(jdn, VN), term);
                assert_ne!(current(jdn - 1, VN), term);
            }
        }
    }

    #[test]
    fn dong_chi_tinh_bang_hai_duong_cho_cung_mot_ngay() {
        // `start_day` dò từ kinh độ, `lunar::winter_solstice` dò từ phỏng đoán
        // 21/12. Hai đường phải gặp nhau ở mọi năm trong dải.
        for nam in 1900..=2100 {
            assert_eq!(
                start_day(SolarTerm::DongChi, nam, VN),
                crate::lunar::winter_solstice(nam, VN).to_jdn(),
                "Đông chí năm {nam} lệch giữa hai cách tính"
            );
        }
    }
}
