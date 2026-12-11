/// Test widget của màn lịch tháng.
///
/// Dùng [FakeCalendarService] vì môi trường test Flutter trên máy chủ không nạp
/// được thư viện Rust; số liệu của bản giả lấy từ lõi thật (xem tệp đó).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tsulich/features/calendar/month_view.dart';
import 'package:tsulich/l10n/generated/chuoi_tsulich.dart';
import 'package:tsulich/services/calendar_service.dart';
import 'package:tsulich/settings/display_settings.dart';

import '../services/fake_calendar_service.dart';

/// Ngày cố định cho mọi test: đồng hồ thật làm test lúc xanh lúc đỏ
/// (`TESTING_QUALITY.md` mục 5).
final DateTime ngayCoDinh = DateTime(2026, 12, 11);

/// Dựng màn lịch tháng trong một `MaterialApp` có đủ bộ chuỗi.
///
/// Màn hình test mặc định là 800x600, nhỏ hơn cả lưới lịch cộng thẻ chi tiết,
/// nên `ListView` không dựng phần dưới và `find.text` không thấy nó. Đặt một màn
/// hình cao để mọi thứ cùng hiện, thay vì cuộn qua lại trong từng test.
Future<DisplaySettings> dungManLich(
  WidgetTester tester, {
  required CalendarService service,
}) async {
  tester.view.physicalSize = const Size(1000, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues(<String, Object>{});
  final DisplaySettings settings = DisplaySettings(
    await SharedPreferences.getInstance(),
  );
  await settings.load();

  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: ChuoiTsuLich.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        ChuoiTsuLich.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: MonthView(
        service: service,
        settings: settings,
        initialDate: ngayCoDinh,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return settings;
}


void main() {
  testWidgets('hiện đúng tháng của ngày mở màn', (WidgetTester tester) async {
    await dungManLich(tester, service: FakeCalendarService());

    expect(find.text('Tháng 12 năm 2026'), findsOneWidget);
    // 31 ô ngày của tháng 12.
    expect(find.text('31'), findsOneWidget);
    expect(find.text('1'), findsWidgets);
  });

  testWidgets('thẻ chi tiết mở sẵn ở ngày hôm nay', (WidgetTester tester) async {
    await dungManLich(tester, service: FakeCalendarService());

    expect(find.text('Thứ sáu'), findsOneWidget);
    expect(find.text('tháng 12 năm 2026'), findsOneWidget);
    expect(find.text('Kỷ Mùi'), findsOneWidget);
    expect(find.text('Đại tuyết'), findsOneWidget);
    // Sáu giờ hoàng đạo, mỗi giờ một chip.
    expect(find.text('Dần (03-05)'), findsOneWidget);
    expect(find.text('Hợi (21-23)'), findsOneWidget);
  });

  testWidgets('bấm một ngày thì thẻ chi tiết đổi theo', (WidgetTester tester) async {
    await dungManLich(tester, service: FakeCalendarService());

    // Thẻ chi tiết đang mở ở ngày 11, ngày đó không có lễ.
    expect(find.text('Không có dịp lễ nào'), findsOneWidget);

    // Ngày 25/12 trong bản giả có lễ Giáng sinh.
    await tester.tap(find.text('25').first);
    await tester.pumpAndSettle();

    expect(find.text('- Lễ Giáng sinh'), findsOneWidget);
    expect(find.text('Không có dịp lễ nào'), findsNothing);
  });

  testWidgets('nút sang tháng khác gọi lại lõi đúng một lần', (
    WidgetTester tester,
  ) async {
    final FakeCalendarService service = FakeCalendarService();
    await dungManLich(tester, service: service);
    expect(service.monthInfoCalls, 1);

    await tester.tap(find.byTooltip('Tháng sau'));
    await tester.pumpAndSettle();

    expect(find.text('Tháng 1 năm 2027'), findsOneWidget);
    expect(service.monthInfoCalls, 2);
  });

  testWidgets('nút về hôm nay đưa lịch về tháng hiện tại', (
    WidgetTester tester,
  ) async {
    await dungManLich(tester, service: FakeCalendarService());

    await tester.tap(find.byTooltip('Tháng trước'));
    await tester.pumpAndSettle();
    expect(find.text('Tháng 11 năm 2026'), findsOneWidget);

    await tester.tap(find.byTooltip('Về hôm nay'));
    await tester.pumpAndSettle();
    expect(find.text('Tháng 12 năm 2026'), findsOneWidget);
  });

  testWidgets('lỗi của lõi hiện kèm nút thử lại, không nuốt im lặng', (
    WidgetTester tester,
  ) async {
    await dungManLich(
      tester,
      service: FakeCalendarService(
        failWith: 'năm âm lịch 2200 ngoài dải hỗ trợ 1900-2100',
      ),
    );

    expect(find.textContaining('ngoài dải hỗ trợ'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });

  testWidgets('tắt cài đặt hiện ngày âm thì ô lịch chỉ còn ngày dương', (
    WidgetTester tester,
  ) async {
    final DisplaySettings settings = await dungManLich(
      tester,
      service: FakeCalendarService(),
    );

    // Bản giả đặt mùng 1 âm ở ngày dương 29, nên nhãn "1/11" phải có mặt.
    expect(find.text('1/11'), findsOneWidget);

    await settings.setShowLunarDay(false);
    await tester.pumpAndSettle();

    expect(find.text('1/11'), findsNothing);
    // Ngày dương vẫn còn nguyên.
    expect(find.text('29'), findsOneWidget);
  });

  testWidgets('dải năm hỗ trợ hiện ở cuối màn', (WidgetTester tester) async {
    await dungManLich(tester, service: FakeCalendarService());

    expect(find.textContaining('từ năm 1900 đến năm 2100'), findsOneWidget);
  });
}
