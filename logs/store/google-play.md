# Nhật ký Google Play - TsuLich

App `com.tsumind.tsulich`, mã trên Play Console `4976078160376333737`.

## 25/12/2026 - tạo app, điền hồ sơ, chưa gửi duyệt

Mỗi mục lưu xong đều tải lại trang và đọc lại giá trị.

| Mục | Giá trị đã khai | Trạng thái |
| --- | --- | --- |
| Tên nhà phát triển (cả tài khoản) | TsuMIND, trước đó là TsuDEV | Đã lưu |
| Tạo app | TsuLich - Lịch âm dương; tiếng Việt; Ứng dụng; Miễn phí; tắt "tự động bảo vệ" | Đã tạo |
| Trang cửa hàng | Mô tả ngắn và đầy đủ theo `docs/store/google-play.md` mục 2; biểu tượng, ảnh đầu trang, 5 ảnh chụp nền sáng | Đã lưu |
| Danh mục, thẻ | Năng suất; Lịch, Sổ tay, Năng suất, Công cụ | Đã lưu |
| Liên hệ | `lienhe@tsumind.com`, `https://lich.tsumind.com`; không khai số điện thoại | Đã lưu |
| Quảng cáo | Không | Đã lưu |
| Thông tin đăng nhập | Không có phần nào bị hạn chế | Đã lưu |
| Phân loại nội dung | 9 câu đều "Không"; kết quả từ 3 tuổi trở lên | Đã hoàn tất |
| Đối tượng | 13-15, 16-17, 18 trở lên | Đã lưu |
| Mã nhận dạng cho quảng cáo | Không | Đã lưu |
| Ứng dụng của chính phủ | Không | Đã lưu |
| Tính năng tài chính, sức khoẻ | Không có | Đã lưu |
| Tư cách người bán | Có, theo tài khoản | Đã lưu |
| An toàn dữ liệu | Không thu thập, không chia sẻ | Đã lưu |
| Chính sách quyền riêng tư | `https://tsumind.com/privacy/tsulich` | Đã lưu |
| Khoá ký ứng dụng | Khoá có sẵn của TsuLich, vân tay trùng tệp ghim | Đã đổi, trước lần tải gói đầu tiên |
| Thử kín, kênh Alpha | `26122501 (26.12.2501-beta.1)`, Việt Nam, ghi chú phát hành tiếng Việt | **Nháp**: không có lỗi, cảnh báo duy nhất là chưa có người thử |

**Tài khoản agent** (phiếu `HD-0271`): mời ngày 25/12/2026, chỉ app TsuLich, quyền hết hạn **25/03/2027**. Được xem thông tin app, phát hành lên kênh thử, quản
lý kênh và người thử, sửa trang cửa hàng, sửa tờ khai chính sách. Không có quyền quản trị, tài chính, phát hành công khai, khoá ký. Đã đăng nhập thử: chỉ thấy
TsuLich, nút đổi khoá ký bị khoá, không xem được danh sách người dùng.

Còn lại, theo thứ tự:

1. ✅ Workers Logs của `tsumind` đang tắt: đọc qua API Cloudflare 25/12/2026, `observability` rỗng, `logpush` là `false`, không có Tail Worker
   (`STORE_SUBMISSION.md` mục 4.1.1 bước 2). Đọc lại ngay trước lần gửi duyệt, vì thiết lập này bật tay được.
2. Thử kín với ít nhất 12 người trong 14 ngày.

"Chế độ xuất bản có quản lý" đang tắt: duyệt xong là thay đổi tự lên. Cân nhắc bật trước lần gửi đầu.
