//! Cầu nối WebAssembly cho website `lich.tsumind.com`.
//!
//! Lớp này **không** chứa một phép tính lịch nào: nó chỉ gọi
//! [`tsulich_core::api`] và đổi kết quả sang kiểu mà JavaScript đọc được. Nhờ
//! vậy website và app Android dùng đúng một bản thuật toán, không bao giờ lệch
//! nhau một ngày (`docs/ARCHITECTURE.md` mục 4).
//!
//! Dữ liệu trả về là **JSON dạng chuỗi**, không phải đối tượng `JsValue` dựng
//! từng trường. Lý do: mã sinh ra nhỏ hơn hẳn (ngân sách JS của website là 170
//! KB gzip), và phía TypeScript đã có kiểu riêng để kiểm tại biên.

#![forbid(unsafe_code)]

use tsulich_core::api::{self, CalendarDay};
use wasm_bindgen::prelude::wasm_bindgen;

/// Thông tin một ngày, dạng JSON.
///
/// Trả về `Err` kèm thông báo tiếng Việt khi ngày không tồn tại hoặc ngoài dải
/// hỗ trợ; phía JavaScript nhận một `Error` có `message` đó.
#[wasm_bindgen(js_name = dayInfo)]
pub fn day_info(solar_year: i32, solar_month: u32, solar_day: u32) -> Result<String, String> {
    api::day_info_vietnam(solar_year, solar_month, solar_day)
        .map(|ngay| day_to_json(&ngay))
        .map_err(|loi| loi.to_string())
}

/// Thông tin mọi ngày của một tháng dương lịch, dạng mảng JSON.
#[wasm_bindgen(js_name = monthInfo)]
pub fn month_info(solar_year: i32, solar_month: u32) -> Result<String, String> {
    api::month_info_vietnam(solar_year, solar_month)
        .map(|cac_ngay| {
            let than = cac_ngay
                .iter()
                .map(day_to_json)
                .collect::<Vec<String>>()
                .join(",");
            format!("[{than}]")
        })
        .map_err(|loi| loi.to_string())
}

/// Đổi ngày âm lịch sang ngày dương lịch, dạng JSON `{"year":…,"month":…,"day":…}`.
#[wasm_bindgen(js_name = lunarToSolar)]
pub fn lunar_to_solar(
    lunar_year: i32,
    lunar_month: u32,
    lunar_day: u32,
    lunar_leap: bool,
) -> Result<String, String> {
    api::lunar_to_solar_vietnam(lunar_year, lunar_month, lunar_day, lunar_leap)
        .map(|ngay| {
            format!(
                r#"{{"year":{},"month":{},"day":{}}}"#,
                ngay.solar_year, ngay.solar_month, ngay.solar_day
            )
        })
        .map_err(|loi| loi.to_string())
}

/// Tóm tắt một năm âm lịch, dạng JSON.
#[wasm_bindgen(js_name = lunarYearInfo)]
pub fn lunar_year_info(lunar_year: i32) -> Result<String, String> {
    api::lunar_year_info_vietnam(lunar_year)
        .map(|nam| {
            format!(
                r#"{{"lunarYear":{},"leapMonth":{},"monthCount":{},"dayCount":{},"newYear":{{"year":{},"month":{},"day":{}}}}}"#,
                nam.lunar_year,
                nam.leap_month,
                nam.month_count,
                nam.day_count,
                nam.new_year_day.solar_year,
                nam.new_year_day.solar_month,
                nam.new_year_day.solar_day
            )
        })
        .map_err(|loi| loi.to_string())
}

/// Hai mươi bốn tiết khí của một năm dương lịch, dạng mảng JSON.
#[wasm_bindgen(js_name = solarTermDays)]
pub fn solar_term_days(solar_year: i32) -> Result<String, String> {
    api::solar_term_days_vietnam(solar_year)
        .map(|cac_tiet| {
            let than = cac_tiet
                .iter()
                .map(|tiet| {
                    format!(
                        r#"{{"name":{},"major":{},"day":{{"year":{},"month":{},"day":{}}}}}"#,
                        json_string(&tiet.term_name),
                        tiet.major_term,
                        tiet.start_day.solar_year,
                        tiet.start_day.solar_month,
                        tiet.start_day.solar_day
                    )
                })
                .collect::<Vec<String>>()
                .join(",");
            format!("[{than}]")
        })
        .map_err(|loi| loi.to_string())
}

/// Dải năm âm lịch mà lõi đã kiểm chứng, dạng JSON.
#[wasm_bindgen(js_name = supportedYears)]
#[must_use]
pub fn supported_years() -> String {
    let dai = api::supported_years();
    format!(
        r#"{{"minYear":{},"maxYear":{}}}"#,
        dai.min_year, dai.max_year
    )
}

/// Đổi một ngày sang JSON.
fn day_to_json(ngay: &CalendarDay) -> String {
    format!(
        concat!(
            r#"{{"solarYear":{},"solarMonth":{},"solarDay":{},"#,
            r#""lunarYear":{},"lunarMonth":{},"lunarDay":{},"lunarLeap":{},"#,
            r#""lunarMonthDayCount":{},"weekday":{},"yearStemBranch":{},"#,
            r#""monthStemBranch":{},"dayStemBranch":{},"solarTerm":{},"#,
            r#""solarTermStartsToday":{},"luckyHours":{},"holidays":{},"publicHoliday":{}}}"#
        ),
        ngay.solar_year,
        ngay.solar_month,
        ngay.solar_day,
        ngay.lunar_year,
        ngay.lunar_month,
        ngay.lunar_day,
        ngay.lunar_leap,
        ngay.lunar_month_day_count,
        json_string(&ngay.weekday_name),
        json_string(&ngay.year_stem_branch),
        json_string(&ngay.month_stem_branch),
        json_string(&ngay.day_stem_branch),
        json_string(&ngay.solar_term_name),
        ngay.solar_term_starts_today,
        json_array(&ngay.lucky_hour_names),
        json_array(&ngay.holiday_names),
        ngay.public_holiday
    )
}

/// Đóng gói một chuỗi thành chuỗi JSON đã thoát ký tự.
///
/// Tên lễ và tên can chi là dữ liệu hằng trong lõi nên không chứa ký tự lạ,
/// nhưng vẫn thoát đầy đủ: một ngày nào đó bảng dữ liệu sẽ có dấu ngoặc kép.
fn json_string(gia_tri: &str) -> String {
    let mut ket_qua = String::with_capacity(gia_tri.len() + 2);
    ket_qua.push('"');

    for ky_tu in gia_tri.chars() {
        match ky_tu {
            '"' => ket_qua.push_str("\\\""),
            '\\' => ket_qua.push_str("\\\\"),
            '\n' => ket_qua.push_str("\\n"),
            '\r' => ket_qua.push_str("\\r"),
            '\t' => ket_qua.push_str("\\t"),
            c if c < ' ' => ket_qua.push_str(&format!("\\u{:04x}", c as u32)),
            c => ket_qua.push(c),
        }
    }

    ket_qua.push('"');
    ket_qua
}

/// Đóng gói danh sách chuỗi thành mảng JSON.
fn json_array(cac_gia_tri: &[String]) -> String {
    let than = cac_gia_tri
        .iter()
        .map(|gia_tri| json_string(gia_tri))
        .collect::<Vec<String>>()
        .join(",");
    format!("[{than}]")
}

#[cfg(test)]
mod tests {
    use super::{
        day_info, json_string, lunar_to_solar, lunar_year_info, month_info, solar_term_days,
        supported_years,
    };

    #[test]
    fn json_cua_mot_ngay_doc_duoc_va_dung_so_lieu() {
        let json = day_info(2026, 2, 17).expect("ngày trong dải hỗ trợ");

        assert!(json.contains(r#""lunarDay":1"#));
        assert!(json.contains(r#""lunarMonth":1"#));
        assert!(json.contains(r#""yearStemBranch":"Bính Ngọ""#));
        assert!(json.contains(r#""publicHoliday":true"#));
        assert!(json.contains("Mùng 1 Tết Nguyên đán"));
    }

    #[test]
    fn json_cua_mot_thang_du_so_ngay() {
        let json = month_info(2026, 2).expect("tháng trong dải hỗ trợ");
        assert_eq!(json.matches(r#""solarDay":"#).count(), 28);
        assert!(json.starts_with('['));
        assert!(json.ends_with(']'));
    }

    #[test]
    fn loi_tra_ve_thong_bao_tieng_viet() {
        let loi = day_info(2026, 2, 30).expect_err("30/02 không tồn tại");
        assert!(loi.contains("không tồn tại"), "nhận: {loi}");

        let loi = day_info(1800, 1, 1).expect_err("ngoài dải hỗ trợ");
        assert!(loi.contains("ngoài dải"), "nhận: {loi}");
    }

    #[test]
    fn doi_am_sang_duong_va_tom_tat_nam() {
        assert_eq!(
            lunar_to_solar(2026, 1, 1, false).expect("ngày có thật"),
            r#"{"year":2026,"month":2,"day":17}"#
        );
        assert!(
            lunar_year_info(2025)
                .expect("năm trong dải hỗ trợ")
                .contains(r#""leapMonth":6"#)
        );
    }

    #[test]
    fn danh_sach_tiet_khi_va_dai_ho_tro() {
        let json = solar_term_days(2026).expect("năm trong dải hỗ trợ");
        assert_eq!(json.matches(r#""name":"#).count(), 24);
        assert!(json.contains("Lập xuân"));

        assert_eq!(supported_years(), r#"{"minYear":1900,"maxYear":2100}"#);
    }

    #[test]
    fn thoat_ky_tu_dac_biet_trong_json() {
        assert_eq!(json_string("a\"b"), r#""a\"b""#);
        assert_eq!(json_string("a\\b"), r#""a\\b""#);
        assert_eq!(json_string("dòng\nmới"), r#""dòng\nmới""#);
        assert_eq!(json_string("Tết"), r#""Tết""#);
    }
}
