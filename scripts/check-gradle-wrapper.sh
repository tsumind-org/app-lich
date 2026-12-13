#!/usr/bin/env bash
#
# check-gradle-wrapper.sh - bộ wrapper Gradle trong repo `MUST` là bản chính thức.
#
# Repo này COMMIT `gradle-wrapper.jar` (lệch có chủ đích so với mẫu Flutter, xem
# `apps/mobile/android/.gitignore`), vì CI chạy thẳng `./gradlew` cho test đơn vị
# Kotlin và `flutter build apk` cũng gọi `./gradlew`.
#
# Một tệp .jar trong repo công khai là mã CHẠY ĐƯỢC mà không ai đọc được bằng
# mắt. Cổng này trả lời hai câu:
#
#   1. `gradle-wrapper.jar` có đúng là bản Gradle công bố không? (checksum)
#   2. `gradle-wrapper.properties` có ghim checksum bản phân phối không?
#      Thiếu `distributionSha256Sum` thì wrapper tải và chạy bất cứ thứ gì máy
#      chủ trả về.
#
# Nguồn số liệu (tải lại được bất cứ lúc nào, không cần tin tệp này):
#   https://services.gradle.org/distributions/gradle-<ver>-wrapper.jar.sha256
#   https://services.gradle.org/distributions/gradle-<ver>-all.zip.sha256
#
# Cách dùng:
#   ./scripts/check-gradle-wrapper.sh
#
# Mã thoát: 0 đạt, 1 lệch, 3 thiếu tệp.
set -euo pipefail

goc="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$goc"

thu_muc="apps/mobile/android/gradle/wrapper"
jar="$thu_muc/gradle-wrapper.jar"
props="$thu_muc/gradle-wrapper.properties"
gradlew="apps/mobile/android/gradlew"

# Phiên bản Gradle đang ghim và checksum tương ứng mà Gradle công bố.
# Nâng Gradle ⇒ sửa CẢ BA dòng này cùng lúc với `distributionUrl`.
GRADLE_VERSION="9.5.0"
WRAPPER_JAR_SHA256="497c8c2a7e5031f6aa847f88104aa80a93532ec32ee17bdb8d1d2f67a194a9c7"
DISTRIBUTION_SHA256="a3c4ba4aca8f0075688b9c5b18939fd28e8cb4357c227da5c1d9f38343791439"

for tep in "$jar" "$props" "$gradlew"; do
  if [ ! -f "$tep" ]; then
    echo "ĐỎ: thiếu $tep" >&2
    echo "    Không có wrapper thì CI đứng với './gradlew: No such file or directory'." >&2
    exit 3
  fi
done

if [ ! -x "$gradlew" ]; then
  echo "ĐỎ: $gradlew không có quyền chạy - chạy: chmod +x $gradlew" >&2
  exit 1
fi

loi=0

thuc_te="$(sha256sum "$jar" | cut -d' ' -f1)"
if [ "$thuc_te" != "$WRAPPER_JAR_SHA256" ]; then
  echo "ĐỎ: $jar không phải bản Gradle $GRADLE_VERSION chính thức." >&2
  echo "    Đang có : $thuc_te" >&2
  echo "    Mong đợi: $WRAPPER_JAR_SHA256" >&2
  echo "    Đối chiếu: curl -sSL https://services.gradle.org/distributions/gradle-$GRADLE_VERSION-wrapper.jar.sha256" >&2
  loi=$((loi + 1))
fi

if ! grep -q "gradle-$GRADLE_VERSION-all.zip" "$props"; then
  echo "ĐỎ: $props không ghim Gradle $GRADLE_VERSION - lệch với cổng này." >&2
  loi=$((loi + 1))
fi

if ! grep -q "^distributionSha256Sum=$DISTRIBUTION_SHA256\$" "$props"; then
  echo "ĐỎ: $props thiếu hoặc sai distributionSha256Sum." >&2
  echo "    Mong đợi: distributionSha256Sum=$DISTRIBUTION_SHA256" >&2
  echo "    Thiếu dòng này thì wrapper chạy bất cứ thứ gì máy chủ trả về." >&2
  loi=$((loi + 1))
fi

if [ "$loi" -gt 0 ]; then
  echo "" >&2
  echo "TRƯỢT: wrapper Gradle có $loi điểm lệch." >&2
  exit 1
fi

echo "ĐẠT: wrapper Gradle $GRADLE_VERSION đúng bản chính thức, bản phân phối đã ghim checksum."
