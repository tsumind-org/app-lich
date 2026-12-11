/// Modal xác nhận trước khi mở liên kết ra ngoài ứng dụng.
///
/// `PRODUCT_POLICY.md` mục 3.9 (`MUST`): **mọi** lối ra ngoài app đều phải đi
/// qua một modal xác nhận, nêu rõ địa chỉ sắp mở. Người dùng không bao giờ bị
/// đẩy ra trình duyệt mà không biết trước.
library;

import 'package:material_ui/material_ui.dart';

import '../l10n/generated/chuoi_tsulich.dart';

/// Hiện modal xác nhận ra ngoài app.
///
/// Trả `true` nếu người dùng đồng ý mở. Việc mở thật nằm ở lớp gọi, để widget
/// này không phụ thuộc gói mở liên kết nào.
Future<bool> showLeaveAppDialog(
  BuildContext context, {
  required String address,
}) async {
  final ChuoiTsuLich strings = ChuoiTsuLich.of(context);

  final bool? agreed = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: Text(strings.leaveAppTitle),
      content: Text(strings.leaveAppBody(address)),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(strings.buttonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(strings.buttonOpen),
        ),
      ],
    ),
  );

  return agreed ?? false;
}
