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

GIỚI HẠN, khai thẳng ra vì một giàn thử giấu giới hạn là một giàn thử nói dối:

- **Không thấy `--fail-with-body`.** Mã thoát của `curl` ở đây do kịch bản
  quyết, nên bỏ cờ đó đi giàn thử vẫn xanh. Ca nguy hiểm mà cờ đó bỏ lọt
  (HTTP 200 kèm `"success": false`) thì `phong_bi_ok` chặn, và CÓ ca canh
  `phong_bi_ok` ở cả hai điểm gọi.
- **Không thấy phần Cloudflare thật làm gì với yêu cầu.** Nó soi được bước gửi
  đi cái gì, không soi được API trả lời có đúng không.
- **Không thấy thứ tự thời gian thật.** Mọi lượt gọi trả lời tức thì, nên ca
  "chứng thư đang cấp, trang trả 522 vài phút" không dựng lại được.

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

MOC_HONG = "GIAN-THU-HONG:"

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

MOC_HONG = "GIAN-THU-HONG:"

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
than_gui = ""
args = sys.argv[1:]
k = 0
while k < len(args):
    a = args[k]
    if a == "-X":
        phuong_thuc = args[k + 1]
        k += 2
    elif a == "--data":
        than_gui = args[k + 1]
        k += 2
    elif a in ("-H", "--max-time", "-K"):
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

# Thân gửi đi được ghi riêng để giàn thử soi được. Không có nó thì mọi đột
# biến vào THÂN yêu cầu (tên con thay FQDN, bỏ ttl) đều trượt qua: bản giả
# chỉ nhìn phương thức và URL, mà hai thứ đó không đổi.
if than_gui:
    with open(os.environ["THAN_GUI"], "a", encoding="utf-8") as f:
        f.write(f"{khoa} {than_gui}\n")

# Đếm lượt của ĐÚNG khoá này, không phải của endpoint.
luot = sum(1 for d in open(nhat_ky, encoding="utf-8") if d.strip() == khoa)

ds = kich_ban.get(khoa)
if ds is None:
    # In ra STDOUT chứ không phải stderr, và dùng một chuỗi mốc: giàn thử soi
    # chuỗi này để TRƯỢT ngay. Bản trước in ra stderr rồi thoát 99, mà mã thoát
    # khác 0 của curl lại đúng là thứ bước đang chờ đợi ở nhánh "curl hỏng" -
    # nên một kịch bản thiếu khoá hoá trang thành một ca xấu hợp lệ và ca vẫn
    # xanh. Đó là "con số 0 từ giàn thử sai" của MUST NOT 16.
    sys.stdout.write(f"{MOC_HONG} kịch bản thiếu khoá {khoa!r}\n")
    sys.exit(99)
if luot > len(ds):
    # Bản trước kẹp `min(luot, len(ds))` nên lượt gọi thừa lặng lẽ nhận lại thân
    # cuối. Một đột biến làm đổi SỐ LƯỢT GỌI sẽ trượt qua mà không ai biết.
    sys.stdout.write(f"{MOC_HONG} {khoa} gọi lượt {luot} mà kịch bản chỉ khai {len(ds)}\n")
    sys.exit(98)
tra = ds[luot - 1]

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
            # Hai thân, không phải ba: bước thoát sớm ở khối zone nên lượt
            # `bao_trang_thai` thứ hai không bao giờ chạy. Phép đối chiếu số
            # lượt gọi của giàn thử bắt được chỗ khai thừa này.
            "GET domains": [{"than": phong_bi([])}, {"than": mien("initializing")}],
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
        "tên miền active mà token không quyền zone: MUST NOT giục tạo bản ghi",
        # Đây là ĐÚNG cấu hình production ngày 14/12/2026 (tên miền đã active,
        # token chỉ có phạm vi Account Pages), và là đúng con bug mà PR #15 dọn:
        # bước giục tạo tay một bản ghi đã tồn tại và đang chạy, 365 lần mỗi
        # năm. Lượt rà độc lập chỉ ra mười một ca trước đó KHÔNG ca nào canh
        # nửa `huong_dan_cname` của PR #15, trong khi chú thích lại khai là có.
        {
            "GET domains": [{"than": mien("active")}] * 2,
            "GET zones": [HONG],
        },
        co=["đang ACTIVE: bản ghi DNS đã có và đã đúng"],
        khong=["::warning::", "loại   : CNAME"],
    ),
    ca(
        "bản ghi CNAME đúng đích nhưng proxy TẮT: vẫn là bản ghi sai",
        # MUST NOT 13: "có bản ghi trùng tên" khác "có bản ghi đúng" - phép đối
        # chiếu xét cả `type`, `content` VÀ `proxied`. Không ca nào có bản ghi
        # đúng nội dung mà sai `proxied` thì vế thứ ba bỏ đi cũng không ai biết.
        {
            "GET domains": [{"than": mien("pending")}] * 3,
            "GET zones": [{"than": ZONES_OK}],
            "GET dns_records": [{"than": ban_ghi("CNAME", f"{PROJECT}.pages.dev", proxied=False)}],
        },
        co=["ĐÃ CÓ bản ghi DNS nhưng KHÔNG đúng thứ cần"],
    ),
    ca(
        "lượt đọc bản ghi DNS trả result không phải mảng: bước MUST NOT chết",
        # MUST NOT 11: một ống `jq` trần ở đây từng làm ĐỎ cả bước với mã thoát
        # 5, và khối hướng dẫn CNAME không kịp in - tức mất đúng thứ người đọc
        # log cần. Thân "không phải mảng" trước đây chỉ được nạp cho GET
        # domains, chưa bao giờ cho dns_records.
        {
            "GET domains": [{"than": mien("pending")}] * 3,
            "GET zones": [{"than": ZONES_OK}],
            "GET dns_records": [{"than": '{"success": true, "result": "khong-phai-mang"}'}],
        },
        co=["loại   : CNAME"],
    ),
    ca(
        "bao_trang_thai nhận HTTP 200 kèm success:false: MUST NOT kết luận khong-thay",
        # MUST NOT 12 nói MỌI lượt gọi phải qua `phong_bi_ok`, nhưng chỉ hai
        # trong ba điểm gọi có ca canh. Thiếu nó ở đây thì `result: null` thành
        # `[]` và bước in "tên miền KHÔNG còn nằm trong danh sách của project"
        # dựa trên một phong bì LỖI - trạng thái nặng nhất, dựng từ hư không.
        {
            "GET domains": [
                {"than": mien("active")},
                {"ma": 0, "than": '{"success": false, "errors": [], "result": null}'},
                {"than": mien("active")},
            ],
            "GET zones": [{"than": ZONES_OK}],
            "GET dns_records": [{"than": CNAME_DUNG}],
        },
        co=["LƯU Ý: không đọc được trạng thái tên miền"],
        khong=["KHÔNG còn nằm trong danh sách"],
    ),
    ca(
        "bản ghi CNAME viết HOA và có dấu chấm cuối: vẫn là bản ghi ĐÚNG",
        # Phép đối chiếu có BỐN vế: `type`, tên đã chuẩn hoá, `content`, và
        # `proxied`. Ba vế kia đã có ca canh; vế chuẩn hoá
        # `ascii_downcase | rtrimstr(".")` là vế duy nhất còn trống, nên bỏ nó
        # đi mà giàn thử vẫn xanh - trong khi mã thì phát `::warning::` trên
        # một bản ghi HOÀN TOÀN ĐÚNG. Đúng họ cảnh báo sai mà PR này sinh ra
        # để diệt. Tên miền không phân biệt hoa thường, và dấu chấm cuối là
        # dạng FQDN tuyệt đối hợp lệ mà nhiều bảng điều khiển DNS trả về.
        {
            "GET domains": [{"than": mien("pending")}] * 3,
            "GET zones": [{"than": ZONES_OK}],
            "GET dns_records": [{"than": ban_ghi("CNAME", f"{PROJECT.upper()}.pages.dev.")}],
        },
        khong=["ĐÃ CÓ bản ghi DNS nhưng KHÔNG đúng"],
    ),
    ca(
        "project có tên miền KHÁC: MUST NOT nhận nhầm là tên miền của mình",
        # Hai phép `select(.name == $d)` là thứ duy nhất phân biệt "tên miền
        # CỦA TA đã gắn" với "project có một tên miền nào đó". Bỏ đi thì bước
        # vừa bỏ qua lượt gắn (tưởng đã gắn rồi) vừa đọc trạng thái của tên
        # miền người khác rồi in ra như của mình.
        {
            "GET domains": [{"than": phong_bi([{"name": "khac.tsumind.com", "status": "active"}])}] * 2,
            "POST domains": [{"than": phong_bi({"name": TEN_MIEN, "status": "initializing"})}],
            "GET zones": [HONG],
        },
        co=["Chưa gắn lich.tsumind.com vào project, gắn bây giờ.", "::warning::Chưa gắn xong"],
        khong=["đã gắn vào project, không gắn lại", "ĐẠT"],
    ),
    ca(
        "API zone trả zone KHÁC đứng đầu: MUST NOT tạo bản ghi trong zone người khác",
        # `select(.name == $z)` chứ không phải `.[0]`: tài liệu nói `name=` là
        # bí danh của `name.exact`, nhưng hỏng thì là tạo bản ghi DNS trong
        # zone của người khác. Rà độc lập PR #12 đo được ca đó.
        {
            "GET domains": [{"than": mien("pending")}] * 2,
            "GET zones": [{"than": phong_bi([{"id": "zone-nguoi-khac", "name": "khac.com"}])}],
        },
        co=["Không thấy zone tsumind.com trong phạm vi của token.", "::warning::Chưa gắn xong"],
        khong=["Thấy zone tsumind.com."],
    ),
    ca(
        "thân POST tạo bản ghi: FQDN đầy đủ và ttl 1",
        # Hai thứ này không hiện ra ở dòng log nào, nên không soi THÂN GỬI ĐI
        # thì mọi đột biến vào chúng đều trượt qua. `name` MUST là FQDN:
        # tài liệu Create DNS Record ghi trường này là "complete DNS record
        # name, including the zone name". `ttl: 1` là "tự động", và là giá trị
        # DUY NHẤT hợp lệ khi `proxied: true`.
        {
            "GET domains": [{"than": mien("pending")}] * 3,
            "GET zones": [{"than": ZONES_OK}],
            "GET dns_records": [{"than": phong_bi([])}],
            "POST dns_records": [
                {"than": phong_bi({"type": "CNAME", "name": TEN_MIEN, "content": f"{PROJECT}.pages.dev"})}
            ],
        },
        gui=[f'"name":"{TEN_MIEN}"', '"ttl":1', '"proxied":true'],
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
            # Hai thân: bước thoát sớm sau khi phong_bi_ok chặn lượt đọc DNS.
            "GET domains": [{"than": mien("pending")}] * 2,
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
        (d / "than-gui.txt").write_text("", encoding="utf-8")

        # Môi trường TỐI THIỂU, `MUST NOT` bê cả `os.environ` sang: hôm nay job
        # `standards` không có secret nào, nhưng một `env:` thêm vào sau này sẽ
        # tự động lọt vào tiến trình con mà không ai để ý.
        moi = {
            "HOME": tmp,
            "LANG": os.environ.get("LANG", "C.UTF-8"),
        }
        moi.update(
            {
                "PATH": f"{d}:{os.environ['PATH']}",
                "KICH_BAN": str(d / "kich-ban.json"),
                "NHAT_KY": str(d / "nhat-ky.txt"),
                "THAN_GUI": str(d / "than-gui.txt"),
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
        nhat_ky = (d / "nhat-ky.txt").read_text(encoding="utf-8").split("\n")
        than_gui = (d / "than-gui.txt").read_text(encoding="utf-8")

    loi: list[str] = []

    # Kịch bản sai thì TRƯỢT ngay, `MUST NOT` để nó hoá trang thành một ca xấu
    # hợp lệ rồi vẫn xanh.
    if MOC_HONG in ra:
        for d_ in ra.split("\n"):
            if MOC_HONG in d_:
                loi.append(f"kịch bản sai: {d_.strip()}")

    # Số thân khai `MUST` khớp số lượt gọi thật. Khai thừa nghĩa là ai đó đang
    # đọc một con số không có thật về luồng chạy của bước.
    tieu: dict[str, int] = {}
    for d_ in nhat_ky:
        if d_.strip():
            tieu[d_.strip()] = tieu.get(d_.strip(), 0) + 1
    for khoa, ds in c["kich_ban"].items():
        if tieu.get(khoa, 0) != len(ds):
            loi.append(f"{khoa}: kịch bản khai {len(ds)} thân, bước gọi {tieu.get(khoa, 0)} lượt")

    # Bước này `MUST NOT` bao giờ làm đỏ lượt chạy, kể cả ở ca xấu nhất.
    if r.returncode != 0:
        loi.append(f"bước thoát {r.returncode}, mà bước này MUST luôn thoát 0")
    for mong in c.get("co", []):
        if mong not in ra:
            loi.append(f"thiếu dòng chứa: {mong!r}")
    for cam in c.get("khong", []):
        if cam in ra:
            loi.append(f"có dòng KHÔNG được có: {cam!r}")
    for mong in c.get("gui", []):
        if mong not in than_gui:
            loi.append(f"thân gửi đi thiếu: {mong!r} (thân thật: {than_gui.strip()!r})")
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
