# PHIẾU BÀN GIAO - CI, cổng kiểm và phần chủ dự án phải chạy (P3)

- **Mã phiếu**: BG-TM4VX (mã tạm, máy này chưa có sổ phiếu; đổi sang mã chính thức bằng
  `tsu-phieu chinh-thuc` khi phiên điều phối dựng sổ)
- **Từ**: agent-tsulich (phiên P3) - **Đến**: chủ dự án, rồi phiên P4
- **Thời điểm**: 03:40 11/12/2026
- **Trạng thái**: ĐÓNG (25/12/2026) - phần GitHub đã xong 13/12/2026, `logs/STATE.md` điểm 1
- **Nhánh git**: `feat/p3-ci-va-cong-kiem` (repo cục bộ, chưa có remote)

## 1. Việc đã làm xong

Toàn bộ phần **nằm trong repo**, đã chạy thử từng lệnh trên máy trước khi viết vào workflow:

| Tệp | Việc |
| --- | --- |
| `.github/workflows/ci.yml` | `cargo fmt --check`, `clippy -D warnings`, test debug, test release, example chặn panic, dựng `wasm32` |
| `.github/workflows/standards.yml` | `check-standards.sh`, `sync-standards.sh --check`, `check-network-egress.sh` |
| `.github/workflows/security.yml` | gitleaks (lịch sử + cây làm việc), `cargo-deny check`; cả hai công cụ ghim phiên bản **và** checksum |
| `.github/workflows/codeql.yml` | phân tích tĩnh Rust - **chưa** đưa vào check bắt buộc, xem mục 5 |
| `.github/dependabot.yml` | `cargo` + `github-actions`, hằng tuần |
| `.github/pull_request_template.md` | bốn câu theo `GIT_WORKFLOW.md` mục 4.3 |
| `deny.toml` | bốn cổng chuỗi cung ứng; giấy phép chỉ nhận loại tương thích MIT |
| `network-egress.json` | khai E1-E5 của ADR-0008; `check-network-egress.sh` **đạt** |
| `CONTRIBUTING.md` | quy trình góp mã, và lệnh cấm sinh lại bảng đối chiếu để làm test xanh |
| `rust-toolchain.toml` | thu gọn danh sách đích còn `wasm32-unknown-unknown` (đích Android do bộ dựng Flutter tự thêm ở P5) |

Mọi workflow chạy cho `pull_request` đều có `workflow_dispatch:` (`GIT_WORKFLOW.md` mục 4.6), đều
đặt `permissions: contents: read`, đều có `concurrency` và `timeout-minutes`. Action ghim theo SHA:
`actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1` (v7.0.1),
`github/codeql-action@89716f1c7b395d312f59b6b513cd0a36c87abca5` (v4).

## 2. Việc dang dở + bước tiếp theo CỤ THỂ

### 2.1. Phần chủ dự án phải chạy (gom thành một khối, `AGENT_PROTOCOL.md` mục 6.6 điểm 5)

Agent **không** chạy được bốn bước này: tạo repo công khai thuộc nhóm "công khai lần đầu"
(`AGENT_PROTOCOL.md` mục 6.5 điểm 2), còn ruleset thuộc nhóm DỪNG mà hook `quyen-guard.py` chặn
(ADR-0011 mục 2.5 điểm 4).

```bash
# 1. Tạo repo trong org (công khai: cần cho Secret Scanning và CodeQL miễn phí,
#    ADR-0011 mục 2.6 cấm mua gói bảo mật trả phí)
gh repo create tsumind-org/app-lich --public \
  --description "Lịch Việt âm dương xem được khi không có mạng, dữ liệu chỉ ở thiết bị." \
  --homepage https://lich.tsumind.com

# 2. Đẩy lịch sử cục bộ (ba commit, bộ quy ước đã nằm riêng ở commit đầu theo SYNC.md mục 3.2)
cd ~/projects/tsumind/app-lich
git remote add origin https://github.com/tsumind-org/app-lich.git
git push -u origin main

# 3. Bật giám sát (Dependabot alerts + security updates; Secret Scanning bật sẵn với repo công khai)
gh api -X PATCH repos/tsumind-org/app-lich \
  -F security_and_analysis[dependabot_security_updates][status]=enabled

# 4. Áp ruleset cho nhánh mặc định - dán JSON ở mục 2.2 vào tệp rồi chạy
gh api -X POST repos/tsumind-org/app-lich/rulesets --input ruleset-default-branch.json
```

### 2.2. JSON ruleset, đúng mẫu ADR-0011 mục 2.1

Tên ruleset đặt bằng tiếng Anh theo `NAMING_CONVENTION.md` mục 20 (mục này nêu thẳng
`main-bao-ve` là ví dụ **không** được dùng).

```json
{
  "name": "protect-default-branch",
  "target": "branch",
  "enforcement": "active",
  "bypass_actors": [],
  "conditions": { "ref_name": { "include": ["~DEFAULT_BRANCH"], "exclude": [] } },
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    {
      "type": "pull_request",
      "parameters": {
        "required_approving_review_count": 1,
        "dismiss_stale_reviews_on_push": true,
        "require_code_owner_review": false,
        "require_last_push_approval": true,
        "required_review_thread_resolution": true,
        "allowed_merge_methods": ["squash"]
      }
    },
    {
      "type": "required_status_checks",
      "parameters": {
        "strict_required_status_checks_policy": true,
        "required_status_checks": [
          { "context": "Rust - định dạng, lint, test" },
          { "context": "Dựng lõi cho WebAssembly" },
          { "context": "Cổng kiểm quy ước" },
          { "context": "Quét secret toàn diễn biến" },
          { "context": "Chuỗi cung ứng (cargo-deny)" }
        ]
      }
    }
  ]
}
```

### 2.3. Việc của phiên sau khi repo đã có

- [ ] Chờ lượt CI đầu tiên và đọc kết quả bằng `.standards/scripts/ci-cho.sh <SHA>`
      (`AGENT_PROTOCOL.md` mục 4.3.2). **Chưa lượt nào chạy thật**, nên bốn workflow này là bản
      soạn: từng lệnh bên trong đã chạy xanh ở máy, nhưng phần môi trường runner chỉ lượt chạy đầu
      mới trả lời.
- [ ] CodeQL: nếu lượt đầu xanh ⇒ thêm `{ "context": "Phân tích Rust" }` vào ruleset. Nếu bundle
      trên runner chưa hỗ trợ Rust ⇒ thay bằng Semgrep OSS (`SECURITY_BASELINE.md` mục 4.3 cho
      phép cả hai), **không** bỏ cổng.
- [ ] Nộp hai huy hiệu theo `docs/PLAN.md` mục "Kế hoạch huy hiệu": OpenSSF Best Practices
      (passing) và OpenSSF Scorecard. Hồ sơ bằng chứng đặt ở `docs/certification/`.
- [ ] Thêm `package-ecosystem: npm` vào `.github/dependabot.yml` khi P4 dựng `apps/web/`.
- [ ] Chạy `.standards/scripts/gh-ra-quet.sh --sau --cong --ghi-nhat-ky` và tạo `logs/RA_QUET.md`
      (hook nhắc `[RQ-dinh-ky]`; hiện chưa chạy được vì chưa có repo).

## 3. File liên quan / đang khóa

| Đường dẫn | Lý do | Còn khóa? |
| --- | --- | --- |
| (không có) | P3 đã nhả hết khoá | Không |

## 4. Yêu cầu gửi agent đang giữ khóa (nếu có)

Không có. `logs/LOCKS.md` trống.

## 5. Cảnh báo và quyết định quan trọng

- **Điểm chặn ADR-0011 vẫn còn, và không có đường lách.** Ruleset đòi 1 lượt duyệt với
  `require_last_push_approval: true`; mục 2.3 của ADR cấm hạ số đó về 0 "kể cả tạm thời để gỡ
  nghẽn". Máy này chỉ đăng nhập `nguyentrangtinhsu` (vai trò `nguoi-duyet`); tài khoản vai trò
  `agent` (`tsumind-tsudev`) **chưa** có token, còn `tsudev-tsudev` là vai trò `cam`
  (`AGENT_PROTOCOL.md` mục 6.3.1). Một tài khoản thì GitHub không cho tự duyệt PR của chính mình.
  **Khuyên dùng hướng 1** trong `docs/PLAN.md` mục "Điểm chặn đang mở": cấp token cho
  `tsumind-tsudev` (phạm vi `repo`, `workflow`) để tài khoản đó đẩy và mở PR, giữ
  `nguyentrangtinhsu` làm người duyệt - đúng ADR-0011 và ADR-0032, và là hướng bộ quy ước thiết kế
  sẵn. Hướng 2 (chủ dự án tự duyệt tay trên web) chạy được ngay nhưng mỗi PR đều phải chờ người.
- **`gh auth status` thoát 0 nhưng vẫn có tài khoản hỏng.** Trên máy này `tsudev-tsudev` báo
  `token ... is invalid` mà mã thoát vẫn 0. Đừng tin mã thoát, đọc nguyên văn đầu ra.
- **Secret Scanning miễn phí chỉ có ở repo công khai.** Nếu chủ dự án muốn repo private thì theo
  ADR-0006 (lớp bù cho repo private), đừng mua gói trả phí (ADR-0011 mục 2.6).
- **Tên check bắt buộc trong ruleset là tên JOB** (`jobs.<id>.name`), không phải tên workflow. Đổi
  `name:` của job mà quên sửa ruleset là PR treo mãi ở trạng thái chờ một check không bao giờ tới.
- **Checksum trong `security.yml` là một phần của cổng.** Nâng phiên bản gitleaks hay cargo-deny
  thì `MUST` cập nhật cả `*_SHA256`; để nguyên checksum cũ là cổng đỏ, còn xoá bước `sha256sum` là
  tự bỏ phần chống đầu độc bản tải.

## 6. Trạng thái cổng kiểm

| Cổng | Kết quả |
| --- | --- |
| `cargo test --workspace` | **Xanh** (94 test) |
| `cargo test --release --workspace` | **Xanh** (94 test) |
| `cargo clippy --workspace --all-targets -- -D warnings` | **Sạch** |
| `cargo fmt --all --check` | **Sạch** |
| `cargo build --release --target wasm32-unknown-unknown` | **Dựng được** |
| `cargo run --release --example panic_qua_bien_api` | **Thoát 0** |
| `gitleaks git .` và `gitleaks dir .` (v8.30.1) | **Không thấy secret** (5 commit, 5,5 MB) |
| `cargo-deny check` (0.22.3) | **Đạt** cả bốn cổng |
| `./.standards/scripts/check-network-egress.sh` | **Đạt** |
| `./scripts/check-standards.sh` | **Đạt** (11 lưu ý: 7 thuộc `.standards/` của upstream, 4 là mã phiếu tạm) |
| `./scripts/sync-standards.sh --check` | Khớp bản trung tâm v13.79.0 |
| Lượt chạy CI thật trên GitHub | **Chưa có** - chờ mục 2.1 |

## 7. Việc cần chủ dự án quyết

1. **Chạy khối lệnh ở mục 2.1** (tạo repo, đẩy, bật giám sát, áp ruleset).
2. **Chọn hướng cho điểm chặn ADR-0011** ở mục 5. Khuyên dùng hướng 1.

Hai việc này độc lập với P4 và P5: hai phase đó làm được ngay mà không cần repo trên GitHub.
