/// Test cổng phiên bản ở tầng app: modal khoá, huy hiệu, sáu ca cập nhật một
/// chạm, mở lại đúng tab, và modal "Phiên bản không chính thức".
///
/// Chữ ký thật, SHA-256 thật và chống hạ cấp kiểm ở
/// `crates/tsulich-integrity/tests/cong_phien_ban.rs` và `LuatCapNhatTest.kt`.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tsulich/app.dart';
import 'package:tsulich/features/notes/ghi_chu_sua_view.dart';
import 'package:tsulich/features/update/huy_hieu_cap_nhat.dart';
import 'package:tsulich/models/ghi_chu.dart';
import 'package:tsulich/services/cau_cap_nhat.dart';
import 'package:tsulich/services/cong_phien_ban.dart';
import 'package:tsulich/services/kho_ghi_chu.dart';
import 'package:tsulich/services/so_tay.dart';
import 'package:tsulich/settings/display_settings.dart';
import 'package:tsulich/settings/reminder_settings.dart';

import '../services/cong_phien_ban_gia.dart';
import '../services/fake_calendar_service.dart';

Future<void> dungApp(WidgetTester tester, CongPhienBan cong, {int? tabDau}) async {
  tester.view.physicalSize = const Size(1000, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final SharedPreferences kho = await SharedPreferences.getInstance();
  cong.gan();
  addTearDown(cong.dispose);
  await tester.pumpWidget(
    TsuLichApp(
      service: FakeCalendarService(),
      settings: DisplaySettings(kho),
      reminders: ReminderSettings(kho),
      soTay: cong.soTay,
      cong: cong,
      tabDau: tabDau ?? HomeShell.tabMacDinh,
    ),
  );
  await tester.pumpAndSettle();
}

/// App đang khoá vì có [banMoi].
Future<(CongPhienBan, CauGia, LuatGia)> dungKhoa(WidgetTester tester, {SoTay? soTay}) async {
  final CauGia cau = CauGia();
  final LuatGia luat = LuatGia(canLen: banMoi, soBanCham: 1);
  final CongPhienBan cong = congGia(cau: cau, luat: luat, soTay: soTay);
  await dungApp(tester, cong);
  await cong.batDau();
  await tester.pumpAndSettle();
  return (cong, cau, luat);
}

Finder nut(String nhan) => find.widgetWithText(FilledButton, nhan);
final Finder moiNut = find.byWidgetPredicate((Widget w) => w is ButtonStyleButton);
Finder nutVien(String nhan) => find.widgetWithText(OutlinedButton, nhan);
Finder anh(String ten) => find.byWidgetPredicate(
  (Widget w) =>
      w is Image && w.image is AssetImage && (w.image as AssetImage).assetName.contains(ten),
);

GhiChu ghiChu(String id, String tieuDe) => GhiChu(
  id: id,
  tieuDe: tieuDe,
  noiDung: 'nội dung',
  namDuong: 2026,
  thangDuong: 12,
  ngayDuong: 23,
  thangAm: 11,
  ngayAm: 15,
  amNhuan: false,
  kieuLap: KieuLap.khongLap,
  nhac: false,
  baoTruoc: 0,
  gio: 7,
  phut: 0,
  taoLuc: DateTime(2026, 12, 23),
  suaLuc: DateTime(2026, 12, 23),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  group('modal khoá', () {
    testWidgets('đúng câu chữ, đúng hai nút, che app bên dưới', (WidgetTester tester) async {
      await dungKhoa(tester);
      expect(find.text('Cần cập nhật ứng dụng'), findsOneWidget);
      expect(
        find.text(
          'Đã có phiên bản $banMoi. Để bảo vệ an toàn cho bạn và hệ thống, phiên bản $banCu '
          'không còn được sử dụng. Vui lòng cập nhật lên phiên bản mới nhất.',
        ),
        findsOneWidget,
      );
      expect(moiNut.hitTestable(), findsNWidgets(2));
      expect(nut('Cập nhật ngay').hitTestable(), findsOneWidget);
      expect(nutVien('Xuất dữ liệu').hitTestable(), findsOneWidget);
      expect(find.byType(NavigationBar).hitTestable(), findsNothing);
      expect(find.bySemanticsLabel('Lịch tháng'), findsNothing);
    });

    testWidgets('nút Quay lại không đóng được modal lẫn màn bên dưới', (
      WidgetTester tester,
    ) async {
      final CauGia cau = CauGia()..mayChu = null;
      final LuatGia luat = LuatGia(canLen: banMoi, soBanCham: 1);
      final CongPhienBan cong = congGia(cau: cau, luat: luat);
      await dungApp(tester, cong);
      final NavigatorState goc = tester.state(find.byType(Navigator).first);
      unawaited(
        goc.push(
          MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('màn con'))),
        ),
      );
      await tester.pumpAndSettle();

      // Chưa có trạng thái vòng đời thì Flutter không báo gì cho hệ.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final List<Object?> heXuLy = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
        MethodCall goi,
      ) async {
        if (goi.method == 'SystemNavigator.setFrameworkHandlesBack') {
          heXuLy.add(goi.arguments);
        }
        return null;
      });

      cau.mayChu = tep(1);
      await cong.kiem();
      await tester.pumpAndSettle();
      // Báo `false` là hệ tự xử lý Quay lại và có thể huỷ activity.
      expect(heXuLy.last, isTrue);
      expect(await tester.binding.handlePopRoute(), isTrue);
      expect(cau.goi.last, 'xuongNen');
      await tester.pumpAndSettle();
      expect(find.text('Cần cập nhật ứng dụng'), findsOneWidget);
      expect(find.text('màn con'), findsOneWidget);

      // Cử chỉ vuốt đi đường khác: Flutter hỏi MỌI quan sát viên, nên hiệu ứng
      // chuyển màn có thể tự đóng màn con dù cổng đã nhận cử chỉ.
      cau.goi.clear();
      Future<void> cuChi(MethodCall goi) => tester.binding.defaultBinaryMessenger
          .handlePlatformMessage(
            'flutter/backgesture',
            const StandardMethodCodec().encodeMethodCall(goi),
            (_) {},
          );
      await cuChi(
        const MethodCall('startBackGesture', <String, Object?>{
          'touchOffset': <double>[5, 300],
          'progress': 0.0,
          'swipeEdge': 0,
        }),
      );
      await tester.pump();
      await cuChi(const MethodCall('commitBackGesture'));
      await tester.pumpAndSettle();
      expect(cau.goi, <String>['xuongNen']);
      expect(goc.canPop(), isTrue);
    });

    testWidgets('không biết thì không khoá', (WidgetTester tester) async {
      final CongPhienBan cong = congGia(
        cau: CauGia()..mayChu = null,
        luat: LuatGia(canLen: banMoi, soBanCham: 1),
      );
      await dungApp(tester, cong);
      await cong.batDau();
      await tester.pumpAndSettle();
      expect(cong.khoa, isFalse);
      expect(find.byType(NavigationBar).hitTestable(), findsOneWidget);
    });

    testWidgets('Xuất dữ liệu ghi đủ ghi chú, kể cả chữ đang gõ dở', (
      WidgetTester tester,
    ) async {
      final SoTay soTay = SoTay(KhoGhiChuBoNho(<GhiChu>[ghiChu('a', 'Giỗ ông')]));
      final (_, CauGia cau, _) = await dungKhoa(tester, soTay: soTay);
      soTay.banNhap = () => ghiChu('b', 'Đang gõ');
      await tester.tap(nutVien('Xuất dữ liệu'));
      await tester.pumpAndSettle();
      final Map<String, dynamic> ra = jsonDecode(cau.daXuat!) as Map<String, dynamic>;
      final List<dynamic> ds = ra['ghiChu'] as List<dynamic>;
      expect(
        ds.map((dynamic g) => (g as Map<String, dynamic>)['tieuDe']),
        containsAll(<String>['Giỗ ông', 'Đang gõ']),
      );
      expect(cau.goi, contains('xuatDuLieu tsulich-so-tay-20261223.json'));
      expect(find.text('Đã lưu tệp dữ liệu.'), findsOneWidget);
    });
  });

  group('bản Google Play', () {
    Future<(CongPhienBan, CauGia)> dung(
      WidgetTester tester, {
      SoTay? soTay,
      bool chinhThuc = true,
    }) async {
      final CauGia cau = CauGia()..chinhThuc = chinhThuc;
      final CongPhienBan cong = congGia(
        cau: cau,
        luat: LuatGia(canLen: chinhThuc ? banMoi : null, soBanCham: 1),
        soTay: soTay,
        quaCuaHang: true,
      );
      await dungApp(tester, cong);
      await cong.batDau();
      await tester.pumpAndSettle();
      cau.goi.clear();
      return (cong, cau);
    }

    testWidgets('lưu chữ đang gõ rồi mở Play, không tải và không cài gì', (
      WidgetTester tester,
    ) async {
      final SoTay soTay = SoTay(KhoGhiChuBoNho());
      final (CongPhienBan cong, CauGia cau) = await dung(tester, soTay: soTay);
      soTay.banNhap = () => ghiChu('nhap', 'Đang gõ');
      await tester.tap(nut('Cập nhật ngay'));
      await tester.pumpAndSettle();
      expect(cau.goi, <String>['moCuaHang']);
      expect(soTay.danhSach.single.id, 'nhap');
      expect(cong.khoa, isTrue);
      expect(nut('Cập nhật ngay'), findsOneWidget);
    });

    testWidgets('không mở được Play: báo rõ, không dẫn tới APK ngoài Play', (
      WidgetTester tester,
    ) async {
      final (_, CauGia cau) = await dung(tester);
      cau.coCuaHang = false;
      await tester.tap(nut('Cập nhật ngay'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Không mở được Google Play'), findsOneWidget);
      expect(find.text('Tải thủ công'), findsNothing);

      cau.coCuaHang = true;
      await tester.tap(nut('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Không mở được Google Play'), findsNothing);
    });

    testWidgets('Cài đặt không có mục Website, Quyền riêng tư mở trang trên tsumind.com', (
      WidgetTester tester,
    ) async {
      final CauGia cau = CauGia();
      await dungApp(tester, congGia(cau: cau, quaCuaHang: true), tabDau: 4);
      expect(find.text('lich.tsumind.com'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Quyền riêng tư'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Quyền riêng tư'));
      await tester.pumpAndSettle();
      await tester.tap(nut('Mở'));
      await tester.pumpAndSettle();
      expect(cau.goi.last, 'moLienKet https://tsumind.com/privacy/tsulich');
    });

    testWidgets('bản không chính thức: chữ và nút đều dẫn tới Play, giữ chữ đang gõ', (
      WidgetTester tester,
    ) async {
      final SoTay soTay = SoTay(KhoGhiChuBoNho());
      final (_, CauGia cau) = await dung(tester, soTay: soTay, chinhThuc: false);
      soTay.banNhap = () => ghiChu('nhap', 'Đang gõ');
      expect(find.textContaining('từ Google Play'), findsOneWidget);
      expect(find.textContaining('tsumind.com'), findsNothing);
      await tester.tap(find.byType(FilledButton).hitTestable());
      await tester.pumpAndSettle();
      expect(cau.goi, <String>['moCuaHang']);
      expect(soTay.danhSach.single.id, 'nhap');
    });
  });

  group('huy hiệu bản cũ', () {
    for (final (int cham, String? ten, String? nhan) in <(int, String?, String?)>[
      (0, null, null),
      (1, 'badge-update-warning-64', 'Có phiên bản mới - cần cập nhật'),
      (2, 'badge-update-critical-64', 'Đã cũ nhiều phiên bản - cần cập nhật ngay'),
      (5, 'badge-update-critical-64', 'Đã cũ nhiều phiên bản - cần cập nhật ngay'),
    ]) {
      testWidgets('chậm $cham bản', (WidgetTester tester) async {
        final CongPhienBan cong = congGia(luat: LuatGia(soBanCham: cham));
        await dungApp(tester, cong, tabDau: 4);
        await cong.batDau();
        await tester.pumpAndSettle();
        if (ten == null) {
          expect(anh('badge-update'), findsNothing);
        } else {
          expect(anh(ten), findsOneWidget);
          expect(find.bySemanticsLabel(nhan!), findsOneWidget);
        }
      });
    }

    testWidgets('tương phản cao dùng bản riêng', (WidgetTester tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(highContrast: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final (_, _, _) = await dungKhoa(tester);
      expect(find.byType(HuyHieuCapNhat), findsWidgets);
      expect(anh('badge-update-warning-hc-128'), findsOneWidget);
    });
  });

  group('cập nhật một chạm', () {
    testWidgets('(a) gói hợp lệ: tải, lưu nháp và tab, rồi mới giao cài', (
      WidgetTester tester,
    ) async {
      final SoTay soTay = SoTay(KhoGhiChuBoNho());
      final (CongPhienBan cong, CauGia cau, _) = await dungKhoa(tester, soTay: soTay);
      soTay.banNhap = () => ghiChu('nhap', 'Đang gõ');
      cong.tabDangMo = 3;
      final SharedPreferences kho = await SharedPreferences.getInstance();
      int? tabLucCai;
      int? soGhiChuLucCai;
      cau
        ..choCai = Completer<void>()
        ..khiCai = () {
          tabLucCai = kho.getInt('cap_nhat.tab_mo_lai');
          soGhiChuLucCai = soTay.danhSach.length;
        };

      await tester.tap(nut('Cập nhật ngay'));
      await tester.pump();
      await tester.pump();
      expect(cau.goi.skip(1), <String>[
        'taiMoTa',
        'taiGoi bam',
        'xinQuyenBaoMoLai',
        'caiGoi bam',
      ]);
      expect(tabLucCai, 3);
      expect(soGhiChuLucCai, 1);
      expect(find.textContaining('hãy mở lại từ màn hình chính'), findsOneWidget);

      // Tiến trình mới đọc lại đúng tab, đúng một lần.
      expect(await CongPhienBan.layTabMoLai(), 3);
      expect(await CongPhienBan.layTabMoLai(), isNull);
      cau.choCai!.complete();
      await tester.pump();
    });

    testWidgets('mở lại đúng tab đã lưu', (WidgetTester tester) async {
      await dungApp(tester, congGia(), tabDau: 3);
      final NavigationBar thanh = tester.widget(find.byType(NavigationBar));
      expect(thanh.selectedIndex, 3);
    });

    testWidgets('(b) SHA-256 sai: dừng, không cài, có Thử lại và Tải thủ công', (
      WidgetTester tester,
    ) async {
      final (_, CauGia cau, _) = await dungKhoa(tester);
      cau.loiTai = MaLoiCapNhat.saiGoi;
      await tester.tap(nut('Cập nhật ngay'));
      await tester.pumpAndSettle();
      expect(find.textContaining('không qua được bước kiểm tra an toàn'), findsOneWidget);
      expect(cau.goi.where((String g) => g.startsWith('caiGoi')), isEmpty);

      await tester.tap(find.text('Tải thủ công'));
      await tester.pumpAndSettle();
      await tester.tap(nut('Mở'));
      await tester.pumpAndSettle();
      expect(cau.goi.last, 'moLienKet https://lich.tsumind.com/');

      cau.loiTai = null;
      await tester.tap(nut('Thử lại'));
      await tester.pump();
      await tester.pump();
      expect(cau.goi.last, 'caiGoi bam');
    });

    testWidgets('(c)(d)(f) mô tả gói bị lõi từ chối: không tải gói', (
      WidgetTester tester,
    ) async {
      final (CongPhienBan cong, CauGia cau, LuatGia luat) = await dungKhoa(tester);
      luat.tuChoiMoTa = true;
      await tester.tap(nut('Cập nhật ngay'));
      await tester.pumpAndSettle();
      expect(cong.loi, MaLoiCapNhat.saiGoi);
      expect(cau.goi.last, 'taiMoTa');
      expect(cong.khoa, isTrue);
    });

    testWidgets('(e) huỷ giữa chừng: về modal, vẫn khoá, tải lại được', (
      WidgetTester tester,
    ) async {
      final (CongPhienBan cong, CauGia cau, _) = await dungKhoa(tester);
      cau.choTai = Completer<void>();
      await tester.tap(nut('Cập nhật ngay'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Đang tải 10,0 / 20,0 MB (50%)'), findsOneWidget);

      await tester.tap(nutVien('Huỷ'));
      await tester.pumpAndSettle();
      expect(cau.goi.last, 'huyTai');
      expect(cong.buoc, BuocCapNhat.cho);
      expect(cong.khoa, isTrue);
      expect(nut('Cập nhật ngay'), findsOneWidget);
    });

    testWidgets('từ chối ở màn xác nhận của Android: về modal, bỏ tab đã lưu', (
      WidgetTester tester,
    ) async {
      final (CongPhienBan cong, CauGia cau, _) = await dungKhoa(tester);
      cau.loiCai = MaLoiCapNhat.huy;
      await tester.tap(nut('Cập nhật ngay'));
      await tester.pumpAndSettle();
      expect(cong.buoc, BuocCapNhat.cho);
      expect(await CongPhienBan.layTabMoLai(), isNull);
    });
  });

  group('không làm mất ghi chú', () {
    testWidgets('kho đọc hỏng: xuất và cập nhật đều không ghi đè kho', (
      WidgetTester tester,
    ) async {
      final KhoGhiChuBoNho kho = KhoGhiChuBoNho(<GhiChu>[ghiChu('cu', 'Giỗ ông')])..hong = true;
      final SoTay soTay = SoTay(kho);
      final (CongPhienBan cong, CauGia cau, _) = await dungKhoa(tester, soTay: soTay);
      await soTay.nap();
      soTay.banNhap = () => ghiChu('nhap', 'Đang gõ');

      await tester.tap(nut('Cập nhật ngay'));
      await tester.pumpAndSettle();
      expect(cong.loi, MaLoiCapNhat.luuNhap);
      expect(cau.goi.where((String g) => g.startsWith('caiGoi')), isEmpty);
      expect(find.textContaining('Chưa lưu được ghi chú đang gõ'), findsOneWidget);

      await tester.tap(nutVien('Xuất dữ liệu'));
      await tester.pumpAndSettle();
      expect(cau.daXuat, contains('Đang gõ'));
      expect(find.textContaining('Ghi chú cũ không đọc được'), findsOneWidget);
      expect(kho.trongKho.single.id, 'cu');

      // Bản nháp đã ra tệp thì không giữ người dùng lại nữa.
      await cong.capNhat();
      expect(cau.goi.last, 'caiGoi bam');
      expect(kho.trongKho.single.id, 'cu');
      await tester.pump();
    });

    testWidgets('kho đọc lại được thì lưu nháp cạnh ghi chú cũ', (WidgetTester tester) async {
      final KhoGhiChuBoNho kho = KhoGhiChuBoNho(<GhiChu>[ghiChu('cu', 'Giỗ ông')])..hong = true;
      final SoTay soTay = SoTay(kho);
      await soTay.nap();
      kho.hong = false;
      soTay.banNhap = () => ghiChu('nhap', 'Đang gõ');
      expect(await soTay.luuBanNhap(), isTrue);
      expect(kho.trongKho.map((GhiChu g) => g.id), unorderedEquals(<String>['cu', 'nhap']));
    });

    testWidgets('ghi kho lỗi: dừng trước khi cài, xuất vẫn đủ', (WidgetTester tester) async {
      final KhoGhiChuBoNho kho = KhoGhiChuBoNho(<GhiChu>[ghiChu('cu', 'Giỗ ông')]);
      final SoTay soTay = SoTay(kho);
      final (CongPhienBan cong, CauGia cau, _) = await dungKhoa(tester, soTay: soTay);
      kho.hongGhi = true;
      soTay.banNhap = () => ghiChu('nhap', 'Đang gõ');
      await tester.tap(nut('Cập nhật ngay'));
      await tester.pumpAndSettle();
      expect(cong.loi, MaLoiCapNhat.luuNhap);
      expect(await cong.xuatDuLieu(), KetQuaXuat.xong);
      expect(cau.daXuat, allOf(contains('Giỗ ông'), contains('Đang gõ')));
    });
  });

  group('phiên bản không chính thức', () {
    testWidgets('đúng câu chữ, đúng hai nút, ưu tiên hơn modal cập nhật', (
      WidgetTester tester,
    ) async {
      final CauGia cau = CauGia()..chinhThuc = false;
      final CongPhienBan cong = congGia(
        cau: cau,
        luat: LuatGia(canLen: banMoi, soBanCham: 1),
      );
      await dungApp(tester, cong);
      await cong.batDau();
      await tester.pumpAndSettle();
      expect(find.text('Phiên bản không chính thức'), findsOneWidget);
      expect(
        find.text(
          'Ứng dụng này đã bị sửa đổi hoặc không được tải từ nguồn chính thức nên không thể '
          'kết nối với hệ thống TsuMIND. Hãy tải bản chính thức tại tsumind.com.',
        ),
        findsOneWidget,
      );
      expect(find.text('Cần cập nhật ứng dụng'), findsNothing);
      expect(moiNut.hitTestable(), findsNWidgets(2));
      expect(nutVien('Xuất dữ liệu'), findsOneWidget);
      await tester.tap(nut('Tải bản chính thức'));
      await tester.pumpAndSettle();
      await tester.tap(nut('Mở'));
      await tester.pumpAndSettle();
      expect(cau.goi.last, 'moLienKet https://lich.tsumind.com/');
    });

    testWidgets('chữ ký khớp thì không có modal', (WidgetTester tester) async {
      final CongPhienBan cong = congGia();
      await dungApp(tester, cong);
      await cong.batDau();
      await tester.pumpAndSettle();
      expect(cong.khoa, isFalse);
      expect(find.text('Phiên bản không chính thức'), findsNothing);
    });
  });

  testWidgets('lịch kiểm: quay lại sau 30 phút và mỗi 6 giờ', (WidgetTester tester) async {
    DateTime luc = DateTime(2026, 12, 23, 10);
    final CauGia cau = CauGia();
    final CongPhienBan cong = congGia(cau: cau, dongHo: () => luc);
    int soLan() => cau.goi.where((String g) => g == 'taiBanKe').length;
    await dungApp(tester, cong);
    await cong.batDau();
    expect(soLan(), 1);

    Future<void> raVao(Duration bao) async {
      cong.didChangeAppLifecycleState(AppLifecycleState.paused);
      luc = luc.add(bao);
      cong.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await tester.pump();
    }

    await raVao(const Duration(minutes: 29));
    expect(soLan(), 1);
    await raVao(const Duration(minutes: 30));
    expect(soLan(), 2);
    await tester.pump(const Duration(hours: 6));
    expect(soLan(), 3);
  });

  testWidgets('màn sửa ghi chú trả bản nháp, lưu nháp rồi lưu thật không nhân đôi', (
    WidgetTester tester,
  ) async {
    final SoTay soTay = SoTay(KhoGhiChuBoNho());
    KetQuaSua? ketQua;
    await dungApp(tester, congGia(soTay: soTay));
    final NavigatorState goc = tester.state(find.byType(Navigator).first);
    unawaited(
      goc
          .push(
            MaterialPageRoute<KetQuaSua>(
              builder: (_) => GhiChuSuaView(service: FakeCalendarService(), soTay: soTay),
            ),
          )
          .then((KetQuaSua? k) => ketQua = k),
    );
    await tester.pumpAndSettle();
    await soTay.luuBanNhap();
    expect(soTay.danhSach, isEmpty, reason: 'chưa gõ gì thì không có nháp');

    await tester.enterText(find.byType(TextField).last, 'Mua hoa\nvà quả');
    await soTay.luuBanNhap();
    expect(soTay.danhSach.single.tieuDe, 'Mua hoa');

    await tester.enterText(find.byType(TextField).first, 'Rằm');
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle();
    await soTay.them(ketQua!.ghiChu!);
    expect(soTay.danhSach.single.tieuDe, 'Rằm');
    expect(soTay.banNhap, isNull);
  });
}
