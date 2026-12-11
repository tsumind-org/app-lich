#!/usr/bin/env bash
#
# check-android-permissions.sh - rà quyền Android trên manifest ĐÃ GỘP.
#
# `LANGUAGE_SELECTION.md` mục 5.4 điểm 4 (`MUST`): plugin Flutter có thể tự chèn
# quyền vào manifest cuối (vd. `workmanager` chèn `FOREGROUND_SERVICE*`). Quyền
# thừa phá nguyên tắc quyền tối thiểu và gây câu hỏi khai báo trên Play Console.
#
# Đọc `AndroidManifest.xml` của apps/mobile là KHÔNG đủ: tệp đó chỉ là một trong
# các nguồn mà Gradle gộp lại. Script này đọc manifest đã gộp mà bước build sinh
# ra, hoặc đọc thẳng APK bằng `aapt2` khi có.
#
# Cách dùng:
#   ./scripts/check-android-permissions.sh                    # tìm manifest đã gộp mới nhất
#   ./scripts/check-android-permissions.sh <tệp manifest>     # chỉ định tệp
#   ./scripts/check-android-permissions.sh --apk <tệp apk>    # đọc từ APK
#
# Mã thoát: 0 đạt, 1 có quyền ngoài danh sách cho phép, 2 lỗi dùng, 3 không tìm
# thấy manifest đã gộp (chưa build).
set -euo pipefail

goc="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$goc"

# Danh sách quyền được phép. TsuLich xem lịch hoàn toàn cục bộ nên danh sách này
# RỖNG; thêm một dòng vào đây `MUST` kèm lý do trong docs/ARCHITECTURE.md và một
# dòng trong hồ sơ Data safety của Play Console.
QUYEN_CHO_PHEP=()

in_cach_dung() {
  sed -n '3,20p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//' >&2
}

doc_quyen_tu_manifest() {
  python3 - "$1" <<'PY'
import re
import sys

noi_dung = open(sys.argv[1], encoding="utf-8", errors="replace").read()

# Bỏ quyền đã khai `tools:node="remove"`: chúng bị gỡ khỏi manifest cuối.
for the in re.findall(r"<uses-permission[^>]*>", noi_dung):
    if 'tools:node="remove"' in the:
        continue
    ten = re.search(r'android:name="([^"]+)"', the)
    if ten:
        print(ten.group(1))
PY
}

tim_manifest_da_gop() {
  # Gradle đặt manifest đã gộp ở đây; lấy bản mới nhất.
  find apps/mobile/build -path '*merged_manifest*' -name 'AndroidManifest.xml' \
    -printf '%T@ %p\n' 2>/dev/null | sort -rn | head -1 | cut -d' ' -f2-
}

nguon=""

case "${1:-}" in
  "")
    nguon="$(tim_manifest_da_gop)"
    if [[ -z "$nguon" ]]; then
      echo "Không thấy manifest đã gộp trong apps/mobile/build." >&2
      echo "Dựng trước: cd apps/mobile && flutter build apk --debug" >&2
      exit 3
    fi
    ;;
  --apk)
    apk="${2:-}"
    if [[ -z "$apk" || ! -f "$apk" ]]; then
      echo "Thiếu đường dẫn APK hoặc tệp không tồn tại." >&2
      exit 2
    fi
    if ! command -v aapt2 >/dev/null 2>&1; then
      echo "Thiếu aapt2 (Android SDK build-tools)." >&2
      exit 2
    fi
    nguon="$apk"
    ;;
  -h | --help)
    in_cach_dung
    exit 0
    ;;
  --*)
    echo "Không biết cờ $1." >&2
    in_cach_dung
    exit 2
    ;;
  *)
    if [[ ! -f "$1" ]]; then
      echo "Không thấy tệp $1." >&2
      exit 2
    fi
    nguon="$1"
    ;;
esac

if [[ "$nguon" == *.apk ]]; then
  mapfile -t quyen_thay < <(aapt2 dump permissions "$nguon" | sed -n "s/^uses-permission: name='\\([^']*\\)'.*/\\1/p")
else
  mapfile -t quyen_thay < <(doc_quyen_tu_manifest "$nguon")
fi

echo "Nguồn: $nguon"
echo "Số quyền khai: ${#quyen_thay[@]}"

thua=()
for quyen in "${quyen_thay[@]+"${quyen_thay[@]}"}"; do
  duoc_phep=0
  for cho_phep in "${QUYEN_CHO_PHEP[@]+"${QUYEN_CHO_PHEP[@]}"}"; do
    if [[ "$quyen" == "$cho_phep" ]]; then
      duoc_phep=1
      break
    fi
  done
  if [[ $duoc_phep -eq 0 ]]; then
    thua+=("$quyen")
  fi
done

if [[ ${#thua[@]} -gt 0 ]]; then
  echo
  echo "TRƯỢT: ${#thua[@]} quyền không có trong danh sách cho phép:" >&2
  for quyen in "${thua[@]}"; do
    echo "  - $quyen" >&2
  done
  echo >&2
  echo "Quyền do plugin tự chèn ⇒ gỡ bằng:" >&2
  echo '  <uses-permission android:name="..." tools:node="remove" />' >&2
  echo "Quyền thật sự cần ⇒ thêm vào QUYEN_CHO_PHEP của script này, kèm lý do" >&2
  echo "trong docs/ARCHITECTURE.md và hồ sơ Data safety (LANGUAGE_SELECTION 5.4)." >&2
  exit 1
fi

echo "ĐẠT: không có quyền nào ngoài danh sách cho phép."
