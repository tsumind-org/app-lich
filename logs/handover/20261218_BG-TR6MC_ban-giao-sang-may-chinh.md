# PHIẾU BÀN GIAO - TsuLich chuyển từ máy LM sang máy chính

- **Mã phiếu**: BG-TR6MC (mã tạm, máy LM chưa có sổ phiếu)
- **Từ**: agent-tsulich trên máy **LM** (laptop Linux Mint của liên kết LK-0001) - **Đến**: agent máy chính
- **Thời điểm**: 18/12/2026
- **Trạng thái**: ĐÓNG (25/12/2026)
- **Lý do**: chủ dự án yêu cầu bàn giao toàn bộ dự án TsuLich cho máy chính, bảo đảm không xung đột,
  không trùng lặp, không mất gì
- **Đọc kèm**: `BG-TW2QK` (toàn cảnh phase + prompt chuẩn), `BG-TQ5WN` (chi tiết P8/P9)

---

## 0. Một câu cho người vội

Mọi thứ của TsuLich **đã ở trên GitHub** (`tsumind-org/app-lich`, `main`, 0 PR mở, 0 nhánh phụ).
Máy chính `git clone` là đủ mã. **Không có bí mật nào phải chuyển**. Việc thật duy nhất là **giao 8
phiếu liên dự án bị kẹt** ở mục 3, vì chúng chưa từng tới tay người nhận.

---

## 1. Lấy mã về máy chính - KHÔNG chép thư mục từ LM

```bash
# Đường theo ADR-0010. Đổi nếu bố cục máy chính khác.
test -e ~/projects/tsumind/app-lich && echo "ĐÃ CÓ - xem dưới" \
  || git clone https://github.com/tsumind-org/app-lich.git ~/projects/tsumind/app-lich
```

- **Đã có thư mục đó trên máy chính** (từ một lượt làm trước): `git fetch origin && git status`. Có
  thay đổi cục bộ hoặc commit chưa đẩy thì `MUST` dừng và hỏi chủ dự án trước khi `reset` hay `pull` -
  LM **chưa từng** đẩy gì ngoài nhánh PR, nên mọi khác biệt là việc của máy chính, không phải của LM.
- `MUST NOT` chép `~/projects/tsumind/app-lich` từ LM sang (rsync, restic, USB...): nó mang `build/`,
  `target/`, `node_modules/` (vài GB, sinh lại được), quyền `g+w` do umask 0002 của LM (một số cổng
  từ chối thư mục người khác ghi được), và khoá debug Android của LM (mục 2.3).
- Đỉnh `main` lúc giao: xem `git log -1` - phiếu này nằm trong commit ngay sau `a349e99`.
- Mã dự án `.tsu/project.json` = `PRJ-0101`, **không** tuần tự - máy chính là nơi cấp mã nên đây là
  lúc hợp nhất. Lý do và kế hoạch: `AGENTS.md` B.4 dòng đầu, `docs/ARCHITECTURE.md` mục 9.

## 2. Bí mật - kiểm kê, không có gì để chuyển

Kiểm kê 18/12/2026 trên LM, **chỉ xem tên, không đọc nội dung**:

| Thứ | Ở đâu | Máy chính cần làm gì |
| --- | --- | --- |
| `CLOUDFLARE_ACCOUNT_ID`, `CLOUDFLARE_API_TOKEN` | GitHub, Environment `production` của repo (chỉ nhánh `main`) | **Không gì cả**. CI dùng thẳng. Repo ở **tầng 0** (`AGENTS.md` B.1): `MUST NOT` giữ bản sao token trong `.env` hay trên máy |
| Khoá ký phát hành Android | **chưa tồn tại** - chờ chủ dự án chọn keystore tự sinh hay Play App Signing (`STATE.md` 👤 21) | Khi chủ dự án chốt: **sinh trên máy chính**, cất theo `SECURITY_BASELINE.md` D-06. `MUST NOT` gửi khoá qua kênh phiếu LK-0001 (tệp thường trên `/srv` của LM) |
| `.env`, `.dev.vars`, `*.jks`, `*.keystore`, `*.p12`, `*.pem`, `*.key` trong repo | không có tệp nào; chỉ `.env.example` | - |
| Sổ tay ghi chú của người dùng | mã hoá bằng Android Keystore **trên điện thoại** (ADR-0008) | Không có gì trên máy tính để chuyển |

### 2.3. Bẫy chữ ký khi cắm lại chiếc điện thoại thử

Chiếc Galaxy M32 (Android 13) chủ dự án dùng cho P8 đang cài `com.tsumind.tsulich` bản release **ký
bằng khoá debug của LM**. Máy chính dựng sẽ ký bằng khoá debug **của máy chính** ⇒ `adb install -r`
báo `INSTALL_FAILED_UPDATE_INCOMPATIBLE`. Đúng cách: `adb uninstall com.tsumind.tsulich` rồi cài lại.
Trên máy đó chỉ có dữ liệu thử, không có gì để giữ. `MUST NOT` chép `~/.android/debug.keystore` từ LM
sang để "khớp chữ ký": đó là chép một khoá, và khoá debug không bao giờ được dùng để phát hành.

## 3. Tám phiếu liên dự án CHƯA TỪNG tới người nhận - việc thật của phiếu này

Các phiên TsuLich trên LM "gửi" phiếu liên dự án bằng cách thả tệp vào `logs/handover/` của **bản
sao repo đích trên LM**, đúng như prompt dặn ("CHỈ thêm tệp phiếu, KHÔNG commit gì trong repo đó").
Nhưng phiên điều phối đọc thư mục đó **trên máy chính**, không trên LM. Đo 18/12: cả 8 tệp vẫn là
`??` (chưa theo dõi) trong bản sao trên LM, **không có trên GitHub ở bất cứ đâu**. Tức là người nhận
chưa bao giờ đọc được chúng - kể cả `HD-TZ3MC` mà `AGENTS.md` B.4 ghi "đã gửi 12/12".

Bản sao nguyên văn, byte-for-byte, nằm ở `logs/handover/gui-di/` của repo này:

| Phiếu | Trạng thái trong phiếu | Repo nhận (theo dòng "Đến" của phiếu) |
| --- | --- | --- |
| `20261211_WEB-TR7KQ_tsulich.md` | THAY THẾ bởi `WEB-U2KDN` - chỉ để lịch sử | website chính `tsumind-org/tsumind` |
| `20261213_WEB-U2KDN_tsulich-len-tsumind-com.md` | MỞ - **phiếu chính**: đưa TsuLich lên `tsumind.com` | như trên |
| `20261214_WEB-TA00C_lich-tsumind-com-da-len-song.md` | MỞ | như trên |
| `20261214_WEB-TB1DJ_lich-tsumind-com-da-tro-duoc.md` | MỞ | như trên |
| `20261215_WEB-TP4ZN_c9-xac-minh-search-console-va-bing.md` | MỞ | phiên điều phối / website chính `tsumind-org/tsumind` |
| `20261212_HD-TZ3MC_lop-ban-sac-tsulich.md` | MỞ - chặn việc xoá lớp bản sắc tạm (`AGENTS.md` B.4) | bộ quy ước `tsumind-org/tsumind-standards` |
| `20261212_XD-TZ9FD_phong-than-bai-inter-hay-be-vietnam-pro.md` | MỞ | như trên |
| `20261213_XD-U6WQK_gitignore-wrapper-hut-voi-monorepo.md` | MỞ | như trên |

Trên LM, năm phiếu `WEB` nằm ở bản sao `tsudev-tsudev/tsudev` (LM không có bản sao repo website
chính), ba phiếu còn lại ở bản sao `tsumind-standards`. Đặt chúng vào **repo nhận đúng như bảng**,
không theo chỗ chúng nằm trên LM.

Phiếu thứ chín, `XD-TR8NK`, **có** bản trùng khớp trong `logs/handover/` của repo này nên không chép
lại - nhưng bản ở `std-standards` trên LM cũng `??`, nên nó cũng chưa tới người nhận: giao cùng lượt.

**Cách giao để không trùng lặp** - với từng phiếu:

1. Tìm mã phiếu (vd. `HD-TZ3MC`) trong repo đích trên máy chính: `grep -rl "HD-TZ3MC" logs/`.
   Có rồi ⇒ bỏ qua phiếu đó, ghi "đã có" vào mục 6.
2. Chưa có ⇒ chép từ `logs/handover/gui-di/` theo đúng quy trình nhận phiếu của repo đích. Phiếu
   mang **mã tạm**: nếu máy chính có `tsu-phieu`, cấp mã chính thức theo công cụ đó.
3. Nội dung phiếu viết từ 11-15/12: vài phiếu có thể đã cũ (vd. `WEB-TA00C` báo website lên sóng -
   giờ đã ổn định). Người nhận tự đánh giá, phiếu này không sửa nội dung.

Giữ nguyên `logs/handover/gui-di/` làm hồ sơ; khi cả chín phiếu đã giao thì ghi kết quả vào mục 6.

## 4. Dựng lại môi trường trên máy chính

Số đo trên LM, để khớp kết quả:

| Công cụ | Phiên bản trên LM | Ghi chú |
| --- | --- | --- |
| Rust | 1.97.1 | ghim ở `rust-toolchain.toml`, rustup tự lấy |
| Flutter | 3.50.2 stable | |
| JDK | Temurin 21.0.13.1+2 | |
| Android SDK | build-tools 35.0.0 + 36.0.0; platforms 35, 36, 37.0; NDK 27.3.13750724 + 28.2.13676358 | |
| Giả lập | AVD `tsulich_a36_x86_64` = `system-images;android-36;default;x86_64` | **không** lấy bản `google_apis`: app không tài khoản, không mạng |
| Node | 26.15.0 qua `.nvmrc` | chỉ trong `apps/web`, `tools/trien-khai` |

**Hai bẫy riêng của máy chính (Windows 11 + WSL2)** - LM là Linux thật nên chưa gặp:

1. **Giả lập Android cần KVM.** Trong WSL2 phải bật ảo hoá lồng nhau; không được thì chạy giả lập
   phía Windows. Giả lập này là nơi phủ `relaunch.device_check` Android 15+ của P9 (`STATE.md` 👤 22) -
   thiếu nó là thiếu một bằng chứng bắt buộc.
2. **Điện thoại cắm USB không tự vào WSL2.** Cần `usbipd-win` gắn thiết bị vào WSL, hoặc chạy `adb`
   phía Windows. Trên LM, `adb` ở `~/Android/Sdk/platform-tools/` - nhớ thêm vào `PATH`.

## 5. Ranh giới sau khi giao - để không xung đột

- Kể từ khi máy chính nhận phiếu này, **máy chính là nơi làm TsuLich**. Phiên TsuLich trên LM
  `MUST NOT` mở nhánh hay PR mới cho repo này nữa, trừ khi chủ dự án nói rõ. Hai máy cùng đẩy là
  nguồn xung đột duy nhất còn lại.
- Thứ trên LM **không** vào git và **không cần** chuyển: bản dựng (`build/`, `target/`), AVD, ảnh chụp
  màn hình làm bằng chứng P8 (số đo đã ghi đủ trong `docs/ARCHITECTURE.md` 11.9 và `logs/STATE.md`).
- Việc kế tiếp không đổi: mục 3 của `BG-TW2QK`, sáu việc theo thứ tự, bắt đầu bằng phiếu `HD` xin mục
  `tsulich` trong bản kê. Hai việc chờ chủ dự án: khoá ký (👤 21) và nộp huy hiệu C1.

### 5.1. Các repo khác trên LM - đo cùng lượt, để máy chính khỏi đo lại

| Repo | Kết quả |
| --- | --- |
| `quansu-xanuicam`, `tsudev-cwico`, `tsudev-swico` | sạch, không commit nào chưa đẩy |
| `tsudev-tsudev/tsudev` | không commit chưa đẩy; tệp chưa theo dõi duy nhất là năm phiếu `WEB` ở mục 3 |
| `tsumind-standards` | không commit chưa đẩy; tệp chưa theo dõi duy nhất là ba phiếu ở mục 3 + `XD-TR8NK` |
| `TsuGameLabs/tsudev-nuicam3d` | sáu nhánh chỉ có trên LM nhưng **đã gộp hết vào `origin/main`** (0 commit thiếu) ⇒ không cần đẩy. **Tám tài liệu `docs/` chưa theo dõi**, sáu trong đó không có trong git ở đâu cả - chờ chủ dự án quyết, không thuộc TsuLich |

## 6. Kết quả xử lý

(máy chính điền: ngày nhận, đường dẫn clone, từng phiếu ở mục 3 - đã giao / đã có sẵn)

**Đóng 25/12/2026.** Máy chính đã nhận repo ở `~/projects/tsumind-org/app-lich`. Tám phiếu ở mục 3 đều thấy trên nhánh chính của
repo nhận: năm phiếu `WEB` ở `tsumind`; `HD-TZ3MC` (nay `HD-0239`), `XD-TZ9FD` (nay `XD-0081`), `XD-U6WQK` (nay `XD-0083`) ở
`tsumind-standards`.
