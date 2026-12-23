//! Cầu nối `flutter_rust_bridge` cho app Flutter trên Android.
//!
//! Lớp này không chứa phép tính lịch nào: nó gọi [`tsulich_core::api`] và trả
//! JSON do [`tsulich_core::api::json`] dựng, đúng cùng hợp đồng mà cầu nối
//! WebAssembly của website dùng.
//!
//! # Bẫy nền tảng đã biết (`LANGUAGE_SELECTION.md` mục 5.4)
//!
//! - **Tên trong API FFI `MUST NOT` trùng từ khoá Dart.** Cổng chặn:
//!   `tests/ten_an_toan_voi_dart.rs`.
//! - **Rust không gọi mạng**: cổng phiên bản tải bằng `HttpsURLConnection` ở
//!   Kotlin, `tsulich-integrity` chỉ kiểm chữ ký trên byte đã tải.
//!   Nên bẫy verifier TLS của `reqwest`/rustls trên Android (điểm 1) không áp
//!   cho dự án này. Khai đường mạng: `network-egress.json`.
//! - **Test Rust chạy trên Linux không phát hiện bẫy nền tảng Android**: Phase
//!   P8 bắt buộc chạy thật trên thiết bị.

// `unsafe_code` đặt mức `deny` ở `Cargo.toml` thay vì `forbid` ở đây: chỉ mô-đun
// `frb_generated` bên dưới được miễn, xem chú thích ở đó.

// TESTING_QUALITY.md mục 5 (phiếu KN-0021): biên FFI chặn panic bằng
// `catch_unwind` ở `tsulich_core::api`, lớp chặn đó không chạy nếu bản dựng đặt
// `panic = "abort"`. Cargo bỏ qua thiết lập `panic` khi dựng test, nên đây là
// chỗ duy nhất bắt được lỗi cấu hình lúc biên dịch.
#[cfg(panic = "abort")]
compile_error!(
    "TsuLich FFI: bản dựng đang đặt panic = \"abort\". Biên FFI cần panic = \"unwind\" (xem profile.release ở Cargo.toml gốc)."
);

pub mod api;

// Mã do `flutter_rust_bridge_codegen` sinh ra. KHÔNG sửa tay: lần sinh kế tiếp
// ghi đè toàn bộ.
//
// Đây là **ngoại lệ `unsafe` duy nhất** của cả dự án, đúng theo
// `LANGUAGE_SELECTION.md` mục 5.2 điểm 3 ("`unsafe` chỉ ở mô-đun FFI riêng"):
// đi qua biên C ABI thì không có cách nào khác. Mã trong `src/api/` vẫn bị chặn
// `unsafe`, và cổng `tests/khong_unsafe_trong_ma_nguoi_viet.rs` chứng minh ranh
// giới đó không bị nới ra.
//
// Quy ước đòi mỗi khối `unsafe` có chú thích `// SAFETY:`. Mã sinh ra không có,
// và sửa tay thì mất ở lần sinh kế tiếp. Phần an toàn ở đây được bảo đảm bằng
// hai thứ khác: (1) biên API của lõi bọc `catch_unwind` nên panic không vượt
// biên FFI, (2) `flutter_rust_bridge` sinh cả hai phía từ cùng một mô tả nên
// chữ ký Rust và Dart không thể lệch nhau.
#[allow(
    unsafe_code,
    reason = "mã sinh ra bởi flutter_rust_bridge_codegen, không sửa tay được"
)]
mod frb_generated;
