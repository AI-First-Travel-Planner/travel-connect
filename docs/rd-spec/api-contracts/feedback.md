---
version: v0.2-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.7 · FR-TK-15 · RD-39n
calls_ai: no
---
# feedback.md — Góp ý và báo lỗi (nhóm A)

> Contract cho một việc: người dùng gửi một mục góp ý hoặc báo lỗi từ trong app. Phía quản trị (hàng AD-09: xem, đánh dấu đã xử lý) khai ở nhóm F, không nằm trong file này.
> Quy ước gốc: [`_conventions.md`](../../../specs/afp-ecosystem/api-contracts/_conventions.md) v0.1. Quy ước chung của bộ nháp: [README.md](README.md) §1. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> Endpoint này **mới so với GĐ1**: contract GĐ1 không có góp ý, nên không có phần nào để so sánh.
> Contract này **không gọi AI**.

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-TK-15 | Góp ý và báo lỗi | Nhận mục góp ý, gắn với tài khoản, đưa vào hàng AD-09 ở trạng thái Chưa xử lý | Hiện bảng góp ý; chọn loại; đếm ký tự; khoá nút Gửi khi nội dung trống; tự lấy phiên bản app, đời máy, phiên bản Android, màn đang mở; hiện dòng báo "gửi kèm thông tin máy, không gửi vị trí" |

**AC chỉ ở app, không cần API:** AC-TK-15.1 (nút Gửi bị khoá khi nội dung trống) và AC-TK-15.3 (dòng báo kèm thông tin máy, không gửi vị trí) là hành vi của giao diện. Backend vẫn tự kiểm nội dung trống, vì không được tin vào việc app đã chặn.

**Không có kênh trả lời trong app.** Quản trị viên đánh dấu đã xử lý thì người gửi không nhận thông báo (AC-TK-15.4). Vì vậy contract này không có endpoint xem lại góp ý đã gửi, không có field trạng thái trả về app, và không có sự kiện thông báo.

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** surface `app`, domain `feedback`, tiền tố `/api/app/v1/` (`_conventions.md` §2).
- **Envelope:** thành công `{ "success": true, "data": … }`; lỗi `{ "success": false, "error": { "code", "messageVi", "messageEn", "details": { "correlationId" } } }` (`_conventions.md` §3). App hiển thị `messageVi`.
- **Header** (`_conventions.md` §5):

| Header | Khi nào gửi | Ghi chú |
|---|---|---|
| `Authorization: Bearer <ID token Firebase>` | Mọi lời gọi | Backend lấy người gửi từ token, không từ tham số ([account.md](account.md) §1.2) |
| `X-Correlation-Id` | Mọi lời gọi | UUIDv7 do app sinh; trả lại trong header và `error.details.correlationId` |
| `Accept-Language` | Không bắt buộc | App chỉ có tiếng Việt, gửi `vi` |
| `Idempotency-Key` | Bắt buộc ở `POST` | UUIDv7 do app sinh mỗi lần người dùng bấm Gửi; thử lại giữ nguyên key |

- **Kiểm quyền theo đối tượng:** endpoint chỉ tạo mục mới cho tài khoản trong token, không đọc được dữ liệu của ai khác.
- **Thử lại:** thử lại khi lỗi mạng hoặc `5xx`, luôn với cùng `Idempotency-Key`. Nhận `429` thì chờ theo `Retry-After`.
- **Kiểu dữ liệu** (`_conventions.md` §4): ID là UUIDv7; thời điểm là ISO 8601 UTC; field camelCase, giá trị enum snake_case.

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Góp ý | Mục người dùng gửi với `type = feedback`: ý kiến, đề xuất |
| Báo lỗi | Mục người dùng gửi với `type = bug_report`: app chạy sai hoặc hỏng |
| Hàng AD-09 | Danh sách mục góp ý mà quản trị viên xem ở nhóm F |
| Chưa xử lý, Đã xử lý | Hai trạng thái của một mục (PRD Mục 5, vòng đời Góp ý). Mục mới tạo luôn Chưa xử lý |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Gửi góp ý hoặc báo lỗi | RD-39n | Người dùng chọn loại, nhập nội dung. Khi nội dung không trống, nút Gửi mở. Bấm Gửi thì app gọi §2.1. Nhận `201` thì app đóng bảng và báo "Đã gửi. Cảm ơn bạn đã góp ý" (AC-TK-15.2) |

## 2. Endpoint

### 2.1 `POST /api/app/v1/feedback` — gửi góp ý hoặc báo lỗi

- **Mục đích:** người dùng gửi một mục góp ý hoặc báo lỗi cho đội sản phẩm. App tự đính kèm thông tin máy để đội xử lý tái hiện lỗi, và không gửi vị trí. Mục được đưa vào hàng AD-09 ở trạng thái Chưa xử lý.
- **Phủ:** AC-TK-15.1 (phần kiểm ở máy chủ), 15.2, 15.3, 15.4 · R-13.2 · R-14.9 · NFR-02.
- **Màn gọi và luồng:** RD-39n, người dùng bấm "Gửi". Thành công thì app đóng bảng và báo "Đã gửi. Cảm ơn bạn đã góp ý". Lỗi theo trường thì app ở lại bảng, giữ nội dung đã nhập.
- **Auth:** Bearer ID token Firebase. Người chưa đăng nhập không gửi được. Tài khoản bị khoá không có phiên nên cũng không gửi được (`403 ACCOUNT_SUSPENDED`).
- **Header:** `Idempotency-Key` bắt buộc, vì endpoint tạo dữ liệu.
- **HTTP:** `201 Created` khi tạo mục mới.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `type` | enum | ✔ | `feedback` Góp ý · `bug_report` Báo lỗi | thường | Loại mục người dùng chọn |
| body | `content` | string | ✔ | 1–1000 ký tự sau khi bỏ khoảng trắng hai đầu | PII (người dùng có thể viết thông tin cá nhân) | Nội dung người dùng nhập. Đếm theo ký tự người dùng nhìn thấy, không theo byte `[derived]` |
| body | `appVersion` | string | ✔ | Ví dụ `1.0.0+12` | thường | Phiên bản app đang cài |
| body | `deviceModel` | string | ✔ | ≤ 100 ký tự | thường | Đời máy, ví dụ `Pixel 7` |
| body | `androidVersion` | string | ✔ | Ví dụ `14` | thường | Phiên bản Android |
| body | `screen` | string | ✔ | ≤ 50 ký tự | thường | Mã màn đang mở khi bấm gửi, ví dụ `RD-35` |

  **Không có field vị trí và không có field email.** Backend lấy người gửi từ token. Quyền vị trí không liên quan đến góp ý (AC-TK-15.3).

```json
{ "type": "bug_report",
  "content": "Bản đồ không hiện tuyến ngày 2.",
  "appVersion": "1.0.0+12",
  "deviceModel": "Pixel 7",
  "androidVersion": "14",
  "screen": "RD-35" }
```

- **Response `201`:** mục đã được tạo.

| Field | Kiểu | Null | Nghĩa của null | Nguồn | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | máy chủ | Mã mục góp ý. App không cần dùng; trả để tra khi cần hỗ trợ |
| `createdAt` | ISO UTC | — | | máy chủ | Lúc Backend nhận mục |

```json
{ "success": true, "data": {
  "id": "01940000-0000-7000-8000-0000000f0001",
  "createdAt": "2026-12-16T03:20:00Z"
} }
```

- **Quy tắc nghiệp vụ:**
  1. Backend bỏ khoảng trắng hai đầu của `content` rồi kiểm độ dài. Trống thì trả `FEEDBACK_CONTENT_EMPTY`; quá 1000 ký tự thì `FEEDBACK_CONTENT_TOO_LONG`. App đã chặn nút Gửi khi trống (AC-TK-15.1), nhưng máy chủ vẫn kiểm vì không được tin vào máy khách.
  2. `type` không thuộc hai giá trị thì trả `FEEDBACK_TYPE_INVALID`.
  3. Backend trả hết lỗi theo trường trong một lần, không dừng ở lỗi đầu tiên.
  4. Mục hợp lệ được tạo ở trạng thái Chưa xử lý, gắn với `accountId` lấy từ token, và vào hàng AD-09 (FR-QT-85).
  5. Khi quản trị viên đánh dấu Đã xử lý, Backend **không** gửi gì cho người dùng (AC-TK-15.4).
  - Trạng thái thay đổi: một mục mới, từ chưa có sang Chưa xử lý.
  - Tác dụng phụ: không gửi email, không gửi thông báo đẩy.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `FEEDBACK_INVALID` | 422 | Có field sai; chi tiết trong `fieldErrors` gồm `FEEDBACK_CONTENT_EMPTY`, `FEEDBACK_CONTENT_TOO_LONG`, `FEEDBACK_TYPE_INVALID` | Báo tại đúng ô, giữ nội dung đã nhập |
| `COMMON_RATE_LIMITED` | 429 | Gửi quá nhiều lần trong thời gian ngắn. Ngưỡng `[chờ xác nhận — OQ-12 chưa nêu góp ý]` | Báo thử lại sau, chờ theo `Retry-After`, giữ nội dung |
| `COMMON_IDEMPOTENCY_KEY_REQUIRED` | 400 | Thiếu `Idempotency-Key` | Lỗi của app; không xảy ra nếu app làm đúng |
| `COMMON_IDEMPOTENCY_KEY_MISMATCH` | 422 | Cùng key nhưng nội dung khác lần trước | Lỗi của app |
| `COMMON_IDEMPOTENCY_IN_PROGRESS` | 409 | Lần gửi trước cùng key đang xử lý | Chờ 1 giây rồi gọi lại cùng key |
| `AUTH_TOKEN_EXPIRED`, `AUTH_TOKEN_INVALID`, `AUTH_SESSION_REVOKED` | 401 | Phiên hết hạn hoặc đã thu hồi | Làm mới token một lần; vẫn lỗi thì mở RD-71f, **giữ nội dung đã nhập** |
| `ACCOUNT_SUSPENDED` | 403 | Tài khoản bị quản trị viên khoá | Mở RD-71i |
| `COMMON_SERVICE_UNAVAILABLE` | 503 | Dịch vụ tạm lỗi | Báo thử lại, giữ nội dung, gọi lại cùng key |

  Ví dụ lỗi theo trường:

```json
{ "success": false, "error": {
  "code": "FEEDBACK_INVALID",
  "messageVi": "Góp ý chưa hợp lệ.",
  "messageEn": "Invalid feedback.",
  "details": {
    "correlationId": "c-01940000-0000-7000-8000-000000000003",
    "fieldErrors": [
      { "field": "content", "code": "FEEDBACK_CONTENT_TOO_LONG", "messageVi": "Nội dung tối đa 1000 ký tự." }
    ]
  }
} }
```

- **Gọi lại và đồng thời:**
  - Idempotency: gọi lại cùng `Idempotency-Key` thì nhận lại đúng `201` lần trước, không tạo mục thứ hai. Điều này cần khi mạng đứt sau khi Backend đã nhận.
  - Đồng thời: hai lần gửi khác key tạo hai mục riêng, vì người dùng có thể gửi hai ý khác nhau.
  - Giới hạn tần suất: `[chờ xác nhận — OQ-12 chưa nêu góp ý]`. NFR-17 chỉ yêu cầu chặn lạm dụng nói chung.
- **Dữ liệu và quyền riêng tư:**
  - Không ghi log `content` (người dùng có thể viết thông tin cá nhân) và không ghi log email.
  - Không thu vị trí. Không gửi `content` cho bên thứ ba.
  - Bảng lưu trữ ở mục 3.2.
- **Khác GĐ1:** endpoint mới (additive); GĐ1 không có góp ý.
- **Câu hỏi mở:** số phận mục góp ý khi xoá tài khoản, xem mục 3.2 `[chờ xác nhận]`.

## 3. Mô hình dữ liệu

### 3.1 Mục góp ý (`Feedback`)

Backend lưu; app chỉ nhận lại `id` và `createdAt`. Mô hình đầy đủ cho quản trị (đọc, đánh dấu Đã xử lý) khai ở nhóm F, nên bảng dưới chỉ ghi các field do app gửi cộng field máy chủ thêm.

| Field | Kiểu | Null | Nghĩa của null | Ràng buộc | Phân loại | Nguồn | Mô tả |
|---|---|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | | thường | máy chủ | Mã mục |
| `accountId` | UUIDv7 | — | | | thường | máy chủ | Lấy từ token |
| `type` | enum | — | | `feedback` · `bug_report` | thường | người nhập | Loại mục |
| `content` | string | — | | 1–1000 ký tự | PII | người nhập | Nội dung |
| `appVersion` | string | — | | | thường | máy chủ nhận từ app | Phiên bản app |
| `deviceModel` | string | — | | ≤ 100 ký tự | thường | máy chủ nhận từ app | Đời máy |
| `androidVersion` | string | — | | | thường | máy chủ nhận từ app | Phiên bản Android |
| `screen` | string | — | | ≤ 50 ký tự | thường | máy chủ nhận từ app | Màn đang mở |
| `status` | enum | — | | `unprocessed` Chưa xử lý · `processed` Đã xử lý | thường | máy chủ | Mục mới luôn `unprocessed`. Đổi sang `processed` ở nhóm F |
| `createdAt` | ISO UTC | — | | | thường | máy chủ | Lúc nhận |

Quyền xem mục (ai trong nhóm quản trị xem được `content` và tài khoản gửi) do nhóm F quyết.

### 3.2 Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản (BR-04) |
|---|---|---|---|---|
| `Feedback` | PII (`content`) | Cơ sở dữ liệu Backend | `[chờ xác nhận]` | `[chờ xác nhận]`: bản nháp đề xuất **xoá cùng tài khoản**, theo BR-04 "mọi dữ liệu người dùng tạo". Nếu đội muốn giữ để tra lỗi thì phải bỏ liên kết với tài khoản và bỏ nội dung có thể chứa thông tin cá nhân |
| `Idempotency-Key` và response đã trả | thường | Backend | 24 giờ `[derived]` | Tự hết |

[account.md](account.md) §3.7 chưa có dòng cho góp ý; sẽ thêm khi chốt câu hỏi trên.

Sự kiện phát cho hệ khác: không có. GĐ1 không thu analytics (NFR-07).

## 4. Mã lỗi

Mọi mã file này dùng, gồm cả mã chung (README §1.3, `account-api.md` §4.1).

**Mã riêng của góp ý**

| Code | HTTP | messageVi | messageEn | Khi nào | App làm gì |
|---|---|---|---|---|---|
| `FEEDBACK_INVALID` | 422 | Góp ý chưa hợp lệ. | Invalid feedback. | §2.1 có field sai | Báo tại đúng ô theo `fieldErrors` |
| `FEEDBACK_CONTENT_EMPTY` | 422 (`fieldErrors`) | Bạn chưa nhập nội dung. | Content is empty. | Nội dung trống sau khi bỏ khoảng trắng | Báo tại ô nội dung |
| `FEEDBACK_CONTENT_TOO_LONG` | 422 (`fieldErrors`) | Nội dung tối đa 1000 ký tự. | Content must be at most 1000 characters. | Nội dung quá 1000 ký tự | Báo tại ô nội dung |
| `FEEDBACK_TYPE_INVALID` | 422 (`fieldErrors`) | Loại góp ý không hợp lệ. | Invalid feedback type. | `type` không phải hai giá trị cho phép | Lỗi của app; báo lỗi chung |

**Mã chung file này dùng**

| Code | HTTP | messageVi | messageEn | Khi nào | App làm gì |
|---|---|---|---|---|---|
| `ACCOUNT_SUSPENDED` | 403 | Tài khoản của bạn đã bị khoá vì vi phạm quy tắc cộng đồng, nên bạn chưa đăng nhập được. Nếu bạn cho là có nhầm lẫn, hãy gửi yêu cầu xem lại. | Your account has been suspended. | Tài khoản bị khoá | Mở RD-71i |
| `AUTH_TOKEN_INVALID` | 401 | Phiên đăng nhập không hợp lệ. Vui lòng đăng nhập lại. | Invalid session. Please sign in again. | Token sai | Mở RD-71f, giữ nội dung |
| `AUTH_TOKEN_EXPIRED` | 401 | Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại. | Session expired. Please sign in again. | Token hết hạn | Làm mới token một lần; vẫn lỗi thì mở RD-71f |
| `AUTH_SESSION_REVOKED` | 401 | Bạn đã đăng xuất. Vui lòng đăng nhập lại. | You have signed out. Please sign in again. | Token đã thu hồi | Mở RD-71f |
| `COMMON_IDEMPOTENCY_KEY_REQUIRED` | 400 | Thiếu mã chống gửi trùng. | Idempotency-Key header is required. | Thiếu key | Lỗi của app |
| `COMMON_IDEMPOTENCY_KEY_MISMATCH` | 422 | Mã chống gửi trùng đã dùng cho yêu cầu khác. | The Idempotency-Key was already used for a different request. | Cùng key, nội dung khác | Lỗi của app |
| `COMMON_IDEMPOTENCY_IN_PROGRESS` | 409 | Yêu cầu trước đang được xử lý, vui lòng chờ. | The previous request is still being processed. | Lần gửi trước cùng key chưa xong | Chờ 1 giây, gọi lại cùng key |
| `COMMON_RATE_LIMITED` | 429 | Bạn thao tác quá nhanh, vui lòng thử lại sau. | Too many requests, please retry later. | Quá giới hạn tần suất | Chờ theo `Retry-After` |
| `COMMON_SERVICE_UNAVAILABLE` | 503 | Dịch vụ tạm thời gián đoạn, vui lòng thử lại. | Service temporarily unavailable. | Dịch vụ tạm lỗi | Báo thử lại, giữ nội dung |

## 5. Mock

Môi trường thử bật mock theo ADR-E07. Giá trị mock chỉ có ở môi trường thử; production từ chối.

| Đầu vào | Kết quả |
|---|---|
| Body hợp lệ, `Bearer mock:user-a` | `201` với `id` và `createdAt` |
| `content = "   "` (chỉ khoảng trắng) | `422 FEEDBACK_INVALID` + `FEEDBACK_CONTENT_EMPTY` |
| `content` dài 1001 ký tự | `422 FEEDBACK_INVALID` + `FEEDBACK_CONTENT_TOO_LONG` |
| `type = "complaint"` | `422 FEEDBACK_INVALID` + `FEEDBACK_TYPE_INVALID` |
| `content = "ratelimit"` | `429 COMMON_RATE_LIMITED`, `Retry-After: 60` |
| `content = "flaky"` | Lần đầu `503 COMMON_SERVICE_UNAVAILABLE`, lần sau cùng key `201` |
| Thiếu `Idempotency-Key` | `400 COMMON_IDEMPOTENCY_KEY_REQUIRED` |
| Cùng key, `content` khác | `422 COMMON_IDEMPOTENCY_KEY_MISMATCH` |
| Key `01940000-0000-7000-8000-00000000busy` | `409 COMMON_IDEMPOTENCY_IN_PROGRESS` |
| `Bearer mock:suspended` | `403 ACCOUNT_SUSPENDED` |
| `Bearer mock:expired` | `401 AUTH_TOKEN_EXPIRED` |

**Ca kiểm contract:** mỗi mã thành công và mỗi mã lỗi ở mục 2 có ít nhất một dòng trên.

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.1-draft | 15/12/2026 | Bản nháp đầu, từ PRD v0.7 FR-TK-15 | — |
| v0.2-draft | 16/12/2026 | Viết lại theo `_TEMPLATE.md` bản `_conventions.md` làm gốc (journal mục 50): thêm mục đích, quy ước áp dụng, thuật ngữ, bảng request và response có cột Mô tả và Phân loại, quy tắc viết thành câu có lý do, bảng lỗi có cột "App làm gì", mô hình `Feedback`, bảng lưu trữ, mã lỗi đủ hai câu cho cả mã chung, mock. Không đổi hình dạng API. Thêm câu hỏi mở: số phận mục góp ý khi xoá tài khoản | — |
