/// Nguồn số liệu lịch giả, dùng cho test widget.
///
/// Dữ liệu ở đây **sinh từ lõi Rust thật** rồi chép vào (xem phần ghi chú của
/// từng mẫu), nên test widget vẫn chạy trên số liệu đúng mà không cần nạp thư
/// viện động - thứ không có trong môi trường test của Flutter trên máy chủ.
library;

import 'package:tsulich/models/calendar_day.dart';
import 'package:tsulich/services/calendar_service.dart';

/// Nguồn số liệu lịch giả.
class FakeCalendarService implements CalendarService {
  /// Tạo nguồn giả.
  ///
  /// `failWith` khác `null` thì mọi phương thức ném [CalendarException] mang
  /// thông báo đó, để test được nhánh lỗi của giao diện.
  FakeCalendarService({this.failWith});

  /// Thông báo lỗi mà nguồn này luôn ném ra, `null` nghĩa là chạy bình thường.
  final String? failWith;

  /// Số lần [monthInfo] đã được gọi, để test khẳng định không tính lại thừa.
  int monthInfoCalls = 0;

  /// Số lần [dayInfo] đã được gọi.
  int dayInfoCalls = 0;

  /// Số lần [lunarYearInfo] đã được gọi.
  int lunarYearInfoCalls = 0;

  /// Số lần [solarTermDays] đã được gọi.
  int solarTermDaysCalls = 0;

  void _maybeFail() {
    final String? message = failWith;
    if (message != null) {
      throw CalendarException(message);
    }
  }

  @override
  Future<void> ensureReady() async => _maybeFail();

  @override
  Future<SupportedYears> supportedYears() async {
    _maybeFail();
    return const SupportedYears(minYear: 1900, maxYear: 2100);
  }

  @override
  Future<CalendarDay> dayInfo(DateTime solarDate) async {
    _maybeFail();
    dayInfoCalls += 1;
    return _day(solarDate.day, solarDate.month, solarDate.year);
  }

  @override
  Future<List<CalendarDay>> monthInfo(int solarYear, int solarMonth) async {
    _maybeFail();
    monthInfoCalls += 1;

    final int dayCount = DateTime(solarYear, solarMonth + 1, 0).day;
    return List<CalendarDay>.generate(
      dayCount,
      (int index) => _day(index + 1, solarMonth, solarYear),
      growable: false,
    );
  }

  @override
  Future<SolarDate> lunarToSolar({
    required int lunarYear,
    required int lunarMonth,
    required int lunarDay,
    required bool lunarLeap,
  }) async {
    _maybeFail();
    if (lunarLeap) {
      // Năm 2026 âm không có tháng nhuận nào: lõi thật trả đúng câu này.
      throw const CalendarException(
        'ngày âm lịch 01/06 nhuận/2026 không tồn tại',
      );
    }
    // Mùng 1 Tết Bính Ngọ, số liệu lấy từ lõi thật.
    return const SolarDate(year: 2026, month: 2, day: 17);
  }

  @override
  Future<LunarYearSummary> lunarYearInfo(int lunarYear) async {
    _maybeFail();
    lunarYearInfoCalls += 1;
    return LunarYearSummary(
      lunarYear: lunarYear,
      leapMonth: 0,
      monthCount: 12,
      dayCount: 354,
      newYearDate: DateTime(2026, 2, 17),
    );
  }

  @override
  Future<List<SolarTermDay>> solarTermDays(int solarYear) async {
    _maybeFail();
    solarTermDaysCalls += 1;
    return <SolarTermDay>[
      SolarTermDay(
        name: 'Tiểu hàn',
        isMajorTerm: false,
        startDate: DateTime(solarYear, 1, 5),
      ),
    ];
  }

  /// Một ngày mẫu. Số liệu ngày 11/12/2026 lấy nguyên từ lõi thật.
  CalendarDay _day(int day, int month, int year) {
    final DateTime date = DateTime(year, month, day);
    const List<String> weekdays = <String>[
      'Thứ hai',
      'Thứ ba',
      'Thứ tư',
      'Thứ năm',
      'Thứ sáu',
      'Thứ bảy',
      'Chủ nhật',
    ];

    return CalendarDay(
      solarYear: year,
      solarMonth: month,
      solarDay: day,
      lunarYear: 2026,
      lunarMonth: 11,
      lunarDay: day <= 22 ? day + 2 : day - 22,
      lunarLeap: false,
      lunarMonthDayCount: 30,
      weekdayName: weekdays[date.weekday - 1],
      yearStemBranch: 'Bính Ngọ',
      monthStemBranch: 'Canh Tý',
      dayStemBranch: 'Kỷ Mùi',
      solarTerm: 'Đại tuyết',
      solarTermStartsToday: false,
      luckyHours: const <String>[
        'Dần (03-05)',
        'Mão (05-07)',
        'Tị (09-11)',
        'Thân (15-17)',
        'Tuất (19-21)',
        'Hợi (21-23)',
      ],
      holidays: day == 25 ? const <String>['Lễ Giáng sinh'] : const <String>[],
      publicHoliday: false,
    );
  }
}
