/// Test widget của màn đổi ngày.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsulich/features/convert/convert_view.dart';
import 'package:tsulich/l10n/generated/chuoi_tsulich.dart';
import 'package:tsulich/services/calendar_service.dart';

import '../services/fake_calendar_service.dart';

/// Ngày cố định cho mọi test.
final DateTime ngayCoDinh = DateTime(2026, 12, 11);

/// Dựng màn đổi ngày với màn hình đủ cao để mọi khối cùng hiện.
Future<void> dungManDoiNgay(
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
      home: ConvertView(service: service, initialDate: ngayCoDinh),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('ô ngày dương điền sẵn ngày hôm nay', (WidgetTester tester) async {
    await dungManDoiNgay(tester, service: FakeCalendarService());

    expect(find.text('11'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('2026'), findsOneWidget);
  });

  testWidgets('đổi dương sang âm in kết quả có can chi và tiết khí', (
    WidgetTester tester,
  ) async {
    await dungManDoiNgay(tester, service: FakeCalendarService());

    await tester.tap(find.byKey(const Key('duong-doi')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Thứ sáu'), findsOneWidget);
    expect(find.textContaining('Kỷ Mùi'), findsOneWidget);
    expect(find.textContaining('Đại tuyết'), findsOneWidget);
  });

  testWidgets('bỏ trống ô nhập thì báo lỗi, không gọi lõi', (
    WidgetTester tester,
  ) async {
    await dungManDoiNgay(tester, service: FakeCalendarService());

    // Khối âm sang dương để trống sẵn.
    await tester.tap(find.byKey(const Key('am-doi')));
    await tester.pumpAndSettle();

    expect(find.text('Nhập đủ ngày, tháng, năm bằng số.'), findsOneWidget);
  });

  testWidgets('đổi âm sang dương in ngày dương tương ứng', (
    WidgetTester tester,
  ) async {
    await dungManDoiNgay(tester, service: FakeCalendarService());

    await tester.enterText(find.byKey(const Key('am-ngay')), '1');
    await tester.enterText(find.byKey(const Key('am-thang')), '1');
    await tester.enterText(find.byKey(const Key('am-nam')), '2026');
    // `pump` giữa gõ chữ và bấm nút: thiếu bước này nút nhận trạng thái của
    // khung hình cũ (`TESTING_QUALITY.md` mục 5, phiếu KN-0006).
    await tester.pump();

    await tester.tap(find.byKey(const Key('am-doi')));
    await tester.pumpAndSettle();

    expect(find.textContaining('17/2/2026 dương lịch'), findsOneWidget);
  });

  testWidgets('xin tháng nhuận không có thì hiện nguyên lỗi của lõi', (
    WidgetTester tester,
  ) async {
    await dungManDoiNgay(tester, service: FakeCalendarService());

    await tester.enterText(find.byKey(const Key('am-ngay')), '1');
    await tester.enterText(find.byKey(const Key('am-thang')), '6');
    await tester.enterText(find.byKey(const Key('am-nam')), '2026');
    await tester.pump();

    await tester.tap(find.byKey(const Key('am-nhuan')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('am-doi')));
    await tester.pumpAndSettle();

    expect(find.textContaining('không tồn tại'), findsOneWidget);
  });

  testWidgets('dải năm hỗ trợ hiện ở cuối màn', (WidgetTester tester) async {
    await dungManDoiNgay(tester, service: FakeCalendarService());

    expect(find.textContaining('từ năm 1900 đến năm 2100'), findsOneWidget);
  });
}
