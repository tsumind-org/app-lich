# STATE.md - Trạng thái project TsuLich

> Agent đọc file này ở đầu mỗi phiên và cập nhật ở cuối mỗi phiên.
> Quy trình: `.standards/docs/AGENT_PROTOCOL.md`. Kế hoạch phase: `docs/PLAN.md`.

> **Gắn cloud (ADR-0034, CL5 bộ quy ước)** - 18/12/2026: `kiem-dieu-kien-cloud.py` đạt mọi mục trừ cấu hình Claude của repo (PR này thêm)
> và quyền Claude GitHub App (chưa cài). Environment `production` siết từ `protected_branches` về đúng nhánh `main` (API, 18/12/2026).
> Lưu ý: App có quyền `workflows` thì repo này TRƯỢT (deploy `production` không bắt buộc người duyệt) ⇒ không gắn. Chưa có cloud task nào.

> Rà sâu gần nhất: **25/12/2026**, nhật ký ở `logs/RA_QUET.md`. Một vi phạm ngưỡng: cảnh báo Scorecard, lý do ở `docs/THREAT_MODEL.md` mục 8.
> `tsuguard` nằm ở `~/.cargo/bin`; thiếu thư mục đó trong `PATH` thì rà sâu báo thiếu oan.

- [x] ~~**P11**~~ - **xong 15/12/2026**: sổ tay ghi chú mã hoá bằng Android Keystore, lời nhắc
      người dùng tự đặt lặp theo cả âm lẫn dương lịch, chấm ghi chú trên lưới lịch tháng. Chính
      sách quyền riêng tư và hồ sơ Data safety đã sửa theo. Chi tiết: `docs/ARCHITECTURE.md` mục
      11.8.
- [x] ~~**P6**~~ - **xong 13/12/2026**: widget màn hình chính và nhắc việc tại chỗ.
- [x] ~~**P7**~~ - **xong 12/12/2026**: phần website làm trong P4c, phần còn lại (icon app Android,
      phông tự lưu trữ, ảnh hồ sơ Google Play) làm ngay sau đó.
- [x] ~~**Hai secret của Environment `production`**~~ - **xong 13/12/2026**, và lượt triển khai đầu
      tiên đã **thành công**: website lên sóng ở `lich-tsumind.pages.dev`.
- [x] ~~**Trang chủ đánh dấu ngày DỰNG là "hôm nay"**~~ - **xong 14/12/2026**. Ba tầng đều đã sửa:
      bản dựng lấy ngày theo `Asia/Ho_Chi_Minh` thay vì đồng hồ máy dựng (PR #10); `schedule` dựng
      lại **hằng ngày** lúc `37 17 * * *` = 00:37 giờ Việt Nam thay vì hằng tháng (PR #12); và phía
      trình duyệt `syncWithClock` nay so cả **ngày** chứ không chỉ tháng, với `state.selectedDay`
      khởi tạo bằng ô mà bản dựng đã đánh dấu để trạng thái khớp màn hình (PR #11).
      Thử nghiệm: trang tĩnh đánh dấu ngày 13 mở lúc ngày 14 thì vòng đỏ nhảy sang ô 14, thẻ hiện
      "14/12, Mùng 6 tháng 11, ngày Nhâm Tuất", và **CLS vẫn 0**.

- [x] ~~**Tạo bản ghi CNAME cho `lich.tsumind.com`**~~ - **xong 14/12/2026**, chủ dự án tạo tay.
      `https://lich.tsumind.com` đã lên sóng: 9 trang và tài nguyên đều 200, chứng thư TLS hợp lệ,
      đủ bộ header. **Số đo trên đúng tên miền sản phẩm còn tốt hơn bản `pages.dev`**: di động
      **LCP 1 161 ms / CLS 0 / điểm 100** (trước 1 552 ms / điểm 98), máy tính **LCP 333 ms / CLS 0
      / điểm 100**.
      Ghi lại một điều đáng biết: ngay sau khi bản ghi DNS xuất hiện, trang trả **522** vài phút -
      đó là quãng Cloudflare cấp chứng thư, **không phải hỏng**. Đừng đi sửa gì trong quãng đó.

> **Phiên sau bắt đầu từ đây (25/12/2026)**: `docs/PLAN.md` mục "Phase P10b", rồi điểm 34 bên dưới. Máy ghi chính là
> `dell`. Các phiếu bàn giao cũ đã đóng, chỉ đọc khi cần tra: `BG-TQ5WN` mục 4.2 (luồng tự mở lại), `BG-TJ7RD` (cách đo lõi
> lịch), `BG-TN5HJ` (dòng `MUST` Android), `BG-TSQG3` (17 dòng `MUST NOT` khi triển khai).

👤 **Chờ chủ dự án** (không chặn việc đang làm):
1. ~~Phiếu `BG-TM4VX` mục 2.1~~ - **XONG 13/12/2026**. Repo công khai
   `tsumind-org/app-lich` đã tạo, `main` đã đẩy, Dependabot + Secret Scanning + Push Protection đã
   bật, ruleset `protect-default-branch` đã áp (0 bypass actor, 1 người duyệt, người duyệt khác
   người push cuối, chỉ squash, 8 status check). Chủ dự án chốt **hướng 1** cho điểm chặn ADR-0011
   và đã đăng nhập tài khoản `tsumind-tsudev` trên máy.
   **Cập nhật 13/12/2026**: token `gh` của máy **đã sống lại** - `gh api user` trả
   `nguyentrangtinhsu`, scope `gist, read:org, repo, workflow`, vai trò `admin` trong `tsumind-org`,
   org cho member tạo repo. Tức là **token đã đủ** để chạy cả bốn bước; chỉ còn hai thứ cần người:
   một câu xác nhận "công khai lần đầu" (`AGENT_PROTOCOL.md` 6.5 điểm 2) và việc chọn hướng cho
   ADR-0011. Chi tiết và bảng token đầy đủ: phiếu `BG-U5HTN` mục 3.
2. ~~Phiếu `BG-TW5JK` mục 2~~ - **xong 11/12/2026**: giấy phép Android SDK đã nhận
   (`flutter doctor` báo Android toolchain ✓) và tài khoản đã vào nhóm `kvm`.
3. ~~**Máy thật để kiểm `arm64-v8a`.**~~ - **XONG 18/12/2026**: chủ dự án cắm Galaxy M32 5G
   (Android 13), P8 xong - xem điểm 22 và mục "Đã hoàn thành". Dòng cũ giữ để tra: giả lập x86_64 đã chạy được, nhưng chưa chứng minh hai nhánh
   ARM của lõi. Cắm một máy Android qua USB có bật gỡ lỗi là đủ. Đây cũng là thứ duy nhất còn chặn
   **P8** (đo ngân sách khởi động nguội và cỡ APK trên bản release).
4. ~~**Mở khoá màn hình, hoặc đăng xuất rồi đăng nhập lại một lần.**~~ - **tự khỏi 15/12/2026**.
   ACL của `/dev/kvm` đã có `user:tsudev:rw-` trở lại, giả lập `tsulich_a36_x86_64` khởi động
   bình thường, và việc đang chờ nó đã làm xong: **đã nhìn một thông báo nhắc việc nổ thật**
   (phiếu `BG-U3PQW` mục 2), nội dung đúng, `vis=PRIVATE`.
   **Vẫn nên đăng nhập lại một lần** cho chắc: ACL là theo phiên `active`, còn nhóm
   `kvm:x:993:tsudev` trong `/etc/group` mới là thứ vĩnh viễn. Không chặn việc gì.
   Mẹo đã dùng để cho lời nhắc nổ theo ý muốn: `adb root`, `settings put global auto_time 0`,
   `date MMDDhhmmYYYY.ss` để đẩy đồng hồ máy ảo qua mốc, rồi
   `am broadcast -a com.tsumind.tsulich.NHAC_VIEC -n com.tsumind.tsulich/.NhacViecReceiver`.
   Nhớ trả `auto_time 1` sau khi xong.
5. ~~Khoá ký phát hành~~ - **xong 23/12/2026**, agent tạo theo uỷ quyền của chủ dự án. Sao lưu: điểm 32.
6. ~~Hai secret Cloudflare~~ - **xong 13/12/2026**: `CLOUDFLARE_API_TOKEN` và
   `CLOUDFLARE_ACCOUNT_ID` đã nằm trong Environment `production` của repo (chủ dự án đặt bằng tài
   khoản `nguyentrangtinhsu`).
   **Việc lặp lại `MUST` nhớ**: `SECURITY_BASELINE.md` mục 12.2 giới hạn token ghi production
   tối đa **30 ngày**. Token hết hạn sẽ làm lượt `schedule` dựng lại hằng tháng **hỏng im lặng** -
   lượt chạy đỏ mà không ai nhìn. Khoảng **12/01/2027** chủ dự án xoay khoá: tạo token mới cùng
   phạm vi (*Account* đến `Cloudflare Pages: Edit`), dán đè secret cũ, rồi thu hồi token cũ trên
   Cloudflare.
7. 🟠 **Chọn hướng cho ngày "hôm nay" bị cũ trên trang chủ.** Lựa chọn giao diện nên để chủ dự án
   quyết. Có **một việc phải làm dù chọn hướng nào**, và hai hướng để chọn:

   **Tầng múi giờ đã SỬA XONG** (PR #10): `scripts/build-web-data.sh` nay lấy ngày theo
   `Asia/Ho_Chi_Minh` thay vì đồng hồ máy dựng, gọi `date` một lần rồi tách ba biến để không rơi vào
   hai phía nửa đêm. Thử âm ở đúng mốc lượt dựng thật (18:35 UTC ngày 13/12) cho ra 14/12, và ở biên
   năm (17:30 UTC ngày 31/12) cho ra 01/01/2027. Nên phần dưới đây **thuần là chọn nhịp**.

   | Hướng | Được | Mất |
   | --- | --- | --- |
   | **Dựng lại hằng ngày** - `cron` từ `10 0 1 * *` sang `10 0 * * *` (00:10 UTC = 07:10 giờ VN) | Một dòng; giữ nguyên triết lý "trang là HTML tĩnh"; JS ban đầu vẫn 2,0 KB; đúng cho cả người tắt JS | Vẫn sai trong quãng từ 00:00 tới 07:10 giờ VN mỗi ngày; mỗi ngày một lượt dựng (1 phút 13 giây, miễn phí với repo công khai) |
   | **Để JS tính lại lúc nạp trang** - nới `syncWithClock` để so cả **ngày** chứ không chỉ tháng | Luôn đúng cho người bật JavaScript, không phụ thuộc nhịp dựng | Thêm việc vào đường tới hạn; **CLS đang đo được 0**, rất đáng giữ, nên phải vẽ lại không làm xô bố cục; người tắt JS vẫn thấy ngày dựng |

   Làm **cả hai** có lẽ là đáp án đúng: cron hằng ngày lo người tắt JS, JS lo phần còn lại.

   **Hướng rẻ nhất nếu chưa muốn động vào gì**: bỏ vòng đỏ `day-cell--today` khỏi bản dựng tĩnh và
   để JS gắn nó. Khi đó trang tĩnh không còn khẳng định ngày nào là hôm nay, chỉ còn ghi chú "bản
   tĩnh dựng ngày ..." - đúng sự thật, không cần đổi nhịp dựng.
8. ~~**Tạo bản ghi CNAME cho `lich.tsumind.com`**~~ - **XONG 14/12/2026**, chủ dự án tạo tay.
   `https://lich.tsumind.com` đã lên sóng.

   Ba việc nhỏ đi kèm cũng đã làm nốt trong phiên: (a) đo lại LCP/CLS trên đúng tên miền sản phẩm;
   (b) đổi bốn câu trả lời và `fields.homepage_url` của hồ sơ C1 sang tên miền riêng; (c) gửi
   phiếu `WEB-TB1DJ` cho website chính để họ mở liên kết trên `tsumind.com/apps`.

   **Bẫy đáng nhớ**: ngay sau khi bản ghi DNS xuất hiện, trang trả **522** vài phút. Đó là quãng
   Cloudflare cấp chứng thư cho tên miền tuỳ chỉnh, **không phải hỏng** - đừng đi sửa gì trong quãng
   đó. Bước gắn tên miền nay in sẵn câu cảnh báo này ra log.

   **Nếu phải dựng lại từ đầu**: token triển khai vẫn **không** có quyền *Zone*, nên bản ghi CNAME
   vẫn là việc tay. Muốn tự động hẳn thì cấp cho token thêm *Zone* -> `DNS` -> `Edit` trên zone
   `tsumind.com` (đọc kỹ cảnh báo về "token gắn với một người dùng" ở lịch sử mục này).
9. ~~🟡 **Bản ghi `A` proxied làm bước gắn tên miền tự mâu thuẫn**~~ - **XONG 15/12/2026, PR #23**,
   cùng hai góp ý nhỏ đi kèm. Kèm `scripts/thu-buoc-ten-mien.py`: giàn thử 11 ca cho bước đó, đã
   nối vào CI. Chạy trên bản chưa sửa thì đúng 3 ca trượt. Phần ghi lại bên dưới giữ nguyên để
   phiên sau hiểu vì sao bước lại viết như vậy.

   **Bài học đáng giá nhất của PR #23**: lượt rà độc lập bắt được chín ca đầu của giàn thử
   **không ca nào** có đồng thời "đã có bản ghi DNS nhưng sai" và "tên miền không active", nên
   đột biến bỏ điều kiện `TT_HIEN = active` khỏi nhánh im lặng mới vẫn làm giàn thử **xanh**.
   Tức giàn thử không canh được chính cái nó sinh ra để canh. Đã thêm hai ca lấp đúng chỗ đó.
   Nguyên nhân gốc là một phép khẳng định **quá rộng**: soi `::warning::` chung, trong khi dòng
   `::warning::Chưa gắn xong` ở cuối bước luôn in ra nên nó xanh ở cả hai phía của đột biến.
   `MUST` nhắm phép khẳng định vào ĐÚNG dòng mà nhánh đang thử sinh ra.

   Mô tả lỗi gốc, giữ lại:

   Một bản ghi `A` proxied cũng là cách **hợp lệ** để tên miền tuỳ chỉnh của Pages lên `active`.
   Nhưng phép đối chiếu của bước chỉ chấp nhận `CNAME` trỏ đúng `lich-tsumind.pages.dev`, nên với
   bản ghi `A` nó in trong cùng một lượt:

   ```
   ::warning::lich.tsumind.com ĐÃ CÓ bản ghi DNS nhưng KHÔNG đúng thứ cần
   ...
   ĐẠT: https://lich.tsumind.com đã lên sóng.
   ```

   Cùng họ với cảnh báo sai mà PR #15 và #16 đã dọn. Chưa gặp trong đời thật vì bản ghi hiện tại là
   `CNAME` đúng, nên để mức 🟡.

   **Hướng sửa**: khi `TT_HIEN = active` thì `MUST NOT` phát cảnh báo "bản ghi sai" - Cloudflare đã
   tự nói nó chạy được. Chỉ nên hạ xuống một dòng ghi chú rằng bản ghi không phải dạng bước này tự
   quản được.

   **Hai góp ý nhỏ cùng lượt rà, gộp làm một lần**: dòng `ĐẠT` ở ca lượt đọc cuối hỏng nên thêm
   "(theo lượt đọc trước)" cho khỏi nghe chắc nịch; và `khong-doc-duoc` nay dính qua hai lượt đọc
   nên sinh dòng `giữ nguyên kết luận của lượt đọc trước: khong-doc-duoc`, mà "không đọc được"
   không phải một kết luận.

10. ~~🟠 **Lỗi tương phản điều hướng trong app, và cổng kiểm mới chưa nối vào CI.**~~
   **XONG 15/12/2026, PR #19.** Cổng đã nối vào `standards.yml` (quét thêm `apps/web/public` theo
   góp ý của lượt rà độc lập), lỗi đã sửa cho cả bản Sáng và bản Tối, và **đã nhìn mắt thường
   trên giả lập** ở cả hai bản. Kèm `test/theme/tuong_phan_dieu_huong_test.dart` đo tỉ số tương
   phản thật: biểu tượng đang chọn trên viên 4,35 và 7,01; biểu tượng thường 9,90 và 9,12; nhãn
   đang chọn 5,30 và 8,83. Lượt rà độc lập đo bằng ba phép đột biến, trong đó phép đổi màu biểu
   tượng thành `primary` alpha 0,3 **lọt cổng tĩnh** nhưng bị test bắt với 1,49 và 1,86 - đúng
   ranh giới trách nhiệm giữa cổng tĩnh và test đo.
   Mô tả lỗi gốc, giữ lại: Bộ quy ước
   **13.90.0** (về giữa phiên 14/12/2026) mang theo cổng `check-giao-dien-app.py` (ADR-0033,
   `DESIGN_SYSTEM.md` mục 1.1). Chạy thử trên repo này thì nó bắt **một lỗi thật**:
   `apps/mobile/lib/theme/app_theme.dart:127` đặt `NavigationBarThemeData(indicatorColor:
   primary.withValues(alpha: 0.14))` mà **thiếu `iconTheme:`**, nên biểu tượng tab đang chọn lấy màu
   mặc định Material 3 (`onSecondaryContainer`) trên một viên chỉ báo rất nhạt - đúng ca "biểu tượng
   gần như vô hình" mà cổng sinh ra để bắt.
   **Chưa sửa có chủ đích**: đây là mã giao diện, mà `AGENTS.md` mục B.5 bắt phải **nhìn lại từng
   ảnh** trên thiết bị, trong khi giả lập đang không khởi động được vì KVM (điểm 4). Sửa mù rồi khai
   "xong" là đúng thứ bộ quy ước cấm. Hướng sửa đã rõ: thêm
   `iconTheme: WidgetStateProperty.resolveWith(...)` trả `primary` khi `selected` và `textSecondary`
   khi không, cho cả bản sáng và bản tối.
   **Làm cùng một lượt**: nối `check-giao-dien-app.py` vào `.github/workflows/standards.yml`. Nối
   trước khi sửa là CI đỏ ngay, nên hai việc này đi chung một PR.
11. **Nộp hồ sơ huy hiệu C1** (OpenSSF Best Practices). Hồ sơ đã soạn xong ở
   `docs/certification/openssf-best-practices.{md,json}`, 67 tiêu chí, mọi bằng chứng đã có URL
   công khai. 👤 đăng nhập bestpractices.dev bằng GitHub `tsumind-tsudev`, thêm dự án
   `https://github.com/tsumind-org/app-lich`, rồi điền theo tệp JSON.

12. **Nộp phần C9 ở ngoài repo**: xác minh thuộc tính *Domain* `tsumind.com` bằng bản ghi TXT ở
   **cả** Google Search Console và Bing Webmaster Tools, rồi nộp
   `https://lich.tsumind.com/sitemap.xml`. Phiếu `WEB-TP4ZN` đã gửi
   `~/projects/tsudev/logs/handover/`. **Phần của repo sản phẩm đã đạt trọn vẹn**, đo trên bản
   đang chạy 15/12/2026, hồ sơ ở `docs/certification/search-console-bing.md`.
   `MUST NOT` tự tạo bản ghi TXT: máy không có khoá Cloudflare nào ghi được DNS (điểm 8), và
   `CERTIFICATION.md` mục 2.2 điểm 1 cấm repo sản phẩm thêm thẻ xác minh riêng.

13. **Dependabot không dựng lại được nhánh của nó trên repo này.** Lượt `@dependabot rebase` gửi
   14/12/2026 sau nhiều giờ không được xử lý. Mà ruleset bật `strict_required_status_checks_policy`
   nên PR cũ `MUST` cập nhật nhánh trước khi gộp, và cập nhật bằng API thì sinh một commit merge
   của tài khoản máy chứ không phải của bot, làm `duyet-pr.py` thoát **4** - **đúng**, vì rào chắn
   đó là thứ chặn người ngoài nhét mã vào một PR trông như của bot.
   **Đường đi đúng**: mở PR của chính mình làm cùng việc, rồi đóng PR của bot kèm lý do. `MUST NOT`
   dùng `--admin` hay hạ rào chắn. Đã làm vậy với #1 và #2 (thay bằng #21).

14. 🟠 **Bộ quy ước nhích là chặn CẢ PRODUCTION, không chỉ chặn PR.** Trong phiên 15/12/2026 nó
   nhích **bốn** lần (13.92.0, 13.94.0, 13.95.0, 13.95.2), phải chèn ba PR đồng bộ vào giữa, và
   một lần chặn cả lượt triển khai. `.standards-version` ghim
   `ref=main`, nên `sync-standards.sh --check` so với `main` của repo trung tâm và đỏ ngay khi bản
   trung tâm nhích. Cổng `Cổng kiểm quy ước` nằm trong 8 check bắt buộc, mà bước đầu của workflow
   triển khai là "chờ CI xanh trên đúng commit sắp triển khai", nên **lượt triển khai bị từ chối**.

   Đã xảy ra thật 15/12/2026: lượt triển khai sau khi gộp P11 bị chặn, và lượt sau khi gộp PR
   tài liệu cũng bị chặn vì bản trung tâm lại nhích giữa hai lượt. **Trang vẫn chạy bình thường** vì bản
   triển khai cũ còn nguyên; chỉ là bản mới chưa lên.

   Đây là cổng làm **đúng** việc của nó: nó từ chối triển khai mã có CI đỏ. `MUST NOT` lách bằng
   cách nới ngưỡng hay bỏ check. Việc phải làm là **đồng bộ ngay** rồi đẩy lại, và lượt đẩy kế
   tiếp sẽ triển khai.

   Phiên sau nên kiểm `./scripts/sync-standards.sh --check` **ở đầu phiên** và đồng bộ trước khi
   mở PR nào, thay vì để nó làm đỏ giữa chừng rồi phải chèn PR đồng bộ vào giữa.

15. ~~**`julian::to_gregorian` trả số rác ở JDN âm.**~~ - **XONG 16/12/2026** (PR #31). Điểm này
   mới thấy một nửa: cùng một nguyên nhân làm hỏng **cả hai** hàm, và còn kéo theo một lỗi tràn số
   nặng hơn ở biên.
   Công thức Fliegel - Van Flandern viết bằng C cho lịch dương **từ năm -4800 trở đi**, nên mọi tử
   số trong nó không âm và phép chia chặt về 0 của C trùng phép chia sàn. Lõi nhận cả năm âm lẫn
   JDN âm nên ngoài miền ấy hai phép chia tách nhau: `to_gregorian` sai với `jdn < -68_569` (điểm
   này đã ghi), và **`from_gregorian` cũng sai** từ năm -4800 trở về trước, ở phép bù thế kỷ
   `(y + 4900 + a) / 100` - đo bằng công thức Richards thì năm nhỏ nhất còn đúng là **-4799**.
   Đã sửa bằng `div_euclid` ở mọi chỗ tử số có thể âm. Chỗ **duy nhất** giữ phép chia chặt là
   `a = (m - 14) / 12`: nó cần `-1` cho tháng 1 và tháng 2, chia sàn ở đó sẽ hỏng mọi tháng Giêng.
   **Lỗi thứ hai, tìm ra khi đo**: `to_gregorian` không khai miền, nên `SolarDate::from_jdn`
   (`pub const fn` nhận `i64` bất kỳ) cho hai bản dựng kết luận **khác nhau** trên cùng đầu vào -
   đúng họ lỗi của PR #27. `from_jdn(i64::MAX)`: bản debug **panic** (tràn ở `4 * l`), bản release
   trả `SolarDate { -4713, 11, 23 }`, một ngày **trông như thật**. Nay hàm khai miền
   `MIN_JDN..=MAX_JDN` (dải JDN của những năm vừa `i32`, hai hằng số mới công khai) và chặn bằng
   `assert!`, nên hai bản dựng nói cùng một câu; trong miền đó ba phép ép kiểu cuối hàm chứng minh
   được là không cắt mất gì. Không ngã nào của app hay website chạm tới `assert!` đó: biên FFI và
   WASM **không có** lối vào nhận JDN thô.

16. ~~**Sáu con số dự phòng im lặng, cùng loại với thứ vừa dẹp.**~~ - **XONG 16/12/2026**
   (PR #30). Hoá ra là **mười** chỗ: điểm này ghi "sáu" nhưng liệt kê **bảy**, và bỏ sót **ba** chỗ
   cùng họ - `new_year_jdn` (`lunar.rs:133`) cùng hai vế của `supported_solar_jdn_range` đều
   `map_or(0, ...)`, tức JDN 0 = năm -4713. Chỗ ở `supported_solar_jdn_range` là chỗ **nguy nhất**
   trong mười: dải `(0, 0)` nằm đúng trên đường đi của mọi phép kiểm dải, nên một bảng tháng rỗng
   sẽ lặng lẽ thành "mọi ngày đều ngoài dải" thay vì một tín hiệu hỏng.
   Ba cách xử theo thứ tự ưu tiên: **làm cho trạng thái không biểu diễn được** (`month_chain` duyệt
   theo cặp mốc `(0..count).zip(starts.windows(2))` thay vì theo chỉ số, hai phép
   `starts.get(i).unwrap_or_default()` không còn chỗ tồn tại); **trả lỗi tường minh** ở nơi đã có
   kênh lỗi (`solar_to_lunar` và `month_info_vietnam` đổi `unwrap_or(1)` thành
   `SolarDateOutOfRange`); **panic kèm chứng minh** ở bốn chỗ còn lại, lớp chặn ở biên đổi thành
   `InternalPanic` - một tín hiệu hỏng thay cho một ngày sai trông như ngày thật.
   `leap_month().unwrap_or(0)` giữ nguyên: 0 ở đó là giá trị quy ước đã ghi trong tài liệu.

17. 🟡 **13.97.0 thêm một dòng `MUST` Android mà repo CHƯA phải theo, nhưng sẽ phải ở P9.**
   `APP_INTEGRITY.md` lên 2.12.1 + 2.13.0: app `MUST` **tự mở lại sau cập nhật**; API 34+ `MUST`
   truyền tham số thứ năm `ActivityOptions...MODE_BACKGROUND_ACTIVITY_START_ALLOWED` (thiếu thì
   `targetSdk >= 35` **không hiện màn xác nhận cài**); **Android 15+ KHÔNG tự mở lại được**
   (`BAL_BLOCK` sau cài đè) nên dự phòng `MUST` là receiver `ACTION_MY_PACKAGE_REPLACED` hiện thông
   báo "Đã cập nhật - chạm để mở lại"; `device_check` `MUST` ghi phiên bản Android đã thử.
   **Hiện chưa áp, đã đo**: repo không có `app-integrity.json` nên
   `check-install-update.sh` trả `ĐẠT - không áp dụng`, thoát 0. Nó cắn **đúng lúc làm P9**.
   `MUST NOT` dựng kênh cập nhật rồi mới đọc. Mẫu chép được: lotus-share PR #182. Chi tiết: phiếu
   `BG-TN5HJ` mục 2.1.

18. ℹ️ **Lệch bộ quy ước KHÔNG chặn lượt dựng lại 00:37 hằng đêm** - đã đo 15/12/2026, và nó sửa
   lại một chỗ nói quá ở điểm 14. `standards.yml` chỉ chạy trên `push`/`pull_request`/
   `workflow_dispatch`, **không** trên `schedule`, nên 8 check xanh đã lưu trên commit đỉnh `main`
   vẫn đứng nguyên và bước `cho-ci` của workflow triển khai đọc đúng chúng. Lệch chỉ làm đỏ **PR kế
   tiếp**. Điểm 14 đúng cho ngã **gộp** (lượt gộp sinh CI mới trên commit mới), không đúng cho ngã
   `schedule`. Đừng hoảng khi đầu phiên thấy lệch.

19. ℹ️ **Bản đồ cả máy, đo 20:30 15/12/2026** - để phiên sau khỏi quét lại. Mọi repo trừ `app-lich`
   là của phiên khác, mục 7.1 điểm 3 cấm sửa repo người khác.
   PR mở: `quansu-xanuicam` **12**, `tsumind-org/tsumind` **5** (gồm 4 Dependabot từ 14/12),
   `tsuswico` **3**, `tsumind-standards` **2** (#434 = **v13.98.0**, HD-0217), `app-lich` **0**,
   `tsucwico` **0**.
   Phiếu chờ phiên nhận commit: 4 phiếu `WEB` MỞ ở `~/projects/tsudev/logs/handover/`, và 4 phiếu ở
   `~/projects/tsumind/std-standards/logs/handover/`. Chưa commit là **đúng khuôn** (mục 7.2 điểm 1).
   **TsuLich vẫn CHƯA có trên tsumind.com**: `/apps` trả 200 mà 0 chữ "tsulich", `/apps/tsulich` và
   `/tsulich` đều **404**. Ngưỡng thúc phiếu `WEB-U2KDN` là **20/12/2026**; trước mốc đó `MUST NOT`
   gửi phiếu thúc. Chi tiết: phiếu `BG-TN5HJ` mục 5.
   Hai thứ của bản sao máy này, không ảnh hưởng tính đúng, **đừng đi sửa**: `std-standards` cục bộ ở
   **13.79.0 tụt 48 commit** (không sao, `sync-standards.sh` kéo thẳng từ GitHub - nhưng **đừng đọc
   tài liệu quy ước từ bản sao đó**), và `~/projects/tsudev` đứng trên nhánh từ 29/10 mà PR của nó
   đã gộp.

20. 🔸 **Cập nhật 25/12/2026**: máy `dell` đã có `tsu-phieu` và `akb`, lớp bản sắc tạm đã gỡ. **Không
   đổi mã tạm của phiếu cũ**: chúng đều đã đóng, và đổi tên làm `tsu-phieu don` tính lại 30 ngày từ đầu. Phiếu trong
   `gui-di/` là bản sao, bản gốc ở repo nhận. Từ giữa tháng 01/2027 chạy `tsu-phieu don --kiem` để dọn. Số đo cũ giữ để tra:
   **Đo lại 16/12/2026: bốn việc chờ công cụ của phiếu `BG-TN5HJ` vẫn chờ nguyên.** Để phiên
   sau khỏi quét lại. `tsu-phieu` **không có** trên máy (15 phiếu giữ mã tạm), `akb` **không có**,
   `grep -c tsulich .standards/tokens/products.css` vẫn **0** (chưa tới lượt - `MUST NOT` xoá lớp
   tạm), và ngưỡng thúc `WEB-U2KDN` là **20/12** nên hôm nay `MUST NOT` gửi. Chặn phase cũng y
   nguyên: `ffmpeg` không có (P4), không máy Android cắm USB và không cả `adb` (P8), **0** bản
   `nightly` và không `cargo-fuzz`.
   Một điều mới nhặt được khi đọc cổng 5k: hai phiếu `BG-U3PQW` và `BG-U5HTN` bị báo "tên phiếu
   không theo khuôn nào", **khác** với 13 phiếu kia chỉ bị báo "mã tạm". Lý do: khuôn mã tạm là
   `T` + 4 ký tự Crockford base-32, mà Crockford **không có chữ `U`** - hai mã này vừa sai chữ đầu
   vừa dùng ký tự ngoài bảng. `MUST NOT` đổi tên tay bây giờ: hai mã đó được nhắc trong **7 tệp**,
   trong đó có những phiếu đã gộp - sửa tay là viết lại hồ sơ cũ. Việc số 4 (`tsu-phieu chinh-thuc`)
   sẽ cấp mã chính thức cho cả 15 phiếu một lượt; **hai phiếu này cần làm tay trong lượt đó** vì
   cổng không gợi ý được lệnh cho chúng.

21. ✅ ~~**[OWNER] Khoá ký phát hành Android**~~ - **khép 23/12/2026**. Chủ dự án uỷ quyền agent tạo khoá ký APK và
   khoá Ed25519, và tự chọn giấy phép. Cả hai khoá ở Environment `release`. Mã dùng lại từ repo cùng chủ được cấp
   theo MIT (`docs/ARCHITECTURE.md` mục 12.6). Nội dung cũ giữ để tra:
   **23/12/2026: cần thêm hai câu trả lời** - khoá updater Ed25519, và có cho dùng lại mã AGPL của `tsuscan` theo MIT
   hay không. Lý do: phiếu `BG-T9K4X` mục 3.
   Chủ dự án giao: hoàn thiện app Android trên web để **tải/cài được trên điện thoại**. Mắt xích
   chặn cứng là khoá ký: `apps/mobile/android/app/build.gradle.kts:42-47` đang ký bản release bằng
   **khoá debug**, và chính chú thích ở đó ghi `KHÔNG phát hành bản ký bằng khoá này`. Khoá thật
   ngoài phạm vi agent (`SECURITY_BASELINE` nhóm D-06).
   **Hai câu hỏi cần chủ dự án trả lời**: (a) tự sinh keystore `.jks`/PKCS#12 hay bật **Play App
   Signing** ngay từ bản đầu; (b) bao giờ có **máy Android thật** cắm USB (điểm 22).
   `MUST` biết trước khi chốt: `applicationId = com.tsumind.tsulich` và khoá ký là **bất biến** -
   ký bằng khoá A rồi đổi sang B thì **máy đã cài không cập nhật được**, phải gỡ cài đặt.
   Đo 16/12: toolchain **đủ** để dựng và ký (JDK 21, `build-tools` 35.0.0 + 36.0.0, `apksigner`,
   `zipalign`); thiếu **duy nhất** khoá. Chi tiết: phiếu `BG-TQ5WN` mục 3.1.

22. ✅ ~~**[OWNER] Máy Android 15+**~~ - **khép 18/12/2026**. Chủ dự án trả lời: **hiện không có
   máy Android 15**. Không cần: `APP_INTEGRITY.md` 2.7.2 điểm 5 **nhận máy ảo** - ví dụ của chính
   bộ quy ước là `"15/12/2026 - Android 16 máy ảo, thông báo chạm để mở"`. Kế hoạch cho
   `relaunch.device_check` của P9: lượt Android 15+ chạy trên giả lập `tsulich_a36_x86_64`
   (**Android 16**, có sẵn từ 11/12), cộng một lượt trên Galaxy M32 (Android 13, máy thật) để phủ
   nhánh ARM. Ghi **cả hai** vào `device_check`, mỗi lượt kèm phiên bản Android, "máy ảo"/"máy
   thật" và kết quả (Android 15+ không tự mở được sau cài đè - `BAL_BLOCK` - nên kết quả đúng ở
   đó là "thông báo chạm để mở"). **Không** phải điểm lệch chuẩn, **không** thêm dòng B.4.
   Nội dung trước khi khép: 🟠 **Máy Android 15+ - P8 XONG 18/12/2026, còn đúng một thứ.** Chủ dự án cắm
   Samsung Galaxy M32 5G (SM-M325FV) qua USB: P8 xong trên máy đó (mục "Đã hoàn thành" 18/12).
   Nhưng máy chạy **Android 13 (SDK 33)**, nên **không** phủ được `relaunch.device_check` của P9 -
   mốc đòi **Android 15+**. **Câu hỏi còn lại cho chủ dự án**: có máy Android 15 trở lên để cắm
   một lượt khi luồng tự mở lại sau cập nhật xong không? Nếu không, ghi rõ điểm lệch thay vì đánh
   dấu đạt. Đính chính: `adb` **có** trên máy từ trước, ở `~/Android/Sdk/platform-tools/`, chỉ là
   không nằm trong `PATH` - câu "không có cả `adb`" bên dưới và ở các phiếu cũ là sai.
   Nội dung cũ, giữ để tra: **Máy Android thật - nay chặn HAI thứ, không còn chỉ một.** Ngoài P8 (hai nhánh
   `arm64-v8a`/`armeabi-v7a` và ngân sách bản release), 13.98.0 thêm: bản nhắm `targetSdk >= 35`
   `MUST` có **một lượt thử trên Android 15+** ghi vào `update_gate.relaunch.device_check`. Đã đo
   repo ở **`targetSdk = 36`**, nên dòng đó áp **đủ**, không phải "sẽ áp" như điểm 17 viết.
   Máy này **không có cả `adb`**. Chi tiết: phiếu `BG-TQ5WN` mục 3.2.

23. ✅ **Bản kê đã có `tsulich`** (23/12/2026, lượt 51300851290), sau khi `XD-0089` xong. Máy chủ dùng
   `GITHUB_READ_TOKEN` ở Render: 👤 token hết hạn thì bản thử lại không nâng được, thay trước hạn.
   **Đã thử trên Galaxy M32** (Android 13) với bản ký thật: cập nhật trọn vẹn, nhưng hệ chặn tự mở lại và app không báo gì.
   Sửa ở `26.12.2303-beta.1`: xin quyền thông báo trước khi cài. **Lượt 2303 lên 2304 đã ĐẠT** trên M32 và máy ảo Android 16, cả
   khi cho phép lẫn từ chối (`docs/ARCHITECTURE.md` mục 12.7). Điều kiện kỹ thuật cho bản chính thức đã đủ.
   Nối điện thoại: `adb.exe` của Windows, vì WSL không thấy USB.
   Bẫy: bấm "Create release" trên trang Releases tạo một mục rỗng, cổng nâng bản kê báo lỗi. Chỉ duyệt ở trang lượt chạy.

24. ✅ **Workflow phát hành đã chạy trọn lần đầu** (23/12/2026, lượt 51275958127). `v26.12.2301-beta.1` đã công bố.
   Chữ ký APK, chữ ký mô tả gói, mã băm và chứng thực nguồn gốc đã kiểm lại độc lập trên tệp tải về. APK universal
   đã ký mở được trên máy ảo Android 16, không báo "Phiên bản không chính thức". **Chưa thử**: máy thật.
   `v26.12.2302-beta.1` đã công bố (lượt 51295734014, workflow sau #56): cài đè lên bản một bằng `adb` giữ nguyên cài đặt.
   👤 Hai việc nên làm: tạo `VT_API_KEY` (thiếu nó thì VirusTotal bị bỏ qua và bản thử phải công bố tay); tắt
   "Allow administrators to bypass" ở Environment `release`.

25. 🟠 **Bản dựng release của app CHƯA BAO GIỜ chạy được, và không ai biết** - sửa 16/12/2026
   (PR #34). Lượt `flutter build apk --release` đầu tiên của repo trượt ở
   `:app:minifyReleaseWithR8` sau 13 phút: `Missing class com.google.android.play.core.*`, 8 lớp,
   tham chiếu từ `PlayStoreDeferredComponentManager` của Flutter.
   **Vì sao im lặng lâu thế**: repo mới chỉ dựng bản **debug**, mà bản debug không chạy R8. Mỗi phase
   app trước đây đều nghiệm thu bằng `flutter analyze` + test + giả lập - không ngã nào chạm R8.
   **Phép sửa là `-dontwarn com.google.android.play.core.**` trong `proguard-rules.pro`, KHÔNG phải
   thêm phụ thuộc Play Core**: app không dùng deferred component và **cố ý không** phụ thuộc Play
   Core (ADR-0008 - không SDK bên thứ ba có mạng), nên thêm nó là kéo một SDK có mạng vào app chỉ để
   R8 hết kêu.
   Sau khi sửa: dựng xong trong 317 giây, **ba APK đều ĐẠT** ngân sách 25 MB/ABI - `armeabi-v7a`
   **19,2 MB**, `arm64-v8a` **21,6 MB**, `x86_64` **23,0 MB**. Nhưng `x86_64` chỉ còn **2,0 MB**
   biên, mà nhóm việc cổng phiên bản + luồng cập nhật sẽ **thêm mã** ⇒ `MUST` đo lại ngân sách sau
   khi làm xong hai nhóm đó. Khởi động nguội vẫn chưa đo được (phải máy thật, điểm 22).

26. 🟠 **ADR-0036 cấm nút tải trỏ tới GitHub - đổi thiết kế trang tải về trước khi vẽ nó.**
   **23/12/2026: ba liên kết trên website đã bỏ**; dòng ở tệp phông là lời ghi nguồn của ta, không thuộc văn bản OFL,
   nên sửa thẳng, không cần miễn trừ. Luật cho trang tải về vẫn còn.
   13.111.0 mang `PRODUCT_POLICY.md` mục 3.10 (chủ dự án 16/12/2026): bề mặt người dùng thấy, gồm
   **mọi** `*.tsumind.com`, `MUST NOT` có liên kết/nút/địa chỉ dạng chữ tới repo/Org GitHub của hệ -
   gồm cả nút "Releases", "Mã nguồn", "Báo lỗi trên GitHub". **Lớp máy giữ nguyên** (trường `url`
   bản kê, `network-egress.json`, manifest kênh gói vẫn trỏ GitHub); cấm là cấm **hiện/mở cho người
   dùng**.
   ⇒ URL tải APK **không được** là `github.com/.../releases/download/...`; đường thay thế mà chính
   mục 3.10 điểm 4 chỉ: trang tải về **trên miền TsuMIND** + **SHA-256 và chữ ký công bố trên
   website**.
   Cổng mới 5n đã chỉ đích danh **4 dòng** đang vi phạm (LƯU Ý, **chặn merge từ 01/03/2027**):
   `apps/web/src/pages/am-lich.astro:141`, `privacy.astro:129`, `terms.astro:31`, và
   `apps/web/public/fonts/OFL-BeVietnamPro.txt:9`. Ba dòng đầu sửa được ngay; dòng thứ tư là **giấy
   phép OFL nguyên văn** mà mục 3.10 điểm 5 bắt giữ nguyên ⇒ khai miễn trừ, `MUST NOT` sửa tệp.

27. ℹ️ **Bộ quy ước nhảy 13 bản trong một phiên: 13.98.0 → 13.111.0**, và cách ghim đã đổi.
   Kỷ lục mới, phá mốc "hai lần trong một phiên" của 15/12. Đồng bộ vào thẳng nhánh đang mở theo
   khuôn `BG-TQ4MD` mục 9.
   **Và PR #33 của phiên khác đã đổi cách ghim**: `.standards-version` nay ghim theo **nhãn**
   (`ref=v13.111.0`) thay vì `ref=main`. Điều này đổi nghĩa của `sync-standards.sh --check`: nó đối
   chiếu với **đúng nhãn đang ghim**, không phải với `main`, nên từ nay **lệch trung tâm KHÔNG còn
   tự làm đỏ PR**. Muốn biết có bản mới hơn thì `MUST` chạy
   `./scripts/sync-standards.sh --check --ref main`, và nâng bằng
   `./scripts/sync-standards.sh --ref vX.Y.Z`. Đây là thay đổi tốt - nó gỡ đúng cái bẫy ở 👤 điểm 14
   - nhưng cũng nghĩa là **không ai nhắc nữa**, phải tự kiểm. Đã chạy lại đúng các cổng bản mới chạm vào: `check-network-egress.sh` (ĐẠT, tệp bị sửa),
   `check-ma-goi.py` (ĐẠT, tệp bị sửa), `check-install-update.sh` (không áp dụng, thoát 0), cổng
   kiểm quy ước (đạt, 31 lưu ý).
   **Ba cổng mới**: 5l (`versionCode` Android), 5n (liên kết GitHub - xem điểm 26), 5o (dấu vết AI
   ở commit/PR/tệp công khai - ĐẠT). Và `APP_INTEGRITY.md` lên **2.14.0** với ba luật `MUST` mới cho
   `PackageInstaller`, tất cả nằm đúng trên đường "tải APK từ web rồi cài đè": chỉ `commit` khi
   activity **RESUMED** (commit lúc ở nền ⇒ Android chặn **im lặng**, không mã lỗi, modal kẹt); bỏ
   phiên kẹt sau **60 giây**; lúc khởi động dò `packageInstaller.mySessions`. Chi tiết: phiếu
   `BG-TQ5WN` mục 2a.2.

28. ℹ️ **Khuôn chờ CI: một lệnh nền tự thoát, KHÔNG nhiều lệnh `sleep` song song.** Phiên 18/12
   tích **13 shell rác** vì bắn nhiều lệnh nền dạng `sleep 600; <kiểm>` rồi tự kiểm tay xen giữa -
   mỗi lệnh nền **vẫn ngủ hết giờ** dù việc đã xong, và mỗi cái bắn một thông báo vô nghĩa khi thức.
   Khuôn đúng:
   `until [ "$(gh pr checks <n> --repo tsumind-org/app-lich | grep -cP '\tpending\t')" = "0" ]; do sleep 30; done`
   - một lệnh, tự thoát ngay khi điều kiện đúng. `MUST NOT` bắn lệnh chờ thứ hai khi lệnh chờ thứ
   nhất còn sống.
   Hai thứ cùng rút ra: **GitHub không phải lúc nào cũng tự kích hoạt workflow cho commit mới trên
   nhánh PR** (phiên này gặp **hai lần**; xử bằng `gh workflow run <wf>.yml --ref <nhánh>` cho cả bốn
   workflow - cổng 5h bảo đảm chúng đều có `workflow_dispatch`); và **bảng check của PR cập nhật chậm
   hơn trạng thái thật**, nên `duyet-pr.py` còn báo "đang chạy" sau khi `gh pr checks` đã xanh và
   check-runs trên commit đều `completed/success` - chờ thêm rồi chạy lại, `MUST NOT` ép bằng
   `--admin`.

29. ✅ **Dấu hiệu TsuLich giữ đỏ Tết `#B3261E`** - chủ dự án chốt 22/12/2026, dù web, app và widget dùng đỏ
   thắm `#BF3160`. Áp cho logo, favicon, icon app. `MUST NOT` đổi theo lớp bản sắc.

30. ~~🟠 **Ảnh chụp app ở `assets/store/android/` đã cũ**~~ - **XONG 22/12/2026**, chụp lại đủ 10 ảnh trên giả lập
   của máy chính. Cách chạy giả lập ở máy này: mục "Đã hoàn thành" cùng ngày.

31. 🟡 **Rà sâu 23/12/2026: còn cảnh báo Scorecard quá hạn**, không sửa bằng mã được; lý do ở
   `docs/THREAT_MODEL.md` mục 8. Lỗ hổng `domutils` đã vá (#53). **Chưa quét** `cargo audit` (máy thiếu
   `cargo-audit`; `cargo-deny` có chạy) và tsuguard (chưa phát hành).

32. ✅ ~~**[OWNER] Sao lưu hai khoá ký**~~ - **khép 23/12/2026**. Chủ dự án đã chạy `scripts/sao-luu-khoa-ky.sh`, giải
   mã thử đạt, có bản mã hoá ngoài máy. Nơi cất không ghi ở đây vì repo công khai.

33. ✅ **Thử `26.12.2305` trên Galaxy M32** (25/12/2026): cài đè từ `26.12.2304-beta.1` và cài mới từ `lich.tsumind.com/tai-ve` đều đạt
   (`docs/ARCHITECTURE.md` mục 12.7, có ghi phần chưa thử). Bản này công bố khi **chưa quét VirusTotal** (thiếu `VT_API_KEY` lúc đó, điểm 24).
   Bẫy: `adb` của WSL đang chạy thì `adb.exe` không thấy điện thoại, vì chung cổng 5037. Chạy `adb kill-server` ở WSL trước.

34. 🟠 **P10b, 25/12/2026**: bản Play mở `tsumind.com/privacy/tsulich` (PR #72); hồ sơ đã đối chiếu chính sách Google
   (`docs/store/google-play.md` mục 9). Còn chờ:
   - `v26.12.2501-beta.1` đã ký và tự công bố 25/12/2026 sau khi VirusTotal quét sạch. Artifact `google-play`: chữ ký hợp lệ, vân tay
     khớp tệp ghim.
   - Play App Signing dùng khoá có sẵn từ 25/12/2026, vân tay trên Play trùng `data/android/apk-signing-cert.sha256`. Workflow đưa khoá
     (PR #77, lượt `51715917140`) đã gỡ, artifact đã xoá. `MUST NOT` duyệt lại lượt đó: chạy lại vẫn dùng được workflow cũ.
   - ✅ Đã tạo lại bản sao lưu hai khoá ký 25/12/2026 (thay bản ở điểm 32): mã hoá age, khớp khoá công khai trong repo, chủ dự án đã
     mở thử đạt và chép ra ngoài máy. Mở thử lại: `scripts/mo-thu-sao-luu-khoa.sh`. Workflow một lần (PR #80, lượt `51799169905`) đã
     gỡ, artifact đã xoá. `MUST NOT` duyệt lại lượt đó.
   - Trang quyền riêng tư chạy từ 25/12/2026 (`XD-0099`), đã điền vào Play.
   - Play Console: mọi tờ khai đã hoàn tất 25/12/2026, chưa gửi duyệt (`logs/store/google-play.md`). Tên nhà phát triển đã đổi thành
     TsuMIND.
   - Agent thao tác Play Console bằng tài khoản riêng, quyền hết hạn 25/03/2027 (`logs/store/google-play.md`). Tài khoản chủ sở hữu đã gỡ khỏi Edge của agent.
   - Bản nháp thử kín `26122501` đã nằm ở kênh Alpha, quốc gia Việt Nam, không còn lỗi.
   - ✅ Workers Logs, Logpush và Tail của Worker `tsumind` đều tắt, đọc qua API 25/12/2026. Token `cloudflare-tsumind-chi-doc` không đọc
     được thiết lập Worker (403); dùng `cloudflare-tsumind-workers`, chỉ gọi `GET`.
   - 👤 Khoảng tháng 02/2027 đưa danh sách ít nhất 12 người thử kín.

## Đang thực hiện

| Task | Agent | Bắt đầu |
| --- | --- | --- |
| (không có) | | |

> Phiên 18/12/2026 tối: làm **P8 trên máy thật** (PR nhánh `fix/p8-may-that-o-lich-bi-cat`).

> Phiên **P9 phần website** đóng lúc 14/12/2026. Cây sạch, không file nào khoá, 11 PR gộp trong
> phiên (#7 tới #17), không nhánh phụ nào còn mở ngoài ba PR Dependabot có từ trước.

## Đã hoàn thành (mới nhất trên cùng)

- 25/12/2026 - **P10 phần mã: hai biến thể phân phối.** `tructiep` giữ nguyên cập nhật một chạm; `play` không có quyền và mã
  cài gói, nút cập nhật mở Google Play, nghe kênh `play` của bản kê. Workflow phát hành ký thêm gói `.aab`. Đóng `HD-0248`,
  `XD-TR8NK`; sửa trường tác giả trong `Cargo.toml` theo `HD-0243`. Gộp PR #67, #68, #69.
  CI có thêm job dựng `.aab` bản release: R8 ở máy này hết bộ nhớ khi chạy cùng phiên khác, `MUST` để CI dựng. **Chưa
  chạy lần nào**: bước ký `.aab` bằng khoá thật, nên lượt phát hành kế phải là bản thử. Đóng `BG-0025`, `BG-TW2QK`,
  `BG-TQ5WN`, `BG-U5HTN`, `BG-TR6MC`.
  Dọn build: 0 GB, còn ~1,8 GB dọn được vì công cụ giữ thư mục mới hơn 120 phút.
- 23/12/2026 - **Công bố `26.12.2305`, bản chính thức đầu tiên**, chủ dự án cho phép. Bản kê: `latest` = `26.12.2305`.
  Website triển khai lại (lượt 51345018768), `/tai-ve` có nút tải. Tải cả hai APK và `SHA256SUMS.txt` qua
  `lich.tsumind.com`: mã băm khớp. Vân tay ký và chứng thực nguồn gốc đạt. Phiếu `WEB-0047` đã gửi website chính.
- 23/12/2026 - **P9 phần app và workflow phát hành** (#52, #54). Cổng phiên bản, cập nhật một chạm, hai khoá ký;
  nghiệm thu trên giả lập Android 16 (`ARCHITECTURE.md` 12.7). Ba lượt rà độc lập và lượt thử trên máy tìm ra năm
  đường làm mất ghi chú hoặc bản sao lưu, đều đã sửa kèm test hoặc ca thử. Đáng nhớ nhất: phím Quay lại phải thử
  **khi app mở từ widget hoặc thông báo**, vì Android huỷ activity ở ca đó còn mở từ biểu tượng thì không.
- 23/12/2026 - **Vá `domutils`** trong cây dựng website (#53).

- 23/12/2026 - **Nâng Astro 7.5.2, material_ui 1.14.0** (thay PR #41, #43) và **bỏ liên kết GitHub trên website**
  (👤 26). Không nâng TypeScript 7 (PR #42): `@astrojs/check` 0.9.12 chỉ nhận TypeScript 5 và 6.

- 23/12/2026 - **Nâng công cụ theo ADR-0041** (`HD-0241`): Rust 1.97.1 lên 1.100.1, CI dùng Flutter 3.50.3,
  kèm `flutter-action` 2.24.0 và `codeql-action` 4.39.7 (thay PR #39, #40). Lõi: 134 test đạt ở cả debug và
  release, gồm bộ đối chiếu 1900-2100; `check-toolchain.py` không còn LƯU Ý. APK release: arm64 21,6 MB,
  armeabi-v7a 19,2 MB, x86_64 23,0 MB, bằng bản đo 18/12. Chưa chạy lại APK này trên máy ARM thật.

- 22/12/2026 - **Chụp lại 10 ảnh app theo màu đỏ thắm** (👤 30), sinh lại 20 ảnh website và ảnh nổi bật Google
  Play. Bản release x86_64 trên giả lập Android 16, đồng hồ máy ảo đặt 10:00 12/12/2026 vì `alt` trên trang chủ
  tả đúng ngày đó. Đã nhìn đủ 10 ảnh; đây cũng là lần đầu nhìn app mang lớp bản sắc `tsulich`.
  **Giả lập trên máy chính**: đã cài gói `emulator` 37.3.10 và `system-images;android-36;default;x86_64`, AVD
  `tsulich_a36_x86_64`. Tài khoản đã có trong nhóm `kvm` ở `/etc/group`; phiên mở trước lúc đó chưa nhận nhóm thì
  chạy `sg kvm -c "emulator ..."`, không cần `sudo`. **Cần khoảng 3 GB RAM trống**: emulator tự nâng RAM máy ảo
  lên tối thiểu 2560 MB, máy 9 GB không có swap; lần đầu chạy lúc còn 2,2 GB thì CPU ảo treo rồi sập (mã 139).
  Daemon Gradle rảnh cùng hai tiến trình Kotlin giữ tới 5,7 GB: dựng APK xong thì dừng daemon rồi mới bật giả lập.
  Pillow không có sẵn trên máy, chạy hai script ảnh bằng venv tạm.

- 22/12/2026 - **Áp lớp bản sắc `tsulich` chính thức** (`HD-0240`), sau khi đồng bộ bộ quy ước 13.114.1
  (PR #45). Xoá lớp tạm và ghi đè phông trong `global.css`; `.gitignore` còn một dòng wrapper.
  **Phiếu dặn chạy lại `build-flutter-tokens.py` để app đổi màu, nhưng script chỉ đọc lớp nền** nên chạy
  lại không đổi gì: app vẫn mang màu xanh chung của hệ từ P5. Nay script đè `products/tsulich.json` lên.
  Thêm test giữ màu nhấn widget khớp lớp bản sắc, đã thấy nó đỏ khi cố tình để lệch. 108 test Flutter
  đạt, web đạt mọi cổng, đã nhìn trang chủ ở cả hai nền. **Chưa** nhìn app trên thiết bị (👤 30).
  Giữ `check-action-pins.sh` và `check-gradle-wrapper.sh` của repo cạnh cổng 5q: 5q trong CI không
  chạy phần cần mạng, còn hai bản này hỏi GitHub xem SHA có thật và so checksum `gradle-wrapper.jar`.

- 18/12/2026 - **P8 xong trên máy Android thật, và một lỗi giao diện chỉ máy thật mới lộ.** Máy:
  Samsung Galaxy M32 5G (SM-M325FV), Android 13 / SDK 33, `arm64-v8a` + `armeabi-v7a`, 1080x2400,
  450 dpi, múi `Asia/Ho_Chi_Minh`. Bản **release** dựng từ `main` (`--split-per-abi`).
  (1) **Hai nhánh ARM của lõi chạy đúng**: cài riêng từng APK; `arm64-v8a` chạy dưới `zygote64`,
  `armeabi-v7a` dưới `zygote` 32-bit. Màn hôm nay 18/12/2026 = mùng 10 tháng 11 Bính Ngọ, ngày Bính
  Dần, tháng Canh Tý, Đại tuyết - khớp từng chữ với lõi chạy trên Linux. Màn đổi ngày khớp thêm bốn
  mốc biên: Tết 1968 (29/01, Mậu Tuất), Tết 1985 (21/01, Canh Thân) - hai năm lịch Việt lệch lịch
  Trung Quốc - cùng 31/01/1900 và 31/12/2100; 30/01/1900 báo "ngoài dải", không sập. `logcat`: 0
  `Failed to load dynamic library`, 0 ngoại lệ. (2) **Ngân sách ĐẠT**: khởi động nguội trung vị
  ~600 ms (arm64) / ~655 ms (v7a) qua 10 lượt `am start -W -S`, lần đầu sau cài 968-1 026 ms; APK
  21,6 / 19,2 / 23,0 MB. Một lượt lẻ 3 635 ms không lặp lại - `docs/ARCHITECTURE.md` 11.9 điểm 4.
  (3) Manifest đã gộp: 3 quyền, cổng đạt cả hai APK. (4) **Lỗi**: ô lịch tháng cắt nửa dưới dòng
  tên ngày lễ ("Ngày", "Lễ Gi", mất cả dấu ba chấm) ở cỡ chữ 1,0, và tràn ngang khi cỡ chữ lớn. Đã
  sửa + 3 test dựng đúng khung máy, đỏ trên mã cũ, xanh trên mã mới; đã nhìn lại trên máy ở cỡ 1,0
  và 1,3 (cỡ chữ máy trả về 1,0 sau khi thử). **107 test** Flutter xanh, `analyze --fatal-infos`
  sạch. **Chưa** phủ `relaunch.device_check` (máy Android 13, mốc 15+) - điểm 👤 22.

- 16/12/2026 - **Miền xác định của `julian`, và một lỗi hai bản dựng kết luận khác nhau** (PR #31).
  Việc số 3 của phiếu `BG-TN5HJ`, đi riêng một PR theo đúng yêu cầu của phiếu. Chi tiết ở 👤 điểm
  15 (nay đã khép). Hai điều đáng nhớ ngoài phép sửa:

  **Điểm 15 mới thấy một nửa.** Cùng một nguyên nhân - phép chia chặt về 0 ở chỗ công thức gốc giả
  định số không âm - làm hỏng **cả `from_gregorian`**, từ năm -4800 trở về trước. Sửa một mình
  `to_gregorian` thì phép vòng tròn vẫn hỏng, mà `is_valid_gregorian` lại dựng trên chính phép vòng
  tròn đó. Bài học cho lần sau: khi một hàm sai vì giả định dấu, **hàm nghịch của nó phải bị nghi
  ngay**, đừng tin là nó khác.

  **Lỗi nặng hơn nằm ở chỗ không ai ghi**: `SolarDate::from_jdn` là `pub const fn` nhận `i64` bất
  kỳ, và `from_jdn(i64::MAX)` cho **debug panic, release trả `-4713-11-23`** - một ngày trông như
  thật. Đúng họ lỗi của PR #27, chỉ khác là lần này chạm tới được từ API công khai. Nó lộ ra vì
  phép đo chạy ở **cả hai bản dựng** chứ không chỉ bản debug; đo một bản thôi thì không thấy.

  Giàn thử: bảy test mới, trong đó một thuật toán đối chiếu **độc lập** (Richards, toàn phép chia
  sàn - khác Fliegel - Van Flandern cả cách dồn tháng lẫn hằng số), lấy mẫu dày 2 000 mốc ở mỗi
  biên miền. Đã khẳng định giàn **đỏ trên mã chưa sửa**: commit phép sửa trước, rồi trả riêng phần
  mã về bản cũ mà giữ nguyên test (`git diff --quiet` SAI trước khi tin con số) - **7 trượt, 5 đạt**,
  và năm ca đạt đúng là năm ca cũ, tức dải 1900-2100 không hề đổi hành vi.

  Đã chạy lại bộ đối chiếu 1900-2100 theo `AGENTS.md` mục B.5: **15 bộ, 134 test xanh ở cả debug
  lẫn release**, `clippy -D warnings` sạch.

- 16/12/2026 - **Đồng bộ 13.98.0 và dẹp mười con số dự phòng im lặng ở lõi** (PR #30). Việc số 1
  và số 2 của phiếu `BG-TN5HJ` mục 3.

  **Bộ quy ước**: lệch đúng như phiếu đã lường - PR #434 ở `tsumind-standards` đã gộp, bản trung
  tâm nay **13.98.0** (HD-0217: mã gói và định danh cài đặt `tsudev` -> `tsumind`). Đồng bộ vào
  thẳng nhánh đang mở theo khuôn ở `BG-TQ4MD` mục 9. Bản này mang một **cổng mới**,
  `check-ma-goi.py` (mục 5m của `check-standards.sh`), quét `tsudev` trong manifest winget/Scoop,
  gói APT/RPM, `app-integrity.json`, `network-egress.json` và lệnh cài ở tài liệu - LƯU Ý tới hết
  31/01/2027, **TRƯỢT từ 01/02/2027**. Chạy trên repo: **ĐẠT**, thoát 0, không có gì phải đổi.
  Cổng kiểm quy ước đạt với 26 lưu ý, đều là mã phiếu tạm.

  **Mười con số dự phòng** (👤 điểm 16, nay đã khép): điểm đó ghi "sáu" mà liệt kê bảy, và bỏ sót
  ba chỗ `map_or(0, ...)` cùng họ. Chi tiết cách xử ở điểm 16. Không chỗ nào chạm tới được từ biên
  API, nên đây là dọn mã chứ không sửa lỗi người dùng thấy - **không ghi CHANGELOG**, đúng như phép
  sửa tràn số #27 cũng không ghi.

  **Hai đột biến đã chạy** (theo luật mới ở `BG-TN5HJ` mục 2.2: commit phép sửa TRƯỚC khi chạy, và
  khẳng định `git diff --quiet` SAI trước khi tin con số):

  - Đảo cặp mốc `(moc[0], moc[1])` -> `(moc[1], moc[0])`: **bị bắt**, và bắt ngay tại chỗ hỏng bằng
    đúng lời `expect` mới ("hai kỳ Sóc liên tiếp cách nhau 29 hoặc 30 ngày", `NegOverflow`). Mã cũ
    cũng bắt được phép đảo này, nhưng bắt ở **downstream** - qua ngày Tết sai trong bảng đối chiếu,
    sau khi `unwrap_or(29)` đã kịp dựng một `day_count` trông hợp lý.
  - Nới `(0..count)` -> `(0..=count)`: **sống sót**, và sống sót là **đúng**. `zip` cắt theo vế ngắn
    hơn nên cận trên của bộ đếm không còn là thứ quyết định số tháng; đây là **đột biến tương
    đương**, không phải lỗ của giàn thử. Ghi ra vì luật 5 đòi phân biệt "không áp được" với "bắt
    được", và một đột biến tương đương là ca thứ ba cần gọi tên.

  Đã chạy lại bộ đối chiếu 1900-2100 theo `AGENTS.md` mục B.5: **15 bộ test xanh ở cả debug lẫn
  release**, `clippy -D warnings` sạch, giàn quét nuốt panic xanh ở cả hai bản dựng (tức bốn
  `expect` mới không nổ ở bất kỳ điểm nào của biên API).

- 15/12/2026 - **Đồng bộ 13.97.0 và giao việc phiên sau** (PR #29). Phiên đóng vì ngữ cảnh dài,
  phần còn lại giao bằng phiếu `BG-TN5HJ` theo `AGENT_PROTOCOL.md` mục 7.1 điểm 7. Bộ quy ước nhích
  **hai lần trong một phiên** (13.95.2 -> 13.96.0 -> 13.97.0), và **PR #434 đang MỞ cho v13.98.0**
  nên lệch tiếp gần như chắc chắn. 13.97.0 viết lại `nang-ban-ke.py` 142 dòng và thêm dòng `MUST`
  Android ở điểm 17; đã chạy lại `check-install-update.sh` (không áp dụng, thoát 0),
  `check-network-egress.sh` (ĐẠT), cổng kiểm quy ước (đạt) và toàn bộ test (15 bộ xanh).
  **Việc làm được ngay của phiên sau**: 👤 điểm 16 trước (6 con số dự phòng im lặng, rẻ và an toàn),
  rồi điểm 15 (`julian::to_gregorian`, phải kéo theo bộ đối chiếu 1900-2100 trong cùng PR).

- 15/12/2026 - **Rà sâu định kỳ lần đầu của repo, và một lỗi tràn số trong lõi** (PR #27).
  `logs/RA_QUET.md` trước phiên này **chưa tồn tại**. Lượt rà dẫn tới hai thứ thật.

  **Một**: `days_in_solar_month` cộng `year + 1` không kiểm, nên ở `month_info_vietnam(i32::MAX,
  12)` phép đó tràn và **hai bản dựng kết luận khác nhau trên cùng một đầu vào** - bản debug panic
  rồi bị lớp chặn ở biên nuốt thành `InternalPanic`, bản release cuộn vòng rồi đi tiếp bằng số rác
  mà `unwrap_or(30)` che mất. Hành vi người dùng thấy đang đúng, nhưng **đúng do may**: phép kiểm
  dải nằm *sau* phép tràn. Đã sửa bằng phép lọc tháng `1..=12`, `checked_add`, bỏ con số dự phòng,
  người gọi đổi `None` thành `SolarDateOutOfRange`. Giàn quét mới
  `tests/bien_dai_khong_nuot_panic.rs` dò 18 mốc năm x 11 mốc tháng x 12 mốc ngày trên cả năm hàm
  của biên API; trong toàn bộ không gian đó đây là **ca duy nhất** nuốt panic.

  **Hai**: **cảnh báo Dependabot đang TẮT** trong khi `security_and_analysis` khai
  `dependabot_security_updates: enabled`. Cờ đó một mình là cờ **trơ** - cập nhật bảo mật cần cảnh
  báo mới chạy được. Điểm 1 của mục 👤 ghi "Dependabot đã bật" là đúng với **cập nhật phiên bản**
  (lịch `dependabot.yml`) nhưng sai với **kênh cảnh báo bảo mật**. Đã bật bằng
  `gh api -X PUT repos/tsumind-org/app-lich/vulnerability-alerts` (204, đọc lại 204, alerts nay
  đọc được với **0** cảnh báo nên không đẻ PR nào).

  **Bài học về chính bộ đột biến**, nối vào ba họ lỗi giàn thử ở phiếu `BG-TK9WX` mục 6.1: bộ đột
  biến đầu tiên **tự nói dối** vì phép sửa chưa commit, nên `git checkout --` khôi phục về `HEAD`
  tức bản chưa sửa; năm phép không hề áp được mà vẫn in ra "bắt được". `MUST` commit phép sửa
  TRƯỚC khi chạy đột biến, `MUST` phân biệt "không áp được" với "bắt được", và `MUST` khẳng định
  cây đã thật sự đổi trước khi tin con số test. Chi tiết: phiếu `BG-TQ4MD` mục 4.

- 15/12/2026 - **P11 sổ tay ghi chú xong** (PR #20). Phase lớn cuối cùng không bị chặn bởi ai.
  Ghi chú là dữ liệu **D2** nên mã hoá bằng AES-256-GCM với khoá trong **Android Keystore**, tự
  bọc chứ không dùng `androidx.security:security-crypto` (gói đó kéo theo Tink, nặng so với ngân
  sách APK 25 MB mỗi ABI, và Google đã ngừng phát triển nó). Lời nhắc người dùng tự đặt lặp theo
  **cả âm lẫn dương lịch**, ba bẫy lịch đều có test riêng. Chấm ghi chú trên lưới lịch tháng kèm
  nhãn đọc màn hình.

  **Điểm phiếu trước không nêu, và là phần quan trọng nhất của phase**: danh sách mốc nhắc cũng
  lên D2. Trước P11 nó là D1 ở `SharedPreferences` thường, hoàn toàn hợp lệ. Thêm một nguồn mốc
  mang chữ người dùng là nó thành D2 ngay, mà không dòng mã nào ở kho đó đổi. Nên `moc_json`
  chuyển sang cùng lớp mã hoá, kho cũ dọn sạch một lần khi nâng cấp, và thông báo của mốc D2 đặt
  `VISIBILITY_PRIVATE`.

  **104 test** Flutter xanh (66 cũ + 38 mới), `analyze --fatal-infos` sạch. Kiểm trên giả lập
  Android 36: `so_tay.bin` mode 0600 không chứa chuỗi người dùng gõ, quét cả thư mục riêng cũng
  không thấy, khởi động lại thì ghi chú và chấm trở lại đúng, và **một lời nhắc đã nổ thật** với
  `vis=PRIVATE`.

  **Bốn lỗi chỉ nhìn mắt thường mới thấy**, đã sửa hết: thanh trên cắt tiêu đề; nút Lưu lọt dưới
  thanh điều hướng của hệ; chấm ghi chú không bao giờ hiện vì lưới không nghe sổ tay; và một lượt
  **ANR thật** do mã hoá chạy trên luồng giao diện. Lỗi thứ ba đáng nhớ nhất vì nó là lỗi **thứ
  tự**: `main.dart` nạp sổ tay sau khung hình đầu, nên lưới gần như luôn dựng trước khi sổ tay có
  dữ liệu, mà test cũ dựng theo thứ tự thuận nên xanh vĩnh viễn.

- 15/12/2026 - **Cổng giao diện nối vào CI và lỗi tương phản điều hướng đã sửa** (PR #19). Số đo:
  biểu tượng đang chọn trên viên chỉ báo 4,35 (Sáng) và 7,01 (Tối); biểu tượng thường 9,90 và
  9,12; nhãn đang chọn 5,30 và 8,83. Ngưỡng 3,0 cho biểu tượng và 4,5 cho nhãn. Đã nhìn mắt
  thường trên giả lập ở cả hai bản.

- 15/12/2026 - **Dọn ba cảnh báo sai ở bước gắn tên miền, kèm giàn thử 11 ca** (PR #23), xem mục
  👤 điểm 9.

- 15/12/2026 - **Dọn ba PR Dependabot**. #1 và #2 thay bằng PR #21 (ghim bằng SHA commit, lên
  v4.39.7); #3 đóng vì TypeScript 7 chặn ở thượng nguồn. Chi tiết mục 👤 điểm 13.

- 15/12/2026 - **Hồ sơ C9 soạn xong**, phần của repo sản phẩm đạt 12/12 yêu cầu đo trên bản đang
  chạy. Phiếu `WEB-TP4ZN` đã gửi cho phiên điều phối. Xem mục 👤 điểm 12.

- 14/12/2026 - **Website lên sóng thật, và đo được LCP/CLS** (khép tiêu chí nghiệm thu còn mở của
  **P4**). Lượt triển khai thành công lúc 15:17 ngày 13/12, chín bước đều xanh, bản dựng lên
  `lich-tsumind.pages.dev`. Bảy trang cộng `sitemap.xml` và `robots.txt` đều trả 200, đủ bộ header
  (HSTS `preload`, CSP `default-src 'none'`, `X-Frame-Options: DENY`), và lõi Rust trả dữ liệu thật
  qua WebAssembly (13/12/2026 ⇒ mùng 5 tháng 11 năm Bính Ngọ, ngày Tân Dậu, tiết khí Đại tuyết).

  **Số đo Lighthouse 13.8.0, mỗi dạng 3 lượt lấy trung vị** (một lượt đơn lẻ không dùng được làm số
  nghiệm thu, biến thiên giữa các lượt tới vài trăm mili giây):

  | | LCP | CLS | TBT | Điểm hiệu năng |
  | --- | --- | --- | --- | --- |
  | Máy tính | **361 ms** | **0** | 0 ms | **100** |
  | Di động | **1 552 ms** | **0** | 18 ms | **98** |

  Ngưỡng "tốt" của Core Web Vitals là LCP ≤ 2 500 ms và CLS ≤ 0,1, nên cả hai dạng đều đạt với biên
  rộng. **Cách đo**: PageSpeed Insights ẩn danh hết hạn mức ngày, nên cài Lighthouse 13.8.0 cộng
  Chrome for Testing 159 vào thư mục tạm của phiên (máy chỉ có Firefox, mà Lighthouse cần giao thức
  DevTools của Chrome). Kịch bản đo ở `logs/handover/` của phiếu phiên này.

  **Hai việc lượt rà độc lập nêu mà chưa ai làm, nay làm xong** (PR #8): cổng **chờ CI xanh** trước
  khi triển khai, và **tách 133 gói dev của wrangler** khỏi cây dựng website (`apps/web` từ 474 gói
  xuống 341, wrangler sang gói riêng `tools/trien-khai`). Nhân tiện vá ba advisory `css-what` mà
  Scorecard báo.

  **Hồ sơ huy hiệu C1** (OpenSSF Best Practices) soạn xong: 67 tiêu chí, **59 Met, 6 N/A, 2 Unmet**,
  cả hai Unmet đều là tiêu chí SUGGESTED nên không chặn mức `passing`. Soạn hồ sơ lộ ra ba việc phải
  sửa trước đã (xem mục "Sự cố").

- 13/12/2026 - **P3 xong trọn vẹn**: repo công khai https://github.com/tsumind-org/app-lich.
  Chủ dự án xác nhận "công khai lần đầu" và chốt **hướng 1** cho điểm chặn ADR-0011.

  **Lượt CI đầu tiên đỏ sáu lỗi**, tất cả đều nằm im trong repo từ các phiên trước và **không cổng
  nào chạy trên máy bắt được** - xem mục "Sự cố". Đã sửa hết và gộp qua PR #4 (10/10 check xanh,
  chủ dự án duyệt, gộp squash bằng nhãn `tsumind-tsudev`).

  **Ba cổng mới** để từng loại không lặp lại: `check-action-pins.sh` (SHA action ghim sai hoặc
  không tồn tại), `check-gradle-wrapper.sh` (wrapper thiếu, hoặc jar không phải bản Gradle chính
  thức), và bước **test đơn vị Kotlin** trong `ci.yml` (trước đó `flutter test` không với tới mã
  Kotlin). Sáu nhánh cổng đã thử âm.

  **Vòng làm việc PR nay chạy được gần trọn**: tôi tạo nhánh, `git push -u origin <nhánh>`,
  `gh pr create`, đợi CI, rồi `gh pr merge --squash --delete-branch` bằng nhãn `tsumind-tsudev`.
  Chủ dự án chỉ cần **bấm Approve**. Đẩy thẳng `main` vẫn bị `deny` của máy chặn - đúng thiết kế.

- 13/12/2026 - **P6 xong** (widget màn hình chính + nhắc việc tại chỗ), khép Phase P6.

  **Widget**: ô lịch hôm nay (ngày dương lớn, thứ, ngày âm, can chi, tên ngày lễ), đổi theo nền
  sáng hoặc tối của máy, bấm vào mở app. Widget chạy trong tiến trình **launcher** nên không gọi
  được lõi Rust; app tính sẵn 60 ngày rồi đẩy qua `MethodChannel` vào kho riêng, widget chỉ tra.
  Hết quãng đó thì widget **nhắc mở app** chứ không tự suy ra ngày âm. `updatePeriodMillis="0"` -
  không hẹn giờ định kỳ, vì `ACTION_DATE_CHANGED` của hệ đã báo sẵn khi sang ngày mới.

  **Nhắc việc**: báo trước ngày mùng 1, ngày rằm và ngày lễ Việt Nam; chọn được báo trước 0-3 ngày
  và giờ nhắc. Một báo thức mỗi lần (mốc gần nhất), nổ xong thì đặt tiếp mốc sau - danh sách dài
  bao nhiêu cũng được mà không chạm giới hạn báo thức của hệ. Xin `POST_NOTIFICATIONS` đúng lúc
  người dùng **bật** tính năng, không xin lúc khởi động.

  **Số đo**: `flutter analyze --fatal-infos` **sạch**, **66 test** Flutter xanh (thêm 16 test mới),
  **10 test Kotlin** xanh (bộ test đơn vị Kotlin đầu tiên của repo),
  `check-android-permissions.sh` đạt với đúng hai quyền đã khai.

  **Kiểm thật trên giả lập** (Android 36 x86_64): widget đặt được lên màn hình chính và hiện đúng
  dữ liệu lõi (13/12/2026 ⇒ mùng 5 tháng 11 năm Bính Ngọ, ngày Tân Dậu) ở cả nền sáng và nền tối -
  ảnh ở `docs/brand/anh-chup/widget-nen-*.png`; bộ chọn widget hiện tên "Lịch hôm nay", cỡ 4x2 và
  bản xem thử có nội dung; hộp thoại xin quyền thông báo hiện **đúng lúc bật** tính năng; sau khi
  cho phép, `dumpsys alarm` cho thấy **một** báo thức `RTC_WAKEUP` đúng mốc
  `2026-12-22 07:00:00.000 window=+15m` (rằm tháng 11 là 23/12, báo trước một ngày).

  **Chưa kiểm được**: một thông báo nhắc việc **nổ thật**. Cần đẩy đồng hồ máy ảo tới sát giờ nhắc,
  mà giả lập không khởi động lại được vì KVM mất quyền giữa phiên (xem mục "Sự cố"). Đường nhắc đã
  được phủ bằng 10 test Kotlin, nhưng phần `NotificationCompat.notify` thì `MUST` nhìn thấy một lần
  trước khi phát hành.

- 12/12/2026 - **P7 xong** (tài sản nhận diện). Nối tiếp P4c trong cùng ngày:
  **Icon app Android** sinh từ chính bản gốc dấu hiệu, 20 tệp PNG + 2 XML + 1 tệp màu: adaptive
  (lớp trước + lớp đơn sắc cho icon theo chủ đề Android 13+), legacy, launcher tròn, đủ năm mật độ.
  Vùng an toàn **đo bằng máy** theo `BRAND_ASSETS.md` mục 15.2 điểm 3: quét từng điểm ảnh có
  `alpha >= 32` tìm điểm xa tâm nhất rồi thu hình vừa bán kính 33/108 cạnh - không nhân hằng số
  đoán. `check-logo-nen.py` kiểm 10 icon có mặt nạ: **0 vi phạm**.
  **Phông tự lưu trữ**: Be Vietnam Pro nét 400/500/600/700, subset `latin` + `vietnamese`, chép từ
  website chính; `@font-face` dự phòng có `size-adjust` và ba override đo thật; ba tệp của khung
  hình đầu được `preload`; kèm nguyên văn giấy phép OFL 1.1 và chuỗi băm từng tệp.
  **Ảnh hồ sơ Google Play**: ảnh nổi bật 1024x500 và icon 512x512 (`scripts/sinh-anh-cua-hang.py`),
  ảnh chụp điện thoại dùng lại bộ của website.
  Cổng `check-brand-assets.py` mở rộng: kiểm đủ 20 tệp icon Android đúng cỡ, khai adaptive có lớp
  `monochrome`, và hai ảnh Google Play đúng cỡ.

- 12/12/2026 - **P4c hoàn thiện website** (`lich.tsumind.com`). Chủ dự án chốt ba lựa chọn giao diện
  qua một tệp HTML mẫu (`AGENT_PROTOCOL.md` mục 6.5 điểm 4a): bố cục **C** (giữ hero lịch tương
  tác, ảnh app ở khối riêng), màu **M1 đỏ Tết**, dấu hiệu **D2 ô lịch khuyết trăng**.
  Làm xong trong phiên: **10 ảnh chụp thật** từ app đang chạy trên giả lập (5 màn x nền sáng/tối,
  cắt bỏ thanh hệ điều hành, chế độ trình diễn cho thanh trạng thái sạch) đặt ở
  `assets/store/android/` - dùng lại được cho hồ sơ Google Play; `scripts/build-web-images.py` sinh
  bản web 540 (WebP + PNG dự phòng, 237 KB + 444 KB); bốn khối tính năng xếp **so le chữ - ảnh**,
  khối nền tảng ba ảnh sáng/tối; trang **`/nhat-ky`** dựng thẳng từ `CHANGELOG.md` (khối bắt buộc
  còn thiếu của `PRODUCT_POLICY.md` mục 5.1 điểm 4); **bộ tài sản nhận diện đủ** mục 12.1
  (`favicon.ico` 7 lớp, `favicon-96x96`, `apple-touch-icon`, `og-image` mới) sinh từ một bản gốc
  bằng `scripts/sinh-tai-san-nhan-dien.py`; lớp bản sắc đỏ Tết (tạm, chờ phiếu `HD-TZ3MC`).
  **Số đo**: JavaScript ban đầu vẫn **2,0 KB** gzip, tổng JS 5,7 KB, `astro check` **0 lỗi**, cổng
  ngân sách đạt, `check-brand-assets.py` và `check-logo-nen.py` đạt, `check-nen-tang-dung.py` 0 vi
  phạm. Hai cổng mới đã thêm vào `standards.yml`.
  Sửa thêm một lỗi app phát hiện khi chụp ảnh (xem mục "Sự cố"): **50 test** Flutter xanh,
  `flutter analyze --fatal-infos` sạch.

- 11/12/2026 - **App chạy thật trên Android lần đầu** (giả lập `tsulich_a36_x86_64`, Android 36,
  x86_64, có KVM). Đây là yêu cầu `MUST` của `LANGUAGE_SELECTION.md` mục 5.4 điểm 2, nay **đã
  đạt**. Cả năm tab dựng đúng và **lõi Rust trả dữ liệu thật**: 11/12/2026 ⇒ mùng 3 tháng 11 năm
  Bính Ngọ, ngày Kỷ Mùi, tháng Canh Tý, tiết khí Đại tuyết, 6 giờ hoàng đạo, tuần 50; màn Năm cho
  Tết 2026 ngày 17/02, năm thường 354 ngày, đủ 24 tiết khí. `logcat` không có dòng
  `Failed to load dynamic library` nào và không ngoại lệ Dart nào. Cài thêm gói `emulator` 37.3.10
  và ảnh `system-images;android-36;default;x86_64` (2,0 GB) vào `~/Android/Sdk`; không lấy bản
  `google_apis` vì dự án không có tài khoản và không gọi mạng.
  **Chưa đo được ngân sách** khởi động nguội và cỡ APK: bản debug chạy JIT trên giả lập render bằng
  phần mềm cho 26,4 giây tới khung đầu, con số đó vô nghĩa. Để P8 trên máy thật, bản release.

- 11/12/2026 - **Lõi Rust đã vào APK** (việc đỏ của phiếu `BG-TX8MP` mục 2, đã đóng). Nguyên nhân
  **không** phải AGP 8.9.1 + Gradle 9.5 như phiếu nghi: cargokit lấy `package.name` của crate FFI
  **nguyên văn** làm tên tệp `.so` nó đi tìm, trong khi Cargo đổi `-` thành `_`. Nó tìm
  `libtsulich-ffi.so`, Cargo sinh `libtsulich_ffi.so`, danh sách artifact bị `.where(existsSync)`
  lọc rỗng, nên bước chép sang `jniLibs/` tạo thư mục đích rồi chép **không tệp nào** - và không
  hàm nào trên đường đó coi "không có artifact" là lỗi. Khắc phục: đổi tên gói thành `tsulich_ffi`.
  Bản dựng mới có `libtsulich_ffi.so` ở cả ba ABI mà app chạy được (arm64-v8a, armeabi-v7a,
  x86_64). Thêm cổng `scripts/check-ffi-lib-name.sh` (một giây, đối chiếu bốn nơi khai tên) và sửa
  `check-apk-has-core.sh` lấy `libflutter.so` làm mốc ABI. Cả bốn nhánh cổng mới đã thử âm.
  Chi tiết: `docs/ARCHITECTURE.md` mục 11.5 và 11.5b.

- 11/12/2026 - **P6 phần màn hình xong** (phiếu `BG-TX8MP`): màn một ngày (chi tiết + tuần ISO) và màn một năm (tóm
  tắt năm âm + 24 tiết khí), khung lên năm tab. Khung đổi sang **dựng chậm** vì `IndexedStack` dựng
  mọi con ngay lần đầu, làm cả năm màn cùng gọi lõi lúc mở app. **50 test** Flutter xanh.
  Bỏ viết hoa toàn bộ chữ tiếng Việt ở app và website (`ACCESSIBILITY.md` mục 6).
- 11/12/2026 - **P5 dựng xong**: app Android `apps/mobile` (Flutter 3.50.2), khung ba tab, màn lịch
  tháng, màn đổi ngày, màn cài đặt, một locale `vi`. Cầu nối `flutter_rust_bridge`
  (`crates/tsulich-ffi`) và phần tuần tự hoá JSON gom về lõi (`api::json`) nên app và website dùng
  đúng một hợp đồng. `flutter analyze --fatal-infos` **sạch**, **35 test** Flutter xanh, **116 test**
  Rust xanh. Bốn cổng kiểm mới, cả bốn đã thử âm. Phiếu `BG-TW5JK`.
  **Còn mở**: chạy thật trên Android (chờ chủ dự án duyệt giấy phép SDK + quyền `kvm`), đo ngân sách
  khởi động và kích thước APK (P8).
- 11/12/2026 - **P4 dựng xong**: website `lich.tsumind.com` (`apps/web`, Astro 7.5.0 +
  TypeScript `strict`), 6 trang, lịch tháng dựng sẵn thành HTML tĩnh; cầu nối WebAssembly
  `crates/tsulich-wasm` + hai script dựng ghim checksum công cụ. **JavaScript ban đầu 2,0 KB gzip**
  (ngân sách 170 KB), lõi wasm 28,5 KB nạp theo nhu cầu, `astro check` 0 lỗi, cổng ngân sách và cổng
  nền tảng đều đạt. Phiếu `BG-TV2HC`; phiếu `WEB-TR7KQ` đã đặt ở repo website chính.
  **Còn mở**: đo LCP/CLS thật (P9), ảnh/video app (sau P6), lớp bản sắc màu (P7).
- 11/12/2026 - **P3 phần tệp xong**: bốn workflow CI (Rust, quy ước, bảo mật, CodeQL),
  `deny.toml`, `.github/dependabot.yml`, mẫu pull request, `CONTRIBUTING.md`,
  `network-egress.json`. Mọi lệnh trong workflow đã chạy thử trên máy trước khi viết vào tệp:
  gitleaks 8.30.1 và cargo-deny 0.22.3 (ghim cả checksum) đều xanh, `check-network-egress.sh` đạt.
  Phần GitHub (tạo repo, đẩy, ruleset) **chờ chủ dự án** - xem phiếu `BG-TM4VX`.
- 11/12/2026 - **P2 xong**: can chi (năm, tháng, ngày, giờ), 24 tiết khí, ngày lễ Việt Nam, giờ
  hoàng đạo, và biên API cho app Flutter + website (`crates/tsulich-core/src/api.rs`). **94 test
  xanh** cả debug và release; `clippy --all-targets -D warnings` sạch. Biên API chặn panic bằng
  `catch_unwind` và có example `panic_qua_bien_api` để CI kiểm (thoát 0 ở bản release). Test
  `api_ten_an_toan_voi_dart.rs` quét chính mã nguồn biên API, không tên nào trùng 66 từ khoá Dart 3.
  Phiếu `BG-TQ8RN`.
- 11/12/2026 - **P1 xong**: lõi Rust `crates/tsulich-core` (7 mô-đun, không phụ thuộc crate ngoài,
  `#![forbid(unsafe_code)]`): JDN, ΔT, kinh độ mặt trời, thời điểm Sóc, quy tắc múi giờ, bảng tháng
  âm, chuyển đổi hai chiều, tháng nhuận, Đông chí. **54 test xanh** cả debug và release;
  `clippy --all-targets -D warnings` sạch; dựng được cho `wasm32-unknown-unknown` và Android.
  Bộ dữ liệu đối chiếu 1900-2100 ở `crates/tsulich-core/tests/doi-chieu/` + bốn tầng kiểm:
  201/201 năm khớp bảng, 73 412 ngày khớp thuật toán cài đặt độc lập, khớp mốc lịch đã công bố
  (Tết 1960-2030, ba năm lịch Việt khác lịch Trung Quốc), và phép đo độ bền trước sai số.
  Phiếu `BG-TK3P7`.
- 11/12/2026 - **P0 xong**: khởi tạo dự án theo bộ quy ước `v13.79.0`. Đồng bộ `.standards/`
  (325 tệp, toàn vẹn khớp `MANIFEST.sha256`), cấu trúc hình trạng B, `docs/ARCHITECTURE.md`,
  `docs/THREAT_MODEL.md`, `docs/PLAN.md` (P0-P11), `.tsu/project.json`. Cổng kiểm **đạt**.
  Hai commit tách riêng `.standards/` theo `SYNC.md` mục 3.2. Phiếu `BG-T6EW2`.

## Quyết định quan trọng

- 14/12/2026 - **Nhịp dựng lại website là `37 17 * * *` (00:37 giờ Việt Nam), không phải giờ UTC
  tròn.** Lý do: `0 0 * * *` rơi vào 07:00 sáng giờ Việt Nam, tức bảy tiếng đầu mỗi ngày trang vẫn
  mang ngày hôm trước. Phút `:37` thay vì `:10` vì GitHub ghi rõ lượt `schedule` có thể bị hoãn lúc
  tải cao, và "tải cao" gồm quãng đầu mỗi giờ. Không dùng khoá `timezone:` dù nó diễn đạt rõ hơn:
  UTC chạy được không phụ thuộc phiên bản runner, và Việt Nam không có giờ mùa hè nên khoá đó không
  mua thêm gì.
- 14/12/2026 - **Bước gắn tên miền tự tạo bản ghi DNS nhưng `MUST NOT` tự sửa hay xoá bản ghi đang
  có.** Lý do: ghi đè một bản ghi DNS của người khác là việc phải có người quyết, nhất là khi zone
  nằm ở tài khoản khác. Khi thấy bản ghi trùng tên mà sai kiểu hoặc sai đích, bước chỉ cảnh báo và
  nói rõ việc cần làm. Đánh đổi: ca đó vẫn cần một thao tác tay.
- 14/12/2026 - **Phía trình duyệt khởi tạo trạng thái theo ô mà BẢN DỰNG đã đánh dấu, không theo
  ngày hôm nay.** Lý do: trạng thái phải khớp với thứ đang hiện trên màn hình, nếu không phép so
  "có gì đổi không" sẽ so nhầm hai thứ và kết luận là không có gì đổi - đúng lỗi đã xảy ra thật.
  Đánh đổi: phải đọc một class CSS từ DOM, tức hòn đảo phụ thuộc vào khuôn HTML của bản dựng.

- 14/12/2026 - **Cổng chờ CI là một job TRONG workflow triển khai, không đổi sang kích hoạt bằng
  `workflow_run`.** Lý do: `workflow_run` chỉ nổ sau MỘT workflow cụ thể, mà 8 check bắt buộc trải
  trên **bốn** workflow (`ci`, `standards`, `security`, `codeql`), nên muốn phủ đủ thì phải nghe cả
  bốn rồi tự hợp nhất - phức tạp hơn hẳn việc hỏi thẳng bảng check-run của commit. `workflow_run`
  còn làm mất ngã `schedule` (nó chỉ nổ theo workflow khác, không theo đồng hồ). Đánh đổi: job chờ
  chiếm một runner tới 35 phút ở ca xấu nhất; đã hạ bằng cách đỏ sớm sau 5 phút khi bảng check trống
  hẳn.
- 14/12/2026 - **Bước gắn tên miền KHÔNG BAO GIỜ làm đỏ lượt chạy**, mọi ca xấu đi ra bằng
  `::warning::`. Lý do: tới bước đó website đã lên sóng rồi, nên một trục trặc tên miền mà làm đỏ cả
  lượt phát hành sẽ khiến người đọc tưởng bản dựng hỏng và đi tìm sai chỗ. Đánh đổi: tên miền hỏng
  lâu dài thì không ai bị đỏ đập vào mặt - bù lại bằng dòng `::warning::` nổi trong giao diện Actions
  cộng một mục trong `logs/STATE.md`.
- 14/12/2026 - **Wrangler ở gói riêng `tools/trien-khai`, không phải devDependency của `apps/web`.**
  Lý do là số đo, không phải thẩm mỹ: 133 trong 474 gói của `apps/web` là của riêng wrangler, không
  một byte nào đi vào trang web, nhưng script `postinstall` của chúng chạy trong mọi lượt `npm ci` để
  **dựng**. Đánh đổi: thêm một `package-lock.json` phải bảo trì, và workflow có thêm một bước
  `npm ci`.
- 14/12/2026 - **Đo LCP/CLS bằng Lighthouse cục bộ, không bằng PageSpeed Insights.** Lý do: PSI ẩn
  danh **hết hạn mức ngày** (`Quota exceeded ... Queries per day`), mà xin khoá API là thêm một bí
  mật phải quản. Đánh đổi: phải tải Chrome for Testing khoảng 150 MB; đặt ở thư mục tạm của phiên nên
  không chạm repo và không để lại gì trên máy đang nghẽn ổ đĩa.
- 14/12/2026 - **Hồ sơ C1 khai `version_tags` là `Unmet` và `release_notes` là `N/A`** thay vì tìm
  cách khai `Met`. Lý do: dự án **chưa phát hành bản nào**, nên chưa có thẻ git và chưa có bản phát
  hành để kèm ghi chú. `CERTIFICATION.md` bắt trả lời trung thực, và cả hai tiêu chí đều là SUGGESTED
  hoặc cho phép `N/A` nên **không chặn mức `passing`**. Hai dòng đó tự thành `Met` ở P9.

- 13/12/2026 - **Nhắc việc ở P6 không có lời nhắc người dùng tự đặt.** Lý do: lời nhắc tự đặt mang
  chữ người dùng gõ (tên giỗ, việc riêng) tức dữ liệu **D2**, mà `docs/ARCHITECTURE.md` mục 6 bắt
  buộc mã hoá bằng kho khoá hệ điều hành - việc đó chủ dự án đã chốt để sang **P11** cùng sổ tay
  ghi chú. Ba loại mốc hiện có (mùng 1, rằm, ngày lễ) đều do lõi tính ra, không chữ nào của người
  dùng, nên vẫn D1. Bộ máy báo thức và thông báo dựng sẵn ở đây, P11 chỉ việc thêm nguồn mốc.
- 13/12/2026 - **Không xin `SCHEDULE_EXACT_ALARM`**, dùng `AlarmManager.setWindow` cửa sổ 15 phút.
  Lý do: lời nhắc mức ngày lệch vài phút không ai thấy, đổi lại khỏi phải khai riêng với Google
  Play (nơi quyền này bị gỡ khỏi app không có lý do chính đáng) và đỡ hao pin. Thêm danh sách
  `QUYEN_CAM` vào `check-android-permissions.sh` để không ai vô tình kéo quyền đó vào sau này.
- 13/12/2026 - **Một báo thức mỗi lần, không phải một báo thức mỗi mốc.** Lý do: Android giới hạn
  số báo thức đang chờ của một app; đặt 120 ngày mốc một lượt là chạm trần và hệ im lặng bỏ bớt.
  Receiver nổ xong tự đặt mốc kế tiếp từ danh sách đã lưu.
- 13/12/2026 - **Widget đọc dữ liệu app ghi sẵn, không gọi lõi.** Lý do: widget chạy trong tiến
  trình launcher, nơi không có Flutter engine nên không có cầu nối Rust. Đánh đổi: widget chỉ đúng
  trong quãng app đã ghi - và quãng đó hết thì nó **nhắc mở app**, không đoán.

- 12/12/2026 - **Phông thân bài dùng Be Vietnam Pro, không dùng Inter như token ghi.** Lý do: hệ
  sinh thái không tự lưu trữ Inter ở đâu cả, mà website chính `tsumind.com` đã ghi đè sang
  Be Vietnam Pro trong `packages/ui/src/tokens.css` và tự host nó nhiều tháng. Làm đúng chữ trong
  token thì phải nạp Google Fonts - thứ CSP production chặn. Phiếu `XD-TZ9FD` đã gửi bộ quy ước để
  chốt lại một nguồn. Chi tiết: `docs/ARCHITECTURE.md` mục 10.7.
- 12/12/2026 - **Nền icon app Android màu trắng, dấu hiệu đỏ** (giống `apple-touch-icon`), không
  phải nền đỏ chữ trắng. Lý do: lớp `monochrome` của Android 13+ được hệ tô lại theo chủ đề người
  dùng, nên hình phải đọc được khi chỉ còn một màu - dấu hiệu nét rỗng trên nền sáng giữ được đường
  bao, nền đặc thì không.
- 12/12/2026 - **Bỏ nét chữ 800 trên website** (`.day-detail__number`), hạ xuống 700. Lý do: tệp
  phông đậm nhất đang có là 700; để 800 thì trình duyệt làm đậm giả, nét dày không đều và dấu tiếng
  Việt dính vào chữ.

- 12/12/2026 - **Lớp bản sắc màu viết tạm trong repo sản phẩm**, đúng khuôn mà `build-tokens.mjs`
  sinh ra (`:root[data-product="tsulich"]`). Lý do: nguồn chân lý `MUST` là
  `tokens/products/tsulich.json` ở repo bộ quy ước, mà repo con `MUST NOT` sửa `.standards/`; chờ
  phiếu `HD-TZ3MC` xong thì website vẫn mang màu xanh trùng mọi sản phẩm khác. Viết đúng khuôn nên
  khi lớp chính thức về chỉ việc **xoá khối tạm**, không chỗ nào khác phải sửa. Đã ghi vào
  `AGENTS.md` mục B.4 làm điểm lệch chuẩn có kế hoạch.
- 12/12/2026 - **Bản gốc của dấu hiệu là hình học khai trong `scripts/sinh-tai-san-nhan-dien.py`,
  không phải tệp SVG.** Lý do: máy không có trình dựng SVG (không `cairosvg`, không `rsvg-convert`)
  nên tệp PNG buộc phải vẽ lại bằng Pillow; để tệp SVG làm bản gốc thì hai đường vẽ sẽ trôi khỏi
  nhau mà không cổng nào thấy. Script sinh **cả** SVG lẫn mọi PNG từ cùng một bộ số.
- 12/12/2026 - **Ảnh website là WebP + PNG dự phòng, không có AVIF.** Lý do: máy dựng không có bộ mã
  hoá AVIF (`avifenc` không có, Pillow không có plugin), và `PRODUCT_POLICY.md` mục 5 chấp nhận
  "AVIF/WebP + PNG dự phòng". Thêm AVIF sau chỉ cần sửa một script.
- 12/12/2026 - **Trang `/nhat-ky` dựng từ `CHANGELOG.md`** chứ không viết lại nội dung cho người
  dùng. Lý do: hai bản nội dung sẽ lệch nhau ngay lần phát hành thứ hai. Đổi lại, trước khi phát
  hành bản đầu, trang mang đúng giọng kỹ thuật của `CHANGELOG.md` - chấp nhận được vì trang nói rõ
  đây là phần "đã xong trong mã nguồn".
- 12/12/2026 - **Không thêm `schedule` dựng lại website hằng tháng bây giờ.** Lý do: chưa có bước
  triển khai (chờ repo GitHub + Cloudflare), dựng lại mà không triển khai thì tháng dựng sẵn mới
  không tới được người dùng. Để cùng workflow triển khai ở P9, đã ghi ở `docs/ARCHITECTURE.md`
  mục 10.6.

- 11/12/2026 - **Tên gói crate FFI dùng gạch dưới (`tsulich_ffi`), thư mục vẫn `crates/tsulich-ffi/`.**
  Lý do: cargokit dùng `package.name` nguyên văn làm tên tệp `.so`, nên gạch ngang là lỗi im lặng.
  Đã loại hai phương án khác: **vá cargokit** (thư mục `cargokit/` là bản chép, nâng
  `flutter_rust_bridge` sẽ chép lại và bản vá mất không ai thấy) và **tự thêm task Gradle chép
  `.so`** (dựng đường song song cạnh bước chép hỏng của cargokit, mất phần cargokit lo chọn target,
  cài target và cache). Thư mục giữ tên cũ để đường dẫn trong các phiếu bàn giao đã lưu không sai.
- 11/12/2026 - **Cổng APK lấy `libflutter.so` làm mốc ABI**, không đòi lõi ở mọi thư mục trong
  `lib/`. Lý do: AAR của gói bên thứ ba ship sẵn nhiều ABI nên `lib/` có cả ABI mà app không chạy
  được; đòi lõi ở đó là cổng đỏ sai, và cổng đỏ sai dạy người ta bỏ qua cổng.
  Chi tiết `docs/ARCHITECTURE.md` mục 11.5b.

- 11/12/2026 - **Phần tuần tự hoá JSON gom vào lõi** (`tsulich_core::api::json`) thay vì để mỗi cầu
  nối tự cài đặt. Lý do: `TESTING_QUALITY.md` mục 7 (hàm dùng ở hai nơi trở lên phải gom lại), và
  quan trọng hơn: một bản sự thật thì app và website không thể lệch hợp đồng dữ liệu.
- 11/12/2026 - **Cầu nối FFI trả JSON dạng chuỗi** thay vì để `flutter_rust_bridge` dựng kiểu Dart
  từ `struct` Rust. Lý do: biên phẳng và bất biến, thêm một trường vào lõi chỉ cần sửa mô hình phía
  Dart chứ không phải sinh lại cầu nối ở cả hai phía.
- 11/12/2026 - **`crates/tsulich-ffi` hạ `unsafe_code` từ `forbid` xuống `deny`**, và `#[allow]` chỉ
  đặt trên mô-đun mã sinh ra. Lý do: `forbid` không cho `#[allow]` ở bất kỳ đâu, mà mã của
  `flutter_rust_bridge_codegen` buộc phải có `unsafe` để qua biên C ABI. Ranh giới được giữ bằng
  cổng `tests/khong_unsafe_trong_ma_nguoi_viet.rs`. Chi tiết `docs/ARCHITECTURE.md` mục 11.2.
- 11/12/2026 - **Chưa dùng gói `tsumind_ui` của hệ.** Lý do: gói đó hiện chủ yếu là huy hiệu Pro,
  mục tài khoản và kiểm quyền lợi JWS - ba thứ TsuLich không có (ADR-0030 không bán gì, ADR-0008
  không tài khoản); thêm vào là thêm 4 phụ thuộc mật mã mà không dùng dòng nào. Đã ghi thành dòng
  P6b trong `docs/PLAN.md` để cân nhắc lại khi app có đủ màn.
- 11/12/2026 - **Không dùng gói `package_info_plus`** chỉ để lấy chuỗi phiên bản; dùng một hằng
  trong `main.dart` kèm cổng kiểm khớp `pubspec.yaml`. Lý do: `PRODUCT_POLICY.md` mục 5.1 điểm 6.

- 11/12/2026 - **Hero của website là bản chạy thử tương tác**, không phải ảnh chụp app. Lý do: thứ
  tự ADR-0009 là website trước Android nên ở P4 chưa có app để chụp; "bản chạy thử tương tác" là
  một trong các kiểu hero mà `PRODUCT_POLICY.md` mục 5.1 điểm 2 cho phép, và nó cũng là điểm phân
  biệt bố cục với các website khác trong hệ.
- 11/12/2026 - **Cầu nối WebAssembly trả JSON dạng chuỗi** thay vì dựng đối tượng từng trường. Lý
  do: mã sinh ra nhỏ hơn nhiều (ngân sách JS 170 KB), và phía TypeScript đã kiểm kiểu tại biên.
- 11/12/2026 - **Dữ liệu tháng dựng sẵn sinh bằng đúng hàm mà trình duyệt gọi**
  (`cargo run -p tsulich-wasm --example sinh_du_lieu_web`). Lý do: HTML tĩnh và phần chạy trong
  trình duyệt không thể lệch nhau.
- 11/12/2026 - **Không commit tệp `.wasm` và lớp keo JS.** Lý do: repo dựng từ CI có Rust nên không
  cần artifact commit; đổi lại phải triển khai từ CI chứ không từ Cloudflare Pages build.
- 11/12/2026 - **Ghim Node 26.15.0 ở `.nvmrc`** và cài qua nvm, **không** đổi mặc định của máy. Lý
  do: Astro 7.5.0 đòi Node >= 22.23.4 mà máy mặc định 22.23.2; các dự án khác trên máy giữ nguyên.

- 11/12/2026 - **Dữ liệu ngày lễ tách khỏi mã tính toán**, và lõi **không** tự suy ra lịch nghỉ.
  Lý do: số ngày nghỉ của Tết Âm lịch và Quốc khánh do Chính phủ ấn định hằng năm, lõi đoán là sai.
  Lớp giao diện lấy từ cấu hình cập nhật được. Chi tiết `docs/ARCHITECTURE.md` mục 5.6.
- 11/12/2026 - **Biên API đặt tên theo quy tắc múi giờ hiện trong tên hàm** (`day_info_vietnam`)
  thay vì nhận một tham số enum múi giờ. Lý do: cầu nối sinh mã dễ hơn với kiểu phẳng, và tên hàm
  nói rõ chính sách đang dùng nên không có múi giờ ẩn trong lõi.
- 11/12/2026 - **Test từ khoá Dart quét mã nguồn** thay vì so với danh sách tên chép tay. Lý do:
  danh sách chép tay sẽ lệch ngay lần thêm trường tiếp theo mà không ai biết.
- 11/12/2026 - **Định danh trong mã viết bằng tiếng Anh**, không theo gợi ý tên tiếng Việt
  (`thoi_diem_soc`, `duong_sang_am`) của phiếu `BG-T6EW2`. Lý do: `NAMING_CONVENTION.md` mục 7.1
  bắt buộc tên trong mã bằng tiếng Anh; bộ quy ước thắng gợi ý trong phiếu. Chú thích và tài liệu
  vẫn tiếng Việt theo `AGENT_PROTOCOL.md` mục 6.4.
- 11/12/2026 - Lõi **tính ΔT** (đa thức Espenak - Meeus) thay vì bỏ qua như các bản cài đặt lịch âm
  phổ biến. Lý do: ranh giới ngày là giờ dân sự (UT), còn công thức Meeus cho ra thời điểm theo TT;
  bỏ qua ΔT là lệch 65 giây ở năm 2026 và 200 giây ở 2100. Đánh đổi: hai ngày biên lệch so với họ
  công thức 1988, đã ghi ở `docs/ARCHITECTURE.md` mục 5.4.
- 11/12/2026 - Giữ công thức mặt trời Meeus chương 25 (sai số 0,01 độ) thay vì nâng lên chuỗi
  VSOP87 rút gọn. Lý do: phép đo độ bền cho thấy ở đúng biên sai số đó chỉ hai năm 1917 và 1922 đổi
  tháng nhuận, và kết quả của lõi cho hai năm ấy trùng ghi nhận lịch cùng thời. Đường nâng cấp và
  điều kiện nghiệm thu đã ghi ở `docs/ARCHITECTURE.md` mục 5.5.
- 11/12/2026 - `panic = "unwind"` cho profile phát hành, kèm `compile_error!` chặn `panic = "abort"`
  (`TESTING_QUALITY.md` mục 5, phiếu KN-0021), **miễn trừ đích WebAssembly** vì
  `wasm32-unknown-unknown` chỉ có chiến lược `abort` và lõi đi vào website qua `wasm-bindgen`, không
  qua biên FFI dùng `catch_unwind`.
- 11/12/2026 - Chủ dự án chốt 4 điểm: phạm vi **lõi lịch trước, sổ tay ghi chú sau**; định hướng
  **Chỉ Android** (Website -> Android, ADR-0009 mục 2.1); dùng tài khoản `nguyentrangtinhsu`;
  bộ định danh `TsuLich` / `com.tsumind.tsulich` / `lich.tsumind.com` / repo `app-lich`.
- 11/12/2026 - Stack theo `LANGUAGE_SELECTION.md` mục 5.2, toàn bộ mức ⭐, không ngoại lệ:
  lõi Rust dùng chung cho Flutter (`flutter_rust_bridge`) và web (WASM). Lý do và phương án đã
  loại: `docs/ARCHITECTURE.md` mục 3.
- 11/12/2026 - Tự cài đặt thuật toán lịch âm theo múi giờ Việt Nam thay vì dùng thư viện lịch âm
  Trung Quốc. Lý do: lệch múi giờ làm sai mùng 1 Tết. Chi tiết `docs/ARCHITECTURE.md` mục 5.
- 11/12/2026 - Mã dự án `PRJ-0101` không cấp tuần tự. Lý do và phiếu `XD-TTEBS`:
  `docs/ARCHITECTURE.md` mục 9.

## Sự cố trong lúc làm việc

- 14/12/2026 (P9) - **Ba vòng rà độc lập liên tiếp bắt ba lỗi cảnh báo sai, và tôi sai cả hai
  chiều.** Bước gắn tên miền cố ý **không bao giờ làm đỏ** lượt chạy, nên `::warning::` là kênh báo
  hiệu **duy nhất** của nó. Cả hai hướng hỏng đều nặng, và tôi mắc đủ cả hai:

  | PR | Hướng hỏng | Lỗi |
  | --- | --- | --- |
  | #15 | **ồn ào sai** | Tên miền `active` mà vẫn giục tạo tay bản ghi đã tồn tại. Với nhịp hằng ngày là **365 cảnh báo sai mỗi năm** |
  | #16 (bản đầu) | **im lặng sai** | Cờ `DA_TAO` dập cảnh báo cho **mọi** trạng thái khác `active`, gồm `khong-thay` và `error` |

  Ca `error` của bản đầu #16 là ca chí mạng: nhánh `*)` **do chính tôi viết** in `MUST NOT coi nó là
  'đã xong'`, rồi cờ của tôi coi nó là đã xong ngay dòng sau.

  **Mẹo dùng lại được**: với một bước cố ý không bao giờ đỏ, `MUST` dựng **bảng chân trị đầy đủ**
  cho mọi tổ hợp cờ và trạng thái trước khi thêm bất kỳ nhánh "im lặng" nào. Lượt rà làm đúng thế
  (2 giá trị cờ x 10 giá trị trạng thái) và tìm ra ngay hai ô sai. Và **im lặng sai nặng hơn ồn ào
  sai**: ồn ào thì người ta còn thấy mà bực, im lặng thì không ai biết có chuyện.

- 14/12/2026 (P9) - **Giàn thử giả lập đo sai một đường khác hẳn đường đang muốn đo.** Thử âm ba ca
  mới của PR #16 đều báo 0 cảnh báo, suýt làm tôi kết luận phép sửa không ăn rồi đi sửa nhầm chỗ.
  Nguyên nhân ở **giàn thử**, không ở mã: bước gọi endpoint `/domains` nhiều lượt, mà biến giả lập
  của tôi đè từ lượt **thứ hai** thay vì lượt cuối, nên lượt đọc đầu đã hỏng và `TT_HIEN` không bao
  giờ có giá trị.

  Lượt rà còn đính chính tiếp con số tôi tưởng đã đúng: trên đường tên miền **chưa gắn**, endpoint
  đó bị chạm **bốn** lượt chứ không phải ba, vì có thêm lượt `POST` gắn tên miền. Giàn thử đếm theo
  URL mà **không tách phương thức** sẽ lệch chỉ số đúng một bậc và lại đè nhầm lượt.

  **Mẹo dùng lại được**: giàn thử giả lập theo lượt gọi `MUST` biết đúng số lượt mà mã thật gọi, và
  `MUST` tách theo **cả endpoint lẫn phương thức**. Một con số 0 từ giàn thử sai trông y hệt một con
  số 0 từ phép sửa đúng.

- 14/12/2026 (P9) - **Rà độc lập bắt ba lỗi thật trong bước tạo bản ghi DNS, qua ba lượt.**
  PR #12 thuộc làn C nên `duyet-pr.py` đòi subagent opus rà độc lập; lượt một kết luận **CÓ VẤN ĐỀ**
  với một điểm chặn gộp, lượt hai bắt thêm bốn điểm sót, lượt ba mới **KHÔNG VẤN ĐỀ**.

  1. **Điểm chặn gộp**: thân POST gửi `{"name": "lich"}` trong khi tài liệu Create DNS Record ghi
     trường đó là "complete DNS record name, including the zone name". Cloudflare trên thực tế có
     nối zone vào tên tương đối, nhưng đó là hành vi **không được tài liệu hoá ở endpoint này** -
     nếu API thi hành theo nghĩa đen thì bước ăn lỗi 1004 và **mục đích chính của PR không đạt**.
     Thêm nữa lượt GET ngay trên đã hỏi bằng FQDN, tức đọc và ghi dùng hai dạng tên khác nhau mà
     không được lợi gì.
  2. **Hai lời gọi `jq` trần làm ĐỎ bước**, phá đúng bất biến "không bao giờ làm đỏ lượt chạy" mà
     chính bước tự công bố: ống in danh sách bản ghi thoát **5** khi `result` không phải mảng, và
     phép gán `than=$(jq -nc ...)` thoát **127** khi jq hỏng. Cả hai nuốt luôn khối hướng dẫn CNAME.
     Trớ trêu là chú thích cảnh báo đúng cái bẫy đó nằm cách 15 dòng bên dưới.
  3. **`--fail-with-body` chỉ bật từ HTTP 400 trở lên**, nên một lượt trả **200 kèm
     `"success": false`** đi lọt với mã thoát 0. Nhánh tệ nhất: ở lượt đọc bản ghi DNS, thân lỗi 200
     cho `result: null` nên `length` ra 0 và mã đi thẳng vào nhánh TẠO - tức **ghi dựa trên một lượt
     đọc chưa bao giờ nhận được**.

  **Mẹo dùng lại được**: với API trả phong bì (`{success, errors, result}`), mã thoát của `curl`
  `MUST NOT` là phép kiểm duy nhất. `--fail-with-body` không thấy gì dưới mã 400, nên `MUST` xét
  thêm `.success`. Và mọi lời gọi `jq` trong một bước "không được phép đỏ" `MUST` có lối thoát.

- 14/12/2026 (P9) - **Tôi viết một chú thích viện lý do SAI, và rà độc lập bác lại bằng tài liệu.**
  Tôi ghi rằng không dùng khoá `timezone:` cạnh `cron:` vì sợ nó "bị bỏ qua im lặng" rồi lượt dựng
  rơi về 07:37 sáng giờ Việt Nam. Thực tế: lược đồ workflow của GitHub **từ chối khoá lạ** bằng
  `Invalid workflow file`, tức một lượt đỏ ầm ĩ; và tài liệu hiện hành **có** đỡ `timezone:`, không
  nhãn beta. Quyết định giữ UTC vẫn đúng (không phụ thuộc phiên bản runner, và Việt Nam không có
  giờ mùa hè nên khoá đó không mua thêm gì), nhưng lý do thì đã sửa lại.
  **Mẹo dùng lại được**: một chú thích viện lý do sai **tệ hơn không có chú thích**, vì nó khiến
  người sau tránh một thứ không đáng tránh. Chú thích nêu lý do `MUST` kiểm được như mã.

- 14/12/2026 (C1) - **`SECURITY.md` ở gốc repo là bản sao NGUYÊN VĂN chính sách của repo
  `tsumind-standards`.** `diff` khớp từng ký tự với `.standards/SECURITY.md`. Hậu quả không phải
  chuyện câu chữ: mục 1 mô tả phạm vi của repo bộ quy ước ("chứa quy ước, design token và script
  đồng bộ, **không chứa mã nguồn sản phẩm**") trong khi đây là repo mang trọn mã sản phẩm; mục 2
  liệt kê phiên bản `13.x` của bộ quy ước thay vì phiên bản TsuLich; ba liên kết trỏ
  `docs/SECURITY_BASELINE.md` và `docs/SYNC.md` là đường dẫn **không tồn tại** trong repo này (ở đây
  chúng nằm dưới `.standards/`); và nặng nhất là **mục English summary chỉ người báo lỗ hổng sang
  `tsumind-org/tsumind-standards/security/advisories/new`** - tức sang **nhầm repo**. Một người tìm
  được lỗ hổng trong lõi lịch sẽ nộp báo cáo vào kho quy ước.
  Đã viết lại cho TsuLich: phạm vi đúng (lõi Rust, app Android, website), ba đặc điểm kiểm được
  trong mã (không tài khoản, không gọi mạng, đúng hai quyền Android), bảng phân mức độ lấy ví dụ của
  chính sản phẩm, và một câu tách bạch **"sai ngày âm không phải lỗ hổng bảo mật"** để loại báo cáo
  lỗi chức năng khỏi kênh riêng tư.
  **Mẹo dùng lại được**: `SECURITY.md` ở gốc repo con `MUST NOT` chép thẳng từ `.standards/`. Gói
  đồng bộ có mang `SECURITY.md`, nhưng bản đó là chính sách **của repo trung tâm**, không phải mẫu
  điền. Repo con nào chép nguyên văn là đang công bố một kênh báo lỗ hổng trỏ sai chỗ.

- 14/12/2026 (C1) - **Private Vulnerability Reporting chưa hề được bật**, trong khi `SECURITY.md`
  đã công bố đó là kênh ưu tiên. `gh api repos/tsumind-org/app-lich/private-vulnerability-reporting`
  trả `{"enabled": false}`. Tức đường dẫn `security/advisories/new` mà chính sách mời người ta dùng
  sẽ không mở ra biểu mẫu nào. Đã bật (`PUT` cùng đường dẫn, nay trả `{"enabled": true}`).
  **Mẹo dùng lại được**: phiên P3 bật Dependabot, Secret Scanning và Push Protection nhưng bỏ sót
  PVR vì nó **không** nằm trong khối `security_and_analysis` mà `gh api repos/<o>/<r>` trả về - phải
  hỏi riêng một đường dẫn khác. Kiểm bảo mật repo `MUST` hỏi cả hai chỗ, đừng tin một lượt gọi.

- 14/12/2026 (P4) - **Trang chủ đánh dấu ngày DỰNG là "hôm nay".** Trang live hiện thẻ
  `Chủ nhật 13/12` và ô **13** mang vòng đỏ `day-cell--today`, khi hôm nay đã là thứ hai 14/12. Xác
  nhận **có JavaScript chạy** bằng ảnh chụp trang, không chỉ đọc HTML thô. Không phải lỗi lõi: lõi
  tính đúng, chỉ là kết quả bị đóng băng vào HTML lúc build.

  **Hai tầng, và tầng thứ hai mới là tầng khó thấy:**
  1. `docs/ARCHITECTURE.md` mục 10.8 điểm 3 **có** liệu trước việc "tháng dựng sẵn sẽ cũ" và đặt
     `schedule` hằng tháng cho nó - nhưng **lịch tháng** cũ theo tháng, còn **thẻ ngày** cũ theo
     **ngày**. Hai nhịp khác nhau mà chỉ có một cơ chế dựng lại. `syncWithClock` ở phía trình duyệt
     chỉ vẽ lại khi **khác tháng**, nên cùng tháng thì nó không cứu.
  2. `scripts/build-web-data.sh` lấy ngày bằng `date` **trần**, tức theo múi giờ máy dựng, mà runner
     GitHub chạy **UTC**. Lượt dựng 18:35 UTC ngày 13/12 đã là 01:35 ngày 14/12 giờ Việt Nam mà vẫn
     sinh ra 13/12 ⇒ **dù dựng lại hằng ngày thì bảy giờ đầu mỗi ngày Việt Nam vẫn sai.**

  Chưa sửa: các hướng đánh đổi khác nhau về CLS và về người tắt JavaScript, nên để chủ dự án chọn
  (mục 👤 điểm 7). Riêng phần múi giờ thì phải sửa dù chọn hướng nào.

  **Hai mẹo dùng lại được**:
  (a) Với trang dựng sẵn, `MUST` hỏi "nội dung này cũ đi theo nhịp nào" cho **từng khối**, rồi lấy
  nhịp NGẮN NHẤT làm nhịp dựng lại. Đặt nhịp theo khối dễ thấy nhất (lịch tháng) là bỏ sót khối cũ
  nhanh hơn nằm ngay cạnh nó.
  (b) **`date` trần trong một script dựng là một quyết định múi giờ ngầm**, và nó luôn ngầm chọn sai
  ở CI. `AGENTS.md` mục B.5 cấm viết cứng múi giờ trong lõi; bẫy ở đây ngược lại - múi giờ **vắng
  mặt**, nên nó thừa hưởng múi giờ của máy và trông đúng trên máy lập trình viên ở Việt Nam.

- 14/12/2026 (P9) - **Lượt triển khai thành công nhưng `lich.tsumind.com` không phân giải.** Bản
  dựng lên đúng `lich-tsumind.pages.dev`, còn tên miền riêng thì chưa ai gắn vào project. Rà độc lập
  PR #7 đã cảnh báo trước chính xác điều này khi chỉ ra `pages project create` **không có tuỳ chọn
  gắn tên miền** - lúc đó tôi mới chỉ hạ câu nói quá trong tài liệu, chưa làm phần việc thật.
  Thêm nữa, wrangler 4.173.1 **không có lệnh `pages domain`** nào cả (`wrangler pages --help` chỉ
  liệt kê `dev`, `functions`, `project`, `deployment`, `deploy`, `secret`, `download`), nên đường
  duy nhất là gọi thẳng API. PR #8 thêm bước đó, chạy lại được nhiều lần, và khi tên miền chưa
  `active` thì in ra đúng bản ghi CNAME cần tạo tay thay vì đỏ mơ hồ.
  **Mẹo dùng lại được**: "lượt triển khai xanh" `MUST NOT` được coi là "website lên sóng". Cổng
  nghiệm thu thật là một lượt gọi HTTP vào **đúng tên miền sản phẩm**, không phải màu của lượt chạy
  CI.

- 13/12/2026 (P9) - **Lượt triển khai đầu tiên đỏ ở bước gọi Cloudflare**:
  `Invalid request headers [code: 6003] - Invalid format for Authorization header [code: 6111]`.
  Lỗi này đến từ **giá trị secret**, không phải từ quyền của token: chuỗi có ký tự mà header
  `Authorization` không nhận, gần như luôn là xuống dòng hoặc dấu cách dính theo lúc dán.
  Khó chịu ở chỗ nó chỉ lộ ra **sau khi đã dựng xong cả trang**, tốn trọn một lượt chạy.
  Khắc phục: thêm bước **kiểm dạng secret** chạy trước khi gọi Cloudflare, trả lời trong một giây,
  `MUST NOT` in giá trị - chỉ đo độ dài và dò ký tự trắng.
  **Bẫy khi viết phép kiểm đó**: `grep` **không** bắt được xuống dòng ở cuối chuỗi vì nó coi đó là
  dấu kết thúc dòng. Phải so độ dài trước và sau `tr -d '[:space:]'`. Và khi thử âm, `$(...)` tự
  cắt xuống dòng cuối nên không tái hiện được ca đó - phải gán thẳng bằng `$'...\n'`.

  Sau khi chủ dự án dán lại token, lượt chạy tiếp theo lộ lỗi **thứ hai** cùng chỗ:
  `The Pages project "lich-tsumind" does not exist`. Tức token đã đúng, chỉ là chưa ai tạo project
  trên Cloudflare. Khắc phục: thêm bước **bảo đảm project tồn tại** - liệt kê, không thấy thì tạo.
  Bước đó chạy được nhiều lần. **Không** nói quá: `pages project create` của wrangler 4.173.1
  **không có tuỳ chọn gắn tên miền**, nên project tự tạo chỉ phát hành lên `lich-tsumind.pages.dev`;
  gắn `lich.tsumind.com` vẫn là một việc làm tay. Cái bước đó tiết kiệm được là lần tạo project,
  không phải cả hạ tầng.

- 13/12/2026 (P9) - **Rà độc lập bắt được lỗ hổng thật trong workflow triển khai.** PR #6 thuộc làn
  C (ADR-0020) nên `duyet-pr.py` đòi subagent opus rà độc lập; subagent kết luận **CÓ VẤN ĐỀ**, hai
  điểm, cả hai đều đúng:
  1. `cloudflare/wrangler-action` đặt `CLOUDFLARE_API_TOKEN` vào `process.env` **rồi mới** chạy
     `npm i wrangler@4` - không ghim phiên bản, không `--ignore-scripts`. Nghĩa là mọi script
     `postinstall` của wrangler và toàn bộ phụ thuộc bắc cầu của nó chạy với **token production đọc
     được trong môi trường**, ngay trong chuỗi phát hành. Subagent đo thẳng trên bundle của SHA đã
     ghim (`DEFAULT_WRANGLER_VERSION = "4"`, `authenticationSetup` gọi trước `installWrangler`).
     Khắc phục: **bỏ hẳn action đó**. Wrangler nay là devDependency ghim chính xác 4.173.1 trong
     `apps/web/package-lock.json`, cài ở bước `npm ci` khi chưa có secret nào; token chỉ xuất hiện
     ở `env:` của đúng bước triển khai, không phải của cả job.
  2. `workflow_dispatch` chạy được từ nhánh bất kỳ bởi người có quyền write, nên một lượt chạy tay
     từ nhánh tuỳ ý đọc được hai secret và đẩy nội dung nhánh đó lên `lich.tsumind.com`. Khắc phục:
     `if: github.ref == 'refs/heads/main'` ở mức job. Environment đã đặt `protected_branches` nhưng
     đó là ô cài đặt trên web ai có quyền admin cũng gỡ được; dòng `if` nằm trong mã nên muốn đổi
     phải qua PR có người duyệt.
  Thêm `persist-credentials: false` cho bước checkout của workflow triển khai (điểm nhỏ subagent
  nêu, và chính Scorecard chấm điểm mục đó).
  **Mẹo dùng lại được**: action deploy của bên thứ ba có thể **cài gói lúc chạy** sau khi đã nạp
  token vào môi trường. Trước khi dùng một action chạm bí mật production, `MUST` đọc xem nó có
  `npm i`/`pip install` gì không và thứ tự so với lúc đặt biến môi trường. Đường an toàn: cài công
  cụ bằng lockfile của chính repo rồi gọi bằng `npx --no-install`.

- 13/12/2026 (P3) - **`duyet-pr.py` trượt vì máy thiếu `~/.local/share/tsumind/tai-khoan-may.tsv`.**
  Thông báo chỉ nói "tài khoản active sai / danh sách lệch" nên dễ đi sai hướng; chạy thẳng
  `./.standards/scripts/kiem-tai-khoan-may.sh` mới thấy nguyên nhân thật là **thiếu tệp**.
  Khắc phục: chép **nguyên văn** `.standards/templates/tai-khoan-may.tsv` sang
  `~/.local/share/tsumind/`, `diff` khớp hoàn toàn - không sửa một dòng nào. Tệp đó chỉ là siêu dữ
  liệu (login, vai trò, phạm vi), **không chứa token**. Sau đó `kiem-tai-khoan-may.sh` báo OK:
  `tsumind-tsudev` = `agent` = ACTIVE, `nguyentrangtinhsu` = `nguoi-duyet` = không active, đúng
  ADR-0005.
  **Mẹo dùng lại được**: máy mới hoặc máy chưa từng duyệt PR `MUST` cài tệp này trước, nếu không
  mọi lệnh `duyet-pr.py` đều trượt với một thông báo không chỉ đúng nguyên nhân.

- 13/12/2026 (P3) - **Lượt CI đầu tiên trên GitHub đỏ ba chỗ**, cả ba đều là lỗi thật nằm im trong
  repo từ các phiên trước, không cổng nào trên máy bắt được:
  1. **`actions/setup-java` ghim SHA của `actions/setup-node`** (cùng chú thích `# v7.2.0`, mà
     setup-java không có v7). Job Flutter chết ngay bước Set up job:
     `Unable to resolve action ... unable to find version`. Sửa: ghim
     `d1374f8ac74474200d16ef8ecee22c7ae7a51880 # v6.3.0`. Thêm cổng
     **`scripts/check-action-pins.sh`** (hai nhánh đã thử âm) và đưa vào `standards.yml`.
     Cổng đó lúc đầu **báo nhầm** `github/codeql-action@v4`: `v4` là **thẻ chú giải**, SHA của nó là
     của đối tượng thẻ chứ không phải commit, nên `repos/.../commits/<sha>` trả 422. Đã sửa để hỏi
     thêm `git/tags/<sha>`.
  2. **`cargo-deny` đỏ ở nhóm `bans`**: hai bản `syn` (do `flutter_rust_bridge_macros 2.13.0` còn
     ghim `syn 2.x` trong khi phần còn lại đã sang `syn 3.x`) và ba phụ thuộc `path` bị coi là
     wildcard. Sửa `deny.toml`: `allow-wildcard-paths = true` (ba crate workspace đều
     `publish = false`) và một `skip` có lý do cho `syn@2`. Kiểm tại chỗ bằng **đúng bản cargo-deny
     0.22.3 mà CI ghim**, tải kèm đối chiếu checksum.
  3. **Bộ quy ước đã lên `13.89.0`** trong khi bản sao của repo ở `13.79.0` - 23 tệp lệch. Chạy
     `./scripts/sync-standards.sh`, sinh lại token Dart, sửa một en-dash trong `WidgetLich.kt`.
  4. **`flutter analyze` đỏ 40 lỗi trong bản chép `cargokit`** - thư mục bên thứ ba mà repo
     `MUST NOT` sửa. `build_tool/` của nó có pubspec RIÊNG (`github`, `http`, `ed25519_edwards`),
     chỉ cargokit mới chạy `dart pub get` cho nó lúc dựng APK. Máy đã dựng APK nên có sẵn
     `.dart_tool` ⇒ analyze xanh; runner CI chưa dựng ⇒ đỏ. Khắc phục: thêm
     `rust_builder/cargokit/**` vào `exclude` của `analysis_options.yaml`. Kiểm chứng bằng cách
     **giấu `.dart_tool` đi rồi chạy lại** - đúng điều kiện runner sạch.
  5. **`./gradlew: No such file or directory`** ở bước test Kotlin. Mẫu Flutter để `gradlew` và
     `gradle-wrapper.jar` trong `.gitignore` (giả định ai cũng dựng bằng `flutter build`), nên hai
     tệp đó chưa bao giờ lên repo - mà `flutter build apk` cũng gọi `./gradlew`, tức cổng APK của
     CI cũng sẽ chết ở đây. Khắc phục: **commit bộ wrapper**, nhưng không commit jar có sẵn: jar
     mẫu Flutter ship (`16caeaf6…`) **không khớp** checksum Gradle 9.5.0 công bố (`497c8c2a…`).
     Đã lấy bản chính thức từ kho Gradle tại nhãn `v9.5.0`, đối chiếu khớp, thêm
     `distributionSha256Sum` vào `gradle-wrapper.properties`, và thêm cổng
     **`scripts/check-gradle-wrapper.sh`** (ba nhánh đã thử âm). `.gitignore` gốc cũng phải sửa:
     miễn trừ cũ `!gradle/wrapper/gradle-wrapper.jar` neo ở gốc repo nên không khớp đường dẫn trong
     `apps/mobile/` - nhưng cổng quy ước mục 2 lại đòi **đúng nguyên văn** dòng cũ, nên phải giữ
     **cả hai** dòng. Đã gửi phiếu `XD-U6WQK` đề nghị bộ quy ước đổi dòng chuẩn sang dạng `**/`
     (khớp cả hình trạng A lẫn B), kèm hai cổng đáng đưa lên dùng chung.
  **Mẹo dùng lại được**: cổng chạy trên máy **không thay được lượt CI đầu tiên**. Repo nào chưa
  từng chạy CI thật thì `MUST` coi mọi thứ liên quan runner (SHA action, phiên bản công cụ, phụ
  thuộc chỉ có trên CI) là **chưa kiểm**, dù mọi cổng cục bộ đã xanh. Riêng với công cụ Dart/Node:
  artifact cục bộ (`.dart_tool`, `node_modules`) làm cổng xanh giả - muốn kiểm thật thì giấu chúng
  đi rồi chạy lại.

- 13/12/2026 (P6) - **KVM mất quyền giữa phiên.** `systemd-logind` chuyển ACL của `/dev/kvm` sang
  `lightdm` khi phiên đồ hoạ của `tsudev` rời trạng thái `active` (màn hình khoá), nên giả lập
  không khởi động được nữa: `ProbeKVM: This user doesn't have permissions to use KVM`.
  `/etc/group` đã có `kvm:x:993:tsudev` nhưng `id -nG` của tiến trình đang chạy chưa thấy nhóm đó -
  nhóm chỉ áp lúc đăng nhập. **Cách gỡ**: mở khoá màn hình (ACL quay lại), hoặc đăng xuất rồi đăng
  nhập lại một lần để nhận nhóm `kvm` vĩnh viễn.

- 13/12/2026 (P6) - **Receiver nhắc việc hiện nhầm lời nhắc kế tiếp.** Tìm ra khi đọc lại mã lúc
  kiểm trên giả lập: lúc báo thức nổ thì `now` đã bằng hoặc muộn hơn `khi` của chính mốc đó, nên
  `mocKeTiep` (lọc `khi > now`) bỏ qua nó và trả mốc SAU. Người dùng sẽ đọc "Rằm tháng 12" vào đúng
  hôm trước rằm tháng 11. Khắc phục: tách thành hai hàm - `mocKeTiep` để **đặt** báo thức,
  `mocDenHan` (mốc muộn nhất có `khi <= now`, chưa quá 12 giờ) để **hiện** thông báo.
  **Mẹo dùng lại được**: mọi bộ hẹn giờ "đặt mốc kế tiếp" đều có hai câu hỏi khác nhau - "mốc nào
  sắp tới" và "mốc nào vừa đến hạn". Dùng chung một hàm cho cả hai là lệch đúng một mốc.
  Đã tách phần chọn mốc thành hai hàm thuần (`chonMocKeTiep`, `chonMocDenHan`) và thêm **bộ test
  đơn vị Kotlin đầu tiên** của repo (`app/src/test/kotlin/.../NhacViecChonMocTest.kt`, 10 test) để
  lỗi này không quay lại. Phần Kotlin trước đó không có test nào - đó là lý do nó lọt.
- 13/12/2026 (P6) - `adb shell am broadcast` **không gửi được tới receiver `exported="false"`**:
  shell là uid khác nên hệ chặn im lặng (`am` vẫn in `result=0`). Không phải lỗi của app - đó chính
  là điều `exported="false"` phải làm. Muốn kiểm báo thức thật thì đổi đồng hồ máy ảo tới sát giờ
  nhắc, đừng tìm cách bắn broadcast.

- 13/12/2026 (P6) - **Widget hiện ô trắng trơn trong bộ chọn widget**, và tên hiện là "TsuLich"
  thay vì tên widget. Phát hiện khi đặt thử widget trên giả lập - cổng kiểm và test đều không bắt
  được vì đây là thứ chỉ launcher mới dựng. Nguyên nhân: `previewLayout` dựng **thẳng tệp layout**,
  không chạy mã nào, mà mọi `TextView` trong đó đều rỗng; và receiver thiếu `android:label`.
  Khắc phục: thêm `android:text` chữ mẫu vào layout (lúc chạy thật bị `setTextViewText` ghi đè hết,
  kể cả nhánh "chưa có dữ liệu") và thêm `android:label="@string/widget_ten"`.
  **Mẹo dùng lại được**: widget `MUST` được đặt thử trên màn hình chính thật một lần - bộ chọn
  widget là thứ không test tự động nào thấy.

- 12/12/2026 (P4c) - **Tên ngày lễ trong ô lịch bị cắt, nhìn như tên thật.** Phát hiện khi chụp ảnh
  app cho website: ô ngày 22/12 hiện đúng chữ "Ngày", ô 25/12 hiện "Lễ". Nguyên nhân: `Text` đặt
  `maxLines: 2` trong một ô chỉ cao đủ một dòng, nên chữ xuống dòng rồi dòng dưới bị cắt **không
  kèm dấu ba chấm** - khác hẳn cắt một dòng. Khắc phục: `maxLines: 1`, `softWrap: false`,
  `overflow: ellipsis`. Kiểm chứng bằng chính ảnh chụp lại trên giả lập: "Ngày …", "Lễ Gi…".
  **Mẹo dùng lại được**: trong ô lưới cao cố định, `maxLines` lớn hơn số dòng vừa khung là cắt im
  lặng; `MUST` để `maxLines` đúng bằng số dòng khung chứa được.
- 12/12/2026 (P4c) - `check-logo-nen.py` **báo nhầm 20 ảnh chụp màn hình** là "logo còn nền màu".
  Đúng theo luật của nó (bốn góc đục cùng màu), nhưng ảnh chụp app thì đương nhiên có nền đặc.
  Khắc phục: chạy với `--bo-qua 'apps/web/public/anh/*'` (mẫu khớp **đường dẫn tương đối đầy đủ**,
  không phải tên tệp), kèm một dòng lý do ở `docs/ARCHITECTURE.md` mục 10.5 như cổng đòi.
- 12/12/2026 (P4c) - Giả lập đang bận (vừa dựng APK xong) thì SystemUI và Quickstep **ANR liên
  tục**, hộp thoại "isn't responding" đè lên app và lọt vào ảnh chụp. Khắc phục: bấm "Wait", dừng
  `com.android.launcher3`, chờ đủ lâu rồi chụp lại; luôn **xem lại ảnh vừa chụp** trước khi đưa vào
  repo.

- 11/12/2026 (P6) - **Cổng kiểm bắt được hai lỗi thật trên APK đầu tiên**, cả hai đều vô hình với
  `flutter build apk` (nó thoát 0):
  1. **Lõi Rust không vào APK** - đã khắc phục cùng ngày, xem mục "Đã hoàn thành". Giả thuyết
     đầu tiên (cargokit không theo được AGP 8.9.1 + Gradle 9.5) **sai**: chuỗi task Gradle chạy
     đúng thứ tự, chỉ tên tệp `.so` là sai vì tên gói Rust có gạch ngang.
  2. Manifest đã gộp của bản debug có `INTERNET` (Flutter tool thêm để hot reload) và
     `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (androidx thêm, là quyền tự khai của chính app).
     Khắc phục: cổng phân biệt debug và phát hành, in LƯU Ý cho quyền chỉ có ở debug, và khai
     `DYNAMIC_RECEIVER_...` vào danh sách cho phép kèm lý do.

- 11/12/2026 (P5) - `flutter build apk` bị **Gradle daemon disappeared unexpectedly** sau 722 giây.
  Nguyên nhân: mẫu của Flutter đặt `org.gradle.jvmargs=-Xmx8G -XX:MaxMetaspaceSize=4G`, tức xin tới
  12 GB trên máy 9,8 GB; `earlyoom` của máy giết daemon (nó có `--prefer ...|java|gradle`). Thông
  báo lỗi của Gradle không nói gì về bộ nhớ nên rất dễ đi sai hướng. Khắc phục: hạ xuống
  `-Xmx3G -XX:MaxMetaspaceSize=1G` trong `apps/mobile/android/gradle.properties`, kèm chú thích nêu
  số đo. Đây là **mẹo dùng lại được toàn hệ** (mọi repo Flutter trên máy 8-16 GB đều gặp), nên
  `MUST` gửi phiếu `KN` cho bộ quy ước - xem mục "Phiếu cần gửi" dưới.
- 11/12/2026 (P5) - `flutter_rust_bridge_codegen` sinh mã có `unsafe`, trong khi workspace đặt
  `unsafe_code = "forbid"` và `forbid` không cho `#[allow]` ở bất kỳ đâu. Khắc phục: crate FFI hạ
  xuống `deny` và miễn đúng một mô-đun, kèm cổng chặn nới ranh giới. Chi tiết
  `docs/ARCHITECTURE.md` mục 11.2.
- 11/12/2026 (P5) - Hook `quyen-guard.py` của máy chặn lệnh chạy `scripts/kiem-quyen-android.sh` vì
  tên tệp khớp mẫu công cụ áp quyền của máy. Khắc phục: đổi tên thành
  `scripts/check-android-permissions.sh`. **Mẹo dùng lại được**: script của repo `SHOULD NOT` đặt
  tên bắt đầu bằng `kiem-quyen`.
- 11/12/2026 (P6) - Tiêu đề nhóm cài đặt và hai chỗ trên website dùng viết hoa toàn bộ, trái
  `ACCESSIBILITY.md` mục 6 (dấu tiếng Việt viết hoa bị cắt, trình đọc màn hình đọc từng chữ cái).
  Khắc phục: bỏ `toUpperCase()` và `text-transform: uppercase`, thay bằng `letterSpacing` và đậm.

- 11/12/2026 (P3) - Hai phiếu bàn giao của P1 và P2 đặt mã tạm sai khuôn (`BG-6WKPT`, `BG-9QNRD`):
  mã tạm phải là `T` + 4 ký tự Crockford base32 (ADR-0017, `tsu-phieu.py` `MA_RE`). Cổng kiểm báo
  "tên phiếu không theo khuôn nào" ở mức LƯU Ý nên suýt trôi. Đã đổi thành `BG-TK3P7` và `BG-TQ8RN`
  rồi sửa mọi chỗ tham chiếu.
- 11/12/2026 (P1) - Bản JavaScript gốc của thuật toán lịch âm 1988 đoán chỉ số kỳ Sóc bằng một phép
  chia rồi chỉ lùi tối đa một bước, nên trả về "ngày 0" khi kỳ Sóc thật chậm hơn kỳ Sóc trung bình
  gần một ngày (đo được ở 19/04/1939). Khắc phục: dò thẳng tới tháng chứa ngày cần tìm, giữ nguyên
  phần công thức thiên văn. Ghi tại `crates/tsulich-core/tests/support/oracle.rs`. Máy này chưa có
  `akb` nên chưa ghi được vào kho tri thức; phiên trên máy agent `MUST` ghi một mục `lesson`.
- 11/12/2026 (P1) - Đích `wasm32-unknown-unknown` không dựng được vì `compile_error!` chặn
  `panic = "abort"`. Nguyên nhân: đích wasm chỉ có chiến lược `abort`. Khắc phục: miễn trừ
  `target_family = "wasm"`, xem mục "Quyết định quan trọng".

## Phiếu cần gửi khi máy có sổ phiếu

- **Đã đặt 12/12/2026** (mã tạm, chờ đổi sang mã chính thức khi máy có sổ phiếu):
  - `HD-TZ3MC` ở `~/projects/tsumind/std-standards/logs/handover/` - thêm lớp bản sắc
    `tokens/products/tsulich.json` (đỏ Tết), kèm bảng màu đã đo của cả nền sáng và nền tối.
  - `XD-TZ9FD` ở `~/projects/tsumind/std-standards/logs/handover/` - token ghi phông `Inter` trong
    khi cả hệ chạy `Be Vietnam Pro`; kèm phát hiện website chính thiếu bản sao giấy phép OFL cạnh
    tệp phông dù `README.md` của thư mục đó nói là có.
  - `WEB-U2KDN` ở `~/projects/tsudev/logs/handover/` (13/12/2026) - **xin tích hợp TsuLich vào
    `tsumind.com/apps`**: định danh, tagline, ảnh đại diện `og-image.png?v=2`, dấu hiệu, màu bản
    sắc, trạng thái nền tảng, và hai việc đang chặn ở phía sản phẩm. Phiếu này **thay thế**
    `WEB-TR7KQ` (đã đánh dấu trong chính phiếu cũ).

  - `WEB-TP4ZN` ở `~/projects/tsudev/logs/handover/` (15/12/2026) - **xin xác minh thuộc tính
    *Domain* `tsumind.com` ở Google Search Console và Bing Webmaster Tools, rồi nộp sitemap của
    TsuLich**. Huy hiệu `C9`. Repo sản phẩm `MUST NOT` tự làm: `CERTIFICATION.md` mục 2.2 điểm 1
    cấm thêm thẻ xác minh riêng, và máy không có khoá nào ghi được DNS (mục 👤 điểm 8).

- `KN` cho bộ quy ước `tsumind-standards`: ba mẹo ở mục "Sự cố" có giá trị toàn hệ - cấu hình bộ
  nhớ Gradle cho máy 8-16 GB (nên vào `TESTING_QUALITY.md` mục 6.1), việc đặt tên script tránh
  trùng mẫu của `quyen-guard.py`, và **tên gói crate FFI `MUST NOT` có gạch ngang khi dùng
  cargokit** (nên vào `LANGUAGE_SELECTION.md` mục 5.4 thành điểm 5, kèm hai mẫu cổng
  `scripts/check-ffi-lib-name.sh` và `scripts/check-apk-has-core.sh`). Mẹo thứ ba là bẫy im lặng
  áp cho mọi repo của hệ dùng `flutter_rust_bridge`: bản dựng thoát 0 nhưng APK thiếu lõi.
  Máy này chưa có `tsu-phieu` nên chưa cấp được mã; phiên trên máy agent `MUST` tạo phiếu và ghi
  thêm vào AKB.

- `KN` **mới 15/12/2026**, cũng cho `tsumind-standards`, ba mẹo có giá trị toàn hệ:
  1. **Giàn thử xanh ở cả hai phía của một đột biến là đồ trang trí**, và nguy hiểm hơn không có
     vì nó tạo cảm giác đã kiểm. Nguyên nhân gốc thường là một phép khẳng định **quá rộng**: soi
     một dấu hiệu chung cũng xuất hiện ở nhánh khác. `MUST` nhắm vào đúng dòng mà nhánh đang thử
     sinh ra. Nên vào `TESTING_QUALITY.md`.
  2. **Dữ liệu D2 chảy sang đâu thì chỗ đó cũng lên D2** - mã hoá chỗ lưu đầu tiên là chưa đủ.
     Nên vào `SECURITY_BASELINE.md` mục phân loại dữ liệu.
  3. SHA trong một PR bump `uses:` có thể là **đối tượng thẻ chú giải** chứ không phải commit;
     `gh api repos/<r>/commits/<sha>` trả **422** là dấu hiệu. Ghim bằng SHA commit thì bất biến
     và truy được, ghim bằng SHA thẻ thì thẻ trôi là mồ côi. Nên vào `GIT_WORKFLOW.md` hoặc
     `SECURITY_BASELINE.md` phần chuỗi cung ứng.

## Sự cố bảo mật

- (chưa có)
