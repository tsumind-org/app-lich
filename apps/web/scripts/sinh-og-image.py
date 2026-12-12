#!/usr/bin/env python3
"""Sinh public/og-image.png (1200x630) cho thẻ Open Graph.

Ảnh này là tài sản thương hiệu nên được commit (BRAND_ASSETS.md mục 12);
script giữ ở đây để ai cũng dựng lại được đúng ảnh đó.

Dấu hiệu trong ảnh KHÔNG vẽ lại ở đây: nó nạp từ
`scripts/sinh-tai-san-nhan-dien.py` - một bản gốc, mọi nơi dùng chung
(BRAND_ASSETS.md mục 7). Đổi dấu hiệu ở đó là ảnh này đổi theo.

    python3 apps/web/scripts/sinh-og-image.py
"""

from __future__ import annotations

import importlib.util
import pathlib
import sys

try:
    from PIL import Image, ImageDraw, ImageFont
except ImportError:
    sys.exit("Cần Pillow: python3 -m pip install --user Pillow")

GOC = pathlib.Path(__file__).resolve().parents[3]

RONG, CAO = 1200, 630
NEN = "#0F1114"
CHU_CHINH = "#EDEDED"
CHU_PHU = "#B4B4B4"
# Lớp bản sắc tsulich trên nền tối (xem `apps/web/src/styles/global.css`).
NHAN = "#FF8A7E"
VIEN_HOA_TIET = "#5A1F1A"


def nap_dau_hieu(co: int):
    """Nạp dấu hiệu TsuLich từ script sinh tài sản nhận diện.

    Tên tệp có dấu gạch ngang nên không nhập bằng `import` thường được.
    """
    duong_dan = GOC / "scripts" / "sinh-tai-san-nhan-dien.py"
    dac_ta = importlib.util.spec_from_file_location("sinh_tai_san_nhan_dien", duong_dan)
    if dac_ta is None or dac_ta.loader is None:
        sys.exit(f"Không nạp được {duong_dan}")
    mo_dun = importlib.util.module_from_spec(dac_ta)
    dac_ta.loader.exec_module(mo_dun)
    return mo_dun._ve(co, NHAN)

PHONG = {
    "ten": ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 88),
    "tagline": ("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 40),
    "mo_ta": ("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 28),
}


def nap_phong():
    """Nạp phông, báo lỗi rõ ràng nếu máy không có bộ DejaVu."""
    ket_qua = {}
    for ten, (duong_dan, co) in PHONG.items():
        try:
            ket_qua[ten] = ImageFont.truetype(duong_dan, co)
        except OSError:
            sys.exit(f"Không thấy phông {duong_dan} - cài gói fonts-dejavu-core")
    return ket_qua


def ve():
    """Vẽ ảnh Open Graph."""
    anh = Image.new("RGBA", (RONG, CAO), NEN)
    but = ImageDraw.Draw(anh)
    phong = nap_phong()

    # Hoạ tiết bản sắc: ba vòng đồng tâm, nhắc chu kỳ tuần trăng.
    tam_x, tam_y = 1010, 150
    for ban_kinh in (300, 380, 460):
        but.ellipse(
            (tam_x - ban_kinh, tam_y - ban_kinh, tam_x + ban_kinh, tam_y + ban_kinh),
            outline=VIEN_HOA_TIET,
            width=2,
        )

    but.rectangle((0, CAO - 10, RONG, CAO), fill=NHAN)

    # Dấu hiệu sản phẩm, cùng một bản gốc với favicon và icon app.
    dau_hieu = nap_dau_hieu(220)
    anh.alpha_composite(dau_hieu, (880, 190))

    but.text((80, 165), "TsuLich", font=phong["ten"], fill=CHU_CHINH)
    but.text((80, 292), "Lịch âm dương Việt Nam", font=phong["tagline"], fill=NHAN)
    but.text(
        (80, 364),
        "Đổi ngày 1900-2100 · can chi · tiết khí · ngày lễ",
        font=phong["mo_ta"],
        fill=CHU_PHU,
    )
    but.text(
        (80, 412),
        "Tính ngay trong máy bạn, không tài khoản, không quảng cáo",
        font=phong["mo_ta"],
        fill="#8F8F8F",
    )
    but.text((80, 520), "lich.tsumind.com", font=phong["mo_ta"], fill=CHU_CHINH)
    return anh


def main():
    dich = pathlib.Path(__file__).resolve().parents[1] / "public" / "og-image.png"
    ve().convert("RGB").save(dich, optimize=True)
    print(f"Đã ghi {dich} ({RONG}x{CAO})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
