//! API mà app Flutter gọi.
//!
//! Lớp này **không** chứa một phép tính lịch nào: nó gọi [`tsulich_core::api`]
//! và trả **JSON dạng chuỗi**, đúng cùng hợp đồng mà cầu nối WebAssembly của
//! website dùng (`crates/tsulich-wasm`). Nhờ vậy app và website đọc đúng một
//! hình dạng dữ liệu, và một thay đổi ở lõi không thể làm hai nền tảng lệch
//! nhau.
//!
//! # Vì sao trả JSON thay vì kiểu Rust
//!
//! `flutter_rust_bridge` dựng được kiểu Dart từ `struct` Rust, nhưng mỗi trường
//! thêm vào là một lần sinh lại mã ở cả hai phía. Trả JSON giữ biên phẳng và
//! bất biến: thêm một trường vào lõi chỉ cần sửa `Model` phía Dart
//! (`apps/mobile/lib/models/calendar_day.dart`), không phải sinh lại cầu nối.
//!
//! # Tên hàm
//!
//! Không tên nào ở đây trùng từ khoá Dart, kể cả sau khi `flutter_rust_bridge`
//! đổi sang `lowerCamelCase` (`LANGUAGE_SELECTION.md` mục 5.4 điểm 3). Cổng
//! chặn: `crates/tsulich-ffi/tests/ten_an_toan_voi_dart.rs`.

use tsulich_core::api::{self, json};

/// Dải năm âm lịch mà lõi đã kiểm chứng, dạng JSON.
#[flutter_rust_bridge::frb(sync)]
#[must_use]
pub fn supported_years_json() -> String {
    json::supported_years(api::supported_years())
}

/// Thông tin một ngày dương lịch, dạng JSON.
///
/// # Lỗi
///
/// Trả thông báo tiếng Việt của lõi khi ngày không tồn tại hoặc ngoài dải hỗ
/// trợ. Phía Dart nhận một ngoại lệ mang đúng chuỗi đó.
#[flutter_rust_bridge::frb(sync)]
pub fn day_info_json(solar_year: i32, solar_month: u32, solar_day: u32) -> Result<String, String> {
    api::day_info_vietnam(solar_year, solar_month, solar_day)
        .map(|day| json::calendar_day(&day))
        .map_err(|error| error.to_string())
}

/// Thông tin mọi ngày của một tháng dương lịch, dạng mảng JSON.
///
/// # Lỗi
///
/// Trả thông báo tiếng Việt của lõi khi tháng không hợp lệ hoặc ngoài dải.
#[flutter_rust_bridge::frb(sync)]
pub fn month_info_json(solar_year: i32, solar_month: u32) -> Result<String, String> {
    api::month_info_vietnam(solar_year, solar_month)
        .map(|days| json::calendar_days(&days))
        .map_err(|error| error.to_string())
}

/// Đổi ngày âm lịch sang ngày dương lịch, dạng JSON.
///
/// # Lỗi
///
/// Trả thông báo tiếng Việt của lõi khi ngày âm đó không tồn tại, kể cả khi xin
/// tháng nhuận mà năm đó không nhuận tháng ấy.
#[flutter_rust_bridge::frb(sync)]
pub fn lunar_to_solar_json(
    lunar_year: i32,
    lunar_month: u32,
    lunar_day: u32,
    lunar_leap: bool,
) -> Result<String, String> {
    api::lunar_to_solar_vietnam(lunar_year, lunar_month, lunar_day, lunar_leap)
        .map(json::solar_day)
        .map_err(|error| error.to_string())
}

/// Tóm tắt một năm âm lịch, dạng JSON.
///
/// # Lỗi
///
/// Trả thông báo tiếng Việt của lõi khi năm ngoài dải hỗ trợ.
#[flutter_rust_bridge::frb(sync)]
pub fn lunar_year_info_json(lunar_year: i32) -> Result<String, String> {
    api::lunar_year_info_vietnam(lunar_year)
        .map(json::lunar_year_summary)
        .map_err(|error| error.to_string())
}

/// Hai mươi bốn tiết khí của một năm dương lịch, dạng mảng JSON.
///
/// # Lỗi
///
/// Trả thông báo tiếng Việt của lõi khi năm ngoài dải hỗ trợ.
#[flutter_rust_bridge::frb(sync)]
pub fn solar_term_days_json(solar_year: i32) -> Result<String, String> {
    api::solar_term_days_vietnam(solar_year)
        .map(|terms| json::solar_term_days(&terms))
        .map_err(|error| error.to_string())
}

/// Kiểm lớp chặn panic ở biên API của lõi.
///
/// App gọi hàm này một lần lúc khởi động: trả `false` nghĩa là bản dựng đã mất
/// lớp chặn panic (`panic = "abort"` lọt vào), và một lỗi nội bộ sẽ làm sập cả
/// app thay vì thành một thông báo (`TESTING_QUALITY.md` mục 5, phiếu KN-0021).
#[flutter_rust_bridge::frb(sync)]
#[must_use]
pub fn panic_guard_works() -> bool {
    api::panic_guard_self_check()
}

#[cfg(test)]
mod tests {
    use super::{
        day_info_json, lunar_to_solar_json, lunar_year_info_json, month_info_json,
        panic_guard_works,
    };

    #[test]
    fn lop_chan_panic_con_hoat_dong() {
        assert!(panic_guard_works());
    }

    #[test]
    fn json_cua_mot_ngay_dung_so_lieu() {
        let json = day_info_json(2026, 2, 17).expect("ngày trong dải hỗ trợ");

        assert!(json.contains(r#""lunarDay":1"#));
        assert!(json.contains(r#""yearStemBranch":"Bính Ngọ""#));
        assert!(json.contains(r#""publicHoliday":true"#));
        assert!(json.contains("Mùng 1 Tết Nguyên đán"));
    }

    #[test]
    fn json_cua_mot_thang_du_so_ngay() {
        let json = month_info_json(2026, 2).expect("tháng trong dải hỗ trợ");
        assert_eq!(json.matches(r#""solarDay":"#).count(), 28);
    }

    #[test]
    fn loi_tra_ve_thong_bao_tieng_viet() {
        let error = day_info_json(2026, 2, 30).expect_err("30/02 không tồn tại");
        assert!(error.contains("không tồn tại"), "nhận: {error}");

        let error = lunar_year_info_json(2101).expect_err("ngoài dải hỗ trợ");
        assert!(error.contains("ngoài dải"), "nhận: {error}");

        let error =
            lunar_to_solar_json(2026, 6, 1, true).expect_err("năm 2026 không nhuận tháng 6");
        assert!(error.contains("không tồn tại"), "nhận: {error}");
    }
}
