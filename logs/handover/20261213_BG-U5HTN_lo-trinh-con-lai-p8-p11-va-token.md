# PHIẾU BÀN GIAO - lộ trình còn lại P8 → P11 và bảng token cần cấp

- **Mã phiếu**: BG-U5HTN (mã tạm, máy này chưa có sổ phiếu)
- **Từ**: agent-tsulich (phiên P4c + P6 + P7) - **Đến**: phiên sau
- **Thời điểm**: 02:00 13/12/2026
- **Trạng thái**: ĐÓNG (25/12/2026)
- **Nhánh git**: `main` tại `2577548`, cây làm việc **sạch**, không nhánh phụ nào còn mở

Phiếu việc đã làm: `BG-TZ8NQ` (P4c website) và `BG-U3PQW` (P6 + P7). Phiếu này trả lời **câu hỏi
tiếp theo là gì** và **cần gì để làm được**.

---

## 1. Đang ở đâu

| Phase | Trạng thái |
| --- | --- |
| P0, P1, P2, P4, P4c, P5, P6, P7 | ✅ xong |
| P3 | 🔸 phần tệp xong; phần GitHub chưa làm |
| P8 | ⛔ chặn: chưa có máy Android thật |
| P9 | ⛔ chặn: chưa có khoá ký, chưa có repo GitHub |
| P10 | 🔸 hồ sơ Play đã soạn (`docs/store/google-play.md`); nộp chặn sau P9 |
| P11 | ⬜ chưa bắt đầu; **không** bị chặn kỹ thuật |

**Mã nguồn hiện tại chạy được đầy đủ**: lõi Rust 116 test, website 7 trang, app Android 5 màn +
widget + nhắc việc, 66 test Flutter, 10 test Kotlin. Mọi cổng kiểm đạt.

---

## 2. Thứ TỰ làm, và cái gì chặn cái gì

```
        ┌─ P3 phần GitHub ──┐
        │  (token + ADR-0011)│
        v                    v
   P9 triển khai web    P9 ký + đóng gói ──> P10 nộp Play
        │                    ^
        │                    │
        └────────────── P8 máy thật ─┘

   P11 sổ tay ghi chú: không phụ thuộc nhánh nào ở trên
```

Hai việc **làm được ngay, không chờ ai**:

- **P11** (sổ tay ghi chú D2). Kế hoạch xếp nó sau P10 vì lý do thứ tự sản phẩm, không phải vì phụ
  thuộc kỹ thuật. Bộ máy nhắc việc ở P6 đã dựng sẵn chỗ cắm (xem mục 6).
- **Xoá lớp bản sắc tạm** khi phiếu `HD-TZ3MC` xong ở repo bộ quy ước (mục 7).

---

## 3. 👤 Token và việc chủ dự án cần cấp

> Đọc trước: `AGENT_PROTOCOL.md` mục 6.7 và `API_ACCESS.md` mục 8. Token gốc đặt trong kho
> (`tsu-kv`, project `tsumind-ghi`, bó `<nen-tang>-<tai-khoan>-tao-token`), **không** chép ra tệp
> `.env` trên máy. **Máy LM này chưa có `tsu-kv`, `tsu-phieu`, `akb`, `so-han.py`** - đã kiểm
> 13/12/2026. Phiên sau `MUST` kiểm lại trước khi dựa vào chúng.

### 3.1. GitHub - **có thể đã đủ, kiểm lại trước khi xin thêm**

Đo 13/12/2026 trên máy này:

```
gh api user                     -> nguyentrangtinhsu     (token SỐNG)
X-Oauth-Scopes                  -> gist, read:org, repo, workflow
gh api user/memberships/orgs/tsumind-org -> role=admin, state=active
gh api orgs/tsumind-org         -> members_can_create_repositories=true
gh api repos/tsumind-org/app-lich -> 404 (repo CHƯA tồn tại)
```

Tức là token `gh` của máy **đã hoạt động trở lại** (ghi chú cũ nói nó hỏng - đã lỗi thời) và đủ
quyền để tạo repo, đẩy `main`, đẩy workflow, đặt secret và ruleset.

| Cần gì | Có chưa | Ghi chú |
| --- | --- | --- |
| Tạo repo + đẩy `main` | **Đủ** | scope `repo`, org cho member tạo repo |
| Đẩy tệp trong `.github/workflows/` | **Đủ** | scope `workflow` |
| Đặt secret + Environment `production` | **Đủ** (scope `repo`) | Theo đúng chuẩn thì nên dùng fine-grained PAT, xem dưới |
| Áp ruleset `main` | **Đủ** (repo admin) | |
| Fine-grained PAT bó `github-tsumind-tao-token` | **Chưa** | `API_ACCESS.md` mục 8 muốn loại này: Resource owner `tsumind-org`, mọi repo, *Secrets / Environments / Variables: Read and write*, thêm *Administration* chỉ khi cần ruleset. Hạn <= 30 ngày |

> **Rào chắn `MUST` giữ**: tạo repo **công khai lần đầu** thuộc nhóm Q của `AGENT_PROTOCOL.md` mục
> 6.5 điểm 2. Agent `MUST` hỏi chủ dự án một câu xác nhận trước khi chạy, dù token có đủ quyền.
> Khối lệnh đã soạn sẵn ở phiếu `BG-TM4VX` mục 2.1 và 2.2 (có cả JSON ruleset).

### 3.2. ⛔ Điểm chặn ADR-0011 - **không token nào vượt được**

ADR-0011 bắt buộc nhánh mặc định có **1 người duyệt**, 0 bypass, và **người duyệt khác người push
cuối**. Máy chỉ có một tài khoản hoạt động (`nguyentrangtinhsu`), nên PR không gộp được vào `main` -
đây là ràng buộc của chính GitHub ruleset, token mạnh tới đâu cũng không qua.

Chủ dự án chọn **một** trong ba hướng (`docs/PLAN.md` mục "Điểm chặn đang mở"):

| Hướng | Việc 👤 | Hệ quả |
| --- | --- | --- |
| **1 (khuyên dùng)** | Đăng nhập tài khoản `tsumind-tsudev`, tạo PAT, mời vào org với quyền write | Đúng ADR-0032 và ADR-0011. Agent push bằng `tsumind-tsudev`, `nguyentrangtinhsu` duyệt |
| 2 | Tự duyệt tay PR đầu trên web | Nhanh nhất, nhưng lặp lại mỗi PR |
| 3 | Chưa bật ruleset cho repo mới | Trái ADR-0011, cần chủ dự án duyệt ngoại lệ ghi vào ADR |

### 3.3. Cloudflare - cần cho P9 triển khai website

| Việc | Token | Phạm vi nhỏ nhất |
| --- | --- | --- |
| CI triển khai `lich.tsumind.com` | **API token Cloudflare** đặt làm secret `CLOUDFLARE_API_TOKEN` trong GitHub Environment `production` | *Account* → `Cloudflare Pages: Edit` (hoặc `Workers Scripts: Edit` nếu chọn Workers). **Không** cần quyền Zone nếu `lich.tsumind.com` đã có bản ghi DNS |
| Agent tự tạo bản ghi DNS `lich` | thêm *Zone* → `DNS: Edit` trên đúng zone `tsumind.com` | Chỉ thêm khi muốn agent tự làm; không thì 👤 tạo CNAME một lần |
| Cần kèm | **Account ID** của Cloudflare (không phải bí mật, nhưng agent phải biết) | |

> `API_ACCESS.md` mục 8 ghi hệ **đã có** token gốc Cloudflare (`Account API Tokens: Edit`, bó
> `cloudflare-tsumind-tao-token`, hạn 09/01/2027). Nếu kho đó với tới được từ máy này thì agent tự
> tạo token con, 👤 **không phải làm gì**. Máy này chưa có `tsu-kv` nên phiên sau `MUST` kiểm trước.

**Vì sao deploy `MUST` chạy từ CI, không từ máy**: bản dựng website cần Rust (lõi đi vào trang qua
WebAssembly), mà Cloudflare Pages build không có Rust. Token vì thế nằm trong Environment của repo,
**không** nằm trên máy này - tránh luôn câu hỏi "máy LM có được deploy production không".

### 3.4. Khoá ký Android - P9

| Việc | Ai làm |
| --- | --- |
| Tạo keystore phát hành (`.jks`) + mật khẩu | **👤 chủ dự án**, nhóm D-06, `SECURITY_BASELINE.md` - **ngoài phạm vi agent, kể cả khi được uỷ quyền** |
| Đặt keystore + mật khẩu thành secret của Environment `production` | 👤 dán; agent dùng được sau đó |
| Cấu hình `signingConfigs` đọc từ biến môi trường | agent làm |

`apps/mobile/android/app/build.gradle.kts` hiện ký bản release bằng khoá **debug** kèm chú thích
cấm phát hành. `MUST NOT` phát hành bản ký bằng khoá đó.

### 3.5. Google Play - P10

Không cần token cho lần nộp đầu: `STORE_SUBMISSION.md` mục 2 bắt **👤 tự đăng nhập, tự nhập 2FA, tự
bấm nút gửi duyệt**. Agent điền biểu mẫu theo `docs/store/google-play.md` (đã soạn sẵn từng trường
kèm nguồn trong repo).

Chỉ khi muốn **tự động hoá phát hành về sau** mới cần Service Account JSON của Google Play Developer
API (quyền *Release manager* trên đúng app). Để sau bản 1.0.

### 3.6. Việc 👤 không liên quan token

1. **Máy Android thật** cắm USB, bật gỡ lỗi - chặn toàn bộ P8.
2. **Mở khoá màn hình**, hoặc đăng xuất rồi đăng nhập lại một lần. `systemd-logind` đã chuyển ACL
   `/dev/kvm` sang `lightdm` nên **giả lập không khởi động được nữa**. `/etc/group` đã có
   `kvm:x:993:tsudev`; đăng nhập lại một lần là nhận nhóm đó vĩnh viễn.
   Việc đang chờ nó: nhìn một thông báo nhắc việc nổ thật (`BG-U3PQW` mục 2).

---

## 4. P3 phần GitHub + P9 triển khai website - các bước CỤ THỂ

Làm được ngay sau khi chủ dự án xác nhận mục 3.1 và chọn hướng ở mục 3.2.

1. Chạy khối lệnh ở `BG-TM4VX` mục 2.1 (bốn bước: tạo repo, push, bật giám sát, áp ruleset). JSON
   ruleset ở mục 2.2 của phiếu đó, **đã soạn sẵn đúng mẫu ADR-0011**, chỉ cần dán vào tệp.
   - Tên status check trong ruleset `MUST` khớp **nguyên văn** tên job trong workflow. Hiện có:
     `Rust - định dạng, lint, test`, `Website - kiểu, dựng, ngân sách`,
     `App Flutter - phân tích và test`, `Cổng kiểm quy ước`. Sai một ký tự là ruleset chờ mãi một
     check không bao giờ tới.
2. Đợi bốn workflow xanh trên `main`.
3. Thêm workflow triển khai website (chưa có): dựng `apps/web` rồi đẩy lên Cloudflare Pages, dùng
   `CLOUDFLARE_API_TOKEN` từ Environment `production`. **Kèm `schedule` hằng tháng** - lịch tháng
   dựng sẵn sẽ cũ (`docs/ARCHITECTURE.md` mục 10.8 điểm 3).
4. Sau khi trang lên thật: đo **LCP và CLS** bằng Lighthouse (tiêu chí nghiệm thu còn mở của P4),
   rồi gửi một phiếu `WEB` ngắn báo website chính rằng `lich.tsumind.com` đã trỏ được -
   phiếu `WEB-U2KDN` mục 4 đã dặn họ chờ đúng tín hiệu này.
5. Hồ sơ huy hiệu **C1 OpenSSF Best Practices** và **C2 Scorecard** chỉ soạn được sau khi repo
   công khai: mọi câu trả lời của biểu mẫu đòi một URL công khai làm bằng chứng. Mẫu ở
   `.standards/docs/certification/openssf-best-practices.{md,json}`. Đích: `passing`.

---

## 5. P8 - kiểm trên máy thật

Chỉ cần **cắm máy**; mọi thứ khác đã sẵn.

```bash
export JAVA_HOME="$HOME/.local/opt/jdk-21.0.13.1+2"
export PATH="$HOME/.local/opt/flutter/bin:$HOME/.cargo/bin:$PATH"
export ANDROID_HOME="$HOME/Android/Sdk"
cd ~/projects/tsumind/app-lich/apps/mobile
flutter build apk --release --split-per-abi      # bản release, tách theo ABI
adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

Ba việc `MUST` đo và ghi vào `docs/ARCHITECTURE.md` mục 11.8:

| Đo gì | Ngưỡng | Cách đo |
| --- | --- | --- |
| Khởi động nguội | ≤ 1,5 giây | `adb shell am start -W -n com.tsumind.tsulich/.MainActivity`, đọc `TotalTime`; chạy 5 lần lấy trung vị, giữa các lần `adb shell am force-stop` |
| Cỡ APK mỗi ABI | ≤ 25 MB | `ls -l build/app/outputs/flutter-apk/*.apk` |
| Lõi chạy đúng trên ARM | - | Mở cả năm tab, đối chiếu ngày âm với một tờ lịch giấy; `adb logcat` không được có `Failed to load dynamic library` |

Số đo trên giả lập x86_64 **không dùng được** cho hai dòng đầu.

---

## 6. P11 - sổ tay ghi chú (làm được ngay)

Đây là phase lớn còn lại duy nhất không bị chặn. Những thứ đã dựng sẵn cho nó:

| Có sẵn | Ở đâu |
| --- | --- |
| Bộ máy báo thức + thông báo + xin quyền | `android/.../NhacViec.kt`, `lib/services/nhac_viec.dart` |
| Chỗ cắm nguồn mốc mới | `dungMocNhac(...)` - thêm một nguồn mốc nữa là xong |
| Khung cài đặt D1 | `lib/settings/reminder_settings.dart` làm mẫu |

Việc `MUST` làm thêm, và đây là phần nặng:

1. **Ghi chú là D2** (`docs/ARCHITECTURE.md` mục 6): `MUST` mã hoá khi lưu bằng kho khoá hệ điều
   hành, không để ở `SharedPreferences` thường. Trên Android là `EncryptedSharedPreferences`
   (`androidx.security:security-crypto`) hoặc tự bọc bằng Keystore. Mạng trên máy **dùng được** (đã
   kiểm 13/12/2026) nên Gradle tải được phụ thuộc.
2. Chính sách quyền riêng tư và hồ sơ Data safety `MUST` sửa theo: hiện cả hai đang khai "không thu
   thập dữ liệu". Ghi chú người dùng tự tạo **vẫn** là không thu thập (dữ liệu không rời máy), nhưng
   câu chữ phải nói rõ có ghi chú và nó được mã hoá.
3. Lời nhắc tự đặt (giỗ, việc riêng) thuộc phase này - P6 cố ý **không** làm, xem `BG-U3PQW` mục 1.2.

---

## 7. Việc nhỏ còn treo

- [ ] **Xoá lớp bản sắc tạm** `:root[data-product='tsulich']` trong `apps/web/src/styles/global.css`
      ngay khi `.standards/tokens/products.css` có `data-product="tsulich"` (phiếu `HD-TZ3MC`).
      Kiểm bằng `grep -c tsulich .standards/tokens/products.css`. Rồi chạy lại
      `scripts/build-flutter-tokens.py` để **app** đổi màu, **và** sửa 5 màu trong
      `apps/mobile/android/app/src/main/res/values/colors.xml` + bản `-night` của widget.
- [ ] **Video giới thiệu 30-90 giây** (`PRODUCT_POLICY.md` mục 5). Chặn hai lớp: máy không có
      `ffmpeg` nên không xuất được WebM cạnh MP4, và video `MUST` tự lưu trữ (R2 hoặc GitHub
      Release) nên cần repo. Quay bằng `adb shell screenrecord` được, chuyển định dạng thì không.
- [ ] **Nhìn một thông báo nhắc việc nổ thật** - chờ KVM, xem mục 3.6 điểm 2.
- [ ] **Đổi mã phiếu tạm sang mã chính thức** bằng `tsu-phieu chinh-thuc` khi máy có sổ phiếu. Hiện
      có 11 phiếu mã tạm; cổng `check-standards.sh` 5k nhắc ở mức LƯU Ý.
- [ ] **Ghi AKB** cho các sự cố trong `logs/STATE.md` khi máy có `akb` (`AGENT_PROTOCOL.md` mục 6.6
      điểm 3). Đáng ghi `lesson`: tên gói crate FFI không được có gạch ngang; `maxLines` lớn hơn
      khung là cắt im lặng; `previewLayout` dựng thẳng tệp layout; "mốc kế tiếp" khác "mốc vừa đến
      hạn"; ACL `/dev/kvm` theo phiên `active`.

---

## 8. Phiếu đang chờ bên khác xử lý

| Phiếu | Ở repo | Chờ gì |
| --- | --- | --- |
| `HD-TZ3MC` | `tsumind-standards` | Thêm `tokens/products/tsulich.json` (đỏ Tết) |
| `XD-TZ9FD` | `tsumind-standards` | Chốt phông thân bài: token ghi `Inter`, cả hệ chạy `Be Vietnam Pro`; kèm việc website chính thiếu bản sao giấy phép OFL |
| `WEB-U2KDN` | `tsudev` (website chính) | Đưa TsuLich lên `tsumind.com/apps` khi `lich.tsumind.com` trỏ được |
| `BG-TM4VX` | repo này | Khối lệnh GitHub của chủ dự án (mục 2.1) |

Cả ba phiếu gửi đi đều **chưa commit** ở repo nhận - đúng `AGENT_PROTOCOL.md` mục 7.2.

---

## 9. Đọc gì trước khi bắt tay

1. `AGENTS.md` (mục B.4 điểm lệch chuẩn, B.5 việc riêng của repo)
2. `logs/STATE.md` - quyết định và sự cố, đọc hết phần "Quyết định quan trọng"
3. `docs/ARCHITECTURE.md` mục 10 (website) và 11 (app) - mục 11.6 widget, 11.7 nhắc việc
4. `docs/PLAN.md`
5. Phiếu `BG-U3PQW` mục 5 - **tám dòng `MUST NOT`** tích luỹ qua các phiên, đọc trước khi sửa mã

Biến môi trường máy không đặt sẵn:

```bash
export JAVA_HOME="$HOME/.local/opt/jdk-21.0.13.1+2"
export PATH="$HOME/.local/opt/flutter/bin:$HOME/.cargo/bin:$PATH"
export ANDROID_HOME="$HOME/Android/Sdk"
source ~/.nvm/nvm.sh && nvm use      # trong apps/web, Node 26.15.0 ghim ở .nvmrc
```

## 10. Kết quả xử lý (agent nhận điền sau khi thực hiện)

-

**Đóng 25/12/2026.** P8, P11 xong; P9 đã phát hành, còn thử bản chính thức trên điện thoại (`logs/STATE.md` điểm 33); lớp bản sắc tạm đã gỡ; đã nhìn một lời nhắc nổ thật; năm bài học đã ghi vào AKB.
Còn: video giới thiệu (`docs/PLAN.md` P4), P10b, và đổi mã phiếu tạm sang mã chính thức (`logs/STATE.md` điểm 20).
