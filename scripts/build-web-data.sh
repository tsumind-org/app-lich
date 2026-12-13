#!/usr/bin/env bash
#
# build-web-data.sh - sinh dữ liệu lịch cho bước dựng tĩnh của website.
#
# Website dựng sẵn tháng hiện tại thành HTML tĩnh; tệp JSON ở đây là đầu vào của
# bước đó. Là bản dựng nên KHÔNG commit (GITIGNORE_POLICY.md).
#
# Ngày "hiện tại" lấy theo MÚI GIỜ VIỆT NAM, không theo đồng hồ máy dựng.
#
# `date` trần ở đây từng là một quyết định múi giờ NGẦM, và nó ngầm chọn sai:
# runner GitHub chạy UTC, nên lượt dựng lúc 18:35 UTC ngày 13/12/2026 - đã là
# 01:35 ngày 14/12 giờ Việt Nam - vẫn sinh ra ngày 13/12. Tức bảy giờ đầu của
# mỗi ngày Việt Nam, trang dựng sẵn mang ngày hôm trước. Trên máy lập trình viên
# ở Việt Nam thì không bao giờ thấy, vì ở đó `date` vốn đã là UTC+7.
#
# `AGENTS.md` mục B.5 cấm viết cứng múi giờ TRONG LÕI; đây là phía ngoài lõi,
# đúng chỗ phải nêu tên múi giờ. `MUST NOT` bỏ `TZ` đi.
#
# Website vẫn `MUST` được dựng lại theo lịch để tháng dựng sẵn không bị cũ. Lưu ý
# nhịp dựng lại hiện là HẰNG THÁNG, trong khi thẻ ngày cũ đi theo NGÀY - xem
# `logs/STATE.md` mục 👤 điểm 7, chủ dự án đang chọn hướng.
set -euo pipefail

goc="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$goc"

# Múi giờ của lịch Việt Nam. Trùng giá trị mà lõi dùng từ 01/01/1968 (UTC+7);
# trước mốc đó lõi dùng UTC+8, nhưng ở đây chỉ cần "hôm nay" nên luôn là UTC+7.
TZ_VN="Asia/Ho_Chi_Minh"

dich="apps/web/build/data"
mkdir -p "$dich"

# Một lần gọi `date`, tách ra ba biến: hai lần gọi riêng có thể rơi vào hai phía
# của nửa đêm và cho ra một ngày không tồn tại trong tháng đang dựng.
read -r nam thang ngay <<< "$(TZ="$TZ_VN" date '+%Y %-m %-d')"

chay() {
  cargo run --quiet --release -p tsulich-wasm --example sinh_du_lieu_web -- "$@"
}

echo "Sinh dữ liệu tháng $thang/$nam ..." >&2
chay thang "$nam" "$thang" > "$dich/thang-hien-tai.json"
chay nam "$nam" > "$dich/nam-hien-tai.json"

# Ghi lại mốc dựng để trang in đúng câu "số liệu dựng ngày ...".
printf '{"builtAt":"%s","solarYear":%s,"solarMonth":%s,"solarDay":%s}\n' \
  "$(printf '%02d/%02d/%s' "$ngay" "$thang" "$nam")" "$nam" "$thang" "$ngay" > "$dich/moc-dung.json"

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
