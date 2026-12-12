/// Cài đặt nhắc việc tại chỗ.
///
/// Dữ liệu mức **D1** (`docs/ARCHITECTURE.md` mục 6): chỉ là bật/tắt và giờ
/// nhắc, không có một chữ nào người dùng gõ. Lời nhắc tự đặt (có tên việc
/// riêng) là D2 và thuộc Phase P11 cùng sổ tay ghi chú - xem
/// `lib/services/nhac_viec.dart`.
library;

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/nhac_viec.dart';

/// Những lựa chọn "báo trước mấy ngày" mà giao diện cho chọn.
const List<int> soNgayBaoTruocChonDuoc = <int>[0, 1, 2, 3];

/// Cài đặt phần nhắc việc, lưu trong thiết bị.
class ReminderSettings extends ChangeNotifier {
  /// Tạo bộ cài đặt với giá trị mặc định (tắt hết).
  ///
  /// Mặc định **tắt**: app không tự bật thông báo cho người chưa xin
  /// (`DESIGN_SYSTEM.md` mục 3 - không làm phiền).
  ReminderSettings([this._store]);

  /// Khoá lưu cài đặt. Đổi khoá là mất cài đặt của người dùng, nên giữ nguyên.
  static const String _keyMungMot = 'remind.mung_mot';
  static const String _keyRam = 'remind.ram';
  static const String _keyNgayLe = 'remind.ngay_le';
  static const String _keyBaoTruoc = 'remind.bao_truoc';
  static const String _keyGio = 'remind.gio';
  static const String _keyPhut = 'remind.phut';

  SharedPreferences? _store;

  bool _mungMot = false;
  bool _ram = false;
  bool _ngayLe = false;
  int _baoTruoc = 1;
  int _gio = 7;
  int _phut = 0;

  /// Nhắc ngày mùng 1 âm lịch.
  bool get mungMot => _mungMot;

  /// Nhắc ngày rằm.
  bool get ram => _ram;

  /// Nhắc ngày lễ Việt Nam.
  bool get ngayLe => _ngayLe;

  /// Báo trước mấy ngày; 0 là đúng hôm đó.
  int get baoTruoc => _baoTruoc;

  /// Giờ hiện lời nhắc.
  int get gio => _gio;

  /// Phút hiện lời nhắc.
  int get phut => _phut;

  /// Những loại mốc đang bật.
  Set<LoaiNhac> get loaiDangBat => <LoaiNhac>{
    if (_mungMot) LoaiNhac.mungMot,
    if (_ram) LoaiNhac.ram,
    if (_ngayLe) LoaiNhac.ngayLe,
  };

  /// Có loại nào đang bật hay không.
  bool get coBat => loaiDangBat.isNotEmpty;

  /// Đọc cài đặt đã lưu. Gọi một lần lúc khởi động.
  Future<void> load() async {
    final SharedPreferences store = _store ??= await SharedPreferences.getInstance();
    _mungMot = store.getBool(_keyMungMot) ?? false;
    _ram = store.getBool(_keyRam) ?? false;
    _ngayLe = store.getBool(_keyNgayLe) ?? false;
    _baoTruoc = store.getInt(_keyBaoTruoc) ?? 1;
    _gio = store.getInt(_keyGio) ?? 7;
    _phut = store.getInt(_keyPhut) ?? 0;
    notifyListeners();
  }

  /// Bật tắt nhắc mùng 1.
  Future<void> setMungMot(bool value) async {
    _mungMot = value;
    notifyListeners();
    await _writeBool(_keyMungMot, value);
  }

  /// Bật tắt nhắc ngày rằm.
  Future<void> setRam(bool value) async {
    _ram = value;
    notifyListeners();
    await _writeBool(_keyRam, value);
  }

  /// Bật tắt nhắc ngày lễ.
  Future<void> setNgayLe(bool value) async {
    _ngayLe = value;
    notifyListeners();
    await _writeBool(_keyNgayLe, value);
  }

  /// Đổi số ngày báo trước.
  Future<void> setBaoTruoc(int value) async {
    _baoTruoc = value;
    notifyListeners();
    await _writeInt(_keyBaoTruoc, value);
  }

  /// Đổi giờ hiện lời nhắc.
  Future<void> setGioPhut(int gio, int phut) async {
    _gio = gio;
    _phut = phut;
    notifyListeners();
    await _writeInt(_keyGio, gio);
    await _writeInt(_keyPhut, phut);
  }

  /// Tắt mọi loại cùng lúc (người dùng từ chối quyền thông báo).
  Future<void> tatHet() async {
    _mungMot = false;
    _ram = false;
    _ngayLe = false;
    notifyListeners();
    await _writeBool(_keyMungMot, false);
    await _writeBool(_keyRam, false);
    await _writeBool(_keyNgayLe, false);
  }

  Future<void> _writeBool(String key, bool value) async {
    final SharedPreferences store = _store ??= await SharedPreferences.getInstance();
    await store.setBool(key, value);
  }

  Future<void> _writeInt(String key, int value) async {
    final SharedPreferences store = _store ??= await SharedPreferences.getInstance();
    await store.setInt(key, value);
  }
}
