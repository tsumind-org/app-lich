#!/usr/bin/env python3
"""Kiểm gói .aab cho Google Play trước khi ký: đúng app, đúng bản, không có mã tự cài.

Manifest trong .aab là protobuf, nhưng mọi chuỗi nằm nguyên dạng UTF-8 nên tìm byte là đủ.
Runner không có sẵn bundletool, và job ký không được tải thêm mã của bên thứ ba.
"""

import argparse
import sys
import zipfile

MANIFEST = "base/manifest/AndroidManifest.xml"
CAN = ("com.tsumind.tsulich", "com.tsumind.tsulich.MainActivity", "android.permission.INTERNET")
CAM = ("android.permission.REQUEST_INSTALL_PACKAGES", "debuggable")
CAM_MA = ("PackageInstaller", "MANAGE_UNKNOWN_APP_SOURCES", "release-assets.githubusercontent.com")
ABI = ("armeabi-v7a", "arm64-v8a", "x86_64")


def kiem(duong_dan: str, phien_ban: str) -> list[str]:
    """Danh sách lỗi, rỗng là đạt."""
    loi = []
    with zipfile.ZipFile(duong_dan) as goi:
        ten = goi.namelist()
        manifest = goi.read(MANIFEST)
        loi += [f"manifest thiếu {x}" for x in (*CAN, phien_ban) if x.encode() not in manifest]
        loi += [f"manifest có {x}" for x in CAM if x.encode() in manifest]
        dex = [t for t in ten if t.startswith("base/dex/") and t.endswith(".dex")]
        if not dex:
            loi.append("không có mã dex")
        for t in dex:
            ma = goi.read(t)
            loi += [f"{t} có {x}" for x in CAM_MA if x.encode() in ma]
        loi += [f"thiếu lõi lịch cho {a}" for a in ABI if f"base/lib/{a}/libtsulich_ffi.so" not in ten]
        loi += [f"còn chữ ký cũ {t}" for t in ten if t.startswith("META-INF/") and t.endswith((".SF", ".RSA", ".EC"))]
    return loi


def main() -> int:
    """Điểm vào dòng lệnh."""
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("aab")
    p.add_argument("--version", required=True)
    a = p.parse_args()
    loi = kiem(a.aab, a.version)
    for x in loi:
        print(f"TRƯỢT: {x}", file=sys.stderr)
    if not loi:
        print(f"ĐẠT: {a.aab}")
    return 1 if loi else 0


if __name__ == "__main__":
    sys.exit(main())
