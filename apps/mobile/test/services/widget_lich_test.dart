/// Dữ liệu đẩy sang widget màn hình chính.
///
/// Phần Kotlin của widget tra theo khoá `YYYY-MM-DD` và đọc đúng năm trường
/// chuỗi; đổi tên khoá ở một phía mà quên phía kia là widget hiện rỗng trên máy
/// người dùng, không phải lỗi lúc biên dịch. Test này chặn chỗ đó.
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsulich/models/calendar_day.dart';
import 'package:tsulich/services/widget_lich.dart';

/// Năm trường mà `WidgetLich.kt` đọc bằng `optString`.
const Set<String> truongWidget = <String>{
  'ngayDuong',
  'thu',
  'amLich',
  'canChi',
  'ngayLe',
};

CalendarDay _ngay({
  int solarYear = 2026,
  int solarMonth = 12,
  int solarDay = 12,
  int lunarMonth = 11,
  int lunarDay = 4,
  bool lunarLeap = false,
  String solarTerm = 'Đại tuyết',
  List<String> holidays = const <String>[],
}) {
  return CalendarDay(
    solarYear: solarYear,
    solarMonth: solarMonth,
    solarDay: solarDay,
    lunarYear: 2026,
    lunarMonth: lunarMonth,
    lunarDay: lunarDay,
    lunarLeap: lunarLeap,
    lunarMonthDayCount: 30,
    weekdayName: 'Thứ bảy',
    yearStemBranch: 'Bính Ngọ',
    monthStemBranch: 'Canh Tý',
    dayStemBranch: 'Canh Thân',
    solarTerm: solarTerm,
    solarTermStartsToday: false,
    luckyHours: const <String>['Tý (23-01)'],
    holidays: holidays,
    publicHoliday: holidays.isNotEmpty,
  );
}

void main() {
  group('duLieuWidget', () {
    test('khoá là ngày dương dạng YYYY-MM-DD, có đệm số 0', () {
      final Map<String, Map<String, String>> duLieu = duLieuWidget(<CalendarDay>[
        _ngay(solarMonth: 2, solarDay: 7),
      ]);

      expect(duLieu.keys.single, '2026-02-07');
    });

    test('mỗi ngày có đủ năm trường mà phía Kotlin đọc', () {
      final Map<String, String> ngay = duLieuWidget(<CalendarDay>[_ngay()]).values.single;

      expect(ngay.keys.toSet(), truongWidget);
    });

    test('ngày thường: không có tên ngày lễ, có can chi và tiết khí', () {
      final Map<String, String> ngay = duLieuWidget(<CalendarDay>[_ngay()]).values.single;

      expect(ngay['ngayDuong'], '12');
      expect(ngay['thu'], 'Thứ bảy, tháng 12 năm 2026');
      expect(ngay['amLich'], 'Mùng 4 tháng 11 năm Bính Ngọ');
      expect(ngay['canChi'], 'Ngày Canh Thân · tiết khí Đại tuyết');
      expect(ngay['ngayLe'], '');
    });

    test('ngày lễ: lấy tên lễ đầu tiên', () {
      final Map<String, String> ngay = duLieuWidget(<CalendarDay>[
        _ngay(holidays: const <String>['Mùng 1 Tết Nguyên đán', 'Tết Nguyên đán']),
      ]).values.single;

      expect(ngay['ngayLe'], 'Mùng 1 Tết Nguyên đán');
    });

    test('tháng nhuận ghi rõ chữ nhuận', () {
      final Map<String, String> ngay =
          duLieuWidget(<CalendarDay>[_ngay(lunarMonth: 6, lunarLeap: true)]).values.single;

      expect(ngay['amLich'], contains('tháng 6 nhuận'));
    });

    test('ngày không có tiết khí thì không có dấu chấm giữa thừa', () {
      final Map<String, String> ngay =
          duLieuWidget(<CalendarDay>[_ngay(solarTerm: '')]).values.single;

      expect(ngay['canChi'], 'Ngày Canh Thân');
    });

    test('tuần tự hoá được thành JSON mà org.json đọc được', () {
      final String json = jsonEncode(duLieuWidget(<CalendarDay>[_ngay(), _ngay(solarDay: 13)]));
      final Map<String, dynamic> doc = jsonDecode(json) as Map<String, dynamic>;

      expect(doc.keys, containsAll(<String>['2026-12-12', '2026-12-13']));
    });
  });
}
