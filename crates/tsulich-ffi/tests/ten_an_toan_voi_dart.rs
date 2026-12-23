//! Chặn tên trong biên FFI trùng từ khoá Dart.
//!
//! `flutter_rust_bridge` đổi `snake_case` của Rust sang `lowerCamelCase` của
//! Dart, và tên trùng từ khoá Dart thì nó thêm hậu tố `_` (`on` thành `on_`),
//! làm API Dart khó đọc và lệch tài liệu (`LANGUAGE_SELECTION.md` mục 5.4
//! điểm 3).
//!
//! Test này quét **hai** nơi, vì mỗi nơi bắt một loại lỗi khác nhau:
//!
//! 1. Mã nguồn Rust của biên (`src/api/*.rs`): bắt sớm, ngay khi vừa
//!    thêm một hàm, trước cả khi sinh lại cầu nối.
//! 2. Mã Dart đã sinh ra (`apps/mobile/lib/src/rust/api/*.dart`): bằng
//!    chứng trực tiếp, vì nếu `flutter_rust_bridge` đã phải đổi tên thì hậu tố
//!    `_` nằm ngay trong tệp đó.

/// Mã nguồn Rust của biên FFI.
const RUST_SOURCE: &str = concat!(
    include_str!("../src/api/calendar.rs"),
    include_str!("../src/api/update.rs")
);

/// Mã Dart do `flutter_rust_bridge_codegen` sinh ra.
const DART_SOURCE: &str = concat!(
    include_str!("../../../apps/mobile/lib/src/rust/api/calendar.dart"),
    include_str!("../../../apps/mobile/lib/src/rust/api/update.dart")
);

/// Từ khoá và định danh có sẵn của Dart 3.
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
    let mut out = String::with_capacity(name.len());
    let mut upper_next = false;

    for character in name.chars() {
        if character == '_' {
            upper_next = !out.is_empty();
        } else if upper_next {
            out.extend(character.to_uppercase());
            upper_next = false;
        } else {
            out.push(character);
        }
    }

    out
}

/// Tên hàm và tên tham số của mọi hàm công khai trong mã nguồn Rust của biên.
///
/// Quét theo **chữ ký hàm**, không theo dòng: `cargo fmt` gộp tham số lên một
/// dòng khi chữ ký đủ ngắn, nên bộ quét theo dòng sẽ bỏ sót đúng những hàm
/// ngắn nhất.
fn rust_names() -> Vec<(String, String)> {
    let mut names = Vec::new();

    for khoi in RUST_SOURCE.split("pub fn ").skip(1) {
        let Some((chu_ky, _)) = khoi.split_once(')') else {
            continue;
        };
        let Some((ten, cac_tham_so)) = chu_ky.split_once('(') else {
            continue;
        };

        let ten = ten.trim();
        if ten.is_empty() {
            continue;
        }
        names.push((ten.to_owned(), "hàm".to_owned()));

        for tham_so in cac_tham_so.split(',') {
            let Some((ten_tham_so, _)) = tham_so.split_once(':') else {
                continue;
            };
            let ten_tham_so = ten_tham_so.trim();
            if ten_tham_so.is_empty() || ten_tham_so.contains("self") {
                continue;
            }
            names.push((ten_tham_so.to_owned(), "tham số".to_owned()));
        }
    }

    names
}

#[test]
fn quet_duoc_du_ten_trong_ma_nguon_rust() {
    let names = rust_names();
    let list: Vec<&str> = names.iter().map(|(n, _)| n.as_str()).collect();

    assert!(
        list.len() > 10,
        "chỉ quét được {} tên, bộ quét có vẻ đã hỏng: {list:?}",
        list.len()
    );

    for expected in [
        "day_info_json",
        "month_info_json",
        "lunar_to_solar_json",
        "lunar_year_info_json",
        "solar_term_days_json",
        "supported_years_json",
        "panic_guard_works",
        "update_decision_json",
        "update_package_json",
        "arch_name",
        "solar_year",
        "lunar_leap",
    ] {
        assert!(
            list.contains(&expected),
            "bộ quét không thấy tên {expected}"
        );
    }
}

#[test]
fn khong_ten_nao_trong_ma_rust_trung_tu_khoa_dart() {
    let mut problems = Vec::new();

    for (name, kind) in rust_names() {
        let dart = lower_camel_case(&name);

        for &keyword in DART_KEYWORDS {
            if name == keyword {
                problems.push(format!("{kind} `{name}` trùng từ khoá Dart `{keyword}`"));
            } else if dart == keyword {
                problems.push(format!(
                    "{kind} `{name}` đổi sang Dart thành `{dart}`, trùng từ khoá `{keyword}`"
                ));
            }
        }
    }

    assert!(
        problems.is_empty(),
        "có {} tên phải đổi:\n{}",
        problems.len(),
        problems.join("\n")
    );
}

#[test]
fn ma_dart_sinh_ra_khong_co_ten_bi_them_hau_to_gach_duoi() {
    // `flutter_rust_bridge` thêm hậu tố `_` cho tên trùng từ khoá Dart. Nếu tệp
    // sinh ra có `on_`, `in_`, `is_`... thì một tên ở phía Rust đã phải đổi.
    let mut problems = Vec::new();

    for &keyword in DART_KEYWORDS {
        let renamed = format!("{keyword}_");
        for pattern in [
            format!("required int {renamed}"),
            format!("required String {renamed}"),
            format!("required bool {renamed}"),
            format!("{renamed}:"),
        ] {
            if DART_SOURCE.contains(&pattern) {
                problems.push(format!(
                    "mã Dart sinh ra có `{pattern}`: một tên phía Rust trùng từ khoá `{keyword}`"
                ));
            }
        }
    }

    assert!(
        problems.is_empty(),
        "có {} chỗ bị đổi tên:\n{}",
        problems.len(),
        problems.join("\n")
    );
}

#[test]
fn ma_dart_sinh_ra_con_du_sau_ham_cua_bien() {
    // Chặn trường hợp tệp sinh ra bị cũ: sửa biên Rust mà quên chạy
    // `./scripts/build-ffi-bridge.sh`.
    for expected in [
        "String dayInfoJson(",
        "String monthInfoJson(",
        "String lunarToSolarJson(",
        "String lunarYearInfoJson(",
        "String solarTermDaysJson(",
        "String supportedYearsJson(",
        "bool panicGuardWorks(",
        "String updateDecisionJson(",
        "String updateUrlsJson(",
        "String updatePackageJson(",
        "bool updateVersionValid(",
    ] {
        assert!(
            DART_SOURCE.contains(expected),
            "mã Dart sinh ra thiếu `{expected}` - chạy ./scripts/build-ffi-bridge.sh"
        );
    }
}

#[test]
fn bo_doi_ten_sang_dang_dart_dung_cach() {
    assert_eq!(lower_camel_case("solar_year"), "solarYear");
    assert_eq!(lower_camel_case("is"), "is");
    assert_eq!(lower_camel_case("day_info_json"), "dayInfoJson");
    assert_eq!(lower_camel_case("panic_guard_works"), "panicGuardWorks");
}
