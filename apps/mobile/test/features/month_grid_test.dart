/// Ô lịch tháng không được cắt chữ ở màn hình hẹp và khi tăng cỡ chữ.
///
/// Lỗi gốc chỉ lộ trên máy thật (P8, 18/12/2026, Galaxy M32: 1080 px ngang,
/// 450 dpi ⇒ 384 dp, trừ lề 16 dp mỗi bên còn lưới 352 dp): ô cao theo tỉ lệ cố
/// định 0,78 nên dòng tên ngày lễ bị cắt nửa dưới, chỉ còn "Ngày", "Lễ Gi". Các
/// test khác dựng màn 1000 px ngang nên ô đủ cao và không ai thấy. Test này
/// dựng lại đúng bề ngang và lề của máy đó.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsulich/features/calendar/month_grid.dart';
import 'package:tsulich/l10n/generated/chuoi_tsulich.dart';
import 'package:tsulich/models/calendar_day.dart';
import 'package:tsulich/theme/app_theme.dart';
import 'package:tsulich/theme/design_tokens.dart';

const String tenLeDai = 'Ngày thành lập Quân đội nhân dân Việt Nam';

/// Ngày có ghi chú: chấm báo ghi chú làm hàng số ngày rộng thêm.
const int ngayCoGhiChu = 22;

CalendarDay _ngay(int solarDay) {
  final bool coLe = solarDay == 22;
  return CalendarDay(
    solarYear: 2026,
    solarMonth: 12,
    solarDay: solarDay,
    lunarYear: 2026,
    lunarMonth: 11,
    lunarDay: solarDay,
    lunarLeap: false,
    lunarMonthDayCount: 30,
    weekdayName: 'Thứ hai',
    yearStemBranch: 'Bính Ngọ',
    monthStemBranch: 'Canh Tý',
    dayStemBranch: 'Bính Dần',
    solarTerm: 'Đại tuyết',
    solarTermStartsToday: false,
    luckyHours: const <String>[],
    holidays: coLe ? const <String>[tenLeDai] : const <String>[],
    publicHoliday: false,
  );
}

Future<void> _dungLuoi(WidgetTester tester, {required double heSoChu}) async {
  // Đúng khung của Galaxy M32: 1080x2400 px, mật độ 450 dpi.
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 450 / 160;
  tester.platformDispatcher.textScaleFactorTestValue = heSoChu;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('vi'),
      supportedLocales: ChuoiTsuLich.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        ChuoiTsuLich.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: Scaffold(
        body: SingleChildScrollView(
          // Cùng lề với `month_view.dart`.
          padding: const EdgeInsets.all(Spacing.x4),
          child: MonthGrid(
            days: List<CalendarDay>.generate(31, (int i) => _ngay(i + 1)),
            selected: DateTime(2026, 12, 18),
            today: DateTime(2026, 12, 18),
            weekStartsOnMonday: true,
            showLunarDay: true,
            showHolidayName: true,
            ngayCoGhiChu: const <int>{ngayCoGhiChu},
            onSelect: (_) {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final double heSo in <double>[1.0, 1.3, 2.0]) {
    testWidgets('ô lịch không cắt chữ ở lưới 352 dp, cỡ chữ $heSo', (
      WidgetTester tester,
    ) async {
      await _dungLuoi(tester, heSoChu: heSo);
      // Tràn ngang (số ngày + chấm ghi chú rộng hơn ô) cũng là cắt chữ.
      expect(tester.takeException(), isNull);

      final Finder le = find.text(tenLeDai);
      expect(le, findsOneWidget);
      // Ô cấp cho dòng tên lễ ít hơn một dòng là chữ bị cắt nửa dưới, mất
      // luôn dấu ba chấm nằm trên đường chân chữ.
      final RenderParagraph doan = tester.renderObject<RenderParagraph>(le);
      expect(
        doan.size.height,
        greaterThanOrEqualTo(
          doan.getMaxIntrinsicHeight(double.infinity) - 0.01,
        ),
      );
    });
  }
}
