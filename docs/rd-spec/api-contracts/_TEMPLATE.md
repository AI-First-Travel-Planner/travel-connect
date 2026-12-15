# _TEMPLATE.md — Khuôn viết một file API contract

> **Gốc là [`_conventions.md`](../../../specs/afp-ecosystem/api-contracts/_conventions.md) v0.1.** Khuôn này không thay, không bỏ điều nào của quy ước. Nó chỉ nói rõ mỗi điều của quy ước phải hiện ra ở đâu trong file, và thêm những phần BA, Data Engineering cần đọc (journal 15/12 mục 49).
> Văn phong lấy theo contract GĐ1 đã ký (`account-api.md` v0.2): mỗi endpoint có mục đích, bảng field kèm JSON mẫu đầy đủ envelope, quy tắc viết thành câu có lý do, mã lỗi đủ hai câu thông báo.

## A. Nguyên tắc viết

1. **Viết cho người chưa đọc file nào khác.** Một người BA, QA hoặc dev app mở đúng một endpoint phải hiểu được: endpoint làm gì, ai gọi, lúc nào, gửi gì, nhận gì, sai thì sao, app làm gì tiếp. Tham chiếu sang chỗ khác chỉ để đọc thêm, không thay cho nội dung.
2. **Không viết tắt nội dung.** Không dùng "Giữ GĐ1 (§x)", "(GĐ1)", "như trên" thay cho nội dung. Endpoint giữ nguyên GĐ1 vẫn viết đủ các mục, rồi ghi thêm một dòng "Khác GĐ1: không".
3. **Mỗi quy tắc là một câu đủ chủ ngữ, kèm lý do hoặc nguồn.** Viết "Backend trả cùng `202` cho email đã có tài khoản, để không lộ email nào đã đăng ký (BR-03)", không viết "luôn 202 (BR-03)".
4. **Mỗi field, mỗi mã lỗi truy về AC, BR hoặc NFR.** Không truy được thì bỏ, hoặc ghi `[derived]` chờ duyệt. Chưa chốt thì ghi `[chờ xác nhận — OQ-xx]`.
5. **Mỗi request và response có JSON mẫu đầy đủ envelope** (`{ "success": true, "data": … }`), giá trị mẫu là dữ liệu giống thật, không phải `"..."`.
6. **Thuật ngữ dùng lần đầu thì giải thích một lần** trong bảng thuật ngữ ở §1.3 của file.

## B. Quy ước gốc hiện ra ở đâu

Mỗi điều của `_conventions.md` phải thấy được trong file contract, ở đúng chỗ dưới đây:

| `_conventions.md` | Hiện ra ở đâu trong file contract |
|---|---|
| §1 Cấu trúc file: front matter + 6 mục, mỗi endpoint một dòng `registry.md` | Giữ đúng 6 mục, đúng tên mục. Phần thêm nằm trong 6 mục đó, không thêm mục lớn |
| §2 Đường dẫn `/api/{surface}/v1/{domain}/{resource}` | Tiêu đề mỗi endpoint ghi **đường dẫn đầy đủ**, không bỏ tiền tố |
| §3 Envelope thành công, danh sách, lỗi; mã lỗi `{DOMAIN}_{REASON}`; `messageEn` null thì dùng `messageVi` | JSON mẫu của mọi response viết đủ envelope. §3 của file có một ví dụ envelope lỗi kèm `fieldErrors`. §4 đủ hai câu thông báo cho mọi mã |
| §4 Kiểu nguyên thuỷ: UUIDv7, tiền `…Vnd`, ISO UTC, ngày giờ địa phương + IANA, toạ độ, camelCase, enum snake_case, thiếu dữ liệu là `null` + cờ, ước tính có `isEstimate` hoặc `source` | Cột Kiểu và cột Nghĩa của null trong mọi bảng field. Field ước tính ghi rõ cờ đi kèm |
| §5 Header: `Authorization`, `X-Correlation-Id`, `Accept-Language`, `Idempotency-Key` | §1.2 của file liệt kê đủ 4 header. Mỗi endpoint ghi rõ header nào bắt buộc ở endpoint đó |
| §6 Việc chạy lâu: `202` + `jobId` | Endpoint chạy lâu ghi rõ trong mục Response và mục Gọi lại |
| §7 Trạng thái, version, additive và breaking | Front matter + §6 Changelog. Mỗi endpoint có dòng "Khác GĐ1", nói rõ additive hay breaking |
| §8 Quyền riêng tư: không trả mật khẩu, token; ghi rõ contract nào gọi AI | Front matter `calls_ai`. Mỗi endpoint có mục **Dữ liệu và quyền riêng tư**. §3 của file có bảng lưu trữ và xoá |

## C. Khuôn file

````markdown
---
version: v0.1-draft
status: draft | signed | pinned
provider: afp-backend
consumers: [afp-app]               # thêm web nếu trang web dùng
source: PRD v0.7 · FR-XX-01..NN
calls_ai: no | yes                 # yes ⇒ mục Dữ liệu của endpoint ghi rõ field nào gửi cho AI
---
# <domain>.md — <tên nhóm>

> Một đoạn 2–3 câu: contract này giữa ai với ai, phục vụ nhóm chức năng nào.
> Quy ước gốc: `_conventions.md` v0.1. Quy ước chung của bộ nháp: README §1. Kế thừa `<file GĐ1>` thế nào.

## 1. Phạm vi

### 1.1 Chức năng và phần việc
| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|

AC chỉ ở app, không cần API: liệt kê từng mã kèm lý do một vế.

### 1.2 Quy ước áp dụng cho file này
- Tiền tố đường dẫn, surface.
- Header (đủ 4 header của `_conventions.md` §5): bảng Header | Khi nào gửi | Ghi chú.
- Cách xác thực: token loại gì, lấy mã tài khoản từ đâu.
- Kiểm quyền theo đối tượng, thử lại, ngôn ngữ: một câu mỗi điều.

### 1.3 Thuật ngữ
| Từ | Nghĩa trong file này |
|---|---|

### 1.4 Luồng gọi theo chức năng
| Chức năng | Màn | Thứ tự gọi, viết thành câu ngắn |
|---|---|---|

Luồng chạm từ 3 hệ trở lên thì thêm sơ đồ Mermaid.

## 2. Endpoint

### 2.x `METHOD /api/app/v1/<domain>/<resource>` — <động từ + đối tượng>

- **Mục đích:** 2–3 câu. Ai gọi, lúc nào, để được gì. Vì sao endpoint này tồn tại.
- **Phủ:** AC-… · BR-… · NFR-…
- **Màn gọi và luồng:** màn RD-xx, người dùng bấm gì thì gọi. Trước đó gọi gì, sau khi thành công app làm gì tiếp.
- **Auth:** không | Bearer `<loại token>`. Giải thích vì sao.
  - Kiểm quyền theo đối tượng (khi có): kiểm sở hữu thế nào; không thuộc người gọi thì trả gì.
- **Header:** những header bắt buộc ở endpoint này, mỗi header một câu.
- **HTTP** (khi chọn mã khác thông thường): vì sao chọn method và mã thành công này. Response có token thì `Cache-Control: no-store`.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|

  Phân loại: `thường` · `PII` (dữ liệu cá nhân) · `nhạy cảm` (mật khẩu, token, vị trí).
  Ràng buộc: độ dài, khoảng giá trị, danh sách giá trị, số phần tử, không trùng.

```json
{ "...": "JSON request mẫu, giá trị giống thật" }
```

- **Response `<mã>`:** một câu nói khi nào trả mã này.

| Field | Kiểu | Null | Nghĩa của null | Nguồn | Mô tả |
|---|---|---|---|---|---|

  Nguồn: `người nhập` · `máy chủ tính` · `bên ngoài` · `AI`.

```json
{ "success": true, "data": { "...": "JSON response mẫu, đủ envelope" } }
```

- **Quy tắc nghiệp vụ:** đánh số theo thứ tự Backend xử lý; mỗi bước là một câu có lý do hoặc nguồn.
  - Trạng thái thay đổi: `<Thực thể>` A → B.
  - Tác dụng phụ: gửi email, đẩy thông báo; gửi đồng bộ hay xếp hàng.
  - Nguyên tử: phần nào phải cùng thành công; hỏng giữa chừng thì sao.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|

  Câu thông báo của từng mã ở §4. Endpoint có lỗi theo trường thì kèm một JSON lỗi mẫu.

- **Gọi lại và đồng thời:**
  - Idempotency: gọi lại cùng `Idempotency-Key` thì nhận gì; PUT, DELETE, GET tự idempotent thì ghi vậy.
  - Đồng thời: hai request cùng lúc thì sao (ghi sau thắng, `version`, ràng buộc duy nhất).
  - Giới hạn tần suất, hiệu năng (khi có).
- **Dữ liệu và quyền riêng tư:** field nào không ghi log; field nào gửi ra dịch vụ ngoài (AI, email, FCM, Firebase); dữ liệu nào được lưu (chi tiết ở bảng lưu trữ §3).
- **Khác GĐ1:** không | mô tả thay đổi, additive hay breaking.
- **Câu hỏi mở** (khi có).

## 3. Mô hình dữ liệu

### 3.x `<Kiểu>`
Một câu: kiểu này là gì, endpoint nào trả.

| Field | Kiểu | Null | Nghĩa của null | Ràng buộc | Phân loại | Nguồn | Mô tả |
|---|---|---|---|---|---|---|---|

### Enum
| Enum | Giá trị (snake_case) → nghĩa tiếng Việt | Nguồn |
|---|---|---|

App gặp giá trị lạ: theo README §1.1.

### Vòng đời (thực thể có trạng thái)
| Từ | Sang | Do việc gì, endpoint nào |
|---|---|---|

### Lỗi theo trường (`error.details.fieldErrors`)
Một JSON lỗi mẫu đầy đủ envelope, và câu giải thích `field` là đường dẫn gì.

### Lưu trữ và quyền riêng tư
| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|

Ghi cả dữ liệu phụ: kho idempotency, bộ đếm, token máy, log dịch vụ ngoài. Sự kiện phát cho hệ khác: chỉ ghi khi có hệ tiêu thụ.

## 4. Mã lỗi

Mọi mã file này dùng, kể cả mã chung, đủ hai câu thông báo:

| Code | HTTP | messageVi | messageEn | Khi nào | App làm gì |
|---|---|---|---|---|---|

## 5. Mock

Câu nói môi trường nào bật mock, production từ chối giá trị mock.

| Đầu vào | Kết quả |
|---|---|

Ca kiểm contract: mỗi mã thành công và mỗi mã lỗi của từng endpoint có ít nhất một dòng; mã nào chưa có thì ghi lý do.

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
````

## D. Quyết định còn mở của khuôn

| Mã | Câu hỏi | Đề xuất | Đổi `_conventions.md`? |
|---|---|---|---|
| Q1 | Thêm lớp OpenAPI 3.1 cạnh Markdown (lint, mock, kiểm contract trong CI) | Thêm khi contract chuyển sang `signed`. Công cụ lint và mock là dependency mới của repo spec và Backend (luật #5) | Có, additive, kèm `CASC-E` |
| Q2 | Lỗi theo RFC 9457 thay envelope | Giữ envelope đã ký | Không |
| Q3 | Đồng thời bằng `ETag` + `If-Match` | Thêm, cần cho nhóm C, D | Có, additive, kèm `CASC-E` |
| Q4 | Phân trang con trỏ | Giữ offset; con trỏ cho bảng tin, tin nhắn khi viết nhóm E | Khi viết nhóm E |
| Q5 | `traceparent` thay `X-Correlation-Id` | Giữ | Không |

Ví dụ viết đủ một file: [account.md](account.md).
