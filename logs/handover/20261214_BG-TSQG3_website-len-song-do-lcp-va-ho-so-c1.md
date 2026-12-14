# PHIẾU BÀN GIAO - website lên sóng, đo LCP/CLS, và hồ sơ OpenSSF C1

- **Mã phiếu**: BG-TSQG3 (mã tạm, máy này chưa có sổ phiếu)
- **Từ**: agent-tsulich (phiên P9 triển khai website + C1) - **Đến**: phiên sau
- **Thời điểm**: 01:30 14/12/2026
- **Trạng thái**: HOÀN THÀNH
- **Nhánh git**: `main`, gộp qua **11 PR**: #7 tới #17. Cây sạch, không nhánh phụ nào còn mở

Phiếu trước: `BG-U5HTN` (lộ trình P8 → P11; phần **token và lộ trình** của phiếu đó vẫn đúng, đọc
sau phiếu này).

**Một câu cho người vội**: `https://lich.tsumind.com` đã lên sóng, P9 phần website xong trọn vẹn,
và việc lớn duy nhất còn làm được ngay mà không chờ ai là **P11 sổ tay ghi chú**.

Phiếu này đóng ba việc của phiên và mở bốn việc mới. **Mục 5 là mười bảy dòng `MUST NOT`** rút từ
các lần hỏng thật - đọc trước khi sửa bất cứ thứ gì trong workflow triển khai.

---

## 1. Việc đã làm xong

### 1.1. Website lên sóng, và đo được LCP/CLS (khép tiêu chí nghiệm thu còn mở của P4)

Lượt triển khai thành công lúc 15:17 ngày 13/12/2026, chín bước đều xanh. Bảy trang cộng
`sitemap.xml` và `robots.txt` đều trả 200, đủ bộ header bảo mật (HSTS `preload`, CSP
`default-src 'none'`, `X-Frame-Options: DENY`, `Referrer-Policy`, `Permissions-Policy`), và lõi Rust
trả dữ liệu thật qua WebAssembly.

**Số đo Lighthouse 13.8.0**, mỗi dạng 3 lượt lấy **trung vị**:

| | LCP | CLS | TBT | Điểm hiệu năng |
| --- | --- | --- | --- | --- |
| Máy tính | **333 ms** | **0** | 0 ms | **100** |
| Di động | **1 161 ms** | **0** | 6 ms | **100** |

Đo 14/12/2026 trên **đúng tên miền sản phẩm** `https://lich.tsumind.com` sau khi chủ dự án tạo bản
ghi CNAME. Lượt đo đầu (trên `lich-tsumind.pages.dev`) cho 361 ms / 1 552 ms và điểm 98 ở di động;
con số ở bảng trên là con số nên dùng, vì nó đi qua đúng đường mà người dùng thật đi.

Ngưỡng "tốt" của Core Web Vitals là LCP ≤ 2 500 ms và CLS ≤ 0,1, nên cả hai dạng đạt với biên rộng.

**Cách đo, để phiên sau đo lại được**. PageSpeed Insights ẩn danh **hết hạn mức ngày** (`Quota
exceeded ... Queries per day`), nên không dùng được nếu không có khoá API. Máy chỉ có Firefox, mà
Lighthouse cần giao thức DevTools của Chrome. Đường đã dùng:

```bash
SP=<thư mục tạm của phiên>
cd $SP/lh && npm init -y && npm install lighthouse @puppeteer/browsers
npx @puppeteer/browsers install chrome@stable --path "$SP/lh/browsers"
export CHROME_PATH="$SP/lh/browsers/chrome/linux-159.0.8154.59/chrome-linux64/chrome"
npx lighthouse <url> --only-categories=performance \
  --form-factor=mobile --screenEmulation.mobile \
  --output=json --output-path=kq.json --quiet \
  --chrome-flags="--headless=new --no-sandbox --disable-dev-shm-usage"
```

`MUST` chạy **3 lượt lấy trung vị**: biến thiên giữa các lượt trên cùng một trang đo được tới vài
trăm mili giây (di động: 2,0 s / 1,2 s / 1,6 s), nên một lượt đơn lẻ không dùng được làm số nghiệm
thu. Bộ Chrome tải về khoảng 150 MB, đặt ở thư mục tạm của phiên nên không chạm repo; máy này nghẽn
ở ổ đĩa nên **MUST NOT** cài vào `~/.npm` rồi bỏ đó.

### 1.2. Hai việc lượt rà độc lập nêu mà chưa ai làm (PR #8)

**Cổng chờ CI xanh trước khi triển khai.** Ruleset chỉ chặn lúc **gộp**, mà ba ngã vào workflow
triển khai không đi qua lúc gộp: `schedule` hằng tháng dựng lại đỉnh `main` ở một thời điểm bất kỳ,
`workflow_dispatch` chạy tay, và `push` vào `main` thì CI với deploy khởi động **cùng lúc** nên
deploy gần như luôn về đích trước. Thêm job `cho-ci` chặn trước bằng `needs:`, đối chiếu đúng 8 check
bắt buộc của ruleset trên chính commit sắp triển khai, chỉ xin `checks: read`.

Rà độc lập nêu đúng rằng với **riêng** ngã `push` thì ruleset đã bảo đảm cây mã vào `main` là cây đã
qua CI (`strict_required_status_checks_policy: true`, chỉ `squash`, `bypass_actors` rỗng). Nên job
này là lớp **phòng xa** cho ngã đó, nhưng là lớp chặn **duy nhất** cho hai ngã còn lại. Chú thích
trong workflow ghi rõ quan hệ đó, kèm `MUST NOT` hạ ruleset - nếu một ngày cờ `strict` bị tắt thì
khoảng hở thành thật ngay, mà lúc đó không còn gì nhắc.

Thử âm 10 ca, đáng nhớ nhất: **API lỗi KHÔNG BAO GIỜ được coi là xanh** (chờ tiếp, hết giờ thì đỏ);
check đỏ đã chạy lại xanh thì ĐẠT còn xanh rồi chạy lại đỏ thì ĐỎ (lấy dòng mới nhất theo tên, đúng
cách ruleset xét); và tên gần giống (`Phân tích Rust nâng cao`) không tính nhầm cho `Phân tích Rust`.

**Tách 133 gói dev của wrangler khỏi cây dựng website.** Đo trên cùng một `package-lock.json`:

| Cây | Số gói |
| --- | --- |
| `apps/web` khi còn wrangler | 474 |
| `apps/web` sau khi tách | **341** |
| `tools/trien-khai` (chỉ wrangler) | 133 |

Không một byte nào trong 133 gói đó đi vào trang web, nhưng script `postinstall` của chúng vẫn chạy
trong mọi lượt `npm ci` để **dựng** - trên máy lập trình viên, và trong job CI chỉ kiểm kiểu với ngân
sách. Lý do đầy đủ ở [`tools/trien-khai/README.md`](../../tools/trien-khai/README.md).

Số đo sau khi tách: `astro check` **0 lỗi**, JS ban đầu vẫn **2,0 KB** gzip, tổng JS 5,7 KB, cổng
ngân sách và cổng ảnh OG đều đạt.

Nhân tiện vá ba advisory `css-what` mà Scorecard báo (`GHSA-2xp8-p559-r942`, `GHSA-4x64-245j-54h4`,
`GHSA-9j36-46c5-8qff`): gói ở 7.0.0, vá ở 8.1.0, mà `css-select` và `svgo` còn ghim `^7.0.0` nên
phải ép bằng `overrides`. `npm audit` nay **0 lỗ hổng**, bản dựng vẫn xanh với css-what 8.

### 1.3. Hồ sơ OpenSSF Best Practices (C1)

`docs/certification/openssf-best-practices.{md,json}`, **67 tiêu chí: 59 Met, 6 N/A, 2 Unmet**. Tệp
`.json` là thứ dùng để điền biểu mẫu; tệp `.md` là bản cho người đọc. Hai dòng `Unmet` đều là tiêu
chí **SUGGESTED** nên **không chặn mức `passing`**: `version_tags` (chưa có thẻ git nào vì chưa phát
hành, tự khỏi ở P9) và `dynamic_analysis` (chưa chạy fuzzer).

Soạn hồ sơ lộ ra **ba việc phải sửa trước đã**, cả ba đã sửa trong phiên - xem mục 2.

---

## 2. Ba thứ soạn hồ sơ C1 lộ ra, đều là lỗi thật

### 2.1. `SECURITY.md` ở gốc repo là bản sao NGUYÊN VĂN chính sách của repo bộ quy ước

`diff SECURITY.md .standards/SECURITY.md` khớp **từng ký tự**. Hậu quả không phải chuyện câu chữ:

| Chỗ sai | Nội dung |
| --- | --- |
| Mục 1 | Mô tả phạm vi repo bộ quy ước: "chứa quy ước, design token và script đồng bộ, **không chứa mã nguồn sản phẩm**" - trong khi đây là repo mang trọn mã sản phẩm |
| Mục 2 | Liệt kê phiên bản `13.x` của **bộ quy ước** thay vì phiên bản TsuLich |
| Ba liên kết | Trỏ `docs/SECURITY_BASELINE.md` và `docs/SYNC.md`, là đường dẫn **không tồn tại** trong repo này (ở đây chúng nằm dưới `.standards/`) |
| **English summary** | Chỉ người báo lỗ hổng sang `tsumind-org/tsumind-standards/security/advisories/new` - **nhầm repo** |

Dòng cuối là nặng nhất: một người tìm được lỗ hổng trong lõi lịch sẽ nộp báo cáo vào kho quy ước.

Đã viết lại cho TsuLich: phạm vi đúng (lõi Rust, app Android, website), ba đặc điểm kiểm được trong
mã (không tài khoản, không gọi mạng, đúng hai quyền Android), bảng phân mức độ lấy ví dụ của chính
sản phẩm, và một câu tách bạch **"sai ngày âm không phải lỗ hổng bảo mật"** để báo cáo lỗi chức năng
không bị đẩy nhầm vào kênh riêng tư.

> **`MUST NOT` chép `SECURITY.md` thẳng từ `.standards/` xuống gốc repo con.** Gói đồng bộ có mang
> `SECURITY.md`, nhưng bản đó là chính sách **của repo trung tâm**, không phải mẫu điền. Repo con nào
> chép nguyên văn là đang công bố một kênh báo lỗ hổng trỏ sai chỗ. Đáng kiểm ở mọi repo khác của hệ.

### 2.2. Private Vulnerability Reporting chưa hề được bật

`gh api repos/tsumind-org/app-lich/private-vulnerability-reporting` trả `{"enabled": false}`, trong
khi `SECURITY.md` đã công bố đó là **kênh ưu tiên**. Tức đường dẫn `security/advisories/new` mà chính
sách mời người ta dùng sẽ không mở ra biểu mẫu nào. Đã bật bằng `PUT` cùng đường dẫn.

> **Mẹo dùng lại được**: phiên P3 bật Dependabot, Secret Scanning và Push Protection nhưng bỏ sót PVR
> vì nó **không** nằm trong khối `security_and_analysis` mà `gh api repos/<o>/<r>` trả về - phải hỏi
> riêng một đường dẫn khác. Kiểm bảo mật repo `MUST` hỏi cả hai chỗ, đừng tin một lượt gọi.

### 2.3. `README.md` và `CONTRIBUTING.md` không có mục tiếng Anh

Ba tiêu chí của biểu mẫu đòi tài liệu tiếng Anh: `description_good`, `english`,
`contribution_requirements`. Đã thêm mục `English summary` vào `README.md` (gồm bảng tra nhanh và câu
nói rõ dự án nhận báo lỗi bằng tiếng Anh) và mục `English` vào `CONTRIBUTING.md` (gồm khối
**Acceptance requirements** liệt kê đúng những gì một thay đổi phải thoả).

Việc này **không** trái quy ước tiếng Việt: `AGENT_PROTOCOL.md` mục 6.4 nói về ngôn ngữ **trao đổi**,
còn đây là mục dành cho người ngoài hệ sinh thái. Mục tiếng Việt vẫn là phần chính của cả hai tệp.

---

## 3. Sự cố trong phiên

### 3.1. Lượt triển khai xanh nhưng `lich.tsumind.com` không phân giải

Bản dựng lên đúng `lich-tsumind.pages.dev`, còn tên miền riêng thì chưa ai gắn vào project. Rà độc
lập PR #7 đã **cảnh báo trước chính xác** điều này khi chỉ ra `pages project create` không có tuỳ
chọn gắn tên miền; lúc đó tôi mới chỉ hạ câu nói quá trong tài liệu, chưa làm phần việc thật.

Thêm nữa, wrangler 4.173.1 **không có lệnh `pages domain`** nào cả (`wrangler pages --help` chỉ liệt
kê `dev`, `functions`, `project`, `deployment`, `deploy`, `secret`, `download`), nên đường duy nhất
là gọi thẳng API. PR #8 thêm bước đó: chạy lại được nhiều lần, và khi tên miền chưa `active` thì in
ra **đúng bản ghi CNAME cần tạo tay** thay vì đỏ mơ hồ.

**Kết quả đo thật của bước đó** (lượt chạy 18:35 ngày 13/12/2026, sau khi PR #8 gộp):

```
Chưa gắn lich.tsumind.com, gắn bây giờ.
  đã nhận: lich.tsumind.com (trạng thái initializing)
Trạng thái hiện tại của lich.tsumind.com: initializing
```

Tức **API đã nhận tên miền** và token `Cloudflare Pages: Edit` **đủ quyền**, không cần cấp thêm gì.
Nhưng tên miền đứng mãi ở `initializing` và sau **hơn 10 phút** vẫn không phân giải ⇒ zone
`tsumind.com` **không nằm cùng tài khoản Cloudflare** với project Pages, nên Cloudflare không tự
sinh được bản ghi. Việc còn lại là **một** bản ghi CNAME, chỉ chủ dự án làm được - `logs/STATE.md`
mục 👤 điểm 8 có bảng đầy đủ.

Điểm đáng giữ: bước đó **không làm đỏ** lượt phát hành vì chuyện này, chỉ phát `::warning::` rồi in
bảng CNAME. Website vẫn lên sóng, và người đọc log biết ngay phải làm gì.

> > **Mẹo dùng lại được**: "lượt triển khai xanh" `MUST NOT` được coi là "website lên sóng". Cổng
> nghiệm thu thật là một lượt gọi HTTP vào **đúng tên miền sản phẩm**, không phải màu của lượt chạy CI.

**Phiên này đã làm nốt phần làm được** (PR #12): bước nay tự tra zone, kiểm bản ghi, và tạo CNAME
nếu chưa có. Lượt chạy thật 14/12/2026 tách bạch đúng hai nửa:

```
Tên miền lich.tsumind.com đã gắn vào project, không gắn lại.
Không thấy zone tsumind.com trong phạm vi của token.
```

Nửa đầu xong (token đủ *Account* `Pages Write`), nửa sau không: token **không nhìn thấy** zone
`tsumind.com`. Hai việc này cần **hai quyền khác nhau**, và đó là điểm mấu chốt mà bản trước bỏ sót.

**Kết thúc**: chủ dự án tạo tay bản ghi CNAME ngày 14/12/2026, và `https://lich.tsumind.com` đã lên
sóng - 9 trang đều 200, chứng thư hợp lệ, đủ header.

> **Bẫy đáng nhớ**: ngay sau khi bản ghi DNS xuất hiện, trang trả **522** vài phút. Đó là quãng
> Cloudflare cấp chứng thư cho tên miền tuỳ chỉnh, **không phải hỏng**. Lần đầu gặp rất dễ tưởng
> bản ghi sai rồi đi sửa lung tung. Bước gắn tên miền nay in sẵn câu cảnh báo đó ra log.

Token triển khai vẫn **không** có quyền *Zone*, nên nếu phải dựng lại hạ tầng từ đầu thì bản ghi
CNAME vẫn là việc tay. Muốn tự động hẳn: cấp cho token thêm *Zone* -> `DNS` -> `Edit` trên zone
`tsumind.com`. `logs/STATE.md` mục 👤 điểm 8 có cảnh báo về chuyện token gắn với một người dùng.

### 3.2. Bộ quy ước lên 13.90.0 giữa phiên

Cổng `Cổng kiểm quy ước` của PR #8 đỏ vì bản sao còn ở 13.89.0 - cổng đối chiếu **trực tiếp** với bản
trung tâm nên nó đỏ độc lập với nội dung PR. Đã đồng bộ, token đổi nên đã sinh lại và kiểm artifact
phụ thuộc (`build-flutter-tokens.py --kiem` báo `design_tokens.dart` khớp nguồn token).

**Phiếu `HD-TZ3MC` vẫn chưa xong**: `grep -c tsulich .standards/tokens/products.css` trả **0**, nên
lớp bản sắc đỏ Tết tạm trong `apps/web/src/styles/global.css` còn phải giữ.

> **Mẹo dùng lại được**: cổng quy ước có thể đỏ vì **thượng nguồn phát hành bản mới**, không phải vì
> PR sai. Thấy `LỖI: repo đang dùng quy ước X, bản mới nhất là Y` thì chạy `sync-standards.sh` rồi
> commit riêng theo `SYNC.md` mục 3.2, đừng đi dò diff của chính mình.

---

## 4. Việc MỚI phiên này mở ra

### 4.1. ✅ Trang chủ đánh dấu ngày DỰNG là "hôm nay" - ĐÃ SỬA XONG trong phiên

Chủ dự án uỷ quyền chọn hướng, nên phiên này làm luôn. **Ba tầng, và tầng nào cũng phải sửa** - bỏ
sót một tầng là lỗi còn nguyên một phần:

| Tầng | Lỗi | Sửa ở |
| --- | --- | --- |
| Bản dựng | `date` trần lấy ngày theo múi giờ máy dựng, mà runner chạy UTC | PR #10 |
| Nhịp dựng lại | `schedule` hằng tháng, trong khi thẻ ngày cũ đi theo **ngày** | PR #12 |
| Trình duyệt | `syncWithClock` chỉ so **tháng**, nên cùng tháng thì không vẽ lại | PR #11 |

Tầng thứ ba hoá ra là **hai lỗi chồng nhau**, và đây là phần đáng ghi nhất: ngoài việc chỉ so tháng,
`state.selectedDay` còn được khởi tạo bằng `findTodayOrFirst()`, tức bằng **ngày hôm nay**, trong
khi DOM đang hiện **ngày dựng**. Hai thứ lệch nhau ngay từ lúc khởi tạo, nên **dù sửa lỗi so tháng
thì phép so `state.selectedDay !== day` vẫn thấy "không có gì đổi" và bỏ qua**. Nay khởi tạo bằng
`markedDay()`, đọc thẳng ô mà bản dựng đã đánh dấu.

Nhánh cùng-tháng cố ý **không** gọi `showMonth`: số liệu cả tháng đã nằm sẵn trong trang, gọi nó sẽ
kéo 28 KB wasm cho việc không cần, phá lời hứa "chỉ xem tháng hiện tại thì không tải một byte wasm
nào" ghi ở đầu tệp.

**Thử nghiệm quyết định**: dựng một trang tĩnh đánh dấu **ngày 13** trong khi hôm nay là **14**, mở
bằng Chrome thật. Vòng đỏ nhảy sang ô 14, thẻ hiện "14/12, Mùng 6 tháng 11 năm Bính Ngọ, ngày Nhâm
Tuất", và **CLS vẫn 0** - phép vẽ lại chỉ ghi chữ vào các ô `data-field` có sẵn và bật tắt một
class, không chèn hay bỏ phần tử nào.

Nhịp dựng lại chọn `37 17 * * *` = **00:37 giờ Việt Nam**. Hai điều đáng giữ: `0 0 * * *` cho "đẹp"
sẽ rơi vào 07:00 sáng giờ Việt Nam, tức bảy tiếng đầu mỗi ngày trang vẫn mang ngày hôm trước; và
phút `:37` tránh quãng đầu giờ, nơi GitHub ghi rõ lượt `schedule` có thể bị hoãn vì tải cao.

> `MUST` biết: GitHub **tự tắt** lượt `schedule` của repo công khai khi repo không có hoạt động nào
> trong 60 ngày. Một nhịp hằng ngày chết im lặng đúng là kiểu hỏng mà nhịp này sinh ra để diệt.

### 4.2. 🟠 Lỗi tương phản điều hướng trong app, và cổng kiểm mới chưa nối vào CI

13.90.0 mang theo cổng `check-giao-dien-app.py` (ADR-0033, `DESIGN_SYSTEM.md` mục 1.1), **chưa nối
vào `.github/workflows/standards.yml`**. Chạy thử trên repo này thì nó bắt **một lỗi thật**:

```
LỖI apps/mobile/lib/theme/app_theme.dart:127: A1 NavigationBarThemeData có indicatorColor
    mà thiếu iconTheme
Đã kiểm 58 tệp: 1 vi phạm
```

`indicatorColor: primary.withValues(alpha: 0.14)` là một viên chỉ báo **rất nhạt**, mà không đặt
`iconTheme:` thì biểu tượng tab đang chọn lấy màu mặc định Material 3 (`onSecondaryContainer`) - đúng
ca "biểu tượng gần như vô hình" mà cổng sinh ra để bắt.

**Chưa sửa có chủ đích**: đây là mã giao diện, mà `AGENTS.md` mục B.5 bắt phải **nhìn lại từng ảnh**
trên thiết bị, trong khi giả lập đang không khởi động được vì KVM. Sửa mù rồi khai "xong" là đúng thứ
bộ quy ước cấm. Hướng sửa đã rõ: thêm `iconTheme: WidgetStateProperty.resolveWith(...)` trả `primary`
khi `selected` và `textSecondary` khi không, cho **cả bản sáng và bản tối**.

**Làm cùng một lượt với việc nối cổng vào CI.** Nối trước khi sửa là CI đỏ ngay, nên hai việc đi
chung một PR.

### 4.3. Điểm Scorecard đầu tiên: 6,9/10 (đích ADR-0012 là >= 7)

Đo 13/12/2026 trên `49b4d92`. Ba mục kéo điểm xuống, **không mục nào đòi sửa mã**:

| Mục | Điểm | Vì sao, và khi nào tự khỏi |
| --- | --- | --- |
| `Maintained` | 0 | "Repo tạo trong vòng 90 ngày" - tự khỏi theo thời gian |
| `CII-Best-Practices` | 0 | Chưa có huy hiệu - tự khỏi khi **C1** được cấp (mục 1.3) |
| `Code-Review` | 1 | Mới 3 PR có người duyệt trên mẫu 30 - tự khỏi khi repo tích đủ PR |

`Vulnerabilities` 7/10 là ba advisory `css-what` đã vá trong phiên này, nên lượt chấm tuần sau sẽ lên
10. Cộng với C1 được cấp, điểm sẽ qua mốc 7 mà không phải làm gì thêm. `Packaging` và
`Signed-Releases` trả `-1` (không áp dụng) vì chưa có bản phát hành nào - hai mục đó về ở **P9**.

### 4.4. Hạn xoay khoá token Cloudflare: khoảng 12/01/2027

Không mới, nhưng nay đã **thật sự có tác dụng** vì lượt `schedule` đã chạy được. `SECURITY_BASELINE.md`
mục 12.2 giới hạn token ghi production tối đa 30 ngày. Token hết hạn sẽ làm lượt dựng lại định kỳ
**hỏng im lặng**. Chi tiết ở `logs/STATE.md` mục 👤 điểm 6.

---

## 5. `MUST NOT` tích luỹ, đọc trước khi sửa phần triển khai

Nối tiếp tám dòng ở `BG-U3PQW` mục 5. Mọi dòng dưới đây đều có một lần hỏng thật đứng sau.

1. **`MUST NOT` quay lại `cloudflare/wrangler-action`.** Action đó nạp `CLOUDFLARE_API_TOKEN` vào
   `process.env` **rồi mới** chạy `npm i wrangler@4`, không ghim, không `--ignore-scripts`.
2. **`MUST NOT` khai `env:` secret ở cấp job** trong workflow triển khai. Thứ bảo đảm "bước `npm ci`
   không thấy secret" là `env:` khai ở **phạm vi bước**, KHÔNG phải thứ tự các bước.
3. **`MUST NOT` dùng `grep` trên bảng kẻ khung của wrangler để so khớp tên project.** `grep -w` coi
   dấu gạch nối không phải ký tự cấu thành từ nên `lich-tsumind` khớp luôn `lich-tsumind-staging`, và
   `grep` quét cả cột `Project Domains`. Dùng `--json` cộng `jq` trên đúng khoá `"Project Name"`.
4. **`MUST NOT` tin rằng `set -o pipefail` chữa được ca "lệnh đầu ống chết".** Nó đổi mã thoát chứ
   không đổi ngã rẽ: trong `if A | B`, A chết vẫn rơi vào nhánh `else`. Phải tách ba trạng thái.
5. **`MUST NOT` gộp mã thoát `4`, `5`, `127` của `jq` vào nhánh "không tìm thấy".** `jq -e` chỉ dùng
   `0` cho "đúng" và `1` cho "false/null"; mọi mã khác là "không trả lời được".
6. **`MUST NOT` viết `ds=$(lenh)` rồi đọc `$?` ở dòng sau** trong `run:` của Actions. Shell là
   `bash -e {0}`, nên phép gán thất bại **giết cả bước** trước khi dòng `rc=$?` kịp chạy. Khuôn đúng
   là `ds=$(lenh) || rc=$?`.
7. **`MUST NOT` bỏ `--force` khỏi `pages project create`.** Cờ đó khai `hidden: true` nên `--help`
   không liệt kê, nhưng yargs vẫn phân giải và nhánh uỷ nhiệm sang Workers có tôn trọng nó. Tôi đã
   từng khẳng định ngược lại **trong chú thích workflow**, và rà độc lập phải sửa lại.
8. **`MUST NOT` hạ `strict_required_status_checks_policy` hay thêm `bypass_actors`** vào ruleset
   `protect-default-branch`. Job `cho-ci` chỉ **nhân đôi** lớp bảo đảm đó cho ngã `push`, không thay
   thế nó.
9. **`MUST NOT` coi lỗi API là "chưa có check" trong cổng chờ CI.** Hỏng theo hướng mở ở đúng chỗ đó
   là triển khai mã chưa qua CI.
10. **`MUST NOT` đo LCP bằng một lượt Lighthouse duy nhất.** Biến thiên đo được tới vài trăm mili
    giây; `MUST` 3 lượt lấy trung vị.
11. **`MUST NOT` để một lời gọi `jq` trần trong bước gắn tên miền.** Ống trần hay phép gán trần
    thất bại sẽ giết cả bước dưới `bash -e` (đo được mã thoát 5 và 127), và khối hướng dẫn CNAME
    không kịp in ra - tức mất đúng thứ người đọc log cần. Dùng `|| true` cho ống chỉ in log, hoặc
    `|| rc=$?` cho phép gán.
12. **`MUST NOT` tin mã thoát của `curl` là đủ để biết Cloudflare đã thành công.**
    `--fail-with-body` chỉ bật từ HTTP 400 trở lên, nên một lượt trả **200 kèm `"success": false`**
    đi lọt. Mọi lượt gọi `MUST` qua `phong_bi_ok`.
13. **`MUST NOT` coi "có bản ghi trùng tên" là "có bản ghi đúng".** Một `A` trỏ máy chủ cũ hay một
    `CNAME` trỏ project khác đều làm trang không bao giờ lên, mà nếu chỉ đếm `length` thì log đọc
    vào lại thấy yên tâm. Xét cả `type`, `content` và `proxied`.
14. **`MUST NOT` đặt `cron` theo giờ UTC tròn cho "dễ nhớ".** `0 0 * * *` rơi vào 07:00 sáng giờ
    Việt Nam. Và tránh quãng đầu giờ: GitHub ghi rõ lượt `schedule` có thể bị hoãn lúc tải cao.
15. **`MUST NOT` thêm một nhánh "im lặng" vào bước gắn tên miền mà không dựng bảng chân trị đầy
    đủ.** Bước đó cố ý không bao giờ đỏ, nên `::warning::` là kênh báo hiệu DUY NHẤT; một nhánh
    chặn thiếu điều kiện sẽ dập cảnh báo cho cả những trạng thái nặng như `khong-thay` và `error`.
    Đã xảy ra thật ở bản đầu của PR #16. **Im lặng sai nặng hơn ồn ào sai.**
16. **`MUST NOT` tin con số của một giàn thử giả lập chưa đối chiếu với số lượt gọi thật.** Bước
    chạm endpoint `/domains` **bốn** lượt trên đường tên miền chưa gắn (GET kiểm, POST gắn, hai
    lượt `bao_trang_thai`), nên giàn thử đếm theo URL mà không tách phương thức sẽ lệch một bậc và
    đè nhầm lượt. Một con số 0 từ giàn thử sai trông y hệt một con số 0 từ phép sửa đúng.
17. **`MUST NOT` để phép kiểm cần quyền MẠNH hơn chặn phép kiểm cần quyền YẾU hơn.** Đọc trạng thái
    tên miền chỉ cần *Account* `Pages Write`, còn khối zone cần *Zone* `DNS Edit`; gộp hai thứ làm
    một khiến bước thoát sớm và không bao giờ in trạng thái, đúng lúc cần nhất.

---

## 6. Trạng thái phase sau phiên này

| Phase | Trạng thái |
| --- | --- |
| P0, P1, P2, P3, P4c, P5, P6, P7 | ✅ xong |
| **P4** | 🔸 website **đã lên sóng ở đúng `https://lich.tsumind.com`** và tiêu chí **LCP/CLS đã đo xong** trên chính tên miền đó (mục 1.1). Việc còn lại duy nhất: **video giới thiệu 30-90 giây** (`PRODUCT_POLICY.md` mục 5), vẫn chặn vì máy không có `ffmpeg` để xuất WebM cạnh MP4 |
| **P8** | ⛔ chặn: chưa có máy Android thật; thêm việc 4.2 (tương phản điều hướng) |
| **P9** | 🔸 phần triển khai website **XONG TRỌN VẸN**: CI tự dựng, tự triển khai, tự gắn tên miền, tự tạo DNS khi đủ quyền, dựng lại hằng ngày; bản ghi CNAME chủ dự án đã tạo 14/12/2026 và `https://lich.tsumind.com` đã lên sóng. Phần ký + đóng gói vẫn chặn vì chưa có khoá ký |
| P10 | 🔸 hồ sơ Play đã soạn; nộp chặn sau P9 |
| P11 | ⬜ chưa bắt đầu; **không** bị chặn kỹ thuật - vẫn là phase lớn duy nhất làm được ngay |

Huy hiệu: **C1 soạn xong chờ 👤 nộp**, **C2 đã bật** (6,9/10, sẽ qua 7 mà không phải làm gì thêm),
C3 chờ khoá ký, C8 đã soạn, **C9 làm được ngay khi tên miền `active`** (Search Console + Bing).

---

## 6b. Việc nào làm được NGAY, việc nào phải chờ

Bảng này để phiên sau khỏi mất thời gian dò.

| Việc | Chờ ai | Ghi chú |
| --- | --- | --- |
| **P11 sổ tay ghi chú** | **không chờ ai** | Phase lớn duy nhất không bị chặn. Bộ máy nhắc việc ở P6 đã dựng sẵn chỗ cắm, xem `BG-U5HTN` mục 6 |
| **C9 Search Console + Bing** | không chờ ai | `lich.tsumind.com` đã lên, `sitemap.xml` và `robots.txt` đều 200 |
| Nối `check-giao-dien-app.py` vào CI **và** sửa lỗi tương phản điều hướng | không chờ ai về mã, nhưng `MUST` nhìn trên thiết bị | Hai việc đi **chung một PR**: nối cổng trước khi sửa là CI đỏ ngay. Xem `logs/STATE.md` mục 👤 điểm 10 |
| Ba PR Dependabot #1, #2, #3 | không chờ ai | #3 là bump **major** TypeScript nên theo ADR-0024 cần cả `--da-ra` lẫn `--ra-doc-lap` |
| Lỗi bản ghi `A` proxied + hai góp ý nhỏ | không chờ ai | Gộp làm một PR. `logs/STATE.md` mục 👤 điểm 9 |
| Xoá lớp bản sắc tạm | chờ phiếu `HD-TZ3MC` | Kiểm bằng `grep -c tsulich .standards/tokens/products.css`; 14/12/2026 vẫn trả **0** |
| **P8** đo trên máy thật | chờ máy Android cắm USB | Chặn toàn bộ P8 |
| **P9** phần ký + đóng gói | chờ khoá ký (nhóm D-06) | Ngoài phạm vi agent kể cả khi được uỷ quyền |
| Nhìn một thông báo nhắc việc nổ thật | chờ mở khoá màn hình hoặc đăng nhập lại | KVM mất quyền giữa phiên |
| Nộp hồ sơ C1 | chờ chủ dự án đăng nhập bestpractices.dev | Hồ sơ đã soạn xong, chỉ việc điền theo tệp JSON |

## 7. Đọc gì trước khi bắt tay

1. `AGENTS.md` mục B.4 và B.5
2. `logs/STATE.md` - mục 👤 (chín điểm, hai điểm mới là 7 và 9), và mục "Sự cố"
3. Phiếu này mục 5 - **mười dòng `MUST NOT`**, cộng tám dòng ở `BG-U3PQW` mục 5
4. `docs/ARCHITECTURE.md` mục 10.8 (nhịp dựng lại của trang dựng sẵn) trước khi đụng việc 4.1

```bash
export JAVA_HOME="$HOME/.local/opt/jdk-21.0.13.1+2"
export PATH="$HOME/.local/opt/flutter/bin:$HOME/.cargo/bin:$PATH"
export ANDROID_HOME="$HOME/Android/Sdk"
source ~/.nvm/nvm.sh && nvm use      # trong apps/web và tools/trien-khai
```

## 8. Kết quả xử lý

Phiên đóng **14/12/2026**. Mười một PR gộp (#7 tới #17), mỗi PR chạm workflow production đều qua
rào chắn làn C của ADR-0020 với một lượt rà độc lập thật bằng subagent opus.

**Rà độc lập bắt được bốn điểm chặn gộp mà tôi không tự thấy.** Đây là phần đáng giá nhất của phiên,
nên ghi lại cả bốn:

| PR | Điểm chặn gộp |
| --- | --- |
| #7 | Hai lỗi trong bước kiểm secret và bước bảo đảm project (`grep -qw` khớp nhầm, `list` chết rơi vào nhánh tạo) |
| #12 | Thân POST dùng tên con `"lich"` thay vì FQDN - nếu API thi hành theo nghĩa đen thì **mục đích chính của PR không đạt** |
| #15 | Tên miền `active` mà vẫn giục tạo tay bản ghi đã tồn tại - **365 cảnh báo sai mỗi năm** |
| #16 | Cờ `DA_TAO` dập cảnh báo cho **mọi** trạng thái khác `active`, gồm `khong-thay` và `error` |

Hai điểm cuối cho thấy tôi sai **cả hai chiều** trên cùng một bước: ồn ào sai rồi im lặng sai.

**Ba lần tôi khẳng định sai và bị bác bằng bằng chứng**: cờ `--force` của `pages project create`
(tôi bảo không có, thực ra khai `hidden: true`); lý do bỏ khoá `timezone:` (tôi bảo sợ bị bỏ qua im
lặng, thực ra lược đồ từ chối khoá lạ bằng một lượt đỏ); và số lượt chạm endpoint `/domains` (tôi
bảo ba, thực ra bốn trên đường tên miền chưa gắn).

**Hai lần tôi tự tạo lỗi rồi tự bắt được**: dấu huyền quanh `active` trong chuỗi nháy kép (bash sẽ
thực thi), và giàn thử giả lập đè giá trị từ lượt thứ hai thay vì lượt cuối - lỗi thứ hai suýt làm
tôi kết luận một phép sửa đúng là không ăn.
