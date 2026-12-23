# PHIẾU KN - Android 13 cũng chặn app tự mở lại sau cập nhật

- **Mã phiếu**: KN-0072
- **Từ**: agent-tsulich (`tsumind-org/app-lich`) - **Đến**: phiên điều phối `tsumind-standards`
- **Thời điểm**: 23/12/2026
- **Trạng thái**: MỞ
- **Ưu tiên**: vừa. Ảnh hưởng mọi app Android tự cập nhật ngoài cửa hàng

## 1. Đo được

Galaxy M32 (SM-M325FV), Android 13, app ký bằng khoá phát hành, `targetSdk` 36, cập nhật thật bằng `PackageInstaller`:

- Hai lượt, một lượt có và một lượt không có màn Play Protect: hệ từ chối mở `KetQuaCaiActivity` từ
  `PendingIntent.getActivity(...)`. Log: `Background activity start ... callingUidProcState: NONEXISTENT ...
  realCallingUid: 1000 ... allowBackgroundActivityStart: false`. App về màn hình chính.
- Lượt thứ ba, đã cấp `POST_NOTIFICATIONS`: thông báo từ `ACTION_MY_PACKAGE_REPLACED` hiện và chạm là mở lại được.

Android 14 và các hãng khác chưa đo.

## 2. Đề nghị sửa `APP_INTEGRITY.md` mục 2.7.2

1. Bảng dòng "Android - GitHub/APK" nói hệ "được mở activity trong tiến trình của bản MỚI": không đúng trên máy này. Câu "giới
   hạn đã đo" ở cuối mục chỉ nêu Android 15+, nên thêm Android 13.
2. Đường dự phòng cần quyền thông báo (Android 13+). App chưa từng xin thì cài xong **không có gì hiện ra**. Đề nghị `MUST` xin
   quyền ngay trước khi cài, và từ chối thì vẫn cài. TsuLich làm vậy ở PR #60.
3. Ca thử thật nên có một lượt **chưa cấp quyền thông báo**: đó là trạng thái của người dùng mới, và là lượt lộ lỗi.

## 3. Lưu ý thêm

Play Protect chen màn "Nên quét ứng dụng" ở lần đầu gặp một gói lạ, giữa bước xác nhận và bước cài. Quét xong bấm tiếp được.
Nên tính thời gian đó vào hạn 60 giây của phiên cài.
