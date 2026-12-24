//! Test cổng phiên bản và mô tả gói (`APP_INTEGRITY.md` mục 2.6, 2.7, 6).
//!
//! Khoá ký ở đây là khoá THỬ sinh từ byte cố định, không liên quan khoá thật.

use base64::Engine;
use base64::engine::general_purpose::URL_SAFE_NO_PAD as B64;
use ed25519_dalek::{Signer, SigningKey};
use serde_json::{Value, json};
use tsulich_integrity::Channel;
use tsulich_integrity::gate::{Decision, Outcome, Signed, evaluate};
use tsulich_integrity::keys::{self, PinnedKey};
use tsulich_integrity::package::{self, Arch, PackageError};
use tsulich_integrity::signature::{self, SignatureError};

const T0: i64 = 1_800_000_000;
const NGAY: i64 = 86_400;
const HEADER: &str = r#"{"alg":"EdDSA","kid":"khoa-thu"}"#;

fn khoa(so: u8) -> SigningKey {
    SigningKey::from_bytes(&[so; 32])
}

fn ghim() -> [PinnedKey; 1] {
    [PinnedKey {
        kid: "khoa-thu",
        x: khoa(7).verifying_key().to_bytes(),
    }]
}

fn ky_voi(body: &[u8], header: &str, key: &SigningKey) -> Vec<u8> {
    let header = B64.encode(header);
    let sig = key.sign(format!("{header}.{}", B64.encode(body)).as_bytes());
    format!("{header}..{}\n", B64.encode(sig.to_bytes())).into_bytes()
}

fn ky(body: &[u8]) -> Vec<u8> {
    ky_voi(body, HEADER, &khoa(7))
}

struct BanKe {
    body: Vec<u8>,
    sig: Vec<u8>,
}

impl BanKe {
    fn moi(issued_at: i64, song: i64, kenh: &Value) -> Self {
        let body = json!({
            "v": 1, "issued_at": issued_at, "expires_at": issued_at + song,
            "products": {
                "tsulich": { "channels": kenh },
                "san-pham-la": ["khuôn lạ của sản phẩm khác"]
            }
        })
        .to_string()
        .into_bytes();
        Self {
            sig: ky(&body),
            body,
        }
    }

    fn ky_ten(&self) -> Signed<'_> {
        Signed {
            body: &self.body,
            signature: &self.sig,
        }
    }
}

fn hoi(moi: Option<&BanKe>, dem: Option<&BanKe>, now: i64, dang_chay: &str) -> Outcome {
    hoi_kenh(moi, dem, now, dang_chay, Channel::Github)
}

fn hoi_kenh(
    moi: Option<&BanKe>,
    dem: Option<&BanKe>,
    now: i64,
    dang_chay: &str,
    kenh: Channel,
) -> Outcome {
    evaluate(
        moi.map(BanKe::ky_ten),
        dem.map(BanKe::ky_ten),
        now,
        dang_chay,
        kenh,
        &ghim(),
    )
}

/// Quyết định khi kênh `github` có mục `muc`.
fn quyet(muc: &Value, dang_chay: &str) -> Decision {
    let ban = BanKe::moi(T0, 7 * NGAY, &json!({ "github": muc }));
    hoi(Some(&ban), None, T0 + 1, dang_chay).decision
}

fn can(latest: &str, behind: u32) -> Decision {
    Decision {
        required: Some(latest.to_owned()),
        behind,
    }
}

#[test]
fn huy_hieu_ba_muc_va_ca_thieu_recent() {
    let muc =
        json!({ "latest": "26.12.2301", "recent": ["26.12.2301", "26.12.2001", "26.12.1001"] });
    assert_eq!(quyet(&muc, "26.12.2301"), Decision::default());
    assert_eq!(quyet(&muc, "26.12.2001"), can("26.12.2301", 1));
    assert_eq!(quyet(&muc, "26.12.1001"), can("26.12.2301", 2));
    assert_eq!(quyet(&muc, "26.11.0101"), can("26.12.2301", 3));

    let thieu = json!({ "latest": "26.12.2301" });
    assert_eq!(quyet(&thieu, "26.11.0101"), can("26.12.2301", 1));
    // `recent` sai kiểu hoặc trùng lặp không làm phồng số bản chậm.
    let sai_kieu = json!({ "latest": "26.12.2301", "recent": 5 });
    assert_eq!(quyet(&sai_kieu, "26.12.2001"), can("26.12.2301", 1));
    let trung = json!({ "latest": "26.12.2301", "recent": ["26.12.2301", "26.12.2301", 7, "x"] });
    assert_eq!(quyet(&trung, "26.12.2001"), can("26.12.2301", 1));
}

#[test]
fn ban_moi_hon_ban_ke_khong_bi_khoa() {
    let muc = json!({ "latest": "26.12.2301" });
    assert_eq!(quyet(&muc, "27.1.0101"), Decision::default());
}

#[test]
fn chot_chan_theo_kenh_va_nen_tang() {
    let play = BanKe::moi(T0, NGAY, &json!({ "play": { "latest": "27.1.0101" } }));
    let ra = hoi(Some(&play), None, T0, "26.12.2301").decision;
    assert_eq!(ra, Decision::default(), "kênh play không khoá bản tải web");
    let ra = hoi_kenh(Some(&play), None, T0, "26.12.2301", Channel::Play).decision;
    assert_eq!(ra, can("27.1.0101", 1), "kênh play khoá bản play cũ");

    let web = BanKe::moi(T0, NGAY, &json!({ "github": { "latest": "27.1.0101" } }));
    let ra = hoi_kenh(Some(&web), None, T0, "26.12.2301", Channel::Play).decision;
    assert_eq!(ra, Decision::default(), "bản web mới không khoá bản play");

    assert_eq!(Channel::parse("play"), Some(Channel::Play));
    assert_eq!(Channel::parse("github"), Some(Channel::Github));
    assert_eq!(Channel::parse("Play"), None);

    let khac =
        json!({ "latest": "26.12.2301", "platforms": { "windows": { "latest": "27.1.0101" } } });
    assert_eq!(quyet(&khac, "26.12.2301"), Decision::default());

    let tam_dung = json!({
        "latest": "27.1.0101",
        "platforms": { "android": { "latest": "26.12.2301", "paused": true } }
    });
    assert_eq!(quyet(&tam_dung, "26.12.2301"), Decision::default());

    let rieng = json!({
        "latest": "26.12.2001", "recent": ["26.12.2001"],
        "platforms": { "android": { "latest": "27.1.0101", "recent": ["27.1.0101", "26.12.2301"] } }
    });
    assert_eq!(quyet(&rieng, "26.12.2001"), can("27.1.0101", 2));
}

#[test]
fn ban_thu_nghiem_cung_phai_cap_nhat() {
    // Luật 1: bản chính thức cùng gốc.
    let chinh = json!({ "latest": "26.12.2301" });
    assert_eq!(quyet(&chinh, "26.12.2301-beta.1"), can("26.12.2301", 1));

    // Luật 2: bản thử mới hơn; kênh có thể chưa có bản chính thức nào.
    let thu = json!({ "latest_pre": "26.12.2301-beta.3" });
    assert_eq!(
        quyet(&thu, "26.12.2301-beta.2"),
        can("26.12.2301-beta.3", 1)
    );
    assert_eq!(quyet(&thu, "26.12.2301-beta.3"), Decision::default());

    // Bản chính thức KHÔNG bị đẩy sang bản thử nghiệm.
    let ca_hai = json!({ "latest": "26.12.2301", "latest_pre": "27.1.0101-beta.1" });
    assert_eq!(quyet(&ca_hai, "26.12.2301"), Decision::default());
    assert_eq!(
        quyet(&ca_hai, "26.12.2301-beta.1"),
        can("27.1.0101-beta.1", 1)
    );
}

#[test]
fn khong_biet_thi_khong_khoa() {
    for muc in [
        json!({}),
        json!({ "latest": 5 }),
        json!({ "latest": "moi-nhat" }),
        json!(null),
    ] {
        assert_eq!(quyet(&muc, "26.12.2301"), Decision::default());
    }
    let muc = json!({ "latest": "26.12.2301" });
    assert_eq!(quyet(&muc, "chuoi la"), Decision::default());
    assert_eq!(hoi(None, None, T0, "26.12.2301"), Outcome::default());
}

#[test]
fn ban_ke_bi_bo_khi_bi_sua_het_han_hoac_cua_so_sai() {
    let kenh = json!({ "github": { "latest": "27.1.0101" } });
    let tot = BanKe::moi(T0, 7 * NGAY, &kenh);
    assert!(hoi(Some(&tot), None, T0 + 7 * NGAY - 1, "26.12.2301").store_fresh);
    let het_han = hoi(Some(&tot), None, T0 + 7 * NGAY, "26.12.2301");
    assert_eq!(het_han, Outcome::default(), "hết hạn");

    let mut sua = BanKe::moi(T0, NGAY, &kenh);
    let cho = sua
        .body
        .iter()
        .position(|b| *b == b'7')
        .expect("có chữ số 7");
    sua.body[cho] = b'8';
    let ra = hoi(Some(&sua), None, T0, "26.12.2301");
    assert_eq!(ra, Outcome::default(), "nội dung bị sửa");

    for song in [0, -NGAY, 7 * NGAY + 1] {
        let ban = BanKe::moi(T0, song, &kenh);
        let ra = hoi(Some(&ban), None, T0 - 2 * NGAY, "26.12.2301");
        assert_eq!(ra, Outcome::default(), "cửa sổ {song}");
    }
}

#[test]
fn chong_phat_lai_ban_ke_cu() {
    let cu = BanKe::moi(
        T0,
        7 * NGAY,
        &json!({ "github": { "latest": "26.12.2301" } }),
    );
    let moi = BanKe::moi(
        T0 + NGAY,
        NGAY,
        &json!({ "github": { "latest": "27.1.0101" } }),
    );

    let ra = hoi(Some(&cu), Some(&moi), T0 + NGAY + 1, "26.12.2301");
    assert_eq!(ra.decision, can("27.1.0101", 1), "vẫn theo bản đệm");
    assert!(!ra.store_fresh);

    // Bản đệm đã hết hạn: không còn khoá ai, nhưng vẫn chặn bản cũ hơn nó.
    let ra = hoi(Some(&cu), Some(&moi), T0 + 3 * NGAY, "26.11.0101");
    assert_eq!(ra, Outcome::default());

    // Cùng `issued_at` thì nhận: máy chủ trả lại đúng bản đang đệm.
    assert!(hoi(Some(&moi), Some(&moi), T0 + NGAY + 1, "26.12.2301").store_fresh);
}

#[test]
fn ngoai_tuyen_dung_ban_dem_con_han() {
    let dem = BanKe::moi(
        T0,
        7 * NGAY,
        &json!({ "github": { "latest": "27.1.0101" } }),
    );
    let con_han = hoi(None, Some(&dem), T0 + NGAY, "26.12.2301");
    assert_eq!(con_han.decision, can("27.1.0101", 1));
    let het_han = hoi(None, Some(&dem), T0 + 8 * NGAY, "26.12.2301");
    assert_eq!(het_han.decision, Decision::default());
}

#[test]
fn chu_ky_la_bi_tu_choi() {
    let body: &[u8] = b"noi dung";
    let thu = |sig: &[u8]| signature::verify(body, sig, &ghim());
    assert_eq!(thu(&ky(body)), Ok(()));

    let voi = |header: &str, so: u8| thu(&ky_voi(body, header, &khoa(so)));
    let khong_ho_tro = Err(SignatureError::UnsupportedHeader);
    assert_eq!(voi(r#"{"alg":"none","kid":"khoa-thu"}"#, 7), khong_ho_tro);
    assert_eq!(
        voi(r#"{"alg":"EdDSA","kid":"khoa-thu","crit":["x"]}"#, 7),
        khong_ho_tro
    );
    assert_eq!(
        voi(r#"{"alg":"EdDSA","kid":"khac"}"#, 7),
        Err(SignatureError::UnknownKey)
    );
    assert_eq!(voi(HEADER, 8), Err(SignatureError::Invalid));

    for hong in ["", "..", "a.b.c", "a..b..c", "chữ có dấu"] {
        assert_eq!(thu(hong.as_bytes()), Err(SignatureError::Malformed));
    }
}

/// Bản kê THẬT tải ngày 23/12/2026: khoá ghim phải kiểm được chữ ký máy chủ.
#[test]
fn khoa_ghim_kiem_duoc_ban_ke_that() {
    let body = include_bytes!("mau/that-20261223.json");
    let sig = include_bytes!("mau/that-20261223.json.sig");
    assert_eq!(signature::verify(body, sig, keys::MANIFEST), Ok(()));
    assert_eq!(
        signature::verify(body, sig, keys::UPDATER),
        Err(SignatureError::UnknownKey),
        "khoá updater không được ký thay bản kê"
    );
}

// --- Mô tả gói ---

const CU: &str = "26.12.2301";
const MOI: &str = "27.1.0101";

fn mo_ta() -> Value {
    json!({
        "v": 1, "product": "tsulich", "platform": "android", "arch": "arm64", "version": MOI,
        "asset": "tsulich_27.1.0101_android-arm64.apk", "size": 21_000_000, "sha256": "ab".repeat(32)
    })
}

fn kiem(d: &Value) -> Result<package::Package, PackageError> {
    let body = d.to_string().into_bytes();
    package::verify(&body, &ky(&body), MOI, CU, Arch::Arm64, &ghim())
}

#[test]
fn mo_ta_goi_dung_thi_nhan() {
    let goi = kiem(&mo_ta()).expect("mô tả hợp lệ");
    assert_eq!(goi.asset, "tsulich_27.1.0101_android-arm64.apk");
    assert_eq!(goi.size, 21_000_000);
    assert_eq!(goi.sha256, "ab".repeat(32));
}

#[test]
fn mo_ta_goi_lech_bat_ky_truong_nao_thi_dung() {
    for (truong, gia_tri) in [
        ("v", json!(2)),
        ("product", json!("tsuscan")),
        ("platform", json!("windows")),
        ("arch", json!("universal")),
        // Phát lại mô tả hợp lệ của bản khác dưới thư mục bản mới.
        ("version", json!("26.12.2401")),
        ("asset", json!("../../x.apk")),
        ("size", json!(0)),
        ("size", json!(package::MAX_PACKAGE_BYTES + 1)),
        ("sha256", json!("AB".repeat(32))),
        ("sha256", json!("ab")),
        ("truong_la", json!(1)),
    ] {
        let mut d = mo_ta();
        d[truong] = gia_tri.clone();
        assert_eq!(
            kiem(&d),
            Err(PackageError::Mismatch),
            "{truong} = {gia_tri}"
        );
    }
}

#[test]
fn mo_ta_goi_chu_ky_sai_hoac_chua_ghim_khoa_thi_dung() {
    let body = mo_ta().to_string().into_bytes();
    let sai = Err(PackageError::BadSignature);
    let la = ky_voi(&body, HEADER, &khoa(9));
    assert_eq!(
        package::verify(&body, &la, MOI, CU, Arch::Arm64, &ghim()),
        sai
    );
    assert_eq!(
        package::verify(&body, &ky(&body), MOI, CU, Arch::Arm64, &[]),
        sai
    );
}

#[test]
fn khong_ha_cap_va_khong_dung_duong_dan_tu_chuoi_la() {
    let body = mo_ta().to_string().into_bytes();
    for dang_chay in [MOI, "27.1.0102"] {
        let ra = package::verify(&body, &ky(&body), MOI, dang_chay, Arch::Arm64, &ghim());
        assert_eq!(ra, Err(PackageError::NotNewer));
    }
    for dich in ["../x", "27.1.0101/..", "v27.1.0101", ""] {
        let ra = package::urls(dich, CU, Arch::Arm64);
        assert_eq!(ra, Err(PackageError::NotNewer));
    }

    let u = package::urls(MOI, CU, Arch::Universal).expect("mới hơn");
    let goc = "https://github.com/tsumind-org/app-lich/releases/download/v27.1.0101";
    let mo_ta = format!("{goc}/tsulich_27.1.0101_update-android-universal.json");
    assert_eq!(u.signature, format!("{mo_ta}.sig"));
    assert_eq!(u.descriptor, mo_ta);
    assert_eq!(
        u.asset,
        format!("{goc}/tsulich_27.1.0101_android-universal.apk")
    );
}
