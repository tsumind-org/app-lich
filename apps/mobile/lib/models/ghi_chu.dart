/// Ghi chú người dùng tự tạo - dữ liệu **D2**.
///
/// `docs/ARCHITECTURE.md` mục 6: đây là thứ duy nhất trong app mang chữ người
/// dùng gõ, nên nó `MUST` được mã hoá khi lưu (xem
/// `lib/services/kho_ghi_chu.dart` và `android/.../KhoAnToan.kt`). Lớp này chỉ
/// mô tả hình dạng dữ liệu và **không** tự lưu đi đâu cả.
///
/// Tệp này `MUST NOT` chứa một dòng tính lịch nào: ngày âm trong một ghi chú
/// đều do lõi Rust tính rồi chép vào đây.
library;

import 'package:material_ui/material_ui.dart' show immutable;

/// Ghi chú lặp lại thế nào.
///
/// Thứ tự enum là thứ tự hiện trong giao diện, và **cũng** là thứ tự ghi vào
/// tệp, nên `MUST NOT` chèn giá trị vào giữa: tệp cũ sẽ đọc ra sai kiểu lặp.
/// Thêm thì thêm ở cuối.
enum KieuLap {
  /// Chỉ đúng một ngày, nhắc một lần rồi thôi.
  khongLap('khong_lap'),

  /// Hằng năm theo ngày **âm lịch** - giỗ, lễ gia đình.
  hangNamAm('hang_nam_am'),

  /// Hằng năm theo ngày **dương lịch** - sinh nhật, kỷ niệm.
  hangNamDuong('hang_nam_duong');

  const KieuLap(this.ma);

  /// Mã ghi vào tệp. Chuỗi chứ không phải số thứ tự, để đọc tệp bằng mắt được.
  final String ma;

  /// Đọc từ mã đã lưu; mã lạ thì coi như không lặp.
  ///
  /// Không ném lỗi có chủ đích: một ghi chú đọc ra hơi sai vẫn hơn là cả sổ
  /// tay không mở được vì một trường hỏng.
  static KieuLap tuMa(String? ma) => KieuLap.values.firstWhere(
    (KieuLap k) => k.ma == ma,
    orElse: () => KieuLap.khongLap,
  );
}

/// Một ghi chú trong sổ tay.
@immutable
class GhiChu {
  /// Tạo một ghi chú.
  const GhiChu({
    required this.id,
    required this.tieuDe,
    required this.noiDung,
    required this.namDuong,
    required this.thangDuong,
    required this.ngayDuong,
    required this.thangAm,
    required this.ngayAm,
    required this.amNhuan,
    required this.kieuLap,
    required this.nhac,
    required this.baoTruoc,
    required this.gio,
    required this.phut,
    required this.taoLuc,
    required this.suaLuc,
  });

  /// Đọc một ghi chú từ JSON đã lưu.
  ///
  /// Mọi trường đều có giá trị thay thế: tệp của bản cũ thiếu trường mới vẫn
  /// đọc được, và một ghi chú hỏng nửa chừng không kéo cả sổ tay xuống.
  factory GhiChu.tuJson(Map<String, dynamic> json) {
    return GhiChu(
      id: json['id'] as String? ?? '',
      tieuDe: json['tieuDe'] as String? ?? '',
      noiDung: json['noiDung'] as String? ?? '',
      namDuong: json['namDuong'] as int? ?? 1970,
      thangDuong: json['thangDuong'] as int? ?? 1,
      ngayDuong: json['ngayDuong'] as int? ?? 1,
      thangAm: json['thangAm'] as int? ?? 1,
      ngayAm: json['ngayAm'] as int? ?? 1,
      amNhuan: json['amNhuan'] as bool? ?? false,
      kieuLap: KieuLap.tuMa(json['kieuLap'] as String?),
      nhac: json['nhac'] as bool? ?? false,
      baoTruoc: json['baoTruoc'] as int? ?? 0,
      gio: json['gio'] as int? ?? 7,
      phut: json['phut'] as int? ?? 0,
      taoLuc: DateTime.fromMillisecondsSinceEpoch(json['taoLuc'] as int? ?? 0),
      suaLuc: DateTime.fromMillisecondsSinceEpoch(json['suaLuc'] as int? ?? 0),
    );
  }

  /// Mã riêng của ghi chú, không đổi trong suốt đời nó.
  final String id;

  /// Dòng tiêu đề. Bắt buộc có, tối đa [toiDaTieuDe] ký tự.
  final String tieuDe;

  /// Phần chữ dài. Có thể rỗng.
  final String noiDung;

  /// Năm dương lịch của ngày neo.
  final int namDuong;

  /// Tháng dương lịch của ngày neo.
  final int thangDuong;

  /// Ngày dương lịch của ngày neo.
  final int ngayDuong;

  /// Tháng âm lịch của ngày neo, lõi tính ra.
  final int thangAm;

  /// Ngày âm lịch của ngày neo, lõi tính ra.
  final int ngayAm;

  /// Ngày neo rơi vào tháng nhuận hay không, lõi tính ra.
  final bool amNhuan;

  /// Lặp lại thế nào.
  final KieuLap kieuLap;

  /// Có đặt lời nhắc cho ghi chú này không.
  final bool nhac;

  /// Báo trước mấy ngày; 0 là đúng hôm đó.
  final int baoTruoc;

  /// Giờ hiện lời nhắc.
  final int gio;

  /// Phút hiện lời nhắc.
  final int phut;

  /// Lúc tạo.
  final DateTime taoLuc;

  /// Lần sửa gần nhất.
  final DateTime suaLuc;

  /// Giới hạn độ dài tiêu đề.
  ///
  /// Tiêu đề đi thẳng vào dòng tiêu đề của thông báo hệ điều hành, chỗ chỉ hiện
  /// được một dòng. Cắt ở đây để người dùng biết trước, thay vì để hệ cắt im
  /// lặng lúc thông báo nổ.
  static const int toiDaTieuDe = 100;

  /// Giới hạn độ dài phần chữ dài.
  static const int toiDaNoiDung = 2000;

  /// Ngày neo dưới dạng [DateTime] (giờ địa phương, 00:00).
  DateTime get ngayNeo => DateTime(namDuong, thangDuong, ngayDuong);

  /// Dạng JSON để ghi vào kho mã hoá.
  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'tieuDe': tieuDe,
    'noiDung': noiDung,
    'namDuong': namDuong,
    'thangDuong': thangDuong,
    'ngayDuong': ngayDuong,
    'thangAm': thangAm,
    'ngayAm': ngayAm,
    'amNhuan': amNhuan,
    'kieuLap': kieuLap.ma,
    'nhac': nhac,
    'baoTruoc': baoTruoc,
    'gio': gio,
    'phut': phut,
    'taoLuc': taoLuc.millisecondsSinceEpoch,
    'suaLuc': suaLuc.millisecondsSinceEpoch,
  };

  /// Bản sao có sửa vài trường.
  GhiChu sua({
    String? tieuDe,
    String? noiDung,
    int? namDuong,
    int? thangDuong,
    int? ngayDuong,
    int? thangAm,
    int? ngayAm,
    bool? amNhuan,
    KieuLap? kieuLap,
    bool? nhac,
    int? baoTruoc,
    int? gio,
    int? phut,
    DateTime? suaLuc,
  }) {
    return GhiChu(
      id: id,
      tieuDe: tieuDe ?? this.tieuDe,
      noiDung: noiDung ?? this.noiDung,
      namDuong: namDuong ?? this.namDuong,
      thangDuong: thangDuong ?? this.thangDuong,
      ngayDuong: ngayDuong ?? this.ngayDuong,
      thangAm: thangAm ?? this.thangAm,
      ngayAm: ngayAm ?? this.ngayAm,
      amNhuan: amNhuan ?? this.amNhuan,
      kieuLap: kieuLap ?? this.kieuLap,
      nhac: nhac ?? this.nhac,
      baoTruoc: baoTruoc ?? this.baoTruoc,
      gio: gio ?? this.gio,
      phut: phut ?? this.phut,
      taoLuc: taoLuc,
      suaLuc: suaLuc ?? this.suaLuc,
    );
  }

  @override
  bool operator ==(Object other) => other is GhiChu && other.id == id && other.suaLuc == suaLuc;

  @override
  int get hashCode => Object.hash(id, suaLuc);
}
