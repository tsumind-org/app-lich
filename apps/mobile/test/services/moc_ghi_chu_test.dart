/// Test phép dựng mốc nhắc từ ghi chú người dùng.
///
/// Ba bẫy lịch được dựng lại thành ca test thật, vì cả ba đều làm lời nhắc nổ
/// **sai ngày mà không báo lỗi gì**: giỗ ngày 30 âm ở năm tháng đó chỉ có 29
/// ngày, sinh nhật 29/02 ở năm thường, và năm âm có tháng nhuận trùng tháng
/// giỗ.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:tsulich/models/calendar_day.dart';
import 'package:tsulich/models/ghi_chu.dart';
import 'package:tsulich/services/calendar_service.dart';
import 'package:tsulich/services/moc_ghi_chu.dart';
import 'package:tsulich/services/nhac_viec.dart';

/// Lõi giả: trả lời đúng những gì từng ca test cần, và **ghi lại** mọi lượt
/// hỏi để test khẳng định được là phép đổi âm sang dương đi qua lõi chứ không
/// do tệp đang test tự tính.
class LoiGia implements CalendarService {
  LoiGia({
    this.namAmHienTai = 2026,
    this.ngayAmKhongCo = const <String>{},
    this.khongHoTro = const <int>{},
  });

  final int namAmHienTai;

  /// Những `"$namAm-$thangAm-$ngayAm"` mà lõi coi là không tồn tại.
  final Set<String> ngayAmKhongCo;

  /// Những năm âm nằm ngoài dải lõi hỗ trợ.
  final Set<int> khongHoTro;

  /// Mọi lượt hỏi đổi âm sang dương.
  final List<String> daHoi = <String>[];

  @override
  Future<CalendarDay> dayInfo(DateTime solarDate) async => CalendarDay(
    solarYear: solarDate.year,
    solarMonth: solarDate.month,
    solarDay: solarDate.day,
    lunarYear: namAmHienTai,
    lunarMonth: 11,
    lunarDay: 6,
    lunarLeap: false,
    lunarMonthDayCount: 30,
    weekdayName: 'Thứ hai',
    yearStemBranch: 'Bính Ngọ',
    monthStemBranch: 'Canh Tý',
    dayStemBranch: 'Kỷ Mùi',
    solarTerm: 'Đại tuyết',
    solarTermStartsToday: false,
    luckyHours: const <String>[],
    holidays: const <String>[],
    publicHoliday: false,
  );

  @override
  Future<SolarDate> lunarToSolar({
    required int lunarYear,
    required int lunarMonth,
    required int lunarDay,
    required bool lunarLeap,
  }) async {
    daHoi.add('$lunarYear-$lunarMonth-$lunarDay-$lunarLeap');

    if (khongHoTro.contains(lunarYear)) {
      throw const CalendarException('Năm ngoài dải hỗ trợ 1900-2100');
    }
    if (ngayAmKhongCo.contains('$lunarYear-$lunarMonth-$lunarDay')) {
      throw const CalendarException('Ngày âm không tồn tại trong tháng đó');
    }

    // Quy ước của bản giả: ngày âm `d` tháng 11 năm `y` rơi vào ngày dương `d`
    // tháng 1 năm `y + 1`. Đủ để test chọn năm và xử lý ngày thiếu; con số
    // thật là việc của lõi Rust, đã có bộ đối chiếu 1900-2100 riêng.
    return SolarDate(year: lunarYear + 1, month: 1, day: lunarDay);
  }

  @override
  Future<void> ensureReady() async {}

  @override
  Future<List<CalendarDay>> monthInfo(int solarYear, int solarMonth) async =>
      <CalendarDay>[];

  @override
  Future<LunarYearSummary> lunarYearInfo(int lunarYear) async =>
      throw UnimplementedError();

  @override
  Future<List<SolarTermDay>> solarTermDays(int solarYear) async =>
      <SolarTermDay>[];

  @override
  Future<SupportedYears> supportedYears() async =>
      const SupportedYears(minYear: 1900, maxYear: 2100);
}

GhiChu taoGhiChu({
  String id = 'a',
  String tieuDe = 'Giỗ ông nội',
  int namDuong = 2026,
  int thangDuong = 12,
  int ngayDuong = 20,
  int thangAm = 11,
  int ngayAm = 12,
  KieuLap kieuLap = KieuLap.khongLap,
  bool nhac = true,
  int baoTruoc = 0,
  int gio = 7,
}) {
  return GhiChu(
    id: id,
    tieuDe: tieuDe,
    noiDung: '',
    namDuong: namDuong,
    thangDuong: thangDuong,
    ngayDuong: ngayDuong,
    thangAm: thangAm,
    ngayAm: ngayAm,
    amNhuan: false,
    kieuLap: kieuLap,
    nhac: nhac,
    baoTruoc: baoTruoc,
    gio: gio,
    phut: 0,
    taoLuc: DateTime(2026),
    suaLuc: DateTime(2026),
  );
}

void main() {
  final DateTime bayGio = DateTime(2026, 12, 15, 9);

  test('ghi chú tắt nhắc thì không sinh mốc nào', () async {
    final List<MocNhac> moc = await dungMocGhiChu(
      <GhiChu>[taoGhiChu(nhac: false)],
      service: LoiGia(),
      bayGio: bayGio,
    );

    expect(moc, isEmpty);
  });

  test('ghi chú không lặp sinh đúng một mốc ở ngày neo', () async {
    final List<MocNhac> moc = await dungMocGhiChu(
      <GhiChu>[taoGhiChu(ngayDuong: 20, gio: 7)],
      service: LoiGia(),
      bayGio: bayGio,
    );

    expect(moc, hasLength(1));
    expect(moc.first.khi, DateTime(2026, 12, 20, 7));
    expect(moc.first.tieuDe, 'Giỗ ông nội');
  });

  test('mốc sinh từ ghi chú luôn mang cờ riêng tư', () async {
    // Đây là thứ chặn màn hình khoá phơi "Giỗ ông nội" cho người cầm máy lên.
    final List<MocNhac> moc = await dungMocGhiChu(
      <GhiChu>[taoGhiChu()],
      service: LoiGia(),
      bayGio: bayGio,
    );

    expect(moc.first.riengTu, isTrue);
  });

  test('ngày neo đã qua thì không sinh mốc nào', () async {
    final List<MocNhac> moc = await dungMocGhiChu(
      <GhiChu>[taoGhiChu(ngayDuong: 1)],
      service: LoiGia(),
      bayGio: bayGio,
    );

    expect(moc, isEmpty);
  });

  test('báo trước lùi mốc đúng số ngày', () async {
    final List<MocNhac> moc = await dungMocGhiChu(
      <GhiChu>[taoGhiChu(ngayDuong: 20, baoTruoc: 2, gio: 18)],
      service: LoiGia(),
      bayGio: bayGio,
    );

    expect(moc.first.khi, DateTime(2026, 12, 18, 18));
    expect(moc.first.noiDung, contains('Còn 2 ngày nữa'));
    // Dòng nội dung nói ngày SỰ KIỆN, không phải ngày thông báo nổ.
    expect(moc.first.noiDung, contains('20/12/2026'));
  });

  group('lặp hằng năm theo dương lịch', () {
    test('lấy đúng ngày của năm đang tới', () async {
      final List<MocNhac> moc = await dungMocGhiChu(
        <GhiChu>[
          taoGhiChu(
            namDuong: 2000,
            thangDuong: 1,
            ngayDuong: 20,
            kieuLap: KieuLap.hangNamDuong,
          ),
        ],
        service: LoiGia(),
        bayGio: bayGio,
      );

      expect(moc, hasLength(1));
      expect(moc.first.khi, DateTime(2027, 1, 20, 7));
    });

    test('sinh nhật 29/02 lùi về 28/02 ở năm thường', () async {
      // `DateTime(2027, 2, 29)` KHÔNG báo lỗi mà tự trôi sang 01/03, nên không
      // kẹp lại là lời nhắc nổ sai ngày và không ai biết.
      final List<MocNhac> moc = await dungMocGhiChu(
        <GhiChu>[
          taoGhiChu(
            namDuong: 2024,
            thangDuong: 2,
            ngayDuong: 29,
            kieuLap: KieuLap.hangNamDuong,
          ),
        ],
        service: LoiGia(),
        bayGio: DateTime(2027, 1, 10, 9),
      );

      expect(moc, hasLength(1));
      expect(moc.first.khi, DateTime(2027, 2, 28, 7));
    });

    test('năm nhuận thì vẫn đúng 29/02', () async {
      final List<MocNhac> moc = await dungMocGhiChu(
        <GhiChu>[
          taoGhiChu(
            namDuong: 2024,
            thangDuong: 2,
            ngayDuong: 29,
            kieuLap: KieuLap.hangNamDuong,
          ),
        ],
        service: LoiGia(),
        bayGio: DateTime(2028, 1, 10, 9),
      );

      expect(moc.first.khi, DateTime(2028, 2, 29, 7));
    });
  });

  group('lặp hằng năm theo âm lịch', () {
    test('hỏi lõi để đổi âm sang dương, không tự tính', () async {
      final LoiGia loi = LoiGia(namAmHienTai: 2026);
      await dungMocGhiChu(
        <GhiChu>[taoGhiChu(thangAm: 11, ngayAm: 12, kieuLap: KieuLap.hangNamAm)],
        service: loi,
        bayGio: bayGio,
      );

      // Hai năm âm liền nhau, cả hai đều hỏi tháng THƯỜNG.
      expect(loi.daHoi, <String>['2026-11-12-false', '2027-11-12-false']);
    });

    test('giỗ ngày 30 âm lùi về 29 ở năm tháng đó chỉ có 29 ngày', () async {
      final LoiGia loi = LoiGia(
        namAmHienTai: 2026,
        ngayAmKhongCo: <String>{'2026-11-30'},
      );

      final List<MocNhac> moc = await dungMocGhiChu(
        <GhiChu>[taoGhiChu(thangAm: 11, ngayAm: 30, kieuLap: KieuLap.hangNamAm)],
        service: loi,
        bayGio: bayGio,
        // Quãng đủ dài để cả hai lượt lặp rơi vào trong, nhờ vậy ca "năm sau
        // tháng đó đủ 30 ngày" cũng được khẳng định chứ không bị cắt mất.
        soNgay: 800,
      );

      // Lượt đầu hỏi ngày 30 và bị từ chối, lượt sau hỏi 29.
      expect(loi.daHoi, contains('2026-11-30-false'));
      expect(loi.daHoi, contains('2026-11-29-false'));
      // Năm 2027 tháng đó đủ 30 ngày nên vẫn lấy đúng 30.
      expect(
        moc.map((MocNhac m) => m.khi),
        <DateTime>[DateTime(2027, 1, 29, 7), DateTime(2028, 1, 30, 7)],
      );
    });

    test('tháng nhuận KHÔNG làm giỗ nhảy sang tháng nhuận', () async {
      // Mốc neo luôn lưu `lunarLeap = false` và phép tra cũng luôn hỏi tháng
      // thường: giỗ làm ở tháng thường, đúng tập quán.
      final LoiGia loi = LoiGia(namAmHienTai: 2026);
      await dungMocGhiChu(
        <GhiChu>[taoGhiChu(thangAm: 11, ngayAm: 12, kieuLap: KieuLap.hangNamAm)],
        service: loi,
        bayGio: bayGio,
      );

      expect(loi.daHoi.every((String h) => h.endsWith('-false')), isTrue);
    });

    test('năm âm ngoài dải lõi hỗ trợ thì bỏ qua, không ném lỗi', () async {
      final LoiGia loi = LoiGia(namAmHienTai: 2100, khongHoTro: <int>{2101});

      final List<MocNhac> moc = await dungMocGhiChu(
        <GhiChu>[taoGhiChu(thangAm: 11, ngayAm: 12, kieuLap: KieuLap.hangNamAm)],
        service: loi,
        bayGio: DateTime(2100, 12, 15, 9),
        soNgay: 400,
      );

      expect(moc, hasLength(1));
      expect(moc.first.khi, DateTime(2101, 1, 12, 7));
    });

    test('nội dung thông báo nhắc luôn ngày âm của giỗ', () async {
      final List<MocNhac> moc = await dungMocGhiChu(
        <GhiChu>[taoGhiChu(thangAm: 11, ngayAm: 12, kieuLap: KieuLap.hangNamAm)],
        service: LoiGia(),
        bayGio: bayGio,
      );

      expect(moc.first.noiDung, contains('12/11 âm lịch'));
    });
  });

  test('nhiều ghi chú thì mốc sắp tăng dần theo thời gian', () async {
    final List<MocNhac> moc = await dungMocGhiChu(
      <GhiChu>[
        taoGhiChu(id: 'sau', ngayDuong: 28),
        taoGhiChu(id: 'truoc', ngayDuong: 18),
      ],
      service: LoiGia(),
      bayGio: bayGio,
    );

    expect(moc, hasLength(2));
    expect(moc.first.khi.isBefore(moc.last.khi), isTrue);
  });
}
