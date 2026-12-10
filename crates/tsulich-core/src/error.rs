//! Lỗi của lõi lịch.
//!
//! Nguyên tắc: ngoài dải hỗ trợ thì **trả lỗi tường minh**, không panic và
//! không tính bừa. Một kết quả sai âm thầm ở đây là một ngày lễ sai trên máy
//! người dùng.

use core::fmt;

/// Lỗi khi chuyển đổi hoặc tra cứu lịch.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum CalendarError {
    /// Năm âm lịch nằm ngoài dải đã kiểm chứng bằng bộ dữ liệu đối chiếu.
    LunarYearOutOfRange {
        /// Năm bị từ chối.
        year: i32,
        /// Năm nhỏ nhất được hỗ trợ.
        min: i32,
        /// Năm lớn nhất được hỗ trợ.
        max: i32,
    },
    /// Ngày dương lịch nằm ngoài dải chuyển đổi được (trước mùng 1 Tết của năm
    /// âm nhỏ nhất, hoặc sau ngày cuối của năm âm lớn nhất).
    SolarDateOutOfRange {
        /// Năm dương của ngày bị từ chối.
        year: i32,
        /// Tháng dương của ngày bị từ chối.
        month: u32,
        /// Ngày dương bị từ chối.
        day: u32,
    },
    /// Ngày dương lịch không tồn tại, ví dụ 30/02.
    InvalidSolarDate {
        /// Năm dương.
        year: i32,
        /// Tháng dương.
        month: u32,
        /// Ngày dương.
        day: u32,
    },
    /// Một phép tính trong lõi đã panic và bị lớp chặn ở biên API giữ lại.
    ///
    /// Không bao giờ nên xảy ra: nếu xảy ra thì là lỗi của lõi, không phải lỗi
    /// của dữ liệu vào. Lớp chặn tồn tại để một lỗi như vậy không làm sập cả
    /// ứng dụng (`TESTING_QUALITY.md` mục 5).
    InternalPanic,
    /// Ngày âm lịch không tồn tại: tháng nhuận không có trong năm đó, tháng
    /// ngoài dải 1-12, hoặc ngày 30 của một tháng thiếu (29 ngày).
    InvalidLunarDate {
        /// Năm âm.
        year: i32,
        /// Tháng âm.
        month: u32,
        /// Ngày âm.
        day: u32,
        /// Có phải tháng nhuận hay không.
        leap: bool,
    },
}

impl fmt::Display for CalendarError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match *self {
            Self::LunarYearOutOfRange { year, min, max } => {
                write!(f, "năm âm lịch {year} ngoài dải hỗ trợ {min}-{max}")
            }
            Self::SolarDateOutOfRange { year, month, day } => write!(
                f,
                "ngày dương lịch {day:02}/{month:02}/{year} ngoài dải chuyển đổi được"
            ),
            Self::InvalidSolarDate { year, month, day } => {
                write!(
                    f,
                    "ngày dương lịch {day:02}/{month:02}/{year} không tồn tại"
                )
            }
            Self::InternalPanic => write!(f, "lỗi nội bộ của lõi lịch, phép tính đã bị dừng"),
            Self::InvalidLunarDate {
                year,
                month,
                day,
                leap,
            } => {
                let nhuan = if leap { " nhuận" } else { "" };
                write!(
                    f,
                    "ngày âm lịch {day:02}/{month:02}{nhuan}/{year} không tồn tại"
                )
            }
        }
    }
}

impl core::error::Error for CalendarError {}

#[cfg(test)]
mod tests {
    use super::CalendarError;

    #[test]
    fn thong_bao_loi_viet_bang_tieng_viet_va_neu_du_so_lieu() {
        let loi = CalendarError::LunarYearOutOfRange {
            year: 2200,
            min: 1900,
            max: 2100,
        };
        assert_eq!(
            loi.to_string(),
            "năm âm lịch 2200 ngoài dải hỗ trợ 1900-2100"
        );

        let loi = CalendarError::InvalidLunarDate {
            year: 2026,
            month: 6,
            day: 30,
            leap: true,
        };
        assert_eq!(
            loi.to_string(),
            "ngày âm lịch 30/06 nhuận/2026 không tồn tại"
        );
    }
}
