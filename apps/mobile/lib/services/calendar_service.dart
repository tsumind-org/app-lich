/// Hợp đồng giữa lớp giao diện và lõi lịch.
///
/// Giao diện chỉ biết interface này, không biết lõi nằm ở thư viện động nào hay
/// gọi qua cầu nối gì. Nhờ vậy test widget chạy được với một bản cài đặt giả mà
/// không cần nạp thư viện Rust, và nếu sau này đổi cầu nối thì chỉ một tệp phải
/// sửa (`LANGUAGE_SELECTION.md` mục 5.2 điểm 5: tách giao diện khỏi lõi).
library;

import '../models/calendar_day.dart';

/// Nguồn số liệu lịch.
///
/// Mọi phương thức có thể ném [CalendarException] kèm thông báo tiếng Việt lấy
/// nguyên văn từ lõi: ngày không tồn tại, ngày ngoài dải hỗ trợ, tháng nhuận
/// không có trong năm đó.
abstract interface class CalendarService {
  /// Nạp lõi. Gọi được nhiều lần, lần sau không làm gì.
  Future<void> ensureReady();

  /// Dải năm âm lịch mà lõi đã kiểm chứng.
  Future<SupportedYears> supportedYears();

  /// Thông tin một ngày dương lịch.
  Future<CalendarDay> dayInfo(DateTime solarDate);

  /// Thông tin mọi ngày của một tháng dương lịch.
  ///
  /// Dùng hàm này cho màn lịch tháng: lõi dựng bảng tháng âm một lần rồi tra,
  /// thay vì tính lại cho từng ô ngày.
  Future<List<CalendarDay>> monthInfo(int solarYear, int solarMonth);

  /// Đổi một ngày âm lịch sang ngày dương lịch.
  Future<SolarDate> lunarToSolar({
    required int lunarYear,
    required int lunarMonth,
    required int lunarDay,
    required bool lunarLeap,
  });

  /// Tóm tắt một năm âm lịch.
  Future<LunarYearSummary> lunarYearInfo(int lunarYear);

  /// Hai mươi bốn tiết khí của một năm dương lịch.
  Future<List<SolarTermDay>> solarTermDays(int solarYear);
}
