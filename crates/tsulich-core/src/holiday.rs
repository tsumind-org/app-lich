//! Ngày lễ, ngày kỷ niệm và ngày lễ truyền thống của Việt Nam.
//!
//! Dữ liệu ngày lễ nằm trong hai bảng hằng ở đầu mô-đun, tách hẳn khỏi phần
//! tính toán: thêm hoặc sửa một ngày lễ là sửa dữ liệu, không sửa thuật toán.
//!
//! # Ranh giới của mô-đun này
//!
//! Lõi chỉ biết **ngày nào là ngày gì**. Số ngày nghỉ thực tế của một dịp do
//! Chính phủ ấn định hằng năm (ví dụ Tết Âm lịch nghỉ 5 ngày nhưng chọn ngày nào
//! thì mỗi năm một quyết định, Quốc khánh nghỉ 2 ngày và ngày thứ hai kề 02/09
//! cũng vậy), nên lõi `MUST NOT` tự suy ra lịch nghỉ. Phần đó thuộc lớp giao
//! diện, lấy từ cấu hình người dùng cập nhật được.

use crate::lunar::{LunarDate, SolarDate};

/// Mức của một ngày đáng chú ý.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum HolidayKind {
    /// Ngày nghỉ lễ theo Bộ luật Lao động 2019 điều 112.
    PublicHoliday,
    /// Lễ truyền thống, không phải ngày nghỉ theo luật.
    Traditional,
    /// Ngày kỷ niệm, không phải ngày nghỉ theo luật.
    Observance,
}

/// Cách xác định ngày của một dịp lễ.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum HolidayDate {
    /// Ngày dương lịch cố định.
    Solar {
        /// Tháng dương, 1-12.
        month: u32,
        /// Ngày dương.
        day: u32,
    },
    /// Ngày âm lịch cố định, **không** tính tháng nhuận.
    Lunar {
        /// Tháng âm, 1-12.
        month: u32,
        /// Ngày âm.
        day: u32,
    },
    /// Ngày cuối của một tháng âm (29 nếu tháng thiếu, 30 nếu tháng đủ).
    LunarLastDay {
        /// Tháng âm, 1-12.
        month: u32,
    },
}

/// Một dịp lễ.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct Holiday {
    /// Tên hiển thị bằng tiếng Việt.
    pub name: &'static str,
    /// Mức của dịp lễ.
    pub kind: HolidayKind,
    /// Cách xác định ngày.
    pub date: HolidayDate,
}

/// Ngày lễ theo dương lịch.
const SOLAR_HOLIDAYS: &[Holiday] = &[
    Holiday {
        name: "Tết Dương lịch",
        kind: HolidayKind::PublicHoliday,
        date: HolidayDate::Solar { month: 1, day: 1 },
    },
    Holiday {
        name: "Ngày thành lập Đảng Cộng sản Việt Nam",
        kind: HolidayKind::Observance,
        date: HolidayDate::Solar { month: 2, day: 3 },
    },
    Holiday {
        name: "Ngày Thầy thuốc Việt Nam",
        kind: HolidayKind::Observance,
        date: HolidayDate::Solar { month: 2, day: 27 },
    },
    Holiday {
        name: "Ngày Quốc tế Phụ nữ",
        kind: HolidayKind::Observance,
        date: HolidayDate::Solar { month: 3, day: 8 },
    },
    Holiday {
        name: "Ngày thành lập Đoàn Thanh niên Cộng sản Hồ Chí Minh",
        kind: HolidayKind::Observance,
        date: HolidayDate::Solar { month: 3, day: 26 },
    },
    Holiday {
        name: "Ngày Giải phóng miền Nam, thống nhất đất nước",
        kind: HolidayKind::PublicHoliday,
        date: HolidayDate::Solar { month: 4, day: 30 },
    },
    Holiday {
        name: "Ngày Quốc tế Lao động",
        kind: HolidayKind::PublicHoliday,
        date: HolidayDate::Solar { month: 5, day: 1 },
    },
    Holiday {
        name: "Ngày Chiến thắng Điện Biên Phủ",
        kind: HolidayKind::Observance,
        date: HolidayDate::Solar { month: 5, day: 7 },
    },
    Holiday {
        name: "Ngày sinh Chủ tịch Hồ Chí Minh",
        kind: HolidayKind::Observance,
        date: HolidayDate::Solar { month: 5, day: 19 },
    },
    Holiday {
        name: "Ngày Quốc tế Thiếu nhi",
        kind: HolidayKind::Observance,
        date: HolidayDate::Solar { month: 6, day: 1 },
    },
    Holiday {
        name: "Ngày Báo chí Cách mạng Việt Nam",
        kind: HolidayKind::Observance,
        date: HolidayDate::Solar { month: 6, day: 21 },
    },
    Holiday {
        name: "Ngày Gia đình Việt Nam",
        kind: HolidayKind::Observance,
        date: HolidayDate::Solar { month: 6, day: 28 },
    },
    Holiday {
        name: "Ngày Thương binh liệt sĩ",
        kind: HolidayKind::Observance,
        date: HolidayDate::Solar { month: 7, day: 27 },
    },
    Holiday {
        name: "Ngày Cách mạng tháng Tám thành công",
        kind: HolidayKind::Observance,
        date: HolidayDate::Solar { month: 8, day: 19 },
    },
    Holiday {
        name: "Ngày Quốc khánh",
        kind: HolidayKind::PublicHoliday,
        date: HolidayDate::Solar { month: 9, day: 2 },
    },
    Holiday {
        name: "Ngày Giải phóng Thủ đô",
        kind: HolidayKind::Observance,
        date: HolidayDate::Solar { month: 10, day: 10 },
    },
    Holiday {
        name: "Ngày Phụ nữ Việt Nam",
        kind: HolidayKind::Observance,
        date: HolidayDate::Solar { month: 10, day: 20 },
    },
    Holiday {
        name: "Ngày Nhà giáo Việt Nam",
        kind: HolidayKind::Observance,
        date: HolidayDate::Solar { month: 11, day: 20 },
    },
    Holiday {
        name: "Ngày thành lập Quân đội nhân dân Việt Nam",
        kind: HolidayKind::Observance,
        date: HolidayDate::Solar { month: 12, day: 22 },
    },
    Holiday {
        name: "Lễ Giáng sinh",
        kind: HolidayKind::Observance,
        date: HolidayDate::Solar { month: 12, day: 25 },
    },
];

/// Ngày lễ theo âm lịch.
const LUNAR_HOLIDAYS: &[Holiday] = &[
    Holiday {
        name: "Mùng 1 Tết Nguyên đán",
        kind: HolidayKind::PublicHoliday,
        date: HolidayDate::Lunar { month: 1, day: 1 },
    },
    Holiday {
        name: "Mùng 2 Tết Nguyên đán",
        kind: HolidayKind::PublicHoliday,
        date: HolidayDate::Lunar { month: 1, day: 2 },
    },
    Holiday {
        name: "Mùng 3 Tết Nguyên đán",
        kind: HolidayKind::PublicHoliday,
        date: HolidayDate::Lunar { month: 1, day: 3 },
    },
    Holiday {
        name: "Rằm tháng Giêng (Tết Nguyên tiêu)",
        kind: HolidayKind::Traditional,
        date: HolidayDate::Lunar { month: 1, day: 15 },
    },
    Holiday {
        name: "Tết Hàn thực",
        kind: HolidayKind::Traditional,
        date: HolidayDate::Lunar { month: 3, day: 3 },
    },
    Holiday {
        name: "Giỗ Tổ Hùng Vương",
        kind: HolidayKind::PublicHoliday,
        date: HolidayDate::Lunar { month: 3, day: 10 },
    },
    Holiday {
        name: "Lễ Phật đản",
        kind: HolidayKind::Traditional,
        date: HolidayDate::Lunar { month: 4, day: 15 },
    },
    Holiday {
        name: "Tết Đoan ngọ",
        kind: HolidayKind::Traditional,
        date: HolidayDate::Lunar { month: 5, day: 5 },
    },
    Holiday {
        name: "Rằm tháng Bảy (Lễ Vu Lan)",
        kind: HolidayKind::Traditional,
        date: HolidayDate::Lunar { month: 7, day: 15 },
    },
    Holiday {
        name: "Tết Trung thu",
        kind: HolidayKind::Traditional,
        date: HolidayDate::Lunar { month: 8, day: 15 },
    },
    Holiday {
        name: "Tết Trùng cửu",
        kind: HolidayKind::Traditional,
        date: HolidayDate::Lunar { month: 9, day: 9 },
    },
    Holiday {
        name: "Rằm tháng Mười (Tết Hạ nguyên)",
        kind: HolidayKind::Traditional,
        date: HolidayDate::Lunar { month: 10, day: 15 },
    },
    Holiday {
        name: "Ngày ông Công ông Táo",
        kind: HolidayKind::Traditional,
        date: HolidayDate::Lunar { month: 12, day: 23 },
    },
    Holiday {
        name: "Tất niên (30 Tết)",
        kind: HolidayKind::PublicHoliday,
        date: HolidayDate::LunarLastDay { month: 12 },
    },
];

/// Đủ dữ kiện để tra ngày lễ của một ngày, không cần tính lại lịch.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct DayContext {
    /// Ngày dương lịch.
    pub solar: SolarDate,
    /// Ngày âm lịch tương ứng.
    pub lunar: LunarDate,
    /// Số ngày của tháng âm đang xét, để biết ngày cuối tháng là 29 hay 30.
    pub lunar_month_day_count: u32,
}

/// Mọi dịp lễ rơi vào ngày này.
#[must_use]
pub fn of_day(context: DayContext) -> Vec<&'static Holiday> {
    let mut ket_qua: Vec<&'static Holiday> = SOLAR_HOLIDAYS
        .iter()
        .filter(|le| match le.date {
            HolidayDate::Solar { month, day } => {
                context.solar.month == month && context.solar.day == day
            }
            _ => false,
        })
        .collect();

    // Lễ âm lịch luôn nằm ở tháng chính, không bao giờ ở tháng nhuận.
    if !context.lunar.leap {
        ket_qua.extend(LUNAR_HOLIDAYS.iter().filter(|le| match le.date {
            HolidayDate::Lunar { month, day } => {
                context.lunar.month == month && context.lunar.day == day
            }
            HolidayDate::LunarLastDay { month } => {
                context.lunar.month == month && context.lunar.day == context.lunar_month_day_count
            }
            HolidayDate::Solar { .. } => false,
        }));
    }

    ket_qua
}

/// Ngày này có phải ngày nghỉ lễ theo Bộ luật Lao động hay không.
///
/// Không tính ngày nghỉ bù và không tính ngày thứ hai của dịp Quốc khánh, vì
/// hai thứ đó do Chính phủ ấn định hằng năm (xem phần đầu mô-đun).
#[must_use]
pub fn is_public_holiday(context: DayContext) -> bool {
    of_day(context)
        .iter()
        .any(|le| le.kind == HolidayKind::PublicHoliday)
}

/// Toàn bộ dữ liệu ngày lễ dương lịch, để lớp giao diện dựng danh sách.
#[must_use]
pub const fn solar_table() -> &'static [Holiday] {
    SOLAR_HOLIDAYS
}

/// Toàn bộ dữ liệu ngày lễ âm lịch, để lớp giao diện dựng danh sách.
#[must_use]
pub const fn lunar_table() -> &'static [Holiday] {
    LUNAR_HOLIDAYS
}

#[cfg(test)]
mod tests {
    use super::{
        DayContext, HolidayDate, HolidayKind, is_public_holiday, lunar_table, of_day, solar_table,
    };
    use crate::lunar::{LunarDate, SolarDate};

    /// Dựng ngữ cảnh từ ngày dương và ngày âm, tháng âm đủ 30 ngày.
    fn ngu_canh(
        duong: (i32, u32, u32),
        am: (i32, u32, u32, bool),
        so_ngay_thang_am: u32,
    ) -> DayContext {
        DayContext {
            solar: SolarDate {
                year: duong.0,
                month: duong.1,
                day: duong.2,
            },
            lunar: LunarDate::new(am.0, am.1, am.2, am.3),
            lunar_month_day_count: so_ngay_thang_am,
        }
    }

    #[test]
    fn bang_du_lieu_khong_co_dong_trung_nhau() {
        for (i, a) in solar_table().iter().enumerate() {
            for b in solar_table().iter().skip(i + 1) {
                assert_ne!(
                    a.date, b.date,
                    "hai ngày lễ dương trùng ngày: {} và {}",
                    a.name, b.name
                );
            }
        }
        for (i, a) in lunar_table().iter().enumerate() {
            for b in lunar_table().iter().skip(i + 1) {
                assert_ne!(
                    a.date, b.date,
                    "hai ngày lễ âm trùng ngày: {} và {}",
                    a.name, b.name
                );
            }
        }
    }

    #[test]
    fn bang_du_lieu_dung_loai_ngay() {
        for le in solar_table() {
            assert!(
                matches!(le.date, HolidayDate::Solar { .. }),
                "{} nằm trong bảng dương nhưng khai ngày âm",
                le.name
            );
        }
        for le in lunar_table() {
            assert!(
                !matches!(le.date, HolidayDate::Solar { .. }),
                "{} nằm trong bảng âm nhưng khai ngày dương",
                le.name
            );
        }
    }

    #[test]
    fn nam_ngay_nghi_le_theo_luat_deu_co_trong_bang() {
        let can_co = [
            "Tết Dương lịch",
            "Ngày Giải phóng miền Nam, thống nhất đất nước",
            "Ngày Quốc tế Lao động",
            "Ngày Quốc khánh",
            "Giỗ Tổ Hùng Vương",
            "Mùng 1 Tết Nguyên đán",
        ];

        for ten in can_co {
            let co = solar_table()
                .iter()
                .chain(lunar_table())
                .any(|le| le.name == ten && le.kind == HolidayKind::PublicHoliday);
            assert!(co, "thiếu ngày nghỉ lễ {ten}");
        }
    }

    #[test]
    fn tra_dung_ngay_le_duong_va_am_trong_cung_mot_ngay() {
        // 01/01 dương trùng mùng 1 Tết là chuyện không thể xảy ra, nên dùng một
        // ngày chỉ có lễ dương và một ngày chỉ có lễ âm.
        let chi_le_duong = ngu_canh((2026, 4, 30), (2026, 3, 14, false), 30);
        let ten: Vec<&str> = of_day(chi_le_duong).iter().map(|le| le.name).collect();
        assert_eq!(ten, vec!["Ngày Giải phóng miền Nam, thống nhất đất nước"]);
        assert!(is_public_holiday(chi_le_duong));

        let chi_le_am = ngu_canh((2026, 9, 25), (2026, 8, 15, false), 30);
        let ten: Vec<&str> = of_day(chi_le_am).iter().map(|le| le.name).collect();
        assert_eq!(ten, vec!["Tết Trung thu"]);
        assert!(
            !is_public_holiday(chi_le_am),
            "Trung thu không phải ngày nghỉ lễ"
        );
    }

    #[test]
    fn le_am_lich_khong_roi_vao_thang_nhuan() {
        let thang_chinh = ngu_canh((2026, 6, 19), (2026, 5, 5, false), 30);
        let thang_nhuan = ngu_canh((2026, 7, 19), (2026, 5, 5, true), 30);

        assert_eq!(
            of_day(thang_chinh).len(),
            1,
            "Tết Đoan ngọ phải ở tháng 5 chính"
        );
        assert!(
            of_day(thang_nhuan).is_empty(),
            "tháng 5 nhuận không có Tết Đoan ngọ"
        );
    }

    #[test]
    fn tat_nien_la_ngay_cuoi_thang_12_am_du_thang_du_hay_thieu() {
        let thang_du = ngu_canh((2027, 2, 5), (2026, 12, 30, false), 30);
        assert!(
            of_day(thang_du)
                .iter()
                .any(|le| le.name == "Tất niên (30 Tết)"),
            "tháng 12 đủ thì ngày 30 là Tất niên"
        );

        let thang_thieu = ngu_canh((2027, 2, 5), (2026, 12, 29, false), 29);
        assert!(
            of_day(thang_thieu)
                .iter()
                .any(|le| le.name == "Tất niên (30 Tết)"),
            "tháng 12 thiếu thì ngày 29 là Tất niên"
        );

        let truoc_do = ngu_canh((2027, 2, 4), (2026, 12, 29, false), 30);
        assert!(
            !of_day(truoc_do)
                .iter()
                .any(|le| le.name == "Tất niên (30 Tết)"),
            "ngày 29 của tháng đủ chưa phải Tất niên"
        );
    }

    #[test]
    fn ngay_thuong_khong_co_le_nao() {
        let ngay_thuong = ngu_canh((2026, 6, 10), (2026, 4, 25, false), 29);
        assert!(of_day(ngay_thuong).is_empty());
        assert!(!is_public_holiday(ngay_thuong));
    }
}
