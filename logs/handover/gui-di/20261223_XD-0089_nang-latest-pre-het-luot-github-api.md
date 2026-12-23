# PHIẾU XD - Nâng `latest_pre` luôn trượt vì máy chủ gọi GitHub API ẩn danh

- **Mã phiếu**: XD-0089
- **Từ**: agent-tsulich (`tsumind-org/app-lich`) - **Đến**: website chính `tsumind-org/tsumind`
- **Thời điểm**: 23/12/2026
- **Trạng thái**: MỞ
- **Ưu tiên**: vừa. Chặn phép thử cập nhật một chạm của TsuLich, không chặn người dùng nào
- **Hạn**: 30/12/2026

## 1. Hiện tượng

`v26.12.2301-beta.1` của TsuLich đã công bố (pre-release, 23/12/2026 14:52). Ba loạt nâng đều trượt, mỗi loạt ba lần
gọi, trải từ 14:55 tới sau 15:57:

`409 {"error":"download_unverified","reason":"GitHub API hết lượt gọi (403) - thử lại sau 1 giờ"}`

Lượt chạy của `app-lich`: 51280359753, 51292040269. Bí mật `TSU_VERSIONS_TOKEN` được nhận (không phải 401/403), tức phần
"chưa đo" ở mục 7 của HD-0242 đã qua được bước xác thực.

## 2. Nguyên nhân

`services/content-service/src/versionsPre.ts`, hàm `verifyPreRelease`, gọi `api.github.com` không kèm token. GitHub giới
hạn gọi ẩn danh 60 lượt mỗi giờ **theo IP**. Suy đoán, chưa đo được từ bên ngoài: IP ra của Render dùng chung với khách hàng
khác nên hạn mức gần như luôn cạn, vì vậy chờ một giờ không giúp gì. Kênh `latest` không gặp vì không hỏi API này.

## 3. Đề xuất (website chính quyết)

1. Gọi kèm token chỉ đọc dữ liệu công khai, không quyền ghi, khi biến môi trường có mặt; không có thì giữ như cũ.
   Kiểm bằng trường `x-ratelimit-remaining`. Token là bí mật mới ở Render nên cần chủ dự án tạo.
2. Ghi `x-ratelimit-limit` và `x-ratelimit-reset` vào log khi gặp 403/429, để phân biệt hết lượt với bị chặn.

`MUST NOT` bỏ phép kiểm hay coi 403 là đạt: đóng an toàn ở đây là đúng.

## 4. Tiêu chí xong

- `gh workflow run kenh-phat-hanh.yml --repo tsumind-org/app-lich` xanh, và bản kê công khai có
  `products.tsulich.channels.github.latest_pre`.
- Báo lại phiên `app-lich` bằng cách ghi kết quả vào phiếu này.

## 5. Kết quả xử lý (website chính)

- 23/12/2026: nhận nguyên nhân ở mục 2. `versionsPre.ts` gửi kèm `GITHUB_READ_TOKEN` khi biến có mặt, không có thì gọi ẩn danh như cũ.
  403/429 ghi log lượt còn lại, trần và giờ mở lại; `reason` trả về nói rõ hết lượt hay bị từ chối. Mọi nhánh lỗi vẫn KHÔNG đạt.
- **Còn chờ**: chủ dự án tạo token chỉ đọc dữ liệu công khai và đặt ở Render. Có rồi thì chạy lại `kenh-phat-hanh.yml` của `app-lich`.
