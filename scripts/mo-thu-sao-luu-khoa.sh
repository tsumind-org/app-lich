#!/usr/bin/env bash
#
# mo-thu-sao-luu-khoa.sh - CHỦ DỰ ÁN chạy trong cửa sổ terminal thật để chắc chắn bản sao lưu khoá ký mở được.
#
#   ./scripts/mo-thu-sao-luu-khoa.sh [<khoá mở .age>] [<bản sao lưu .age>]
#
# Hỏi cụm mật khẩu một lần, giải mã vào RAM, đối chiếu với khoá công khai trong repo rồi xoá. Không in khoá.
set -euo pipefail
set +x
umask 077
dung() { echo "DỪNG: $*" >&2; exit 1; }
D="$HOME/.local/share/tsumind/khoa-du-phong"
mo=${1:-$D/khoa-mo-sao-luu-2026.age}
goi=${2:-$D/tsulich-khoa-ky-2026.age}
[[ -z "${CLAUDECODE:-}${CLAUDE_CODE_ENTRYPOINT:-}" ]] || dung "chỉ chủ dự án chạy, trong cửa sổ riêng, không qua agent"
[[ -t 0 && -t 1 ]] || dung "chạy trong cửa sổ terminal thật"
[[ -s "$mo" ]] || dung "không có khoá mở $mo"
[[ -s "$goi" ]] || dung "không có bản sao lưu $goi"
t=$(mktemp -d /dev/shm/tsulich-mo-thu.XXXXXX)
trap 'rm -rf "$t"' EXIT
age -d -i "$mo" -o "$t/goi.tar" "$goi" || dung "không mở được (sai cụm mật khẩu hoặc sai khoá)"
mkdir "$t/x"
tar -C "$t/x" -xf "$t/goi.tar"
bash "$(dirname "${BASH_SOURCE[0]}")/kiem-goi-khoa.sh" "$t/x"
echo "Chép CẢ HAI tệp sau ra ngoài máy (USB hoặc đám mây), cụm mật khẩu cất nơi khác:"
printf '  %s\n' "$mo" "$goi"
echo "Nhắn agent: đã mở thử bản sao lưu"
