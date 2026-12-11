//! Chặn `unsafe` lan ra khỏi mô-đun mã sinh ra.
//!
//! Crate này phải hạ `unsafe_code` từ `forbid` xuống `deny` để mã do
//! `flutter_rust_bridge_codegen` sinh ra biên dịch được (xem `src/lib.rs`).
//! Hạ một bậc như vậy mở ra khả năng ai đó viết `#[allow(unsafe_code)]` ở một
//! tệp khác và không ai thấy. Test này đóng lỗ đó.

use std::fs;
use std::path::Path;

/// Tệp duy nhất được phép chứa `unsafe` và `#[allow(unsafe_code)]`.
const TEP_SINH_RA: &str = "frb_generated.rs";

/// Liệt kê mọi tệp `.rs` trong một thư mục, đệ quy.
fn liet_ke_rust(thu_muc: &Path, ket_qua: &mut Vec<std::path::PathBuf>) {
    let Ok(muc) = fs::read_dir(thu_muc) else {
        return;
    };

    for entry in muc.flatten() {
        let duong = entry.path();
        if duong.is_dir() {
            liet_ke_rust(&duong, ket_qua);
        } else if duong.extension().is_some_and(|ext| ext == "rs") {
            ket_qua.push(duong);
        }
    }
}

#[test]
fn chi_mo_dun_sinh_ra_duoc_phep_unsafe() {
    let mut cac_tep = Vec::new();
    liet_ke_rust(Path::new("src"), &mut cac_tep);

    assert!(
        cac_tep.len() >= 4,
        "chỉ thấy {} tệp Rust, bộ quét có vẻ đã hỏng",
        cac_tep.len()
    );

    let mut vi_pham = Vec::new();

    for duong in cac_tep {
        let la_tep_sinh_ra = duong.file_name().is_some_and(|ten| ten == TEP_SINH_RA);
        if la_tep_sinh_ra {
            continue;
        }

        let Ok(noi_dung) = fs::read_to_string(&duong) else {
            continue;
        };

        for (so_dong, dong) in noi_dung.lines().enumerate() {
            let dong_sach = dong.trim();
            // Bỏ qua chú thích: chính tệp này và `lib.rs` nói về `unsafe`.
            if dong_sach.starts_with("//") {
                continue;
            }
            if dong_sach.contains("unsafe ") || dong_sach.contains("allow(unsafe_code") {
                vi_pham.push(format!("{}:{}: {dong_sach}", duong.display(), so_dong + 1));
            }
        }
    }

    assert!(
        vi_pham.is_empty(),
        "`unsafe` chỉ được phép trong {TEP_SINH_RA}, nhưng thấy ở {} chỗ:\n{}",
        vi_pham.len(),
        vi_pham.join("\n")
    );
}

#[test]
fn mo_dun_sinh_ra_dung_la_tep_co_unsafe() {
    // Nếu một bản `flutter_rust_bridge` sau này không còn sinh `unsafe` nữa thì
    // ngoại lệ ở `src/lib.rs` trở thành dư và nên gỡ. Test này nhắc việc đó.
    let noi_dung = fs::read_to_string(Path::new("src").join(TEP_SINH_RA))
        .expect("mô-đun sinh ra phải tồn tại - chạy ./scripts/build-ffi-bridge.sh");

    assert!(
        noi_dung.contains("unsafe"),
        "{TEP_SINH_RA} không còn `unsafe`: gỡ ngoại lệ ở src/lib.rs và đưa crate về \
         `[lints] workspace = true`"
    );
}
