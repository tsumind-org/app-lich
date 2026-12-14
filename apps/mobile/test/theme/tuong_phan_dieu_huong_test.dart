/// Đo tương phản thật của thanh điều hướng, ở cả Sáng và Tối.
///
/// Dựng từ mẫu `.standards/templates/app-ui/flutter/tuong_phan_dieu_huong_test.dart`
/// (`DESIGN_SYSTEM.md` mục 1.1, XD-0061). Cổng tĩnh
/// `check-giao-dien-app.py` chỉ trả lời "có khai `iconTheme` không"; test này
/// trả lời "màu khai ra có đọc được trên nền thật không", nên hai thứ bổ sung
/// cho nhau chứ không thay nhau.
///
/// Màu có độ trong suốt `MUST` được trộn lên nền phía sau trước khi đo: viên
/// chỉ báo là 14% `primary`, đo thẳng nó sẽ ra con số không có thật.
library;

import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsulich/theme/app_theme.dart';

ThemeData taoTheme(Brightness b) =>
    b == Brightness.light ? AppTheme.light : AppTheme.dark;

double _kenh(double c) =>
    c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _doSang(Color c) =>
    0.2126 * _kenh(c.r) + 0.7152 * _kenh(c.g) + 0.0722 * _kenh(c.b);

double tuongPhan(Color a, Color b) {
  final double x = _doSang(a);
  final double y = _doSang(b);
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

Color _tron(Color tren, Color duoi) => Color.alphaBlend(tren, duoi);

void main() {
  for (final Brightness b in <Brightness>[Brightness.light, Brightness.dark]) {
    final String ten = b == Brightness.light ? 'Sáng' : 'Tối';

    test('Thanh điều hướng - $ten: biểu tượng tương phản với nền thật', () {
      final ThemeData t = taoTheme(b);
      final NavigationBarThemeData nb = t.navigationBarTheme;
      final ColorScheme cs = t.colorScheme;

      expect(
        nb.iconTheme,
        isNotNull,
        reason: 'NavigationBarThemeData MUST đặt iconTheme (DESIGN_SYSTEM 1.1)',
      );

      final Color nen = nb.backgroundColor ?? cs.surfaceContainer;
      final Color vien = _tron(nb.indicatorColor ?? cs.secondaryContainer, nen);
      const Set<WidgetState> chon = <WidgetState>{WidgetState.selected};

      final Color? iconChon = nb.iconTheme!.resolve(chon)?.color;
      final Color? iconThuong = nb.iconTheme!
          .resolve(const <WidgetState>{})
          ?.color;
      expect(
        iconChon,
        isNotNull,
        reason: 'iconTheme MUST có màu cho trạng thái đang chọn',
      );
      expect(
        iconThuong,
        isNotNull,
        reason: 'iconTheme MUST có màu cho trạng thái thường',
      );

      expect(
        tuongPhan(_tron(iconChon!, vien), vien),
        greaterThanOrEqualTo(3.0),
        reason: 'biểu tượng đang chọn / viên chỉ báo',
      );
      expect(
        tuongPhan(_tron(iconThuong!, nen), nen),
        greaterThanOrEqualTo(3.0),
        reason: 'biểu tượng chưa chọn / nền thanh',
      );

      final Color? chu = nb.labelTextStyle?.resolve(chon)?.color;
      expect(
        chu,
        isNotNull,
        reason: 'nhãn tab MUST khai màu, không để Material tự chọn',
      );
      expect(
        tuongPhan(_tron(chu!, nen), nen),
        greaterThanOrEqualTo(4.5),
        reason: 'nhãn tab đang chọn / nền thanh',
      );

      final Color? chuThuong = nb.labelTextStyle!
          .resolve(const <WidgetState>{})
          ?.color;
      expect(
        tuongPhan(_tron(chuThuong!, nen), nen),
        greaterThanOrEqualTo(4.5),
        reason: 'nhãn tab chưa chọn / nền thanh',
      );
    });
  }
}
