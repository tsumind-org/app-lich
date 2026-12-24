# PHIẾU BÀN GIAO - toàn bộ task/phase còn lại, kèm prompt chuẩn cho phiên sau

- **Mã phiếu**: BG-TW2QK (mã tạm, máy này chưa có sổ phiếu)
- **Từ**: agent-tsulich - **Đến**: phiên sau
- **Thời điểm**: 18/12/2026
- **Trạng thái**: ĐÓNG (25/12/2026)
- **Nhánh git**: `main` sạch, 0 PR mở, đỉnh `a51420e`
- **Lý do mở phiếu**: chủ dự án yêu cầu bàn giao **mọi** task/phase kèm **prompt chuẩn**, thay vì chỉ
  giao phần việc kế tiếp

Phiếu này **thay** `BG-TQ5WN` làm phiếu đầu tiên phải đọc, nhưng **không chép lại** nó: `BG-TQ5WN`
vẫn là nguồn sự thật cho chi tiết P8/P9 (chuỗi chín mắt xích, ba luật `PackageInstaller`, số đo APK).
Phiếu này đứng **trên** nó một tầng: toàn cảnh phase, ai chặn ai, và prompt để mở phiên sau.

---

## 1. Prompt chuẩn cho phiên sau - chép nguyên khối này

````text
Bạn là agent của dự án TsuLich (repo `tsumind-org/app-lich`, thư mục
`~/projects/tsumind/app-lich`). Làm việc bằng tiếng Việt.

ĐỌC TRƯỚC KHI LÀM BẤT CỨ GÌ, theo đúng thứ tự:
1. `AGENTS.md` - toàn bộ, nhất là mục B.4 (điểm lệch chuẩn) và B.5 (việc riêng của repo)
2. `logs/handover/20261218_BG-TW2QK_ban-giao-toan-phase-va-prompt-phien-sau.md` - phiếu mới nhất,
   toàn cảnh phase + prompt này
3. `logs/handover/20261216_BG-TQ5WN_p8-p9-apk-tai-duoc-tren-dien-thoai.md` - chi tiết P8/P9
4. `logs/STATE.md` - mục 👤 (27 điểm; 21-27 là mới nhất và quan trọng nhất)
5. `docs/PLAN.md` - bảng phase và kế hoạch huy hiệu

VIỆC ĐẦU TIÊN, không có ngoại lệ:
```bash
./scripts/sync-standards.sh --check --ref main
```
`--ref main` là BẮT BUỘC. Repo nay ghim bộ quy ước theo NHÃN (`ref=v13.111.0`), nên `--check` trần
chỉ đối chiếu với nhãn đang ghim và LUÔN xanh kể cả khi trung tâm đã nhích. Lệch thì nâng bằng
`./scripts/sync-standards.sh --ref vX.Y.Z` (nhãn mới nhất), rồi MUST chạy lại đúng các cổng mà bản
mới chạm vào - đừng tin là vô hại.

MÔI TRƯỜNG, chép nguyên:
```bash
export JAVA_HOME="$HOME/.local/opt/jdk-21.0.13.1+2"
export PATH="$HOME/.local/opt/flutter/bin:$HOME/.cargo/bin:$PATH"
export ANDROID_HOME="$HOME/Android/Sdk"
source ~/.nvm/nvm.sh && nvm use      # chỉ trong apps/web và tools/trien-khai
```

VIỆC CẦN LÀM, theo thứ tự (chi tiết ở mục 3 của phiếu BG-TW2QK):
1. Gửi phiếu `HD` sang `~/projects/tsudev/logs/handover/` xin thêm mục sản phẩm `tsulich` vào bản kê
   `https://tsumind.com/.well-known/tsudev/versions.json`. Gửi ĐẦU PHIÊN vì nó chờ phiên khác và
   ngưỡng là 7 ngày. CHỈ thêm tệp phiếu, KHÔNG commit gì trong repo đó.
2. Ghi `[OWNER]` vào `logs/STATE.md` cho khoá ký và máy Android thật, nêu rõ hai câu hỏi cần chủ dự
   án trả lời. Rồi LÀM TIẾP việc khác, KHÔNG dừng phiên chờ trả lời.
3. Sửa ba dòng liên kết GitHub ở `apps/web/src/pages/`: `am-lich.astro:141`, `privacy.astro:129`,
   `terms.astro:31` (ADR-0036). Dòng thứ tư trong `public/fonts/OFL-BeVietnamPro.txt` là giấy phép
   nguyên văn - khai miễn trừ, MUST NOT sửa. Làm việc này TRƯỚC khi thiết kế trang tải về.
4. Cổng phiên bản trong app + luồng tự mở lại sau cập nhật, một PR chung
   (`APP_INTEGRITY.md` mục 2 và 2.7.2). MUST đọc `BG-TQ5WN` mục 2a.2 và 4.2 TRƯỚC khi viết dòng mã
   đầu tiên - có ba luật `PackageInstaller` mà làm sai thì hỏng IM LẶNG, không mã lỗi.
5. Sau việc 4: đo lại ngân sách APK (`flutter build apk --release --split-per-abi`). `x86_64` chỉ còn
   2,0 MB biên trên ngưỡng 25 MB.
6. `app-integrity.json` rồi workflow phát hành, theo đúng thứ tự đó.

RÀNG BUỘC TUYỆT ĐỐI:
- MUST NOT đẩy thẳng `main`. Mọi thay đổi đi qua PR: tạo nhánh, `git push -u origin <nhánh>`,
  `gh pr create`, chờ CI bằng `./.standards/scripts/ci-cho.sh <số PR>` chạy NỀN, rồi gộp bằng
  `python3 /home/tsudev/.claude/hooks/duyet-pr.py --repo tsumind-org/app-lich --pr <n> --gop`.
- Lệnh gộp đó MUST chạy ĐỨNG RIÊNG - không ghép `cd`, pipe, `echo` hay heredoc, hook sẽ chặn. PR
  chạm tệp nhạy cảm cần thêm `--da-ra "<kết luận rà sâu, >= 40 ký tự>"`, viết KHÔNG DẤU.
- MUST kiểm `sync-standards.sh --check --ref main` ngay trước mỗi lượt gộp.
- MUST NOT dùng `--admin`, MUST NOT hạ rào chắn, MUST NOT nới ngưỡng cổng, MUST NOT lách bằng
  `--force`/`--legacy-peer-deps`.
- Mọi thay đổi trong `crates/tsulich-core` MUST chạy lại bộ đối chiếu 1900-2100 trong CÙNG PR
  (`AGENTS.md` mục B.5). Sai một ngày là người dùng mất Tết.
- MUST NOT sửa `.standards/` bằng tay - đó là bản sao sinh tự động, sửa tay là lệch MANIFEST.
- MUST NOT sửa tay tệp do script sinh ra (ảnh website, tài sản nhận diện, ảnh chia sẻ) - xem
  `AGENTS.md` mục B.5.
- Chỉ sửa repo này. Việc thuộc repo khác ⇒ phiếu + tin nhắn, KHÔNG tự sửa.

CÁCH CHỜ CI - đọc kỹ, phiên trước làm sai chỗ này:
Dùng MỘT lệnh nền duy nhất tự thoát khi điều kiện đúng, ví dụ
`until [ "$(gh pr checks <n> --repo tsumind-org/app-lich | grep -cP '\tpending\t')" = "0" ]; do
sleep 30; done`. MUST NOT bắn nhiều `sleep N; <kiểm>` nền rồi tự kiểm tay xen giữa: mỗi lệnh nền vẫn
nằm đó ngủ hết giờ, và phiên 18/12 tích 13 shell rác đúng vì lỗi này.
Bảng check của PR cập nhật CHẬM hơn trạng thái thật, nên `duyet-pr.py` có thể còn báo "đang chạy" sau
khi `gh pr checks` đã xanh - chờ thêm rồi chạy lại, đừng ép.

KẾT THÚC PHIÊN: cập nhật `logs/STATE.md` và viết phiếu bàn giao mới trong `logs/handover/` theo khuôn
`YYYYMMDD_<LOAI>-<mã tạm>_<chu-de>.md`. Mã tạm là `T` + 4 ký tự Crockford base32 (KHÔNG có I, L, O,
U - đây là lý do hai phiếu `BG-U3PQW` và `BG-U5HTN` bị cổng 5k báo sai khuôn).
````

---

## 2. Toàn cảnh phase - đo 18/12/2026

| Phase | Việc | Trạng thái | Chặn bởi |
| --- | --- | --- | --- |
| P0-P3 | Định danh, lõi Rust, can chi/tiết khí, repo + CI | ✅ xong | - |
| **P4** | Website `lich.tsumind.com` | 🔸 còn **video giới thiệu 30-90 giây** | `ffmpeg` - đo 18/12: **không có** |
| P4c | Hoàn thiện website | ✅ xong 12/12 | - |
| P5, P6 | App Flutter, widget, nhắc việc | ✅ xong | - |
| **P6b** | Gói `tsumind_ui` dùng chung | ⏸ **cân nhắc, không làm** | gói hiện chủ yếu là huy hiệu Pro + tài khoản, hai thứ TsuLich **không có** (ADR-0030, ADR-0008) |
| **P7** | Tài sản nhận diện | 🔸 còn **xoá lớp bản sắc tạm** + đổi màu app theo lớp chính thức | phiếu `HD-TZ3MC`; đo 18/12 `grep -c tsulich .standards/tokens/products.css` vẫn **0** |
| **P8** | Kiểm trên máy Android thật | ⛔ | **máy thật** cắm USB (👤 điểm 22). Máy không có cả `adb` |
| **P9** | Ký, đóng gói, bản kê, cập nhật một chạm | ⛔ phần ký; **phần app làm được ngay** | **khoá ký** (👤 điểm 21) cho phần ký; mục 3 dưới đây cho phần làm được |
| **P10** | Hồ sơ pháp lý + nộp Google Play | 🔸 hồ sơ soạn xong | chặn sau P9 |
| P11 | Sổ tay ghi chú | ✅ xong 15/12 | - |

**Huy hiệu**: C1 soạn xong chờ 👤 đăng nhập bestpractices.dev · C2 đã bật, **6,9/10**, ba mục kéo
điểm đều **tự khỏi** theo thời gian, không mục nào đòi sửa mã · C3 chờ khoá ký · C8 đã soạn · C9 phần
repo xong 15/12, chờ phiên điều phối (`WEB-TP4ZN`) · C10, C11 **không áp dụng** (có phí).

**Fuzz thật**: chưa làm được **và chưa có gì để fuzz** - máy có **0** bản `nightly`, không
`cargo-fuzz`, còn bộ phân tích `.tsubak` mà `THREAT_MODEL.md` mục 5 hứa fuzz thì **chưa tồn tại dòng
mã nào**. Khuôn chép được khi tới lúc: `tsumind-org/tsuguard` thư mục `fuzz/`.

---

## 3. Việc làm được NGAY, không chờ ai - đây là phần việc thật

Sáu việc, theo đúng thứ tự nên làm. Chi tiết kỹ thuật ở `BG-TQ5WN` mục 4.

| # | Việc | Vì sao thứ tự này |
| --- | --- | --- |
| 1 | Phiếu `HD` xin mục `tsulich` trong bản kê | chờ phiên khác, ngưỡng 7 ngày ⇒ gửi đầu phiên, gửi muộn là mất một tuần trống |
| 2 | Ghi `[OWNER]` cho khoá ký + máy thật | để chủ dự án thấy **hai câu hỏi** cần trả lời, rồi làm tiếp việc khác |
| 3 | Ba dòng liên kết GitHub ở website (ADR-0036) | việc nhỏ, và nó **quyết định hình dạng** trang tải về ⇒ làm trước việc 6 |
| 4 | Cổng phiên bản + luồng tự mở lại sau cập nhật | phần việc lớn nhất làm được ngay; test được trên giả lập |
| 5 | Đo lại ngân sách APK sau việc 4 | việc 4 **thêm mã**, mà `x86_64` chỉ còn **2,0 MB** biên |
| 6 | `app-integrity.json` rồi workflow phát hành | thêm workflow là **bật toàn bộ** nghiệm thu 8.1 cùng lúc ⇒ làm sau cùng |

**Bốn việc chờ công cụ, `MUST NOT` quét lại** (đo 18/12): `tsu-phieu` **không có** (16 phiếu giữ mã
tạm) · `akb` **không có** · lớp bản sắc `tsulich` vẫn **0** · `ffmpeg` **không có**.

---

## 4. Ba thứ chờ chủ dự án

Ghi `[OWNER]`, **không dừng phiên**.

1. **Khoá ký phát hành Android** (👤 điểm 21). Hai câu hỏi: tự sinh keystore hay bật **Play App
   Signing**; và khi nào. `applicationId` + khoá ký là **bất biến** - đổi về sau thì máy đã cài
   **không cập nhật được**, phải gỡ. Toolchain đã đo là **đủ**, thiếu duy nhất khoá.
2. **Máy Android thật** (👤 điểm 22). Chặn P8 **và** `relaunch.device_check` của P9 - repo ở
   `targetSdk = 36` nên luật "một lượt thử trên Android 15+" áp **đủ**.
3. **Nộp huy hiệu C1** - hồ sơ đã soạn xong, 👤 chỉ cần đăng nhập bestpractices.dev.

---

## 5. Vì sao phiên 18/12 còn 13 shell chạy - lỗi khuôn, ghi để đừng lặp

Phiên này chờ CI bằng cách bắn **nhiều** lệnh nền dạng `sleep 600; <kiểm>`, rồi **tự kiểm tay** xen
giữa trước khi lệnh nền kịp thức. Mỗi lệnh nền **vẫn nằm đó ngủ hết giờ** dù việc đã xong, nên chúng
tích lại: **13 shell rác**, mỗi cái sẽ bắn một thông báo vô nghĩa khi thức.

Khuôn đúng, đã dùng ở lượt cuối và chạy chuẩn:

```bash
until [ "$(gh pr checks <n> --repo tsumind-org/app-lich | grep -cP '\tpending\t')" = "0" ]; do
  sleep 30
done
```

Một lệnh, tự thoát ngay khi điều kiện đúng, một thông báo. `MUST NOT` bắn lệnh chờ thứ hai khi lệnh
chờ thứ nhất còn sống.

Hai điều liên quan, cùng rút ra từ phiên này:

- **GitHub không phải lúc nào cũng tự kích hoạt workflow cho commit mới đẩy lên nhánh PR.** Phiên này
  gặp hai lần: commit nằm đó không có lượt chạy nào. Xử bằng
  `gh workflow run <wf>.yml --repo tsumind-org/app-lich --ref <nhánh>` cho bốn workflow
  (`ci.yml`, `standards.yml`, `security.yml`, `codeql.yml`) - cổng 5h bảo đảm cả bốn đều có
  `workflow_dispatch` đúng cho việc này.
- **Bảng check của PR cập nhật chậm hơn trạng thái thật.** `duyet-pr.py` còn báo "đang chạy" sau khi
  `gh pr checks` đã xanh **và** check-runs trên commit đều `completed/success`. Chờ thêm rồi chạy
  lại; `MUST NOT` ép bằng `--admin`.

---

## 6. Số đo chốt lúc đóng phiên

- Bộ quy ước **13.111.0**, ghim theo **nhãn** `ref=v13.111.0` (PR #33 đổi cách ghim; xem 👤 điểm 27
  cho hệ quả: `--check` trần không còn báo lệch).
- **15 bộ, 134 test Rust xanh** ở cả debug lẫn release; `clippy -D warnings` sạch;
  `flutter analyze --fatal-infos` sạch.
- **Bản dựng release chạy được** sau khi sửa R8 (👤 điểm 25): `armeabi-v7a` **19,2 MB**, `arm64-v8a`
  **21,6 MB**, `x86_64` **23,0 MB** - cả ba ĐẠT ngân sách 25 MB/ABI.
- Cổng kiểm quy ước **đạt, 31 lưu ý** - trong đó 16 là mã phiếu tạm, 4 là liên kết GitHub của hệ.
- Cây sạch, **0 PR mở**, 0 shell nền.

---

## 7. Kết quả xử lý

**18/12/2026 tối** - chủ dự án cắm máy Android qua USB ngay đầu phiên, nên theo đúng `BG-TQ5WN`
mục 5 ("cắm máy giữa phiên thì làm P8 trước") phiên này **bỏ thứ tự mục 3** và làm P8.

- **P8 xong** trên Samsung Galaxy M32 5G (SM-M325FV, **Android 13 / SDK 33**): hai nhánh ARM của
  lõi chạy đúng, khởi động nguội trung vị ~600 / ~655 ms, APK đạt. Số đo đầy đủ: `logs/STATE.md`
  mục "Đã hoàn thành" 18/12 và `docs/ARCHITECTURE.md` 11.9 điểm 1, 4, 5.
- **Một lỗi máy thật mới lộ** (ô lịch tháng cắt chữ tên ngày lễ) - đã sửa cùng PR, kèm test.
- **Đính chính mục 2 và 4.2 của phiếu này**: `adb` **có** trên máy từ trước, ở
  `~/Android/Sdk/platform-tools/`, chỉ không nằm trong `PATH`. Thêm vào khối MÔI TRƯỜNG:
  `export PATH="$HOME/Android/Sdk/platform-tools:$PATH"`.
- **Vẫn chưa phủ** `relaunch.device_check` của P9: máy là Android 13, mốc đòi **15+**. Điểm 👤 22
  đổi từ 🔴 sang 🟠 và chỉ còn câu hỏi đó.
  **Chủ dự án trả lời cùng tối: không có máy Android 15.** Không chặn gì: `APP_INTEGRITY.md` 2.7.2
  điểm 5 nhận máy ảo, nên lượt Android 15+ chạy trên giả lập `tsulich_a36_x86_64` (Android 16),
  cộng một lượt máy thật Android 13. Điểm 👤 22 đã khép. Mục 4 điểm 2 của phiếu này hết hiệu lực.
- **Việc 1-6 của mục 3 chưa đụng tới** - phiên sau vẫn làm đúng thứ tự đó, bắt đầu từ phiếu `HD`.

**Đóng 25/12/2026.** Việc 1-6 của mục 3 đã xong trong P9 (bản ổn định `26.12.2305`). Còn lại, theo dõi ở `docs/PLAN.md`:
video giới thiệu (P4), nộp huy hiệu C1 (👤), nộp Google Play (Phase P10b).
