#!/usr/bin/env bash
# Kiểm thư mục chứa hai khoá ký đã giải mã khớp khoá công khai trong repo. Chỉ in ĐẠT hoặc lý do, không in nội dung.
set -euo pipefail
set +x
g=$1
r=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
dung() { echo "TRƯỢT: $*"; exit 1; }
# APK: chứng thư trùng vân tay ghim, và khoá riêng đúng là của chứng thư đó.
ct=$(openssl pkcs12 -in "$g/kho-apk" -passin "file:$g/mat-khau-kho" -nokeys -clcerts 2>/dev/null) || dung "không mở được kho khoá APK"
vt=$(openssl x509 -outform DER <<<"$ct" | sha256sum | cut -d' ' -f1)
[ "$vt" = "$(tr -d '[:space:]' < "$r/data/android/apk-signing-cert.sha256")" ] || dung "chứng thư APK khác vân tay ghim"
grep -qxF "    friendlyName: $(cat "$g/ten-khoa")" <<<"$ct" || dung "tên khoá khác tên trong kho"
ck=$(openssl pkcs12 -in "$g/kho-apk" -passin "file:$g/mat-khau-kho" -nocerts -nodes 2>/dev/null | openssl pkey -pubout 2>/dev/null) \
  || dung "kho không có khoá riêng APK"
[ -n "$ck" ] && [ "$ck" = "$(openssl x509 -noout -pubkey <<<"$ct")" ] || dung "khoá riêng APK khác chứng thư"
x=$(openssl pkey -in "$g/khoa-cap-nhat" -pubout -outform DER 2>/dev/null | tail -c 32 | base64 -w0 | tr '+/' '-_' | tr -d '=') \
  || dung "không đọc được khoá cập nhật"
[ "$x" = "$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1]))["keys"][0]["x"])' "$r/data/updater/jwks.json")" ] \
  || dung "khoá cập nhật khác khoá công khai trong repo"
echo "ĐẠT: hai khoá khớp khoá công khai trong repo"
