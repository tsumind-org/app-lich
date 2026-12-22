// TỆP SINH TỰ ĐỘNG - KHÔNG SỬA TAY.
//
// Nguồn: .standards/tokens/design-tokens.json (tsumind-design-tokens v4.1.0)
// Màu bản sắc đè lên: .standards/tokens/products/tsulich.json
// Sinh lại: python3 scripts/build-flutter-tokens.py
// Cổng chặn trôi: apps/mobile/test/theme/design_tokens_test.dart

/// Token giao diện của hệ TsuMIND, dạng hằng Dart.
library;

import 'package:material_ui/material_ui.dart';

/// Phiên bản bộ token mà tệp này sinh ra từ.
const String tokenVersion = '4.1.0';

/// Màu của giao diện Sáng.
abstract final class LightColors {
  /// Token `bg-base` của giao diện Sáng.
  static const Color bgBase = Color(0xFFEEF1F5);
  /// Token `bg-surface` của giao diện Sáng.
  static const Color bgSurface = Color(0xFFF8FAFC);
  /// Token `bg-subtle` của giao diện Sáng.
  static const Color bgSubtle = Color(0xFFE9EDF2);
  /// Token `bg-hover` của giao diện Sáng.
  static const Color bgHover = Color(0xFFE6EAF0);
  /// Token `border` của giao diện Sáng.
  static const Color border = Color(0xFFD5DBE3);
  /// Token `border-strong` của giao diện Sáng.
  static const Color borderStrong = Color(0xFFC3CBD6);
  /// Token `text-primary` của giao diện Sáng.
  static const Color textPrimary = Color(0xFF0A0A0A);
  /// Token `text-secondary` của giao diện Sáng.
  static const Color textSecondary = Color(0xFF334155);
  /// Token `text-muted` của giao diện Sáng.
  static const Color textMuted = Color(0xFF475569);
  /// Token `text-link` của giao diện Sáng.
  static const Color textLink = Color(0xFFAA194F);
  /// Token `primary` của giao diện Sáng.
  static const Color primary = Color(0xFFBF3160);
  /// Token `primary-hover` của giao diện Sáng.
  static const Color primaryHover = Color(0xFFAA194F);
  /// Token `on-primary` của giao diện Sáng.
  static const Color onPrimary = Color(0xFFFFFFFF);
  /// Token `focus-ring` của giao diện Sáng.
  static const Color focusRing = Color(0xFFBF3160);
  /// Token `accent` của giao diện Sáng.
  static const Color accent = Color(0xFF990143);
  /// Token `highlight` của giao diện Sáng.
  static const Color highlight = Color(0xFF990143);
  /// Token `success` của giao diện Sáng.
  static const Color success = Color(0xFF15803D);
  /// Token `warning` của giao diện Sáng.
  static const Color warning = Color(0xFFB45309);
  /// Token `danger` của giao diện Sáng.
  static const Color danger = Color(0xFFDC2626);
  /// Token `info` của giao diện Sáng.
  static const Color info = Color(0xFF0369A1);
  /// Token `on-status` của giao diện Sáng.
  static const Color onStatus = Color(0xFFFFFFFF);
}

/// Màu của giao diện Tối.
abstract final class DarkColors {
  /// Token `bg-base` của giao diện Tối.
  static const Color bgBase = Color(0xFF0A0A0A);
  /// Token `bg-surface` của giao diện Tối.
  static const Color bgSurface = Color(0xFF0F1114);
  /// Token `bg-subtle` của giao diện Tối.
  static const Color bgSubtle = Color(0xFF15181D);
  /// Token `bg-hover` của giao diện Tối.
  static const Color bgHover = Color(0xFF1C2027);
  /// Token `border` của giao diện Tối.
  static const Color border = Color(0xFF22272F);
  /// Token `border-strong` của giao diện Tối.
  static const Color borderStrong = Color(0xFF2C323C);
  /// Token `text-primary` của giao diện Tối.
  static const Color textPrimary = Color(0xFFEDEDED);
  /// Token `text-secondary` của giao diện Tối.
  static const Color textSecondary = Color(0xFFB4B4B4);
  /// Token `text-muted` của giao diện Tối.
  static const Color textMuted = Color(0xFF8F8F8F);
  /// Token `text-link` của giao diện Tối.
  static const Color textLink = Color(0xFFFF9AB0);
  /// Token `primary` của giao diện Tối.
  static const Color primary = Color(0xFFFF7C9D);
  /// Token `primary-hover` của giao diện Tối.
  static const Color primaryHover = Color(0xFFFE9FB4);
  /// Token `on-primary` của giao diện Tối.
  static const Color onPrimary = Color(0xFF0A0A0A);
  /// Token `focus-ring` của giao diện Tối.
  static const Color focusRing = Color(0xFFFF7C9D);
  /// Token `accent` của giao diện Tối.
  static const Color accent = Color(0xFFFFB9C7);
  /// Token `highlight` của giao diện Tối.
  static const Color highlight = Color(0xFFFFB9C7);
  /// Token `success` của giao diện Tối.
  static const Color success = Color(0xFF4ADE80);
  /// Token `warning` của giao diện Tối.
  static const Color warning = Color(0xFFFBBF24);
  /// Token `danger` của giao diện Tối.
  static const Color danger = Color(0xFFF87171);
  /// Token `info` của giao diện Tối.
  static const Color info = Color(0xFF38BDF8);
  /// Token `on-status` của giao diện Tối.
  static const Color onStatus = Color(0xFF0A0A0A);
}

/// Bán kính bo góc.
abstract final class Radii {
  /// Token `radius.none`.
  static const double none = 0.0;
  /// Token `radius.sm`.
  static const double sm = 4.0;
  /// Token `radius.md`.
  static const double md = 6.0;
  /// Token `radius.lg`.
  static const double lg = 8.0;
  /// Token `radius.control`.
  static const double control = 6.0;
}

/// Thang khoảng cách.
abstract final class Spacing {
  /// Token `spacing.1`.
  static const double x1 = 4.0;
  /// Token `spacing.2`.
  static const double x2 = 8.0;
  /// Token `spacing.3`.
  static const double x3 = 12.0;
  /// Token `spacing.4`.
  static const double x4 = 16.0;
  /// Token `spacing.5`.
  static const double x5 = 20.0;
  /// Token `spacing.6`.
  static const double x6 = 24.0;
  /// Token `spacing.8`.
  static const double x8 = 32.0;
  /// Token `spacing.10`.
  static const double x10 = 40.0;
  /// Token `spacing.12`.
  static const double x12 = 48.0;
}

/// Cỡ chữ.
abstract final class FontSizes {
  /// Token `typography.font-size.xs`.
  static const double xs = 12.0;
  /// Token `typography.font-size.sm`.
  static const double sm = 13.0;
  /// Token `typography.font-size.body-desktop`.
  static const double bodyDesktop = 14.0;
  /// Token `typography.font-size.body-desktop-lg`.
  static const double bodyDesktopLg = 15.0;
  /// Token `typography.font-size.body-web`.
  static const double bodyWeb = 15.0;
  /// Token `typography.font-size.body-web-lg`.
  static const double bodyWebLg = 16.0;
  /// Token `typography.font-size.h4`.
  static const double h4 = 18.0;
  /// Token `typography.font-size.h3`.
  static const double h3 = 20.0;
  /// Token `typography.font-size.h2`.
  static const double h2 = 24.0;
  /// Token `typography.font-size.h1`.
  static const double h1 = 30.0;
}
