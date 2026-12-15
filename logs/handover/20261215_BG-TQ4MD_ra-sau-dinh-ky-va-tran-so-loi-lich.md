# PHIẾU BÀN GIAO - rà sâu định kỳ lần đầu, và một lỗi tràn số trong lõi lịch

- **Mã phiếu**: BG-TQ4MD (mã tạm, máy này chưa có sổ phiếu)
- **Từ**: agent-tsulich (phiên rà sâu định kỳ) - **Đến**: phiên sau
- **Thời điểm**: 19:43 15/12/2026
- **Trạng thái**: HOÀN THÀNH
- **Nhánh git**: `main`, gộp qua **PR #27** (phép sửa lõi, tài liệu và đồng bộ 13.96.0 đi chung một PR). Cây sạch, 0 PR mở

Phiếu trước: `BG-TK9WX`. Mục 6.1 của phiếu đó (ba họ lỗi của giàn thử) là thứ phiên này dùng
nhiều nhất, và phiên này **bổ thêm một họ thứ tư**, xem mục 4 dưới đây. Phiếu `BG-TSQG3` mục 5,
17 dòng `MUST NOT` về phần triển khai, vẫn nguyên giá trị.

**Một câu cho người vội**: lượt rà sâu định kỳ đầu tiên của repo đã chạy, và nó dẫn tới **một lỗi
thật trong lõi lịch** (tràn số nguyên ở biên dải, hai bản dựng kết luận khác nhau) cùng **một cổng
bảo mật trông xanh mà không bao giờ nổ được** (cảnh báo Dependabot đang TẮT).

---

## 1. Việc đã làm xong

| Việc | Kết quả |
| --- | --- |
| Rà sâu định kỳ (HD-0061), lần đầu của repo | `logs/RA_QUET.md` nay tồn tại, 1 vi phạm ngưỡng, xem mục 5 |
| Sửa tràn số ở `days_in_solar_month` | mục 3 |
| Giàn quét nuốt panic cho toàn biên API | 18 mốc năm x 11 mốc tháng x 12 mốc ngày trên cả 5 hàm, cộng 8 ca unit |
| Bật cảnh báo Dependabot (đang tắt) | mục 2 |
| Phiếu `XD-TR8NK` gửi phiên điều phối | cổng rà sâu đòi `tsuguard` mà `tsuguard` chưa phát hành |

---

## 2. Cảnh báo Dependabot đang TẮT, trong khi cấu hình khai là bật

Lượt rà in `Dependabot mở: -` kèm `tắt/không quyền`. Ban đầu trông như thiếu scope token. Không
phải. Đo trực tiếp:

```
gh api repos/tsumind-org/app-lich/dependabot/alerts
  -> 403 "Dependabot alerts are disabled for this repository."
gh api repos/tsumind-org/app-lich/vulnerability-alerts -i
  -> HTTP 404            (GitHub dùng 204 = bật, 404 = tắt)
gh api repos/tsumind-org/app-lich --jq .security_and_analysis
  -> dependabot_security_updates: {"status": "enabled"}
```

Hai dòng cuối mâu thuẫn nhau, và đó mới là phát hiện: **cập nhật bảo mật của Dependabot cần cảnh
báo Dependabot mới chạy được**. Cờ `dependabot_security_updates: enabled` một mình là cờ **trơ** -
nó không thể mở PR bảo mật nào vì sẽ không có cảnh báo nào được phát.

`logs/STATE.md` 👤 điểm 1 ghi "Dependabot ... đã bật" là **đúng với cập nhật phiên bản** (lịch
`dependabot.yml`, thứ đã đẻ ra PR #1, #2, #21) nhưng **sai với kênh cảnh báo bảo mật**. Hai thứ
khác nhau, và chỉ thứ thứ hai mới phản ứng với một CVE mới công bố.

**Đã bật**: `gh api -X PUT repos/tsumind-org/app-lich/vulnerability-alerts` trả 204, đọc lại cũng
204, và endpoint alerts nay đọc được với **0** cảnh báo. Con số 0 đó khớp với `npm audit` 0 lỗ
hổng và `cargo-deny` xanh, nên bật xong **không** đẻ ra PR nào - đúng thời điểm để bật, trước khi
có CVE thật chứ không phải sau.

> `MUST` nhớ: trên repo này một PR bảo mật của Dependabot vẫn vướng điểm 13 của STATE (bot không
> dựng lại được nhánh). Đường đi đúng vẫn là tự mở PR làm cùng việc rồi đóng PR của bot kèm lý do.

---

## 3. Lỗi tràn số ở `days_in_solar_month`

`crates/tsulich-core/src/api/mod.rs`. Mã cũ:

```rust
fn days_in_solar_month(year: i32, month: u32) -> u32 {
    let (nam_sau, thang_sau) = if month == 12 { (year + 1, 1) } else { (year, month + 1) };
    let so_ngay = julian::from_gregorian(nam_sau, thang_sau, 1)
        - julian::from_gregorian(year, month, 1);
    u32::try_from(so_ngay).unwrap_or(30)
}
```

Ở `month_info_vietnam(i32::MAX, 12)`, phép `year + 1` tràn. **Hai bản dựng kết luận khác nhau
trên cùng một đầu vào**:

| Bản dựng | Chuyện gì xảy ra | Người gọi nhận |
| --- | --- | --- |
| debug (`cargo test`) | panic tại chỗ cộng; lớp chặn panic ở biên API nuốt | `InternalPanic` |
| release (người dùng chạy) | `overflow-checks` tắt ⇒ **cuộn vòng** sang `i32::MIN`, đi tiếp bằng số rác, `unwrap_or(30)` che mất, rồi phép kiểm dải phía sau bắt được | `SolarDateOutOfRange` |

Tức **hành vi người dùng thấy hiện đang đúng, nhưng đúng do may**: phép kiểm dải nằm **sau** phép
tràn, và con số 30 dự phòng là thứ đỡ hộ. Đổi thứ tự hai phép đó, hoặc bật `overflow-checks` cho
bản release, là lỗi nổ ra trong production. Và vì bộ test chạy bản debug còn người dùng chạy bản
release, không một ca nào có thể khẳng định hợp đồng thật.

Hợp đồng bị vi phạm là dòng của chính repo: `docs/THREAT_MODEL.md` mục 5 hứa "ngoài dải trả lỗi
tường minh, **không tính bừa**", và lớp chặn panic là **lưới cuối**, không phải đường đi thường.

**Phép sửa**: lọc tháng ngoài 1-12 ngay đầu hàm, `year.checked_add(1)?`, bỏ con số dự phòng 30,
trả `Option<u32>`, người gọi đổi `None` thành `SolarDateOutOfRange`.

**Quét rộng hơn ca này**: dò 18 mốc năm x 11 mốc tháng x 12 mốc ngày trên cả năm hàm của biên API.
Trong toàn bộ không gian đó, `month_info_vietnam(i32::MAX, 12)` là **ca duy nhất** nuốt panic. Phép
dò đó nay là test thường trực, `crates/tsulich-core/tests/bien_dai_khong_nuot_panic.rs`.

---

## 4. Họ lỗi giàn thử thứ tư: mốc khôi phục của chính bộ đột biến

Phiếu `BG-TK9WX` mục 6.1 ghi ba họ lỗi của giàn thử. Phiên này gặp họ thứ tư, và nó **không nằm
trong giàn thử mà nằm trong bộ đột biến dùng để kiểm giàn thử**.

Bộ đột biến đầu tiên của tôi chạy theo khuôn `sửa tại chỗ, chạy test, rồi git checkout --`. Nhưng
phép sửa khi đó **chưa commit**, nên `git checkout --` khôi phục về `HEAD`, tức bản **chưa sửa**.
Hậu quả dây chuyền:

- phép đột biến đầu chạy đúng trên bản đã sửa, rồi `checkout` xoá luôn phép sửa khỏi cây làm việc;
- các phép sau đột biến nhầm vào bản chưa sửa; những phép không tìm thấy chuỗi cần thay thì
  **không đột biến được gì cả**;
- mà test vẫn đỏ, vì bản chưa sửa vốn đã đỏ với giàn thử mới. Bộ đột biến in ra **"BẮT ĐƯỢC"** cho
  năm phép mà nó chưa hề áp dụng.

Một bảng kết quả toàn màu xanh, sai toàn tập, vì một lý do hoàn toàn không liên quan tới thứ đang
kiểm. Đúng họ "giàn thử tự nói dối", nhưng ở tầng trên một bậc.

> **Ba luật rút ra, nối vào mục 6.1 của phiếu trước:**
>
> 4. **`MUST` commit phép sửa TRƯỚC khi chạy bộ đột biến.** Chỉ khi đó `git checkout --` mới khôi
>    phục về bản đã sửa. Đây cũng là lý do lượt rà độc lập của phiên này được gọi **sau** khi
>    commit, và phần nhắc việc gửi cho nó nói rõ điều đó.
> 5. **Bộ đột biến `MUST` phân biệt "không áp được" với "bắt được".** Phép thay chuỗi thất bại
>    `MUST` thoát khác mã và in nhãn riêng, `MUST NOT` đi tiếp rồi để kết quả test nói hộ.
> 6. **Bộ đột biến `MUST` khẳng định cây đã thật sự đổi** (`git diff --quiet` phải SAI) trước khi
>    tin con số test. Một đột biến không đổi gì mà test đỏ là đỏ vì chuyện khác.

Bản đã sửa của bộ đột biến ghim ở `.../scratchpad/dotbien.sh` của phiên; khuôn đáng chép lại.

---

## 4b. Lượt rà độc lập: ĐẠT, và nó tìm ra ba đột biến tôi chưa nghĩ tới

PR này **không thuộc làn C** (không chạm workflow, quyền hay action mới), nên ADR-0020 không bắt
buộc `--ra-doc-lap`. Vẫn gọi một lượt, vì đây là lõi lịch và vì bài học của phiên trước là lượt rà
độc lập bắt được thứ tự rà không thấy. Gọi **sau khi commit**, đúng luật 4 ở mục 4 trên.

Kết luận **ĐẠT**, không lỗi đúng/sai nào trong phép sửa. Nó chạy **21 phép đột biến, 15 bắt, 6
sống sót**, và xác nhận cả ba lời khai "tương đương" của tôi là **thật** - lời khai về cửa
`u32::try_from` thì nó không tin mà đi đo: quét dày `[-20000, 200]` x 12 tháng cộng quét thưa toàn
dải `i32` (bước 999 983), **0 ca ngoại lệ**.

Ba phép đột biến tôi chưa nghĩ tới, cả ba đều sống sót:

| Phép | Vì sao sống sót |
| --- | --- |
| `checked_add(1)?` thành `wrapping_add(1)` | cuộn vòng cho hiệu **âm**, rồi chính cửa `u32::try_from` chặn lại, trả cùng một `None` |
| `checked_add(1)?` thành `saturating_add(1)` | y hệt, bão hoà cũng cho hiệu âm |
| làm hỏng `guarded` **đồng thời** cho `panic_guard_self_check` trả `true` cứng | đột biến **bậc hai**; mỗi nửa riêng lẻ đều bị bắt |

Hai phép đầu đổi hẳn cách tôi hiểu phép sửa của mình: cửa `u32::try_from` **không phải cửa thừa**,
nó là **lưới đỡ thứ hai cho chính `checked_add`**. Chú thích cũ của tôi nói nhẹ vai trò đó đi, đã
sửa lại trong cùng PR. Phép thứ ba là một điểm mù thật của giàn thử, nay khai thành điểm mù số 4 ở
đầu tệp giàn thử: ca `lop_chan_panic_con_song` hỏi chính `panic_guard_self_check`, tức hỏi đúng
thứ đang cần kiểm, nên nó không tự chứng được. Muốn bịt thì cần một phép kiểm lớp chặn **không**
đi qua hàm đó.

Lượt rà cũng xác nhận giàn thử không nói dối: hoàn nguyên riêng `src/api/mod.rs` về `HEAD~1` thì
đỏ đúng 2/3 ca với đúng **1** lượt gọi `InternalPanic`; cả năm hàm đều có đường đi tới `Ok`
(`day_info` 78 lượt, `lunar_to_solar` 77, `month_info` 15, `lunar_year_info` 4, `solar_term_days`
4) nên phép quét không rỗng; và nó mô phỏng được đúng điểm mù số 1 mà giàn tự khai, bằng cách
dùng `wrapping_add` trên bản debug để thay cho `+` của bản release khi tắt `overflow-checks`.

Hai phát hiện nó đề nghị **không** nhét vào PR này, đã ghi vào `logs/STATE.md` 👤 điểm **15** và
**16**: `julian::to_gregorian` trả số rác ở JDN âm (174 513 ca vòng tròn hỏng trong dải
`[-20000, 200]`, nhưng chưa chạm tới được từ biên API công khai), và sáu con số dự phòng im lặng
cùng loại trong `lunar.rs`. Điểm 15 đụng **số học của lõi** nên `MUST` chạy lại bộ dữ liệu đối
chiếu 1900-2100 trong cùng PR của nó.

---

## 5. Kết quả lượt rà sâu, từng dòng

```
tsumind-org/app-lich wf=0 cs=6 db=- ss=0 prbot=0(0) audit=0(0) gitleaks=0 tsuguard=- phieu_cu=0 nhanh_gop=0
```

| Hạng mục | Số | Xử lý |
| --- | --- | --- |
| Workflow đỏ trên `main` | 0 | - |
| Code scanning mở | 6 | mục 6, **không mục nào sửa được ở mức repo** |
| Cảnh báo Dependabot | `-` | **đã bật**, nay là 0. Mục 2 |
| Secret scanning | 0 | - |
| `npm audit` x 2 thư mục | 0 lỗ hổng | - |
| `cargo-audit` | thiếu trên máy | **không phải điểm lệch**: `LANGUAGE_SELECTION.md` điểm 3 cho "`cargo audit` **hoặc** `cargo deny`", mà `security.yml` đã chạy `cargo-deny` ghim phiên bản + checksum trên `deny.toml`. Thiếu ở đây chỉ là thiếu cho lượt quét **cục bộ** |
| `gitleaks` toàn lịch sử mọi ref | 0 phát hiện | - |
| `tsuguard` | thiếu trên máy | **vi phạm ngưỡng duy nhất**; không tự xử được, phiếu `XD-TR8NK` |
| Phiếu MỞ quá 7 ngày | 0 | - |
| Nhánh xa đã gộp chưa xoá | 0 | - |

Hai cờ `secret_scanning_non_provider_patterns` và `secret_scanning_validity_checks` ở `disabled`
là **trạng thái chấp nhận**, không phải cảnh báo cần dọn: ADR-0011 và `SECURITY_BASELINE.md` mục
11.1 thay hai tính năng trả phí đó bằng `gitleaks` ghim sha256 + coi mọi phát hiện là đã lộ.
`MUST NOT` đi bật lại rồi tưởng mình vừa siết thêm.

---

## 6. Sáu cảnh báo code scanning: không mục nào sửa được ở mức repo

Cả sáu đều do Scorecard phát, `SECURITY_BASELINE.md` mục 204 đã lường trước đúng nhóm này.

| Cảnh báo | Mức | Vì sao để nguyên |
| --- | --- | --- |
| `MaintainedID` | cao | repo dưới 90 ngày; tự khỏi theo thời gian |
| `CodeReviewID` | cao | mẫu 30 PR gần nhất chưa đủ PR có người duyệt; tự khỏi khi tích đủ |
| `CIIBestPracticesID` | thấp | tự khỏi khi huy hiệu C1 được cấp, mà C1 chờ 👤 đăng nhập |
| `BranchProtectionID` | cao | chỉ báo XD-0034: ruleset đã đạt chuẩn RQ1, phần còn lại là **trần** của ADR-0011 với một tài khoản |
| `BinaryArtifactsID` | cao | `apps/mobile/android/gradle/wrapper/gradle-wrapper.jar`. Xoá không được, đó là wrapper của Gradle |
| `FuzzingID` | vừa | xem ngay dưới |

**`FuzzingID` và chuyện fuzz, nói cho rõ để phiên sau khỏi đi nhầm:**

`LANGUAGE_SELECTION.md` mục 5.2 điểm 2 đòi fuzz cho **bộ phân tích định dạng**, và
`docs/THREAT_MODEL.md` mục 5 của repo này đã khai sẵn một giảm thiểu là "**Fuzz** bộ phân tích
định dạng bằng `cargo-fuzz`" cho tệp `.tsubak` dựng méo. Nghe như một dòng `MUST` đang bị bỏ. Đo
kỹ thì không phải, vì hai lẽ:

1. **Bộ phân tích đó chưa tồn tại.** `grep -rn tsubak crates/ apps/mobile/lib` không ra dòng mã
   nào; nhập/xuất sao lưu `.tsubak` chưa làm. Chưa có thứ để fuzz.
2. **Máy chưa fuzz được.** `cargo-fuzz` cần `nightly`; `rustup toolchain list` chỉ có
   `stable` và `1.97.1` (bản bị ghim, xem bộ nhớ máy LM). Không có `cargo-fuzz` trên `PATH`.

Bề mặt dữ liệu không tin cậy **hiện có** của lõi là **số**, không phải byte: `(i32, u32, u32)` đi
vào từ WASM, FFI và deep link. Đúng thứ cần cho bề mặt đó là phép quét biên dải tất định ở mục 3,
không phải libFuzzer. Khi `.tsubak` ra đời thì mới tới lượt `cargo-fuzz` thật, và khuôn có sẵn để
chép: `tsumind-org/tsuguard` thư mục `fuzz/` (workspace riêng, 11 target, `run.sh` chạy song song).

---

## 7. Việc nào làm được NGAY, việc nào phải chờ

Bảng ở phiếu `BG-TK9WX` mục 8 **vẫn đúng nguyên**. Cộng thêm:

| Việc | Chờ ai | Ghi chú |
| --- | --- | --- |
| Fuzz thật bằng `cargo-fuzz` | chờ `nightly` + `cargo-fuzz`, VÀ chờ `.tsubak` ra đời | mục 6 |
| Clear vi phạm `tsuguard` | chờ phiên điều phối | phiếu `XD-TR8NK` |
| `cargo-audit` cho lượt quét cục bộ | không chặn gì | `cargo-deny` trên CI đã phủ phần bắt buộc |

**Vẫn không còn phase lớn nào làm được ngay.** Bốn thứ chặn vẫn là: máy Android thật (P8), khoá ký
nhóm D-06 (P9, rồi P10), `ffmpeg` (video giới thiệu của P4), và phiếu `HD-TZ3MC` (lớp bản sắc tạm).

---

## 8. Đọc gì trước khi bắt tay

1. `AGENTS.md` mục B.4 và B.5
2. `logs/STATE.md` mục 👤
3. Phiếu `BG-TSQG3` mục 5 - 17 dòng `MUST NOT` về phần triển khai
4. Phiếu `BG-TK9WX` mục 6.1 - ba họ lỗi giàn thử, cộng mục 4 phiếu này cho họ thứ tư
5. Đầu tệp `crates/tsulich-core/tests/bien_dai_khong_nuot_panic.rs` - giàn thử khai sẵn ba giới
   hạn của chính nó, và ba đột biến không ca nào giết được cùng lý do vì sao chúng là tương đương

```bash
export JAVA_HOME="$HOME/.local/opt/jdk-21.0.13.1+2"
export PATH="$HOME/.local/opt/flutter/bin:$HOME/.cargo/bin:$PATH"
export ANDROID_HOME="$HOME/Android/Sdk"
source ~/.nvm/nvm.sh && nvm use      # trong apps/web và tools/trien-khai
```

## 9. Kết quả xử lý

Phiên đóng **15/12/2026**. **Hai PR** gộp (#27 và #28), **hai phiếu** gửi đi (`XD-TR8NK` vào hộp
thư `std-standards`, và phiếu này). Lượt triển khai sau khi gộp #27 **thành công** trên đúng commit
`d74cb76`, `https://lich.tsumind.com/` trả 200.

**Bộ quy ước lại nhích giữa phiên**, lần thứ năm tính từ hôm qua: 13.95.2 lên **13.96.0**, và nó
làm đỏ `Cổng kiểm quy ước` của PR #27 đúng như 👤 điểm 14 đã lường. Phiên này xử khác các lần
trước và đáng chép lại:

> **Đồng bộ vào THẲNG nhánh đang mở, đừng tách PR đồng bộ riêng, KHI `main` chưa nhúc nhích.**
> Bản trung tâm nhích không làm nhánh của ta tụt sau `main` - nó chỉ làm cổng đỏ, vì
> `.standards-version` ghim `ref=main` của repo trung tâm. Tách PR riêng thì sau khi PR đó gộp,
> nhánh còn lại **mới thật sự** tụt sau, và `strict_required_status_checks_policy` bắt cập nhật
> nhánh, mà cập nhật bằng API sinh commit của tài khoản máy rồi `duyet-pr.py` thoát 4 (👤 điểm 13).
> Tức tách PR là **tự tạo ra** đúng cái bẫy mình đang tránh. Ba PR đồng bộ phải chèn vào giữa ở
> phiên trước là hệ quả của việc tách, không phải của việc bộ quy ước nhích.

Khi đồng bộ `MUST` chạy lại đúng các cổng mà bản mới chạm vào, đừng tin là nó vô hại: 13.96.0 tái
cấu trúc khá sâu `check-network-egress.sh` (tách `bang_duyet`, chặn bảng thụt lề và khối mã chưa
đóng trong mục 4 của ADR), và nâng `LANGUAGE_SELECTION.md` lên v4.6.0 với một dòng `MUST` mới về
rustls hai provider. Cả hai đều đã kiểm là không áp vào repo này, có số đo, ghi ở thân commit
`chore(standards)`.
