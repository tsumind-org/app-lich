//! Sinh bảng dữ liệu đối chiếu `tests/doi-chieu/tet-va-thang-nhuan-1900-2100.tsv`.
//!
//! Bảng được sinh bằng **thuật toán thứ hai** ở `tests/support/oracle.rs` (họ
//! công thức Meeus 1988, đúng dạng bộ "Lịch Việt Nam thế kỷ XX-XXI" dùng), chứ
//! không phải bằng lõi. Nhờ vậy test `doi_chieu_bang_du_lieu.rs` so lõi với một
//! nguồn khác chính nó.
//!
//! ```bash
//! cargo run -p tsulich-core --example sinh_bang_doi_chieu > \
//!   crates/tsulich-core/tests/doi-chieu/tet-va-thang-nhuan-1900-2100.tsv
//! cargo run -p tsulich-core --example sinh_bang_doi_chieu -- --doi-chieu
//! ```
//!
//! Công cụ chỉ in ra màn hình, không bao giờ tự ghi vào tệp trong repo.

#[path = "../tests/support/oracle.rs"]
mod oracle;

use std::process::ExitCode;

use tsulich_core::{MAX_LUNAR_YEAR, MIN_LUNAR_YEAR, TimeZoneRule, lunar_year};

const CACH_DUNG: &str = "\
Cách dùng: sinh_bang_doi_chieu [--doi-chieu]

  (không cờ)    in bảng TSV sinh từ thuật toán đối chiếu, dùng để cập nhật
                tests/doi-chieu/tet-va-thang-nhuan-1900-2100.tsv
  --doi-chieu   chỉ in những năm mà lõi và thuật toán đối chiếu khác nhau
";

fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().skip(1).collect();

    match args.first().map(String::as_str) {
        None => {
            in_bang();
            ExitCode::SUCCESS
        }
        Some("--doi-chieu") => {
            let lech = in_phan_lech();
            if lech == 0 {
                println!(
                    "# lõi và thuật toán đối chiếu khớp toàn bộ {MIN_LUNAR_YEAR}-{MAX_LUNAR_YEAR}"
                );
                ExitCode::SUCCESS
            } else {
                println!("# {lech} năm lệch nhau");
                ExitCode::from(1)
            }
        }
        Some(la) => {
            eprintln!("Không biết cờ {la}.\n\n{CACH_DUNG}");
            ExitCode::from(2)
        }
    }
}

/// In bảng TSV sinh từ thuật toán đối chiếu.
fn in_bang() {
    println!("# Bảng đối chiếu lịch âm Việt Nam {MIN_LUNAR_YEAR}-{MAX_LUNAR_YEAR}");
    println!("# Sinh bằng crates/tsulich-core/examples/sinh_bang_doi_chieu.rs");
    println!("# Nguồn: thuật toán ở tests/support/oracle.rs (họ công thức Meeus 1988)");
    println!("# Múi giờ: UTC+8 trước 01/01/1968, UTC+7 từ 01/01/1968");
    println!("# thang_nhuan = 0 nghĩa là năm thường");
    println!("nam_am\ttet_ngay\ttet_thang\tthang_nhuan");

    for nam in MIN_LUNAR_YEAR..=MAX_LUNAR_YEAR {
        let (ngay, thang, _) = oracle::lunar_new_year(nam);
        let nhuan = oracle::leap_month(nam).unwrap_or(0);
        println!("{nam}\t{ngay}\t{thang}\t{nhuan}");
    }
}

/// In những năm lõi và thuật toán đối chiếu không khớp. Trả về số năm lệch.
fn in_phan_lech() -> u32 {
    let mut lech = 0;

    for nam in MIN_LUNAR_YEAR..=MAX_LUNAR_YEAR {
        let (o_ngay, o_thang, _) = oracle::lunar_new_year(nam);
        let o_nhuan = oracle::leap_month(nam).unwrap_or(0);

        let Ok(nam_loi) = lunar_year(nam, TimeZoneRule::Vietnam) else {
            println!("{nam}\tlõi trả lỗi");
            lech += 1;
            continue;
        };
        let tet = tsulich_core::SolarDate::from_jdn(nam_loi.new_year_jdn());
        let l_nhuan = nam_loi.leap_month().unwrap_or(0);

        if tet.day != o_ngay || tet.month != o_thang || l_nhuan != o_nhuan {
            println!(
                "{nam}\tlõi {:02}/{:02} nhuận {l_nhuan}\tđối chiếu {o_ngay:02}/{o_thang:02} nhuận {o_nhuan}",
                tet.day, tet.month
            );
            lech += 1;
        }
    }

    lech
}
