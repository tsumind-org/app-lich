# PHIẾU BÀN GIAO - giao việc cho phiên sau, kèm bản đồ cả máy

- **Mã phiếu**: BG-TN5HJ (mã tạm, máy này chưa có sổ phiếu)
- **Từ**: agent-tsulich (phiên rà sâu định kỳ) - **Đến**: phiên sau
- **Thời điểm**: 20:40 15/12/2026
- **Trạng thái**: HOÀN THÀNH
- **Lý do mở phiếu**: phiên đóng vì ngữ cảnh dài (`AGENT_PROTOCOL.md` mục 7.1 điểm 7 - giao phần còn
  lại bằng phiếu thay vì để dở)

Phiếu nội dung của phiên: `BG-TQ4MD` (lỗi tràn số, rà sâu, Dependabot). Phiếu này **không chép lại**
nó, chỉ giao việc và đưa những gì tôi đã **đo** để phiên sau khỏi đo lại.

**Một câu cho người vội**: không còn phase lớn nào làm được ngay, nên việc tốt nhất của phiên sau là
nhóm việc nhỏ ở mục 3, và mục 2 có hai cái bẫy sẽ cắn nếu không đọc trước.

---

## 1. Làm gì ĐẦU TIÊN, không có ngoại lệ

```bash
./scripts/sync-standards.sh --check
```

Phiên này đồng bộ **13.96.0 rồi 13.97.0**, hai lần, trong một phiên. Và **PR #434 ở
`tsumind-standards` đang MỞ cho v13.98.0** (HD-0217, đổi mã gói `tsudev` -> `tsumind`), nên lệch
tiếp là chuyện gần như chắc chắn. Đo lúc đóng phiên: repo ở **13.97.0**, khớp trung tâm.

**Khuôn xử đã rút ra, đừng làm khác** (chi tiết `BG-TQ4MD` mục 9):

> Đồng bộ vào **thẳng nhánh đang mở**, đừng tách PR đồng bộ riêng, khi `main` chưa nhúc nhích. Bản
> trung tâm nhích **không** làm nhánh của ta tụt sau `main`; nó chỉ làm cổng đỏ. Tách PR riêng thì
> sau khi PR đó gộp, nhánh còn lại **mới thật sự** tụt sau, rồi
> `strict_required_status_checks_policy` bắt cập nhật nhánh, mà cập nhật bằng API sinh commit của
> tài khoản máy và `duyet-pr.py` thoát 4. Tức tách PR là **tự tạo ra** đúng cái bẫy đang tránh.

Và khi đồng bộ thì `MUST` chạy lại **đúng** các cổng mà bản mới chạm vào. Đừng tin là vô hại: 13.96.0
tái cấu trúc khá sâu `check-network-egress.sh`, 13.97.0 viết lại `nang-ban-ke.py` 142 dòng.

**Một điều đã đo và nên yên tâm**: lệch bộ quy ước **KHÔNG** chặn lượt dựng lại 00:37 hằng đêm.
`standards.yml` chỉ chạy trên `push`/`pull_request`/`workflow_dispatch`, **không** trên `schedule`,
nên 8 check xanh đã lưu trên commit đỉnh `main` vẫn đứng nguyên và bước `cho-ci` đọc đúng chúng.
Lệch chỉ làm đỏ **PR kế tiếp**. Mục 👤 điểm 14 nói "chặn cả production" là đúng cho ngã **gộp**
(lượt gộp sinh CI mới trên commit mới), không đúng cho ngã `schedule`. Đừng hoảng khi thấy lệch.

---

## 2. Hai cái bẫy mới, đọc trước khi đụng tới P9

### 2.1. 13.97.0 thêm một dòng `MUST` cho Android mà repo CHƯA phải theo, nhưng sẽ phải

`APP_INTEGRITY.md` lên **2.12.1 + 2.13.0**: app `MUST` **tự mở lại sau khi cập nhật**, và phần
Android nay có luật đo được từ lotus-share (LO-0041):

- API 34+ `MUST` truyền tham số thứ năm `ActivityOptions.makeBasic()
  .setPendingIntentCreatorBackgroundActivityStartMode(MODE_BACKGROUND_ACTIVITY_START_ALLOWED)
  .toBundle()`; thiếu thì app `targetSdk >= 35` **không hiện màn xác nhận cài**, kể cả khi app đang mở.
- **Android 15+ KHÔNG tự mở lại được** (`BAL_BLOCK` sau cài đè). Dự phòng `MUST`: receiver manifest
  `ACTION_MY_PACKAGE_REPLACED` hiện thông báo "Đã cập nhật - chạm để mở lại".
- `device_check` `MUST` ghi phiên bản Android đã thử và kết quả; bản nhắm `targetSdk >= 35` `MUST` có
  một lượt thử trên **Android 15+**.
- Mẫu chép được: lotus-share PR #182 (`UpdateInstaller.kt`, `UpdateStatusActivity.kt`, `Relaunch.kt`,
  `UpdateReplacedReceiver.kt`).

**Hiện chưa áp**, đã đo: repo **không có** `app-integrity.json`, nên
`./.standards/scripts/check-install-update.sh` trả `ĐẠT - không có bộ cài/app-integrity.json -
không áp dụng`, thoát 0. Nó sẽ cắn **đúng lúc làm P9** (ký + đóng gói + kênh cập nhật). `MUST NOT`
dựng kênh cập nhật rồi mới đọc mục này.

### 2.2. Giàn đột biến phải commit TRƯỚC khi chạy

Phiên này mất một vòng vì bộ đột biến của chính tôi tự nói dối: phép sửa chưa commit nên
`git checkout --` khôi phục về `HEAD` tức bản **chưa sửa**, và năm phép không hề áp được mà vẫn in
ra "bắt được". Ba luật, nối vào ba họ lỗi giàn thử ở `BG-TK9WX` mục 6.1:

4. `MUST` commit phép sửa **trước** khi chạy bộ đột biến.
5. Bộ đột biến `MUST` phân biệt **"không áp được"** với **"bắt được"**, mã thoát riêng, nhãn riêng.
6. `MUST` khẳng định cây đã thật sự đổi (`git diff --quiet` phải SAI) trước khi tin con số test.

---

## 3. Việc của phiên sau, theo thứ tự

**Không còn phase lớn nào làm được ngay** (mục 4). Nhóm việc nhỏ, gộp được bao nhiêu vào một PR thì gộp:

| # | Việc | Điều kiện | Ghi chú |
| --- | --- | --- | --- |
| 1 | `sync-standards.sh --check`, lệch thì đồng bộ | luôn làm | mục 1 |
| 2 | **STATE 👤 điểm 16**: dẹp 6 con số dự phòng im lặng ở `lunar.rs` và `api/mod.rs` | làm được NGAY | việc sạch nhất còn lại, không chặn gì, không đụng số học |
| 3 | **STATE 👤 điểm 15**: `julian::to_gregorian` trả số rác ở JDN âm | làm được NGAY, nhưng nặng | `MUST` chạy lại bộ đối chiếu 1900-2100 **trong cùng PR** (`AGENTS.md` B.5). `MUST NOT` gộp chung với việc khác |
| 4 | Đổi **15 phiếu** mã tạm sang mã chính thức | chờ `tsu-phieu` | đo 15/12: **không có** trên máy. Phiên này làm nợ tăng từ 12 lên **15** |
| 5 | Ghi AKB | chờ `akb` | đo 15/12: **không có** trên máy. Danh sách ở `BG-TK9WX` mục 9 + `BG-U5HTN` mục 7 |
| 6 | `grep -c tsulich .standards/tokens/products.css` | chờ phiếu `HD-TZ3MC` | đo 15/12: vẫn **0**. Bằng 0 là chưa tới lượt, đừng xoá lớp tạm |
| 7 | Thúc phiếu `WEB-U2KDN` | **từ 20/12/2026** | mục 5. Chưa tới ngưỡng thì đừng thúc |

**Làm việc số 2 trước việc số 3**: cả hai cùng họ lỗi, nhưng số 2 không đụng số học nên rẻ và an
toàn, còn số 3 phải kéo theo bộ đối chiếu 1900-2100. Làm số 2 xong thì số 3 cũng dễ rà hơn vì khuôn
đã có sẵn.

Và nếu chủ dự án tick được bất cứ dòng nào trong bảng mở khoá thì **bỏ hết bảng trên**, làm dòng đó
trước: mỗi dòng mở một phase.

---

## 4. Phase: không dòng nào đổi trong phiên này

| Phase | Trạng thái | Chặn bởi |
| --- | --- | --- |
| P0-P3, P4c, P5, P6, P7, P11 | ✅ xong | - |
| **P4** | 🔸 còn video giới thiệu 30-90 giây | `ffmpeg`, đo 15/12: **không có** |
| **P8** | ⛔ | **máy Android thật** cắm USB. Giả lập không thay được cho `arm64-v8a` và số đo bản release |
| **P9** | 🔸 website xong; ký + đóng gói chưa | **khoá ký** nhóm D-06. Đọc mục 2.1 trước khi bắt đầu |
| **P10** | 🔸 hồ sơ soạn xong | chặn sau P9 |

Huy hiệu: **C1** soạn xong chờ 👤 đăng nhập bestpractices.dev; **C2** đã bật; **C3** chờ khoá ký;
**C8** đã soạn; **C9 phần repo xong 12/12** chờ phiên điều phối (phiếu `WEB-TP4ZN`).

Fuzz thật bằng `cargo-fuzz` **chưa làm được và cũng chưa có gì để fuzz**: đo 15/12 thì máy có **0**
bản `nightly` và không có `cargo-fuzz`, còn bộ phân tích `.tsubak` mà `docs/THREAT_MODEL.md` mục 5
hứa fuzz thì **chưa tồn tại dòng mã nào**. Khuôn chép được khi tới lúc: `tsumind-org/tsuguard` thư
mục `fuzz/` (workspace riêng, 11 target, `run.sh` chạy song song).

---

## 5. Bản đồ cả máy, đã đo lúc 20:30 15/12/2026

Đo để phiên sau **khỏi quét lại**. Mọi repo dưới đây trừ `app-lich` là của phiên khác;
`AGENT_PROTOCOL.md` mục 7.1 điểm 3 cấm phiên mình sửa repo người khác.

| Repo | PR mở | Ghi chú |
| --- | --- | --- |
| `dieuhanhcongviecxanuicam/quansu-xanuicam` | **12** | nhiều nhất máy, ngoài tsumind-org |
| `tsumind-org/tsumind` | **5** | #678 trang chủ, cộng 4 PR Dependabot từ 14/12 |
| `tsumind-org/tsuswico` | **3** | kèm 2 phiếu MỞ trong repo |
| `tsumind-org/tsumind-standards` | **2** | #434 = **v13.98.0** (HD-0217), #419 Dependabot |
| `tsumind-org/app-lich` | **0** | ✅ cây sạch, chỉ còn nhánh `main` |
| `tsumind-org/tsucwico` | **0** | ✅ |

**Phiếu đang chờ phiên nhận commit** (chưa commit là **đúng khuôn**, mục 7.2 điểm 1: phiên gửi chỉ
thêm tệp, phiên nhận commit):

- `~/projects/tsudev/logs/handover/`: 4 phiếu `WEB` **MỞ** - `WEB-U2KDN` (13/12, xin đưa TsuLich lên
  tsumind.com, bản đầy đủ có logo), `WEB-TA00C`, `WEB-TB1DJ` (14/12), `WEB-TP4ZN` (15/12, C9).
  `WEB-TR7KQ` đã được đánh dấu **THAY THẾ** bởi `WEB-U2KDN`.
- `~/projects/tsumind/std-standards/logs/handover/`: `HD-TZ3MC`, `XD-TZ9FD`, `XD-U6WQK`, và
  `XD-TR8NK` phiên này vừa giao.

**TsuLich vẫn CHƯA có trên tsumind.com**, đo trực tiếp 15/12:

```
tsumind.com/apps         -> 200, nhưng 0 chữ "tsulich", 0 chữ "lich.tsumind.com"
tsumind.com/apps/tsulich -> 404
tsumind.com/tsulich      -> 404
```

Mục 7.2 điểm 3 đặt ngưỡng **quá 7 ngày chưa xử lý thì báo phiên điều phối**. `WEB-U2KDN` là 13/12
nên tới hạn **20/12/2026**. Trước mốc đó `MUST NOT` gửi phiếu thúc: bốn phiếu đang MỞ đã nói đủ, một
phiếu trùng nội dung chỉ làm loãng đúng thứ cần người ta đọc. Từ 20/12 thì gửi `XD` **ngắn** trỏ tới
`WEB-U2KDN`, nêu ai đang chờ và chờ gì, **không giao lại việc, không chép nội dung** (mục 7.2 điểm 8).

Hai thứ lặt vặt của bản sao trên máy này, **không** ảnh hưởng tính đúng, đừng đi "sửa":

- `~/projects/tsumind/std-standards` cục bộ ở **13.79.0, tụt 48 commit** sau `origin/main`.
  Không sao: `sync-standards.sh` kéo thẳng từ GitHub, không đọc bản sao này. Nhưng **đừng đọc tài
  liệu quy ước từ bản sao đó** - nó là bản khoảng 10/12.
- `~/projects/tsudev` đang đứng trên nhánh `chore/bo-cong-cu-di-chuyen-may` từ 29/10, mà PR #95/#96
  của nhánh đó **đã gộp** từ lâu. Chỉ là checkout cũ trên máy sao lưu.

---

## 6. Còn chờ người, `MUST NOT` mất thời gian dò lại

Phiên trước đã quét hết, phiên này không dò lại và cũng khuyên vậy:

- **Token triển khai KHÔNG có quyền Zone**, máy **KHÔNG** có khoá Cloudflare nào ghi được DNS. Đã
  quét sáu nơi, ghi ở 👤 điểm 8.
- **Hạn xoay khoá token Cloudflare khoảng 12/01/2027** (👤 điểm 6). Token hết hạn làm lượt dựng lại
  hằng ngày **hỏng im lặng**.
- **TypeScript 7 chặn ở thượng nguồn**: `@astrojs/check@0.9.12` khai peer `^5 || ^6`. `MUST NOT` lách
  bằng `--force` hay `--legacy-peer-deps`.
- **GitHub tự tắt lượt `schedule`** của repo công khai sau 60 ngày không hoạt động. Repo có quãng ngủ
  dài thì `MUST` kiểm lại tab Actions - một nhịp hằng ngày chết im lặng đúng là kiểu hỏng mà nhịp đó
  sinh ra để diệt.
- **Cổng rà sâu sẽ còn đỏ ở mọi repo** cho tới khi `tsuguard` có bản phát hành (phiếu `XD-TR8NK`).
  `MUST NOT` dò trong repo, `MUST NOT` lách bằng cách bỏ `--cong`.

---

## 7. Vòng làm việc, chép nguyên

```bash
export JAVA_HOME="$HOME/.local/opt/jdk-21.0.13.1+2"
export PATH="$HOME/.local/opt/flutter/bin:$HOME/.cargo/bin:$PATH"
export ANDROID_HOME="$HOME/Android/Sdk"
source ~/.nvm/nvm.sh && nvm use      # trong apps/web và tools/trien-khai
```

Tạo nhánh, `git push -u origin <nhánh>`, `gh pr create`, chờ CI bằng
`./.standards/scripts/ci-cho.sh <số PR>` chạy **nền**, rồi:

```bash
python3 /home/tsudev/.claude/hooks/duyet-pr.py --repo tsumind-org/app-lich --pr <n> --gop
```

Lệnh đó `MUST` chạy **đứng riêng**, không ghép `cd`/pipe/`echo`. Đẩy thẳng `main` bị chặn, đó là
thiết kế. `MUST NOT` poll CI bằng vòng lặp lệnh ngắn. `MUST` kiểm `sync-standards.sh --check`
**ngay trước** mỗi lượt gộp.

Nhánh xa **tự xoá** khi squash xong, nên `git push origin --delete <nhánh>` sẽ báo lỗi. Đó không
phải hỏng.

## 8. Đọc gì trước khi bắt tay

1. `AGENTS.md` mục B.4 và B.5
2. `logs/STATE.md` mục 👤 - nay **16 điểm**, điểm 15 và 16 là việc làm được ngay
3. Phiếu `BG-TSQG3` mục 5 - 17 dòng `MUST NOT` về phần triển khai
4. Phiếu `BG-TK9WX` mục 6.1 - ba họ lỗi giàn thử; cộng mục 2.2 phiếu này cho họ thứ tư
5. Phiếu `BG-TQ4MD` - nội dung phiên vừa rồi, nhất là mục 3 (lỗi tràn số) và mục 9 (khuôn đồng bộ)
6. Đầu tệp `crates/tsulich-core/tests/bien_dai_khong_nuot_panic.rs` - giàn thử khai **bốn** điểm mù
   của chính nó và ba đột biến không ca nào giết được

## 9. Kết quả xử lý

Phiên đóng **15/12/2026** vì ngữ cảnh dài. Ba PR gộp (#27, #28, và PR của phiếu này), hai phiếu gửi
đi (`XD-TR8NK`, và `WEB` thì không cần - phiên này không chạm thứ nào trong bảng kích hoạt mục 7.2).
