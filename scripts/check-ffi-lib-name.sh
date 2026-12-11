#!/usr/bin/env bash
#
# check-ffi-lib-name.sh - bốn nơi khai tên thư viện lõi phải khớp nhau.
#
# Vì sao cần cổng này: cargokit lấy `package.name` của crate FFI **nguyên văn**
# để dựng tên tệp `.so` mà nó đi tìm sau khi biên dịch
# (`build_tool/lib/src/artifacts_provider.dart` -> `getArtifactNames()`), còn
# Cargo thì đổi `-` thành `_` khi đặt tên tệp. Tên gói có gạch ngang ⇒ cargokit
# tìm `libtsulich-ffi.so`, Cargo sinh `libtsulich_ffi.so`, danh sách artifact bị
# lọc rỗng, và việc chép sang `jniLibs/` **im lặng không chép gì**.
# `flutter build apk` vẫn thoát 0. Đó chính là lỗi đo được ngày 11/12/2026.
#
# `check-apk-has-core.sh` cũng bắt được lỗi đó, nhưng chỉ sau một lượt dựng APK
# (khoảng 25 phút). Cổng này chạy trong một giây và nói rõ chỗ lệch.
#
# Mã thoát: 0 đạt, 1 có chỗ lệch, 2 lỗi dùng hoặc thiếu tệp.
set -euo pipefail

goc="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$goc"

if [[ $# -gt 0 ]]; then
  echo "Cách dùng: check-ffi-lib-name.sh" >&2
  exit 2
fi

manifest="crates/tsulich-ffi/Cargo.toml"
gradle="apps/mobile/rust_builder/android/build.gradle"
cong_apk="scripts/check-apk-has-core.sh"
dart_sinh="apps/mobile/lib/src/rust/frb_generated.dart"

for tep in "$manifest" "$gradle" "$cong_apk" "$dart_sinh"; do
  if [[ ! -f "$tep" ]]; then
    echo "Thiếu tệp $tep." >&2
    exit 2
  fi
done

# Đọc giá trị đầu tiên nằm trong dấu nháy trên dòng khớp khoá $2 của tệp $1.
doc_gia_tri() {
  python3 - "$1" "$2" <<'PY'
import re
import sys

tep, khoa = sys.argv[1], sys.argv[2]
mau = re.compile(r'^\s*' + re.escape(khoa) + r'\s*[:=]\s*["\x27]([^"\x27]*)["\x27]')
for dong in open(tep, encoding="utf-8"):
    khop = mau.match(dong)
    if khop:
        print(khop.group(1))
        break
PY
}

ten_goi="$(doc_gia_tri "$manifest" name)"
libname="$(doc_gia_tri "$gradle" libname)"
ten_so="$(doc_gia_tri "$cong_apk" TEN_THU_VIEN)"
stem="$(doc_gia_tri "$dart_sinh" stem)"

if [[ -z "$ten_goi" ]]; then
  echo "Không đọc được 'name' trong $manifest." >&2
  exit 2
fi

echo "Tên gói Rust  ($manifest): $ten_goi"
echo "libname       ($gradle): $libname"
echo "TEN_THU_VIEN  ($cong_apk): $ten_so"
echo "stem          ($dart_sinh): $stem"
echo

loi=0
bao() {
  echo "TRƯỢT: $1" >&2
  loi=1
}

# Đây là ràng buộc gốc. Dòng này trượt thì APK thiếu lõi mà không ai báo.
if [[ "$ten_goi" == *-* ]]; then
  bao "tên gói '$ten_goi' có gạch ngang. cargokit dùng tên này nguyên văn làm tên
       tệp .so nhưng Cargo đổi '-' thành '_', nên việc chép sang jniLibs/ sẽ không
       chép gì và APK thiếu lõi. Đổi thành '${ten_goi//-/_}'."
fi

[[ "$libname" == "$ten_goi" ]] ||
  bao "libname '$libname' khác tên gói '$ten_goi'."
[[ "$ten_so" == "lib${ten_goi}.so" ]] ||
  bao "TEN_THU_VIEN '$ten_so' khác 'lib${ten_goi}.so'."
[[ "$stem" == "$ten_goi" ]] ||
  bao "stem '$stem' khác tên gói '$ten_goi'. Phía Dart nạp thư viện theo stem nên
       lệch là lỗi lúc chạy. Sinh lại bằng ./scripts/build-ffi-bridge.sh."

if [[ $loi -ne 0 ]]; then
  exit 1
fi

echo "ĐẠT: bốn nơi đều khai lib${ten_goi}.so."
