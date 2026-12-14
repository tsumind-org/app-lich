/// Test màn sổ tay và màn sửa ghi chú.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsulich/features/notes/so_tay_view.dart';
import 'package:tsulich/l10n/generated/chuoi_tsulich.dart';
import 'package:tsulich/models/ghi_chu.dart';
import 'package:tsulich/services/kho_ghi_chu.dart';
import 'package:tsulich/services/so_tay.dart';
import 'package:tsulich/settings/reminder_settings.dart';

import '../services/fake_calendar_service.dart';

/// Ngày cố định để test không phụ thuộc đồng hồ máy chạy.
final DateTime ngayCoDinh = DateTime(2026, 12, 14);

GhiChu taoGhiChu({
  required String id,
  String tieuDe = 'Giỗ ông nội',
  bool nhac = false,
  KieuLap kieuLap = KieuLap.khongLap,
}) {
  return GhiChu(
    id: id,
    tieuDe: tieuDe,
    noiDung: '',
    namDuong: 2026,
    thangDuong: 12,
    ngayDuong: 14,
    thangAm: 11,
    ngayAm: 6,
    amNhuan: false,
    kieuLap: kieuLap,
    nhac: nhac,
    baoTruoc: 0,
    gio: 7,
    phut: 0,
    taoLuc: DateTime(2026),
    suaLuc: DateTime(2026),
  );
}

Future<SoTay> dungSoTay(
  WidgetTester tester, {
  List<GhiChu>? banDau,
  bool khoHong = false,
}) async {
  tester.view.physicalSize = const Size(1000, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final KhoGhiChuBoNho kho = KhoGhiChuBoNho(banDau)..hong = khoHong;
  final SoTay soTay = SoTay(kho);

  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: ChuoiTsuLich.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        ChuoiTsuLich.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: SoTayView(
        soTay: soTay,
        service: FakeCalendarService(),
        reminders: ReminderSettings(),
        ngayMoMan: ngayCoDinh,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return soTay;
}

void main() {
  testWidgets('sổ tay rỗng thì mời ghi, và nói rõ dữ liệu nằm ở đâu', (
    WidgetTester tester,
  ) async {
    await dungSoTay(tester);

    expect(find.text('Chưa có ghi chú nào'), findsOneWidget);
    expect(find.textContaining('chỉ nằm trong máy này và được mã hoá'), findsOneWidget);
  });

  testWidgets('ghi chú đã lưu hiện kèm ngày dương và ngày âm', (
    WidgetTester tester,
  ) async {
    await dungSoTay(tester, banDau: <GhiChu>[taoGhiChu(id: 'a')]);

    expect(find.text('Giỗ ông nội'), findsOneWidget);
    expect(find.textContaining('14/12/2026'), findsOneWidget);
    expect(find.textContaining('6/11 âm lịch'), findsOneWidget);
  });

  testWidgets('kiểu lặp hiện ngay trên dòng ghi chú', (WidgetTester tester) async {
    await dungSoTay(
      tester,
      banDau: <GhiChu>[taoGhiChu(id: 'a', kieuLap: KieuLap.hangNamAm)],
    );

    expect(find.textContaining('Hằng năm theo âm lịch'), findsOneWidget);
  });

  testWidgets('kho hỏng thì báo thẳng, KHÔNG hiện màn trống', (
    WidgetTester tester,
  ) async {
    // Ca nguy hiểm nhất của cả tính năng: hiện màn trống ở đây khiến người
    // dùng tưởng mình chưa từng ghi gì, trong khi họ vừa mất sạch ghi chú.
    await dungSoTay(tester, banDau: <GhiChu>[taoGhiChu(id: 'a')], khoHong: true);

    expect(find.text('Không mở được sổ tay'), findsOneWidget);
    expect(find.text('Chưa có ghi chú nào'), findsNothing);
    expect(find.text('Bắt đầu sổ tay mới'), findsOneWidget);
  });

  testWidgets('bắt đầu lại thì khối báo lỗi biến mất', (WidgetTester tester) async {
    await dungSoTay(tester, banDau: <GhiChu>[taoGhiChu(id: 'a')], khoHong: true);

    await tester.tap(find.text('Bắt đầu sổ tay mới'));
    await tester.pumpAndSettle();

    expect(find.text('Không mở được sổ tay'), findsNothing);
    expect(find.text('Chưa có ghi chú nào'), findsOneWidget);
  });

  testWidgets('thêm một ghi chú rồi lưu thì nó vào sổ tay', (
    WidgetTester tester,
  ) async {
    final SoTay soTay = await dungSoTay(tester);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Giỗ bà ngoại');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(soTay.danhSach, hasLength(1));
    expect(soTay.danhSach.first.tieuDe, 'Giỗ bà ngoại');
    // Ngày âm `MUST` lấy từ lõi, không phải số mặc định: nguồn giả trả
    // ngày âm 16 tháng 11 cho ngày dương 14/12/2026.
    expect(soTay.danhSach.first.ngayAm, 16);
    expect(soTay.danhSach.first.thangAm, 11);
    expect(find.text('Giỗ bà ngoại'), findsOneWidget);
  });

  testWidgets('lưu mà chưa nhập tiêu đề thì bị chặn kèm lý do', (
    WidgetTester tester,
  ) async {
    final SoTay soTay = await dungSoTay(tester);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(find.text('Ghi chú cần một tiêu đề'), findsOneWidget);
    expect(soTay.danhSach, isEmpty);
  });

  testWidgets('sửa một ghi chú đã có thì ghi đè chứ không thêm bản mới', (
    WidgetTester tester,
  ) async {
    final SoTay soTay = await dungSoTay(
      tester,
      banDau: <GhiChu>[taoGhiChu(id: 'a')],
    );

    await tester.tap(find.text('Giỗ ông nội'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Giỗ ông ngoại');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(soTay.danhSach, hasLength(1));
    expect(soTay.danhSach.first.id, 'a');
    expect(soTay.danhSach.first.tieuDe, 'Giỗ ông ngoại');
  });

  testWidgets('xoá một ghi chú cần xác nhận trước', (WidgetTester tester) async {
    final SoTay soTay = await dungSoTay(
      tester,
      banDau: <GhiChu>[taoGhiChu(id: 'a')],
    );

    await tester.tap(find.text('Giỗ ông nội'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(find.text('Xoá ghi chú này? Không lấy lại được.'), findsOneWidget);

    await tester.tap(find.text('Huỷ'));
    await tester.pumpAndSettle();
    expect(soTay.danhSach, hasLength(1));

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Xoá ghi chú'));
    await tester.pumpAndSettle();

    expect(soTay.danhSach, isEmpty);
  });

  testWidgets('bật nhắc mới hiện phần giờ nhắc và báo trước', (
    WidgetTester tester,
  ) async {
    await dungSoTay(tester);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(find.text('Giờ nhắc'), findsNothing);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(find.text('Giờ nhắc'), findsOneWidget);
    expect(find.text('Báo trước'), findsOneWidget);
  });
}
