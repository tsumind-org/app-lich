/// Kiểu dữ liệu lịch dùng trong lớp giao diện.
///
/// Đây là **bản chép ở biên**: lõi Rust là nguồn chân lý, lớp này chỉ mô tả
/// hình dạng dữ liệu để Dart kiểm kiểu được. Mọi phép tính vẫn ở lõi; tệp này
/// `MUST NOT` chứa một dòng tính lịch nào.
///
/// Tên khoá JSON khớp đúng biên API của lõi
/// (`crates/tsulich-core/src/api.rs`), nên đổi tên ở lõi mà quên sửa ở đây là
/// lỗi lúc chạy. Test `test/models/calendar_day_test.dart` chặn bằng một mẫu
/// JSON thật lấy từ lõi.
library;

/// Thông tin một ngày, đủ để vẽ một ô lịch hoặc một trang chi tiết.
class CalendarDay {
  /// Tạo một ngày lịch.
  const CalendarDay({
    required this.solarYear,
    required this.solarMonth,
    required this.solarDay,
    required this.lunarYear,
    required this.lunarMonth,
    required this.lunarDay,
    required this.lunarLeap,
    required this.lunarMonthDayCount,
    required this.weekdayName,
    required this.yearStemBranch,
    required this.monthStemBranch,
    required this.dayStemBranch,
    required this.solarTerm,
    required this.solarTermStartsToday,
    required this.luckyHours,
    required this.holidays,
    required this.publicHoliday,
  });

  /// Đọc một ngày từ JSON mà lõi trả về.
  factory CalendarDay.fromJson(Map<String, dynamic> json) {
    return CalendarDay(
      solarYear: json['solarYear'] as int,
      solarMonth: json['solarMonth'] as int,
      solarDay: json['solarDay'] as int,
      lunarYear: json['lunarYear'] as int,
      lunarMonth: json['lunarMonth'] as int,
      lunarDay: json['lunarDay'] as int,
      lunarLeap: json['lunarLeap'] as bool,
      lunarMonthDayCount: json['lunarMonthDayCount'] as int,
      weekdayName: json['weekday'] as String,
      yearStemBranch: json['yearStemBranch'] as String,
      monthStemBranch: json['monthStemBranch'] as String,
      dayStemBranch: json['dayStemBranch'] as String,
      solarTerm: json['solarTerm'] as String,
      solarTermStartsToday: json['solarTermStartsToday'] as bool,
      luckyHours: (json['luckyHours'] as List<dynamic>).cast<String>(),
      holidays: (json['holidays'] as List<dynamic>).cast<String>(),
      publicHoliday: json['publicHoliday'] as bool,
    );
  }

  /// Năm dương lịch.
  final int solarYear;

  /// Tháng dương lịch, 1-12.
  final int solarMonth;

  /// Ngày dương lịch.
  final int solarDay;

  /// Năm âm lịch.
  final int lunarYear;

  /// Tháng âm lịch, 1-12.
  final int lunarMonth;

  /// Ngày âm lịch, 1-30.
  final int lunarDay;

  /// Tháng âm này là tháng nhuận hay không.
  final bool lunarLeap;

  /// Số ngày của tháng âm: 29 hoặc 30.
  final int lunarMonthDayCount;

  /// Thứ trong tuần, ví dụ `Thứ sáu`.
  final String weekdayName;

  /// Can chi của năm âm, ví dụ `Bính Ngọ`.
  final String yearStemBranch;

  /// Can chi của tháng âm.
  final String monthStemBranch;

  /// Can chi của ngày.
  final String dayStemBranch;

  /// Tiết khí đang có hiệu lực.
  final String solarTerm;

  /// Tiết khí có bắt đầu đúng trong ngày này hay không.
  final bool solarTermStartsToday;

  /// Sáu giờ hoàng đạo, ví dụ `Tý (23-01)`.
  final List<String> luckyHours;

  /// Tên các dịp lễ rơi vào ngày này.
  final List<String> holidays;

  /// Có phải ngày nghỉ lễ theo Bộ luật Lao động hay không.
  final bool publicHoliday;

  /// Ngày này có phải chủ nhật hay không.
  bool get isSunday => weekdayName == 'Chủ nhật';

  /// Ngày dương lịch dạng [DateTime], giờ đặt về nửa đêm địa phương.
  DateTime get asDateTime => DateTime(solarYear, solarMonth, solarDay);

  /// Hai ngày cùng một ngày dương lịch hay không.
  bool sameSolarDate(DateTime other) =>
      other.year == solarYear && other.month == solarMonth && other.day == solarDay;
}

/// Tóm tắt một năm âm lịch.
class LunarYearSummary {
  /// Tạo tóm tắt năm âm.
  const LunarYearSummary({
    required this.lunarYear,
    required this.leapMonth,
    required this.monthCount,
    required this.dayCount,
    required this.newYearDate,
  });

  /// Đọc tóm tắt năm âm từ JSON của lõi.
  factory LunarYearSummary.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> newYear = json['newYear'] as Map<String, dynamic>;
    return LunarYearSummary(
      lunarYear: json['lunarYear'] as int,
      leapMonth: json['leapMonth'] as int,
      monthCount: json['monthCount'] as int,
      dayCount: json['dayCount'] as int,
      newYearDate: DateTime(
        newYear['year'] as int,
        newYear['month'] as int,
        newYear['day'] as int,
      ),
    );
  }

  /// Năm âm lịch.
  final int lunarYear;

  /// Tháng nhuận, `0` nếu năm thường.
  final int leapMonth;

  /// Số tháng của năm: 12 hoặc 13.
  final int monthCount;

  /// Số ngày của năm.
  final int dayCount;

  /// Ngày dương lịch của mùng 1 Tết.
  final DateTime newYearDate;

  /// Năm này có tháng nhuận hay không.
  bool get hasLeapMonth => leapMonth != 0;
}

/// Dải năm âm lịch mà lõi đã kiểm chứng.
class SupportedYears {
  /// Tạo dải năm hỗ trợ.
  const SupportedYears({required this.minYear, required this.maxYear});

  /// Đọc dải năm từ JSON của lõi.
  factory SupportedYears.fromJson(Map<String, dynamic> json) {
    return SupportedYears(
      minYear: json['minYear'] as int,
      maxYear: json['maxYear'] as int,
    );
  }

  /// Năm âm nhỏ nhất.
  final int minYear;

  /// Năm âm lớn nhất.
  final int maxYear;

  /// Năm này có nằm trong dải hỗ trợ hay không.
  bool contains(int year) => year >= minYear && year <= maxYear;
}

/// Một ngày dương lịch phẳng, dùng cho kết quả đổi âm sang dương.
class SolarDate {
  /// Tạo một ngày dương lịch.
  const SolarDate({required this.year, required this.month, required this.day});

  /// Đọc một ngày dương từ JSON của lõi.
  factory SolarDate.fromJson(Map<String, dynamic> json) {
    return SolarDate(
      year: json['year'] as int,
      month: json['month'] as int,
      day: json['day'] as int,
    );
  }

  /// Năm dương lịch.
  final int year;

  /// Tháng dương lịch, 1-12.
  final int month;

  /// Ngày trong tháng.
  final int day;

  /// Dạng [DateTime] tương ứng.
  DateTime get asDateTime => DateTime(year, month, day);
}

/// Một tiết khí và ngày nó bắt đầu.
class SolarTermDay {
  /// Tạo một tiết khí.
  const SolarTermDay({
    required this.name,
    required this.isMajorTerm,
    required this.startDate,
  });

  /// Đọc một tiết khí từ JSON của lõi.
  factory SolarTermDay.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> day = json['day'] as Map<String, dynamic>;
    return SolarTermDay(
      name: json['name'] as String,
      isMajorTerm: json['major'] as bool,
      startDate: DateTime(
        day['year'] as int,
        day['month'] as int,
        day['day'] as int,
      ),
    );
  }

  /// Tên tiết khí.
  final String name;

  /// Đây có phải Trung khí (mốc quyết định tháng nhuận) hay không.
  final bool isMajorTerm;

  /// Ngày dương lịch bắt đầu tiết khí.
  final DateTime startDate;
}

/// Lỗi của lõi lịch, đã mang thông báo tiếng Việt từ lõi.
class CalendarException implements Exception {
  /// Tạo một lỗi lịch.
  const CalendarException(this.message);

  /// Thông báo lỗi, nguyên văn từ lõi.
  final String message;

  @override
  String toString() => message;
}
