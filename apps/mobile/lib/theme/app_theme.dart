/// Chủ đề giao diện dựng từ token của hệ TsuMIND.
///
/// Giao diện đi theo hệ điều hành và app **không** có nút đổi giao diện riêng
/// (`PRODUCT_POLICY.md` mục 1). Màu lấy từ `design_tokens.dart`, tệp sinh ra từ
/// `.standards/tokens/design-tokens.json`.
library;

import 'package:material_ui/material_ui.dart';

import 'design_tokens.dart';

/// Dựng hai chủ đề Sáng và Tối từ token.
abstract final class AppTheme {
  /// Chủ đề Sáng.
  static ThemeData get light => _build(
    brightness: Brightness.light,
    bgBase: LightColors.bgBase,
    bgSurface: LightColors.bgSurface,
    bgSubtle: LightColors.bgSubtle,
    border: LightColors.border,
    textPrimary: LightColors.textPrimary,
    textSecondary: LightColors.textSecondary,
    textMuted: LightColors.textMuted,
    primary: LightColors.primary,
    onPrimary: LightColors.onPrimary,
    danger: LightColors.danger,
    onStatus: LightColors.onStatus,
    accent: LightColors.accent,
  );

  /// Chủ đề Tối.
  static ThemeData get dark => _build(
    brightness: Brightness.dark,
    bgBase: DarkColors.bgBase,
    bgSurface: DarkColors.bgSurface,
    bgSubtle: DarkColors.bgSubtle,
    border: DarkColors.border,
    textPrimary: DarkColors.textPrimary,
    textSecondary: DarkColors.textSecondary,
    textMuted: DarkColors.textMuted,
    primary: DarkColors.primary,
    onPrimary: DarkColors.onPrimary,
    danger: DarkColors.danger,
    onStatus: DarkColors.onStatus,
    accent: DarkColors.accent,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color bgBase,
    required Color bgSurface,
    required Color bgSubtle,
    required Color border,
    required Color textPrimary,
    required Color textSecondary,
    required Color textMuted,
    required Color primary,
    required Color onPrimary,
    required Color danger,
    required Color onStatus,
    required Color accent,
  }) {
    final ColorScheme scheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: accent,
      onSecondary: onPrimary,
      error: danger,
      onError: onStatus,
      surface: bgSurface,
      onSurface: textPrimary,
      surfaceContainerLowest: bgBase,
      surfaceContainerLow: bgBase,
      surfaceContainer: bgSubtle,
      surfaceContainerHigh: bgSubtle,
      onSurfaceVariant: textSecondary,
      outline: border,
      outlineVariant: border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: bgBase,
      // Cỡ chữ lấy từ token; `body-web` là thang dùng cho màn hình cảm ứng.
      textTheme: TextTheme(
        displaySmall: TextStyle(
          fontSize: FontSizes.h1,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          height: 1.2,
        ),
        headlineSmall: TextStyle(
          fontSize: FontSizes.h2,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          height: 1.25,
        ),
        titleMedium: TextStyle(
          fontSize: FontSizes.h4,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        bodyLarge: TextStyle(fontSize: FontSizes.bodyWebLg, color: textPrimary),
        bodyMedium: TextStyle(fontSize: FontSizes.bodyWeb, color: textPrimary),
        bodySmall: TextStyle(fontSize: FontSizes.sm, color: textMuted),
        labelSmall: TextStyle(fontSize: FontSizes.xs, color: textMuted),
      ),
      cardTheme: CardThemeData(
        color: bgSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: border),
          borderRadius: BorderRadius.circular(Radii.lg),
        ),
        margin: EdgeInsets.zero,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bgSurface,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: bgSurface,
        indicatorColor: primary.withValues(alpha: 0.14),
        elevation: 0,
      ),
      dividerTheme: DividerThemeData(color: border, space: 1, thickness: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.control),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.control),
          borderSide: BorderSide(color: border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          // 48 dp: ngưỡng vùng chạm tối thiểu của `ACCESSIBILITY.md`.
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Radii.control),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          side: BorderSide(color: border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Radii.control),
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: textSecondary,
        textColor: textPrimary,
      ),
    );
  }
}
