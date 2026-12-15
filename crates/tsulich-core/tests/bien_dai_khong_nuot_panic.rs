//! Quét biên dải của toàn bộ biên API, tìm panic bị lớp chặn nuốt.
//!
//! # Vì sao cần giàn này
//!
//! Lõi có một lớp chặn panic ở biên API (`guarded`, `TESTING_QUALITY.md` mục 5)
//! đổi mọi panic thành [`CalendarError::InternalPanic`]. Lớp đó là **lưới cuối**,
//! không phải đường đi thường. Một panic bị nó nuốt thì:
//!
//! - lượt chạy vẫn xanh, không ai thấy gì;
//! - người gọi nhận một lỗi nội bộ chung chung thay vì lỗi tường minh mà
//!   `docs/THREAT_MODEL.md` mục 5 hứa ("ngoài dải trả lỗi tường minh, không
//!   tính bừa");
//! - và tệ nhất: bản debug panic còn bản release **cuộn vòng** số nguyên rồi đi
//!   tiếp, nên hai bản dựng kết luận khác nhau trên cùng một đầu vào. Bộ test
//!   chạy bản debug, người dùng chạy bản release.
//!
//! Đúng một ca như vậy đã có thật: `month_info_vietnam(i32::MAX, 12)` tràn ở
//! `year + 1` trong `days_in_solar_month`.
//!
//! # Phép khẳng định nhắm vào đâu
//!
//! Nhắm vào **đúng biến thể** `InternalPanic`, `MUST NOT` nhắm vào `is_err()`.
//! Phần lớn đầu vào ở đây hợp lệ mà vẫn trả lỗi (ngoài dải 1900-2100 là trả lỗi
//! đúng hợp đồng), nên một phép khẳng định `is_err()` sẽ xanh ở cả hai phía của
//! mọi phép sửa - tức là đồ trang trí.
//!
//! # Giàn này KHÔNG thấy được gì
//!
//! 1. **Tràn số im lặng ở bản release.** `overflow-checks` tắt ở `profile.release`
//!    nên phép tràn ở đó cuộn vòng chứ không panic, và giàn này chỉ đếm panic.
//!    Chính vì vậy ca `i32::MAX` tháng 12 khi chưa sửa **xanh** ở bản release và
//!    **đỏ** ở bản debug. `MUST` chạy `cargo test` (bản debug) mới có tác dụng.
//! 2. **Đầu vào ngoài danh sách.** Đây là phép quét theo mốc chọn tay, không
//!    phải fuzz. Nó canh các biên đã biết, không canh một giá trị giữa dải nào
//!    đó chưa ai nghĩ tới. Fuzz thật (`cargo-fuzz`, `LANGUAGE_SELECTION.md` mục
//!    5.2 điểm 2) cần `nightly`, máy dựng hiện chưa có - xem `logs/STATE.md`.
//! 3. **Kết quả đúng hay sai.** Giàn này chỉ hỏi "có nuốt panic không". Tính
//!    đúng của lịch do `doi_chieu_bang_du_lieu.rs` và `moc_lich_cong_bo.rs` canh.
//! 4. **Một đột biến BẬC HAI vào chính lớp chặn panic.** Ca
//!    `lop_chan_panic_con_song` dưới đây canh việc lớp chặn còn sống, nhưng nó
//!    hỏi chính `panic_guard_self_check` - tức hỏi đúng thứ đang cần kiểm. Làm
//!    hỏng `guarded` để nó không bao giờ sinh `InternalPanic` **đồng thời** cho
//!    `panic_guard_self_check` trả `true` cứng thì **toàn bộ bộ test xanh**,
//!    trong khi phép quét ở đây đã xanh vĩnh viễn vì đúng cái lý do sai mà nó
//!    sinh ra để chống. Mỗi nửa riêng lẻ đều bị bắt, nên đây là điểm mù hẹp,
//!    nhưng nó CÓ tồn tại: lượt rà độc lập đã dựng được nó. Muốn bịt thì cần
//!    một phép kiểm lớp chặn không đi qua `panic_guard_self_check`.
//!
//! # Ba đột biến KHÔNG ca nào giết được
//!
//! Bộ đột biến chạy trước khi gộp có 14 phép, 11 phép bị bắt. Ba phép sống sót,
//! và cả ba sống sót vì chúng **không đổi được hành vi nào quan sát được** -
//! không phải vì thiếu ca. Ghi ra đây để phiên sau khỏi đi tìm lại:
//!
//! | Đột biến | Vì sao không giết được |
//! | --- | --- |
//! | `month == 12` thành `month >= 12` | sau phép lọc `1..=12` ở đầu hàm, hai vế trùng nhau trên mọi đầu vào còn lại |
//! | `u32::try_from(..).ok()` thành con số dự phòng 30 | cửa đó không bao giờ mở; `so_ngay_luon_trong_28_31_o_moi_nam_tinh_duoc` chứng minh hiệu Julian luôn trong 28-31 |
//! | người gọi dùng dự phòng 30 thay vì `ok_or` | `None` chỉ tới từ `(i32::MAX, 12)`, mà ở đó phép kiểm dải phía sau cũng trả đúng `SolarDateOutOfRange`. **Việc chọn biến thể lỗi nào thì có canh** - hai phép đột biến D6 và D7 đều bị bắt |

use tsulich_core::CalendarError;
use tsulich_core::api;

/// Các mốc năm đáng dò: hai đầu `i32`, quanh biên dải hỗ trợ, và vài mốc giữa.
const NAM: [i32; 18] = [
    i32::MIN,
    i32::MIN + 1,
    i32::MIN / 2,
    -2_147_483,
    -4713,
    -1,
    0,
    1,
    1899,
    1900,
    1901,
    2099,
    2100,
    2101,
    2_147_483,
    i32::MAX / 2,
    i32::MAX - 1,
    i32::MAX,
];

/// Các mốc tháng: trong dải, ngay ngoài dải, và hai đầu `u32`.
const THANG: [u32; 11] = [
    0,
    1,
    2,
    11,
    12,
    13,
    100,
    65_535,
    u32::MAX / 2,
    u32::MAX - 1,
    u32::MAX,
];

/// Các mốc ngày: đủ bốn độ dài tháng, ngay ngoài dải, và hai đầu `u32`.
const NGAY: [u32; 12] = [
    0,
    1,
    2,
    28,
    29,
    30,
    31,
    32,
    65_535,
    u32::MAX / 2,
    u32::MAX - 1,
    u32::MAX,
];

/// Gom các lượt gọi trả đúng `InternalPanic`.
fn nuot_panic() -> Vec<String> {
    let mut thay = Vec::new();

    for nam in NAM {
        if api::lunar_year_info_vietnam(nam) == Err(CalendarError::InternalPanic) {
            thay.push(format!("lunar_year_info_vietnam({nam})"));
        }
        if api::solar_term_days_vietnam(nam) == Err(CalendarError::InternalPanic) {
            thay.push(format!("solar_term_days_vietnam({nam})"));
        }

        for thang in THANG {
            if api::month_info_vietnam(nam, thang) == Err(CalendarError::InternalPanic) {
                thay.push(format!("month_info_vietnam({nam}, {thang})"));
            }

            for ngay in NGAY {
                if api::day_info_vietnam(nam, thang, ngay) == Err(CalendarError::InternalPanic) {
                    thay.push(format!("day_info_vietnam({nam}, {thang}, {ngay})"));
                }

                for nhuan in [false, true] {
                    if api::lunar_to_solar_vietnam(nam, thang, ngay, nhuan)
                        == Err(CalendarError::InternalPanic)
                    {
                        thay.push(format!(
                            "lunar_to_solar_vietnam({nam}, {thang}, {ngay}, {nhuan})"
                        ));
                    }
                }
            }
        }
    }

    thay
}

/// Không lượt gọi nào ở biên dải được rơi vào lớp chặn panic.
#[test]
fn khong_loi_goi_nao_o_bien_dai_bi_nuot_panic() {
    let thay = nuot_panic();
    assert!(
        thay.is_empty(),
        "{} lượt gọi trả InternalPanic, tức panic bị lớp chặn nuốt:\n  {}",
        thay.len(),
        thay.join("\n  ")
    );
}

/// Ca đã hỏng thật, ghim riêng vào ĐÚNG biến thể lỗi mà hợp đồng hứa.
///
/// Tách khỏi phép quét ở trên có chủ đích: phép quét chỉ nói "không nuốt panic",
/// còn ca này nói "trả đúng lỗi nào". Một phép sửa đổi `InternalPanic` thành
/// một lỗi sai khác vẫn qua được phép quét, nhưng không qua được ca này.
#[test]
fn nam_lon_nhat_thang_muoi_hai_tra_loi_ngoai_dai() {
    assert_eq!(
        api::month_info_vietnam(i32::MAX, 12),
        Err(CalendarError::SolarDateOutOfRange {
            year: i32::MAX,
            month: 12,
            day: 1,
        })
    );
}

/// Lớp chặn panic vẫn phải còn sống - nếu không, phép quét trên hoá vô nghĩa.
///
/// Đây là phép chống "giàn thử tự nói dối": `nuot_panic()` đếm `InternalPanic`,
/// nên một lớp chặn đã hỏng (không bao giờ sinh `InternalPanic`) sẽ làm phép
/// quét xanh vĩnh viễn vì lý do hoàn toàn sai.
#[test]
fn lop_chan_panic_con_song() {
    assert!(
        api::panic_guard_self_check(),
        "lớp chặn panic ở biên API đã hỏng, nên phép quét InternalPanic không còn ý nghĩa"
    );
}
