# Bộ dữ liệu đối chiếu lịch âm 1900-2100

Thư mục này giữ bảng dữ liệu mà bộ test so lõi vào. Theo `AGENTS.md` phần B.5:
**sai một ngày là người dùng mất Tết**, nên không có bảng này thì Phase P1 chưa
xong, và mọi thay đổi trong `crates/tsulich-core` phải chạy lại trọn bộ.

## Tệp

| Tệp | Nội dung |
| --- | --- |
| `tet-va-thang-nhuan-1900-2100.tsv` | Mỗi năm âm một dòng: ngày mùng 1 Tết (ngày, tháng dương) và tháng nhuận (0 = năm thường) |

## Bảng này ở đâu ra

Sinh bằng `crates/tsulich-core/examples/sinh_bang_doi_chieu.rs`, **không** dùng
lõi mà dùng thuật toán thứ hai ở `crates/tsulich-core/tests/support/oracle.rs`:

```bash
cargo run -p tsulich-core --example sinh_bang_doi_chieu > \
  crates/tsulich-core/tests/doi-chieu/tet-va-thang-nhuan-1900-2100.tsv
```

Lõi dùng Meeus *Astronomical Algorithms* (1998) chương 49 và 25, có tính ΔT.
Thuật toán đối chiếu dùng họ công thức Meeus *Astronomical Formulae for
Calculators* (1988), đúng dạng mà bộ lịch "Lịch Việt Nam thế kỷ XX-XXI" dùng:
mốc kỷ nguyên khác, bảng số hạng ngắn hơn, số hiệu chỉnh ΔT khác, vòng dò tháng
nhuận viết theo lối khác. Hai họ công thức khớp nhau trên toàn dải là bằng chứng
rằng lỗi không nằm trong một bảng số hạng.

## Bốn tầng đối chiếu

| Tệp test | Đối chiếu với gì |
| --- | --- |
| `../doi_chieu_bang_du_lieu.rs` | bảng TSV trong thư mục này, trọn 201 năm |
| `../doi_chieu_thuat_toan_doc_lap.rs` | thuật toán thứ hai, **từng ngày** của 73 412 ngày |
| `../moc_lich_cong_bo.rs` | mốc nằm ngoài dự án: ngày Tết in trên lịch Việt Nam 1960-2030, thứ trong tuần của Tết, ba năm lịch Việt khác lịch Trung Quốc (1968, 1985, 2007) |
| `../do_ben_voi_sai_so.rs` | chính sai số của thuật toán: bơm ±0,01 độ kinh độ mặt trời và ±60 giây rồi xem kết luận có đổi không |

## Việc còn mở

Chưa đối chiếu được trọn dải 1900-2100 với **bản lịch in**. Máy làm việc không
có bản số hoá nào của bộ "Lịch Việt Nam thế kỷ XX-XXI", và sản phẩm không được
phép gọi mạng để lấy dữ liệu (ADR-0008). Phần đã đối chiếu tay là 1960-2030.
Chi tiết rủi ro và cách chặn: `docs/ARCHITECTURE.md` mục 5.

## Khi nào phải sinh lại bảng

Chỉ khi **thuật toán đối chiếu** đổi, và `MUST` ghi lý do vào `CHANGELOG.md`.
Sinh lại bảng để làm test xanh sau khi sửa lõi là tự bỏ cổng kiểm: lúc đó phải
tìm ra bên nào sai, không phải đổi bảng theo lõi.
