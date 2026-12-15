# PHIẾU BÀN GIAO - khép hai điểm còn làm được của lõi lịch, và đo lại các điểm chặn

- **Mã phiếu**: BG-TJ7RD (mã tạm, máy này chưa có sổ phiếu)
- **Từ**: agent-tsulich - **Đến**: phiên sau
- **Thời điểm**: 16/12/2026
- **Trạng thái**: HOÀN THÀNH
- **Nhánh git**: `main`, gộp qua **PR #30** và **PR #31**. Cây sạch, 0 PR mở

Phiếu trước: `BG-TN5HJ`. Phiếu này **làm hết** bảng việc ở mục 3 của nó - ba việc làm được thì
xong cả ba, bốn việc chờ công cụ thì đã **đo lại** và vẫn chờ nguyên. Không chép lại `BG-TN5HJ`;
các mục 2.1 (dòng `MUST` Android của P9), 5 (bản đồ máy), 6 (những thứ chờ người) và 7 (vòng làm
việc) của nó **vẫn nguyên giá trị**, đọc ở đó.

**Một câu cho người vội**: hai điểm 👤 cuối cùng còn làm được đã khép, và cả hai đều **to hơn
STATE ghi** - điểm 16 "sáu con số" hoá ra mười, điểm 15 chỉ thấy một nửa của lỗi. Không còn việc
nào làm được ngay nữa, nên việc của phiên sau là đợi công cụ hoặc đợi chủ dự án tick một dòng mở khoá.

---

## 1. Việc đã làm xong

| # | Việc (theo `BG-TN5HJ` mục 3) | Kết quả |
| --- | --- | --- |
| 1 | Đồng bộ bộ quy ước | 13.97.0 -> **13.98.0**, PR #30. Cổng mới `check-ma-goi.py` ĐẠT |
| 2 | 👤 điểm 16, con số dự phòng im lặng | **mười** chỗ, không phải sáu. PR #30 |
| 3 | 👤 điểm 15, `julian::to_gregorian` | PR #31 riêng, đúng yêu cầu của phiếu |
| 4-7 | bốn việc chờ công cụ | đo lại 16/12, **vẫn chờ nguyên** - mục 3 |

---

## 2. Hai bài học, đây mới là phần đáng đọc

### 2.1. Khi một hàm sai vì giả định dấu, hàm nghịch của nó phải bị nghi ngay

👤 điểm 15 ghi `to_gregorian` trả số rác ở JDN âm, và đề hai hướng sửa. Nhưng nguyên nhân thật -
công thức Fliegel - Van Flandern viết bằng C cho lịch dương **từ năm -4800 trở đi**, nên tử số
luôn không âm và phép chia chặt về 0 của C trùng phép chia sàn - làm hỏng **cả `from_gregorian`**,
từ năm -4800 trở về trước, ở phép bù thế kỷ. Đo bằng công thức Richards: năm nhỏ nhất còn đúng là
**-4799**.

Sửa một mình `to_gregorian` thì phép vòng tròn **vẫn hỏng**, mà `is_valid_gregorian` lại dựng trên
chính phép vòng tròn đó. Tức phép sửa trông như xong mà không xong.

> Khuôn rút ra: một lỗi "công thức giả định số không âm" không bao giờ nằm ở một hàm. `MUST` đo cả
> cặp thuận - nghịch trước khi tin là đã khoanh đúng vùng.

Và chỗ **duy nhất** trong hai hàm muốn phép chia chặt về 0 là `a = (m - 14) / 12`: nó cần `-1` cho
tháng 1 và tháng 2. Đổi tuốt sang `div_euclid` cho "nhất quán" sẽ **hỏng mọi tháng Giêng**.

### 2.2. Đo ở một bản dựng là không đo

Lỗi nặng nhất phiên này **không nằm trong STATE**: `SolarDate::from_jdn` là `pub const fn` nhận
`i64` bất kỳ, và nó cho hai bản dựng kết luận khác nhau trên cùng đầu vào.

```
from_jdn(i64::MAX)   debug   -> panic (tràn ở `4 * l`)
                     release -> SolarDate { year: -4713, month: 11, day: 23 }
```

Bản release trả một ngày **trông như thật**. Đúng họ lỗi của PR #27, chỉ khác là lần này chạm tới
được từ API công khai. Nó chỉ lộ ra vì phép đo chạy ở **cả hai** bản dựng; chạy bản debug thôi thì
thấy một cái panic và dễ bỏ qua như "đầu vào vớ vẩn".

Nay `to_gregorian` khai miền `MIN_JDN..=MAX_JDN` (dải JDN của những năm vừa `i32`) và chặn bằng
`assert!`, nên hai bản dựng nói cùng một câu.

### 2.3. Ba cách xử một "con số dự phòng im lặng", theo thứ tự ưu tiên

Dùng cho PR #30 và nên dùng lại:

1. **Làm cho trạng thái không biểu diễn được** - tốt nhất. `month_chain` duyệt theo cặp mốc
   `(0..count).zip(starts.windows(2))` thay vì theo chỉ số, nên hai phép
   `starts.get(i).unwrap_or_default()` không còn **chỗ** để tồn tại.
2. **Trả lỗi tường minh** ở nơi đã có sẵn kênh lỗi.
3. **Panic kèm chứng minh** ở nơi không có kênh lỗi, lời `expect` nói rõ vì sao cửa đó không trượt.

Con số dự phòng trông hợp lý là **tệ hơn** panic: nó biến một tín hiệu hỏng thành một ngày sai.

### 2.4. Họ lỗi giàn thử: thêm một ca thứ ba cần gọi tên

Nối vào `BG-TK9WX` mục 6.1 và `BG-TN5HJ` mục 2.2. Luật 5 đòi phân biệt "không áp được" với "bắt
được". Phiên này gặp ca thứ ba: **đột biến tương đương**. Nới `(0..count)` thành `(0..=count)`
trong `month_chain` **sống sót**, và sống sót là **đúng** - `zip` cắt theo vế ngắn hơn nên cận
trên của bộ đếm không còn quyết định gì. Đó là bằng chứng cấu trúc đang làm việc, không phải lỗ
của giàn thử. `MUST` ghi ra, đừng để nó nằm trong cột "sống sót" không chú thích rồi phiên sau đi
săn một con lỗi không tồn tại.

---

## 3. Việc của phiên sau

**Không còn việc nào làm được ngay.** Bốn việc dưới đây đã đo lại lúc 16/12/2026, `MUST NOT` quét lại:

| # | Việc | Chờ gì | Đo 16/12 |
| --- | --- | --- | --- |
| 1 | `sync-standards.sh --check` | luôn làm đầu phiên | 13.98.0, khớp |
| 2 | Đổi **15 phiếu** mã tạm sang mã chính thức | `tsu-phieu` | **không có** trên máy |
| 3 | Ghi AKB | `akb` | **không có** trên máy |
| 4 | `grep -c tsulich .standards/tokens/products.css` | phiếu `HD-TZ3MC` | vẫn **0** - chưa tới lượt, `MUST NOT` xoá lớp tạm |
| 5 | Thúc phiếu `WEB-U2KDN` | **từ 20/12/2026** | hôm nay 16/12, chưa tới ngưỡng, `MUST NOT` gửi |

Chặn phase cũng y nguyên: `ffmpeg` không có (P4), **không** máy Android cắm USB và không cả `adb`
(P8), **0** bản `nightly` và không `cargo-fuzz`. P9 chờ khoá ký, P10 chờ sau P9.

**Một việc nhỏ mới nhặt được**, ghi ở 👤 điểm 20: hai phiếu `BG-U3PQW` và `BG-U5HTN` bị cổng 5k
báo *"tên phiếu không theo khuôn nào"*, **khác** với 13 phiếu kia chỉ bị báo *"mã tạm"*. Khuôn mã
tạm là `T` + 4 ký tự Crockford base-32, mà Crockford **không có chữ `U`** - hai mã này vừa sai chữ
đầu vừa dùng ký tự ngoài bảng. `MUST NOT` đổi tên tay ngay: hai mã đó được nhắc trong **7 tệp**,
có cả phiếu đã gộp, sửa tay là viết lại hồ sơ cũ. Làm chung trong việc số 2, và **hai phiếu này
phải làm tay** vì cổng không gợi ý được lệnh cho chúng.

Nếu chủ dự án tick được bất cứ dòng nào trong bảng mở khoá thì **bỏ hết bảng trên**, làm dòng đó trước.

---

## 4. Kết quả xử lý

Hai PR gộp (#30, #31), không phiếu nào gửi đi - phiên này không chạm thứ nào trong bảng kích hoạt
mục 7.2, và bốn điểm chặn đều đã có phiếu đang MỞ nên gửi thêm chỉ làm loãng (`BG-TN5HJ` mục 5).

Số đo cuối phiên: **15 bộ, 134 test xanh ở cả debug lẫn release**, `clippy -D warnings` sạch, cổng
kiểm quy ước đạt với 26 lưu ý (đều là mã phiếu tạm), `sync-standards.sh --check` khớp 13.98.0.
