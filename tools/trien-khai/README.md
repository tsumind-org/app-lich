# `tools/trien-khai` - công cụ triển khai website

Gói này chỉ chứa **wrangler**, công cụ đẩy bản dựng website lên Cloudflare Pages.

## Vì sao tách ra khỏi `apps/web`

Wrangler kéo theo **133 gói** phụ thuộc. Khi nó còn là `devDependency` của `apps/web`, mọi lượt
`npm ci` để **dựng** website đều cài cả 133 gói đó: trên máy lập trình viên, trong job CI chỉ kiểm
kiểu và ngân sách, và trong mọi lượt dựng không hề triển khai gì.

Số đo ngày 13/12/2026, cùng một `package-lock.json`:

| Cây | Số gói |
| --- | --- |
| `apps/web` khi còn wrangler | 474 |
| `apps/web` sau khi tách | 341 |
| `tools/trien-khai` (chỉ wrangler) | 133 |

Hai hệ quả thật, không phải chuyện gọn gàng:

1. **Bề mặt chuỗi cung ứng của bản dựng.** 133 gói đó không đóng góp một byte nào vào trang web,
   nhưng script `postinstall` của chúng vẫn chạy trong mọi lượt dựng. Công cụ triển khai không có
   lý do gì để nằm cùng cây với công cụ dựng.
2. **Cổng CI chậm hơn và nhiễu hơn.** Dependabot và cảnh báo lỗ hổng của `apps/web` lẫn lộn giữa
   phụ thuộc thật sự đi vào trang và phụ thuộc của một công cụ dòng lệnh.

## Dùng thế nào

Chỉ workflow `.github/workflows/trien-khai-web.yml` gọi gói này, và nó gọi **sau** khi `apps/web`
đã dựng xong:

```bash
cd apps/web      && npm ci && npm run build   # dựng, chưa có secret nào trong môi trường
cd tools/trien-khai && npm ci                 # cài wrangler, vẫn chưa có secret nào
npx --no-install wrangler pages deploy ../../apps/web/dist --project-name=lich-tsumind --branch=main
```

`MUST NOT` quay lại `cloudflare/wrangler-action`: action đó nạp `CLOUDFLARE_API_TOKEN` vào
`process.env` **rồi mới** chạy `npm i wrangler@4` (không ghim, không `--ignore-scripts`). Xem chú
thích đầy đủ trong workflow và `logs/STATE.md` mục "Sự cố" ngày 13/12/2026.
