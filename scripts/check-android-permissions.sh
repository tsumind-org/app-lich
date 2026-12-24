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
#   ./scripts/check-android-permissions.sh --kenh <tructiep|play>  # manifest mới nhất của một biến thể
#   ./scripts/check-android-permissions.sh <tệp manifest>     # chỉ định tệp
#   ./scripts/check-android-permissions.sh --apk <tệp apk>    # đọc từ APK
#
# Mã thoát: 0 đạt, 1 có quyền ngoài danh sách cho phép, 2 lỗi dùng, 3 không tìm
# thấy manifest đã gộp (chưa build).
set -euo pipefail

goc="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$goc"

# Quyền được phép trong bản PHÁT HÀNH. TsuLich xem lịch hoàn toàn cục bộ, nên
# danh sách này rất ngắn; thêm một dòng vào đây `MUST` kèm lý do trong
# docs/ARCHITECTURE.md và một dòng trong hồ sơ Data safety của Play Console.
#
# `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` là quyền **tự khai của chính app**
# (tiền tố là applicationId), do `androidx.core` thêm vào khi app đăng ký
# BroadcastReceiver động. Nó không xin gì của hệ và không hiện trên Play Console;
# gỡ nó làm app sập trên Android 13 trở lên.
QUYEN_CHO_PHEP=(
  "com.tsumind.tsulich.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION"
  # Hai quyền của phần nhắc việc tại chỗ (P6). Lý do đầy đủ: AndroidManifest.xml
  # và docs/ARCHITECTURE.md mục 11.7. Cả hai đều KHÔNG đọc dữ liệu nào của người
  # dùng, nên hồ sơ Data safety vẫn khai "không thu thập dữ liệu".
  "android.permission.POST_NOTIFICATIONS"
  "android.permission.RECEIVE_BOOT_COMPLETED"
  # Hai quyền của cổng phiên bản và cập nhật một chạm (P9), lý do ở
  # docs/ARCHITECTURE.md mục 12.4. REQUEST_INSTALL_PACKAGES chỉ dành cho kênh
  # tải trực tiếp: bản nộp Google Play (P10) `MUST` gỡ nó.
  "android.permission.INTERNET"
  "android.permission.REQUEST_INSTALL_PACKAGES"
)

# Thêm vào danh sách cấm khi nguồn là biến thể `play`: Google Play cấm app tự
# cập nhật ngoài cơ chế của Play (docs/ARCHITECTURE.md mục 13).
QUYEN_CAM_PLAY=("android.permission.REQUEST_INSTALL_PACKAGES")

# Quyền TUYỆT ĐỐI KHÔNG được xuất hiện, kể cả khi một gói bên thứ ba chèn vào.
# SCHEDULE_EXACT_ALARM và USE_EXACT_ALARM phải khai riêng với Google Play và hệ
# gỡ chúng khỏi app không có lý do chính đáng; lời nhắc mức ngày của TsuLich
# dùng setWindow nên không cần (docs/ARCHITECTURE.md mục 11.7).
QUYEN_CAM=(
  "android.permission.SCHEDULE_EXACT_ALARM"
  "android.permission.USE_EXACT_ALARM"
)

# Quyền chỉ được phép ở bản DEBUG, cổng in LƯU Ý khi gặp. Đang rỗng: INTERNET
# từng ở đây cho hot reload, nay là quyền của cả bản phát hành.
QUYEN_CHO_PHEP_DEBUG=()

in_cach_dung() {
  sed -n '3,21p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//' >&2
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
  find apps/mobile/build -path "*merged_manifest*/${1:-}*" -name 'AndroidManifest.xml' \
    -printf '%T@ %p\n' 2>/dev/null | sort -rn | head -1 | cut -d' ' -f2-
}

nguon=""

case "${1:-}" in
  --kenh)
    if [[ "${2:-}" != "tructiep" && "${2:-}" != "play" ]]; then
      echo "--kenh nhận tructiep hoặc play." >&2
      exit 2
    fi
    nguon="$(tim_manifest_da_gop "$2")"
    if [[ -z "$nguon" ]]; then
      echo "Không thấy manifest đã gộp của biến thể $2: dựng với --flavor $2 trước." >&2
      exit 3
    fi
    ;;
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

# Manifest của bản debug nằm dưới .../debug/...; nhận ra để áp đúng danh sách.
la_debug=0
if [[ "$nguon" == *[dD]ebug* ]]; then
  la_debug=1
fi

# Theo đường dẫn: .../playRelease/... hoặc app-play-release.apk.
if [[ "$nguon" =~ /play(Release|Debug|Profile)/|-play- ]]; then
  QUYEN_CAM+=("${QUYEN_CAM_PLAY[@]}")
  echo "Biến thể: play"
fi

echo "Nguồn: $nguon"
echo "Bản dựng: $([[ $la_debug -eq 1 ]] && echo debug || echo phát hành)"
echo "Số quyền khai: ${#quyen_thay[@]}"

thua=()
mien_debug=()
for quyen in "${quyen_thay[@]+"${quyen_thay[@]}"}"; do
  duoc_phep=0
  for cho_phep in "${QUYEN_CHO_PHEP[@]+"${QUYEN_CHO_PHEP[@]}"}"; do
    if [[ "$quyen" == "$cho_phep" ]]; then
      duoc_phep=1
      break
    fi
  done

  if [[ $duoc_phep -eq 0 && $la_debug -eq 1 ]]; then
    for cho_phep in "${QUYEN_CHO_PHEP_DEBUG[@]+"${QUYEN_CHO_PHEP_DEBUG[@]}"}"; do
      if [[ "$quyen" == "$cho_phep" ]]; then
        duoc_phep=1
        mien_debug+=("$quyen")
        break
      fi
    done
  fi

  if [[ $duoc_phep -eq 0 ]]; then
    thua+=("$quyen")
  fi
done

# Quyền cấm: có mặt là đỏ ngay, kể cả khi nó nằm trong danh sách cho phép.
cam=()
for quyen in "${quyen_thay[@]+"${quyen_thay[@]}"}"; do
  for khong in "${QUYEN_CAM[@]+"${QUYEN_CAM[@]}"}"; do
    if [[ "$quyen" == "$khong" ]]; then
      cam+=("$quyen")
    fi
  done
done

if [[ ${#cam[@]} -gt 0 ]]; then
  echo "ĐỎ: ${#cam[@]} quyền thuộc danh sách CẤM:" >&2
  for quyen in "${cam[@]}"; do
    echo "  - $quyen" >&2
  done
  echo "Xem QUYEN_CAM trong script này và docs/ARCHITECTURE.md mục 11.7." >&2
  exit 1
fi

if [[ ${#mien_debug[@]} -gt 0 ]]; then
  echo "LƯU Ý: ${#mien_debug[@]} quyền chỉ của bản debug, KHÔNG vào bản phát hành:"
  for quyen in "${mien_debug[@]}"; do
    echo "  - $quyen"
  done
  echo "Rà lại trên manifest của bản phát hành trước khi nộp cửa hàng."
fi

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
