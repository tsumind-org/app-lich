/// Test widget của màn một năm.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsulich/features/year/year_view.dart';
import 'package:tsulich/l10n/generated/chuoi_tsulich.dart';
import 'package:tsulich/services/calendar_service.dart';

import '../services/fake_calendar_service.dart';

/// Năm cố định cho mọi test.
final DateTime ngayCoDinh = DateTime(2026, 12, 11);

/// Dựng màn một năm.
Future<void> dungManNam(
  WidgetTester tester, {
  required CalendarService service,
}) async {
  tester.view.physicalSize = const Size(1000, 3000);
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
      home: YearView(service: service, initialDate: ngayCoDinh),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('hiện tóm tắt năm âm với ngày Tết và tháng nhuận', (
    WidgetTester tester,
  ) async {
    await dungManNam(tester, service: FakeCalendarService());

    expect(find.text('Năm 2026'), findsOneWidget);
    expect(find.text('Năm âm lịch'), findsOneWidget);
    expect(find.text('Mùng 1 Tết'), findsOneWidget);
    expect(find.text('17/2'), findsOneWidget);
    expect(find.text('Năm thường, không có tháng nhuận'), findsOneWidget);
    expect(find.text('354 ngày, 12 tháng âm'), findsOneWidget);
  });

  testWidgets('liệt kê tiết khí kèm thẻ Trung khí', (WidgetTester tester) async {
    await dungManNam(tester, service: FakeCalendarService());

    expect(find.text('Tiết khí trong năm'), findsOneWidget);
    expect(find.text('Tiểu hàn'), findsOneWidget);
    expect(find.text('5/1'), findsOneWidget);
    // Bản giả trả một tiết khí không phải Trung khí, nên không có thẻ nào.
    expect(find.text('Trung khí'), findsNothing);
  });

  testWidgets('nút năm sau và năm trước đổi năm', (WidgetTester tester) async {
    await dungManNam(tester, service: FakeCalendarService());

    await tester.tap(find.byTooltip('Năm sau'));
    await tester.pumpAndSettle();
    expect(find.text('Năm 2027'), findsOneWidget);

    await tester.tap(find.byTooltip('Năm trước'));
    await tester.pumpAndSettle();
    expect(find.text('Năm 2026'), findsOneWidget);
  });

  testWidgets('dải năm hỗ trợ hiện ở cuối màn', (WidgetTester tester) async {
    await dungManNam(tester, service: FakeCalendarService());

    expect(find.textContaining('từ năm 1900 đến năm 2100'), findsOneWidget);
  });

  testWidgets('lỗi của lõi hiện kèm nút thử lại', (WidgetTester tester) async {
    await dungManNam(
      tester,
      service: FakeCalendarService(
        failWith: 'năm âm lịch 2200 ngoài dải hỗ trợ 1900-2100',
      ),
    );

    expect(find.textContaining('ngoài dải hỗ trợ'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });
}
