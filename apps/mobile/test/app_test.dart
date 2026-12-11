/// Test khung ứng dụng: ba tab, chuỗi tiếng Việt, giữ trạng thái khi đổi tab.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tsulich/app.dart';
import 'package:tsulich/settings/display_settings.dart';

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

  final FakeCalendarService service = FakeCalendarService();
  await tester.pumpWidget(
    TsuLichApp(service: service, settings: settings, appVersion: '0.1.0'),
  );
  await tester.pumpAndSettle();
  return service;
}

void main() {
  testWidgets('mở app vào tab lịch tháng', (WidgetTester tester) async {
    await dungApp(tester);

    expect(find.text('Lịch tháng'), findsOneWidget);
    expect(find.text('Đổi ngày'), findsOneWidget);
    expect(find.text('Cài đặt'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('đổi sang tab cài đặt và quay lại không tính lại tháng', (
    WidgetTester tester,
  ) async {
    final FakeCalendarService service = await dungApp(tester);
    expect(service.monthInfoCalls, 1);

    await tester.tap(find.text('Cài đặt'));
    await tester.pumpAndSettle();
    expect(find.text('Phiên bản'), findsOneWidget);
    expect(find.text('0.1.0'), findsOneWidget);

    await tester.tap(find.text('Lịch tháng'));
    await tester.pumpAndSettle();

    // `IndexedStack` giữ trạng thái, nên không gọi lại lõi.
    expect(service.monthInfoCalls, 1);
  });

  testWidgets('màn cài đặt không có mục tài khoản và không có mục đổi giao diện', (
    WidgetTester tester,
  ) async {
    await dungApp(tester);
    await tester.tap(find.text('Cài đặt'));
    await tester.pumpAndSettle();

    // ADR-0008: sản phẩm không có tài khoản.
    expect(find.textContaining('Đăng nhập'), findsNothing);
    expect(find.textContaining('Tài khoản'), findsNothing);
    // PRODUCT_POLICY mục 1: giao diện đi theo hệ điều hành, không có nút đổi.
    expect(find.textContaining('Giao diện'), findsNothing);
    expect(find.textContaining('Chủ đề'), findsNothing);
  });

  testWidgets('bấm liên kết ngoài phải qua modal xác nhận', (
    WidgetTester tester,
  ) async {
    await dungApp(tester);
    await tester.tap(find.text('Cài đặt'));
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

  testWidgets('đổi cài đặt tuần bắt đầu từ chủ nhật', (
    WidgetTester tester,
  ) async {
    await dungApp(tester);
    await tester.tap(find.text('Cài đặt'));
    await tester.pumpAndSettle();

    expect(find.text('Tuần bắt đầu từ'), findsOneWidget);
    await tester.tap(find.text('Chủ nhật').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lịch tháng'));
    await tester.pumpAndSettle();

    // Cột đầu của lưới đổi thành CN.
    final Finder headers = find.text('CN');
    expect(headers, findsOneWidget);
  });
}
