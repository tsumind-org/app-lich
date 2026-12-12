#!/usr/bin/env python3
"""sinh-tai-san-nhan-dien.py - sinh dấu hiệu TsuLich và bộ tài sản bắt buộc của website.

Bộ quy ước (`BRAND_ASSETS.md` mục 7): **một bản gốc, một script, mọi bản sinh ra
từ đó**; `MUST NOT` cắt tay từng cỡ. Ở đây bản gốc là **hình học của dấu hiệu
khai ngay trong tệp này** (mục `HINH_HOC`), nên tệp SVG và mọi tệp PNG đều sinh
từ đúng một nguồn và không thể trôi khỏi nhau. Máy này không có trình dựng SVG
(cairosvg/rsvg), nên bản raster vẽ lại bằng Pillow theo cùng bộ số đó thay vì
dựng từ tệp SVG.

Dấu hiệu: **ô lịch khuyết trăng** - tờ lịch hai gáy, bên trong là vầng trăng
khuyết. Chủ dự án chọn mẫu D2 ngày 12/12/2026 (`AGENT_PROTOCOL.md` mục 6.5
điểm 4a). Màu bản sắc: đỏ Tết `#B3261E` (mẫu M1 cùng lần chọn).

Sinh ra:

| Tệp | Cỡ | Vì sao bắt buộc |
| --- | --- | --- |
| `assets/brand/dau-hieu-tsulich.svg` | vector | bản gốc vector của sản phẩm |
| `assets/brand/dau-hieu-tsulich-1024.png` | 1024 | bản gốc raster để sinh icon (mục 7: nguồn >= cỡ lớn nhất) |
| `apps/web/public/favicon.svg` | vector | tab trình duyệt hiện đại |
| `apps/web/public/favicon.ico` | 16/24/32/48/64/128/256 | `BRAND_ASSETS.md` mục 12.1 |
| `apps/web/public/favicon-96x96.png` | 96 | mục 12.1 |
| `apps/web/public/apple-touch-icon.png` | 180, nền đặc | mục 12.1 |

Chạy:

    python3 scripts/sinh-tai-san-nhan-dien.py
"""

from __future__ import annotations

import pathlib
import sys

try:
    from PIL import Image, ImageDraw
except ImportError:  # pragma: no cover - lỗi môi trường, không phải lỗi logic
    sys.exit("Cần Pillow: python3 -m pip install --user Pillow")

GOC = pathlib.Path(__file__).resolve().parents[1]

# --- Bản gốc: hình học của dấu hiệu, trong khung vuông 64 đơn vị -------------
#
# Mọi toạ độ dưới đây là đơn vị của `viewBox="0 0 64 64"`. Lề 5 đơn vị quanh
# hình (~8% cạnh) là vùng an toàn của `BRAND_ASSETS.md` mục 6, và cũng là thứ
# `check-logo-nen.py` đòi: không điểm đục nào chạm mép ảnh.
HINH_HOC = {
    "net": 5.0,  # độ dày nét
    "to_lich": (6.0, 12.0, 58.0, 58.0),  # trái, trên, phải, dưới
    "bo_goc": 10.0,
    "duong_ngang": 26.0,  # vạch ngăn phần đầu tờ lịch
    "gay": ((20.0, 5.0, 18.0), (44.0, 5.0, 18.0)),  # x, y đầu, y cuối
    "trang_ngoai": (33.0, 43.0, 11.0),  # tâm x, tâm y, bán kính
    "trang_khuyet": (40.0, 36.5, 11.5),  # hình tròn bị trừ đi để thành trăng khuyết
}

KHUNG = 64.0
MAU_CHINH = "#B3261E"  # đỏ Tết - lớp bản sắc tsulich
MAU_NEN_IOS = "#FFFFFF"  # apple-touch-icon `MUST` có nền đặc (mục 12.1)

# Cỡ trong tệp .ico: `MUST` là tệp nhiều lớp, không phải một ảnh 256 đổi đuôi.
CO_ICO = (16, 24, 32, 48, 64, 128, 256)

# Vẽ ở bội số này rồi thu nhỏ bằng LANCZOS: Pillow không khử răng cưa khi vẽ,
# nên vẽ to rồi thu nhỏ là cách rẻ nhất để có nét mượt (mục 7: nội suy LANCZOS).
BOI = 4


def _ve(canh: int, mau: str) -> Image.Image:
    """Vẽ dấu hiệu lên ảnh vuông `canh` điểm, nền trong suốt."""
    lon = canh * BOI
    ti_le = lon / KHUNG
    anh = Image.new("RGBA", (lon, lon), (0, 0, 0, 0))
    but = ImageDraw.Draw(anh)

    net = HINH_HOC["net"] * ti_le
    trai, tren, phai, duoi = (gia_tri * ti_le for gia_tri in HINH_HOC["to_lich"])

    # Tờ lịch: khung bo góc, nét rỗng ruột.
    but.rounded_rectangle(
        (trai, tren, phai, duoi),
        radius=HINH_HOC["bo_goc"] * ti_le,
        outline=mau,
        width=round(net),
    )

    # Vạch ngăn phần đầu tờ lịch.
    y_ngang = HINH_HOC["duong_ngang"] * ti_le
    but.line((trai, y_ngang, phai, y_ngang), fill=mau, width=round(net))

    # Hai gáy lịch, đầu bo tròn.
    for x, y_dau, y_cuoi in HINH_HOC["gay"]:
        x *= ti_le
        but.line((x, y_dau * ti_le, x, y_cuoi * ti_le), fill=mau, width=round(net))
        for y in (y_dau * ti_le, y_cuoi * ti_le):
            but.ellipse((x - net / 2, y - net / 2, x + net / 2, y + net / 2), fill=mau)

    # Vầng trăng khuyết: hình tròn ngoài trừ đi hình tròn lệch tâm.
    mat_na = Image.new("L", (lon, lon), 0)
    but_mat_na = ImageDraw.Draw(mat_na)
    for (cx, cy, ban_kinh), muc in ((HINH_HOC["trang_ngoai"], 255), (HINH_HOC["trang_khuyet"], 0)):
        cx, cy, ban_kinh = cx * ti_le, cy * ti_le, ban_kinh * ti_le
        but_mat_na.ellipse((cx - ban_kinh, cy - ban_kinh, cx + ban_kinh, cy + ban_kinh), fill=muc)
    anh.paste(Image.new("RGBA", (lon, lon), mau), mask=mat_na)

    return anh.resize((canh, canh), Image.LANCZOS)


def _svg(mau: str) -> str:
    """Tệp SVG của dấu hiệu, sinh từ đúng bộ số ở `HINH_HOC`."""
    net = HINH_HOC["net"]
    trai, tren, phai, duoi = HINH_HOC["to_lich"]
    (gay1_x, gay_tren, gay_duoi), (gay2_x, _, _) = HINH_HOC["gay"]
    cx, cy, ban_kinh = HINH_HOC["trang_ngoai"]
    kx, ky, k_ban_kinh = HINH_HOC["trang_khuyet"]

    return f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" role="img"
     aria-label="TsuLich">
  <!-- SINH TỰ ĐỘNG bởi scripts/sinh-tai-san-nhan-dien.py - KHÔNG SỬA TAY.
       Dấu hiệu "ô lịch khuyết trăng": tờ lịch hai gáy + vầng trăng khuyết.
       Chủ dự án chọn mẫu D2 ngày 12/12/2026. Màu bản sắc đỏ Tết {mau}. -->
  <g fill="none" stroke="{mau}" stroke-width="{net:g}" stroke-linecap="round">
    <rect x="{trai:g}" y="{tren:g}" width="{phai - trai:g}" height="{duoi - tren:g}"
          rx="{HINH_HOC['bo_goc']:g}" />
    <path d="M{trai:g} {HINH_HOC['duong_ngang']:g}H{phai:g}" />
    <path d="M{gay1_x:g} {gay_tren:g}V{gay_duoi:g}M{gay2_x:g} {gay_tren:g}V{gay_duoi:g}" />
  </g>
  <mask id="khuyet">
    <circle cx="{cx:g}" cy="{cy:g}" r="{ban_kinh:g}" fill="#FFFFFF" />
    <circle cx="{kx:g}" cy="{ky:g}" r="{k_ban_kinh:g}" fill="#000000" />
  </mask>
  <circle cx="{cx:g}" cy="{cy:g}" r="{ban_kinh:g}" fill="{mau}" mask="url(#khuyet)" />
</svg>
"""


def main() -> int:
    brand = GOC / "assets" / "brand"
    web = GOC / "apps" / "web" / "public"
    brand.mkdir(parents=True, exist_ok=True)

    svg = _svg(MAU_CHINH)
    (brand / "dau-hieu-tsulich.svg").write_text(svg, encoding="utf-8")
    (web / "favicon.svg").write_text(svg, encoding="utf-8")

    goc_1024 = _ve(1024, MAU_CHINH)
    goc_1024.save(brand / "dau-hieu-tsulich-1024.png", optimize=True)

    # .ico nhiều lớp: từng lớp vẽ lại ở đúng cỡ của nó, không co một ảnh 256.
    lop = [_ve(co, MAU_CHINH) for co in CO_ICO]
    lop[-1].save(
        web / "favicon.ico",
        format="ICO",
        sizes=[(co, co) for co in CO_ICO],
        append_images=lop[:-1],
    )

    _ve(96, MAU_CHINH).save(web / "favicon-96x96.png", optimize=True)

    # apple-touch-icon: nền đặc, dấu hiệu thu nhỏ để còn vùng an toàn khi iOS
    # bo góc ảnh.
    ios = Image.new("RGBA", (180, 180), MAU_NEN_IOS)
    ios.alpha_composite(_ve(152, MAU_CHINH), (14, 14))
    ios.convert("RGB").save(web / "apple-touch-icon.png", optimize=True)

    for tep in (
        brand / "dau-hieu-tsulich.svg",
        brand / "dau-hieu-tsulich-1024.png",
        web / "favicon.svg",
        web / "favicon.ico",
        web / "favicon-96x96.png",
        web / "apple-touch-icon.png",
    ):
        print(f"Đã ghi {tep.relative_to(GOC)} ({tep.stat().st_size // 1024} KB)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
