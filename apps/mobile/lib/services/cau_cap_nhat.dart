/// Cầu sang phần Android của cổng phiên bản: tải, đệm, cài, xuất tệp, mở liên kết.
///
/// Lớp này không quyết định gì. Chữ ký và phiên bản do lõi Rust kiểm
/// (`cong_phien_ban.dart` điều phối), thao tác hệ điều hành ở `KenhCapNhat.kt`.
library;

import 'package:flutter/services.dart';

import 'nhac_viec.dart' show xinQuyenThongBao;

/// Hai tệp đi cùng nhau: nội dung và chữ ký của đúng nội dung đó.
typedef TepCoChuKy = ({Uint8List noiDung, Uint8List chuKy});

/// Vì sao một bước cập nhật dừng lại.
enum MaLoiCapNhat {
  /// Người dùng huỷ, hoặc từ chối ở màn xác nhận của Android.
  huy,

  /// Không tải được.
  mang,

  /// Chữ ký, SHA-256, kích thước, tên gói hoặc phiên bản không khớp.
  saiGoi,

  /// Hết dung lượng.
  boNho,

  /// Người dùng chưa cho phép app cài bản cập nhật.
  chuaChoPhep,

  /// Chữ đang gõ trong sổ tay chưa lưu được nên chưa dám cài.
  luuNhap,

  /// Không mở được Google Play.
  cuaHang,

  /// Mọi lỗi khác của trình cài.
  khac,
}

/// Lỗi của luồng cập nhật.
class LoiCapNhat implements Exception {
  /// Tạo lỗi mang mã [ma].
  const LoiCapNhat(this.ma);

  /// Mã lỗi.
  final MaLoiCapNhat ma;

  @override
  String toString() => 'LoiCapNhat(${ma.name})';
}

/// Hợp đồng với phía Android; test thay bằng bản giả.
abstract interface class CauCapNhat {
  /// Bản đang chạy ký đúng chứng thư phát hành. Không đọc được cũng là `false`.
  Future<bool> banChinhThuc();

  /// Biến thể gói cho máy này: `arm64` hoặc `universal`.
  Future<String> kienTruc();

  /// Tải bản kê phiên bản.
  Future<TepCoChuKy> taiBanKe(String phienBan);

  /// Bản kê đã đệm, `null` khi chưa có.
  Future<TepCoChuKy?> docDem();

  /// Ghi đè bản đệm.
  Future<void> luuDem(TepCoChuKy banKe);

  /// Tải mô tả gói.
  Future<TepCoChuKy> taiMoTa(String moTa, String chuKy, String phienBan);

  /// Tải gói và so kích thước, SHA-256.
  Future<void> taiGoi({
    required String diaChi,
    required int kichThuoc,
    required String sha256,
    required String phienBan,
    required void Function(int daNhan) tienTrinh,
  });

  /// Dừng lượt tải đang chạy và xoá tệp tạm.
  Future<void> huyTai();

  /// Xin quyền hiện thông báo "chạm để mở lại" sau khi cài đè.
  ///
  /// Android 13 đã đo là chặn app tự mở lại, nên thiếu quyền này thì cài xong
  /// người dùng chỉ thấy màn hình chính.
  Future<void> xinQuyenBaoMoLai();

  /// Giao gói đã tải cho trình cài của Android.
  Future<void> caiGoi(String sha256);

  /// Mở trang của app trong Google Play. Chỉ biến thể `play` có; `false` là
  /// không mở được.
  Future<bool> moCuaHang();

  /// Lưu [noiDung] vào nơi người dùng chọn. Trả `false` khi họ bỏ ngang.
  Future<bool> xuatDuLieu({required String tenTep, required String noiDung});

  /// Mở một trang của hệ TsuMIND trong trình duyệt.
  Future<bool> moLienKet(String diaChi);

  /// Đưa app xuống nền, giữ nguyên các màn đang mở.
  Future<void> xuongNen();
}

/// Bản cài đặt thật qua kênh `/cap_nhat`. Tên phải khớp `KenhCapNhat.TEN`.
class CauCapNhatKenh implements CauCapNhat {
  /// Tạo cầu.
  const CauCapNhatKenh();

  static const MethodChannel _kenh = MethodChannel('com.tsumind.tsulich/cap_nhat');

  @override
  Future<bool> banChinhThuc() async {
    try {
      return await _kenh.invokeMethod<bool>('banChinhThuc') ?? false;
    } on MissingPluginException {
      // Không chạy trên Android: không có gói cài đặt nào để kiểm.
      return true;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<String> kienTruc() async =>
      await _goi<String>('kienTruc') ?? (throw const LoiCapNhat(MaLoiCapNhat.khac));

  @override
  Future<TepCoChuKy> taiBanKe(String phienBan) async => _haiTep(
    await _goi<List<Object?>>('taiBanKe', <String, Object>{'phienBan': phienBan}),
  );

  @override
  Future<TepCoChuKy?> docDem() async {
    final List<Object?>? tho = await _goi<List<Object?>>('docDem');
    return tho == null ? null : _haiTep(tho);
  }

  @override
  Future<void> luuDem(TepCoChuKy banKe) => _goi<void>('luuDem', <String, Object>{
    'banKe': banKe.noiDung,
    'chuKy': banKe.chuKy,
  });

  @override
  Future<TepCoChuKy> taiMoTa(String moTa, String chuKy, String phienBan) async => _haiTep(
    await _goi<List<Object?>>('taiMoTa', <String, Object>{
      'moTa': moTa,
      'chuKy': chuKy,
      'phienBan': phienBan,
    }),
  );

  @override
  Future<void> taiGoi({
    required String diaChi,
    required int kichThuoc,
    required String sha256,
    required String phienBan,
    required void Function(int daNhan) tienTrinh,
  }) {
    _kenh.setMethodCallHandler((MethodCall goi) async {
      if (goi.method == 'tienTrinh') {
        tienTrinh(goi.arguments as int);
      }
    });
    return _goi<void>('taiGoi', <String, Object>{
      'diaChi': diaChi,
      'kichThuoc': kichThuoc,
      'sha256': sha256,
      'phienBan': phienBan,
    });
  }

  @override
  Future<void> huyTai() => _goi<void>('huyTai');

  @override
  Future<void> xinQuyenBaoMoLai() => xinQuyenThongBao();

  @override
  Future<void> caiGoi(String sha256) =>
      _goi<void>('caiGoi', <String, Object>{'sha256': sha256});

  @override
  Future<bool> moCuaHang() async {
    try {
      return await _goi<bool>('moCuaHang') ?? false;
    } on LoiCapNhat {
      return false;
    }
  }

  @override
  Future<bool> xuatDuLieu({required String tenTep, required String noiDung}) async =>
      await _goi<bool>('xuatDuLieu', <String, Object>{
        'tenTep': tenTep,
        'noiDung': noiDung,
      }) ??
      false;

  @override
  Future<bool> moLienKet(String diaChi) async {
    try {
      return await _goi<bool>('moLienKet', diaChi) ?? false;
    } on LoiCapNhat {
      return false;
    }
  }

  @override
  Future<void> xuongNen() async {
    try {
      await _goi<void>('xuongNen');
    } on LoiCapNhat {
      // Người dùng vẫn còn nút Home.
    }
  }

  TepCoChuKy _haiTep(List<Object?>? tho) {
    if (tho case [final Uint8List noiDung, final Uint8List chuKy]) {
      return (noiDung: noiDung, chuKy: chuKy);
    }
    throw const LoiCapNhat(MaLoiCapNhat.khac);
  }

  Future<T?> _goi<T>(String ten, [Object? thamSo]) async {
    try {
      return await _kenh.invokeMethod<T>(ten, thamSo);
    } on MissingPluginException {
      throw const LoiCapNhat(MaLoiCapNhat.khac);
    } on PlatformException catch (loi) {
      throw LoiCapNhat(switch (loi.code) {
        'HUY' => MaLoiCapNhat.huy,
        'MANG' => MaLoiCapNhat.mang,
        'SAI_GOI' => MaLoiCapNhat.saiGoi,
        'BO_NHO' => MaLoiCapNhat.boNho,
        'CHUA_CHO_PHEP' => MaLoiCapNhat.chuaChoPhep,
        _ => MaLoiCapNhat.khac,
      });
    }
  }
}
