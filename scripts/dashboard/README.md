# Dashboard nối API

Trang HTML một file để chọn việc nối API tiếp theo. Có 7 trang: tổng quan, bảng việc, phiếu và bug, 41 màn, route staging, mã F, chờ backend. Bấm vào một dòng để mở chi tiết, bấm `/` để tìm.

## Chạy

```bash
node scripts/dashboard/build.mjs --open
```

Mặc định:

- Lấy `GET {API_BASE_URL}/v3/api-docs` theo `config/staging.json`, lưu lại ở `build/dashboard/api-docs.json`. Staging không trả lời thì dùng bản lưu và ghi cảnh báo lên trang.
- Quét `lib/**/*_api.dart` của cây đang checkout (cả thay đổi chưa commit) để biết route nào app đã gọi.
- Đọc mã F từ `docs/progress/CHECKLIST-TINH-NANG.md`.
- Ghi `build/dashboard/noi-api.html` (thư mục `build/` không vào git).

| Cờ | Dùng khi |
|---|---|
| `--open` | Sinh xong mở trình duyệt |
| `--check` | Kiểm trước khi mở PR (rule 13): thoát mã 1 nếu phần ghi tay chưa theo kịp phiếu, git, BLOCKERS |
| `--api-docs <url\|file>` | Dùng URL hoặc file JSON khác, vd `build/dashboard/api-docs.json` khi không có mạng |
| `--root <thư mục>` | Quét `lib/` và đọc `config/staging.json` ở thư mục khác, vd worktree của nhánh đang làm |
| `--out <file>` | Ghi ra chỗ khác |

Test: `node --test scripts/dashboard/*.test.mjs`

## Phần tự động và phần ghi tay

| Dữ liệu | Nguồn |
|---|---|
| Danh sách route staging | `/v3/api-docs` (tự động) |
| Route nào app đã gọi, route app gọi mà staging chưa có | Quét `lib/**/*_api.dart` (tự động) |
| Danh sách phiếu, bug | Tiêu đề file ở `specs/afp-app/docs/specs/tasks/` và `docs/progress/bugs/` (tự động) |
| Phiếu, bug đã vào main, đang làm | `git log` của `origin/main`, commit chưa merge và nhánh `feat/task-NNN`, `fix/bug-NNN` có trên máy (tự động) |
| Mã F, đã xong hay chưa | `docs/progress/CHECKLIST-TINH-NANG.md` |
| Màn, việc tiếp theo, chờ backend, câu hỏi, route dùng cho màn nào | `scripts/dashboard/data.mjs` (ghi tay) |

Khi sinh trang, bộ sinh in cảnh báo (và hiện ở trang Tổng quan) nếu:

- staging có route mới chưa có trong `ROUTE_USE`: thêm một dòng "METHOD đường dẫn" → màn, phiếu;
- `ROUTE_USE` hoặc `JOBS` nhắc tới route mà staging không còn;
- phiếu hoặc dòng BLOCKERS đang mở chưa có trên checklist hay `data.mjs`; việc trong `JOBS` đã vào `main` hết; `JOBS` nhắc số phiếu không có.

## Bộ quét nhận ra những gì

Trong mỗi file `*_api.dart`:

- hằng `static const name = '...'` và hàm `static String name(...) => '...'`, kể cả ghép `$_base`, `${itinerary(tripId)}`;
- lời gọi `_client.get`, `getEnvelope`, `post`, `postWithoutIdempotency`, `put`, `patch`, `delete` có đối số đầu là hằng của lớp Paths, hằng cùng file, chuỗi viết thẳng (`'$_posts/$postId'`), hoặc biến `final path = Paths.x(...)`;
- đối số là chuỗi cố định, như `Paths.invitation(id, 'accept')`: điền vào đường dẫn, không để `{}`;
- hằng trỏ sang hằng khác (`static const list = _base;`);
- method nhận `String path` làm tham số đầu, kể cả `_page<T>(String path, ...)`: lấy đường dẫn từ lời gọi `method(XxxPaths.name` trong chính file đó và trong `lib/**/*_repository.dart`.

Đường dẫn dựng kiểu khác (ghép chuỗi trong hàm, chọn bằng `? :`) sẽ không được nhận. Khi đó route hiện "Chưa gọi". Thêm ca vào `lib.test.mjs` rồi sửa `lib.mjs`.
