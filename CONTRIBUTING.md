# Góp mã cho TsuLich

Cảm ơn bạn đã quan tâm. Dự án này là một phần của hệ sinh thái TsuMIND, nên mọi
thay đổi đi theo bộ quy ước chung đã sao vào [`.standards/`](.standards/).

## Trước khi mở pull request

1. Đọc [`AGENTS.md`](AGENTS.md). Phần B nói riêng về repo này, trong đó có mục
   **B.5** - những cái bẫy của lịch âm Việt Nam mà bạn `MUST` biết trước khi sửa
   `crates/tsulich-core`.
2. Đọc [`.standards/docs/GIT_WORKFLOW.md`](.standards/docs/GIT_WORKFLOW.md): tên
   nhánh, khuôn commit (Conventional Commits, mô tả bằng tiếng Việt), kích thước
   pull request.
3. Chạy đủ bốn cổng ở máy, cả bốn `MUST` xanh:

   ```bash
   cargo fmt --all --check
   cargo clippy --workspace --all-targets -- -D warnings
   cargo test --workspace
   ./scripts/check-standards.sh
   ```

4. Thay đổi chạm `crates/tsulich-core` `MUST` chạy lại **trọn bộ dữ liệu đối
   chiếu 1900-2100**. Sai một ngày là người dùng mất Tết, nên đây không phải
   khuyến nghị:

   ```bash
   cargo test --workspace            # gồm cả bốn tầng đối chiếu
   cargo test --release --workspace  # bản release bắt chênh lệch do tối ưu
   ```

   `MUST NOT` sinh lại bảng trong `crates/tsulich-core/tests/doi-chieu/` để làm
   test xanh. Bảng đó sinh từ một thuật toán khác, test đỏ nghĩa là một trong hai
   bên sai và phải tìm ra bên nào. Xem
   [`crates/tsulich-core/tests/doi-chieu/README.md`](crates/tsulich-core/tests/doi-chieu/README.md).

## Ngôn ngữ

- Trao đổi, mô tả pull request, commit, tài liệu và chú thích mã: **tiếng Việt**
  có dấu đầy đủ.
- Định danh trong mã, lệnh, đường dẫn: **tiếng Anh**
  (`.standards/docs/NAMING_CONVENTION.md` mục 7.1).
- Chỉ dùng gạch ngang ngắn `-` ở mọi nơi, kể cả chú thích và commit
  (`.standards/AGENTS.md` mục 7.1). Cổng kiểm chặn em-dash.

## Báo lỗi

- Lỗi **bảo mật**: theo [`SECURITY.md`](SECURITY.md), `MUST NOT` mở issue công khai.
- Lỗi lịch (một ngày hiển thị sai): nêu rõ ngày dương, ngày âm mà app hiện, ngày
  âm mà bạn cho là đúng, và nguồn đối chiếu (ảnh chụp lịch in nếu có). Dạng báo
  này cho phép dựng ngay một test tái hiện.

## Giấy phép

Mã của bạn gửi vào đây được phát hành dưới [giấy phép MIT](LICENSE) như phần còn
lại của dự án.
