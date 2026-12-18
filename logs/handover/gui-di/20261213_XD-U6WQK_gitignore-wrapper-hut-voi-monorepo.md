# PHIẾU XD-U6WQK - dòng chuẩn `.gitignore` cho wrapper Gradle hụt với hình trạng B

- **Mã phiếu**: XD-U6WQK (mã tạm, máy LM chưa có sổ phiếu)
- **Trạng thái**: MỞ
- **Từ**: phiên `tsumind-org/app-lich` (13/12/2026, lượt CI đầu tiên) - **Đến**: phiên bộ quy ước
  `tsumind-org/tsumind-standards`
- **Ưu tiên**: thấp - đã có cách đi vòng, nhưng mọi repo hình trạng B sẽ gặp lại

## 1. Bối cảnh

`check-standards.sh` mục 2 đòi `.gitignore` của repo con có **đúng nguyên văn** dòng:

```
!gradle/wrapper/gradle-wrapper.jar
```

Dòng này có dấu `/` ở giữa nên git **neo nó vào thư mục chứa `.gitignore`**, tức chỉ khớp
`<gốc repo>/gradle/wrapper/gradle-wrapper.jar`.

Với repo **hình trạng A** (một app ở gốc) thì đúng. Với **hình trạng B - monorepo**
(`PROJECT_STRUCTURE.md` mục 2) thì wrapper nằm ở `apps/<app>/android/gradle/wrapper/`, và dòng trên
**không với tới**. Quy tắc `*.jar` ở ngay trên nó vẫn chặn, nên `gradle-wrapper.jar` không bao giờ
vào repo.

Hệ quả đo được ở `app-lich` ngày 13/12/2026: lượt CI đầu tiên chết ở
`./gradlew: No such file or directory`. Không chỉ bước test Kotlin - `flutter build apk` **cũng**
gọi `./gradlew`, nên cổng APK của CI cũng sẽ chết ở đúng chỗ đó.

## 2. Cách đi vòng đang dùng

Giữ **cả hai** dòng trong `.gitignore` của repo:

```gitignore
*.jar
# Dòng chuẩn của bộ quy ước; cổng mục 2 đòi đúng nguyên văn.
!gradle/wrapper/gradle-wrapper.jar
# Hình trạng B: wrapper nằm trong apps/<app>/android/, dòng trên không với tới.
!**/gradle/wrapper/gradle-wrapper.jar
```

Bỏ dòng đầu thì cổng quy ước đỏ; bỏ dòng sau thì jar không vào repo. Hai dòng cùng tồn tại không
xung đột.

## 3. Việc / đề xuất cụ thể

- [ ] Đổi dòng chuẩn trong mẫu và trong `check-standards.sh` mục 2 sang
      `!**/gradle/wrapper/gradle-wrapper.jar`. Dạng `**/` khớp **cả** hình trạng A lẫn B, nên một
      dòng là đủ cho mọi repo và không repo nào phải giữ hai dòng.
- [ ] Hoặc nếu muốn giữ tương thích ngược: cổng chấp nhận **một trong hai** dạng.

## 4. Việc kèm theo mà bộ quy ước nên cân nhắc

Khi commit wrapper, `app-lich` phát hiện jar mà **mẫu Flutter ship kèm không khớp** checksum Gradle
công bố:

| Thứ | sha256 |
| --- | --- |
| Jar trong mẫu Flutter 3.50.2 | `16caeaf66d57a0d1d2087fef6a97efa62de8da69afa5b908f40db35afc4342da` |
| Gradle 9.5.0 công bố (`gradle-9.5.0-wrapper.jar.sha256`) | `497c8c2a7e5031f6aa847f88104aa80a93532ec32ee17bdb8d1d2f67a194a9c7` |

Một tệp `.jar` trong repo **công khai** là mã chạy được mà không ai đọc được bằng mắt. Đề nghị bộ
quy ước thêm hai yêu cầu cho repo có app Android:

1. `gradle-wrapper.jar` `MUST` là bản chính thức của đúng phiên bản Gradle đang ghim. Lấy từ
   `https://raw.githubusercontent.com/gradle/gradle/v<ver>/gradle/wrapper/gradle-wrapper.jar`
   (jar **không** phát hành rời ở `services.gradle.org`, chỉ có tệp `.sha256`).
2. `gradle-wrapper.properties` `MUST` có `distributionSha256Sum`. Thiếu nó thì wrapper tải và chạy
   bất cứ thứ gì máy chủ trả về.

Bản cài đặt tham chiếu dùng được ngay: `app-lich/scripts/check-gradle-wrapper.sh` (ba nhánh đã thử
âm: jar bị đổi, thiếu `distributionSha256Sum`, thiếu `gradlew`).

## 5. Một cổng nữa đáng đưa lên bộ quy ước

Cùng lượt CI đó, `app-lich` còn phát hiện `actions/setup-java` bị ghim bằng **SHA của
`actions/setup-node`** (cùng chú thích `# v7.2.0`, mà `setup-java` không có v7). Lỗi nằm im nhiều
phiên, chỉ lộ khi runner chạy thật.

Đề nghị thêm `app-lich/scripts/check-action-pins.sh` vào bộ quy ước: mọi action `MUST` ghim SHA 40
ký tự, và `--mang` kiểm SHA đó **có thật** trong kho của chính action. Lưu ý khi cài đặt: SHA có thể
là của **đối tượng thẻ chú giải** (ví dụ `github/codeql-action@v4`), lúc đó `repos/.../commits/<sha>`
trả 422 - phải hỏi thêm `repos/.../git/tags/<sha>`, nếu không cổng báo nhầm.

## 6. Kết quả xử lý (phiên bộ quy ước điền)

-
