//! Chặn tên trong biên API trùng từ khoá Dart.
//!
//! `flutter_rust_bridge` đổi tên trùng từ khoá Dart thành dạng có hậu tố `_`
//! (`on` thành `on_`, `in` thành `in_`), và đổi `snake_case` của Rust sang
//! `lowerCamelCase` của Dart. Nên phải kiểm **cả hai dạng** của mỗi tên
//! (`LANGUAGE_SELECTION.md` mục 5.4 điểm 3).
//!
//! Test đọc thẳng mã nguồn `src/api/mod.rs` thay vì nhận một danh sách tên chép tay:
//! thêm một hàm hay một trường mới là test tự thấy, không cần ai nhớ cập nhật.

/// Mã nguồn của biên API, nạp lúc biên dịch.
const API_SOURCE: &str = include_str!("../src/api/mod.rs");

/// Từ khoá và định danh có sẵn của Dart 3.
///
/// Gồm cả từ khoá theo ngữ cảnh (`await`, `yield`, `show`, `hide`, `sync`,
/// `of`...) vì chúng vẫn làm mã Dart khó đọc hoặc không biên dịch được ở một số
/// vị trí.
const DART_KEYWORDS: &[&str] = &[
    "abstract",
    "as",
    "assert",
    "async",
    "await",
    "base",
    "break",
    "case",
    "catch",
    "class",
    "const",
    "continue",
    "covariant",
    "default",
    "deferred",
    "do",
    "dynamic",
    "else",
    "enum",
    "export",
    "extends",
    "extension",
    "external",
    "factory",
    "false",
    "final",
    "finally",
    "for",
    "get",
    "hide",
    "if",
    "implements",
    "import",
    "in",
    "interface",
    "is",
    "late",
    "library",
    "mixin",
    "new",
    "null",
    "of",
    "on",
    "operator",
    "part",
    "required",
    "rethrow",
    "return",
    "sealed",
    "set",
    "show",
    "static",
    "super",
    "switch",
    "sync",
    "this",
    "throw",
    "true",
    "try",
    "typedef",
    "var",
    "void",
    "when",
    "while",
    "with",
    "yield",
];

/// Đổi `snake_case` sang `lowerCamelCase` đúng cách `flutter_rust_bridge` làm.
fn lower_camel_case(name: &str) -> String {
    let mut ket_qua = String::with_capacity(name.len());
    let mut hoa_chu_tiep = false;

    for ky_tu in name.chars() {
        if ky_tu == '_' {
            hoa_chu_tiep = !ket_qua.is_empty();
        } else if hoa_chu_tiep {
            ket_qua.extend(ky_tu.to_uppercase());
            hoa_chu_tiep = false;
        } else {
            ket_qua.push(ky_tu);
        }
    }

    ket_qua
}

/// Cắt lấy định danh ở đầu chuỗi (chữ, số, dấu gạch dưới) và phần còn lại.
fn split_identifier(text: &str) -> Option<(String, String)> {
    let dinh_danh: String = text
        .chars()
        .take_while(|c| c.is_alphanumeric() || *c == '_')
        .collect();

    if dinh_danh.is_empty() {
        return None;
    }

    let phan_sau: String = text.chars().skip(dinh_danh.chars().count()).collect();
    Some((dinh_danh, phan_sau))
}

/// Mọi tên công khai trong biên API: tên hàm, tên kiểu, tên hằng, tên trường.
fn public_names() -> Vec<(String, String)> {
    let mut ten = Vec::new();

    for dong in API_SOURCE.lines() {
        let dong = dong.trim();

        for (dau, loai) in [
            ("pub fn ", "hàm"),
            ("pub struct ", "kiểu"),
            ("pub enum ", "kiểu"),
            ("pub const ", "hằng"),
        ] {
            if let Some(phan_con_lai) = dong.strip_prefix(dau)
                && let Some((dinh_danh, _)) = split_identifier(phan_con_lai)
            {
                ten.push((dinh_danh, loai.to_owned()));
            }
        }

        // Trường của struct có dạng `pub <ten>: <kieu>,`
        if let Some(phan_con_lai) = dong.strip_prefix("pub ")
            && let Some((dinh_danh, phan_sau)) = split_identifier(phan_con_lai)
            && phan_sau.starts_with(':')
        {
            ten.push((dinh_danh, "trường".to_owned()));
        }
    }

    ten
}

#[test]
fn quet_duoc_du_ten_cong_khai_cua_bien_api() {
    let ten = public_names();
    let danh_sach: Vec<&str> = ten.iter().map(|(t, _)| t.as_str()).collect();

    // Chặn trường hợp bộ quét hỏng mà test vẫn xanh.
    assert!(
        danh_sach.len() > 30,
        "chỉ quét được {} tên, bộ quét có vẻ đã hỏng: {danh_sach:?}",
        danh_sach.len()
    );

    for can_co in [
        "day_info_vietnam",
        "month_info_vietnam",
        "lunar_to_solar_vietnam",
        "lunar_year_info_vietnam",
        "solar_term_days_vietnam",
        "supported_years",
        "panic_guard_self_check",
        "CalendarDay",
        "solar_term_starts_today",
        "public_holiday",
    ] {
        assert!(
            danh_sach.contains(&can_co),
            "bộ quét không thấy tên {can_co}"
        );
    }
}

#[test]
fn khong_ten_nao_trong_bien_api_trung_tu_khoa_dart() {
    let mut vi_pham = Vec::new();

    for (ten, loai) in public_names() {
        let dang_dart = lower_camel_case(&ten);

        for &tu_khoa in DART_KEYWORDS {
            if ten == tu_khoa {
                vi_pham.push(format!("{loai} `{ten}` trùng từ khoá Dart `{tu_khoa}`"));
            } else if dang_dart == tu_khoa {
                vi_pham.push(format!(
                    "{loai} `{ten}` đổi sang Dart thành `{dang_dart}`, trùng từ khoá `{tu_khoa}`"
                ));
            }
        }
    }

    assert!(
        vi_pham.is_empty(),
        "có {} tên phải đổi:\n{}",
        vi_pham.len(),
        vi_pham.join("\n")
    );
}

#[test]
fn bo_doi_ten_sang_dang_dart_dung_cach() {
    assert_eq!(lower_camel_case("solar_year"), "solarYear");
    assert_eq!(lower_camel_case("is"), "is");
    assert_eq!(lower_camel_case("day_info_vietnam"), "dayInfoVietnam");
    assert_eq!(
        lower_camel_case("lunar_month_day_count"),
        "lunarMonthDayCount"
    );
    assert_eq!(lower_camel_case("_ten_rieng"), "tenRieng");
}

#[test]
fn danh_sach_tu_khoa_dart_xep_thu_tu_va_khong_trung() {
    for cap in DART_KEYWORDS.windows(2) {
        assert!(
            cap[0] < cap[1],
            "danh sách từ khoá không xếp thứ tự ở `{}` và `{}`",
            cap[0],
            cap[1]
        );
    }
    assert!(DART_KEYWORDS.contains(&"on"), "thiếu từ khoá `on`");
    assert!(DART_KEYWORDS.contains(&"in"), "thiếu từ khoá `in`");
}
