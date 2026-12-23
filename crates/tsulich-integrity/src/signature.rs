//! Kiểm chữ ký JWS tách payload, dùng chung cho bản kê và mô tả gói.
//!
//! Tệp `.sig` có dạng `<b64url(header)>..<b64url(chữ ký)>`, header
//! `{"alg":"EdDSA","kid":"..."}`. Chữ ký phủ `b64url(header) + "." +
//! b64url(đúng các byte đã tải)`: không phân tích hay chuẩn hoá nội dung trước
//! khi chữ ký đứng vững.

use base64::Engine;
use base64::engine::general_purpose::URL_SAFE_NO_PAD as B64;
use ed25519_dalek::{Signature, VerifyingKey};
use serde::Deserialize;

use crate::keys::PinnedKey;

/// Tệp `.sig` lớn nhất được nhận.
pub const MAX_SIGNATURE_BYTES: usize = 1024;

/// Vì sao chữ ký bị từ chối.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum SignatureError {
    /// Không phải JWS tách payload.
    Malformed,
    /// Thuật toán khác EdDSA, hoặc header đòi phần mở rộng ta không hiểu.
    UnsupportedHeader,
    /// `kid` không nằm trong danh sách khoá ghim.
    UnknownKey,
    /// Chữ ký sai.
    Invalid,
}

#[derive(Deserialize)]
struct Header {
    alg: String,
    kid: String,
    crit: Option<serde_json::Value>,
}

/// Kiểm `signature` trên đúng các byte `payload` bằng một trong các khoá ghim.
///
/// # Errors
///
/// [`SignatureError`] khi bất kỳ bước nào không đạt.
pub fn verify(payload: &[u8], signature: &[u8], keys: &[PinnedKey]) -> Result<(), SignatureError> {
    if signature.len() > MAX_SIGNATURE_BYTES {
        return Err(SignatureError::Malformed);
    }
    let text = std::str::from_utf8(signature).map_err(|_| SignatureError::Malformed)?;
    // Xuống dòng cuối tệp là độ lỏng duy nhất: công cụ ký ghi kèm nó.
    let text = text.trim_end_matches(['\r', '\n']);
    let mut parts = text.split('.');
    let (Some(header_part), Some(""), Some(signature_part), None) =
        (parts.next(), parts.next(), parts.next(), parts.next())
    else {
        return Err(SignatureError::Malformed);
    };

    let header = B64
        .decode(header_part)
        .map_err(|_| SignatureError::Malformed)?;
    let header: Header = serde_json::from_slice(&header).map_err(|_| SignatureError::Malformed)?;
    if header.alg != "EdDSA" || header.crit.is_some() {
        return Err(SignatureError::UnsupportedHeader);
    }
    let key = keys
        .iter()
        .find(|key| key.kid == header.kid)
        .and_then(|key| VerifyingKey::from_bytes(&key.x).ok())
        .ok_or(SignatureError::UnknownKey)?;

    let raw: [u8; 64] = B64
        .decode(signature_part)
        .ok()
        .and_then(|bytes| bytes.try_into().ok())
        .ok_or(SignatureError::Malformed)?;

    let signed = format!("{header_part}.{}", B64.encode(payload));
    // `verify_strict` loại cả chữ ký dễ uốn và khoá bậc nhỏ.
    key.verify_strict(signed.as_bytes(), &Signature::from_bytes(&raw))
        .map_err(|_| SignatureError::Invalid)
}
