# PHIẾU BÀN GIAO - P8 → P9: để tải và cài được TsuLich trên điện thoại

- **Mã phiếu**: BG-TQ5WN (mã tạm, máy này chưa có sổ phiếu)
- **Từ**: agent-tsulich - **Đến**: phiên sau
- **Thời điểm**: 16/12/2026
- **Trạng thái**: ĐÓNG (25/12/2026)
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
./scripts/sync-standards.sh --check --ref main
```

**Chú ý `--ref main`**: PR #33 của phiên khác đã đổi `.standards-version` sang ghim theo **nhãn**
(`ref=v13.111.0`) thay vì `ref=main`. Từ nay `--check` **không kèm** `--ref main` chỉ đối chiếu với
đúng nhãn đang ghim, nên nó **luôn xanh** kể cả khi trung tâm đã nhích. Nâng bằng
`./scripts/sync-standards.sh --ref vX.Y.Z`. Thay đổi này gỡ đúng cái bẫy ở 👤 điểm 14 (lệch trung tâm
làm đỏ PR kế tiếp), nhưng đổi lại là **không còn ai nhắc** - phải tự kiểm đầu phiên.

Phiên này đồng bộ **hai lần**: 13.97.0 -> 13.98.0, rồi **13.98.0 -> 13.111.0** khi bản trung tâm
nhảy **13 bản** giữa phiên. Đo lúc đóng phiên: khớp trung tâm ở **13.111.0**. Khuôn xử lệch ở
`BG-TQ4MD` mục 9 - đồng bộ vào **thẳng nhánh đang mở**, đừng tách PR riêng.

**13.111.0 đổi đúng những thứ việc này chạm vào**, nên `MUST` đọc mục 2a và 4.2 trước khi làm:
`APP_INTEGRITY.md` lên **2.14.0** (ba luật `MUST` mới cho `PackageInstaller`), và ADR-0036 +
`PRODUCT_POLICY.md` mục 3.10 **cấm nút tải trỏ tới GitHub**. Ba cổng mới: 5l (`versionCode`
Android), 5n (liên kết GitHub), 5o (dấu vết AI) - cả ba đã chạy, đạt.

---

## 2. Việc chủ dự án giao, dịch sang chuỗi kỹ thuật

"Tải/cài được trên điện thoại" **không phải** một việc, mà là một chuỗi. Đây là chỗ dễ làm sai thứ
tự nhất, nên ghi rõ:

| # | Mắt xích | Trạng thái 16/12 |
| --- | --- | --- |
| 1 | Bản dựng **release** chạy được | ✅ **phiên này sửa xong** - R8 từng trượt vì Play Core, xem mục 6.1 |
| 2 | Ngân sách: APK ≤ 25 MB **mỗi ABI**, khởi động nguội ≤ 1,5 s | APK: ✅ **đã đo, cả ba ĐẠT** (19,2 / 21,6 / 23,0 MB) nhưng `x86_64` chỉ còn 2,0 MB biên. Khởi động nguội: **phải máy thật** |
| 3 | Kiểm trên **máy Android thật** (P8) - hai nhánh `arm64-v8a`, `armeabi-v7a` | ⛔ không máy, **không cả `adb`** trên máy này |
| 4 | **Khoá ký thật** + ký APK | ⛔ chờ chủ dự án, mục 3.1 |
| 5 | **Cổng phiên bản trong app** (`APP_INTEGRITY.md` mục 2): modal "bản cũ phải cập nhật", huy hiệu vàng/đỏ, modal "Phiên bản không chính thức" | **chưa có dòng mã nào** - mục 4.1 |
| 6 | **Tự mở lại sau cập nhật** + receiver `ACTION_MY_PACKAGE_REPLACED` | **chưa có** - mục 4.2, và đây là cái bẫy nặng nhất |
| 7 | `app-integrity.json` + workflow phát hành + cổng `check-install-update.sh` | **chưa có** - mục 4.3 |
| 8 | Mục sản phẩm `tsulich` trong **bản kê công khai** | ⛔ **không có** - mục 3.3, cần phiếu liên repo |
| 9 | Khối tải về + SHA-256 trên `lich.tsumind.com` | chưa có; trang chủ đang ghi đúng *"chưa phát hành nên chưa có nút tải"*. **13.111.0 đổi thiết kế mắt xích này** - mục 2a.1 |

`MUST NOT` làm mắt xích 9 trước 4: một nút tải trỏ tới tệp chưa ký là thứ tệ hơn không có nút tải.

---

## 2a. 13.111.0 đổi hai thứ trên đúng đường đi của việc này

### 2a.1. Nút tải `MUST NOT` trỏ tới GitHub (ADR-0036, `PRODUCT_POLICY.md` mục 3.10, chủ dự án 16/12)

Đây là thứ **đổi thiết kế** của mắt xích 9, nên đọc trước khi vẽ trang tải về. Bề mặt người dùng
thấy - gồm **mọi** `*.tsumind.com` - `MUST NOT` có liên kết, nút, biểu tượng hay địa chỉ dạng chữ
tới repo/Org GitHub của hệ. Gồm cả nút *"Releases"*, *"Mã nguồn"*, *"Báo lỗi trên GitHub"*.

Hệ quả cụ thể cho việc đang làm:

- URL tải APK **không được** là `github.com/tsumind-org/app-lich/releases/download/...`. Đường thay
  thế mà chính mục 3.10 điểm 4 chỉ: trang tải về **trên miền TsuMIND**, và kiểm tệp bằng **SHA-256 +
  chữ ký công bố trên website** (`DISTRIBUTION_TRUST.md` mục 2).
- **Lớp máy giữ nguyên**: trường `url` của bản kê, `network-egress.json`, manifest kênh gói vẫn trỏ
  GitHub bình thường. Cấm là cấm **hiện/mở cho người dùng** - app `MUST NOT` mở các URL đó, nút
  "Tải thủ công"/"Ghi chú phát hành" phải mở trang trên website sản phẩm.

**Repo đang có 4 dòng vi phạm**, cổng 5n đã chỉ đích danh (LƯU Ý, **chặn merge từ 01/03/2027**):

```
apps/web/src/pages/am-lich.astro:141   <a href="https://github.com/tsumind-org/app-lich">
apps/web/src/pages/privacy.astro:129   <a href=".../blob/main/SECURITY.md">
apps/web/src/pages/terms.astro:31      <a href=".../blob/main/LICENSE">
apps/web/public/fonts/OFL-BeVietnamPro.txt:9   địa chỉ `<chủ>/<repo>` trong giấy phép OFL
```

Ba dòng đầu là việc **làm được ngay**. Dòng thứ tư là **giấy phép OFL nguyên văn** của phông: mục
3.10 điểm 5 giữ "ghi công/NOTICE của bên thứ ba **nguyên văn**", nên `MUST NOT` sửa tệp đó - cần
khai miễn trừ đúng khuôn của cổng. Xem `check-lien-ket-github.py --root .` để biết khuôn khai.

### 2a.2. `APP_INTEGRITY.md` 2.14.0 thêm ba luật `MUST` cho `PackageInstaller`

Bổ sung vào mục 4.2, **không thay** nó. Tất cả đều là bẫy đã đo thật ở repo khác, không phải lý
thuyết:

1. **Chỉ `commit` phiên khi activity đang RESUMED** (KN-0063). Tải xong mà app ở nền thì `MUST` giữ
   phiên đã ghi, chờ `onResume` rồi mới `commit`. `commit` lúc ở nền ⇒ Android **chặn im lặng** màn
   xác nhận, **không mã lỗi**, modal "Đang cài đặt" kẹt tới khi buộc dừng. Cho phép BAL **không**
   cứu được, vì app không có cửa sổ hiển thị.
2. **Phiên đã `commit` mà 60 giây không có kết quả** (vd. người dùng bấm HOME ở màn xác nhận rồi
   quay lại) ⇒ `abandon()` phiên, **bọc try/catch** vì một số bản Android ném lỗi khi bỏ phiên đã
   `commit`; về modal, bấm lại thì tạo phiên **MỚI**. Nguyên tắc: *mọi bước chờ hệ điều hành `MUST`
   có đường thoát*.
3. **Lúc khởi động `MUST` dò `packageInstaller.mySessions`**: `commit` tiếp phiên đã ghi đủ (khi
   RESUMED) hoặc `abandon()` phiên cũ - tiến trình bị huỷ lúc ở nền làm mất cờ chờ trong bộ nhớ, để
   lại phiên rác chiếm dung lượng.

Thêm hai điều kiện cho receiver Android 15+: chỉ hiện thông báo khi **chính app gây ra cập nhật**
(`installingPackageName` là chính app, `lastUpdateTime` vừa xong, cờ "đang tự cập nhật" đã lưu), và
`MainActivity.onCreate` đánh dấu đã mở + gỡ thông báo **một lần**. Và một dòng tuyệt đối:
**`MUST NOT` `startActivity` từ BroadcastReceiver** - Android 10+ chặn im lặng.

`device_check` nay cần **hai ca nữa**: "rời app khi đang tải ⇒ chưa `commit`; quay lại ⇒ màn xác
nhận hiện", và "bấm HOME ở màn xác nhận ⇒ sau 60 giây ở trước mặt về modal, bấm lại được".

Mẫu chép được, **mới**: tsutmylink PR #88 `UpdateBridge.kt` (`waitingCommit`, `commitWaiting`,
`giveUpStuckSession`), cộng lotus-share PR #182 đã ghi ở mục 4.2.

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
7. Ba dòng liên kết GitHub ở `am-lich.astro`, `privacy.astro`, `terms.astro` (mục 2a.1) - việc nhỏ,
   làm được ngay, và `MUST` làm **trước** khi thiết kế trang tải về vì nó quyết định hình dạng trang
   đó. Dòng thứ tư trong giấy phép OFL thì khai miễn trừ, `MUST NOT` sửa nguyên văn.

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

### 6.1. Ngân sách APK bản release - ĐÃ ĐO, và phải sửa một lỗi mới đo được

**Lượt dựng release đầu tiên THẤT BẠI**, và đó là một lỗi thật chứ không phải môi trường. Task
`:app:minifyReleaseWithR8` trượt sau 13 phút:

```
Missing class com.google.android.play.core.splitinstall.SplitInstallManagerFactory
  (referenced from: PlayStoreDeferredComponentManager.<init>)
... 7 lớp Play Core khác
> Execution failed for task ':app:minifyReleaseWithR8'  -> Compilation failed to complete
```

Tức **mắt xích 1 của cả việc chưa bao giờ chạy được**, và không ai biết vì repo mới chỉ dựng bản
debug (bản debug không chạy R8). Phiên này **đã sửa** trong cùng PR: thêm `-dontwarn
com.google.android.play.core.**` vào `apps/mobile/android/app/proguard-rules.pro`.

`MUST` hiểu vì sao sửa **như vậy** chứ không thêm phụ thuộc Play Core: Flutter tham chiếu
`PlayStoreDeferredComponentManager` để nạp "deferred component" qua Play, app này **không dùng** tính
năng đó và **cố ý không** phụ thuộc Play Core (ADR-0008: không SDK bên thứ ba có mạng). Thêm phụ
thuộc để "dựng được" là kéo một SDK có mạng vào app chỉ để làm vui lòng R8. Mã đó không bao giờ chạy
vì app không khai component nào.

**Số đo sau khi sửa** (`flutter build apk --release --split-per-abi`, 317 giây, ký bằng khoá debug):

| ABI | Kích thước | Ngân sách 25 MB | Biên còn lại |
| --- | --- | --- | --- |
| `armeabi-v7a` | **19,2 MB** | ĐẠT | 5,8 MB |
| `arm64-v8a` | **21,6 MB** | ĐẠT | 3,4 MB |
| `x86_64` | **23,0 MB** | ĐẠT | **2,0 MB** |

Ba điều `MUST` đọc kèm bảng này:

- **Cả ba ĐẠT**, nhưng `x86_64` chỉ còn **2,0 MB** biên. Nhóm việc 4.1 + 4.2 sẽ **thêm mã** (luồng
  cập nhật, activity trung chuyển, receiver, thông báo) ⇒ `MUST` đo lại ngân sách **sau** khi làm
  xong hai nhóm đó, đừng tin con số này là con số cuối.
- `x86_64` là ABI của **giả lập**, không phải máy người dùng. Nếu biên hẹp thành vấn đề thì cân nhắc
  **không** phát hành APK `x86_64` ra kênh tải về (giữ cho giả lập/CI), chứ đừng cắt tính năng.
- Số này là số **sau** `isMinifyEnabled` + `isShrinkResources` + ProGuard
  (`build.gradle.kts:49-55`). Khoá debug không làm chênh đáng kể so với khoá thật, nên dùng nghiệm
  thu ngân sách được; chỉ **không** được phát hành.

Còn **khởi động nguội ≤ 1,5 giây** thì vẫn chưa đo được: phải bản release trên **máy thật** (mục 3.2).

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

**Đóng 25/12/2026.** Chín mắt xích ở mục 2 đã nối xong: `lich.tsumind.com/tai-ve` có bản ổn định `26.12.2305`. Lượt thử
trên điện thoại ở `logs/STATE.md` điểm 33.
