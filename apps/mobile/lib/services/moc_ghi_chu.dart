/// Dựng mốc nhắc từ ghi chú người dùng tự đặt.
///
/// Đây là **nguồn mốc thứ hai** của bộ máy nhắc việc dựng ở P6; nguồn thứ nhất
/// là mùng 1, rằm và ngày lễ (`nhac_viec.dart`). Hai nguồn gộp lại, sắp theo
/// thời gian, rồi đẩy sang hệ điều hành bằng đúng một đường.
///
/// Tệp này `MUST NOT` tự tính lịch: mọi phép đổi âm sang dương đều hỏi lõi
/// Rust qua [CalendarService]. Phần ở đây chỉ là chọn năm nào, và xử lý những
/// ca mà ngày neo **không tồn tại** trong năm đang xét.
library;

import '../models/calendar_day.dart';
import '../models/ghi_chu.dart';
import 'calendar_service.dart';
import 'nhac_viec.dart';

/// Dựng mốc nhắc cho một danh sách ghi chú.
///
/// - [ghiChu]: toàn bộ sổ tay; ghi chú không bật nhắc bị bỏ qua.
/// - [service]: lõi lịch, dùng cho phép đổi âm sang dương.
/// - [bayGio]: mốc thời gian hiện tại.
/// - [soNgay]: nhìn tới bao nhiêu ngày.
///
/// Trả danh sách đã sắp tăng dần theo thời gian.
Future<List<MocNhac>> dungMocGhiChu(
  Iterable<GhiChu> ghiChu, {
  required CalendarService service,
  required DateTime bayGio,
  int soNgay = soNgayNhinToi,
}) async {
  final List<MocNhac> ketQua = <MocNhac>[];
  final DateTime den = DateTime(bayGio.year, bayGio.month, bayGio.day + soNgay);

  for (final GhiChu g in ghiChu) {
    if (!g.nhac) {
      continue;
    }

    for (final DateTime ngay in await _nhungNgayRoiVao(
      g,
      service: service,
      tu: bayGio,
      den: den,
    )) {
      // Lùi `baoTruoc` ngày rồi đặt vào giờ đã chọn, đúng cách nguồn mốc thứ
      // nhất làm. `DateTime` tự lo việc lùi qua đầu tháng.
      final DateTime khi = DateTime(
        ngay.year,
        ngay.month,
        ngay.day - g.baoTruoc,
        g.gio,
        g.phut,
      );
      if (!khi.isAfter(bayGio)) {
        continue;
      }
      ketQua.add(
        MocNhac(
          khi: khi,
          tieuDe: g.tieuDe,
          noiDung: _noiDung(g, ngay),
          riengTu: true,
        ),
      );
    }
  }

  ketQua.sort((MocNhac a, MocNhac b) => a.khi.compareTo(b.khi));
  return ketQua;
}

/// Những ngày mà ghi chú [g] rơi vào trong quãng `[tu, den]`.
Future<List<DateTime>> _nhungNgayRoiVao(
  GhiChu g, {
  required CalendarService service,
  required DateTime tu,
  required DateTime den,
}) async {
  final List<DateTime> ra = <DateTime>[];

  switch (g.kieuLap) {
    case KieuLap.khongLap:
      ra.add(g.ngayNeo);

    case KieuLap.hangNamDuong:
      // Quãng nhìn tới dài nhất là vài tháng, nên tối đa hai năm dương lịch
      // chạm vào nó.
      for (int nam = tu.year; nam <= den.year; nam++) {
        ra.add(_ngayDuongCuaNam(nam, g.thangDuong, g.ngayDuong));
      }

    case KieuLap.hangNamAm:
      final int namAmHienTai = (await service.dayInfo(tu)).lunarYear;
      // Hai năm âm: ngày neo của năm nay có thể đã qua, còn ngày của năm sau
      // có thể đã lọt vào quãng nhìn tới (Tết rơi vào tháng 1 hoặc 2 dương).
      for (int namAm = namAmHienTai; namAm <= namAmHienTai + 1; namAm++) {
        final DateTime? ngay = await _doiAmSangDuong(
          service,
          namAm: namAm,
          thangAm: g.thangAm,
          ngayAm: g.ngayAm,
        );
        if (ngay != null) {
          ra.add(ngay);
        }
      }
  }

  return <DateTime>[
    for (final DateTime ngay in ra)
      if (!ngay.isBefore(_chiNgay(tu)) && !ngay.isAfter(den)) ngay,
  ];
}

/// Ngày dương lịch của một năm, lùi về ngày cuối tháng khi ngày đó không có.
///
/// Ca thật: sinh nhật 29/02. `DateTime(2027, 2, 29)` **không** báo lỗi mà tự
/// trôi sang 01/03 - tức lời nhắc nổ sai ngày mà không ai biết. Nên phải tự
/// kẹp lại.
DateTime _ngayDuongCuaNam(int nam, int thang, int ngay) {
  final int soNgayCuaThang = DateTime(nam, thang + 1, 0).day;
  return DateTime(nam, thang, ngay > soNgayCuaThang ? soNgayCuaThang : ngay);
}

/// Đổi một ngày âm sang dương, lùi một ngày khi tháng âm năm đó thiếu ngày.
///
/// Hai ca phải xử lý, cả hai đều gặp thật với giỗ:
///
/// 1. **Giỗ ngày 30 âm.** Tháng âm có 29 hoặc 30 ngày tuỳ năm; năm mà tháng đó
///    chỉ có 29 ngày thì lõi ném lỗi "ngày không tồn tại". Tập quán là làm giỗ
///    vào ngày cuối tháng, nên lùi về 29.
/// 2. **Năm có tháng nhuận trùng tháng giỗ.** Mốc neo luôn lưu
///    `lunarLeap = false`, và ở đây cũng luôn hỏi tháng **thường** - đúng tập
///    quán: giỗ làm ở tháng thường, không nhảy sang tháng nhuận.
///
/// Trả `null` khi lõi vẫn không trả lời được, ví dụ năm âm ngoài dải 1900-2100.
Future<DateTime?> _doiAmSangDuong(
  CalendarService service, {
  required int namAm,
  required int thangAm,
  required int ngayAm,
}) async {
  // Thử đúng ngày đã neo trước; chỉ ngày 30 mới có ngày lùi, vì mọi ngày từ 1
  // tới 29 thì tháng âm nào cũng có. Viết thành vòng đếm lùi `ngay >= 29` là
  // sai: với ngày neo 12 thì điều kiện sai ngay từ lượt đầu và hàm trả `null`
  // cho MỌI giỗ không rơi vào ngày 29 hay 30.
  for (final int ngay in <int>[ngayAm, if (ngayAm > 29) 29]) {
    try {
      final SolarDate duong = await service.lunarToSolar(
        lunarYear: namAm,
        lunarMonth: thangAm,
        lunarDay: ngay,
        lunarLeap: false,
      );
      return DateTime(duong.year, duong.month, duong.day);
    } on CalendarException {
      // Ngày 30 không có trong tháng đó: thử lại ngày 29. Mọi ngày từ 1 tới 29
      // thì tháng âm nào cũng có, nên vòng lặp này chạy tối đa hai lượt.
      continue;
    }
  }
  return null;
}

DateTime _chiNgay(DateTime t) => DateTime(t.year, t.month, t.day);

/// Dòng nội dung của thông báo: ngày rơi vào, và còn mấy ngày nữa.
String _noiDung(GhiChu g, DateTime ngay) {
  final String khi = switch (g.baoTruoc) {
    0 => 'Hôm nay',
    1 => 'Ngày mai',
    _ => 'Còn ${g.baoTruoc} ngày nữa',
  };
  final String duong = '${ngay.day}/${ngay.month}/${ngay.year}';
  final String lap = switch (g.kieuLap) {
    KieuLap.khongLap => '',
    KieuLap.hangNamAm => ', tức ${g.ngayAm}/${g.thangAm} âm lịch',
    KieuLap.hangNamDuong => '',
  };
  return '$khi: $duong$lap.';
}
