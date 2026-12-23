#!/usr/bin/env python3
"""Sinh các tệp giấy phép cho màn "Giấy phép thư viện" của app.

Flutter tự gom giấy phép của gói Dart, nhưng không biết gì về thư viện Rust,
thư viện Android do Gradle kéo về, và chính TsuLich.

    python3 scripts/sinh-giay-phep-app.py           # ghi tệp
    python3 scripts/sinh-giay-phep-app.py --check   # đỏ nếu tệp đã cũ

Tệp ra: mỗi mục là một dòng tên crate (cách nhau bằng ", "), dòng trống, rồi
văn bản giấy phép; các mục cách nhau bằng dòng 80 dấu gạch. Các crate cùng một
văn bản được gộp chung.
"""
import json
import pathlib
import subprocess
import sys

GOC = pathlib.Path(__file__).resolve().parent.parent
RA = GOC / "apps/mobile/assets/giay-phep"
NGUON = GOC / "scripts/giay-phep"
GOI = "tsulich_ffi"
DICH = ("aarch64-linux-android", "armv7-linux-androideabi", "x86_64-linux-android")
NGAN = "\n" + "-" * 80 + "\n"

# Thư viện Android của bản release, theo `./gradlew :app:dependencies --configuration
# releaseRuntimeClasspath` ngày 23/12/2026. Thêm plugin Flutter thì chạy lại lệnh đó.
ANDROID = (
    ("AndroidX", "Kotlin", "kotlinx.coroutines", "kotlinx.serialization", "JetBrains annotations",
     "Okio", "ReLinker", "Guava ListenableFuture", "JSpecify"), "Apache-2.0.txt"), (
    ("Protocol Buffers (AndroidX DataStore)",), "protobuf-BSD-3-Clause.txt")

MIT = """Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated
documentation files (the "Software"), to deal in the Software without restriction, including without limitation the
rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit
persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the
Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE
WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR
COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR
OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE."""


# Ghi công của gói không kèm văn bản, lấy ở kho gốc.
CHU = {
    "flutter_rust_bridge": "2021 fzyzcjy",
    "flutter_rust_bridge_macros": "2021 fzyzcjy",
}


def crate_trong_app():
    """Mọi crate ngoài repo mà lõi của app phụ thuộc, gộp ba kiến trúc."""
    tim = {}
    for dich in DICH:
        d = json.loads(subprocess.check_output(
            ["cargo", "metadata", "--format-version", "1", "--locked", "--filter-platform", dich], cwd=GOC))
        nut = {n["id"]: n for n in d["resolve"]["nodes"]}
        goi = {p["id"]: p for p in d["packages"]}
        cho = [i for i, p in goi.items() if p["name"] == GOI]
        da = set()
        while cho:
            i = cho.pop()
            if i in da:
                continue
            da.add(i)
            # `kind` rỗng là phụ thuộc thường; bỏ `dev` và `build`.
            cho += [c["pkg"] for c in nut[i]["deps"] if any(k["kind"] is None for k in c["dep_kinds"])]
        tim.update({i: goi[i] for i in da if goi[i]["source"]})
    return sorted(tim.values(), key=lambda p: (p["name"], p["version"]))


def van_ban(p):
    """Văn bản giấy phép và NOTICE đi kèm crate. Cho chọn thì lấy MIT."""
    thu_muc = pathlib.Path(p["manifest_path"]).parent
    tep = sorted(t for t in thu_muc.iterdir() if t.is_file()
                 and t.name.upper().startswith(("LICENSE", "LICENCE", "COPYING", "COPYRIGHT", "NOTICE", "UNLICENSE")))
    khai = p["license"] or ""
    if "MIT" in khai and " AND " not in khai:
        mit = [t for t in tep if "MIT" in t.name.upper()]
        if mit:
            tep = mit + [t for t in tep if t.name.upper().startswith(("NOTICE", "COPYRIGHT"))]
    if not tep:
        return None
    return "\n\n".join(t.read_text(encoding="utf-8").replace("\r\n", "\n").strip() for t in tep)


def sinh_rust():
    # Thư viện chuẩn được liên kết tĩnh vào lõi nhưng không phải crate trong Cargo.lock.
    nhom = {f"MIT License\n\nCopyright (c) The Rust Project Contributors\n\n{MIT}": ["Rust standard library"]}
    thieu = []
    for p in crate_trong_app():
        chu = van_ban(p)
        if chu is None:
            if "MIT" not in (p["license"] or ""):
                sys.exit(f"ĐỎ: {p['name']} ({p['license']}) không kèm văn bản giấy phép - thêm tay.")
            thieu.append(p["name"])
            chu = f"MIT License\n\nCopyright (c) {CHU.get(p['name']) or ', '.join(p['authors']) or 'các tác giả ' + p['name']}\n\n{MIT}"
        # `giay_phep.dart` tách mục theo dòng ngăn này.
        if NGAN in chu:
            sys.exit(f"ĐỎ: văn bản của {p['name']} chứa dòng ngăn mục - đổi NGAN ở cả hai nơi.")
        nhom.setdefault(chu, []).append(p["name"])
    if thieu:
        print("LƯU Ý: gói không kèm văn bản, dùng mẫu MIT và tên tác giả khai báo: " + ", ".join(thieu), file=sys.stderr)
    return NGAN.join(", ".join(dict.fromkeys(ten)) + "\n\n" + chu for chu, ten in nhom.items()) + "\n"


def doc(tep):
    return tep.read_text(encoding="utf-8").strip()


TEP = {
    "rust.txt": sinh_rust(),
    "android.txt": NGAN.join(", ".join(ten) + "\n\n" + doc(NGUON / tep) for ten, tep in ANDROID) + "\n",
    "tsulich.txt": "TsuLich\n\n" + doc(GOC / "NOTICE") + "\n\n" + doc(GOC / "LICENSE") + "\n",
}
if "--check" in sys.argv[1:]:
    cu = [t for t, chu in TEP.items() if not (RA / t).exists() or (RA / t).read_text(encoding="utf-8") != chu]
    if cu:
        sys.exit(f"ĐỎ: tệp giấy phép đã cũ ({', '.join(cu)}) - chạy lại python3 scripts/sinh-giay-phep-app.py")
    print("ĐẠT: tệp giấy phép của app khớp Cargo.lock, NOTICE và LICENSE.")
else:
    RA.mkdir(parents=True, exist_ok=True)
    for t, chu in TEP.items():
        (RA / t).write_text(chu, encoding="utf-8")
        print(f"Đã ghi {t}: {chu.count(NGAN) + 1} mục, {len(chu) // 1024} KB")
