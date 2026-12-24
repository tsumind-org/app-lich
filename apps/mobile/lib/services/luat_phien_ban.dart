/// Phần quyết định của cổng phiên bản, chạy trong lõi Rust (`tsulich-integrity`).
library;

import 'dart:convert';

import '../src/rust/api/update.dart' as rust;
import 'cau_cap_nhat.dart';

/// Kênh của bản tải từ website, tên theo hợp đồng của bản kê.
const String kenhTrucTiep = 'github';

/// Kênh của bản Google Play.
const String kenhPlay = 'play';

/// Quyết định cho bản đang chạy.
typedef QuyetDinh = ({String? canLen, int soBanCham, bool luuBanMoi});

/// Ba địa chỉ của một bản cập nhật.
typedef DiaChiGoi = ({String moTa, String chuKy, String goi});

/// Gói đã được phép tải.
typedef GoiCapNhat = ({int kichThuoc, String sha256});

/// Hợp đồng với lõi; test thay bằng bản giả.
abstract interface class LuatPhienBan {
  /// Kiểm [moi] và [dem] rồi quyết định. Không biết thì không khoá.
  QuyetDinh quyetDinh({
    required TepCoChuKy? moi,
    required TepCoChuKy? dem,
    required DateTime bayGio,
    required String phienBan,
  });

  /// Địa chỉ tải của bản [dich].
  DiaChiGoi diaChi({
    required String dich,
    required String phienBan,
    required String kienTruc,
  });

  /// Kiểm mô tả gói. Ném [LoiCapNhat] mã `saiGoi` khi không đạt.
  GoiCapNhat kiemMoTa({
    required TepCoChuKy moTa,
    required String dich,
    required String phienBan,
    required String kienTruc,
  });
}

/// Bản thật. Gọi sau khi `RustLib.init()` đã xong.
class LuatPhienBanRust implements LuatPhienBan {
  /// Tạo bộ luật.
  const LuatPhienBanRust({this.kenh = kenhTrucTiep});

  /// Kênh trong bản kê mà bản này nghe theo.
  final String kenh;

  @override
  QuyetDinh quyetDinh({
    required TepCoChuKy? moi,
    required TepCoChuKy? dem,
    required DateTime bayGio,
    required String phienBan,
  }) {
    final Map<String, dynamic> ra = _doc(
      rust.updateDecisionJson(
        freshBody: moi?.noiDung,
        freshSignature: moi?.chuKy,
        cachedBody: dem?.noiDung,
        cachedSignature: dem?.chuKy,
        nowSeconds: bayGio.millisecondsSinceEpoch ~/ 1000,
        currentVersion: phienBan,
        channelName: kenh,
      ),
    );
    return (
      canLen: ra['required'] as String?,
      soBanCham: ra['behind'] as int,
      luuBanMoi: ra['store_fresh'] as bool,
    );
  }

  @override
  DiaChiGoi diaChi({
    required String dich,
    required String phienBan,
    required String kienTruc,
  }) {
    final Map<String, dynamic> ra = _kiem(
      () => rust.updateUrlsJson(
        targetVersion: dich,
        currentVersion: phienBan,
        archName: kienTruc,
      ),
    );
    return (
      moTa: ra['descriptor'] as String,
      chuKy: ra['signature'] as String,
      goi: ra['asset'] as String,
    );
  }

  @override
  GoiCapNhat kiemMoTa({
    required TepCoChuKy moTa,
    required String dich,
    required String phienBan,
    required String kienTruc,
  }) {
    final Map<String, dynamic> ra = _kiem(
      () => rust.updatePackageJson(
        descriptorBody: moTa.noiDung,
        descriptorSignature: moTa.chuKy,
        targetVersion: dich,
        currentVersion: phienBan,
        archName: kienTruc,
      ),
    );
    return (kichThuoc: ra['size'] as int, sha256: ra['sha256'] as String);
  }

  static Map<String, dynamic> _doc(String json) => jsonDecode(json) as Map<String, dynamic>;

  /// Lõi từ chối vì lý do nào thì với người dùng cũng là một: gói không an toàn.
  static Map<String, dynamic> _kiem(String Function() viec) {
    try {
      return _doc(viec());
    } on Object {
      throw const LoiCapNhat(MaLoiCapNhat.saiGoi);
    }
  }
}
