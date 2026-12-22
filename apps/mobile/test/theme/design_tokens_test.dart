/// Cổng chặn `lib/theme/design_tokens.dart` trôi khỏi bộ token của hệ.
///
/// Tệp đó là mã sinh ra nhưng **được commit** (Flutter cần mã Dart có sẵn để
/// phân tích), nên nó có thể trôi. Test này đọc lại chính lớp nền
/// `.standards/tokens/design-tokens.json` và lớp bản sắc
/// `.standards/tokens/products/tsulich.json` rồi so từng giá trị. Màu widget
/// (`res/values*/colors.xml`) khai tay nên cũng kiểm ở đây.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsulich/theme/app_theme.dart';
import 'package:tsulich/theme/design_tokens.dart';

/// Đọc một tệp token của hệ. Đường dẫn tính từ `apps/mobile/`.
///
/// `expect` chỉ dùng được trong thân một `test`, nên chỗ này ném lỗi thường để
/// thông báo vẫn rõ ràng khi chưa đồng bộ bộ quy ước.
Map<String, dynamic> docToken(String ten) {
  final File tep = File('../../.standards/tokens/$ten');
  if (!tep.existsSync()) {
    throw StateError(
      'Không thấy ${tep.path} - chạy ./scripts/sync-standards.sh',
    );
  }
  return jsonDecode(tep.readAsStringSync()) as Map<String, dynamic>;
}

/// Đổi `#0868C4` thành [Color].
Color mauTuHex(String hex) =>
    Color(int.parse('FF${hex.substring(1)}', radix: 16));

void main() {
  final Map<String, dynamic> token = docToken('design-tokens.json');
  final Map<String, dynamic> banSac =
      docToken('products/tsulich.json')['colors'] as Map<String, dynamic>;
  final Map<String, dynamic> mau = token['color'] as Map<String, dynamic>;
  // Lớp bản sắc đè lên lớp nền, như `products.css` đứng sau `tokens.css`.
  final Map<String, dynamic> sang = <String, dynamic>{
    ...mau['light'] as Map<String, dynamic>,
    ...banSac['light'] as Map<String, dynamic>,
  };
  final Map<String, dynamic> toi = <String, dynamic>{
    ...mau['dark'] as Map<String, dynamic>,
    ...banSac['dark'] as Map<String, dynamic>,
  };

  test('phiên bản token khớp tệp nguồn', () {
    final Map<String, dynamic> meta = token['meta'] as Map<String, dynamic>;
    expect(
      tokenVersion,
      meta['version'],
      reason: 'Chạy `python3 scripts/build-flutter-tokens.py`',
    );
  });

  test('màu giao diện Sáng khớp tệp nguồn', () {
    expect(LightColors.bgBase, mauTuHex(sang['bg-base'] as String));
    expect(LightColors.bgSurface, mauTuHex(sang['bg-surface'] as String));
    expect(LightColors.textPrimary, mauTuHex(sang['text-primary'] as String));
    expect(LightColors.primary, mauTuHex(sang['primary'] as String));
    expect(LightColors.onPrimary, mauTuHex(sang['on-primary'] as String));
    expect(LightColors.danger, mauTuHex(sang['danger'] as String));
    expect(LightColors.border, mauTuHex(sang['border'] as String));
  });

  test('màu giao diện Tối khớp tệp nguồn', () {
    expect(DarkColors.bgBase, mauTuHex(toi['bg-base'] as String));
    expect(DarkColors.bgSurface, mauTuHex(toi['bg-surface'] as String));
    expect(DarkColors.textPrimary, mauTuHex(toi['text-primary'] as String));
    expect(DarkColors.primary, mauTuHex(toi['primary'] as String));
    expect(DarkColors.onPrimary, mauTuHex(toi['on-primary'] as String));
    expect(DarkColors.danger, mauTuHex(toi['danger'] as String));
    expect(DarkColors.border, mauTuHex(toi['border'] as String));
  });

  test('màu nhấn của widget khớp lớp bản sắc', () {
    const Map<String, String> tep = <String, String>{
      'light': 'values',
      'dark': 'values-night',
    };
    for (final MapEntry<String, String> e in tep.entries) {
      final String xml = File(
        'android/app/src/main/res/${e.value}/colors.xml',
      ).readAsStringSync();
      final String mauNhan =
          (banSac[e.key] as Map<String, dynamic>)['primary'] as String;
      expect(
        xml,
        contains('<color name="widget_nhan">$mauNhan</color>'),
        reason: '${e.value}/colors.xml MUST theo products/tsulich.json',
      );
    }
  });

  test('bán kính và khoảng cách khớp tệp nguồn', () {
    final Map<String, dynamic> banKinh = token['radius'] as Map<String, dynamic>;
    expect(Radii.sm, double.parse((banKinh['sm'] as String).replaceAll('px', '')));
    expect(Radii.md, double.parse((banKinh['md'] as String).replaceAll('px', '')));
    expect(Radii.lg, double.parse((banKinh['lg'] as String).replaceAll('px', '')));

    final Map<String, dynamic> khoang = token['spacing'] as Map<String, dynamic>;
    expect(Spacing.x4, double.parse((khoang['4'] as String).replaceAll('px', '')));
  });

  test('hai chủ đề dùng đúng màu của token, không màu nào tự đặt', () {
    expect(AppTheme.light.colorScheme.primary, LightColors.primary);
    expect(AppTheme.light.scaffoldBackgroundColor, LightColors.bgBase);
    expect(AppTheme.light.colorScheme.error, LightColors.danger);
    expect(AppTheme.light.brightness, Brightness.light);

    expect(AppTheme.dark.colorScheme.primary, DarkColors.primary);
    expect(AppTheme.dark.scaffoldBackgroundColor, DarkColors.bgBase);
    expect(AppTheme.dark.colorScheme.error, DarkColors.danger);
    expect(AppTheme.dark.brightness, Brightness.dark);
  });

  test('nút có vùng chạm từ 48 dp trở lên', () {
    // Ngưỡng vùng chạm tối thiểu của `ACCESSIBILITY.md`.
    final ButtonStyle? filled = AppTheme.light.filledButtonTheme.style;
    final Size? co = filled?.minimumSize?.resolve(<WidgetState>{});
    expect(co?.height, greaterThanOrEqualTo(48));

    final ButtonStyle? outlined = AppTheme.light.outlinedButtonTheme.style;
    final Size? coOutlined = outlined?.minimumSize?.resolve(<WidgetState>{});
    expect(coOutlined?.height, greaterThanOrEqualTo(48));
  });
}
