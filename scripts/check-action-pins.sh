#!/usr/bin/env bash
#
# check-action-pins.sh - mọi GitHub Action `MUST` ghim bằng SHA 40 ký tự, và SHA
# đó `MUST` tồn tại thật trong repo của chính action.
#
# Vì sao cần: ngày 13/12/2026 `ci.yml` ghim `actions/setup-java` bằng SHA của
# `actions/setup-node` (cùng chú thích `# v7.2.0`, mà setup-java không có v7).
# Lỗi nằm im trong repo suốt nhiều phiên và chỉ lộ ra ở lượt CI đầu tiên:
# `Unable to resolve action ... unable to find version`.
#
# Cách dùng:
#   ./scripts/check-action-pins.sh            # kiểm cú pháp, không gọi mạng
#   ./scripts/check-action-pins.sh --mang     # kiểm luôn SHA có thật (cần `gh`)
#
# Mã thoát: 0 đạt, 1 có action ghim sai, 2 lỗi dùng.
set -euo pipefail

goc="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$goc"

kiem_mang=0
case "${1:-}" in
  --mang) kiem_mang=1 ;;
  "") ;;
  *) echo "Dùng: $0 [--mang]" >&2; exit 2 ;;
esac

loi=0
da_kiem=0

# `uses:` trỏ action cục bộ (`./...`) hoặc docker thì bỏ qua; chỉ action của
# GitHub mới cần ghim SHA.
while IFS= read -r dong; do
  tep="${dong%%:*}"
  phan="${dong#*:}"
  ref="$(printf '%s' "$phan" | sed -E 's/.*uses:[[:space:]]*//; s/[[:space:]]*(#.*)?$//')"

  case "$ref" in
    ./*|docker://*) continue ;;
  esac

  da_kiem=$((da_kiem + 1))

  if ! printf '%s' "$ref" | grep -qE '@[0-9a-f]{40}$'; then
    echo "ĐỎ $tep: '$ref' không ghim bằng SHA 40 ký tự" >&2
    loi=$((loi + 1))
    continue
  fi

  [ "$kiem_mang" -eq 1 ] || continue

  kho="${ref%@*}"
  sha="${ref#*@}"
  # Action nằm trong thư mục con (vd. github/codeql-action/init) thì kho là hai
  # phần đầu của đường dẫn.
  kho="$(printf '%s' "$kho" | cut -d/ -f1,2)"

  # Hai dạng SHA đều hợp lệ và GitHub Actions đều giải được:
  #  - SHA của một commit (dạng thường gặp);
  #  - SHA của một ĐỐI TƯỢNG THẺ chú giải, ví dụ `github/codeql-action@v4` trỏ
  #    tới một annotated tag. Endpoint `commits/` trả 422 cho dạng này, nên chỉ
  #    hỏi `commits/` là báo nhầm (đo 13/12/2026).
  if ! gh api "repos/$kho/commits/$sha" --jq '.sha' >/dev/null 2>&1 \
     && ! gh api "repos/$kho/git/tags/$sha" --jq '.sha' >/dev/null 2>&1; then
    echo "ĐỎ $tep: SHA $sha KHÔNG tồn tại trong $kho (không phải commit, cũng không phải thẻ)" >&2
    echo "   Đây đúng là lỗi đã gặp 13/12/2026: chép nhầm SHA của action khác." >&2
    loi=$((loi + 1))
  fi
done < <(grep -rnE '^\s*(-\s+)?uses:' .github/workflows/ | sed 's/:[0-9]*:/:/')

if [ "$loi" -gt 0 ]; then
  echo "" >&2
  echo "TRƯỢT: $loi action ghim sai trên $da_kiem action." >&2
  echo "Lấy SHA đúng: gh api repos/<chủ>/<action>/tags --jq '.[0:3][] | \"\\(.name)=\\(.commit.sha)\"'" >&2
  exit 1
fi

if [ "$kiem_mang" -eq 1 ]; then
  echo "ĐẠT: $da_kiem action đều ghim bằng SHA 40 ký tự và SHA đó có thật."
else
  echo "ĐẠT: $da_kiem action đều ghim bằng SHA 40 ký tự (chưa kiểm SHA có thật - thêm --mang)."
fi
