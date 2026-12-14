/// Mốc nhắc việc dựng từ dữ liệu lõi.
///
/// Phần này quyết định người dùng nhận thông báo vào lúc nào, nên nó `MUST` có
/// test cho cả những ca mà tay dễ làm sai: báo trước lùi qua đầu tháng, mốc đã
/// qua, mùng 1 Tết vừa là mùng 1 vừa là ngày lễ.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:tsulich/models/calendar_day.dart';
import 'package:tsulich/services/nhac_viec.dart';

CalendarDay _ngay({
  required int solarMonth,
  required int solarDay,
  required int lunarDay,
  int solarYear = 2026,
  int lunarMonth = 11,
  bool lunarLeap = false,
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
    solarTerm: 'Đại tuyết',
    solarTermStartsToday: false,
    luckyHours: const <String>['Tý (23-01)'],
    holidays: holidays,
    publicHoliday: holidays.isNotEmpty,
  );
}

/// Mốc "lâu rồi", để mọi mốc trong test đều ở tương lai so với nó.
final DateTime _xaXua = DateTime(2000);

void main() {
  group('dungMocNhac', () {
    test('không bật loại nào thì không có mốc nào', () {
      final List<MocNhac> moc = dungMocNhac(
        <CalendarDay>[_ngay(solarMonth: 12, solarDay: 24, lunarDay: 15)],
        loai: const <LoaiNhac>{},
        baoTruoc: 1,
        gio: 7,
        phut: 0,
        tuSau: _xaXua,
      );

      expect(moc, isEmpty);
    });

    test('nhắc rằm: đúng ngày 15 âm, báo trước một ngày', () {
      final List<MocNhac> moc = dungMocNhac(
        <CalendarDay>[
          _ngay(solarMonth: 12, solarDay: 23, lunarDay: 14),
          _ngay(solarMonth: 12, solarDay: 24, lunarDay: 15),
          _ngay(solarMonth: 12, solarDay: 25, lunarDay: 16),
        ],
        loai: const <LoaiNhac>{LoaiNhac.ram},
        baoTruoc: 1,
        gio: 7,
        phut: 30,
        tuSau: _xaXua,
      );

      expect(moc, hasLength(1));
      expect(moc.single.khi, DateTime(2026, 12, 23, 7, 30));
      expect(moc.single.tieuDe, 'Rằm tháng 11');
      expect(moc.single.noiDung, contains('Ngày mai'));
      expect(moc.single.noiDung, contains('24/12/2026'));
    });

    test('báo trước lùi qua đầu tháng vẫn ra ngày đúng', () {
      final List<MocNhac> moc = dungMocNhac(
        <CalendarDay>[_ngay(solarMonth: 3, solarDay: 2, lunarDay: 1, lunarMonth: 2)],
        loai: const <LoaiNhac>{LoaiNhac.mungMot},
        baoTruoc: 3,
        gio: 8,
        phut: 0,
        tuSau: _xaXua,
      );

      expect(moc.single.khi, DateTime(2026, 2, 27, 8, 0));
      expect(moc.single.noiDung, contains('Còn 3 ngày nữa'));
    });

    test('mốc đã qua bị bỏ', () {
      final List<MocNhac> moc = dungMocNhac(
        <CalendarDay>[
          _ngay(solarMonth: 12, solarDay: 24, lunarDay: 15),
          _ngay(solarMonth: 12, solarDay: 31, lunarDay: 22),
        ],
        loai: const <LoaiNhac>{LoaiNhac.ram},
        baoTruoc: 0,
        gio: 7,
        phut: 0,
        // Đã qua 7 giờ sáng ngày rằm.
        tuSau: DateTime(2026, 12, 24, 9, 0),
      );

      expect(moc, isEmpty);
    });

    test('mùng 1 Tết lấy tên ngày lễ, không lấy chữ "Mùng 1 tháng 1"', () {
      final List<MocNhac> moc = dungMocNhac(
        <CalendarDay>[
          _ngay(
            solarMonth: 2,
            solarDay: 17,
            lunarDay: 1,
            lunarMonth: 1,
            holidays: const <String>['Mùng 1 Tết Nguyên đán'],
          ),
        ],
        loai: const <LoaiNhac>{LoaiNhac.mungMot, LoaiNhac.ngayLe},
        baoTruoc: 0,
        gio: 7,
        phut: 0,
        tuSau: _xaXua,
      );

      expect(moc.single.tieuDe, 'Mùng 1 Tết Nguyên đán');
      expect(moc.single.noiDung, startsWith('Hôm nay'));
    });

    test('chỉ bật nhắc rằm thì ngày lễ không sinh mốc', () {
      final List<MocNhac> moc = dungMocNhac(
        <CalendarDay>[
          _ngay(
            solarMonth: 9,
            solarDay: 2,
            lunarDay: 11,
            holidays: const <String>['Ngày Quốc khánh'],
          ),
        ],
        loai: const <LoaiNhac>{LoaiNhac.ram},
        baoTruoc: 0,
        gio: 7,
        phut: 0,
        tuSau: _xaXua,
      );

      expect(moc, isEmpty);
    });

    test('tháng nhuận ghi rõ trong tiêu đề', () {
      final List<MocNhac> moc = dungMocNhac(
        <CalendarDay>[
          _ngay(solarMonth: 7, solarDay: 10, lunarDay: 1, lunarMonth: 6, lunarLeap: true),
        ],
        loai: const <LoaiNhac>{LoaiNhac.mungMot},
        baoTruoc: 0,
        gio: 7,
        phut: 0,
        tuSau: _xaXua,
      );

      expect(moc.single.tieuDe, 'Mùng 1 tháng 6 nhuận');
    });

    test('kết quả sắp theo thời gian tăng dần', () {
      final List<MocNhac> moc = dungMocNhac(
        <CalendarDay>[
          _ngay(solarMonth: 12, solarDay: 24, lunarDay: 15),
          _ngay(solarMonth: 12, solarDay: 9, lunarDay: 1),
        ],
        loai: const <LoaiNhac>{LoaiNhac.mungMot, LoaiNhac.ram},
        baoTruoc: 0,
        gio: 7,
        phut: 0,
        tuSau: _xaXua,
      );

      expect(moc, hasLength(2));
      expect(moc.first.khi.isBefore(moc.last.khi), isTrue);
    });

    test('toJson đúng bốn khoá mà phía Kotlin đọc', () {
      final MocNhac moc = MocNhac(
        khi: DateTime(2026, 12, 24, 7),
        tieuDe: 'Rằm tháng 11',
        noiDung: 'Hôm nay: 24/12/2026.',
      );

      expect(
        moc.toJson().keys.toSet(),
        <String>{'khi', 'tieuDe', 'noiDung', 'riengTu'},
      );
      expect(moc.toJson()['khi'], DateTime(2026, 12, 24, 7).millisecondsSinceEpoch);
      // Mốc của lõi lịch là dữ liệu công khai, nên KHÔNG đặt cờ riêng tư: màn
      // hình khoá hiện "Rằm tháng 11" là đúng và có ích.
      expect(moc.toJson()['riengTu'], isFalse);
    });
  });
}
