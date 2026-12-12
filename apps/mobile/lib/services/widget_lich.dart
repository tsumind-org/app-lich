/// Đẩy dữ liệu lịch sang widget màn hình chính.
///
/// Widget chạy trong tiến trình của launcher nên không gọi được lõi Rust. App
/// tính sẵn một quãng ngày rồi gửi sang phần Android thuần qua một kênh nhỏ;
/// widget chỉ tra ngày hôm nay (`android/.../WidgetLich.kt`).
///
/// Quãng ngày cố ý **hữu hạn**: hết quãng thì widget hiện lời nhắc mở app chứ
/// không đoán. Sai một ngày là người dùng mất Tết.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/calendar_day.dart';
import 'calendar_service.dart';

/// Số ngày tính sẵn cho widget, kể từ hôm nay.
///
/// Sáu mươi ngày đủ cho người hai tháng không mở app, mà dữ liệu vẫn chỉ vài
/// chục KB trong kho của widget.
const int soNgayTinhSan = 60;

/// Dựng dữ liệu widget từ danh sách ngày của lõi.
///
/// Hàm thuần, không chạm nền tảng, nên test được mà không cần thiết bị. Khoá là
/// `YYYY-MM-DD` theo lịch dương - đúng khoá mà `WidgetLich.kt` tra.
Map<String, Map<String, String>> duLieuWidget(Iterable<CalendarDay> ngayList) {
  final Map<String, Map<String, String>> ketQua = <String, Map<String, String>>{};

  for (final CalendarDay ngay in ngayList) {
    final String khoa =
        '${ngay.solarYear.toString().padLeft(4, '0')}-'
        '${ngay.solarMonth.toString().padLeft(2, '0')}-'
        '${ngay.solarDay.toString().padLeft(2, '0')}';

    final String nhuan = ngay.lunarLeap ? ' nhuận' : '';
    final String tietKhi = ngay.solarTerm.isEmpty ? '' : ' · tiết khí ${ngay.solarTerm}';

    ketQua[khoa] = <String, String>{
      'ngayDuong': '${ngay.solarDay}',
      'thu': '${ngay.weekdayName}, tháng ${ngay.solarMonth} năm ${ngay.solarYear}',
      'amLich': 'Mùng ${ngay.lunarDay} tháng ${ngay.lunarMonth}$nhuan năm ${ngay.yearStemBranch}',
      'canChi': 'Ngày ${ngay.dayStemBranch}$tietKhi',
      'ngayLe': ngay.holidays.isEmpty ? '' : ngay.holidays.first,
    };
  }

  return ketQua;
}

/// Kênh sang phần Android thuần. Tên phải khớp `MainActivity.KENH`.
@visibleForTesting
const MethodChannel kenhWidget = MethodChannel('com.tsumind.tsulich/widget');

/// Tính sẵn [soNgayTinhSan] ngày kể từ [tuNgay] rồi gửi sang widget.
///
/// Mọi lỗi đều **nuốt có chủ đích**: widget là tiện ích phụ, không đáng để một
/// lỗi của nó chặn người dùng xem lịch. Nền tảng không có kênh (test, bản web)
/// cũng rơi vào nhánh này.
Future<void> capNhatWidgetLich(
  CalendarService service, {
  required DateTime tuNgay,
  int soNgay = soNgayTinhSan,
}) async {
  try {
    final List<CalendarDay> ngayList = <CalendarDay>[];
    for (int i = 0; i < soNgay; i++) {
      final DateTime ngay = DateTime(tuNgay.year, tuNgay.month, tuNgay.day + i);
      ngayList.add(await service.dayInfo(ngay));
    }

    await kenhWidget.invokeMethod<void>('capNhatWidget', jsonEncode(duLieuWidget(ngayList)));
  } on MissingPluginException {
    // Không chạy trên Android (test widget, bản chạy trên máy tính): bỏ qua.
  } on PlatformException catch (loi) {
    debugPrint('Không cập nhật được widget: ${loi.message}');
  } on CalendarException catch (loi) {
    debugPrint('Không cập nhật được widget: ${loi.message}');
  }
}
