/// Cổng chặn lệch hợp đồng JSON giữa lõi Rust và lớp mô hình Dart.
///
/// Mẫu dưới đây là **đầu ra thật** của lõi, lấy bằng:
///
/// ```bash
/// cargo run -p tsulich-wasm --example in_json_mot_ngay -- 2026 12 11
/// ```
///
/// Đổi tên một khoá ở lõi mà quên sửa `CalendarDay.fromJson` là lỗi lúc chạy,
/// không phải lỗi lúc biên dịch. Test này biến nó thành lỗi lúc chạy test.
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsulich/models/calendar_day.dart';

/// Đầu ra thật của `day_info_vietnam(2026, 12, 11)`.
const String mauNgayThat =
    '{"solarYear":2026,"solarMonth":12,"solarDay":11,"lunarYear":2026,'
    '"lunarMonth":11,"lunarDay":3,"lunarLeap":false,"lunarMonthDayCount":30,'
    '"weekday":"Thứ sáu","yearStemBranch":"Bính Ngọ","monthStemBranch":"Canh Tý",'
    '"dayStemBranch":"Kỷ Mùi","solarTerm":"Đại tuyết","solarTermStartsToday":false,'
    '"luckyHours":["Dần (03-05)","Mão (05-07)","Tị (09-11)","Thân (15-17)",'
    '"Tuất (19-21)","Hợi (21-23)"],"holidays":[],"publicHoliday":false}';

/// Đầu ra thật của `day_info_vietnam(2026, 2, 17)` - mùng 1 Tết Bính Ngọ.
const String mauMungMotTet =
    '{"solarYear":2026,"solarMonth":2,"solarDay":17,"lunarYear":2026,'
    '"lunarMonth":1,"lunarDay":1,"lunarLeap":false,"lunarMonthDayCount":30,'
    '"weekday":"Thứ ba","yearStemBranch":"Bính Ngọ","monthStemBranch":"Canh Dần",'
    '"dayStemBranch":"Nhâm Tuất","solarTerm":"Lập xuân","solarTermStartsToday":false,'
    '"luckyHours":["Dần (03-05)","Thìn (07-09)","Tị (09-11)","Thân (15-17)",'
    '"Dậu (17-19)","Hợi (21-23)"],"holidays":["Mùng 1 Tết Nguyên đán"],'
    '"publicHoliday":true}';

void main() {
  group('CalendarDay đọc JSON của lõi', () {
    test('đọc đủ mười bảy trường của một ngày thường', () {
      final CalendarDay day = CalendarDay.fromJson(
        jsonDecode(mauNgayThat) as Map<String, dynamic>,
      );

      expect(day.solarYear, 2026);
      expect(day.solarMonth, 12);
      expect(day.solarDay, 11);
      expect(day.lunarYear, 2026);
      expect(day.lunarMonth, 11);
      expect(day.lunarDay, 3);
      expect(day.lunarLeap, isFalse);
      expect(day.lunarMonthDayCount, 30);
      expect(day.weekdayName, 'Thứ sáu');
      expect(day.yearStemBranch, 'Bính Ngọ');
      expect(day.monthStemBranch, 'Canh Tý');
      expect(day.dayStemBranch, 'Kỷ Mùi');
      expect(day.solarTerm, 'Đại tuyết');
      expect(day.solarTermStartsToday, isFalse);
      expect(day.luckyHours, hasLength(6));
      expect(day.holidays, isEmpty);
      expect(day.publicHoliday, isFalse);
    });

    test('đọc được ngày nghỉ lễ và danh sách lễ', () {
      final CalendarDay day = CalendarDay.fromJson(
        jsonDecode(mauMungMotTet) as Map<String, dynamic>,
      );

      expect(day.publicHoliday, isTrue);
      expect(day.holidays, <String>['Mùng 1 Tết Nguyên đán']);
      expect(day.lunarDay, 1);
      expect(day.lunarMonth, 1);
    });

    test('nhận ra chủ nhật qua tên thứ', () {
      final Map<String, dynamic> json =
          jsonDecode(mauNgayThat) as Map<String, dynamic>;
      expect(CalendarDay.fromJson(json).isSunday, isFalse);

      json['weekday'] = 'Chủ nhật';
      expect(CalendarDay.fromJson(json).isSunday, isTrue);
    });

    test('so được với một DateTime', () {
      final CalendarDay day = CalendarDay.fromJson(
        jsonDecode(mauNgayThat) as Map<String, dynamic>,
      );

      expect(day.asDateTime, DateTime(2026, 12, 11));
      expect(day.sameSolarDate(DateTime(2026, 12, 11, 23, 59)), isTrue);
      expect(day.sameSolarDate(DateTime(2026, 12, 12)), isFalse);
    });

    test('thiếu một khoá thì ném lỗi chứ không trả dữ liệu rỗng', () {
      final Map<String, dynamic> json =
          jsonDecode(mauNgayThat) as Map<String, dynamic>;
      json.remove('dayStemBranch');

      expect(() => CalendarDay.fromJson(json), throwsA(isA<TypeError>()));
    });
  });

  group('Các kiểu còn lại', () {
    test('LunarYearSummary đọc đúng ngày Tết', () {
      const String json =
          '{"lunarYear":2026,"leapMonth":0,"monthCount":12,"dayCount":354,'
          '"newYear":{"year":2026,"month":2,"day":17}}';
      final LunarYearSummary year = LunarYearSummary.fromJson(
        jsonDecode(json) as Map<String, dynamic>,
      );

      expect(year.lunarYear, 2026);
      expect(year.hasLeapMonth, isFalse);
      expect(year.monthCount, 12);
      expect(year.dayCount, 354);
      expect(year.newYearDate, DateTime(2026, 2, 17));
    });

    test('LunarYearSummary nhận ra năm nhuận', () {
      const String json =
          '{"lunarYear":2025,"leapMonth":6,"monthCount":13,"dayCount":384,'
          '"newYear":{"year":2025,"month":1,"day":29}}';
      final LunarYearSummary year = LunarYearSummary.fromJson(
        jsonDecode(json) as Map<String, dynamic>,
      );

      expect(year.hasLeapMonth, isTrue);
      expect(year.leapMonth, 6);
      expect(year.monthCount, 13);
    });

    test('SupportedYears kiểm được dải năm', () {
      final SupportedYears supported = SupportedYears.fromJson(
        jsonDecode('{"minYear":1900,"maxYear":2100}') as Map<String, dynamic>,
      );

      expect(supported.contains(1900), isTrue);
      expect(supported.contains(2100), isTrue);
      expect(supported.contains(1899), isFalse);
      expect(supported.contains(2101), isFalse);
    });

    test('SolarTermDay phân biệt Trung khí', () {
      const String json =
          '{"name":"Đông chí","major":true,"day":{"year":2026,"month":12,"day":22}}';
      final SolarTermDay term = SolarTermDay.fromJson(
        jsonDecode(json) as Map<String, dynamic>,
      );

      expect(term.name, 'Đông chí');
      expect(term.isMajorTerm, isTrue);
      expect(term.startDate, DateTime(2026, 12, 22));
    });

    test('CalendarException giữ nguyên thông báo của lõi', () {
      const CalendarException error = CalendarException(
        'năm âm lịch 2200 ngoài dải hỗ trợ 1900-2100',
      );

      expect(error.message, contains('ngoài dải hỗ trợ'));
      expect(error.toString(), error.message);
    });
  });
}
