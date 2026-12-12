#!/usr/bin/env bash
#
# build-web-data.sh - sinh dữ liệu lịch cho bước dựng tĩnh của website.
#
# Website dựng sẵn tháng hiện tại thành HTML tĩnh; tệp JSON ở đây là đầu vào của
# bước đó. Là bản dựng nên KHÔNG commit (GITIGNORE_POLICY.md).
#
# Ngày "hiện tại" lấy từ đồng hồ máy dựng. Website vì thế `MUST` được dựng lại
# theo lịch (CI chạy hằng tháng) để tháng dựng sẵn không bị cũ; phần trình duyệt
# tự so với ngày thật và nạp WebAssembly để vẽ lại nếu lệch.
set -euo pipefail

goc="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$goc"

dich="apps/web/build/data"
mkdir -p "$dich"

nam="$(date +%Y)"
thang="$(date +%-m)"
ngay="$(date +%-d)"

chay() {
  cargo run --quiet --release -p tsulich-wasm --example sinh_du_lieu_web -- "$@"
}

echo "Sinh dữ liệu tháng $thang/$nam ..." >&2
chay thang "$nam" "$thang" > "$dich/thang-hien-tai.json"
chay nam "$nam" > "$dich/nam-hien-tai.json"

# Ghi lại mốc dựng để trang in đúng câu "số liệu dựng ngày ...".
printf '{"builtAt":"%s","solarYear":%s,"solarMonth":%s,"solarDay":%s}\n' \
  "$(date +%d/%m/%Y)" "$nam" "$thang" "$ngay" > "$dich/moc-dung.json"

# Lớp token giao diện: nguồn chân lý là .standards/tokens (chỉ-đọc). Chép vào
# cây của website để Vite không phải nạp tệp ngoài gốc dự án; bản chép là bản
# dựng nên cũng không commit.
token_dich="apps/web/build/tokens"
mkdir -p "$token_dich"
# `install` thay cho `cp`: tệp trong .standards/ là chỉ-đọc, nên lần chạy thứ
# hai `cp` sẽ báo "không đủ quyền truy cập" vào bản chép cũ.
install -m 0644 .standards/tokens/tokens.css "$token_dich/tokens.css"
install -m 0644 .standards/tokens/products.css "$token_dich/products.css"
echo "Đã chép lớp token từ .standards/tokens" >&2

# Nhật ký thay đổi: nguồn chân lý là CHANGELOG.md ở gốc repo. Chép vào cây của
# website vì Vite chỉ nạp tệp trong gốc dự án; trang /nhat-ky dựng từ bản chép
# này nên hai nơi không thể lệch nội dung.
install -m 0644 CHANGELOG.md "$dich/changelog.md"
echo "Đã chép CHANGELOG.md" >&2

echo "Xong: $dich" >&2
