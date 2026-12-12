#!/usr/bin/env python3
"""check-brand-assets.py - cổng kiểm bộ tài sản nhận diện bắt buộc của website.

`BRAND_ASSETS.md` mục 12.1 liệt kê những tệp mà **không sản phẩm nào được phát
hành khi còn thiếu**; mục 12.2 đòi CI chặn khi thiếu. Bản kiểm mẫu trong bộ quy
ước chỉ dò tên tệp, nên nó vẫn xanh với một `favicon.ico` là ảnh 256 đổi đuôi -
đúng thứ mục 6 và mục 7 cấm. Cổng này đọc thẳng phần đầu tệp để trả lời ba câu:

1. Tệp có đủ không?
2. `favicon.ico` có đúng là tệp **nhiều lớp** 16/24/32/48/64/128/256 không?
3. Các tệp PNG có đúng cỡ đã khai không?

Chỉ dùng thư viện chuẩn: cổng này chạy trên runner sạch, không cài gì thêm.

    python3 -I scripts/check-brand-assets.py

Thoát 0 nếu đạt, 1 nếu thiếu hoặc sai.
"""

from __future__ import annotations

import pathlib
import struct
import sys

GOC = pathlib.Path(__file__).resolve().parents[1]
WEB = GOC / "apps" / "web" / "public"
BRAND = GOC / "assets" / "brand"

#: Cỡ `MUST` có trong favicon.ico (`BRAND_ASSETS.md` mục 6).
CO_ICO = {16, 24, 32, 48, 64, 128, 256}

#: Tệp PNG bắt buộc và cỡ của nó.
PNG_BAT_BUOC = {
    WEB / "favicon-96x96.png": (96, 96),
    WEB / "apple-touch-icon.png": (180, 180),
    WEB / "og-image.png": (1200, 630),
    BRAND / "dau-hieu-tsulich-1024.png": (1024, 1024),
}

#: Tệp SVG bắt buộc.
SVG_BAT_BUOC = [WEB / "favicon.svg", BRAND / "dau-hieu-tsulich.svg"]

#: Icon app Android: mật độ -> (cỡ icon legacy, cỡ lớp adaptive 108dp).
RES = GOC / "apps" / "mobile" / "android" / "app" / "src" / "main" / "res"
MAT_DO_ANDROID = {
    "mdpi": (48, 108),
    "hdpi": (72, 162),
    "xhdpi": (96, 216),
    "xxhdpi": (144, 324),
    "xxxhdpi": (192, 432),
}

#: Ảnh bắt buộc của hồ sơ Google Play (`PRODUCT_POLICY.md` mục 5).
PLAY = GOC / "assets" / "store" / "play"
PNG_PLAY = {
    PLAY / "anh-noi-bat-1024x500.png": (1024, 500),
    PLAY / "icon-512.png": (512, 512),
}


def co_png(duong_dan: pathlib.Path) -> tuple[int, int]:
    """Đọc chiều rộng và cao từ khối IHDR, không cần Pillow."""
    du_lieu = duong_dan.read_bytes()[:24]
    if du_lieu[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError("không phải tệp PNG")
    return struct.unpack(">II", du_lieu[16:24])


def co_trong_ico(duong_dan: pathlib.Path) -> set[int]:
    """Danh sách cỡ có trong tệp .ico (0 trong bảng nghĩa là 256)."""
    du_lieu = duong_dan.read_bytes()
    du_tru, loai, so_anh = struct.unpack("<HHH", du_lieu[:6])
    if du_tru != 0 or loai != 1:
        raise ValueError("phần đầu không phải định dạng ICO")
    ket_qua: set[int] = set()
    for i in range(so_anh):
        moc = 6 + i * 16
        rong, cao = du_lieu[moc], du_lieu[moc + 1]
        ket_qua.add(rong or 256)
        if (cao or 256) != (rong or 256):
            raise ValueError(f"lớp {i} không vuông ({rong}x{cao})")
    return ket_qua


def main() -> int:
    loi: list[str] = []

    ico = WEB / "favicon.ico"
    if not ico.is_file():
        loi.append(f"thiếu {ico.relative_to(GOC)} (BRAND_ASSETS.md mục 12.1)")
    else:
        try:
            co = co_trong_ico(ico)
            thieu = CO_ICO - co
            if thieu:
                loi.append(
                    f"{ico.relative_to(GOC)} thiếu lớp {sorted(thieu)} - "
                    "mục 6 đòi tệp nhiều lớp 16/24/32/48/64/128/256, "
                    "không phải một ảnh 256 đổi đuôi"
                )
        except (ValueError, struct.error) as sai:
            loi.append(f"{ico.relative_to(GOC)}: {sai}")

    for tep, mong_doi in PNG_BAT_BUOC.items():
        if not tep.is_file():
            loi.append(f"thiếu {tep.relative_to(GOC)} (BRAND_ASSETS.md mục 12.1)")
            continue
        try:
            thuc_te = co_png(tep)
        except (ValueError, struct.error) as sai:
            loi.append(f"{tep.relative_to(GOC)}: {sai}")
            continue
        if thuc_te != mong_doi:
            loi.append(
                f"{tep.relative_to(GOC)} là {thuc_te[0]}x{thuc_te[1]}, "
                f"phải là {mong_doi[0]}x{mong_doi[1]}"
            )

    for tep in SVG_BAT_BUOC:
        if not tep.is_file():
            loi.append(f"thiếu {tep.relative_to(GOC)}")
            continue
        noi_dung = tep.read_text(encoding="utf-8")
        if "<svg" not in noi_dung:
            loi.append(f"{tep.relative_to(GOC)} không phải SVG")
        if "<text" in noi_dung or "<tspan" in noi_dung:
            loi.append(
                f"{tep.relative_to(GOC)} có chữ vẽ trong logo "
                "(BRAND_ASSETS.md mục 15.1): tên sản phẩm đặt cạnh logo bằng chữ giao diện"
            )

    # Icon app Android: đủ bốn tệp ở cả năm mật độ, đúng cỡ, kèm khai adaptive.
    if RES.is_dir():
        for ten_mat_do, (co_legacy, co_adaptive) in MAT_DO_ANDROID.items():
            thu_muc = RES / f"mipmap-{ten_mat_do}"
            mong_doi = {
                "ic_launcher.png": co_legacy,
                "ic_launcher_round.png": co_legacy,
                "ic_launcher_foreground.png": co_adaptive,
                "ic_launcher_monochrome.png": co_adaptive,
            }
            for ten, canh in mong_doi.items():
                tep = thu_muc / ten
                if not tep.is_file():
                    loi.append(f"thiếu {tep.relative_to(GOC)} - sinh lại bằng scripts/sinh-tai-san-nhan-dien.py")
                    continue
                try:
                    thuc_te = co_png(tep)
                except (ValueError, struct.error) as sai:
                    loi.append(f"{tep.relative_to(GOC)}: {sai}")
                    continue
                if thuc_te != (canh, canh):
                    loi.append(
                        f"{tep.relative_to(GOC)} là {thuc_te[0]}x{thuc_te[1]}, phải là {canh}x{canh}"
                    )

        for ten in ("ic_launcher.xml", "ic_launcher_round.xml"):
            tep = RES / "mipmap-anydpi-v26" / ten
            if not tep.is_file():
                loi.append(f"thiếu {tep.relative_to(GOC)} - không có khai adaptive icon")
                continue
            noi_dung = tep.read_text(encoding="utf-8")
            for the in ("<background", "<foreground", "<monochrome"):
                if the not in noi_dung:
                    loi.append(
                        f"{tep.relative_to(GOC)} thiếu {the}> - Android 13+ cần lớp monochrome "
                        "cho icon theo chủ đề"
                    )

    # Ảnh hồ sơ Google Play.
    for tep, mong_doi in PNG_PLAY.items():
        if not tep.is_file():
            loi.append(f"thiếu {tep.relative_to(GOC)} - sinh lại bằng scripts/sinh-anh-cua-hang.py")
            continue
        try:
            thuc_te = co_png(tep)
        except (ValueError, struct.error) as sai:
            loi.append(f"{tep.relative_to(GOC)}: {sai}")
            continue
        if thuc_te != mong_doi:
            loi.append(
                f"{tep.relative_to(GOC)} là {thuc_te[0]}x{thuc_te[1]}, "
                f"phải là {mong_doi[0]}x{mong_doi[1]}"
            )

    if loi:
        print(f"TRƯỢT tài sản nhận diện ({len(loi)} lỗi):", file=sys.stderr)
        for dong in loi:
            print(f"  - {dong}", file=sys.stderr)
        print(
            "\nSinh lại bằng: python3 scripts/sinh-tai-san-nhan-dien.py "
            "và python3 apps/web/scripts/sinh-og-image.py",
            file=sys.stderr,
        )
        return 1

    print(
        "ĐẠT: favicon.ico đủ 7 lớp; favicon-96x96 / apple-touch-icon / og-image / bản gốc 1024 "
        "đúng cỡ; hai tệp SVG không có chữ; 20 tệp icon Android đủ 5 mật độ kèm khai adaptive "
        "có lớp monochrome; hai ảnh hồ sơ Google Play đúng cỡ."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
