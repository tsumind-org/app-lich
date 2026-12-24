//! Cổng phiên bản của TsuLich (`APP_INTEGRITY.md` mục 2).
//!
//! Hai việc, cả hai **thuần**: không mạng, không đồng hồ, không tệp. Phần tải
//! và phần cài nằm ở Kotlin (`docs/ARCHITECTURE.md` mục 12); crate này chỉ nhận
//! byte và trả quyết định.
//!
//! 1. [`gate`]: bản kê phiên bản chung của hệ có chữ ký ⇒ bản đang chạy có bị
//!    khoá không, chậm bao nhiêu bản.
//! 2. [`package`]: mô tả gói cập nhật có chữ ký ⇒ tệp nào, bao nhiêu byte,
//!    SHA-256 nào mới được phép cài.
//!
//! # Hai chiều an toàn ngược nhau
//!
//! - Cổng phiên bản: mọi điều không chắc ⇒ **không khoá**. Khoá nhầm người dùng
//!   khi không có bản để cập nhật là lỗi nặng nhất của chuẩn (mục 2.1).
//! - Gói cập nhật: mọi điều không chắc ⇒ **không cài**.

pub mod gate;
pub mod keys;
pub mod package;
pub mod signature;
pub mod version;

/// Mã sản phẩm trong bản kê và trong mô tả gói. Khác tên repo (`app-lich`).
pub const PRODUCT: &str = "tsulich";

/// Kênh phân phối của bản đang chạy, chốt lúc dựng app.
///
/// Mỗi kênh có `latest` riêng trong bản kê: bản Play chờ duyệt lâu hơn, lấy số
/// của kênh kia là khoá người dùng khi chưa có bản để cập nhật.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Channel {
    /// APK tải từ website. Tên `github` là hợp đồng của bản kê (tệp nằm trên
    /// GitHub Releases), không phải chữ hiện cho người dùng.
    Github,
    /// Google Play.
    Play,
}

impl Channel {
    /// Tên trong bản kê.
    #[must_use]
    pub const fn name(self) -> &'static str {
        match self {
            Self::Github => "github",
            Self::Play => "play",
        }
    }

    /// Đọc tên do lớp app truyền vào; tên lạ là `None`.
    #[must_use]
    pub fn parse(text: &str) -> Option<Self> {
        [Self::Github, Self::Play]
            .into_iter()
            .find(|channel| channel.name() == text)
    }
}

/// Nền tảng của app trong bản kê (mục 2.1.1).
pub const PLATFORM: &str = "android";
