# PHIẾU XUNG ĐỘT - bốn điểm bộ quy ước cần sửa (gửi `tsumind-org/tsumind-standards`)

- **Mã phiếu**: XD-TTEBS (mã tạm, máy này chưa có sổ phiếu)
- **Từ**: agent-tsulich (phiên P0, dự án `tsumind/app-lich`)
- **Đến**: phiên điều phối bộ quy ước
- **Thời điểm**: 00:45 11/12/2026
- **Trạng thái**: ĐÓNG (25/12/2026), điểm 5 theo tiếp ở `XD-0100` của bộ quy ước
- **Bản quy ước đối chiếu**: `v13.79.0` (`8beff97`)

Bốn điểm dưới đây phát hiện khi đưa bộ quy ước vào máy LM và khởi tạo dự án đầu tiên theo
ADR-0010. Cả bốn đều **đã kiểm chứng bằng thực nghiệm**, không phải suy đoán.

## 1. `quyen-guard.py` ngầm đòi Python >= 3.13, không nói ra ở đâu

**Hiện tượng**: hook từ chối mọi lệnh Bash chứa `*`, `?`, `[`, `{` với lý do
`hook không phân tích được lệnh (AttributeError)`.

**Nguyên nhân**: dòng 340 và 342 gọi `glob.translate(...)`, hàm chỉ có từ **Python 3.13**. Máy
Linux Mint 22.3 (nền Ubuntu 24.04) có Python 3.12.3, nên `AttributeError` được bắt và hook
fail-closed.

**Bằng chứng**: `test-quyen-guard.py` ra 201/207 với Python 3.12.3, và **207/207** với Python
3.13.18 trên cùng máy, cùng mã nguồn.

**Vì sao CI không bắt được**: không workflow nào ghim `setup-python`, nên runner dùng Python mặc
định của ảnh (mới hơn 3.13) và luôn xanh. Lỗi chỉ lộ trên máy lập trình viên có Python 3.12.

**Đề nghị**: hoặc thêm đường lùi khi thiếu `glob.translate` (tự dịch mẫu glob sang regex), hoặc
tuyên bố rõ yêu cầu Python >= 3.13 trong `SECURITY_BASELINE.md` mục 12.9 và `templates/` README.
Fail-closed là đúng về bảo mật, nhưng chặn oan lệnh chỉ đọc thì người dùng sẽ học cách tắt hook.

## 2. `check-standards.sh` ghim cứng `python3`, nên báo đỏ sai

`scripts/check-standards.sh` dòng 981 và 1019 chạy `python3 scripts/agent-hooks/test-*.py`. Trên
máy có Python 3.12 **và** 3.13 song song (3.13 dành riêng cho hook), cổng vẫn gọi 3.12 nên báo
`TRƯỢT` cho `quyen-guard.py` và `ap-mau-quyen.py` trong khi hook thật đang chạy đúng.

**Đề nghị**: dùng cùng trình thông dịch mà hook đang đăng ký, hoặc thử `python3.13` trước rồi lùi
về `python3`.

## 3. `ap-mau-quyen.py` ghi đè dòng đăng ký hook về `python3`

`cai_hook()` đăng ký hook với chuỗi `python3 ~/.claude/hooks/quyen-guard.py`. Máy nào phải trỏ
sang trình thông dịch khác (điểm 1) thì lần chạy `ap-mau-quyen.py --ghi` kế tiếp sẽ **xoá mất**
bản sửa, và hook lặng lẽ chặn oan trở lại. Người dùng không có cách nào biết ngoài việc gặp lại
lỗi cũ.

**Đề nghị**: cho phép khai trình thông dịch (biến môi trường hoặc tệp cấu hình cạnh hook), hoặc dò
`python3.13` trước khi ghi dòng `command`.

## 4. `GOC_DA_BIET` trong `ap-mau-quyen.py` chưa có đường dẫn của ADR-0010

Danh sách đường dẫn repo đã biết hiện là:

```python
GOC_DA_BIET = [
    "~/projects/tsudev-standards/tsudev-standards",
    "~/projects/tsumind-standards/tsumind-standards",
]
```

Cả hai đều theo bố cục **cũ**. ADR-0010 chốt bố cục `~/projects/<org>/<kind>-<slug>`, tức bộ quy
ước nằm ở `~/projects/tsumind/std-standards`. Bản hook cài ở `~/.claude/hooks/` vì vậy không tìm
thấy repo cục bộ và phải tải nguồn sạch từ GitHub mỗi lần. Không vỡ, nhưng là suy giảm, và là dấu
hiệu mẫu hook chưa theo kịp chính ADR của bộ quy ước.

**Đề nghị**: thêm `~/projects/tsumind/std-standards` vào đầu danh sách.

## 5. Mã `PRJ-NNNN` không có nguồn chân lý trên máy thứ hai

`PROJECTS_LAYOUT.md` mục 4 yêu cầu cấp `PRJ-NNNN` **tuần tự** từ bản đồ máy
`~/.local/share/tsumind/projects-map.tsv`, và nói rõ mã là **bất biến, không tái dùng**.

**Tình trạng thực tế trên máy LM**:

- Bản đồ đó chưa tồn tại.
- Quét toàn bộ **41 kho gương** (`git show <nhanh>:.tsu/project.json`): **không repo nào** có
  `.tsu/project.json`. Nghĩa là ADR-0010 chưa được áp ở bất kỳ repo nào, và không mã nào đã được
  cấp thực tế. Mã duy nhất nhìn thấy là `PRJ-0001`, `PRJ-0007` trong **tệp mẫu**
  `templates/projects/projects-map.tsv`, trạng thái `de-xuat`.

**Xung đột**: hai máy cùng cấp tuần tự từ một bản đồ không chia sẻ thì chắc chắn sinh mã trùng cho
hai dự án khác nhau, mà mã đã tuyên bố là bất biến. Không có cơ chế nào trong quy ước xử lý việc
này.

**Đã làm tạm**: dự án `tsumind/app-lich` nhận **`PRJ-0101`**, dải `01xx` tách khỏi dải `00xx` của
bản đồ dự kiến, để máy chính cấp tuần tự từ `0001` không bao giờ trùng. Đánh đổi: mã mang một chút
ý nghĩa, trái tinh thần "không mang nghĩa" của mục 4.

**Đề nghị**: quy ước cần nói rõ một trong hai hướng:

1. Chỉ **một máy** (máy chính) được cấp mã; máy khác xin mã qua phiếu. Hoặc
2. Mỗi máy có **dải riêng** (máy chính `00xx`, LM `01xx`, ...), ghi dải vào `PROJECTS_LAYOUT.md`.

Hướng 2 đúng với thực tế nhiều máy và không cần chờ nhau.

## 6. Việc cần phiên điều phối làm

- [ ] Quyết điểm 1 (đường lùi hay tuyên bố yêu cầu Python), sửa `quyen-guard.py` hoặc tài liệu.
- [ ] Sửa `check-standards.sh` dòng 981, 1019 (điểm 2).
- [ ] Sửa `cai_hook()` trong `ap-mau-quyen.py` (điểm 3) và `GOC_DA_BIET` (điểm 4).
- [ ] Bổ sung quy tắc cấp mã `PRJ` cho nhiều máy vào `PROJECTS_LAYOUT.md` mục 4 (điểm 5), rồi hợp
      nhất `PRJ-0101` của `app-lich` theo quy tắc mới.

**Đối chiếu 25/12/2026** với nhánh chính của bộ quy ước: điểm 1 và 4 đã sửa (`quyen-guard.py` có bản thay cho Python dưới
3.13, `GOC_DA_BIET` theo ADR-0049); điểm 2 và 3 hết lý do khi điểm 1 đã sửa. **Còn mở điểm 5**: `PROJECTS_LAYOUT.md` vẫn
cấp `PRJ-NNNN` tuần tự theo bản đồ của từng máy, chưa nói cách tránh trùng giữa các máy.
Đã gửi điểm này cho bộ quy ước ở phiếu `XD-0100`.
