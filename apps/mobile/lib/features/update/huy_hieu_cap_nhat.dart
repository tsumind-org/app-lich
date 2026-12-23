/// Huy hiệu "bản cũ" (`APP_INTEGRITY.md` mục 2.6).
library;

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/chuoi_tsulich.dart';

/// Chấm than vàng khi chậm một bản, đỏ khi chậm từ hai bản, không vẽ gì khi mới
/// nhất. Ảnh chép nguyên từ `.standards/templates/update-badge/png/`.
class HuyHieuCapNhat extends StatelessWidget {
  /// Tạo huy hiệu.
  const HuyHieuCapNhat({required this.soBanCham, this.co = 24, super.key});

  /// Số bản phát hành mới hơn bản đang chạy.
  final int soBanCham;

  /// Cạnh của ảnh.
  final double co;

  @override
  Widget build(BuildContext context) {
    if (soBanCham <= 0) {
      return const SizedBox.shrink();
    }
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);
    final bool nhieu = soBanCham >= 2;
    final String nhan = nhieu ? strings.huyHieuDo : strings.huyHieuVang;
    final String muc = nhieu ? 'critical' : 'warning';
    final String tuongPhan = MediaQuery.highContrastOf(context) ? '-hc' : '';

    return Tooltip(
      message: nhan,
      excludeFromSemantics: true,
      child: Image.asset(
        'assets/update-badge/badge-update-$muc$tuongPhan-${co <= 24 ? 64 : 128}.png',
        width: co,
        height: co,
        filterQuality: FilterQuality.medium,
        semanticLabel: nhan,
      ),
    );
  }
}
