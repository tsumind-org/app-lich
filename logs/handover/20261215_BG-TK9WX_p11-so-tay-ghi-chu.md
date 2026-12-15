# PHIẾU BÀN GIAO - P11 sổ tay ghi chú, cổng giao diện, và dọn Dependabot

- **Mã phiếu**: BG-TK9WX (mã tạm, máy này chưa có sổ phiếu)
- **Từ**: agent-tsulich (phiên P11) - **Đến**: phiên sau
- **Thời điểm**: 05:00 15/12/2026
- **Trạng thái**: HOÀN THÀNH
- **Nhánh git**: `main`, gộp qua **5 PR**: #19 tới #23. Cây sạch, không nhánh phụ nào còn mở

Phiếu trước: `BG-TSQG3`. **Mục 5 của phiếu đó - 17 dòng `MUST NOT` về phần triển khai - vẫn
nguyên giá trị, đọc sau phiếu này.**

**Một câu cho người vội**: **P11 xong**, tức phase lớn cuối cùng không bị chặn bởi ai đã khép;
mọi việc còn lại của dự án đều chờ **người** (máy Android thật, khoá ký, đăng nhập các cổng).

---

## 1. Việc đã làm xong

| PR | Việc |
| --- | --- |
| #19 | Nối cổng `check-giao-dien-app.py` vào CI **và** sửa lỗi tương phản thanh điều hướng |
| #20 | **P11**: sổ tay ghi chú mã hoá, lời nhắc người dùng tự đặt |
| #21 | Ghim `github/codeql-action` bằng SHA commit, lên v4.39.7 (thay PR Dependabot #1 và #2) |
| #22 | Đồng bộ bộ quy ước lên 13.94.0 |
| #23 | Dọn ba cảnh báo sai ở bước gắn tên miền, kèm giàn thử 11 ca |

Ngoài PR: **PR Dependabot #3 đã đóng** (TypeScript 7 chặn ở thượng nguồn), **hồ sơ C9** soạn xong
và **phiếu `WEB-TP4ZN`** đã gửi.

---

## 2. KVM đã trở lại, và đó là chuyện lớn nhất của phiên

Điểm 4 ở mục 👤 của `STATE.md` - thứ chặn mọi việc "nhìn tận mắt" từ hai phiên trước - **tự khỏi**.
ACL của `/dev/kvm` lại có `user:tsudev:rw-`, giả lập `tsulich_a36_x86_64` khởi động bình thường.

Hệ quả: phiên này làm được hai việc mà hai phiên trước phải để lại.

1. **Nhìn mắt thường mã giao diện** theo `AGENTS.md` mục B.5. Nó bắt được **bốn** lỗi mà 104 test
   Flutter không thấy (mục 4).
2. **Nhìn một lời nhắc nổ thật** - việc treo từ phiếu `BG-U3PQW`.

**Mẹo cho lời nhắc nổ theo ý muốn**, để phiên sau khỏi mò:

```bash
adb root
adb shell settings put global auto_time 0
adb shell "date 121507302026.00"          # MMDDhhmmYYYY.ss, đẩy qua mốc nhắc
adb shell am broadcast -a com.tsumind.tsulich.NHAC_VIEC \
  -n com.tsumind.tsulich/.NhacViecReceiver
adb shell dumpsys notification --noredact | grep -A3 'pkg=com.tsumind.tsulich'
adb shell settings put global auto_time 1  # MUST trả lại
```

Giả lập hay ANR `Quickstep isn't responding` dưới render phần mềm. Nó **không phải** lỗi của app;
dập bằng `adb shell am force-stop com.android.launcher3` rồi gửi `KEYCODE_BACK` tới khi
`dumpsys window | grep mCurrentFocus` không còn chữ `Application Not Responding`.

---

## 3. P11 - điểm mà phiếu trước không nêu

Phiếu `BG-U5HTN` mục 6 mô tả P11 là "thêm một nguồn mốc vào `dungMocNhac` là xong phần nhắc".
Đúng về cơ chế. Nhưng có một hệ quả không nêu, và nó là phần quan trọng nhất của cả phase:

> `NhacViec` lưu danh sách mốc ở **`SharedPreferences` thường**, mỗi mốc có `tieuDe` và `noiDung`.
> Trước P11 điều đó hoàn toàn hợp lệ: mốc chỉ có mùng 1, rằm, ngày lễ - dữ liệu lõi lịch tính ra.
> **Từ lúc ghi chú thành một nguồn mốc, chữ người dùng gõ chảy thẳng vào kho không khoá đó**, mà
> không một dòng mã nào ở kho ấy đổi.

Tức là mã hoá sổ tay rất cẩn thận rồi chép nguyên văn sang kho bên cạnh. Nên PR #20 còn phải:

- chuyển `moc_json` sang cùng lớp mã hoá (`KhoAnToan.TEP_MOC_NHAC`);
- **dọn kho cũ một lần** khi app nâng cấp - không dọn thì mốc của bản cũ nằm lại không khoá mãi
  mãi (kiểm trên máy: sau nâng cấp tệp cũ còn đúng `<map />`);
- đặt `VISIBILITY_PRIVATE` cho thông báo của mốc D2.

**Luật rút ra, đã ghi vào `docs/ARCHITECTURE.md` mục 6**: mã hoá đúng một kho là chưa đủ. **Dữ
liệu D2 chảy sang đâu thì chỗ đó cũng lên D2.** Phase sau thêm nguồn dữ liệu nào `MUST` rà lại
**đường đi** của nó, không chỉ chỗ lưu đầu tiên.

### 3.1. Vì sao tự bọc Keystore

`androidx.security:security-crypto` cũng đạt yêu cầu, nhưng nó kéo theo **Tink** (nặng so với
ngân sách APK 25 MB mỗi ABI) và Google đã **ngừng phát triển** gói đó. Phần việc cần nhỏ và đứng
yên: một khoá AES-256, hai tệp. Chi tiết và khuôn tệp: `docs/ARCHITECTURE.md` mục 11.8.

### 3.2. Ba bẫy lịch của lời nhắc lặp hằng năm

Cả ba làm lời nhắc nổ **sai ngày mà không báo lỗi gì**, nên cả ba có test riêng ở
`test/services/moc_ghi_chu_test.dart`:

1. **Giỗ ngày 30 âm** ở năm mà tháng đó chỉ có 29 ngày - lùi về 29.
2. **Tháng nhuận trùng tháng giỗ** - mốc neo luôn `lunarLeap = false`, phép tra luôn hỏi tháng
   thường.
3. **Sinh nhật 29/02** - `DateTime(2027, 2, 29)` **không** báo lỗi mà tự trôi sang 01/03.

Một lỗi thật của chính tôi ở đây, test bắt được: vòng lùi ngày viết `for ngay = ngayAm; ngay >= 29`
nên với ngày neo 12 thì điều kiện sai ngay lượt đầu và hàm trả `null` cho **mọi** giỗ không rơi
vào ngày 29 hay 30. Khuôn đúng là duyệt `[ngayAm, if (ngayAm > 29) 29]`.

---

## 4. Bốn lỗi chỉ nhìn mắt thường mới thấy

104 test Flutter xanh và cổng tĩnh 0 vi phạm **không** bắt được một cái nào trong bốn cái này.
Đây là bằng chứng cụ thể cho yêu cầu B.5 của `AGENTS.md`.

| Lỗi | Vì sao test không thấy |
| --- | --- |
| Thanh trên cắt tiêu đề thành "Tháng 12 năm 20..." | test chạy ở màn hình 1000x2600 do chính test đặt, không phải khung thật |
| Nút **Lưu** nằm lọt dưới thanh điều hướng của hệ | `MediaQuery.viewPadding` bằng 0 trong test |
| **Chấm ghi chú không bao giờ hiện** | test nạp sổ tay TRƯỚC khi dựng lưới; đời thật thì ngược lại |
| Một lượt **ANR thật** do mã hoá chạy trên luồng giao diện | test Dart không chạy mã Kotlin |

Cả bốn đã sửa, và mỗi cái có một test chặn hồi quy - trừ cái cuối, vốn là chuyện của luồng.

**Lỗi thứ ba đáng nhớ nhất**: nó không phải lỗi vẽ mà là lỗi **thứ tự**. `main.dart` nạp sổ tay
sau khung hình đầu để giữ ngân sách khởi động nguội, nên lưới gần như **luôn** được dựng trước khi
sổ tay có dữ liệu. Test cũ dựng theo thứ tự thuận nên xanh vĩnh viễn. Test mới dựng lưới trước
rồi mới `nap()`.

---

## 5. Dependabot trên repo này: đường đi đúng

**`@dependabot rebase` không hoạt động.** Gửi 14/12/2026, sau nhiều giờ không được xử lý.

Mà ruleset bật `strict_required_status_checks_policy`, nên PR cũ `MUST` cập nhật nhánh trước khi
gộp. Cập nhật bằng `gh api -X PUT .../update-branch` thì sinh một commit merge của **tài khoản
máy** chứ không phải của bot, và `duyet-pr.py` thoát **4** - **đúng**, vì rào chắn
"PR Dependabot chỉ được có commit đã ký của bot" là thứ chặn người ngoài nhét mã vào một PR trông
như của bot. `MUST NOT` lách bằng `--admin`.

**Đường đi đúng**: mở PR của chính mình làm cùng việc, rồi **đóng PR của bot kèm lý do**.

### 5.1. Lượt rà độc lập lật ngược bản chất PR #21

Dependabot đề nghị bump SHA `89716f1c` lên `819595899d`. Lượt rà độc lập phát hiện:
**`89716f1c` không phải một commit.** Nó là **đối tượng thẻ chú giải** của nhãn `v4`, và deref ra
đúng commit `819595899d` - tức **chính bản v4.39.6** mà bot đề nghị. Workflow đã chạy v4.39.6 từ
trước; đề nghị của bot không đổi một dòng mã chạy nào.

Nên PR #21 làm hai việc khác: ghim bằng **SHA của commit** (thẻ cũ nay mồ côi, khó truy), và nâng
thẳng lên **v4.39.7** - bản ra ngày 14/12, sau khi bot mở PR.

**Luật rút ra**: SHA trong một PR bump `uses:` `MUST` được kiểm xem nó là **commit** hay **thẻ**.
`gh api repos/<r>/commits/<sha>` trả 422 là dấu hiệu nó không phải commit.

### 5.2. TypeScript 7 chặn ở thượng nguồn

PR #3 **đã đóng**. `@astrojs/check@0.9.12` - bản **mới nhất** trên npm - khai
`peerDependencies: { typescript: "^5.0.0 || ^6.0.0" }`. `npm ci` chết ngay ở bước cài, trước cả
khi chạm `astro check`. Dựng lại tại chỗ bằng một worktree trên đúng nhánh đó, kết quả y như CI.

`--force` và `--legacy-peer-deps` đều `MUST NOT` dùng: đó là bảo npm bỏ qua một ràng buộc thượng
nguồn đặt ra có lý do, đổi lấy một bộ kiểm kiểu chạy trên phiên bản nó chưa từng được thử.

Mở lại khi `@astrojs/check` nới dải peer sang `^7`; Dependabot sẽ tự mở PR mới.

---

## 6. Giàn thử bước gắn tên miền, và một bài học về giàn thử

PR #23 dọn ba cảnh báo sai ở `logs/STATE.md` mục 👤 điểm 9, và kèm
`scripts/thu-buoc-ten-mien.py` - **19 ca**, đã nối vào CI.

Giàn thử trích đúng đoạn `run:` ra khỏi YAML, thay `curl` bằng bản giả **tách theo CẢ endpoint
LẪN phương thức** (endpoint `/domains` bị chạm **bốn** lượt trên đường tên miền chưa gắn), rồi soi
từng dòng ra. Mọi ca còn khẳng định **bước thoát 0** - nó `MUST` không bao giờ làm đỏ lượt chạy.

**Bài học, và nó đáng hơn cả phép sửa**: bản đầu có 9 ca, chạy trên mã chưa sửa thì trượt đúng 3
ca, trông rất thuyết phục. Lượt rà độc lập đột biến mã bằng cách **bỏ điều kiện
`TT_HIEN = active`** khỏi nhánh im lặng mới - tức cho nó dập cảnh báo cho **mọi** trạng thái, đúng
kiểu hỏng của dòng `MUST NOT` 15 - và giàn thử **vẫn xanh**.

Nguyên nhân: không ca nào có **đồng thời** "đã có bản ghi DNS nhưng sai" và "tên miền không
active". Nguyên nhân gốc sâu hơn: phép khẳng định **quá rộng** - soi `::warning::` chung, trong
khi dòng `::warning::Chưa gắn xong` ở cuối bước luôn in ra, nên nó xanh ở cả hai phía của đột biến.

> **`MUST` nhắm phép khẳng định vào ĐÚNG dòng mà nhánh đang thử sinh ra, không vào một dấu hiệu
> chung chung cũng xuất hiện ở nhánh khác.** Một giàn thử xanh cả hai phía của đột biến là đồ
> trang trí, và nó còn nguy hiểm hơn không có vì nó tạo cảm giác đã kiểm.

### 6.1. Ba lượt rà, ba đợt lỗ, và một khuôn để không phải học lại

Giàn thử đi từ 9 ca lên **19 ca** qua **ba** lượt rà độc lập. Mỗi lượt đều tìm ra lỗ mà lượt
trước không thấy, nên con số cuối không quan trọng bằng **cách** tìm ra chúng.

| Lượt | Lỗ tìm được | Họ lỗi |
| --- | --- | --- |
| 1 | bỏ điều kiện `TT_HIEN = active` mà 9 ca vẫn xanh | **khẳng định quá rộng** |
| 2 | bốn phép sống sót: `\|\| true` của ống jq, chặn `active` trong `huong_dan_cname`, `phong_bi_ok` ở lượt đọc trạng thái, điều kiện `proxied` | **thiếu ca cho một nhánh** |
| 2 | chính giàn thử: kịch bản thiếu khoá hoá trang thành ca xấu hợp lệ; lượt gọi thừa bị kẹp im lặng | **giàn thử tự nói dối** |
| 3 | sáu phép nữa: ba phép `select(.name == ...)`, thân POST dùng tên con, bỏ `ttl: 1` | **không soi được THÂN gửi đi** |
| 3 | vế chuẩn hoá `ascii_downcase \| rtrimstr(".")` chưa có ca canh | **thiếu ca cho một VẾ của một phép so** |

Rút ra ba luật, theo thứ tự hay bị quên:

1. **Mỗi VẾ của một phép so `MUST` có một ca canh riêng.** Phép đối chiếu bản ghi có bốn vế
   (`type`, tên đã chuẩn hoá, `content`, `proxied`); hai lượt rà đầu bổ ca cho hai vế, và cả hai
   lần vế còn lại vẫn im lặng cho tới lượt sau. Đếm vế trước, rồi mới viết ca.
2. **Giàn thử `MUST` soi được cả thứ nó GỬI ĐI, không chỉ thứ nó in ra.** Bản giả chỉ nhìn
   phương thức và URL thì mọi đột biến vào thân yêu cầu đều trượt qua, mà thân yêu cầu lại là
   chỗ `MUST NOT` 16 nói tới.
3. **Giàn thử `MUST` khai giới hạn của chính nó.** Có thứ mô phỏng không thấy được -
   `--fail-with-body` là một - và cách trung thực là viết ra, không phải im lặng rồi để người
   sau tưởng đã phủ hết.

---

## 7. Trạng thái phase

| Phase | Trạng thái |
| --- | --- |
| P0-P3, P4c, P5, P6, P7, **P11** | ✅ xong |
| **P4** | 🔸 còn **video giới thiệu 30-90 giây**, chặn vì máy không có `ffmpeg` |
| **P8** | ⛔ chờ **máy Android thật** cắm USB. Giả lập nay chạy lại được nhưng không thay được máy thật cho `arm64-v8a`/`armeabi-v7a` và cho số đo ngân sách bản release |
| **P9** | 🔸 phần website XONG; phần ký + đóng gói chờ **khoá ký** (nhóm D-06) |
| P10 | 🔸 hồ sơ đã soạn **và đã cập nhật theo P11**; nộp chặn sau P9 |

Huy hiệu: **C1** soạn xong chờ 👤 nộp, **C2** đã bật, **C3** chờ khoá ký, **C8** đã soạn,
**C9 phần repo xong** chờ phiên điều phối xác minh và nộp sitemap.

---

## 8. Việc nào làm được NGAY, việc nào phải chờ

| Việc | Chờ ai | Ghi chú |
| --- | --- | --- |
| **Video giới thiệu** | chờ `ffmpeg` trên máy | quay bằng `adb shell screenrecord` được, chuyển định dạng thì không |
| Xoá lớp bản sắc tạm | chờ phiếu `HD-TZ3MC` | `grep -c tsulich .standards/tokens/products.css`; 15/12 vẫn **0** |
| **P8** đo trên máy thật | chờ máy Android cắm USB | chặn toàn bộ P8 |
| **P9** phần ký | chờ khoá ký (nhóm D-06) | ngoài phạm vi agent |
| Nộp C1 | chờ 👤 đăng nhập bestpractices.dev | hồ sơ đã soạn xong |
| C9 phần xác minh + nộp sitemap | chờ phiên điều phối | phiếu `WEB-TP4ZN` đã gửi |
| Đổi mã phiếu tạm sang mã chính thức | chờ máy có `tsu-phieu` | nay **12** phiếu mã tạm |
| Ghi AKB cho các sự cố | chờ máy có `akb` | danh sách ở mục 9 |

**Không còn phase lớn nào làm được ngay.** Mọi việc còn lại đều chờ người hoặc chờ công cụ.

---

## 9. Đáng ghi AKB khi máy có `akb`

Cộng vào danh sách ở phiếu `BG-U5HTN` mục 7:

- `lesson`: **dữ liệu D2 chảy sang đâu thì chỗ đó cũng lên D2** - mã hoá chỗ lưu đầu tiên là chưa
  đủ, phải rà cả đường đi.
- `lesson`: **giàn thử xanh cả hai phía của một đột biến là đồ trang trí** - phép khẳng định
  `MUST` nhắm vào đúng dòng mà nhánh đang thử sinh ra.
- `lesson`: SHA trong PR bump `uses:` có thể là **đối tượng thẻ** chứ không phải commit;
  `gh api repos/<r>/commits/<sha>` trả 422 là dấu hiệu.
- `lesson`: `@dependabot rebase` không phải lúc nào cũng được xử lý; đường đi đúng là tự mở PR rồi
  đóng PR của bot, `MUST NOT` lách rào chắn bằng `--admin`.
- `lesson`: Flutter `RadioListTile` `groupValue`/`onChanged` đã ngừng dùng sau 3.32, phải bọc
  `RadioGroup` - cổng `analyze --fatal-infos` làm đỏ ngay.
- `lesson`: `Column` có `Expanded` + `MainAxisSize.min` đặt vào `Stack` là ràng buộc chiều cao đổi
  kiểu; dùng `Row` cạnh nội dung sẵn có thì an toàn hơn.

---

## 10. Đọc gì trước khi bắt tay

1. `AGENTS.md` mục B.4 và B.5
2. `logs/STATE.md` - mục 👤 (13 điểm; điểm 12 và 13 là mới)
3. Phiếu `BG-TSQG3` mục 5 - **17 dòng `MUST NOT`** về phần triển khai, vẫn nguyên giá trị
4. `docs/ARCHITECTURE.md` mục **11.8** trước khi đụng sổ tay hay kho mã hoá

```bash
export JAVA_HOME="$HOME/.local/opt/jdk-21.0.13.1+2"
export PATH="$HOME/.local/opt/flutter/bin:$HOME/.cargo/bin:$PATH"
export ANDROID_HOME="$HOME/Android/Sdk"
source ~/.nvm/nvm.sh && nvm use      # trong apps/web và tools/trien-khai
```

## 11. Kết quả xử lý

Phiên đóng **15/12/2026**. Năm PR gộp (#19 tới #23), một PR Dependabot đóng kèm lý do, một phiếu
`WEB` gửi đi.

Ba PR chạm workflow đều qua rào chắn làn C của ADR-0020 với một lượt rà độc lập thật bằng subagent
opus. **Cả ba lượt rà đều bắt được thứ tôi không tự thấy**, nên ghi lại cả ba:

| PR | Lượt rà độc lập bắt được gì |
| --- | --- |
| #19 | `apps/web/public/giao-dien.js` bị bỏ sót khỏi danh sách quét của cổng. Và nó **đo thật** bằng ba phép đột biến để chứng minh test đo tương phản đỏ được khi mã sai |
| #21 | SHA cũ **không phải commit** mà là đối tượng thẻ deref về chính SHA đích - tức PR không hề là một bump như cả bot lẫn tôi đều tưởng |
| #23 | Giàn thử **không canh được chính cái nó sinh ra để canh**: đột biến bỏ điều kiện `TT_HIEN = active` mà 9 ca vẫn xanh |
| #22 | Không bắt lỗi nào, nhưng nó không tin manifest tự khai mà **clone độc lập repo bộ quy ước rồi so từng byte** 247 tệp |
| #24 | Mô tả PR khai "app có đúng một `SnackBar`", thực tế có **hai** - cái thứ hai do chính PR #20 vừa thêm. Kết luận không đổi, nhưng một con số sai trong mô tả sẽ được đọc lại như sự thật |
| #23 (ba lượt) | Xem mục 6.1. Lượt cuối còn đo được rằng bỏ `set -o pipefail` là **đột biến tương đương** chứ không phải lỗ, tức nó phân biệt được "giàn thử mù" với "không có gì để thấy" |

**Bộ quy ước nhích BỐN lần trong một phiên** (13.92.0, 13.94.0, 13.95.0, 13.95.2), mỗi lần làm
đỏ mọi PR đang mở và một lần chặn cả lượt triển khai production. Ba PR đồng bộ phải chèn vào
giữa. Phiên sau nên chạy `./scripts/sync-standards.sh --check` **ở đầu phiên** và trước mỗi lượt
gộp, thay vì để nó làm đỏ giữa chừng.
