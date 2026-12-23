//! Mô tả gói cập nhật có chữ ký (`APP_INTEGRITY.md` mục 2.7.1).

use serde::Deserialize;

use crate::keys::PinnedKey;
use crate::version::Version;
use crate::{PLATFORM, PRODUCT, signature};

/// Mô tả gói lớn nhất được nhận.
pub const MAX_DESCRIPTOR_BYTES: usize = 4 * 1024;

/// Gói lớn nhất được nhận. APK nhiều ABI hiện khoảng 60 MB.
pub const MAX_PACKAGE_BYTES: u64 = 200 * 1024 * 1024;

/// Thư mục tải của mọi bản phát hành.
///
/// Đây là lớp máy: `MUST NOT` hiện hay mở địa chỉ này cho người dùng
/// (`PRODUCT_POLICY.md` mục 3.10).
// GHLINK-MAY: máy tải gói cập nhật đã ký, không hiện cho người dùng
pub const RELEASE_BASE: &str = "https://github.com/tsumind-org/app-lich/releases/download";

/// Biến thể APK, theo kiến trúc của tiến trình đang chạy.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Arch {
    /// Chỉ `arm64-v8a`.
    Arm64,
    /// Nhiều ABI, cho máy 32-bit và giả lập.
    Universal,
}

impl Arch {
    /// Đọc từ tên trong mô tả gói.
    #[must_use]
    pub fn parse(name: &str) -> Option<Self> {
        match name {
            "arm64" => Some(Self::Arm64),
            "universal" => Some(Self::Universal),
            _ => None,
        }
    }

    /// Tên trong mô tả gói và trong tên tệp.
    #[must_use]
    pub fn name(self) -> &'static str {
        match self {
            Self::Arm64 => "arm64",
            Self::Universal => "universal",
        }
    }
}

/// Ba địa chỉ của một bản cập nhật.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Urls {
    /// Mô tả gói.
    pub descriptor: String,
    /// Chữ ký của mô tả gói.
    pub signature: String,
    /// Tệp APK.
    pub asset: String,
}

/// Gói đã được phép tải.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Package {
    /// Tên tệp APK.
    pub asset: String,
    /// Số byte chính xác.
    pub size: u64,
    /// SHA-256, hex chữ thường.
    pub sha256: String,
}

/// Vì sao không cập nhật.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum PackageError {
    /// Phiên bản đích sai khuôn hoặc không mới hơn bản đang chạy.
    NotNewer,
    /// Chữ ký sai, thiếu, hoặc khoá không được ghim.
    BadSignature,
    /// Chữ ký đúng nhưng mô tả không dành cho bản này.
    Mismatch,
}

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct Descriptor {
    v: u32,
    product: String,
    platform: String,
    arch: String,
    version: String,
    asset: String,
    size: u64,
    sha256: String,
}

fn asset_name(version: &str, arch: Arch) -> String {
    format!("{PRODUCT}_{version}_{PLATFORM}-{}.apk", arch.name())
}

fn ensure_newer(target: &str, current: &str) -> Result<(), PackageError> {
    match (Version::parse(target), Version::parse(current)) {
        (Some(target), Some(current)) if target > current => Ok(()),
        _ => Err(PackageError::NotNewer),
    }
}

/// Địa chỉ tải của `target`, dựng từ hằng số và phiên bản đã kiểm cú pháp.
///
/// Không địa chỉ nào lấy từ dữ liệu tải về.
///
/// # Errors
///
/// [`PackageError::NotNewer`] khi `target` sai khuôn hoặc không mới hơn.
pub fn urls(target: &str, current: &str, arch: Arch) -> Result<Urls, PackageError> {
    ensure_newer(target, current)?;
    let folder = format!("{RELEASE_BASE}/v{target}");
    let descriptor = format!(
        "{folder}/{PRODUCT}_{target}_update-{PLATFORM}-{}.json",
        arch.name()
    );
    Ok(Urls {
        signature: format!("{descriptor}.sig"),
        descriptor,
        asset: format!("{folder}/{}", asset_name(target, arch)),
    })
}

/// Kiểm mô tả gói: chữ ký trước, nội dung sau.
///
/// `version` trong mô tả phải bằng đúng `target` của bản kê. Thiếu điều kiện
/// này thì một mô tả hợp lệ của bản CŨ đặt dưới thư mục bản mới là đủ để hạ cấp.
///
/// # Errors
///
/// [`PackageError`] khi bất kỳ bước nào không đạt.
pub fn verify(
    body: &[u8],
    signature: &[u8],
    target: &str,
    current: &str,
    arch: Arch,
    keys: &[PinnedKey],
) -> Result<Package, PackageError> {
    ensure_newer(target, current)?;
    if body.len() > MAX_DESCRIPTOR_BYTES {
        return Err(PackageError::Mismatch);
    }
    signature::verify(body, signature, keys).map_err(|_| PackageError::BadSignature)?;
    let found: Descriptor = serde_json::from_slice(body).map_err(|_| PackageError::Mismatch)?;

    let hex = |b: u8| b.is_ascii_digit() || (b'a'..=b'f').contains(&b);
    let matches = found.v == 1
        && found.product == PRODUCT
        && found.platform == PLATFORM
        && found.arch == arch.name()
        && found.version == target
        && found.asset == asset_name(target, arch)
        && (1..=MAX_PACKAGE_BYTES).contains(&found.size)
        && found.sha256.len() == 64
        && found.sha256.bytes().all(hex);
    if !matches {
        return Err(PackageError::Mismatch);
    }
    Ok(Package {
        asset: found.asset,
        size: found.size,
        sha256: found.sha256,
    })
}
