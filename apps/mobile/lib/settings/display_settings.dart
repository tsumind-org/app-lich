/// Cài đặt hiển thị của người dùng.
///
/// Dữ liệu mức **D1** (`docs/ARCHITECTURE.md` mục 6): chỉ nằm trong thiết bị,
/// không đồng bộ đi đâu (ADR-0008). Không có gì riêng tư nên không mã hoá; ghi
/// chú người dùng ở Phase P11 là D2 và sẽ dùng kho khoá của hệ điều hành.
library;

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ba cài đặt hiển thị, lưu trong thiết bị.
class DisplaySettings extends ChangeNotifier {
  /// Tạo bộ cài đặt với giá trị mặc định.
  ///
  /// Test truyền kho cài đặt vào để không chạm kho thật của thiết bị; app thật
  /// để trống và kho được nạp ở lần đọc đầu tiên.
  DisplaySettings([this._store]);

  /// Khoá lưu cài đặt. Đổi khoá là mất cài đặt của người dùng, nên giữ nguyên.
  static const String _keyShowLunarDay = 'display.show_lunar_day';
  static const String _keyShowHolidayName = 'display.show_holiday_name';
  static const String _keyWeekStartsOnMonday = 'display.week_starts_on_monday';

  /// Kho cài đặt của thiết bị, nạp chậm ở lần đọc hoặc ghi đầu tiên.
  SharedPreferences? _store;

  bool _showLunarDay = true;
  bool _showHolidayName = true;
  bool _weekStartsOnMonday = true;

  /// Có hiện chữ ngày âm nhỏ trong mỗi ô lịch hay không.
  bool get showLunarDay => _showLunarDay;

  /// Có hiện tên ngày lễ trong ô lịch hay không.
  bool get showHolidayName => _showHolidayName;

  /// Cột đầu của lưới là thứ hai (`true`) hay chủ nhật (`false`).
  ///
  /// Mặc định là thứ hai, đúng cách lịch Việt Nam in.
  bool get weekStartsOnMonday => _weekStartsOnMonday;

  /// Đọc cài đặt đã lưu. Gọi một lần lúc khởi động.
  Future<void> load() async {
    final SharedPreferences store = _store ??= await SharedPreferences.getInstance();
    _showLunarDay = store.getBool(_keyShowLunarDay) ?? true;
    _showHolidayName = store.getBool(_keyShowHolidayName) ?? true;
    _weekStartsOnMonday = store.getBool(_keyWeekStartsOnMonday) ?? true;
    notifyListeners();
  }

  /// Bật tắt chữ ngày âm trong ô lịch.
  Future<void> setShowLunarDay(bool value) async {
    _showLunarDay = value;
    notifyListeners();
    await _write(_keyShowLunarDay, value);
  }

  /// Bật tắt tên ngày lễ trong ô lịch.
  Future<void> setShowHolidayName(bool value) async {
    _showHolidayName = value;
    notifyListeners();
    await _write(_keyShowHolidayName, value);
  }

  /// Đổi thứ bắt đầu tuần.
  Future<void> setWeekStartsOnMonday(bool value) async {
    _weekStartsOnMonday = value;
    notifyListeners();
    await _write(_keyWeekStartsOnMonday, value);
  }

  Future<void> _write(String key, bool value) async {
    final SharedPreferences store = _store ??= await SharedPreferences.getInstance();
    await store.setBool(key, value);
  }
}
