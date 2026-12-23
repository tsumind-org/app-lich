/// Cổng chặn hằng phiên bản trong mã trôi khỏi `pubspec.yaml`.
///
/// `lib/main.dart` giữ phiên bản ở một hằng thay vì dùng gói
/// `package_info_plus`: một gói chỉ để lấy một chuỗi là thêm một phụ thuộc vào
/// chuỗi cung ứng mà không đổi được gì (`PRODUCT_POLICY.md` mục 5.1 điểm 6).
/// Cái giá là hằng đó có thể lệch khi nâng phiên bản; test này là cổng chặn.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsulich/main.dart' as app;

/// Đọc `version` trong `pubspec.yaml`, bỏ phần `+buildNumber`.
String docPhienBanPubspec() {
  final File tep = File('pubspec.yaml');
  if (!tep.existsSync()) {
    throw StateError('Không thấy ${tep.path} - chạy test từ apps/mobile/');
  }

  for (final String dong in tep.readAsLinesSync()) {
    if (dong.startsWith('version:')) {
      final String giaTri = dong.substring('version:'.length).trim();
      return giaTri.split('+').first;
    }
  }

  throw StateError('pubspec.yaml không có dòng `version:`');
}

void main() {
  test('hằng appVersion khớp version trong pubspec.yaml', () {
    expect(
      app.appVersion,
      docPhienBanPubspec(),
      reason: 'Nâng `version` trong pubspec.yaml thì sửa cả `appVersion` ở lib/main.dart',
    );
  });

  test('phiên bản theo khuôn ba số, bản thử có hậu tố', () {
    expect(
      app.appVersion,
      matches(RegExp(r'^\d+\.\d+\.\d+(-(beta|rc)\.\d+)?$')),
      reason: 'VERSIONING.md: phiên bản là ba số, kèm -beta.N hoặc -rc.N khi là bản thử',
    );
  });
}
