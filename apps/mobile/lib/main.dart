/// Điểm vào của app TsuLich.
library;

import 'dart:async';

import 'package:flutter/services.dart' show appFlavor;
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'models/ghi_chu.dart';
import 'services/cong_phien_ban.dart';
import 'services/giay_phep.dart';
import 'services/kho_ghi_chu.dart';
import 'services/luat_phien_ban.dart';
import 'services/nhac_viec.dart';
import 'services/rust_calendar_service.dart';
import 'services/so_tay.dart';
import 'services/widget_lich.dart';
import 'settings/display_settings.dart';
import 'settings/reminder_settings.dart';

/// Phiên bản app, giữ khớp `version` trong `pubspec.yaml`.
///
/// Đọc từ hằng thay vì gói `package_info_plus`: một gói chỉ để lấy một chuỗi là
/// thêm một phụ thuộc vào chuỗi cung ứng mà không đổi được gì
/// (`PRODUCT_POLICY.md` mục 5.1 điểm 6 - gọn gàng, tối giản). Cổng chặn lệch:
/// `test/version_khop_pubspec_test.dart`.
const String appVersion = '26.12.2501-beta.1';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  dangKyGiayPhep();

  final DisplaySettings settings = DisplaySettings();
  final ReminderSettings reminders = ReminderSettings();
  await settings.load();
  await reminders.load();

  // Sổ tay KHÔNG nạp ở đây mà nạp sau khung hình đầu: nó đọc qua kênh sang
  // Keystore, mà ngân sách khởi động nguội là 1,5 giây.
  final SoTay soTay = SoTay(const KhoGhiChuKenh());

  final RustCalendarService service = RustCalendarService();

  // `gan` trước `runApp`, xem lý do ở `CongPhienBan`.
  const bool banPlay = appFlavor == 'play';
  final CongPhienBan cong = CongPhienBan(
    phienBan: appVersion,
    soTay: soTay,
    sanSang: service.ensureReady,
    luat: const LuatPhienBanRust(kenh: banPlay ? kenhPlay : kenhTrucTiep),
    quaCuaHang: banPlay,
  )..gan();
  final int? tabMoLai = await CongPhienBan.layTabMoLai();

  runApp(
    TsuLichApp(
      service: service,
      settings: settings,
      reminders: reminders,
      soTay: soTay,
      cong: cong,
      tabDau: tabMoLai ?? HomeShell.tabMacDinh,
    ),
  );

  // Các việc nền, chạy SAU khung hình đầu: ngân sách khởi động nguội là 1,5
  // giây (`docs/PLAN.md`), không tiêu vào thứ người dùng chưa nhìn. Mọi hàm
  // ở đây tự nuốt lỗi.
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    unawaited(cong.batDau());

    final DateTime bayGio = DateTime.now();

    // Nạp sổ tay ở đây chứ không để màn sổ tay tự nạp: lưới lịch tháng cần
    // biết ngày nào có ghi chú để chấm dấu, mà người dùng thấy lưới trước khi
    // họ mở sổ tay. Để màn sổ tay nạp thì chấm chỉ hiện sau lần đầu mở sổ tay,
    // và biến mất sau mỗi lần khởi động lại app.
    await soTay.nap();

    await capNhatWidgetLich(service, tuNgay: bayGio);

    // Đặt lại mốc nhắc mỗi lần mở app: danh sách cũ sẽ cạn sau vài tháng, và
    // đây là chỗ duy nhất chắc chắn chạy được mà không cần quyền nền nào.
    //
    // Điều kiện `MUST` xét cả hai nguồn mốc. Chỉ xét `reminders.coBat` thì
    // người tắt hết nhắc mùng 1, rằm, ngày lễ nhưng có đặt lời nhắc giỗ sẽ
    // không bao giờ được tính lại mốc, và lời nhắc của họ lặng lẽ cạn.
    if (reminders.coBat || soTay.danhSach.any((GhiChu g) => g.nhac)) {
      await capNhatNhacViec(
        service,
        loai: reminders.loaiDangBat,
        baoTruoc: reminders.baoTruoc,
        gio: reminders.gio,
        phut: reminders.phut,
        bayGio: bayGio,
        ghiChu: soTay.danhSach,
      );
    }
  });
}
