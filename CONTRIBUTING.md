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

## English

Contributions and bug reports in English are welcome; only the project's own documents, commit
messages and code comments are written in Vietnamese (identifiers in code are English).

**Before opening a pull request**

1. Read [`AGENTS.md`](AGENTS.md). Section B.5 lists the Vietnamese lunar calendar traps you MUST
   know before touching `crates/tsulich-core`.
2. Read [`.standards/docs/GIT_WORKFLOW.md`](.standards/docs/GIT_WORKFLOW.md) for branch names,
   commit format (Conventional Commits) and pull request size.
3. Run all four gates locally; all four MUST pass:

   ```bash
   cargo fmt --all --check
   cargo clippy --workspace --all-targets -- -D warnings
   cargo test --workspace
   ./scripts/check-standards.sh
   ```

**Acceptance requirements.** A change is merged only when: every behaviour change comes with a test
in the same pull request and every bug fix with a regression test; `cargo fmt --all --check`,
`cargo clippy -D warnings`, `cargo test --workspace` (debug and release) and
`./scripts/check-standards.sh` all pass; `flutter analyze --fatal-infos` and `flutter test` pass for
app changes; `npm run typecheck` and `npm run check:budget` pass for website changes; every CI check
is green; and one maintainer other than the last pusher approves it. The default branch accepts no
direct pushes.

**Changes to the calendar core** MUST re-run the full 1900-2100 reference data set
(`cargo test --workspace` and `cargo test --release --workspace`). You MUST NOT regenerate the
tables in `crates/tsulich-core/tests/doi-chieu/` to make a test pass: those tables come from an
independently implemented algorithm, so a red test means one of the two sides is wrong and the job
is to find out which. One wrong day means a user misses Tết.

**Reporting bugs.** Security issues go through [`SECURITY.md`](SECURITY.md) and MUST NOT be filed as
public issues. For a wrong calendar date, state the Gregorian date, the lunar date the app shows,
the lunar date you believe is correct, and your reference source (a photo of a printed calendar
helps). That shape of report can be turned into a reproducing test immediately.

## Giấy phép

Dự án dùng giấy phép [AGPL-3.0-only](LICENSE); thông báo bản quyền ở [NOTICE](NOTICE). Mã của người ngoài chỉ
được gộp khi đã có thoả thuận bằng văn bản cho TsuMIND cấp lại giấy phép, nên hãy trao đổi trước khi viết mã.
