# PHIẾU BÀN GIAO - widget, nhắc việc, icon app và phông tự lưu trữ (P6 + P7 xong)

- **Mã phiếu**: BG-U3PQW (mã tạm, máy này chưa có sổ phiếu)
- **Từ**: agent-tsulich (phiên P6 + P7) - **Đến**: phiên sau
- **Thời điểm**: 01:30 13/12/2026
- **Trạng thái**: HOÀN THÀNH
- **Nhánh git**: `feat/p7-icon-app-va-phong` (sáu commit)

Phiếu này khép **Phase P6** và **Phase P7**. Phiếu trước: `BG-TZ8NQ` (P4c website).

## 1. Việc đã làm xong

### 1.1. Widget màn hình chính (P6)

Ô lịch hôm nay: ngày dương cỡ lớn, thứ, ngày âm, can chi, tên ngày lễ. Đổi theo nền sáng hoặc tối
của máy. Bấm vào mở app.

Widget chạy trong tiến trình **launcher** nên **không gọi được lõi Rust** - lõi đi qua cầu nối của
Flutter, mà Flutter engine chỉ sống khi app mở. Cách làm:

```
app mở → lõi Rust tính 60 ngày → MethodChannel → SharedPreferences riêng của widget
                                                          │
                                       AppWidgetProvider đọc và vẽ
```

Hết quãng 60 ngày, widget hiện lời nhắc **mở app** chứ `MUST NOT` tự suy ra ngày âm.

### 1.2. Nhắc việc tại chỗ (P6)

Báo trước **mùng 1**, **ngày rằm** và **ngày lễ Việt Nam**; chọn được báo trước 0-3 ngày và giờ
nhắc. Toàn bộ chạy trong thiết bị.

**Phạm vi cố ý không có lời nhắc người dùng tự đặt.** Lời nhắc tự đặt mang chữ người dùng gõ (tên
giỗ, việc riêng) tức **D2**, mà `docs/ARCHITECTURE.md` mục 6 bắt buộc mã hoá bằng kho khoá hệ điều
hành - chủ dự án đã chốt việc đó sang **P11** cùng sổ tay ghi chú. Bộ máy báo thức và thông báo đã
dựng xong ở đây; P11 chỉ việc thêm một nguồn mốc nữa vào `dungMocNhac`.

### 1.3. Icon app Android (P7)

20 tệp PNG qua năm mật độ + 2 tệp khai adaptive + 1 tệp màu nền, sinh từ **cùng bản gốc** với
favicon của website.

| Lớp | Tệp |
| --- | --- |
| Legacy (API < 26) | `mipmap-*/ic_launcher.png` 48-192, ô vuông bo góc nền trắng |
| Launcher tròn (API 25) | `mipmap-*/ic_launcher_round.png` |
| Adaptive lớp trước | `mipmap-*/ic_launcher_foreground.png` 108-432 |
| Adaptive lớp đơn sắc | `mipmap-*/ic_launcher_monochrome.png` (icon theo chủ đề Android 13+) |
| Khai | `mipmap-anydpi-v26/ic_launcher*.xml`, `values/ic_launcher_background.xml` |

### 1.4. Phông tự lưu trữ (P7)

Be Vietnam Pro nét 400/500/600/700, subset `latin` + `vietnamese`, kèm `@font-face` dự phòng có
`size-adjust` và ba override **đo thật**. Ba tệp khung hình đầu được `preload`.

### 1.5. Ảnh hồ sơ Google Play (P7)

`assets/store/play/anh-noi-bat-1024x500.png` và `icon-512.png`, sinh bằng
`scripts/sinh-anh-cua-hang.py`. Ảnh chụp điện thoại dùng lại bộ của website.

### Số đo cuối phiên

| Cổng | Kết quả |
| --- | --- |
| `flutter analyze --fatal-infos` | **Sạch**, 0 vấn đề |
| `flutter test` | **Xanh**, **66 test** (thêm 16 test mới) |
| `./gradlew :app:testDebugUnitTest` | **Xanh**, **10 test Kotlin** (bộ test đơn vị Kotlin đầu tiên của repo) |
| `flutter build apk --debug` | **Dựng được**, bốn ABI |
| `./scripts/check-android-permissions.sh` | **ĐẠT** - 4 quyền: 2 của app, 1 của androidx, 1 chỉ ở debug |
| `python3 -I scripts/check-brand-assets.py` | **ĐẠT** - gồm 20 tệp icon Android và 2 ảnh Play |
| `check-logo-nen.py` (gồm `res/`) | **0 vi phạm** trên 12 logo (10 icon có mặt nạ) |
| `npm run build` + `check:budget` (apps/web) | **ĐẠT** - JS ban đầu vẫn 2,0 KB gzip |
| `check-nen-tang-dung.py` (web + app + README) | **0 vi phạm** trên 45 tệp |
| `check-network-egress.sh` | **ĐẠT** |
| `./scripts/check-standards.sh` | **Đạt** (18 lưu ý, đều là mã phiếu tạm) |
| `gitleaks detect` | **Không rò rỉ** |

Bằng chứng ảnh chụp thật của icon trên hệ điều hành (`BRAND_ASSETS.md` mục 15.2 điểm 5):
`docs/brand/anh-chup/icon-app-android-danh-sach.png`.

## 2. Việc dang dở + bước tiếp theo CỤ THỂ

- [x] ~~Kiểm widget trên giả lập~~ - **xong 13/12/2026**: widget đặt được lên màn hình chính, hiện
      đúng dữ liệu lõi ở cả nền sáng và nền tối; bộ chọn hiện tên "Lịch hôm nay", cỡ 4x2, bản xem
      thử có nội dung. Ảnh: `docs/brand/anh-chup/widget-nen-sang.png` và `widget-nen-toi.png`.
      Hai lỗi tìm ra trong lúc kiểm (bản xem thử trống, receiver hiện nhầm lời nhắc) đã sửa.
- [ ] **Nhìn một thông báo nhắc việc nổ thật.** Đã kiểm được: hộp thoại xin quyền hiện đúng lúc
      bật tính năng; sau khi cho phép, `dumpsys alarm` cho thấy một báo thức `RTC_WAKEUP` đúng mốc
      `2026-12-22 07:00:00.000 window=+15m`. Chưa kiểm được phần `notify` vì phải đẩy đồng hồ máy
      ảo tới sát giờ đó, mà KVM mất quyền giữa phiên (xem mục 5). Cách làm khi có lại KVM:
      ```bash
      adb shell su 0 date 122206562026.00   # 22/12/2026 06:56
      # chờ ~5 phút, hoặc đặt giờ nhắc trong app về sát giờ hiện tại rồi chờ
      adb shell cmd statusbar expand-notifications
      ```
      `adb shell am broadcast` **không dùng được** để thử: receiver là `exported="false"` nên shell
      (uid khác) bị hệ chặn im lặng, `am` vẫn in `result=0`.
- [ ] **Xoá lớp bản sắc tạm** trong `apps/web/src/styles/global.css` khi phiếu `HD-TZ3MC` xong, rồi
      chạy lại `scripts/build-flutter-tokens.py` để **app** cũng đổi sang đỏ Tết, **và** cập nhật
      `android/app/src/main/res/values/colors.xml` của widget (5 màu, khai tay có chủ đích).
- [ ] **P8**: chạy trên máy thật (`arm64-v8a`, `armeabi-v7a`) và đo ngân sách khởi động nguội
      ≤ 1,5 giây + APK ≤ 25 MB mỗi ABI trên bản **release**. Chặn vì chưa có máy thật.
- [ ] **P9**: ký, đóng gói, bản kê phiên bản, triển khai website, đo LCP/CLS, video giới thiệu
      30-90 giây (cần `ffmpeg` - máy này không có - và nơi tự lưu trữ).
- [ ] **P10**: hồ sơ Google Play. Ảnh đã có sẵn ở `assets/store/`.

## 3. File liên quan / đang khóa

| Đường dẫn | Lý do | Còn khóa? |
| --- | --- | --- |
| (không có) | Đã nhả hết khoá trong `logs/LOCKS.md` | Không |

## 4. Yêu cầu gửi agent đang giữ khóa (nếu có)

Không có.

## 5. Cảnh báo và quyết định quan trọng

- **`MUST NOT` xin `SCHEDULE_EXACT_ALARM` hay `USE_EXACT_ALARM`.** Lời nhắc mức ngày dùng
  `setWindow` cửa sổ 15 phút là đủ. Cổng `check-android-permissions.sh` có danh sách `QUYEN_CAM`
  chặn hai quyền này, kể cả khi một gói bên thứ ba chèn vào.
- **`MUST NOT` đặt một báo thức cho mỗi mốc.** Android giới hạn số báo thức đang chờ của một app;
  đặt 120 ngày mốc một lượt là chạm trần và hệ **im lặng** bỏ bớt. Giữ cách hiện tại: một báo thức,
  nổ xong đặt tiếp.
- **`MUST NOT` cho widget tự suy ra ngày âm.** Nó không có lõi; đoán là sai, mà sai một ngày là
  người dùng mất Tết. Hết dữ liệu thì nhắc mở app.
- **`MUST NOT` sửa tay tệp icon, favicon, ảnh.** Tất cả sinh từ `scripts/sinh-tai-san-nhan-dien.py`,
  `scripts/sinh-anh-cua-hang.py`, `scripts/build-web-images.py`, `apps/web/scripts/sinh-og-image.py`.
- **Màu widget là bản sao có chủ đích** (`res/values/colors.xml` + bản `-night`): `RemoteViews` không
  đọc được token Dart. Đã ghi ở `AGENTS.md` mục B.4; đổi lớp bản sắc thì `MUST` sửa cả chỗ này.
- **Phông**: lớp token ghi `Inter` nhưng hệ không tự lưu trữ Inter ở đâu. Repo này theo bản đang
  chạy thật (`Be Vietnam Pro`) và ghi đè trong CSS của mình. `MUST NOT` quay về `Inter` cho tới khi
  phiếu `XD-TZ9FD` chốt và có bộ woff2 kèm theo.
- **`MUST NOT` dùng `chonMocKeTiep` để hiện thông báo.** Lúc báo thức nổ, `now` đã bằng hoặc muộn
  hơn `khi` của chính mốc đó, nên hàm này trả mốc SAU và người dùng đọc sai lời nhắc. Dùng
  `chonMocDenHan`. Đây là lỗi đã gặp thật ngày 13/12/2026; 10 test Kotlin canh chỗ này.
- **KVM có thể mất quyền giữa phiên**: `systemd-logind` chuyển ACL của `/dev/kvm` sang `lightdm`
  khi phiên đồ hoạ rời trạng thái `active`. Mở khoá màn hình là xong; muốn hết hẳn thì đăng xuất
  rồi đăng nhập lại một lần để nhận nhóm `kvm` (đã có trong `/etc/group`).
- Mọi cảnh báo của `BG-TY4RK` mục 5 và `BG-TZ8NQ` mục 5 vẫn còn hiệu lực.

## 6. Trạng thái cổng kiểm

- [x] `./scripts/check-standards.sh` đạt
- [x] Lint và test đạt (66 test Flutter, 10 test Kotlin, `analyze --fatal-infos` sạch)
- [x] Cổng quyền, tài sản nhận diện, logo, ngân sách web, nền tảng, egress đều đạt
- [x] `git status` sạch ngoài phạm vi bàn giao

## 7. Phiếu đã gửi đi trong phiên

| Phiếu | Nơi nhận | Việc |
| --- | --- | --- |
| `XD-TZ9FD` | `~/projects/tsumind/std-standards/logs/handover/` | Token ghi phông `Inter` trong khi cả hệ chạy `Be Vietnam Pro`; website chính thiếu bản sao giấy phép OFL cạnh tệp phông |
| `WEB-U2KDN` | `~/projects/tsudev/logs/handover/` | **Xin tích hợp TsuLich vào `tsumind.com/apps`** - bản đầy đủ, thay thế `WEB-TR7KQ` |
| `HD-TZ3MC` (từ phiên trước) | `~/projects/tsumind/std-standards/logs/handover/` | Lớp bản sắc `tokens/products/tsulich.json` |

Cả ba nơi nhận đều **chưa commit** - đúng `AGENT_PROTOCOL.md` mục 7.2: phiếu đặt vào repo nhận,
phiên của repo đó tự commit khi xử lý.

## 8. Kết quả xử lý (agent nhận điền sau khi thực hiện)

-
