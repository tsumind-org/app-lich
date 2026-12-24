/// Bản giả của cầu Android và lõi Rust cho test cổng phiên bản.
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:tsulich/services/cau_cap_nhat.dart';
import 'package:tsulich/services/cong_phien_ban.dart';
import 'package:tsulich/services/kho_ghi_chu.dart';
import 'package:tsulich/services/luat_phien_ban.dart';
import 'package:tsulich/services/so_tay.dart';

/// Phiên bản đang chạy trong test.
const String banCu = '26.12.2301';

/// Phiên bản mới trong test.
const String banMoi = '27.1.0101';

/// Một cặp tệp phân biệt được bằng [so].
TepCoChuKy tep(int so) => (
  noiDung: Uint8List.fromList(<int>[so]),
  chuKy: Uint8List.fromList(<int>[so]),
);

/// Cầu giả: ghi lại các lời gọi, lỗi theo cấu hình.
class CauGia implements CauCapNhat {
  /// Kết quả tự kiểm chứng thư.
  bool chinhThuc = true;

  /// Bản kê máy chủ trả; `null` là không có mạng.
  TepCoChuKy? mayChu = tep(1);

  /// Bản đệm trên máy.
  TepCoChuKy? dem;

  /// Lỗi ném ra ở từng bước.
  MaLoiCapNhat? loiTai;

  /// Lỗi của bước cài.
  MaLoiCapNhat? loiCai;

  /// Có giá trị thì bước tải gói treo tới khi hoàn tất.
  Completer<void>? choTai;

  /// Có giá trị thì bước cài treo tới khi hoàn tất.
  Completer<void>? choCai;

  /// Việc chạy ngay lúc `caiGoi` được gọi.
  void Function()? khiCai;

  /// Tên các lời gọi, theo thứ tự.
  final List<String> goi = <String>[];

  /// Nội dung tệp xuất gần nhất.
  String? daXuat;

  @override
  Future<bool> banChinhThuc() async => chinhThuc;

  @override
  Future<String> kienTruc() async => 'arm64';

  @override
  Future<TepCoChuKy> taiBanKe(String phienBan) async {
    goi.add('taiBanKe');
    return mayChu ?? (throw const LoiCapNhat(MaLoiCapNhat.mang));
  }

  @override
  Future<TepCoChuKy?> docDem() async => dem;

  @override
  Future<void> luuDem(TepCoChuKy banKe) async => dem = banKe;

  @override
  Future<TepCoChuKy> taiMoTa(String moTa, String chuKy, String phienBan) async {
    goi.add('taiMoTa');
    return tep(9);
  }

  @override
  Future<void> taiGoi({
    required String diaChi,
    required int kichThuoc,
    required String sha256,
    required String phienBan,
    required void Function(int daNhan) tienTrinh,
  }) async {
    goi.add('taiGoi $sha256');
    tienTrinh(kichThuoc ~/ 2);
    await choTai?.future;
    if (loiTai case final MaLoiCapNhat ma) {
      throw LoiCapNhat(ma);
    }
  }

  @override
  Future<void> huyTai() async {
    goi.add('huyTai');
    choTai?.completeError(const LoiCapNhat(MaLoiCapNhat.huy));
    choTai = null;
  }

  @override
  Future<void> xinQuyenBaoMoLai() async => goi.add('xinQuyenBaoMoLai');

  @override
  Future<void> caiGoi(String sha256) async {
    goi.add('caiGoi $sha256');
    khiCai?.call();
    await choCai?.future;
    if (loiCai case final MaLoiCapNhat ma) {
      throw LoiCapNhat(ma);
    }
  }

  /// Mở được Google Play hay không.
  bool coCuaHang = true;

  @override
  Future<bool> moCuaHang() async {
    goi.add('moCuaHang');
    return coCuaHang;
  }

  @override
  Future<bool> xuatDuLieu({required String tenTep, required String noiDung}) async {
    goi.add('xuatDuLieu $tenTep');
    daXuat = noiDung;
    return true;
  }

  @override
  Future<void> xuongNen() async => goi.add('xuongNen');

  @override
  Future<bool> moLienKet(String diaChi) async {
    goi.add('moLienKet $diaChi');
    return true;
  }
}

/// Lõi giả: quyết định đặt sẵn. Phần mật mã thật có test riêng ở
/// `crates/tsulich-integrity/tests/`.
class LuatGia implements LuatPhienBan {
  /// Tạo lõi giả trả [canLen] và [soBanCham] khi có bản kê.
  LuatGia({this.canLen, this.soBanCham = 0});

  /// Bản phải lên.
  String? canLen;

  /// Số bản chậm.
  int soBanCham;

  /// `true` thì mô tả gói bị từ chối.
  bool tuChoiMoTa = false;

  @override
  QuyetDinh quyetDinh({
    required TepCoChuKy? moi,
    required TepCoChuKy? dem,
    required DateTime bayGio,
    required String phienBan,
  }) => moi == null && dem == null
      ? (canLen: null, soBanCham: 0, luuBanMoi: false)
      : (canLen: canLen, soBanCham: soBanCham, luuBanMoi: moi != null);

  @override
  DiaChiGoi diaChi({
    required String dich,
    required String phienBan,
    required String kienTruc,
  }) => (moTa: 'mo-ta', chuKy: 'chu-ky', goi: 'goi');

  @override
  GoiCapNhat kiemMoTa({
    required TepCoChuKy moTa,
    required String dich,
    required String phienBan,
    required String kienTruc,
  }) => tuChoiMoTa
      ? throw const LoiCapNhat(MaLoiCapNhat.saiGoi)
      : (kichThuoc: 20 * 1024 * 1024, sha256: 'bam');
}

/// Cổng dùng bản giả ở mọi biên.
CongPhienBan congGia({
  CauGia? cau,
  LuatGia? luat,
  SoTay? soTay,
  DateTime Function()? dongHo,
  bool quaCuaHang = false,
}) =>
    CongPhienBan(
      quaCuaHang: quaCuaHang,
      phienBan: banCu,
      soTay: soTay ?? SoTay(KhoGhiChuBoNho()),
      cau: cau ?? CauGia(),
      luat: luat ?? LuatGia(),
      dongHo: dongHo ?? () => DateTime(2026, 12, 23, 10),
    );
