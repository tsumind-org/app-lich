/// Điểm vào của app TsuLich.
library;

import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/rust_calendar_service.dart';
import 'settings/display_settings.dart';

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
  await settings.load();

  runApp(
    TsuLichApp(
      service: RustCalendarService(),
      settings: settings,
      appVersion: appVersion,
    ),
  );
}
