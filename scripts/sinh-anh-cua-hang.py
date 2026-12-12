#!/usr/bin/env python3
"""sinh-anh-cua-hang.py - sinh ảnh bắt buộc của hồ sơ Google Play.

`PRODUCT_POLICY.md` mục 5 đòi dùng **lại cùng bộ ảnh** của website cho hồ sơ cửa
hàng và lưu nguồn ở `assets/store/`. Google Play đòi thêm hai thứ mà website
không có:

| Tệp | Cỡ | Google Play đòi |
| --- | --- | --- |
| `assets/store/play/anh-noi-bat-1024x500.png` | 1024x500 | ảnh nổi bật (feature graphic), `MUST` có |
| `assets/store/play/icon-512.png` | 512x512 | icon hồ sơ, nền đặc, không trong suốt |

Ảnh chụp điện thoại lấy thẳng từ `assets/store/android/` (tối thiểu 2 tấm) -
không sinh lại ở đây để khỏi có hai bản khác nhau của cùng một ảnh.

Dấu hiệu nạp từ `scripts/sinh-tai-san-nhan-dien.py`: một bản gốc, mọi nơi dùng
chung (`BRAND_ASSETS.md` mục 7).

    python3 scripts/sinh-anh-cua-hang.py
"""

from __future__ import annotations

import importlib.util
import pathlib
import sys

try:
    from PIL import Image, ImageDraw, ImageFont
except ImportError:  # pragma: no cover - lỗi môi trường
    sys.exit("Cần Pillow: python3 -m pip install --user Pillow")

GOC = pathlib.Path(__file__).resolve().parent.parent
DICH = GOC / "assets" / "store" / "play"
ANH_CHUP = GOC / "assets" / "store" / "android"

NEN = "#0F1114"
CHU_CHINH = "#EDEDED"
CHU_PHU = "#B4B4B4"
NHAN = "#FF8A7E"  # đỏ Tết trên nền tối, xem apps/web/src/styles/global.css
NEN_ICON = "#FFFFFF"
DO_TET = "#B3261E"

PHONG = {
    "ten": ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 76),
    "tagline": ("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 34),
    "mo_ta": ("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 24),
}


def nap_dau_hieu(co: int, mau: str):
    """Nạp hàm vẽ dấu hiệu từ script sinh tài sản nhận diện (tên tệp có gạch ngang)."""
    duong_dan = GOC / "scripts" / "sinh-tai-san-nhan-dien.py"
    dac_ta = importlib.util.spec_from_file_location("sinh_tai_san_nhan_dien", duong_dan)
    if dac_ta is None or dac_ta.loader is None:
        sys.exit(f"Không nạp được {duong_dan}")
    mo_dun = importlib.util.module_from_spec(dac_ta)
    dac_ta.loader.exec_module(mo_dun)
    return mo_dun._ve(co, mau)


def nap_phong() -> dict[str, "ImageFont.FreeTypeFont"]:
    ket_qua = {}
    for ten, (duong_dan, co) in PHONG.items():
        try:
            ket_qua[ten] = ImageFont.truetype(duong_dan, co)
        except OSError:
            sys.exit(f"Không thấy phông {duong_dan} - cài gói fonts-dejavu-core")
    return ket_qua


def ve_anh_noi_bat() -> "Image.Image":
    """Ảnh nổi bật 1024x500: tên, câu mô tả, dấu hiệu, một ảnh chụp thu nhỏ.

    Google Play cắt ảnh này ở nhiều tỉ lệ khác nhau tuỳ chỗ hiển thị, nên mọi
    chữ nằm trong vùng an toàn giữa ảnh, không sát mép.
    """
    rong, cao = 1024, 500
    anh = Image.new("RGBA", (rong, cao), NEN)
    but = ImageDraw.Draw(anh)
    phong = nap_phong()

    # Hoạ tiết chữ ký: vòng đồng tâm, giống website.
    for ban_kinh in (260, 330, 400):
        but.ellipse((820 - ban_kinh, 120 - ban_kinh, 820 + ban_kinh, 120 + ban_kinh),
                    outline="#5A1F1A", width=2)

    anh.alpha_composite(nap_dau_hieu(96, NHAN), (72, 60))
    but.text((188, 72), "TsuLich", font=phong["ten"], fill=CHU_CHINH)
    but.text((72, 196), "Lịch âm dương Việt Nam", font=phong["tagline"], fill=NHAN)
    # Mọi dòng chữ `MUST` kết thúc trước x = 740: từ đó trở đi là chỗ của ảnh
    # chụp. Chữ chồng lên ảnh là lỗi hay gặp nhất của ảnh nổi bật.
    for i, dong in enumerate(
        (
            "Đổi ngày 1900-2100 · can chi · tiết khí",
            "Ngày lễ Việt Nam · giờ hoàng đạo",
            "Tính ngay trong máy bạn, không tài khoản",
        )
    ):
        but.text((72, 258 + i * 40), dong, font=phong["mo_ta"], fill=CHU_PHU)
    but.text((72, 400), "Xem được khi không có mạng", font=phong["mo_ta"], fill=CHU_CHINH)
    but.rectangle((72, 440, 268, 444), fill=NHAN)

    # Một ảnh chụp thật, đặt nghiêng về mép phải nhưng không chạm mép.
    nguon = ANH_CHUP / "toi-2-lich-thang.png"
    if nguon.is_file():
        chup = Image.open(nguon).convert("RGB")
        cao_chup = 420
        chup = chup.resize((round(chup.width * cao_chup / chup.height), cao_chup), Image.LANCZOS)
        khung = Image.new("RGBA", (chup.width + 16, chup.height + 16), "#2C323C")
        khung.paste(chup, (8, 8))
        anh.alpha_composite(khung, (772, 40))

    return anh


def ve_icon_512() -> "Image.Image":
    """Icon hồ sơ 512x512, nền đặc (Google Play không nhận ảnh trong suốt)."""
    anh = Image.new("RGBA", (512, 512), NEN_ICON)
    anh.alpha_composite(nap_dau_hieu(400, DO_TET), (56, 56))
    return anh


def main() -> int:
    DICH.mkdir(parents=True, exist_ok=True)

    ve_anh_noi_bat().convert("RGB").save(DICH / "anh-noi-bat-1024x500.png", optimize=True)
    ve_icon_512().convert("RGB").save(DICH / "icon-512.png", optimize=True)

    so_anh_chup = len(list(ANH_CHUP.glob("sang-*.png")))
    for tep in sorted(DICH.glob("*.png")):
        print(f"Đã ghi {tep.relative_to(GOC)} ({tep.stat().st_size // 1024} KB)")
    print(f"Ảnh chụp điện thoại dùng lại từ {ANH_CHUP.relative_to(GOC)}: {so_anh_chup} tấm nền sáng "
          "(Google Play đòi tối thiểu 2)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
