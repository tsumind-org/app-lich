//! Bản kê phiên bản có chữ ký ⇒ quyết định cho bản đang chạy
//! (`APP_INTEGRITY.md` mục 2.1, 2.1.1, 2.1.4, 2.2, 2.6).

use serde::Deserialize;
use serde_json::{Map, Value};

use crate::keys::PinnedKey;
use crate::version::Version;
use crate::{Channel, PLATFORM, PRODUCT, signature};

/// Bản kê lớn nhất được nhận.
pub const MAX_MANIFEST_BYTES: usize = 256 * 1024;

/// `expires_at - issued_at` không được vượt bảy ngày (mục 2.1).
const MAX_WINDOW_SECS: i64 = 7 * 24 * 60 * 60;

/// `recent` có tối đa mười mục (mục 2.6).
const MAX_RECENT: usize = 10;

/// Một bản kê cùng tệp chữ ký, đúng các byte đã tải, chưa kiểm.
#[derive(Debug, Clone, Copy)]
pub struct Signed<'a> {
    /// Nội dung `versions.json`.
    pub body: &'a [u8],
    /// Nội dung `versions.json.sig`.
    pub signature: &'a [u8],
}

/// Quyết định cho bản đang chạy.
#[derive(Debug, Clone, PartialEq, Eq, Default)]
pub struct Decision {
    /// Phiên bản phải cập nhật lên. `None` nghĩa là không khoá.
    pub required: Option<String>,
    /// Số bản phát hành mới hơn bản đang chạy: 0 không huy hiệu, 1 vàng, từ 2 đỏ.
    pub behind: u32,
}

/// Kết quả một lượt kiểm.
#[derive(Debug, Clone, PartialEq, Eq, Default)]
pub struct Outcome {
    /// Quyết định cho bản đang chạy.
    pub decision: Decision,
    /// Bản vừa tải đã kiểm đạt và không cũ hơn bản đệm ⇒ lớp gọi ghi đè bản đệm.
    pub store_fresh: bool,
}

#[derive(Deserialize)]
struct Envelope {
    v: u32,
    issued_at: i64,
    expires_at: i64,
    #[serde(default)]
    products: Map<String, Value>,
}

/// Kiểm một lượt: ưu tiên bản vừa tải, không đạt thì dùng bản đệm còn hạn.
///
/// `now` là giây Unix. Bản vừa tải có `issued_at` cũ hơn bản đệm là phát lại
/// bản kê cũ ⇒ bỏ. Bản đệm đã hết hạn vẫn làm mốc chống phát lại, chỉ không còn
/// được dùng để khoá.
#[must_use]
pub fn evaluate(
    fresh: Option<Signed<'_>>,
    cached: Option<Signed<'_>>,
    now: i64,
    current: &str,
    channel: Channel,
    keys: &[PinnedKey],
) -> Outcome {
    let cached = cached.and_then(|signed| open(signed, keys));
    let floor = cached.as_ref().map(|envelope| envelope.issued_at);

    let fresh = fresh
        .and_then(|signed| open(signed, keys))
        .filter(|envelope| now < envelope.expires_at)
        .filter(|envelope| floor.is_none_or(|issued_at| envelope.issued_at >= issued_at));

    if let Some(envelope) = fresh {
        return Outcome {
            decision: decide(&envelope.products, current, channel),
            store_fresh: true,
        };
    }
    Outcome {
        decision: cached
            .filter(|envelope| now < envelope.expires_at)
            .map(|envelope| decide(&envelope.products, current, channel))
            .unwrap_or_default(),
        store_fresh: false,
    }
}

/// Chữ ký, định dạng và cửa sổ hiệu lực. KHÔNG xét hạn so với hiện tại.
fn open(signed: Signed<'_>, keys: &[PinnedKey]) -> Option<Envelope> {
    if signed.body.len() > MAX_MANIFEST_BYTES {
        return None;
    }
    signature::verify(signed.body, signed.signature, keys).ok()?;
    let envelope: Envelope = serde_json::from_slice(signed.body).ok()?;
    let window = envelope.expires_at.checked_sub(envelope.issued_at)?;
    let valid = envelope.v == 1 && window > 0 && window <= MAX_WINDOW_SECS;
    valid.then_some(envelope)
}

/// Quyết định từ phần `products` đã kiểm.
///
/// Đọc lỏng từng trường: mục lạ của sản phẩm khác hay trường mới của bản kê
/// không được làm hỏng cổng.
fn decide(products: &Map<String, Value>, current: &str, channel: Channel) -> Decision {
    decide_for(products, current, channel).unwrap_or_default()
}

fn decide_for(products: &Map<String, Value>, current: &str, channel: Channel) -> Option<Decision> {
    let running = Version::parse(current)?;
    let channel = products
        .get(PRODUCT)?
        .get("channels")?
        .get(channel.name())?;
    let platform = channel
        .get("platforms")
        .and_then(|platforms| platforms.get(PLATFORM))
        .filter(|platform| platform.is_object());

    // Có mục nền tảng thì `latest` cấp kênh KHÔNG được dùng thay: nó có thể
    // thuộc nền tảng khác (mục 2.1.1).
    let latest = platform.unwrap_or(channel).get("latest");
    // Bản chính thức không bao giờ bị đẩy sang bản thử nghiệm (mục 2.1.4).
    let latest_pre = channel.get("latest_pre").filter(|_| running.is_pre());

    let (text, _) = [latest, latest_pre]
        .into_iter()
        .flatten()
        .filter_map(Value::as_str)
        .filter_map(|text| Version::parse(text).map(|version| (text, version)))
        .filter(|(_, version)| *version > running)
        .max_by_key(|(_, version)| *version)?;

    let recent = platform
        .and_then(|platform| platform.get("recent"))
        .or_else(|| channel.get("recent"))
        .and_then(Value::as_array);
    let mut newer: Vec<Version> = recent
        .into_iter()
        .flatten()
        .take(MAX_RECENT)
        .filter_map(Value::as_str)
        .filter_map(Version::parse)
        .filter(|version| *version > running)
        .collect();
    newer.sort_unstable();
    newer.dedup();

    Some(Decision {
        required: Some(text.to_owned()),
        // Thiếu `recent` ⇒ 1: không đoán số bản từ hiệu hai phiên bản, chúng
        // là ngày chứ không phải số thứ tự (mục 2.6).
        behind: u32::try_from(newer.len()).unwrap_or(u32::MAX).max(1),
    })
}
