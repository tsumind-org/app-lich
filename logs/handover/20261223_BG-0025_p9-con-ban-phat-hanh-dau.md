# PHIẾU BÀN GIAO - P9 còn bản phát hành đầu tiên

- **Mã phiếu**: BG-0025
- **Từ**: agent-tsulich, máy chính - **Đến**: phiên sau
- **Thời điểm**: 23/12/2026
- **Trạng thái**: ĐÓNG (25/12/2026)

## 1. Đã xong

| PR | Nội dung |
| --- | --- |
| #52 | Cổng phiên bản, cập nhật một chạm, quyền mạng, hai khoá ký |
| #53 | Vá lỗ hổng `domutils` trong cây dựng website |
| #54 | Workflow phát hành, `app-integrity.json`, phiếu này |

Thiết kế, kết quả thử và quy tắc phát hành: `docs/ARCHITECTURE.md` mục 12.

## 2. Đang chờ

1. ✅ Sao lưu hai khoá ký: xong 23/12/2026.

HD-0242 coi như xong phần chuẩn bị: Environment `versions`, ruleset thẻ và `TSU_VERSIONS_TOKEN` đều đã có.

## 3. Việc kế tiếp khi mục trên xong

1. ✅ Xong 23/12/2026, `v26.12.2301-beta.1`. Đổi `version` ở `apps/mobile/pubspec.yaml` và `appVersion` ở `lib/main.dart` sang `YY.M.DDNN-beta.1`, chuyển mục
   "Chưa phát hành" của `CHANGELOG.md`, gộp PR, đẩy thẻ. **Thẻ đầu phải là bản thử**: bước ký chưa chạy lần nào.
2. ✅ Duyệt job `ky` ở Environment `release`: **chủ dự án bấm trên GitHub**. `duyet-moi-truong.py` không dùng được
   ở đây, vì tài khoản agent không phải người duyệt.
3. ⏳ Bản thử hai `v26.12.2302-beta.1` đã công bố, chờ `XD-0089` để thử cập nhật trong app. Cài APK từ Release lên máy thật Android 14 trở xuống, rồi cập nhật lên bản thử thứ hai: đây là nhánh tự mở lại chưa
   thử. Bản thử thứ hai phải tăng `NN` (`ARCHITECTURE.md` mục 12.8).
4. ✅ Xong 23/12/2026, `v26.12.2305`, phiếu `WEB-0047`; còn thử trên điện thoại (`logs/STATE.md` điểm 33). Ra bản ổn định; khối tải về trên website: đường trên miền `lich.tsumind.com`, kèm SHA-256, không lộ GitHub
   (`logs/STATE.md` điểm 26). Gửi phiếu `WEB`.
5. P10: tách biến thể `play` trước khi nộp (`docs/PLAN.md`).

## 4. Uỷ quyền của chủ dự án (23/12/2026)

- "Tôi ủy quyền cho phép bạn tự động thực hiện tất cả các bước cần thiết tiếp theo cho đến khi hoàn thành tất cả
  task/phase mà không cần hỏi lại."
- "tôi ủy quyền cho phép bạn tự tạo khóa ký APK/khóa ký gói cập nhật Ed25519, và chọn phương án/giấy phép chuyên
  nghiệp/an toàn bảo mật tuyệt đối." Đã dùng: hai khoá đã tạo, phần dùng lại cấp theo MIT.

## 5. Bẫy đã gặp

- **Thử phím Quay lại bằng `adb shell am start -n`** (không có hành động LAUNCHER): cùng loại với mở từ widget. Mở từ
  biểu tượng thì Android giữ activity, lỗi không lộ ra.
- **Đổi giờ máy ảo để ép kiểm lại**: chờ 2 giây sau phím HOME rồi mới đổi, nếu không app chưa kịp ghi lúc xuống nền.
- Nhóm `kvm`: bật giả lập qua `sg kvm -c "..."`.
- Kho khoá nháp cũng bị hook chặn đọc, nên bước ký của workflow không thử được trên máy này.

## 6. Prompt mở phiên sau

```
Đọc AGENTS.md, logs/STATE.md và phiếu BG-0025 trong logs/handover/. Kiểm việc đang chờ ở mục 2; xong rồi thì làm mục 3.
Khoá file vào logs/LOCKS.md trước khi sửa. Trả lời bằng tiếng Việt.
```

## 7. Kết quả

**Đóng 25/12/2026.** Mục 3.1, 3.2, 3.4 xong 23/12/2026. Mục 3.5 xong phần mã ở PR #69, phần nộp ở `docs/PLAN.md` "Phase P10b".
Mục 3.3 xong 23/12/2026 trên Android 13 (`docs/ARCHITECTURE.md` mục 12). Còn thử bản **chính thức** trên điện thoại,
theo dõi ở `logs/STATE.md` điểm 33.
