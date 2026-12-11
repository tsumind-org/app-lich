/// Khung hiển thị ba trạng thái: đang chạy, lỗi, và nội dung.
///
/// Gom vào một chỗ để mọi màn hình báo lỗi giống nhau, và để lỗi của lõi lịch
/// luôn hiện kèm nút thử lại chứ không nuốt im lặng (`TESTING_QUALITY.md` mục 7:
/// không nuốt lỗi).
library;

import 'package:material_ui/material_ui.dart';

import '../l10n/generated/chuoi_tsulich.dart';
import '../theme/design_tokens.dart';

/// Bọc nội dung bằng trạng thái chờ và trạng thái lỗi.
class AsyncPanel extends StatelessWidget {
  /// Tạo khung ba trạng thái.
  const AsyncPanel({
    required this.loading,
    required this.error,
    required this.onRetry,
    required this.child,
    super.key,
  });

  /// Đang chạy phép tính hay không.
  final bool loading;

  /// Thông báo lỗi, `null` nếu không lỗi.
  final String? error;

  /// Gọi khi người dùng bấm thử lại.
  final VoidCallback onRetry;

  /// Nội dung khi không lỗi và không chờ.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);
    final ThemeData theme = Theme.of(context);
    final String? message = error;

    if (message != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.x6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.error_outline,
                size: 40,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: Spacing.x3),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: Spacing.x4),
              OutlinedButton(onPressed: onRetry, child: Text(strings.buttonRetry)),
            ],
          ),
        ),
      );
    }

    if (loading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const CircularProgressIndicator(),
            const SizedBox(height: Spacing.x3),
            Text(strings.calculating, style: theme.textTheme.bodySmall),
          ],
        ),
      );
    }

    return child;
  }
}
