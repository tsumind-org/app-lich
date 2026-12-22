#!/usr/bin/env python3
"""Sinh apps/mobile/lib/theme/design_tokens.dart từ hai lớp token của bộ quy ước.

Lớp nền `.standards/tokens/design-tokens.json` cho mọi giá trị; lớp bản sắc
`.standards/tokens/products/tsulich.json` đè lên các khoá màu nó có khai - đúng
thứ tự mà website nạp `tokens.css` rồi `products.css`.

Khác với website (chép thẳng tệp CSS), app Flutter cần token ở dạng mã Dart để
`flutter analyze` thấy được, nên tệp sinh ra **được commit**. Cái giá của việc
commit mã sinh ra là nó có thể trôi khỏi nguồn; cổng chặn là
`apps/mobile/test/theme/design_tokens_test.dart`, đọc lại chính hai tệp JSON và so
từng giá trị.

    python3 scripts/build-flutter-tokens.py            # ghi tệp
    python3 scripts/build-flutter-tokens.py --kiem      # chỉ kiểm, thoát 1 nếu lệch

Cờ lạ ⇒ in cách dùng ra stderr và thoát 2 (TESTING_QUALITY.md mục 7).
"""

from __future__ import annotations

import argparse
import json
import pathlib
import sys

GOC = pathlib.Path(__file__).resolve().parents[1]
NGUON = GOC / ".standards" / "tokens" / "design-tokens.json"
NGUON_BAN_SAC = GOC / ".standards" / "tokens" / "products" / "tsulich.json"
DICH = GOC / "apps" / "mobile" / "lib" / "theme" / "design_tokens.dart"

# Màu app dùng tới. Giữ danh sách hẹp: token nào giao diện không dùng thì không
# sinh ra, để `flutter analyze` không báo hằng chết.
MAU_DUNG = [
    "bg-base",
    "bg-surface",
    "bg-subtle",
    "bg-hover",
    "border",
    "border-strong",
    "text-primary",
    "text-secondary",
    "text-muted",
    "text-link",
    "primary",
    "primary-hover",
    "on-primary",
    "focus-ring",
    "accent",
    "highlight",
    "success",
    "warning",
    "danger",
    "info",
    "on-status",
]


def ten_dart(khoa: str) -> str:
    """Đổi `bg-base` thành `bgBase`."""
    dau, *con_lai = khoa.split("-")
    return dau + "".join(phan.capitalize() for phan in con_lai)


def mau_dart(hex_mau: str) -> str:
    """Đổi `#0868C4` thành hằng Color của Flutter."""
    if not hex_mau.startswith("#") or len(hex_mau) != 7:
        sys.exit(f"Màu không theo khuôn #RRGGBB: {hex_mau}")
    return f"Color(0xFF{hex_mau[1:].upper()})"


def so_px(gia_tri: str) -> str:
    """Đổi `16px` thành `16.0`."""
    if not gia_tri.endswith("px"):
        sys.exit(f"Giá trị không có đuôi px: {gia_tri}")
    return f"{float(gia_tri[:-2])}"


def nap_token() -> dict:
    """Đọc lớp nền rồi đè màu của lớp bản sắc lên."""
    token = json.loads(NGUON.read_text(encoding="utf-8"))
    ban_sac = json.loads(NGUON_BAN_SAC.read_text(encoding="utf-8"))
    for che_do in ("light", "dark"):
        token["color"][che_do].update(ban_sac["colors"][che_do])
    return token


def sinh(token: dict) -> str:
    """Dựng nội dung tệp Dart."""
    phien_ban = token["meta"]["version"]
    mau = token["color"]
    ban_kinh = token["radius"]
    khoang = token["spacing"]
    co_chu = token["typography"]["font-size"]

    dong: list[str] = [
        "// TỆP SINH TỰ ĐỘNG - KHÔNG SỬA TAY.",
        "//",
        "// Nguồn: .standards/tokens/design-tokens.json"
        f" (tsumind-design-tokens v{phien_ban})",
        "// Màu bản sắc đè lên: .standards/tokens/products/tsulich.json",
        "// Sinh lại: python3 scripts/build-flutter-tokens.py",
        "// Cổng chặn trôi: apps/mobile/test/theme/design_tokens_test.dart",
        "",
        "/// Token giao diện của hệ TsuMIND, dạng hằng Dart.",
        "library;",
        "",
        "import 'package:material_ui/material_ui.dart';",
        "",
        "/// Phiên bản bộ token mà tệp này sinh ra từ.",
        f"const String tokenVersion = '{phien_ban}';",
        "",
        "/// Màu của giao diện Sáng.",
        "abstract final class LightColors {",
    ]

    for khoa in MAU_DUNG:
        dong.append(f"  /// Token `{khoa}` của giao diện Sáng.")
        dong.append(f"  static const Color {ten_dart(khoa)} = {mau_dart(mau['light'][khoa])};")
    dong.append("}")
    dong.append("")

    dong.append("/// Màu của giao diện Tối.")
    dong.append("abstract final class DarkColors {")
    for khoa in MAU_DUNG:
        dong.append(f"  /// Token `{khoa}` của giao diện Tối.")
        dong.append(f"  static const Color {ten_dart(khoa)} = {mau_dart(mau['dark'][khoa])};")
    dong.append("}")
    dong.append("")

    dong.append("/// Bán kính bo góc.")
    dong.append("abstract final class Radii {")
    for khoa, gia_tri in ban_kinh.items():
        dong.append(f"  /// Token `radius.{khoa}`.")
        dong.append(f"  static const double {ten_dart(khoa)} = {so_px(gia_tri)};")
    dong.append("}")
    dong.append("")

    dong.append("/// Thang khoảng cách.")
    dong.append("abstract final class Spacing {")
    for khoa, gia_tri in khoang.items():
        dong.append(f"  /// Token `spacing.{khoa}`.")
        dong.append(f"  static const double x{khoa} = {so_px(gia_tri)};")
    dong.append("}")
    dong.append("")

    dong.append("/// Cỡ chữ.")
    dong.append("abstract final class FontSizes {")
    for khoa, gia_tri in co_chu.items():
        dong.append(f"  /// Token `typography.font-size.{khoa}`.")
        dong.append(f"  static const double {ten_dart(khoa)} = {so_px(gia_tri)};")
    dong.append("}")

    return "\n".join(dong) + "\n"


def main() -> int:
    bo_doc = argparse.ArgumentParser(description=__doc__)
    bo_doc.add_argument(
        "--kiem",
        action="store_true",
        help="chỉ kiểm tệp đã sinh còn khớp nguồn, không ghi",
    )
    tham_so = bo_doc.parse_args()

    token = nap_token()
    noi_dung = sinh(token)

    if tham_so.kiem:
        if not DICH.exists():
            print(f"Chưa có {DICH.relative_to(GOC)} - chạy script này không kèm --kiem", file=sys.stderr)
            return 1
        if DICH.read_text(encoding="utf-8") != noi_dung:
            print(
                f"{DICH.relative_to(GOC)} đã trôi khỏi .standards/tokens/"
                " - chạy `python3 scripts/build-flutter-tokens.py`",
                file=sys.stderr,
            )
            return 1
        print(f"{DICH.relative_to(GOC)} khớp nguồn token.")
        return 0

    DICH.parent.mkdir(parents=True, exist_ok=True)
    DICH.write_text(noi_dung, encoding="utf-8")
    print(f"Đã ghi {DICH.relative_to(GOC)} ({len(noi_dung.splitlines())} dòng)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
