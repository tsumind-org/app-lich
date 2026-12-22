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
| `apps/mobile/.../mipmap-*/ic_launcher.png` | 48-192 theo mật độ | icon app Android (legacy, API < 26) |
| `apps/mobile/.../mipmap-*/ic_launcher_round.png` | 48-192 | launcher tròn API 25 |
| `apps/mobile/.../mipmap-*/ic_launcher_foreground.png` | 108-432 | lớp trước của adaptive icon |
| `apps/mobile/.../mipmap-*/ic_launcher_monochrome.png` | 108-432 | icon theo chủ đề Android 13+ |
| `apps/mobile/.../mipmap-anydpi-v26/ic_launcher*.xml` | - | khai adaptive icon |

**Vùng an toàn của icon có mặt nạ** (`BRAND_ASSETS.md` mục 15.2 điểm 3): lớp
`foreground` và `monochrome` của Android adaptive chỉ được có nội dung trong
vòng tròn đường kính 66dp trong 108dp (bán kính 30,55% cạnh). Script **đo bằng
máy** điểm có nội dung xa tâm nhất rồi thu hình vừa vùng đó, không nhân một hằng
số đoán.

Chạy:

    python3 scripts/sinh-tai-san-nhan-dien.py
"""

from __future__ import annotations

import math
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
MAU_CHINH = "#B3261E"  # đỏ Tết - màu riêng của dấu hiệu, không theo products/tsulich.json
MAU_NEN_IOS = "#FFFFFF"  # apple-touch-icon `MUST` có nền đặc (mục 12.1)

# Cỡ trong tệp .ico: `MUST` là tệp nhiều lớp, không phải một ảnh 256 đổi đuôi.
CO_ICO = (16, 24, 32, 48, 64, 128, 256)

# Vẽ ở bội số này rồi thu nhỏ bằng LANCZOS: Pillow không khử răng cưa khi vẽ,
# nên vẽ to rồi thu nhỏ là cách rẻ nhất để có nét mượt (mục 7: nội suy LANCZOS).
BOI = 4

#: Mật độ điểm ảnh của Android: (cỡ icon legacy, cỡ lớp adaptive 108dp).
MAT_DO = {
    "mdpi": (48, 108),
    "hdpi": (72, 162),
    "xhdpi": (96, 216),
    "xxhdpi": (144, 324),
    "xxxhdpi": (192, 432),
}

#: Bán kính vùng an toàn của Android adaptive: 33dp trên cạnh 108dp
#: (`BRAND_ASSETS.md` mục 15.2 điểm 3).
AN_TOAN = 33 / 108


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


def _ban_kinh_noi_dung(anh: "Image.Image") -> float:
    """Khoảng cách xa nhất từ tâm ảnh tới một điểm có nội dung, tính bằng điểm ảnh.

    `BRAND_ASSETS.md` mục 15.2 điểm 3 đòi **đo bằng máy** rồi thu hình vừa vùng
    an toàn, không nhân một hằng số đoán.
    """
    alpha = anh.getchannel("A")
    hop = alpha.getbbox()
    if hop is None:
        raise ValueError("ảnh rỗng, không đo được bán kính nội dung")

    # Đo TỪNG ĐIỂM chứ không lấy bốn góc của hộp bao: hình bo góc không có nội
    # dung ở góc hộp bao, lấy góc là thu hình nhỏ hơn mức cần tới vài phần trăm.
    # Ngưỡng 32 trùng ngưỡng mà `check-logo-nen.py` dùng để coi là "có nội dung".
    diem = alpha.load()
    tam_x, tam_y = anh.width / 2, anh.height / 2
    trai, tren, phai, duoi = hop
    xa_nhat = 0.0
    for y in range(tren, duoi):
        for x in range(trai, phai):
            if diem[x, y] >= 32:
                khoang_cach = math.hypot(x - tam_x, y - tam_y)
                if khoang_cach > xa_nhat:
                    xa_nhat = khoang_cach
    if xa_nhat == 0.0:
        raise ValueError("không điểm nào đủ đục để đo")
    return xa_nhat


def _ve_trong_vung_an_toan(canh: int, mau: str, ban_kinh_dich: float) -> "Image.Image":
    """Vẽ dấu hiệu thu vừa một vòng tròn bán kính `ban_kinh_dich` (tỉ lệ cạnh).

    Dùng cho lớp `foreground` và `monochrome` của Android adaptive icon: hệ điều
    hành cắt icon bằng mặt nạ tròn hoặc giọt nước, nên nội dung nằm ngoài vùng an
    toàn sẽ bị xén mất.
    """
    # Đo ở cỡ 256 cho nhanh: tỉ lệ bán kính nội dung trên cạnh không đổi theo cỡ.
    co_do = 256
    ti_le_ban_kinh = _ban_kinh_noi_dung(_ve(co_do, mau)) / co_do
    ti_le = ban_kinh_dich / ti_le_ban_kinh

    co_nho = max(1, round(canh * ti_le))
    nho = _ve(co_nho, mau)

    khung = Image.new("RGBA", (canh, canh), (0, 0, 0, 0))
    le = (canh - co_nho) // 2
    khung.alpha_composite(nho, (le, le))
    return khung


def _o_bo_goc(canh: int, mau_nen: str, ti_le_hinh: float, tron: bool) -> "Image.Image":
    """Icon legacy: ô nền đặc (vuông bo góc hoặc tròn) kèm dấu hiệu ở giữa."""
    lon = canh * BOI
    nen = Image.new("RGBA", (lon, lon), (0, 0, 0, 0))
    but = ImageDraw.Draw(nen)
    if tron:
        but.ellipse((0, 0, lon - 1, lon - 1), fill=mau_nen)
    else:
        but.rounded_rectangle((0, 0, lon - 1, lon - 1), radius=lon * 0.22, fill=mau_nen)
    nen = nen.resize((canh, canh), Image.LANCZOS)

    co_hinh = max(1, round(canh * ti_le_hinh))
    nen.alpha_composite(_ve(co_hinh, MAU_CHINH), ((canh - co_hinh) // 2,) * 2)
    return nen


#: Khai adaptive icon. `monochrome` là lớp cho icon theo chủ đề của Android 13+.
XML_ADAPTIVE = """<?xml version="1.0" encoding="utf-8"?>
<!-- SINH TỰ ĐỘNG bởi scripts/sinh-tai-san-nhan-dien.py - KHÔNG SỬA TAY. -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />
</adaptive-icon>
"""

XML_MAU_NEN = """<?xml version="1.0" encoding="utf-8"?>
<!-- SINH TỰ ĐỘNG bởi scripts/sinh-tai-san-nhan-dien.py - KHÔNG SỬA TAY. -->
<resources>
    <color name="ic_launcher_background">{mau}</color>
</resources>
"""


def sinh_icon_android(res: pathlib.Path) -> list[pathlib.Path]:
    """Sinh bộ icon app Android từ cùng một bản gốc với favicon."""
    da_ghi: list[pathlib.Path] = []

    for ten_mat_do, (co_legacy, co_adaptive) in MAT_DO.items():
        thu_muc = res / f"mipmap-{ten_mat_do}"
        thu_muc.mkdir(parents=True, exist_ok=True)

        # Legacy (API < 26): launcher vẽ nguyên tệp, không mặt nạ, nên dấu hiệu
        # được chiếm nhiều chỗ hơn - chỉ chừa lề của chính ô nền.
        _o_bo_goc(co_legacy, MAU_NEN_IOS, 0.78, tron=False).save(
            thu_muc / "ic_launcher.png", optimize=True
        )
        _o_bo_goc(co_legacy, MAU_NEN_IOS, 0.70, tron=True).save(
            thu_muc / "ic_launcher_round.png", optimize=True
        )

        # Adaptive (API >= 26): lớp trước trong suốt, thu vừa vùng an toàn.
        _ve_trong_vung_an_toan(co_adaptive, MAU_CHINH, AN_TOAN).save(
            thu_muc / "ic_launcher_foreground.png", optimize=True
        )
        # Lớp đơn sắc: hệ tô màu theo chủ đề người dùng chọn, nên vẽ đen đặc.
        _ve_trong_vung_an_toan(co_adaptive, "#000000", AN_TOAN).save(
            thu_muc / "ic_launcher_monochrome.png", optimize=True
        )

        da_ghi += [
            thu_muc / ten
            for ten in (
                "ic_launcher.png",
                "ic_launcher_round.png",
                "ic_launcher_foreground.png",
                "ic_launcher_monochrome.png",
            )
        ]

    anydpi = res / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    for ten in ("ic_launcher.xml", "ic_launcher_round.xml"):
        (anydpi / ten).write_text(XML_ADAPTIVE, encoding="utf-8")
        da_ghi.append(anydpi / ten)

    values = res / "values"
    values.mkdir(parents=True, exist_ok=True)
    (values / "ic_launcher_background.xml").write_text(
        XML_MAU_NEN.format(mau=MAU_NEN_IOS), encoding="utf-8"
    )
    da_ghi.append(values / "ic_launcher_background.xml")

    return da_ghi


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

    res = GOC / "apps" / "mobile" / "android" / "app" / "src" / "main" / "res"
    icon_android = sinh_icon_android(res) if res.is_dir() else []

    for tep in (
        brand / "dau-hieu-tsulich.svg",
        brand / "dau-hieu-tsulich-1024.png",
        web / "favicon.svg",
        web / "favicon.ico",
        web / "favicon-96x96.png",
        web / "apple-touch-icon.png",
    ):
        print(f"Đã ghi {tep.relative_to(GOC)} ({tep.stat().st_size // 1024} KB)")

    if icon_android:
        print(f"Đã ghi {len(icon_android)} tệp icon Android trong {res.relative_to(GOC)}")
    else:
        print("Bỏ qua icon Android: không thấy thư mục res/ của app")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
