/// Điểm vào của app TsuLich.
library;

import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/nhac_viec.dart';
import 'services/rust_calendar_service.dart';
import 'services/widget_lich.dart';
import 'settings/display_settings.dart';
import 'settings/reminder_settings.dart';

/// Phiên bản app, giữ khớp `version` trong `pubspec.yaml`.
///
/// Đọc từ hằng thay vì gói `package_info_plus`: một gói chỉ để lấy một chuỗi là
/// thêm một phụ thuộc vào chuỗi cung ứng mà không đổi được gì
/// (`PRODUCT_POLICY.md` mục 5.1 điểm 6 - gọn gàng, tối giản). Cổng chặn lệch:
/// `test/version_khop_pubspec_test.dart`.
const String appVersion = '0.1.0';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final DisplaySettings settings = DisplaySettings();
  final ReminderSettings reminders = ReminderSettings();
  await settings.load();
  await reminders.load();

  final RustCalendarService service = RustCalendarService();

  runApp(
    TsuLichApp(
      service: service,
      settings: settings,
      reminders: reminders,
      appVersion: appVersion,
    ),
  );

  // Hai việc nền, chạy SAU khung hình đầu: ngân sách khởi động nguội là 1,5
  // giây (`docs/PLAN.md`), không tiêu vào thứ người dùng chưa nhìn. Cả hai hàm
  // tự nuốt lỗi nên không cần `await`.
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    final DateTime bayGio = DateTime.now();
    await capNhatWidgetLich(service, tuNgay: bayGio);

    // Đặt lại mốc nhắc mỗi lần mở app: danh sách cũ sẽ cạn sau vài tháng, và
    // đây là chỗ duy nhất chắc chắn chạy được mà không cần quyền nền nào.
    if (reminders.coBat) {
      await capNhatNhacViec(
        service,
        loai: reminders.loaiDangBat,
        baoTruoc: reminders.baoTruoc,
        gio: reminders.gio,
        phut: reminders.phut,
        bayGio: bayGio,
      );
    }
  });
}
