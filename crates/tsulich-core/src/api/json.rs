//! Tuần tự hoá kết quả của biên API thành JSON.
//!
//! Hai cầu nối dùng chung mô-đun này: `tsulich-wasm` cho website và
//! `tsulich-ffi` cho app Flutter. Nhờ vậy hợp đồng dữ liệu chỉ có **một** bản
//! sự thật, và một thay đổi ở lõi không thể làm hai nền tảng lệch nhau
//! (`TESTING_QUALITY.md` mục 7: hàm dùng ở hai nơi trở lên phải gom lại).
//!
//! Tự viết thay vì dùng `serde`: lõi không phụ thuộc crate ngoài nào, và cấu
//! trúc dữ liệu ở đây phẳng, cố định, chỉ vài chục trường.

use super::{CalendarDay, LunarYearSummary, SolarDay, SolarTermDay, SupportedYears};

/// Đóng gói một chuỗi thành chuỗi JSON đã thoát ký tự.
///
/// Tên lễ và tên can chi là dữ liệu hằng trong lõi nên không chứa ký tự lạ,
/// nhưng vẫn thoát đầy đủ: một ngày nào đó bảng dữ liệu sẽ có dấu ngoặc kép.
#[must_use]
pub fn quote(value: &str) -> String {
    let mut out = String::with_capacity(value.len() + 2);
    out.push('"');

    for character in value.chars() {
        match character {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            control if control < ' ' => {
                out.push_str(&format!("\\u{:04x}", control as u32));
            }
            other => out.push(other),
        }
    }

    out.push('"');
    out
}

/// Đóng gói danh sách chuỗi thành mảng JSON.
#[must_use]
pub fn quote_all(values: &[String]) -> String {
    let body = values
        .iter()
        .map(|value| quote(value))
        .collect::<Vec<String>>()
        .join(",");
    format!("[{body}]")
}

/// Một ngày dương lịch, dạng JSON `{"year":…,"month":…,"day":…}`.
#[must_use]
pub fn solar_day(date: SolarDay) -> String {
    format!(
        r#"{{"year":{},"month":{},"day":{}}}"#,
        date.solar_year, date.solar_month, date.solar_day
    )
}

/// Dải năm hỗ trợ, dạng JSON.
#[must_use]
pub fn supported_years(range: SupportedYears) -> String {
    format!(
        r#"{{"minYear":{},"maxYear":{}}}"#,
        range.min_year, range.max_year
    )
}

/// Một ngày đầy đủ, dạng JSON.
#[must_use]
pub fn calendar_day(day: &CalendarDay) -> String {
    format!(
        concat!(
            r#"{{"solarYear":{},"solarMonth":{},"solarDay":{},"#,
            r#""lunarYear":{},"lunarMonth":{},"lunarDay":{},"lunarLeap":{},"#,
            r#""lunarMonthDayCount":{},"weekday":{},"yearStemBranch":{},"#,
            r#""monthStemBranch":{},"dayStemBranch":{},"solarTerm":{},"#,
            r#""solarTermStartsToday":{},"luckyHours":{},"holidays":{},"publicHoliday":{}}}"#
        ),
        day.solar_year,
        day.solar_month,
        day.solar_day,
        day.lunar_year,
        day.lunar_month,
        day.lunar_day,
        day.lunar_leap,
        day.lunar_month_day_count,
        quote(&day.weekday_name),
        quote(&day.year_stem_branch),
        quote(&day.month_stem_branch),
        quote(&day.day_stem_branch),
        quote(&day.solar_term_name),
        day.solar_term_starts_today,
        quote_all(&day.lucky_hour_names),
        quote_all(&day.holiday_names),
        day.public_holiday
    )
}

/// Nhiều ngày, dạng mảng JSON.
#[must_use]
pub fn calendar_days(days: &[CalendarDay]) -> String {
    let body = days
        .iter()
        .map(calendar_day)
        .collect::<Vec<String>>()
        .join(",");
    format!("[{body}]")
}

/// Tóm tắt một năm âm lịch, dạng JSON.
#[must_use]
pub fn lunar_year_summary(year: LunarYearSummary) -> String {
    format!(
        concat!(
            r#"{{"lunarYear":{},"leapMonth":{},"monthCount":{},"dayCount":{},"#,
            r#""newYear":{}}}"#
        ),
        year.lunar_year,
        year.leap_month,
        year.month_count,
        year.day_count,
        solar_day(year.new_year_day)
    )
}

/// Một tiết khí, dạng JSON.
#[must_use]
pub fn solar_term_day(term: &SolarTermDay) -> String {
    format!(
        r#"{{"name":{},"major":{},"day":{}}}"#,
        quote(&term.term_name),
        term.major_term,
        solar_day(term.start_day)
    )
}

/// Nhiều tiết khí, dạng mảng JSON.
#[must_use]
pub fn solar_term_days(terms: &[SolarTermDay]) -> String {
    let body = terms
        .iter()
        .map(solar_term_day)
        .collect::<Vec<String>>()
        .join(",");
    format!("[{body}]")
}

#[cfg(test)]
mod tests {
    use super::{calendar_day, calendar_days, quote, quote_all, solar_term_days, supported_years};
    use crate::api;

    #[test]
    fn thoat_ky_tu_dac_biet() {
        assert_eq!(quote("a\"b"), r#""a\"b""#);
        assert_eq!(quote("a\\b"), r#""a\\b""#);
        assert_eq!(quote("dòng\nmới"), r#""dòng\nmới""#);
        assert_eq!(quote("Tết"), r#""Tết""#);
        assert_eq!(quote_all(&[]), "[]");
        assert_eq!(
            quote_all(&["Tý".to_owned(), "Sửu".to_owned()]),
            r#"["Tý","Sửu"]"#
        );
    }

    #[test]
    fn json_cua_mot_ngay_co_du_moi_truong_cua_kieu() {
        let day = api::day_info_vietnam(2026, 2, 17).expect("ngày trong dải hỗ trợ");
        let json = calendar_day(&day);

        // Mỗi trường của CalendarDay phải xuất hiện: thêm trường vào kiểu mà
        // quên sửa hàm này là lỗi im lặng ở cả app và website.
        for khoa in [
            "solarYear",
            "solarMonth",
            "solarDay",
            "lunarYear",
            "lunarMonth",
            "lunarDay",
            "lunarLeap",
            "lunarMonthDayCount",
            "weekday",
            "yearStemBranch",
            "monthStemBranch",
            "dayStemBranch",
            "solarTerm",
            "solarTermStartsToday",
            "luckyHours",
            "holidays",
            "publicHoliday",
        ] {
            assert!(json.contains(&format!(r#""{khoa}":"#)), "thiếu khoá {khoa}");
        }

        assert!(json.starts_with('{') && json.ends_with('}'));
        assert!(json.contains(r#""yearStemBranch":"Bính Ngọ""#));
    }

    #[test]
    fn mang_json_dung_khuon() {
        let days = api::month_info_vietnam(2026, 2).expect("tháng trong dải hỗ trợ");
        let json = calendar_days(&days);

        assert!(json.starts_with('[') && json.ends_with(']'));
        assert_eq!(json.matches(r#""solarDay":"#).count(), 28);

        let terms = api::solar_term_days_vietnam(2026).expect("năm trong dải hỗ trợ");
        assert_eq!(solar_term_days(&terms).matches(r#""name":"#).count(), 24);

        assert_eq!(
            supported_years(api::supported_years()),
            r#"{"minYear":1900,"maxYear":2100}"#
        );
    }
}
