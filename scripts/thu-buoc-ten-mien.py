#!/usr/bin/env python3
"""Giàn thử cho bước "Gắn tên miền và bảo đảm bản ghi DNS".

Bước đó **cố ý không bao giờ làm đỏ lượt chạy** (xem chú thích trong
`.github/workflows/trien-khai-web.yml`), nên `::warning::` là kênh báo hiệu
DUY NHẤT của nó. Một nhánh "im lặng" đặt sai chỗ sẽ dập cảnh báo cho những
trạng thái nặng mà **không ai thấy gì cả** - đã xảy ra thật ở bản đầu của
PR #16. Vì vậy mỗi lần đụng vào bước đó `MUST` dựng lại bảng chân trị đầy đủ,
và đây là chỗ bảng đó chạy được.

Cách làm: trích đúng đoạn `run:` của bước ra khỏi YAML, thay `curl` bằng một
bản giả có kịch bản, chạy bằng `bash`, rồi soi từng dòng ra.

Bản giả **MUST** tách theo CẢ endpoint LẪN phương thức. Trên đường tên miền
chưa gắn, endpoint `/domains` bị chạm **bốn** lượt (GET kiểm, POST gắn, rồi hai
lượt `bao_trang_thai`), nên một bản giả đếm theo URL mà không tách phương thức
sẽ lệch một bậc và trả nhầm thân cho nhầm lượt. Một con số 0 từ giàn thử sai
trông y hệt một con số 0 từ phép sửa đúng.

Chạy:  python3 -I scripts/thu-buoc-ten-mien.py
Thoát: 0 mọi ca đạt, 1 có ca trượt, 2 lỗi dùng.
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

GOC = Path(__file__).resolve().parent.parent
WORKFLOW = GOC / ".github" / "workflows" / "trien-khai-web.yml"
TEN_BUOC = "Gắn tên miền và bảo đảm bản ghi DNS"

TEN_MIEN = "lich.tsumind.com"
PROJECT = "lich-tsumind"
ZONE = "tsumind.com"
ZONE_ID = "zone-id-gia"


def trich_run(duong_dan: Path, ten_buoc: str) -> str:
    """Lấy nguyên văn khối `run:` của một bước, đã bỏ thụt lề.

    Đọc bằng tay thay vì bằng thư viện YAML: repo không có phụ thuộc Python
    nào, và thêm một gói chỉ để đọc một khối chữ là đổi lấy rủi ro chuỗi cung
    ứng mà không được gì.
    """
    dong = duong_dan.read_text(encoding="utf-8").split("\n")

    i = next(
        (k for k, d in enumerate(dong) if d.strip() == f"- name: {ten_buoc}"),
        None,
    )
    if i is None:
        raise SystemExit(f"LỖI: không thấy bước {ten_buoc!r} trong {duong_dan}")

    j = next(
        (k for k in range(i, len(dong)) if re.match(r"^\s+run: \|\s*$", dong[k])),
        None,
    )
    if j is None:
        raise SystemExit(f"LỖI: bước {ten_buoc!r} không có khối 'run: |'")

    le = len(dong[j]) - len(dong[j].lstrip())
    than: list[str] = []
    for d in dong[j + 1 :]:
        if d.strip() and (len(d) - len(d.lstrip())) <= le:
            break
        than.append(d[le + 2 :] if len(d) > le + 2 else "")
    return "\n".join(than)


CURL_GIA = r'''#!/usr/bin/env python3
"""curl giả: trả thân theo kịch bản, khoá theo (phương thức, endpoint, lượt)."""
import json, os, sys

kich_ban = json.load(open(os.environ["KICH_BAN"]))
nhat_ky = os.environ["NHAT_KY"]

# Đọc hết stdin: bước thật đẩy tệp cấu hình chứa token qua đó. Không đọc thì
# lệnh đầu ống nhận SIGPIPE và ca "lệnh đầu ống chết" lẫn vào kết quả.
try:
    sys.stdin.buffer.read()
except OSError:
    pass

phuong_thuc = "GET"
url = ""
args = sys.argv[1:]
k = 0
while k < len(args):
    a = args[k]
    if a == "-X":
        phuong_thuc = args[k + 1]
        k += 2
    elif a in ("-H", "--data", "--max-time", "-K"):
        k += 2
    elif a.startswith("-"):
        k += 1
    else:
        url = a
        k += 1

if "/pages/projects/" in url and url.rstrip("/").endswith("/domains"):
    diem = "domains"
elif "/zones?name=" in url:
    diem = "zones"
elif "/dns_records" in url:
    diem = "dns_records"
else:
    diem = "khac"

khoa = f"{phuong_thuc} {diem}"
with open(nhat_ky, "a", encoding="utf-8") as f:
    f.write(khoa + "\n")

# Đếm lượt của ĐÚNG khoá này, không phải của endpoint.
luot = sum(1 for d in open(nhat_ky, encoding="utf-8") if d.strip() == khoa)

ds = kich_ban.get(khoa)
if ds is None:
    sys.stderr.write(f"curl-gia: kịch bản thiếu khoá {khoa!r}\n")
    sys.exit(99)
tra = ds[min(luot, len(ds)) - 1]

sys.stdout.write(tra.get("than", ""))
sys.exit(tra.get("ma", 0))
'''


def phong_bi(ket_qua: object, thanh_cong: bool = True) -> str:
    return json.dumps(
        {"success": thanh_cong, "errors": [], "messages": [], "result": ket_qua}
    )


def mien(trang_thai: str) -> str:
    return phong_bi([{"name": TEN_MIEN, "status": trang_thai}])


def ban_ghi(loai: str, noi_dung: str, proxied: bool = True) -> str:
    return phong_bi(
        [{"type": loai, "name": TEN_MIEN, "content": noi_dung, "proxied": proxied}]
    )


ZONES_OK = phong_bi([{"id": ZONE_ID, "name": ZONE}])
CNAME_DUNG = ban_ghi("CNAME", f"{PROJECT}.pages.dev")
A_PROXIED = ban_ghi("A", "192.0.2.10")
HONG = {"ma": 22, "than": '{"success": false, "errors": [{"code": 10000, "message": "Authentication error"}]}'}


def ca(ten: str, kich_ban: dict[str, list[dict]], **mong_doi) -> dict:
    return {"ten": ten, "kich_ban": kich_ban, **mong_doi}


CAC_CA: list[dict] = [
    ca(
        "tên miền active, bản ghi CNAME đúng: ĐẠT và tuyệt đối không cảnh báo",
        {
            "GET domains": [{"than": mien("active")}] * 3,
            "GET zones": [{"than": ZONES_OK}],
            "GET dns_records": [{"than": CNAME_DUNG}],
        },
        co=["ĐẠT: https://lich.tsumind.com đã lên sóng."],
        khong=["::warning::", "ĐÃ CÓ bản ghi DNS nhưng KHÔNG đúng"],
    ),
    ca(
        "tên miền active, bản ghi A proxied: ghi chú chứ KHÔNG cảnh báo",
        # Lỗi có sẵn từ trước, `logs/STATE.md` mục 👤 điểm 9: bản ghi A proxied
        # cũng là cách hợp lệ để tên miền Pages lên active, nhưng phép đối chiếu
        # chỉ nhận CNAME nên bước vừa kêu "bản ghi sai" vừa in ĐẠT.
        {
            "GET domains": [{"than": mien("active")}] * 3,
            "GET zones": [{"than": ZONES_OK}],
            "GET dns_records": [{"than": A_PROXIED}],
        },
        co=[
            "ĐẠT: https://lich.tsumind.com đã lên sóng.",
            "cũng là cách hợp lệ để tên miền Pages lên active",
        ],
        khong=["::warning::"],
    ),
    ca(
        "tên miền pending, bản ghi CNAME trỏ project KHÁC: VẪN phải kêu bản ghi sai",
        # Ca này là thứ chặn phép sửa 1 đi quá tay. Nhánh im lặng mới chỉ được
        # dập cảnh báo khi `TT_HIEN = active`; bỏ điều kiện đó đi thì nó dập cho
        # MỌI trạng thái, tức đúng kiểu hỏng của dòng MUST NOT 15 ở phiếu
        # BG-TSQG3. Phép khẳng định `MUST` nhắm vào ĐÚNG dòng cảnh báo của nhánh
        # này, không nhắm vào `::warning::` chung: dòng `::warning::Chưa gắn
        # xong` ở cuối bước vẫn in ra dù có đột biến hay không, nên lấy nó làm
        # mốc thì giàn thử xanh cả hai phía và không chứng minh được gì.
        {
            "GET domains": [{"than": mien("pending")}] * 3,
            "GET zones": [{"than": ZONES_OK}],
            "GET dns_records": [{"than": ban_ghi("CNAME", "project-khac.pages.dev")}],
        },
        co=["ĐÃ CÓ bản ghi DNS nhưng KHÔNG đúng thứ cần"],
        khong=["cũng là cách hợp lệ để tên miền Pages lên active"],
    ),
    ca(
        "tên miền khong-thay, bản ghi A proxied: VẪN phải kêu bản ghi sai",
        # Cùng họ với ca trên nhưng ở trạng thái NẶNG hơn: tên miền đã rời khỏi
        # project. Bản ghi A proxied ở đây KHÔNG còn là chuyện bình thường, vì
        # không có gì xác nhận nó trỏ đúng chỗ nữa.
        {
            "GET domains": [{"than": mien("pending")}, {"than": phong_bi([])}, {"than": phong_bi([])}],
            "GET zones": [{"than": ZONES_OK}],
            "GET dns_records": [{"than": A_PROXIED}],
        },
        co=["ĐÃ CÓ bản ghi DNS nhưng KHÔNG đúng thứ cần", "KHÔNG còn nằm trong danh sách"],
        khong=["cũng là cách hợp lệ để tên miền Pages lên active"],
    ),
    ca(
        "tên miền chưa gắn, token không quyền zone: cảnh báo kèm hướng dẫn CNAME",
        {
            "GET domains": [{"than": phong_bi([])}, {"than": mien("initializing")}, {"than": mien("initializing")}],
            "POST domains": [{"than": phong_bi({"name": TEN_MIEN, "status": "initializing"})}],
            "GET zones": [HONG],
        },
        co=["::warning::Chưa gắn xong", "loại   : CNAME"],
    ),
    ca(
        "vừa tự tạo bản ghi, tên miền pending: im lặng có chủ đích",
        {
            "GET domains": [{"than": mien("pending")}] * 3,
            "GET zones": [{"than": ZONES_OK}],
            "GET dns_records": [{"than": phong_bi([])}],
            "POST dns_records": [
                {"than": phong_bi({"type": "CNAME", "name": TEN_MIEN, "content": f"{PROJECT}.pages.dev"})}
            ],
        },
        co=["Còn lại là chờ Cloudflare thấy nó và cấp chứng thư"],
        khong=["::warning::"],
    ),
    ca(
        "vừa tạo bản ghi nhưng tên miền khong-thay: VẪN phải cảnh báo",
        # Hồi quy của bản đầu PR #16: cờ DA_TAO khi đó dập cảnh báo cho MỌI
        # trạng thái khác active, gồm cả `khong-thay` và `error`.
        {
            "GET domains": [{"than": mien("pending")}, {"than": phong_bi([])}, {"than": phong_bi([])}],
            "GET zones": [{"than": ZONES_OK}],
            "GET dns_records": [{"than": phong_bi([])}],
            "POST dns_records": [{"than": phong_bi({"type": "CNAME", "name": TEN_MIEN})}],
        },
        co=["::warning::Chưa gắn xong", "KHÔNG còn nằm trong danh sách của project"],
    ),
    ca(
        "lượt đọc cuối hỏng sau khi đã thấy active: ĐẠT nhưng nói rõ là số liệu cũ",
        {
            "GET domains": [{"than": mien("active")}, {"than": mien("active")}, HONG],
            "GET zones": [{"than": ZONES_OK}],
            "GET dns_records": [{"than": CNAME_DUNG}],
        },
        co=["ĐẠT (theo lượt đọc trước)", "Lượt đọc cuối của bước này hỏng"],
        khong=["::warning::"],
    ),
    ca(
        "hai lượt đọc đều không bóc nổi JSON: MUST NOT gọi đó là một kết luận",
        {
            "GET domains": [{"than": phong_bi([])}, {"than": '{"success": true, "result": "khong-phai-mang"}'}, HONG],
            "POST domains": [{"than": phong_bi({"name": TEN_MIEN, "status": "initializing"})}],
            "GET zones": [{"than": ZONES_OK}],
            "GET dns_records": [{"than": phong_bi([])}],
            "POST dns_records": [{"than": phong_bi({"type": "CNAME", "name": TEN_MIEN})}],
        },
        co=["CHƯA có kết", "MUST NOT suy ra điều gì"],
        khong=["giữ nguyên kết luận của lượt đọc trước: khong-doc-duoc"],
    ),
    ca(
        "lượt đọc danh sách tên miền đầu tiên hỏng: cảnh báo, không đi tiếp",
        {"GET domains": [HONG]},
        co=["::warning::Không đọc được danh sách tên miền", "loại   : CNAME"],
    ),
    ca(
        "API trả HTTP 200 kèm success:false ở lượt đọc bản ghi DNS",
        # `--fail-with-body` chỉ bật từ HTTP 400, nên ca này đi lọt mã thoát 0.
        # `phong_bi_ok` là thứ chặn nó; không có nó thì bước GHI dựa trên một
        # lượt ĐỌC chưa bao giờ nhận được.
        {
            "GET domains": [{"than": mien("pending")}] * 3,
            "GET zones": [{"than": ZONES_OK}],
            "GET dns_records": [{"ma": 0, "than": '{"success": false, "errors": [], "result": null}'}],
        },
        co=["::warning::Không đọc được bản ghi DNS", "MUST NOT đi tiếp vào nhánh tạo"],
        khong=["đã tạo:"],
    ),
]


def chay_mot_ca(than_script: str, c: dict) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory() as tmp:
        d = Path(tmp)
        (d / "curl").write_text(CURL_GIA, encoding="utf-8")
        (d / "curl").chmod(0o755)
        (d / "kich-ban.json").write_text(json.dumps(c["kich_ban"]), encoding="utf-8")
        (d / "nhat-ky.txt").write_text("", encoding="utf-8")

        moi = dict(os.environ)
        moi.update(
            {
                "PATH": f"{d}:{os.environ['PATH']}",
                "KICH_BAN": str(d / "kich-ban.json"),
                "NHAT_KY": str(d / "nhat-ky.txt"),
                "CLOUDFLARE_API_TOKEN": "token-gia",
                "CLOUDFLARE_ACCOUNT_ID": "tai-khoan-gia",
                "TEN_MIEN": TEN_MIEN,
                "TEN_CON": "lich",
                "ZONE": ZONE,
                "PROJECT": PROJECT,
            }
        )

        r = subprocess.run(
            ["bash", "-e", "-c", than_script],
            capture_output=True,
            text=True,
            env=moi,
            cwd=tmp,
        )
        ra = r.stdout + r.stderr

    loi: list[str] = []
    # Bước này `MUST NOT` bao giờ làm đỏ lượt chạy, kể cả ở ca xấu nhất.
    if r.returncode != 0:
        loi.append(f"bước thoát {r.returncode}, mà bước này MUST luôn thoát 0")
    for mong in c.get("co", []):
        if mong not in ra:
            loi.append(f"thiếu dòng chứa: {mong!r}")
    for cam in c.get("khong", []):
        if cam in ra:
            loi.append(f"có dòng KHÔNG được có: {cam!r}")
    return (not loi), "\n".join(f"      {x}" for x in loi) + ("\n" + ra if loi else "")


def main() -> int:
    than = trich_run(WORKFLOW, TEN_BUOC)
    truot = 0
    for c in CAC_CA:
        dat, chi_tiet = chay_mot_ca(than, c)
        print(f"{'ĐẠT ' if dat else 'TRƯỢT'} {c['ten']}")
        if not dat:
            truot += 1
            print(chi_tiet)

    print(f"\n{len(CAC_CA)} ca, {truot} trượt.")
    return 1 if truot else 0


if __name__ == "__main__":
    sys.exit(main())
