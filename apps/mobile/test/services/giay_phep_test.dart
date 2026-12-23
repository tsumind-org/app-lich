/// Màn giấy phép phải có TsuLich, thư viện Rust và thư viện Android.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsulich/services/giay_phep.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('đọc đủ ba nguồn, mục nào cũng có tên và văn bản', () async {
    final List<LicenseEntry> muc = await docGiayPhep().toList();
    final Set<String> ten = muc
        .expand((LicenseEntry m) => m.packages)
        .toSet();

    expect(
      ten,
      containsAll(<String>[
        'TsuLich',
        'ed25519-dalek',
        'flutter_rust_bridge',
        'AndroidX',
        'Kotlin',
      ]),
    );
    for (final LicenseEntry m in muc) {
      expect(m.packages.every((String t) => t.trim().isNotEmpty), isTrue);
      expect(m.paragraphs.length, greaterThan(1), reason: '${m.packages}');
    }
  });
}
