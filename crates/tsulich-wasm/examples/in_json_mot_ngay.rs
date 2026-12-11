//! In JSON của một ngày, để lấy mẫu dữ liệu thật cho test của app Flutter.
//!
//! Test widget của app không nạp được thư viện Rust (môi trường test Flutter
//! trên máy chủ không có), nên nó dùng một mẫu JSON chép từ đây. Chạy lệnh này
//! khi cần cập nhật mẫu đó.
//!
//! ```bash
//! cargo run -p tsulich-wasm --example in_json_mot_ngay -- 2026 12 11
//! ```

use std::process::ExitCode;

fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let phan: Vec<&str> = args.iter().map(String::as_str).collect();

    let [nam, thang, ngay] = phan.as_slice() else {
        eprintln!("Cách dùng: in_json_mot_ngay <năm> <tháng> <ngày>");
        return ExitCode::from(2);
    };

    let (Ok(nam), Ok(thang), Ok(ngay)) = (nam.parse(), thang.parse(), ngay.parse()) else {
        eprintln!("Năm, tháng, ngày phải là số.");
        return ExitCode::from(2);
    };

    match tsulich_wasm::day_info(nam, thang, ngay) {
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
