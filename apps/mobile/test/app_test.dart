/// Test khung ứng dụng: ba tab, chuỗi tiếng Việt, giữ trạng thái khi đổi tab.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tsulich/app.dart';
import 'package:tsulich/services/kho_ghi_chu.dart';
import 'package:tsulich/services/so_tay.dart';
import 'package:tsulich/settings/display_settings.dart';
import 'package:tsulich/settings/reminder_settings.dart';

import 'services/cong_phien_ban_gia.dart';
import 'services/fake_calendar_service.dart';

/// Dựng app với nguồn số liệu giả.
Future<FakeCalendarService> dungApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1000, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues(<String, Object>{});
  final DisplaySettings settings = DisplaySettings(
    await SharedPreferences.getInstance(),
  );
  await settings.load();

  final ReminderSettings reminders = ReminderSettings(
    await SharedPreferences.getInstance(),
  );
  await reminders.load();

  final FakeCalendarService service = FakeCalendarService();
  await tester.pumpWidget(
    TsuLichApp(
      service: service,
      settings: settings,
      reminders: reminders,
      soTay: SoTay(KhoGhiChuBoNho()),
      cong: congGia(),
    ),
  );
  await tester.pumpAndSettle();
  return service;
}

/// Nhắm một tab trong thanh điều hướng.
///
/// `find.text('Năm')` một mình là mơ hồ: chuỗi đó còn là nhãn dòng can chi năm
/// trong thẻ chi tiết ngày.
Finder tab(String nhan) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(nhan));

void main() {
  testWidgets('mở app vào tab lịch tháng, có đủ năm tab', (
    WidgetTester tester,
  ) async {
    await dungApp(tester);

    for (final String nhan in <String>[
      'Hôm nay',
      'Lịch tháng',
      'Năm',
      'Đổi ngày',
      'Cài đặt',
    ]) {
      expect(tab(nhan), findsOneWidget, reason: 'thiếu tab $nhan');
    }
    expect(find.byType(NavigationBar), findsOneWidget);

    // Màn mở đầu là lịch tháng: tiêu đề của nó phải có mặt.
    // App mở theo giờ máy, nên tính tháng lúc chạy thay vì ghi cứng.
    final DateTime nay = DateTime.now();
    expect(find.text('Tháng ${nay.month}/${nay.year}'), findsOneWidget);
  });

  testWidgets('đi được sang tab hôm nay và tab năm', (
    WidgetTester tester,
  ) async {
    await dungApp(tester);

    await tester.tap(tab('Hôm nay'));
    await tester.pumpAndSettle();
    expect(find.text('Tuần'), findsOneWidget);

    await tester.tap(tab('Năm'));
    await tester.pumpAndSettle();
    expect(find.text('Năm âm lịch'), findsOneWidget);
  });

  testWidgets('đổi sang tab cài đặt và quay lại không tính lại tháng', (
    WidgetTester tester,
  ) async {
    final FakeCalendarService service = await dungApp(tester);
    expect(service.monthInfoCalls, 1);

    await tester.tap(tab('Cài đặt'));
    await tester.pumpAndSettle();
    expect(find.text('Phiên bản'), findsOneWidget);
    expect(find.text(banCu), findsOneWidget);

    await tester.tap(tab('Lịch tháng'));
    await tester.pumpAndSettle();

    // `IndexedStack` giữ trạng thái, nên không gọi lại lõi.
    expect(service.monthInfoCalls, 1);
  });

  testWidgets(
    'màn cài đặt không có mục tài khoản và không có mục đổi giao diện',
    (WidgetTester tester) async {
      await dungApp(tester);
      await tester.tap(tab('Cài đặt'));
      await tester.pumpAndSettle();

      // ADR-0008: sản phẩm không có tài khoản.
      expect(find.textContaining('Đăng nhập'), findsNothing);
      expect(find.textContaining('Tài khoản'), findsNothing);
      // PRODUCT_POLICY mục 1: giao diện đi theo hệ điều hành, không có nút đổi.
      expect(find.textContaining('Giao diện'), findsNothing);
      expect(find.textContaining('Chủ đề'), findsNothing);
    },
  );

  testWidgets('bấm liên kết ngoài phải qua modal xác nhận', (
    WidgetTester tester,
  ) async {
    await dungApp(tester);
    await tester.tap(tab('Cài đặt'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Trang web sản phẩm'));
    await tester.pumpAndSettle();

    // PRODUCT_POLICY mục 3.9: mọi lối ra ngoài app đều qua modal nêu rõ địa chỉ.
    expect(find.text('Mở trình duyệt?'), findsOneWidget);
    expect(find.textContaining('lich.tsumind.com'), findsWidgets);
    expect(find.text('Huỷ'), findsOneWidget);
    expect(find.text('Mở'), findsOneWidget);

    await tester.tap(find.text('Huỷ'));
    await tester.pumpAndSettle();
    expect(find.text('Mở trình duyệt?'), findsNothing);
  });

  testWidgets('chỉ màn mở đầu gọi lõi lúc khởi động, không phải cả năm màn', (
    WidgetTester tester,
  ) async {
    final FakeCalendarService service = await dungApp(tester);

    // Chỉ màn lịch tháng được dựng, và nó gọi lõi đúng một lần cho cả tháng
    // rồi tra bảng cho từng ô - không gọi `dayInfo` cho từng ngày.
    expect(service.monthInfoCalls, 1);
    expect(
      service.dayInfoCalls,
      0,
      reason: 'màn lịch tháng tra bảng, không gọi từng ngày',
    );
    expect(service.lunarYearInfoCalls, 0, reason: 'màn năm chưa mở');
    expect(service.solarTermDaysCalls, 0, reason: 'màn năm chưa mở');

    // Mở màn năm thì mới gọi.
    await tester.tap(tab('Năm'));
    await tester.pumpAndSettle();
    expect(service.lunarYearInfoCalls, 1);
    expect(service.solarTermDaysCalls, 1);
  });

  testWidgets('đổi cài đặt tuần bắt đầu từ chủ nhật', (
    WidgetTester tester,
  ) async {
    await dungApp(tester);
    await tester.tap(tab('Cài đặt'));
    await tester.pumpAndSettle();

    expect(find.text('Tuần bắt đầu từ'), findsOneWidget);
    await tester.tap(find.text('Chủ nhật').last);
    await tester.pumpAndSettle();

    await tester.tap(tab('Lịch tháng'));
    await tester.pumpAndSettle();

    // Cột đầu của lưới đổi thành CN.
    final Finder headers = find.text('CN');
    expect(headers, findsOneWidget);
  });
}
