/// Test widget của màn một ngày.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsulich/features/day/day_view.dart';
import 'package:tsulich/l10n/generated/chuoi_tsulich.dart';
import 'package:tsulich/services/calendar_service.dart';
import 'package:tsulich/services/kho_ghi_chu.dart';
import 'package:tsulich/services/so_tay.dart';
import 'package:tsulich/settings/reminder_settings.dart';

import '../services/fake_calendar_service.dart';

/// Ngày cố định cho mọi test: 11/12/2026 là thứ sáu.
final DateTime ngayCoDinh = DateTime(2026, 12, 11);

/// Dựng màn một ngày.
Future<void> dungManNgay(
  WidgetTester tester, {
  required CalendarService service,
}) async {
  tester.view.physicalSize = const Size(1000, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: ChuoiTsuLich.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        ChuoiTsuLich.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: DayView(
        service: service,
        soTay: SoTay(KhoGhiChuBoNho()),
        reminders: ReminderSettings(),
        initialDate: ngayCoDinh,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('mở ở ngày hôm nay với đủ thông tin', (WidgetTester tester) async {
    await dungManNgay(tester, service: FakeCalendarService());

    expect(find.text('11/12'), findsOneWidget);
    expect(find.text('Thứ sáu'), findsOneWidget);
    expect(find.text('Kỷ Mùi'), findsOneWidget);
    expect(find.text('Đại tuyết'), findsOneWidget);
    expect(find.text('Dần (03-05)'), findsOneWidget);
  });

  testWidgets('nút ngày sau đi tới ngày kế tiếp', (WidgetTester tester) async {
    await dungManNgay(tester, service: FakeCalendarService());

    await tester.tap(find.byTooltip('Ngày sau'));
    await tester.pumpAndSettle();

    expect(find.text('12/12'), findsOneWidget);
  });

  testWidgets('nút ngày trước đi lùi, kể cả qua ranh giới tháng', (
    WidgetTester tester,
  ) async {
    await dungManNgay(tester, service: FakeCalendarService());

    // Lùi 11 ngày để vượt sang tháng 11.
    for (int i = 0; i < 11; i += 1) {
      await tester.tap(find.byTooltip('Ngày trước'));
      await tester.pumpAndSettle();
    }

    expect(find.text('30/11'), findsOneWidget);
  });

  testWidgets('nút về hôm nay đưa về ngày hiện tại', (WidgetTester tester) async {
    await dungManNgay(tester, service: FakeCalendarService());

    await tester.tap(find.byTooltip('Ngày sau'));
    await tester.pumpAndSettle();
    expect(find.text('12/12'), findsOneWidget);

    await tester.tap(find.byTooltip('Về hôm nay'));
    await tester.pumpAndSettle();
    expect(find.text('11/12'), findsOneWidget);
  });

  testWidgets('hiện số tuần trong năm theo ISO 8601', (
    WidgetTester tester,
  ) async {
    await dungManNgay(tester, service: FakeCalendarService());

    // 11/12/2026 là thứ sáu của tuần ISO thứ 50.
    expect(find.text('Tuần'), findsOneWidget);
    expect(find.text('50'), findsOneWidget);
  });

  testWidgets('lỗi của lõi hiện kèm nút thử lại', (WidgetTester tester) async {
    await dungManNgay(
      tester,
      service: FakeCalendarService(failWith: 'ngày dương lịch ngoài dải chuyển đổi được'),
    );

    expect(find.textContaining('ngoài dải'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });
}
