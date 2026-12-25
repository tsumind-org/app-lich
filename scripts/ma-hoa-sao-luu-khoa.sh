#!/usr/bin/env bash
# Chỉ workflow sao-luu-khoa.yml gọi. Tham số: đường dẫn lệnh age, tệp ra. Bí mật vào qua biến môi trường, không in,
# không qua tham số lệnh; bản rõ chỉ nằm trong thư mục tạm của job và bị xoá khi thoát.
set -euo pipefail
set +x
umask 077
cd "$(dirname "${BASH_SOURCE[0]}")/.."
age=$1 ra=$2
dung() { echo "::error::$*"; exit 1; }
for b in STORE KHO_MK KHO_ALIAS UPDATER; do [ -n "${!b:-}" ] || dung "Thiếu $b ở Environment release"; done
[[ "$KHO_MK$KHO_ALIAS" != *[$'\r\n']* ]] || dung "Mật khẩu hoặc tên khoá có ký tự xuống dòng"
# Khoá công khai của chủ dự án: chỉ khoá mở tương ứng mới đọc được bản sao lưu.
nn=$(tr -d '[:space:]' < data/android/nguoi-nhan-sao-luu.txt)
[[ "$nn" =~ ^age1[0-9a-z]{50,}$ ]] || dung "Người nhận age sai khuôn"
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
mkdir "$t/goi"
printf '%s' "$STORE" | base64 -d > "$t/goi/kho-apk" || dung "Kho khoá không phải base64"
printf '%s' "$KHO_MK" > "$t/goi/mat-khau-kho"
printf '%s' "$KHO_ALIAS" > "$t/goi/ten-khoa"
printf '%s\n' "$UPDATER" > "$t/goi/khoa-cap-nhat"
# Không sao lưu nhầm khoá khác: khoá riêng phải mở được và khớp phần công khai đã nhúng vào app.
bash scripts/kiem-goi-khoa.sh "$t/goi" || dung "Hai khoá không khớp khoá công khai trong repo"
tar -C "$t/goi" -cf - kho-apk mat-khau-kho ten-khoa khoa-cap-nhat | "$age" -r "$nn" -o "$ra"
[ "$(head -n 1 "$ra")" = "age-encryption.org/v1" ] || dung "Tệp ra không phải định dạng age"
sha256sum "$ra" | cut -d' ' -f1
