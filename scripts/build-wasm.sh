#!/usr/bin/env bash
#
# build-wasm.sh - dựng lõi lịch thành WebAssembly cho website.
#
# Hai bước: `cargo build` cho đích wasm32, rồi `wasm-bindgen` sinh lớp keo
# JavaScript. Kết quả đặt ở apps/web/build/ và KHÔNG commit (là bản dựng, theo
# GITIGNORE_POLICY.md). Tên thư mục là `build` có chủ đích: cổng kiểm quy ước
# nhận ra đó là bản dựng nên không báo "mã nguồn bị ignore".
#
# Bản `wasm-bindgen` dòng lệnh PHẢI cùng phiên bản với crate `wasm-bindgen`
# trong Cargo.lock, nếu không lớp keo và tệp .wasm không hiểu nhau. Script tự
# đọc phiên bản trong Cargo.lock rồi tải đúng bản đó, có đối chiếu checksum.
#
# Cách dùng:
#   ./scripts/build-wasm.sh            # dựng bản release
#   ./scripts/build-wasm.sh --kiem      # chỉ kiểm công cụ, không dựng
set -euo pipefail

goc="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$goc"

dich="apps/web/build/wasm"
bo_dem="${XDG_CACHE_HOME:-$HOME/.cache}/tsulich/wasm-bindgen"

# Checksum của bản x86_64-unknown-linux-musl, đối chiếu với tệp .sha256sum mà
# chính bản phát hành công bố (đo 11/12/2026).
declare -A CHECKSUM=(
  ["0.2.130"]="9687f3bb551b9f66f37ed32a40d7913a00f7962db653054e56857bc306c3227f"
)

doc_phien_ban() {
  # Lấy phiên bản crate wasm-bindgen đang ghim trong Cargo.lock.
  python3 - "$goc/Cargo.lock" <<'PY'
import re
import sys

noi_dung = open(sys.argv[1], encoding="utf-8").read()
khoi = re.search(r'\[\[package\]\]\nname = "wasm-bindgen"\nversion = "([^"]+)"', noi_dung)
if not khoi:
    sys.exit("Không thấy crate wasm-bindgen trong Cargo.lock")
print(khoi.group(1))
PY
}

cai_cong_cu() {
  local phien_ban="$1"
  local cong_cu="$bo_dem/$phien_ban/wasm-bindgen"

  if [[ -x "$cong_cu" ]]; then
    echo "$cong_cu"
    return
  fi

  local sum="${CHECKSUM[$phien_ban]:-}"
  if [[ -z "$sum" ]]; then
    echo "Chưa ghim checksum cho wasm-bindgen $phien_ban." >&2
    echo "Thêm vào mảng CHECKSUM của script này sau khi đối chiếu tệp .sha256sum của bản phát hành." >&2
    exit 3
  fi

  local ten="wasm-bindgen-${phien_ban}-x86_64-unknown-linux-musl"
  local tam
  tam="$(mktemp -d)"
  trap 'rm -rf "$tam"' RETURN

  echo "Tải wasm-bindgen $phien_ban ..." >&2
  curl -fsSL -o "$tam/$ten.tar.gz" \
    "https://github.com/rustwasm/wasm-bindgen/releases/download/${phien_ban}/${ten}.tar.gz"
  echo "$sum  $tam/$ten.tar.gz" | sha256sum --check --strict >&2

  mkdir -p "$bo_dem/$phien_ban"
  tar -xzf "$tam/$ten.tar.gz" -C "$bo_dem/$phien_ban" --strip-components=1 "$ten/wasm-bindgen"
  echo "$cong_cu"
}

phien_ban="$(doc_phien_ban)"
cong_cu="$(cai_cong_cu "$phien_ban")"

if [[ "${1:-}" == "--kiem" ]]; then
  "$cong_cu" --version
  exit 0
fi

if [[ $# -gt 0 ]]; then
  echo "Cách dùng: build-wasm.sh [--kiem]" >&2
  exit 2
fi

echo "Dựng lõi cho wasm32-unknown-unknown ..." >&2
cargo build --release --target wasm32-unknown-unknown -p tsulich-wasm

echo "Sinh lớp keo JavaScript ..." >&2
rm -rf "$dich"
mkdir -p "$dich"
"$cong_cu" --target web --out-dir "$dich" \
  target/wasm32-unknown-unknown/release/tsulich_wasm.wasm

kich_thuoc="$(gzip -c "$dich/tsulich_wasm_bg.wasm" | wc -c)"
echo "Xong: $dich (wasm $(( kich_thuoc / 1024 )) KB sau nén gzip)" >&2
