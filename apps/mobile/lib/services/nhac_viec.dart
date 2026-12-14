/// Nhắc việc tại chỗ: báo trước ngày rằm, mùng 1 và ngày lễ Việt Nam.
///
/// Từ P11 có **hai** nguồn mốc. Nguồn thứ nhất ở chính tệp này: mùng 1, rằm và
/// ngày lễ, đều do lõi lịch tính ra nên là D1. Nguồn thứ hai ở
/// `moc_ghi_chu.dart`: lời nhắc người dùng tự đặt, mang chữ họ gõ nên là
/// **D2** - vì vậy từ P11 cả danh sách mốc `MUST` được lưu mã hoá
/// (`KhoAnToan.TEP_MOC_NHAC`), và thông báo của mốc D2 đặt cờ `riengTu`.
///
/// Lõi Rust tính mốc; phía Kotlin chỉ đặt báo thức và hiện thông báo. Không có
/// một dòng tính lịch nào ngoài lõi.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/calendar_day.dart';
import '../models/ghi_chu.dart';
import 'calendar_service.dart';
import 'moc_ghi_chu.dart';

/// Số ngày nhìn tới trước khi đặt lời nhắc.
///
/// Trùng quãng của widget: app mở lần nào cũng tính lại, nên chỉ cần đủ dài cho
/// người vài tháng không mở app.
const int soNgayNhinToi = 120;

/// Một mốc nhắc đã chốt thời điểm.
@immutable
class MocNhac {
  /// Tạo một mốc nhắc.
  const MocNhac({
    required this.khi,
    required this.tieuDe,
    required this.noiDung,
    this.riengTu = false,
  });

  /// Thời điểm hiện thông báo.
  final DateTime khi;

  /// Dòng tiêu đề của thông báo.
  final String tieuDe;

  /// Dòng nội dung của thông báo.
  final String noiDung;

  /// Mốc mang chữ người dùng gõ, nên thông báo không được phơi trên màn khoá.
  ///
  /// Đúng với mốc sinh từ ghi chú (dữ liệu **D2**); sai với mùng 1, rằm và
  /// ngày lễ - những thứ lõi lịch tính ra và ai cũng tra được.
  final bool riengTu;

  /// Dạng mà phía Kotlin đọc (`NhacViec.kt`).
  Map<String, Object> toJson() => <String, Object>{
    'khi': khi.millisecondsSinceEpoch,
    'tieuDe': tieuDe,
    'noiDung': noiDung,
    'riengTu': riengTu,
  };

  @override
  bool operator ==(Object other) =>
      other is MocNhac &&
      other.khi == khi &&
      other.tieuDe == tieuDe &&
      other.noiDung == noiDung &&
      other.riengTu == riengTu;

  @override
  int get hashCode => Object.hash(khi, tieuDe, noiDung, riengTu);
}

/// Những loại mốc mà app nhắc được.
enum LoaiNhac {
  /// Ngày mùng 1 âm lịch.
  mungMot,

  /// Ngày rằm (15 âm lịch).
  ram,

  /// Ngày lễ Việt Nam, kể cả ngày nghỉ lễ.
  ngayLe,
}

/// Dựng danh sách mốc nhắc từ các ngày mà lõi trả về.
///
/// Hàm thuần: không chạm nền tảng, không đọc đồng hồ. Nhờ vậy test được đầy đủ
/// mà không cần thiết bị.
///
/// - [ngayList]: các ngày liên tiếp, đã sắp tăng dần.
/// - [loai]: những loại mốc đang bật.
/// - [baoTruoc]: báo trước bao nhiêu ngày (0 là đúng hôm đó).
/// - [gio], [phut]: giờ hiện thông báo, theo giờ địa phương.
/// - [tuSau]: bỏ mọi mốc không muộn hơn thời điểm này.
List<MocNhac> dungMocNhac(
  Iterable<CalendarDay> ngayList, {
  required Set<LoaiNhac> loai,
  required int baoTruoc,
  required int gio,
  required int phut,
  required DateTime tuSau,
}) {
  final List<MocNhac> ketQua = <MocNhac>[];
  if (loai.isEmpty) {
    return ketQua;
  }

  for (final CalendarDay ngay in ngayList) {
    final String? tieuDe = _tieuDe(ngay, loai);
    if (tieuDe == null) {
      continue;
    }

    // Lùi `baoTruoc` ngày rồi đặt vào giờ đã chọn. `DateTime` tự xử lý việc
    // lùi qua đầu tháng, và dùng giờ địa phương nên đổi múi giờ là lệch đúng
    // phần người dùng mong đợi.
    final DateTime khi = DateTime(
      ngay.solarYear,
      ngay.solarMonth,
      ngay.solarDay - baoTruoc,
      gio,
      phut,
    );

    if (!khi.isAfter(tuSau)) {
      continue;
    }

    ketQua.add(MocNhac(khi: khi, tieuDe: tieuDe, noiDung: _noiDung(ngay, baoTruoc)));
  }

  ketQua.sort((MocNhac a, MocNhac b) => a.khi.compareTo(b.khi));
  return ketQua;
}

/// Tiêu đề thông báo, hoặc `null` khi ngày này không có gì để nhắc.
///
/// Ngày lễ xếp trước: mùng 1 Tết vừa là mùng 1 vừa là ngày lễ, và tên ngày lễ
/// mới là thứ người ta cần đọc.
String? _tieuDe(CalendarDay ngay, Set<LoaiNhac> loai) {
  if (loai.contains(LoaiNhac.ngayLe) && ngay.holidays.isNotEmpty) {
    return ngay.holidays.first;
  }
  if (loai.contains(LoaiNhac.mungMot) && ngay.lunarDay == 1) {
    return 'Mùng 1 tháng ${ngay.lunarMonth}${ngay.lunarLeap ? ' nhuận' : ''}';
  }
  if (loai.contains(LoaiNhac.ram) && ngay.lunarDay == 15) {
    return 'Rằm tháng ${ngay.lunarMonth}${ngay.lunarLeap ? ' nhuận' : ''}';
  }
  return null;
}

/// Dòng nội dung: ngày dương, ngày âm, và nhắc còn mấy ngày nữa.
String _noiDung(CalendarDay ngay, int baoTruoc) {
  final String duong = '${ngay.solarDay}/${ngay.solarMonth}/${ngay.solarYear}';
  final String am = 'mùng ${ngay.lunarDay} tháng ${ngay.lunarMonth}'
      '${ngay.lunarLeap ? ' nhuận' : ''}';

  final String khi = switch (baoTruoc) {
    0 => 'Hôm nay',
    1 => 'Ngày mai',
    _ => 'Còn $baoTruoc ngày nữa',
  };

  return '$khi: $duong, tức $am năm ${ngay.yearStemBranch}.';
}

/// Kênh sang phần Android thuần. Tên phải khớp `MainActivity.KENH`.
@visibleForTesting
const MethodChannel kenhNhacViec = MethodChannel('com.tsumind.tsulich/widget');

/// Tính lại mốc nhắc rồi đẩy sang hệ điều hành.
///
/// [loai] rỗng và [ghiChu] không có mốc nào thì hàm huỷ báo thức đang chờ.
///
/// Mọi lỗi đều **nuốt có chủ đích**: nhắc việc là tiện ích phụ, không đáng để
/// một lỗi của nó chặn người dùng xem lịch. Nền tảng không có kênh (test, bản
/// chạy trên máy tính) cũng rơi vào nhánh này.
Future<void> capNhatNhacViec(
  CalendarService service, {
  required Set<LoaiNhac> loai,
  required int baoTruoc,
  required int gio,
  required int phut,
  required DateTime bayGio,
  Iterable<GhiChu> ghiChu = const <GhiChu>[],
  int soNgay = soNgayNhinToi,
}) async {
  try {
    final List<MocNhac> moc = <MocNhac>[];

    if (loai.isNotEmpty) {
      final List<CalendarDay> ngayList = <CalendarDay>[];
      // Nhìn thêm `baoTruoc` ngày về phía trước: mốc báo trước của một ngày nằm
      // ở quá khứ so với chính ngày đó, nên cắt đúng `soNgay` sẽ hụt mốc cuối.
      for (int i = 0; i < soNgay + baoTruoc; i++) {
        final DateTime ngay = DateTime(bayGio.year, bayGio.month, bayGio.day + i);
        ngayList.add(await service.dayInfo(ngay));
      }

      moc.addAll(
        dungMocNhac(
          ngayList,
          loai: loai,
          baoTruoc: baoTruoc,
          gio: gio,
          phut: phut,
          tuSau: bayGio,
        ),
      );
    }

    // Nguồn mốc thứ hai: ghi chú người dùng tự đặt (P11). Nó độc lập với
    // `loai`, nên `MUST NOT` thoát sớm khi `loai` rỗng - người tắt hết nhắc
    // mùng 1, rằm, ngày lễ vẫn có quyền đặt lời nhắc giỗ riêng.
    moc.addAll(
      await dungMocGhiChu(
        ghiChu,
        service: service,
        bayGio: bayGio,
        soNgay: soNgay,
      ),
    );

    if (moc.isEmpty) {
      await kenhNhacViec.invokeMethod<void>('huyNhacViec');
      return;
    }

    moc.sort((MocNhac a, MocNhac b) => a.khi.compareTo(b.khi));

    await kenhNhacViec.invokeMethod<void>(
      'datNhacViec',
      jsonEncode(moc.map((MocNhac m) => m.toJson()).toList()),
    );
  } on MissingPluginException {
    // Không chạy trên Android: bỏ qua.
  } on PlatformException catch (loi) {
    debugPrint('Không đặt được nhắc việc: ${loi.message}');
  } on CalendarException catch (loi) {
    debugPrint('Không đặt được nhắc việc: ${loi.message}');
  }
}

/// Xin quyền hiện thông báo (Android 13 trở lên).
///
/// Trả `true` khi app được phép hiện thông báo. Trên bản Android cũ hơn, hệ
/// không có quyền này nên luôn trả `true`.
Future<bool> xinQuyenThongBao() async {
  try {
    return await kenhNhacViec.invokeMethod<bool>('xinQuyenThongBao') ?? false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}
