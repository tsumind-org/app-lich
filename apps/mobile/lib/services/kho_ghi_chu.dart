/// Lớp lưu sổ tay ghi chú - dữ liệu **D2**, mã hoá bằng kho khoá hệ điều hành.
///
/// Dart `MUST NOT` tự mã hoá: khoá phải nằm trong `AndroidKeyStore`, mà Dart
/// không chạm tới kho đó. Tệp này chỉ chuyển một chuỗi JSON qua kênh sang
/// `android/.../KhoAnToan.kt`, nơi mã hoá thật sự xảy ra.
///
/// Giao diện chỉ biết [KhoGhiChu]; nhờ vậy test chạy với [KhoGhiChuBoNho] mà
/// không cần thiết bị, đúng cách `calendar_service.dart` đã làm cho lõi lịch.
library;

import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/ghi_chu.dart';

/// Kênh sang phần Android thuần. Tên phải khớp `MainActivity.KENH_SO_TAY`.
///
/// Tách khỏi kênh `/widget` có chủ đích: kênh kia chuyển dữ liệu lịch đã tính
/// sẵn, công khai hết; kênh này chuyển chữ người dùng gõ. Hai mức dữ liệu khác
/// nhau thì đi hai đường khác nhau, để sau này không ai vô tình ghi nhầm D2
/// vào kho thường của bên kia.
const MethodChannel kenhSoTay = MethodChannel('com.tsumind.tsulich/so_tay');

/// Kho hỏng, không đọc được dữ liệu cũ.
///
/// Gần như luôn nghĩa là **khoá trong Keystore đã mất**: gỡ app rồi cài lại,
/// khôi phục dữ liệu từ máy khác, hoặc người dùng bỏ khoá màn hình trên vài
/// dòng máy. Dữ liệu cũ không cứu được, nên giao diện `MUST` nói thẳng thay vì
/// hiện sổ tay trống - người dùng cần biết là họ mất ghi chú, không phải tưởng
/// mình chưa từng ghi.
class KhoHongException implements Exception {
  /// Tạo ngoại lệ kèm thông báo tiếng Việt lấy nguyên văn từ phía Android.
  const KhoHongException(this.message);

  /// Thông báo hiện được cho người dùng.
  final String message;

  @override
  String toString() => 'KhoHongException: $message';
}

/// Hợp đồng lưu trữ sổ tay.
abstract interface class KhoGhiChu {
  /// Đọc toàn bộ ghi chú đã lưu. Chưa có gì thì trả danh sách rỗng.
  ///
  /// Ném [KhoHongException] khi có dữ liệu nhưng không giải mã được.
  Future<List<GhiChu>> doc();

  /// Ghi đè toàn bộ sổ tay.
  Future<void> ghi(List<GhiChu> danhSach);

  /// Xoá sạch kho. Dùng khi người dùng chọn bắt đầu lại sau khi kho hỏng.
  Future<void> xoa();
}

/// Bản cài đặt thật: đẩy JSON qua kênh sang `KhoAnToan.kt`.
class KhoGhiChuKenh implements KhoGhiChu {
  /// Tạo kho dùng kênh [kenh]; để trống thì dùng [kenhSoTay].
  const KhoGhiChuKenh([MethodChannel? kenh]) : _kenh = kenh ?? kenhSoTay;

  final MethodChannel _kenh;

  /// Mã lỗi mà `MainActivity` trả khi kho hỏng.
  static const String maKhoHong = 'KHO_HONG';

  @override
  Future<List<GhiChu>> doc() async {
    final String? tho;
    try {
      tho = await _kenh.invokeMethod<String>('docSoTay');
    } on MissingPluginException {
      // Không chạy trên Android (test, bản máy tính): sổ tay rỗng.
      return <GhiChu>[];
    } on PlatformException catch (loi) {
      if (loi.code == maKhoHong) {
        throw KhoHongException(loi.message ?? 'Không mở được sổ tay trên máy này');
      }
      rethrow;
    }

    if (tho == null || tho.isEmpty) {
      return <GhiChu>[];
    }
    return bocJson(tho);
  }

  @override
  Future<void> ghi(List<GhiChu> danhSach) async {
    try {
      await _kenh.invokeMethod<void>(
        'ghiSoTay',
        jsonEncode(danhSach.map((GhiChu g) => g.toJson()).toList()),
      );
    } on MissingPluginException {
      // Không chạy trên Android: không có gì để ghi.
    } on PlatformException catch (loi) {
      throw KhoHongException(loi.message ?? 'Không ghi được sổ tay');
    }
  }

  @override
  Future<void> xoa() async {
    try {
      await _kenh.invokeMethod<void>('xoaSoTay');
    } on MissingPluginException {
      // Không chạy trên Android: không có gì để xoá.
    }
  }
}

/// Bóc danh sách ghi chú từ chuỗi JSON đã giải mã.
///
/// Hàm thuần, tách riêng để test được mà không cần kênh. Một phần tử hỏng bị
/// **bỏ qua** chứ không làm hỏng cả danh sách: mất một ghi chú vẫn hơn mất
/// toàn bộ sổ tay.
List<GhiChu> bocJson(String tho) {
  final Object? doc;
  try {
    doc = jsonDecode(tho);
  } on FormatException {
    throw const KhoHongException('Dữ liệu sổ tay sai khuôn, không đọc được');
  }

  if (doc is! List) {
    throw const KhoHongException('Dữ liệu sổ tay sai khuôn, không đọc được');
  }

  final List<GhiChu> ketQua = <GhiChu>[];
  for (final Object? phan in doc) {
    if (phan is! Map<String, dynamic>) {
      continue;
    }
    final GhiChu ghiChu = GhiChu.tuJson(phan);
    if (ghiChu.id.isEmpty) {
      continue;
    }
    ketQua.add(ghiChu);
  }
  return ketQua;
}

/// Kho nằm trong bộ nhớ, cho test widget và bản chạy ngoài Android.
class KhoGhiChuBoNho implements KhoGhiChu {
  /// Tạo kho rỗng, hoặc kho đã có sẵn [banDau].
  KhoGhiChuBoNho([List<GhiChu>? banDau]) : _danhSach = <GhiChu>[...?banDau];

  List<GhiChu> _danhSach;

  /// Nội dung đang nằm trong kho, đọc được cả khi [hong].
  List<GhiChu> get trongKho => List<GhiChu>.unmodifiable(_danhSach);

  /// Đặt `true` để mọi lượt đọc ném [KhoHongException] - dựng lại ca kho hỏng.
  bool hong = false;

  /// Đặt `true` để mọi lượt ghi hỏng - dựng lại ca hết dung lượng.
  bool hongGhi = false;

  @override
  Future<List<GhiChu>> doc() async {
    if (hong) {
      throw const KhoHongException('Không mở được sổ tay trên máy này');
    }
    return <GhiChu>[..._danhSach];
  }

  @override
  Future<void> ghi(List<GhiChu> danhSach) async {
    if (hongGhi) {
      throw const KhoHongException('Không ghi được sổ tay');
    }
    _danhSach = <GhiChu>[...danhSach];
  }

  @override
  Future<void> xoa() async {
    _danhSach = <GhiChu>[];
    hong = false;
  }
}
