//! Cổng phiên bản cho app Flutter (`docs/ARCHITECTURE.md` mục 12).
//!
//! Lớp mỏng quanh [`tsulich_integrity`]: khoá ghim đặt sẵn ở đây, KHÔNG có tham
//! số nào cho phép phía Dart đưa khoá khác vào. Phần tải và phần cài ở Kotlin.
//!
//! Trả JSON như `calendar.rs`, cùng lý do.

use tsulich_integrity::gate::{self, Signed};
use tsulich_integrity::package::{self, Arch, PackageError};
use tsulich_integrity::{Channel, keys, version::Version};

/// Quyết định cho bản đang chạy, dạng JSON
/// `{"required": string|null, "behind": int, "store_fresh": bool}`.
///
/// `fresh_*` là bản kê vừa tải, `cached_*` là bản đệm; thiếu cái nào thì truyền
/// `None`. `channel_name` là `github` hoặc `play`. Không bao giờ lỗi: không biết
/// thì không khoá, kể cả tên kênh lạ.
#[flutter_rust_bridge::frb(sync)]
#[must_use]
pub fn update_decision_json(
    fresh_body: Option<Vec<u8>>,
    fresh_signature: Option<Vec<u8>>,
    cached_body: Option<Vec<u8>>,
    cached_signature: Option<Vec<u8>>,
    now_seconds: i64,
    current_version: &str,
    channel_name: &str,
) -> String {
    let outcome = Channel::parse(channel_name).map_or_else(gate::Outcome::default, |channel| {
        gate::evaluate(
            signed(fresh_body.as_deref(), fresh_signature.as_deref()),
            signed(cached_body.as_deref(), cached_signature.as_deref()),
            now_seconds,
            current_version,
            channel,
            keys::MANIFEST,
        )
    });
    serde_json::json!({
        "required": outcome.decision.required,
        "behind": outcome.decision.behind,
        "store_fresh": outcome.store_fresh,
    })
    .to_string()
}

/// Ba địa chỉ của bản `target_version`, dạng JSON
/// `{"descriptor": string, "signature": string, "asset": string}`.
///
/// # Lỗi
///
/// Mã ổn định `not_newer` hoặc `mismatch`; câu hiện cho người dùng ở phía Dart.
#[flutter_rust_bridge::frb(sync)]
pub fn update_urls_json(
    target_version: &str,
    current_version: &str,
    arch_name: &str,
) -> Result<String, String> {
    let arch = Arch::parse(arch_name).ok_or_else(|| code(PackageError::Mismatch))?;
    let urls = package::urls(target_version, current_version, arch).map_err(code)?;
    Ok(serde_json::json!({
        "descriptor": urls.descriptor,
        "signature": urls.signature,
        "asset": urls.asset,
    })
    .to_string())
}

/// Kiểm mô tả gói bằng khoá updater ghim sẵn, trả JSON
/// `{"asset": string, "size": int, "sha256": string}`.
///
/// # Lỗi
///
/// Mã ổn định `not_newer`, `bad_signature` hoặc `mismatch`.
#[flutter_rust_bridge::frb(sync)]
pub fn update_package_json(
    descriptor_body: Vec<u8>,
    descriptor_signature: Vec<u8>,
    target_version: &str,
    current_version: &str,
    arch_name: &str,
) -> Result<String, String> {
    let arch = Arch::parse(arch_name).ok_or_else(|| code(PackageError::Mismatch))?;
    let found = package::verify(
        &descriptor_body,
        &descriptor_signature,
        target_version,
        current_version,
        arch,
        keys::UPDATER,
    )
    .map_err(code)?;
    Ok(serde_json::json!({
        "asset": found.asset,
        "size": found.size,
        "sha256": found.sha256,
    })
    .to_string())
}

/// Chuỗi phiên bản có đúng khuôn mà cổng hiểu không.
///
/// Bản dựng mang chuỗi sai khuôn thì cổng im lặng không bao giờ khoá; test Dart
/// gọi hàm này trên phiên bản của chính app để chặn trước phát hành.
#[flutter_rust_bridge::frb(sync)]
#[must_use]
pub fn update_version_valid(version_text: &str) -> bool {
    Version::parse(version_text).is_some()
}

fn signed<'a>(body: Option<&'a [u8]>, signature: Option<&'a [u8]>) -> Option<Signed<'a>> {
    Some(Signed {
        body: body?,
        signature: signature?,
    })
}

fn code(error: PackageError) -> String {
    match error {
        PackageError::NotNewer => "not_newer",
        PackageError::BadSignature => "bad_signature",
        PackageError::Mismatch => "mismatch",
    }
    .to_owned()
}
