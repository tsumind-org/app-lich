#!/usr/bin/env python3
"""build-web-images.py - sinh ảnh app cho website từ ảnh chụp gốc.

Nguồn: `assets/store/android/*.png` - ảnh chụp thật của app đang chạy, đã cắt
bỏ thanh trạng thái và thanh điều hướng của hệ điều hành (1080x2144). Cùng bộ
ảnh này dùng lại cho hồ sơ Google Play (`PRODUCT_POLICY.md` mục 5).

Đích: `apps/web/public/anh/<tên>.webp` + `.png` dự phòng, bề ngang 540 (gấp đôi
cỡ hiển thị 270 trên trang, đủ nét cho màn hình 2x).

`PRODUCT_POLICY.md` mục 5 đòi WebP/AVIF kèm PNG dự phòng và `width`/`height` cố
định để trang không nhảy bố cục. Máy dựng không có bộ mã hoá AVIF nên bộ đôi là
**WebP + PNG**; PNG giảm còn 256 màu (ảnh giao diện phẳng, mắt không thấy khác)
để tệp dự phòng không nặng gấp ba lần tệp chính.

Chạy:

    python3 scripts/build-web-images.py
"""

from __future__ import annotations

import pathlib
import sys

try:
    from PIL import Image
except ImportError:  # pragma: no cover - lỗi môi trường
    sys.exit("Cần Pillow: python3 -m pip install --user Pillow")

GOC = pathlib.Path(__file__).resolve().parents[1]
NGUON = GOC / "assets" / "store" / "android"
DICH = GOC / "apps" / "web" / "public" / "anh"

#: Bề ngang ảnh sinh ra. Trang hiển thị 270 điểm CSS nên 540 là bản 2x.
RONG = 540


def main() -> int:
    if not NGUON.is_dir():
        sys.exit(f"Không thấy thư mục ảnh gốc: {NGUON}")

    DICH.mkdir(parents=True, exist_ok=True)
    tep_goc = sorted(NGUON.glob("*.png"))
    if not tep_goc:
        sys.exit(f"Thư mục {NGUON} rỗng - chụp lại app trước")

    tong_webp = tong_png = 0
    for nguon in tep_goc:
        anh = Image.open(nguon).convert("RGB")
        cao = round(anh.height * RONG / anh.width)
        anh = anh.resize((RONG, cao), Image.LANCZOS)

        webp = DICH / f"{nguon.stem}.webp"
        anh.save(webp, "WEBP", quality=82, method=6)

        png = DICH / f"{nguon.stem}.png"
        anh.quantize(colors=256, method=Image.MEDIANCUT, dither=Image.NONE).save(
            png, optimize=True
        )

        tong_webp += webp.stat().st_size
        tong_png += png.stat().st_size
        print(
            f"{nguon.stem:<18} {RONG}x{cao}  "
            f"webp {webp.stat().st_size // 1024:>3} KB  png {png.stat().st_size // 1024:>3} KB"
        )

    print(
        f"\n{len(tep_goc)} ảnh - tổng webp {tong_webp // 1024} KB, "
        f"tổng png dự phòng {tong_png // 1024} KB"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
