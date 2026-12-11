#!/usr/bin/env bash
#
# check-apk-has-core.sh - APK phải chứa thư viện lõi Rust cho mọi ABI.
#
# Vì sao cần cổng này: `flutter build apk` **thành công** (thoát 0) ngay cả khi
# cargokit biên dịch được lõi Rust nhưng không chép nó vào APK. Lúc đó app cài
# được, mở được, rồi sập ở lần gọi lõi lịch đầu tiên với
# `Invalid argument(s): Failed to load dynamic library`. Không có cổng này thì
# lỗi đó chỉ lộ ra khi chạy trên thiết bị thật.
#
# Đo trên máy phát triển 11/12/2026: bản dựng debug có đủ `.so` ở
# `build/rust_lib_tsulich/build/<target>/debug/` nhưng `jniLibs/` rỗng và APK
# không có `libtsulich_ffi.so` nào. Nguyên nhân gốc là tên gói Rust có gạch
# ngang; xem docs/ARCHITECTURE.md mục 11.5 và scripts/check-ffi-lib-name.sh.
#
# Cách dùng:
#   ./scripts/check-apk-has-core.sh                 # tìm APK mới nhất
#   ./scripts/check-apk-has-core.sh <tệp apk>
#
# Mã thoát: 0 đạt, 1 thiếu thư viện lõi, 2 lỗi dùng, 3 không tìm thấy APK.
set -euo pipefail

goc="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$goc"

# Tên thư viện mà cargokit sinh ra, khớp `libname` ở
# apps/mobile/rust_builder/android/build.gradle.
TEN_THU_VIEN="libtsulich_ffi.so"

in_cach_dung() {
  echo "Cách dùng: check-apk-has-core.sh [<tệp apk>]" >&2
}

case "${1:-}" in
  "")
    apk="$(find apps/mobile/build -name '*.apk' -printf '%T@ %p\n' 2>/dev/null |
      sort -rn | head -1 | cut -d' ' -f2-)"
    if [[ -z "$apk" ]]; then
      echo "Không thấy APK nào trong apps/mobile/build." >&2
      echo "Dựng trước: cd apps/mobile && flutter build apk --debug" >&2
      exit 3
    fi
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
    apk="$1"
    if [[ ! -f "$apk" ]]; then
      echo "Không thấy tệp $apk." >&2
      exit 2
    fi
    ;;
esac

if ! command -v unzip >/dev/null 2>&1; then
  echo "Thiếu unzip." >&2
  exit 2
fi

echo "APK: $apk"

# Lấy danh sách ABI từ chính APK thay vì chép tay: `--target-platform` của
# Flutter đổi được, và `--split-per-abi` làm mỗi APK chỉ có một ABI.
mapfile -t cac_abi < <(unzip -l "$apk" 2>/dev/null |
  sed -n 's#.* lib/\([^/]*\)/.*#\1#p' | sort -u)

if [[ ${#cac_abi[@]} -eq 0 ]]; then
  echo "TRƯỢT: APK không có thư viện động nào trong lib/ - bản dựng hỏng." >&2
  exit 1
fi

echo "ABI trong APK: ${cac_abi[*]}"

# Nhưng KHÔNG đòi lõi ở mọi ABI có trong lib/. Lý do đo được ngày 11/12/2026:
# AAR của gói Flutter bên thứ ba (`libdartjni.so` của `jni`,
# `libdatastore_shared_counter.so` của `shared_preferences`) ship sẵn nhiều ABI,
# nên bản dựng debug chỉ nhằm `arm64-v8a` vẫn có thư mục `lib/armeabi-v7a/`.
# Máy armeabi-v7a không chạy được app đó - engine Flutter không có ở ABI ấy - nên
# đòi lõi Rust ở đấy là đòi sai, và cargokit cũng không dựng target đó.
#
# Mốc phân biệt là `libflutter.so`: ABI nào có engine thì app chạy được ở ABI đó,
# và ABI nào app chạy được thì `MUST` có lõi lịch.
mapfile -t abi_chay_duoc < <(unzip -l "$apk" 2>/dev/null |
  sed -n 's#.* lib/\([^/]*\)/libflutter\.so$#\1#p' | sort -u)

if [[ ${#abi_chay_duoc[@]} -eq 0 ]]; then
  echo "TRƯỢT: APK không có libflutter.so ở ABI nào - bản dựng hỏng." >&2
  exit 1
fi

echo "ABI app chạy được (có libflutter.so): ${abi_chay_duoc[*]}"

for abi in "${cac_abi[@]}"; do
  thuoc=0
  for chay in "${abi_chay_duoc[@]}"; do
    [[ "$abi" == "$chay" ]] && thuoc=1
  done
  if [[ $thuoc -eq 0 ]]; then
    echo "LƯU Ý: $abi chỉ do AAR của gói bên thứ ba mang vào, không có engine" \
      "Flutter nên app không chạy ở ABI này; không đòi lõi lịch ở đây."
  fi
done

thieu=()
for abi in "${abi_chay_duoc[@]}"; do
  if ! unzip -l "$apk" "lib/$abi/$TEN_THU_VIEN" >/dev/null 2>&1; then
    thieu+=("$abi")
  fi
done

if [[ ${#thieu[@]} -gt 0 ]]; then
  echo >&2
  echo "TRƯỢT: thiếu $TEN_THU_VIEN ở ${#thieu[@]} ABI: ${thieu[*]}" >&2
  echo >&2
  echo "App sẽ cài được và mở được, rồi sập ở lần gọi lõi lịch đầu tiên." >&2
  echo >&2
  echo "Kiểm theo thứ tự:" >&2
  echo "  1. cargokit có dựng không:" >&2
  echo "     find apps/mobile/build/rust_lib_tsulich/build -name '$TEN_THU_VIEN'" >&2
  echo "  2. jniLibs có được chép không (đây là chỗ đã hỏng ngày 11/12/2026):" >&2
  echo "     find apps/mobile/build/rust_lib_tsulich/jniLibs -type f" >&2
  echo "  3. bốn nơi khai tên thư viện có khớp nhau không - chạy cổng này trước," >&2
  echo "     nó trả lời trong một giây thay vì một lượt dựng APK:" >&2
  echo "     ./scripts/check-ffi-lib-name.sh" >&2
  exit 1
fi

echo "ĐẠT: mọi ABI app chạy được đều có $TEN_THU_VIEN."
