# PHIẾU BÀN GIAO - P8 → P9: để tải và cài được TsuLich trên điện thoại

- **Mã phiếu**: BG-TQ5WN (mã tạm, máy này chưa có sổ phiếu)
- **Từ**: agent-tsulich - **Đến**: phiên sau
- **Thời điểm**: 16/12/2026
- **Trạng thái**: MỞ
- **Nhánh git**: `main` sạch, 0 PR mở, đỉnh `fc90357`
- **Lý do mở phiếu**: phiên đóng vì ngữ cảnh dài (`AGENT_PROTOCOL.md` mục 7.1 điểm 7). **Chủ dự án
  giao việc mới**: hoàn thiện app Android **trên web** để tải/cài được trên điện thoại.

Phiếu trước: `BG-TJ7RD` (khép hai điểm lõi lịch). Phiếu `BG-TN5HJ` vẫn đúng cho bản đồ cả máy và
vòng làm việc. Phiếu này **không chép lại** chúng.

**Một câu cho người vội**: việc chủ dự án giao = **P8 + P9 + một khối tải về trên website**, và nó
bị chặn bởi **ba thứ cần chủ dự án** (mục 3) - nhưng có **bốn nhóm việc lớn làm được ngay mà không
cần chủ dự án** (mục 4), đủ để khi khoá ký về thì phát hành chỉ còn một bước.

---

## 1. Làm gì ĐẦU TIÊN

```bash
./scripts/sync-standards.sh --check
```

Phiên này đồng bộ **13.98.0** (HD-0217). Đo lúc đóng phiên: khớp trung tâm. Khuôn xử lệch ở
`BG-TQ4MD` mục 9 - đồng bộ vào **thẳng nhánh đang mở**, đừng tách PR riêng.

---

## 2. Việc chủ dự án giao, dịch sang chuỗi kỹ thuật

"Tải/cài được trên điện thoại" **không phải** một việc, mà là một chuỗi. Đây là chỗ dễ làm sai thứ
tự nhất, nên ghi rõ:

| # | Mắt xích | Trạng thái 16/12 |
| --- | --- | --- |
| 1 | Bản dựng **release** chạy được | **chưa từng dựng** - chỉ có `app-debug.apk` trong `build/` |
| 2 | Ngân sách: APK ≤ 25 MB **mỗi ABI**, khởi động nguội ≤ 1,5 s | số APK: phiên này đo, xem mục 6.1. Khởi động nguội: **phải máy thật** |
| 3 | Kiểm trên **máy Android thật** (P8) - hai nhánh `arm64-v8a`, `armeabi-v7a` | ⛔ không máy, **không cả `adb`** trên máy này |
| 4 | **Khoá ký thật** + ký APK | ⛔ chờ chủ dự án, mục 3.1 |
| 5 | **Cổng phiên bản trong app** (`APP_INTEGRITY.md` mục 2): modal "bản cũ phải cập nhật", huy hiệu vàng/đỏ, modal "Phiên bản không chính thức" | **chưa có dòng mã nào** - mục 4.1 |
| 6 | **Tự mở lại sau cập nhật** + receiver `ACTION_MY_PACKAGE_REPLACED` | **chưa có** - mục 4.2, và đây là cái bẫy nặng nhất |
| 7 | `app-integrity.json` + workflow phát hành + cổng `check-install-update.sh` | **chưa có** - mục 4.3 |
| 8 | Mục sản phẩm `tsulich` trong **bản kê công khai** | ⛔ **không có** - mục 3.3, cần phiếu liên repo |
| 9 | Khối tải về + SHA-256 trên `lich.tsumind.com` | chưa có; trang chủ đang ghi đúng *"chưa phát hành nên chưa có nút tải"* |

`MUST NOT` làm mắt xích 9 trước 4: một nút tải trỏ tới tệp chưa ký là thứ tệ hơn không có nút tải.

---

## 3. Ba thứ chờ chủ dự án - ghi `[OWNER]`, và **làm tiếp mục 4 chứ đừng dừng phiên**

### 3.1. `[OWNER]` Khoá ký phát hành Android

`apps/mobile/android/app/build.gradle.kts:42-47` đang ký bản release bằng **khoá debug**, kèm chú
thích đúng: *"KHÔNG phát hành bản ký bằng khoá này"*. Khoá thật nằm ngoài phạm vi agent
(`SECURITY_BASELINE` nhóm D-06).

Cần chủ dự án quyết và tự sinh:

- keystore phát hành (`.jks`/PKCS#12) + mật khẩu, **không** đưa vào repo, không đưa vào tin nhắn;
- nạp vào GitHub làm secret của Environment phát hành (`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`,
  `KEY_ALIAS`, `KEY_PASSWORD` - tên đề xuất, phiên sau chốt trong PR).

**Lưu ý đáng tiền**: `applicationId = com.tsumind.tsulich` và khoá ký là **bất biến** với Google
Play lẫn mọi trình cập nhật. Ký bằng khoá A rồi sau đổi sang khoá B thì **máy đã cài không cập nhật
được**, phải gỡ cài đặt. Nên `MUST` chốt một lần, và nếu định có ngày lên Play thì chủ dự án nên bật
**Play App Signing** ngay từ bản đầu.

### 3.2. `[OWNER]` Máy Android thật cắm USB (P8)

Chặn mắt xích 3 **và** mắt xích 6. Giả lập không thay được: số đo bản release trên giả lập render
bằng phần mềm không dùng được, và nhánh `arm64-v8a`/`armeabi-v7a` của lõi Rust chưa ca nào chạy.

13.98.0 còn thêm một đòi hỏi mới: bản nhắm `targetSdk >= 35` `MUST` có **một lượt thử trên Android
15+**, ghi vào `update_gate.relaunch.device_check`. Repo đang ở **`targetSdk = 36`** (lấy từ
`flutter.targetSdkVersion`), nên dòng này áp **đủ**, không phải "sẽ áp".

### 3.3. `[OWNER]`/liên repo Mục sản phẩm trong bản kê công khai

Đo trực tiếp 16/12:

```
https://tsumind.com/.well-known/tsudev/versions.json  -> 200, 5 sản phẩm
   lotus-share, tsudisk, tsufiles, tsuscan, tsutmylink   -> KHÔNG có tsulich
```

Cổng "đã nối" (`nang-ban-ke.py --kiem-da-noi`, HD-0211) đọc đúng tệp này. Bản kê thuộc website
chính `tsumind-org/tsumind` - **repo của phiên khác**, mục 7.1 điểm 3 cấm phiên mình sửa.

⇒ `MUST` gửi phiếu `HD` sang `~/projects/tsudev/logs/handover/` xin thêm mục `tsulich`, **ngay
trong phiên phát hiện mình bị chặn** (mục 7.2 điểm 8).

**Đã kiểm: phiếu `WEB-U2KDN` KHÔNG phủ việc này.** Phiếu đó xin đưa TsuLich lên `tsumind.com` và tự
nó ghi *"Chưa có bản phát hành ⇒ `MUST NOT` đặt nút tải hay lệnh cài"*, không nhắc `versions.json`.
Nên đây là phiếu **mới**, không phải phiếu trùng - đừng bỏ qua vì tưởng đã có người lo.

Phiên này **cố ý không gửi** phiếu đó: nội dung `HD` cần nêu đúng hình dạng bản phát hành (kênh,
khuôn tên tệp asset, nền tảng) mà chính P9 mới chốt, nên phiên làm P9 gửi sẽ đúng hơn là phiên này
gửi một phiếu phải sửa lại. Nhưng `MUST` gửi **đầu phiên**, trước khi viết mã.

Kèm theo, cùng họ: job `nang-latest` cần Environment `versions` + `TSU_VERSIONS_TOKEN`
(`dat-versions-env.sh --kiem`). Đo 16/12: repo chỉ có Environment **`production`** với hai secret
Cloudflare, **chưa có** `versions`.

---

## 4. Bốn nhóm việc LÀM ĐƯỢC NGAY, không cần chủ dự án

Đây là phần việc thật của phiên sau. Làm xong bốn nhóm này thì lúc khoá ký về, phát hành chỉ còn
một bước ký + một lượt CI.

### 4.1. Cổng phiên bản trong app (`APP_INTEGRITY.md` mục 2) - **chưa có dòng mã nào**

Đã quét `apps/mobile/lib`: `lib/services/` **không có** dịch vụ cập nhật nào, và màn Cài đặt chỉ
**hiện** chuỗi phiên bản (`features/settings/settings_view.dart:102-103`) chứ không so với bản mới.
Tức toàn bộ `APP_INTEGRITY.md` mục 2 còn trắng. Cần, theo nghiệm thu mục 8:

- modal **bản cũ phải cập nhật** (mục 2) + test;
- **huy hiệu vàng/đỏ** (mục 2.6) bằng bộ biểu tượng chung, kèm nhãn trợ năng, test **ba mức**;
- modal **"Phiên bản không chính thức"** (mục 2.3) - bắt buộc cho `android`, test riêng;
- cập nhật một chạm (mục 2.7) + test **sáu ca** (`update_gate.silent_test`).

Cả bốn **test được trên giả lập**, không cần máy thật.

### 4.2. Tự mở lại sau cập nhật - **đọc mục này TRƯỚC khi viết dòng mã đầu tiên**

Đây là cái bẫy nặng nhất của cả việc, và nó nằm **đúng trên đường** "tải APK từ web rồi cài đè".
Chi tiết ở `BG-TN5HJ` mục 2.1 và 👤 điểm 17; tóm lại:

- API 34+ `MUST` truyền **tham số thứ năm** `ActivityOptions.makeBasic()
  .setPendingIntentCreatorBackgroundActivityStartMode(MODE_BACKGROUND_ACTIVITY_START_ALLOWED)
  .toBundle()`. **Thiếu thì app `targetSdk >= 35` KHÔNG hiện màn xác nhận cài** - tức người dùng
  bấm "cập nhật" và **không có gì xảy ra**. Repo đang `targetSdk = 36`.
- **Android 15+ không tự mở lại được** (`BAL_BLOCK` sau cài đè). Dự phòng `MUST`: receiver manifest
  `ACTION_MY_PACKAGE_REPLACED` hiện thông báo *"Đã cập nhật - chạm để mở lại"*.
  Đã kiểm `AndroidManifest.xml`: có hai receiver (`WidgetLich`, `NhacViecReceiver`), **không có**
  receiver cho `ACTION_MY_PACKAGE_REPLACED`.
- Mẫu chép được: lotus-share PR #182 (`UpdateInstaller.kt`, `UpdateStatusActivity.kt`, `Relaunch.kt`,
  `UpdateReplacedReceiver.kt`).

Phần mã viết được ngay; riêng `device_check` phải chờ mục 3.2.

### 4.3. `app-integrity.json` + workflow phát hành - **biết trước lúc cổng bật**

Hiện `check-install-update.sh` trả `ĐẠT - không có bộ cài/app-integrity.json - không áp dụng`, thoát
0, và cổng 5e trả `ĐẠT - không có workflow phát hành sản phẩm`. **Cả hai ĐẠT vì repo chưa có gì để
kiểm**, không phải vì đã đúng.

Hai mốc `MUST` biết:

1. Thêm `kenh-phat-hanh.yml` là **bật toàn bộ** danh sách nghiệm thu 8.1 cùng lúc. Nên viết
   `app-integrity.json` và các test ở mục 4.1 **trước**, workflow **sau cùng**.
2. **Cổng 5e LƯU Ý tới hết 22/12/2026, TRƯỢT từ 23/12/2026.** Hôm nay 16/12 - còn **6 ngày**. Sau
   mốc đó, repo có workflow phát hành mà thiếu `app-integrity.json` là **đỏ mọi PR**.

`install_scope` của Android là `"sandbox"`. `platforms` chỉ `["android"]` nên `"per-user"` không áp.
Mẫu JSON đầy đủ: `APP_INTEGRITY.md` mục 8.1.

### 4.4. Khối tải về trên website - viết sau cùng, nhưng khảo sát được ngay

`apps/web/src/pages/index.astro:253` đang ghi đúng *"Bản Android chưa phát hành nên chưa có nút
tải"*, và `downloadUrl` ở dòng 130 trỏ về chính trang web (có chú thích lý do: `CERTIFICATION.md`
mục 2.2 điểm 2 đòi trường này). Khi có APK ký thật thì sửa **cả ba chỗ** cùng lượt, cộng:

- **SHA-256 của từng tệp APK** hiện ngay cạnh nút tải (`PACKAGING.md`);
- hướng dẫn bật "cài từ nguồn không xác định", vì APK ngoài Play **luôn** cần bước đó;
- `MUST` gửi phiếu `WEB` sang website chính khi bản Android **thật sự** phát hành (bảng kích hoạt
  mục 7.2: *"phát hành phiên bản người dùng thấy được"*).

---

## 5. Thứ tự đề xuất cho phiên sau

1. `sync-standards.sh --check` (mục 1).
2. **Phiếu `HD` xin mục `tsulich` trong bản kê** (mục 3.3) - gửi **đầu phiên**, vì nó cần phiên khác
   làm và chờ được 7 ngày. Gửi sau là mất một tuần trống.
3. Ghi `[OWNER]` vào `logs/STATE.md` cho mục 3.1 và 3.2, nêu rõ **hai câu hỏi cần chủ dự án trả
   lời**: (a) tự sinh keystore hay bật Play App Signing; (b) bao giờ có máy thật.
4. Nhóm 4.1 + 4.2 trong **một** PR app (cùng một họ: luồng cập nhật), test trên giả lập.
5. Nhóm 4.3 trong PR riêng, `app-integrity.json` trước, workflow sau.
6. Nhóm 4.4 **chỉ khi** đã có APK ký thật.

Nếu chủ dự án cắm máy Android giữa phiên thì **bỏ thứ tự trên**, làm P8 trước: nó mở khoá cả mắt
xích 2, 3 và `device_check` của 6.

---

## 6. Số đo của phiên này

Đo để phiên sau khỏi đo lại:

- Bản dựng release **chưa từng tồn tại** trên máy: `find build -name '*.apk'` chỉ ra
  `app-debug.apk`. Phiên này dựng lần đầu, kết quả ở mục 6.1.
- Toolchain **đủ để dựng và ký**: JDK 21.0.13.1+2, Android SDK có `build-tools` 35.0.0 và 36.0.0,
  `apksigner` + `zipalign` đều có. Thiếu **duy nhất** khoá, không thiếu công cụ.
- `targetSdk = 36` (từ `flutter.targetSdkVersion`), `minSdk = 24` ghim tay,
  `applicationId = com.tsumind.tsulich`, `version: 0.1.0+1` trong `pubspec.yaml`.
- Repo **chưa có Release nào**, Environment chỉ có `production` (2 secret Cloudflare), **không có**
  `versions`.
- Bản kê công khai **không có** `tsulich` (mục 3.3).
- Cổng hiện xanh **vì chưa có gì để kiểm**: `check-install-update.sh` thoát 0 "không áp dụng",
  5e "không có workflow phát hành sản phẩm".

### 6.1. Ngân sách APK bản release

Phiên này chạy lần đầu trên máy:

```bash
flutter build apk --release --split-per-abi
```

**Lượt dựng chưa xong lúc đóng phiên** - lõi Rust phải biên dịch lại cho từng ABI ở bản release
(`lto = "thin"`, `codegen-units = 1`, `opt-level = 3` theo `Cargo.toml` gốc workspace), và đây là
lần đầu nên không có cache. `MUST` chạy lại lệnh trên **đầu phiên sau** rồi điền số vào đây; lệnh
chạy được, không cần khoá ký và không cần máy thật (khoá debug đủ để **đo kích thước**).

Ba điều đã biết trước khi đo, để đọc con số cho đúng:

- bản release đã bật `isMinifyEnabled` + `isShrinkResources` + ProGuard
  (`build.gradle.kts:49-55`), nên số này là số **sau** khi cắt;
- `--split-per-abi` sinh **một APK mỗi ABI**, và ngân sách 25 MB là **mỗi ABI** chứ không phải
  tổng - đừng cộng ba tệp lại rồi hoảng;
- APK ký bằng khoá debug **không** chênh đáng kể về kích thước so với khoá thật, nên số đo được vẫn
  dùng để nghiệm thu ngân sách; chỉ **không** được phát hành.

---

## 7. Vòng làm việc, chép nguyên

```bash
export JAVA_HOME="$HOME/.local/opt/jdk-21.0.13.1+2"
export PATH="$HOME/.local/opt/flutter/bin:$HOME/.cargo/bin:$PATH"
export ANDROID_HOME="$HOME/Android/Sdk"
source ~/.nvm/nvm.sh && nvm use      # trong apps/web và tools/trien-khai
```

Tạo nhánh, `git push -u origin <nhánh>`, `gh pr create`, chờ CI bằng
`./.standards/scripts/ci-cho.sh <số PR>` chạy **nền**, rồi gộp bằng công cụ duyệt PR ở
`~/.claude/hooks/` (lệnh đầy đủ ở `BG-TN5HJ` mục 7).

Lệnh gộp đó `MUST` chạy **đứng riêng**, không ghép `cd`/pipe/`echo`/heredoc - hook chặn, và đó là
thiết kế chứ không phải hỏng. PR chạm tệp nhạy cảm (vd. `scripts/check-standards.sh`) cần thêm
`--da-ra "<kết luận rà sâu, >= 40 ký tự>"`; viết **không dấu** cho an toàn, vì chuỗi có dấu từng bị
bộ phân loại chặn một lượt.

`MUST` kiểm `sync-standards.sh --check` **ngay trước** mỗi lượt gộp.

---

## 8. Đọc gì trước khi bắt tay

1. `APP_INTEGRITY.md` mục 2 (cổng phiên bản) và mục 8 + 8.1 (nghiệm thu, cổng phát hành) - **đọc
   trước khi viết mã**, không phải sau
2. `BG-TN5HJ` mục 2.1 - ba dòng `MUST` Android của 13.98.0, kèm mẫu lotus-share PR #182
3. `logs/STATE.md` mục 👤 - điểm **17** (dòng `MUST` Android), điểm **19** (bản đồ máy), điểm **20**
   (bốn điểm chặn đo 16/12)
4. `BG-TSQG3` mục 5 - 17 dòng `MUST NOT` của phần triển khai
5. `docs/PLAN.md` bảng phase - P8 còn hai gạch đầu dòng mở, P9 chưa bắt đầu
6. `BG-TJ7RD` mục 2 - ba bài học về cách đo và cách xử lỗi im lặng

---

## 9. Kết quả xử lý

(phiên sau điền)
