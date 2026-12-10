//! Sinh dữ liệu lịch cho bước dựng tĩnh của website.
//!
//! Website dựng sẵn tháng hiện tại thành HTML để khung hình đầu không cần một
//! dòng JavaScript nào (ngân sách LCP ≤ 2,5 giây). Dữ liệu đó sinh bằng **đúng
//! hàm** mà trình duyệt gọi sau này (`tsulich_wasm::month_info`), nên HTML dựng
//! sẵn và phần chạy trong trình duyệt không thể lệch nhau.
//!
//! ```bash
//! cargo run -p tsulich-wasm --example sinh_du_lieu_web -- thang 2026 12
//! cargo run -p tsulich-wasm --example sinh_du_lieu_web -- nam 2026
//! ```

use std::process::ExitCode;

const CACH_DUNG: &str = "\
Cách dùng: sinh_du_lieu_web <thang|nam> <năm> [tháng]

  thang <năm> <tháng>   in JSON mọi ngày của một tháng dương lịch
  nam <năm>             in JSON tóm tắt năm âm + 24 tiết khí của năm dương đó
";

fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let phan: Vec<&str> = args.iter().map(String::as_str).collect();

    match phan.as_slice() {
        ["thang", nam, thang] => match (nam.parse::<i32>(), thang.parse::<u32>()) {
            (Ok(nam), Ok(thang)) => in_ket_qua(tsulich_wasm::month_info(nam, thang)),
            _ => loi_dung_sai("năm và tháng phải là số"),
        },
        ["nam", nam] => match nam.parse::<i32>() {
            Ok(nam) => in_ket_qua(gop_nam(nam)),
            Err(_) => loi_dung_sai("năm phải là số"),
        },
        _ => loi_dung_sai("thiếu hoặc sai đối số"),
    }
}

/// Gộp tóm tắt năm âm và danh sách tiết khí thành một JSON.
fn gop_nam(nam: i32) -> Result<String, String> {
    let nam_am = tsulich_wasm::lunar_year_info(nam)?;
    let tiet_khi = tsulich_wasm::solar_term_days(nam)?;
    let dai = tsulich_wasm::supported_years();

    Ok(format!(
        r#"{{"solarYear":{nam},"lunarYear":{nam_am},"solarTerms":{tiet_khi},"supported":{dai}}}"#
    ))
}

/// In JSON ra stdout, hoặc in lỗi ra stderr và thoát khác 0.
fn in_ket_qua(ket_qua: Result<String, String>) -> ExitCode {
    match ket_qua {
        Ok(json) => {
            println!("{json}");
            ExitCode::SUCCESS
        }
        Err(loi) => {
            eprintln!("Lỗi: {loi}");
            ExitCode::from(1)
        }
    }
}

/// In cách dùng ra stderr và thoát 2 (`TESTING_QUALITY.md` mục 7).
fn loi_dung_sai(ly_do: &str) -> ExitCode {
    eprintln!("{ly_do}.\n\n{CACH_DUNG}");
    ExitCode::from(2)
}
