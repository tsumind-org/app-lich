/// Cài đặt [CalendarService] chạy trên lõi Rust thật.
///
/// Mọi hàm của cầu nối là **đồng bộ** (`#[frb(sync)]` ở phía Rust): phép tính
/// một tháng lịch mất vài trăm micro giây nên không cần đẩy sang luồng khác, và
/// đồng bộ thì giao diện không phải vẽ trạng thái chờ cho từng ô ngày.
///
/// Lớp này cũng là nơi duy nhất biết hợp đồng JSON của cầu nối; phần còn lại
/// của app chỉ thấy kiểu Dart ở `models/calendar_day.dart`.
library;

import 'dart:convert';

import '../models/calendar_day.dart';
import '../src/rust/api/calendar.dart' as rust;
import '../src/rust/frb_generated.dart';
import 'calendar_service.dart';

/// Nguồn số liệu lịch dựa trên lõi Rust qua `flutter_rust_bridge`.
class RustCalendarService implements CalendarService {
  /// Tạo một nguồn số liệu lịch.
  RustCalendarService();

  bool _ready = false;

  @override
  Future<void> ensureReady() async {
    if (_ready) {
      return;
    }

    await RustLib.init();

    // Lớp chặn panic ở biên API chỉ chạy khi bản dựng dùng `panic = "unwind"`.
    // Bản dựng sai cấu hình sẽ làm một lỗi nội bộ sập cả app thay vì thành một
    // thông báo, nên phát hiện ngay lúc khởi động còn hơn phát hiện trên máy
    // người dùng (`TESTING_QUALITY.md` mục 5, phiếu KN-0021).
    if (!rust.panicGuardWorks()) {
      throw const CalendarException(
        'Bản dựng lõi lịch thiếu lớp chặn lỗi nội bộ. Đây là lỗi cấu hình bản dựng, '
        'không phải lỗi của thiết bị.',
      );
    }

    _ready = true;
  }

  @override
  Future<SupportedYears> supportedYears() async {
    await ensureReady();
    return SupportedYears.fromJson(_object(rust.supportedYearsJson()));
  }

  @override
  Future<CalendarDay> dayInfo(DateTime solarDate) async {
    await ensureReady();
    return _guard(() {
      final String json = rust.dayInfoJson(
        solarYear: solarDate.year,
        solarMonth: solarDate.month,
        solarDay: solarDate.day,
      );
      return CalendarDay.fromJson(_object(json));
    });
  }

  @override
  Future<List<CalendarDay>> monthInfo(int solarYear, int solarMonth) async {
    await ensureReady();
    return _guard(() {
      final String json = rust.monthInfoJson(
        solarYear: solarYear,
        solarMonth: solarMonth,
      );
      return _array(json).map(CalendarDay.fromJson).toList(growable: false);
    });
  }

  @override
  Future<SolarDate> lunarToSolar({
    required int lunarYear,
    required int lunarMonth,
    required int lunarDay,
    required bool lunarLeap,
  }) async {
    await ensureReady();
    return _guard(() {
      final String json = rust.lunarToSolarJson(
        lunarYear: lunarYear,
        lunarMonth: lunarMonth,
        lunarDay: lunarDay,
        lunarLeap: lunarLeap,
      );
      return SolarDate.fromJson(_object(json));
    });
  }

  @override
  Future<LunarYearSummary> lunarYearInfo(int lunarYear) async {
    await ensureReady();
    return _guard(() {
      final String json = rust.lunarYearInfoJson(lunarYear: lunarYear);
      return LunarYearSummary.fromJson(_object(json));
    });
  }

  @override
  Future<List<SolarTermDay>> solarTermDays(int solarYear) async {
    await ensureReady();
    return _guard(() {
      final String json = rust.solarTermDaysJson(solarYear: solarYear);
      return _array(json).map(SolarTermDay.fromJson).toList(growable: false);
    });
  }

  /// Đọc một đối tượng JSON.
  Map<String, dynamic> _object(String json) =>
      jsonDecode(json) as Map<String, dynamic>;

  /// Đọc một mảng đối tượng JSON.
  Iterable<Map<String, dynamic>> _array(String json) =>
      (jsonDecode(json) as List<dynamic>).cast<Map<String, dynamic>>();

  /// Đổi lỗi của cầu nối thành [CalendarException] mang thông báo tiếng Việt.
  ///
  /// Lõi trả `Result<String, String>`, nên `flutter_rust_bridge` ném
  /// `AnyhowException` với chuỗi lỗi nguyên văn. Lớp giao diện `MUST NOT` phải
  /// biết kiểu ngoại lệ của cầu nối, nên quy về một kiểu ở đây.
  T _guard<T>(T Function() work) {
    try {
      return work();
    } on CalendarException {
      rethrow;
    } catch (error) {
      throw CalendarException(_message(error));
    }
  }

  /// Lấy thông báo tiếng Việt ra khỏi ngoại lệ của cầu nối.
  String _message(Object error) {
    final String raw = error.toString();
    // `AnyhowException` in ra dạng `AnyhowException(<thông báo>)`.
    final Match? wrapped = RegExp(r'^\w*Exception\((.*)\)$', dotAll: true).firstMatch(raw);
    return wrapped?.group(1)?.trim() ?? raw;
  }
}
