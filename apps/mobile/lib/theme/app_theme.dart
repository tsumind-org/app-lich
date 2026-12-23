/// Chủ đề giao diện dựng từ token của hệ TsuMIND.
///
/// Giao diện đi theo hệ điều hành và app **không** có nút đổi giao diện riêng
/// (`PRODUCT_POLICY.md` mục 1). Màu lấy từ `design_tokens.dart`, tệp sinh ra từ
/// lớp nền `.standards/tokens/design-tokens.json` và lớp bản sắc
/// `.standards/tokens/products/tsulich.json`.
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
      // `indicatorColor` là một viên rất nhạt (14% `primary`), nên màu biểu
      // tượng `MUST` khai tay: để mặc định thì Material 3 lấy
      // `onSecondaryContainer`, màu không tính theo viên này và tụt tương phản
      // (`DESIGN_SYSTEM.md` mục 1.1, cổng `check-giao-dien-app.py` luật A1).
      // Số đo của `test/theme/tuong_phan_dieu_huong_test.dart` trên đúng bộ
      // token hiện tại: biểu tượng đang chọn trên viên 4,26 (Sáng) và 6,32
      // (Tối); biểu tượng thường trên nền thanh 9,90 và 9,12; nhãn đang chọn
      // 5,25 và 7,76. Ngưỡng là 3,0 cho biểu tượng và 4,5 cho nhãn.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: bgSurface,
        indicatorColor: primary.withValues(alpha: 0.14),
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith(
          (Set<WidgetState> trangThai) => IconThemeData(
            color: trangThai.contains(WidgetState.selected)
                ? primary
                : textSecondary,
          ),
        ),
        // Nhãn đi cùng biểu tượng: để mặc định thì tab đang chọn mang
        // `onSurface` còn tab thường mang `onSurfaceVariant`, hai màu gần nhau
        // nên mắt phải dựa hẳn vào viên nhạt để biết đang ở tab nào.
        labelTextStyle: WidgetStateProperty.resolveWith(
          (Set<WidgetState> trangThai) => TextStyle(
            fontSize: FontSizes.xs,
            fontWeight: trangThai.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: trangThai.contains(WidgetState.selected)
                ? primary
                : textSecondary,
          ),
        ),
      ),
      // Bản mặc định của Android tự nghe cử chỉ Quay lại và đóng màn trên cùng,
      // kể cả khi modal khoá phiên bản đang che nó: chữ đang gõ mất theo.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        },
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
