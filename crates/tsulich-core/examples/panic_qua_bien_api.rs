//! Kiểm lớp chặn panic ở biên API bằng một lần panic thật.
//!
//! `TESTING_QUALITY.md` mục 5 (phiếu KN-0021) bắt buộc CI chạy một example gây
//! panic qua biên FFI, vì `cargo test` **không** phát hiện được bẫy này:
//! Cargo bỏ qua thiết lập `panic` khi dựng test, nên `cargo test --release` vẫn
//! xanh kể cả khi bản phát hành đặt `panic = "abort"` và lớp chặn không chạy.
//!
//! ```bash
//! cargo run --release -p tsulich-core --example panic_qua_bien_api
//! ```
//!
//! Thoát 0 nghĩa là lớp chặn còn hoạt động. Nếu bản dựng đặt `panic = "abort"`
//! thì tiến trình này sẽ **chết** thay vì thoát 1 - đó cũng là tín hiệu đỏ.

use std::panic;
use std::process::ExitCode;

use tsulich_core::api;

fn main() -> ExitCode {
    // Lần panic dưới đây là cố ý, nên tắt bản in vết để output chỉ còn kết luận.
    let hook_cu = panic::take_hook();
    panic::set_hook(Box::new(|_| {}));
    let giu_duoc_panic = api::panic_guard_self_check();
    panic::set_hook(hook_cu);

    if !giu_duoc_panic {
        eprintln!("ĐỎ: panic trong lõi không bị biên API giữ lại");
        return ExitCode::from(1);
    }

    // Sau một lần panic bị chặn, biên API phải còn dùng được bình thường.
    match api::day_info_vietnam(2026, 2, 17) {
        Ok(ngay) => {
            if ngay.lunar_day != 1 || ngay.lunar_month != 1 {
                eprintln!(
                    "ĐỎ: 17/02/2026 phải là mùng 1 Tết, biên API trả {}/{}",
                    ngay.lunar_day, ngay.lunar_month
                );
                return ExitCode::from(1);
            }
            println!("XANH: panic bị chặn, biên API vẫn trả đúng mùng 1 Tết Bính Ngọ");
            ExitCode::SUCCESS
        }
        Err(loi) => {
            eprintln!("ĐỎ: biên API hỏng sau khi chặn panic: {loi}");
            ExitCode::from(1)
        }
    }
}
