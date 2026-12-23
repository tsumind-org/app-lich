/// Giấy phép của phần mềm bên thứ ba mà Flutter không tự gom.
///
/// Flutter gom giấy phép gói Dart vào `NOTICES`. Ba tệp ở đây bù phần còn lại:
/// chính TsuLich, thư viện Rust và thư viện Android. Tệp do
/// `scripts/sinh-giay-phep-app.py` sinh, `MUST NOT` sửa tay.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Các tệp giấy phép đi kèm app.
const List<String> tepGiayPhep = <String>[
  'assets/giay-phep/tsulich.txt',
  'assets/giay-phep/rust.txt',
  'assets/giay-phep/android.txt',
];

final String _ngan = '\n${'-' * 80}\n';

/// Đăng ký với Flutter; tệp chỉ được đọc khi người dùng mở màn giấy phép.
void dangKyGiayPhep() => LicenseRegistry.addLicense(docGiayPhep);

/// Đọc mọi mục trong [tepGiayPhep].
Stream<LicenseEntry> docGiayPhep() async* {
  for (final String tep in tepGiayPhep) {
    final String chu = await rootBundle.loadString(tep, cache: false);
    for (final String muc in chu.split(_ngan)) {
      final int hetTen = muc.indexOf('\n\n');
      yield LicenseEntryWithLineBreaks(
        muc.substring(0, hetTen).split(', '),
        muc.substring(hetTen + 2),
      );
    }
  }
}
