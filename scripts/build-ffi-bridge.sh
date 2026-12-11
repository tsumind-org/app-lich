#!/usr/bin/env bash
#
# build-ffi-bridge.sh - sinh lại cầu nối flutter_rust_bridge giữa lõi Rust và app.
#
# Chạy sau mỗi lần đổi `crates/tsulich-ffi/src/api/`. Ghi đè hai nơi:
#   crates/tsulich-ffi/src/frb_generated.rs
#   apps/mobile/lib/src/rust/
# Cả hai là mã sinh ra, `MUST NOT` sửa tay.
#
# Phiên bản công cụ PHẢI khớp crate `flutter_rust_bridge` trong Cargo.lock và gói
# Dart `flutter_rust_bridge` trong apps/mobile/pubspec.yaml. Lệch phiên bản là
# lỗi lúc chạy, không phải lỗi lúc biên dịch: mã sinh ra và thư viện động không
# hiểu nhau.
set -euo pipefail

goc="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$goc"

doc_phien_ban_crate() {
  python3 - "$goc/Cargo.lock" <<'PY'
import re
import sys

noi_dung = open(sys.argv[1], encoding="utf-8").read()
khoi = re.search(
    r'\[\[package\]\]\nname = "flutter_rust_bridge"\nversion = "([^"]+)"', noi_dung
)
if not khoi:
    sys.exit("Không thấy crate flutter_rust_bridge trong Cargo.lock")
print(khoi.group(1))
PY
}

doc_phien_ban_dart() {
  python3 - "$goc/apps/mobile/pubspec.yaml" <<'PY'
import re
import sys

noi_dung = open(sys.argv[1], encoding="utf-8").read()
khoi = re.search(r'^\s+flutter_rust_bridge:\s*([0-9][^\s]*)\s*$', noi_dung, re.M)
if not khoi:
    sys.exit("Không thấy gói flutter_rust_bridge trong pubspec.yaml")
print(khoi.group(1))
PY
}

cong_cu="${FRB_CODEGEN:-flutter_rust_bridge_codegen}"
if ! command -v "$cong_cu" >/dev/null 2>&1; then
  echo "Thiếu $cong_cu. Cài bằng:" >&2
  echo "  cargo install flutter_rust_bridge_codegen --version $(doc_phien_ban_crate) --locked" >&2
  exit 3
fi

ban_crate="$(doc_phien_ban_crate)"
ban_dart="$(doc_phien_ban_dart)"
ban_cong_cu="$("$cong_cu" --version | awk '{print $2}')"

if [[ "$ban_crate" != "$ban_dart" || "$ban_crate" != "$ban_cong_cu" ]]; then
  echo "Lệch phiên bản flutter_rust_bridge:" >&2
  echo "  crate (Cargo.lock):  $ban_crate" >&2
  echo "  gói Dart (pubspec):  $ban_dart" >&2
  echo "  công cụ dòng lệnh:   $ban_cong_cu" >&2
  echo "Ba con số này PHẢI bằng nhau." >&2
  exit 4
fi

if [[ $# -gt 0 ]]; then
  echo "Cách dùng: build-ffi-bridge.sh" >&2
  exit 2
fi

echo "Sinh cầu nối flutter_rust_bridge $ban_crate ..." >&2
"$cong_cu" generate \
  --rust-input crate::api \
  --rust-root crates/tsulich-ffi \
  --dart-output apps/mobile/lib/src/rust

echo "Xong. Mã sinh ra: crates/tsulich-ffi/src/frb_generated.rs, apps/mobile/lib/src/rust/" >&2
