//! Lõi lịch âm dương Việt Nam của TsuLich.
//!
//! Crate này là **lõi thuần**: không I/O, không mạng, không gọi API của hệ điều
//! hành, không biết mình đang chạy trên Android hay trong trình duyệt. Cùng một
//! mã nguồn chạy cho app Flutter (qua `flutter_rust_bridge`) và cho website
//! (qua WebAssembly), nên hai nền tảng không bao giờ ra hai kết quả khác nhau.
//!
//! # Vào việc nhanh
//!
//! ```
//! use tsulich_core::{SolarDate, TimeZoneRule, solar_to_lunar};
//!
//! let ngay = SolarDate::new(2026, 2, 17)?;
//! let am = solar_to_lunar(ngay, TimeZoneRule::Vietnam)?;
//!
//! assert_eq!((am.year, am.month, am.day, am.leap), (2026, 1, 1, false));
//! # Ok::<(), tsulich_core::CalendarError>(())
//! ```
//!
//! # Múi giờ là tham số, không phải hằng số
//!
//! Lịch âm Việt Nam khác lịch âm Trung Quốc **chỉ** ở múi giờ dùng để cắt ngày
//! khi xác định kỳ Sóc và Trung khí: Việt Nam UTC+7 (UTC+8 trước 01/01/1968),
//! Trung Quốc UTC+8. Vì vậy mọi hàm công khai nhận [`TimeZoneRule`] từ bên
//! ngoài, và lõi không bao giờ tự chọn múi giờ.
//!
//! ```
//! use tsulich_core::{SolarDate, TimeZoneRule, solar_to_lunar};
//!
//! // Kỳ Sóc tháng 2 năm 2007 rơi vào 23 giờ 14 ngày 17/02 giờ Việt Nam, tức là
//! // 00 giờ 14 ngày 18/02 giờ Trung Quốc. Đó là năm hai nước ăn Tết lệch nhau.
//! let tet_viet = solar_to_lunar(SolarDate::new(2007, 2, 17)?, TimeZoneRule::Vietnam)?;
//! let cung_ngay_o_trung_quoc =
//!     solar_to_lunar(SolarDate::new(2007, 2, 17)?, TimeZoneRule::Fixed(8.0))?;
//!
//! assert_eq!((tet_viet.month, tet_viet.day), (1, 1));
//! assert_eq!(cung_ngay_o_trung_quoc.month, 12);
//! # Ok::<(), tsulich_core::CalendarError>(())
//! ```
//!
//! # Dải hỗ trợ
//!
//! Năm âm lịch [`MIN_LUNAR_YEAR`] tới [`MAX_LUNAR_YEAR`], là dải đã chạy đối
//! chiếu trọn bộ (xem `tests/doi-chieu/`). Ngoài dải, lõi trả lỗi tường minh
//! chứ không tính bừa và không panic.

#![forbid(unsafe_code)]

// TESTING_QUALITY.md mục 5 (phiếu KN-0021): biên FFI của P2 chặn panic bằng
// `catch_unwind`, lớp chặn đó không chạy nếu bản dựng đặt `panic = "abort"`.
// Bắt lỗi ngay lúc biên dịch thay vì để app sập khi chạy.
//
// Trừ WebAssembly: `wasm32-unknown-unknown` chỉ có một chiến lược panic là
// `abort`, và lõi đi vào website qua `wasm-bindgen` chứ không qua biên FFI dùng
// `catch_unwind`, nên ràng buộc này không áp cho đích đó.
#[cfg(all(panic = "abort", not(target_family = "wasm")))]
compile_error!(
    "TsuLich: bản dựng đang đặt panic = \"abort\". Biên FFI cần panic = \"unwind\" (xem profile.release ở Cargo.toml gốc)."
);

pub mod api;
pub mod delta_t;
pub mod error;
pub mod holiday;
pub mod julian;
pub mod lucky_hour;
pub mod lunar;
pub mod moon;
pub mod sexagenary;
pub mod solar_term;
pub mod sun;
pub mod time_zone;

pub use error::CalendarError;
pub use holiday::{DayContext, Holiday, HolidayKind};
pub use julian::Weekday;
pub use lunar::{
    LunarDate, LunarMonth, LunarYear, MAX_LUNAR_YEAR, MIN_LUNAR_YEAR, SolarDate, leap_month,
    lunar_new_year, lunar_to_solar, lunar_year, solar_to_lunar, supported_solar_jdn_range,
    winter_solstice,
};
pub use sexagenary::{Branch, Stem, StemBranch};
pub use solar_term::SolarTerm;
pub use time_zone::TimeZoneRule;
