//! Khoá công khai ghim lúc dựng.
//!
//! `MUST NOT` tải khoá lúc chạy, và không tham số hay tệp cấu hình nào thêm
//! được khoá: mỗi đường như vậy là một lối vòng qua cổng. Xoay khoá = phát hành
//! bản ghim cả hai khoá TRƯỚC khi nơi ký chuyển sang khoá mới.

/// Một khoá Ed25519 đã ghim.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct PinnedKey {
    /// Tên khoá, khớp `kid` trong header chữ ký.
    pub kid: &'static str,
    /// 32 byte khoá công khai thô (trường `x` của JWK).
    pub x: [u8; 32],
}

/// Khoá ký bản kê phiên bản chung của hệ, do website chính giữ.
///
/// Nguồn: `versions-jwks.json` công bố, chép ở `data/versions/jwks.json`.
pub const MANIFEST: &[PinnedKey] = &[PinnedKey {
    kid: "tsu-versions-2026b",
    x: [
        0xe9, 0x62, 0xfe, 0xc2, 0x87, 0x26, 0x84, 0x92, 0xbf, 0x50, 0xb2, 0x30, 0xcb, 0xd5, 0x14,
        0x71, 0xe7, 0x40, 0x29, 0x3e, 0x63, 0x25, 0x9d, 0xed, 0x10, 0x89, 0x62, 0xca, 0xd5, 0x64,
        0xe2, 0xad,
    ],
}];

/// Khoá ký mô tả gói cập nhật, riêng của TsuLich.
///
/// Khoá riêng chỉ ở GitHub Environment `release`; bản chép khoá công khai ở
/// `data/updater/jwks.json`, do `scripts/tao-khoa-updater.sh` ghi.
pub const UPDATER: &[PinnedKey] = &[PinnedKey {
    kid: "tsulich-updater-2026",
    x: [
        0xa9, 0xfd, 0x14, 0x42, 0x0d, 0xf5, 0xff, 0x66, 0x59, 0x5e, 0x93, 0xbf, 0xeb, 0x71, 0x84,
        0x89, 0x60, 0x6e, 0x8b, 0x0e, 0x2c, 0x8e, 0xf6, 0xdf, 0xf3, 0xc5, 0x85, 0xa8, 0x22, 0xa2,
        0xa5, 0xcc,
    ],
}];

#[cfg(test)]
mod tests {
    use super::{MANIFEST, PinnedKey, UPDATER};
    use base64::Engine;
    use base64::engine::general_purpose::URL_SAFE_NO_PAD;

    fn khop(jwks: &str, ghim: &[PinnedKey]) {
        let jwks: serde_json::Value = serde_json::from_str(jwks).expect("JWKS đúng khuôn");
        let keys = jwks["keys"].as_array().expect("có mảng keys");
        assert_eq!(keys.len(), ghim.len(), "số khoá công bố và khoá ghim lệch");
        for (jwk, pinned) in keys.iter().zip(ghim) {
            assert_eq!(jwk["crv"], "Ed25519");
            assert_eq!(jwk["kid"], pinned.kid);
            assert_eq!(jwk["x"], URL_SAFE_NO_PAD.encode(pinned.x));
        }
    }

    #[test]
    fn khoa_ban_ke_khop_tep_cong_bo() {
        khop(include_str!("../../../data/versions/jwks.json"), MANIFEST);
    }

    /// Lệch ở đây nghĩa là Release ký xong mà không bản app nào cập nhật được.
    #[test]
    fn khoa_updater_khop_tep_cua_workflow_phat_hanh() {
        khop(include_str!("../../../data/updater/jwks.json"), UPDATER);
    }
}
