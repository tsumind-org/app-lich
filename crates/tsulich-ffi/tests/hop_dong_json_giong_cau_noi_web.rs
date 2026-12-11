//! Hai cầu nối phải trả **cùng một chuỗi JSON**.
//!
//! App Flutter và website dùng chung lõi, nhưng đi qua hai cầu nối khác nhau
//! (`tsulich-ffi` và `tsulich-wasm`). Phần tuần tự hoá đã gom vào
//! `tsulich_core::api::json` nên về nguyên tắc chúng không thể lệch - test này
//! là cổng chặn nếu ai đó cài đặt lại phần đó ở một trong hai bên.

use tsulich_ffi::api::calendar;

#[test]
fn json_cua_mot_ngay_giong_nhau_o_hai_cau_noi() {
    // Ba ngày khó nhất: mùng 1 Tết, năm lịch Việt khác lịch Trung Quốc cả tháng,
    // và một ngày trong năm nhuận tháng 11.
    for (nam, thang, ngay) in [(2026, 2, 17), (1985, 1, 21), (2033, 11, 22)] {
        assert_eq!(
            calendar::day_info_json(nam, thang, ngay).expect("ngày trong dải hỗ trợ"),
            tsulich_wasm::day_info(nam, thang, ngay).expect("ngày trong dải hỗ trợ"),
            "JSON của ngày {ngay:02}/{thang:02}/{nam} lệch giữa hai cầu nối"
        );
    }
}

#[test]
fn moi_hop_dong_con_lai_cung_giong_nhau() {
    assert_eq!(
        calendar::supported_years_json(),
        tsulich_wasm::supported_years(),
        "dải năm hỗ trợ lệch giữa hai cầu nối"
    );
    assert_eq!(
        calendar::month_info_json(2026, 2).expect("tháng trong dải"),
        tsulich_wasm::month_info(2026, 2).expect("tháng trong dải"),
    );
    assert_eq!(
        calendar::lunar_year_info_json(2025).expect("năm trong dải"),
        tsulich_wasm::lunar_year_info(2025).expect("năm trong dải"),
    );
    assert_eq!(
        calendar::solar_term_days_json(2026).expect("năm trong dải"),
        tsulich_wasm::solar_term_days(2026).expect("năm trong dải"),
    );
    assert_eq!(
        calendar::lunar_to_solar_json(2026, 1, 1, false).expect("ngày có thật"),
        tsulich_wasm::lunar_to_solar(2026, 1, 1, false).expect("ngày có thật"),
    );
}

#[test]
fn thong_bao_loi_cung_giong_nhau() {
    assert_eq!(
        calendar::day_info_json(2026, 2, 30).expect_err("30/02 không tồn tại"),
        tsulich_wasm::day_info(2026, 2, 30).expect_err("30/02 không tồn tại"),
    );
    assert_eq!(
        calendar::lunar_year_info_json(2101).expect_err("ngoài dải"),
        tsulich_wasm::lunar_year_info(2101).expect_err("ngoài dải"),
    );
}
