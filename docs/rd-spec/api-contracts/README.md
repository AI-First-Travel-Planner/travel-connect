# API contract nháp — RD (travel-connect)

> **Trạng thái: nháp đề xuất cho Backend**, chưa `signed`. Nguồn: [PRD.md](../PRD.md) v0.7 (88 FR, 387 AC), [USERFLOW.md](../USERFLOW.md), [FEATURE-LIST.md](../FEATURE-LIST.md) v1.5.
> App là CONSUMER, `afp-backend` là PROVIDER. Bản chính thức nằm ở `specs/afp-ecosystem/api-contracts/` (chỉ đọc ở repo này). Backend duyệt bản nháp này thì chuyển sang đó qua PR của repo spec, cùng dòng `registry.md` và `CASC-E`.
> Viết theo từng nhóm như PRD, mỗi nhóm dừng chờ Sang duyệt. Đã viết: **khung chung + nhóm A**.
> Khuôn viết từng file và từng endpoint: [_TEMPLATE.md](_TEMPLATE.md).

## 1. Khung chung

### 1.1 Quy ước

Áp nguyên văn [`_conventions.md`](../../../specs/afp-ecosystem/api-contracts/_conventions.md) v0.1. Không lặp lại ở đây. Tóm tắt những điểm các file dưới đây dựa vào:

| Mục | Quy ước |
|---|---|
| Đường dẫn | `/api/{app\|web}/v1/{domain}/{resource}` · nội bộ `/internal/**` |
| Envelope | `{success:true,data}` · danh sách thêm `pagination{limit,offset,total}` · lỗi `{success:false,error:{code,messageVi,messageEn,details:{correlationId}}}` |
| Kiểu | ID UUIDv7 · tiền VND số nguyên hậu tố `Vnd` · thời điểm ISO 8601 UTC · ngày giờ địa phương `YYYY-MM-DD`, `HH:mm` + múi giờ IANA · toạ độ `{lat,lng}` · field camelCase · enum snake_case |
| Dữ liệu thiếu | `null` + cờ trạng thái, không bao giờ `0` (BR-01). Số ước tính có `isEstimate:true` hoặc `source` |
| Giá trị lạ | Field lạ: app bỏ qua (rule 04). Giá trị enum lạ: app coi như "chưa xác định", không báo lỗi, không ẩn cả mục `[derived]`. Thêm giá trị enum là minor |
| Header | `Authorization: Bearer` · `X-Correlation-Id` · `Accept-Language` · `Idempotency-Key` (UUIDv7) cho mọi POST tạo dữ liệu hoặc gọi AI |
| Việc chạy lâu | `202` + `jobId`, app hỏi trạng thái 2 giây một lần (NFR-09) |
| Phiên bản | vX.Y; thêm field là minor, đổi nghĩa hoặc bỏ field là breaking, cần consumer ACK |
| Riêng tư | Không trả mật khẩu, token. Lời gọi AI chỉ gửi dữ liệu chuyến, không gửi email, tên. Contract nào gọi AI phải ghi rõ |

### 1.2 Xác thực — đề xuất, chờ sửa ADR-E06

Sang chốt 15/12 (journal mục 47): đăng ký và đăng nhập bằng email **đi qua Backend**. Khác contract GĐ1 `account-api.md` §1.1 (app gọi thẳng nhà cung cấp danh tính). Luật #6 không nới được, nên phần này là đề xuất, **chờ sửa ADR-E06 (`Proposed`)** trước khi Backend làm.

1. App gửi email và mật khẩu (hoặc ID token Google) cho Backend qua HTTPS. Backend kiểm với Firebase Authentication, **không lưu, không ghi log mật khẩu**.
2. Backend trả **custom token Firebase**. App gọi `signInWithCustomToken`, rồi dùng **ID token Firebase** ở `Authorization: Bearer` cho mọi lời gọi sau. Khớp rule 02: `firebase_auth` chỉ dùng custom token.
3. Backend kiểm chữ ký, `iss`, `aud`, `exp` của ID token, lấy `Account.id` từ token. **Không bao giờ** lấy mã tài khoản từ tham số client gửi.
4. Làm mới token do SDK Firebase lo. Làm mới hỏng ⇒ phiên hết hạn ⇒ app mở RD-71f (AC-TK-05.3).
5. Backend đếm số lần sai mật khẩu, khoá 15 phút, và chỉ báo tài khoản bị khoá sau khi mật khẩu đúng. Đó là lý do phải đi qua Backend: AC-TK-05.1, 05.4, 05.5, BR-03.

### 1.3 Lỗi chung

Dùng bảng mã chung của GĐ1 (`account-api.md` §4.1): `AUTH_TOKEN_MISSING` · `AUTH_TOKEN_INVALID` · `AUTH_TOKEN_EXPIRED` · `AUTH_SESSION_REVOKED` · `ACCOUNT_NOT_REGISTERED` · `COMMON_BAD_REQUEST` · `COMMON_VALIDATION_FAILED` · `COMMON_IDEMPOTENCY_KEY_REQUIRED` · `COMMON_IDEMPOTENCY_KEY_MISMATCH` · `COMMON_IDEMPOTENCY_IN_PROGRESS` · `COMMON_RATE_LIMITED` · `COMMON_NOT_FOUND` · `COMMON_INTERNAL_ERROR` · `COMMON_SERVICE_UNAVAILABLE`. Giữ các hành vi chung đi kèm:

- **Kiểm quyền theo đối tượng:** tài nguyên không thuộc người gọi trả `404 *_NOT_FOUND`, như không tồn tại.
- **Lỗi theo trường:** `error.details.fieldErrors[] = {field, code, messageVi}` để app báo lỗi ngay tại ô (AC-TK-01.1, 04.3, 07.2).
- **Thử lại:** POST chỉ thử lại với cùng `Idempotency-Key` (NFR-13). `429` chờ theo header `Retry-After`.
- **Ngôn ngữ:** app chỉ có tiếng Việt (OQ-08), nên hiện `messageVi`; `messageEn` có thể `null` (BR-02).

Mã chung thêm mới (áp mọi file nháp):

| Code | HTTP | messageVi | messageEn | Dùng khi |
|---|---|---|---|---|
| `ACCOUNT_SUSPENDED` | 403 | Tài khoản của bạn đã bị khoá vì vi phạm quy tắc cộng đồng, nên bạn chưa đăng nhập được. Nếu bạn cho là có nhầm lẫn, hãy gửi yêu cầu xem lại. | Your account has been suspended. | Mọi lời gọi có Bearer của tài khoản đang bị khoá; app mở RD-71i (AC-TK-05.5, R-14.3) |

Mã chung của các nhóm sau (vd xung đột `version`, vai trò trong chuyến không đủ quyền) thêm vào bảng này khi viết nhóm đó.

### 1.4 Hạn mức và giới hạn tần suất

| Loại | Giá trị | Mã lỗi | Nguồn |
|---|---|---|---|
| Sai mật khẩu | 5 lần liên tiếp ⇒ khoá đăng nhập bằng mật khẩu 15 phút | `429 AUTH_PASSWORD_SIGN_IN_LOCKED` | AC-TK-05.1, NFR-17 |
| Đăng ký, quên mật khẩu, xoá trên web, gửi lại email xác minh | `[chờ xác nhận — OQ-12]` | `429 COMMON_RATE_LIMITED` + `Retry-After` | NFR-17 |
| Hạn mức AI theo ngày (lên lịch · trợ lý · quét hoá đơn) | Khai ở nhóm B | Khai ở nhóm B | R-00.3, NFR-17 |

### 1.5 Phân trang

Mọi danh sách trả `pagination {limit, offset, total}` (`_conventions.md`). Mặc định `limit=20`, tối đa `100`, `offset=0`. Danh sách cuộn vô tận (bảng tin, tin nhắn) có thể cần kiểu con trỏ: quyết khi viết nhóm E, đổi quy ước thì sửa `_conventions.md` trước.

### 1.6 Mock

Mỗi file có mục 5 Mock, theo cách của GĐ1: token giả `Bearer mock:<tên>` và giá trị đặc biệt trong body để gọi ra từng nhánh lỗi. App code bằng mock, không chờ Backend (rule 09).

## 2. Danh sách file

| Nhóm | File | Bề mặt | Trạng thái |
|---|---|---|---|
| A | [account.md](account.md) | app | Nháp, chờ duyệt |
| A | [web-account.md](web-account.md) | web | Nháp, chờ duyệt |
| A | [feedback.md](feedback.md) | app | Nháp, chờ duyệt |
| B → G | Chưa viết | | |

## 3. So với contract GĐ1 (nhóm A)

| Contract GĐ1 | Thay đổi đề xuất | Căn cứ |
|---|---|---|
| `account-api.md` §1.1: app gọi thẳng IdP để đăng ký, đăng nhập | Đi qua Backend, trả custom token (§1.2) | journal mục 47; BR-03; AC-TK-05 |
| `POST /account/password-reset-requests` trả `409 ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE` theo lý do | Luôn `202` cùng một kết quả | BR-03, AC-TK-04.1 |
| `web-account-deletion.md`: email không có tài khoản trả `404`; xác nhận bằng mã 6 số | Luôn `202`; xác nhận bằng liên kết dùng 24 giờ | BR-03, AC-TK-08.4 |
| `TravelProfile.preferredTransport` một giá trị | Hai danh sách: đi xa, đi gần | FR-TK-07, RD-73 |
| `emailVerification = not_required` cho Google | Google là `verified` | PRD Mục 5 vòng đời Tài khoản |

Các thay đổi trên là breaking với contract GĐ1. Backend nhận thì bump major cho `account-api.md` và `web-account-deletion.md`, kèm `CASC-E`.

## 4. Truy vết FR → endpoint

| FR | Endpoint | File |
|---|---|---|
| FR-TK-01 | `GET /account/legal` · `POST /account/registrations` · `POST /account/sessions` | account.md §2.1–2.3 |
| FR-TK-02 | `POST /account/google-sessions` · `POST /account/me` | account.md §2.4, 2.5 |
| FR-TK-03 | `GET /account/me` · `POST /account/me/email-verification` · trang WB-01 | account.md §2.6, 2.7 · web-account.md §2.1 |
| FR-TK-04 | `POST /account/password-reset-requests` · trang WB-02 | account.md §2.8 · web-account.md §2.2 |
| FR-TK-05 | `POST /account/sessions` · `POST /account/google-sessions` · `ACCOUNT_SUSPENDED` | account.md §2.3, 2.4 · README §1.3 |
| FR-TK-06 | Không cần API: cờ "đã xem" lưu trên máy (rule 02) | — |
| FR-TK-07 | `GET`, `PUT /account/me/travel-profile` | account.md §2.11, 2.12 |
| FR-TK-08 | `GET /account/me/deletion-preview` · `DELETE /account/me` · `POST /web/v1/account/deletion-requests` · `POST /web/v1/account/deletion-confirmations` | account.md §2.13, 2.14 · web-account.md §2.3, 2.4 |
| FR-TK-09 | `DELETE /account/me/devices/{deviceId}` · `POST /account/sign-out` | account.md §2.16, 2.9 |
| FR-TK-10 | `GET`, `PATCH /account/me/settings` · `GET /account/legal`. Ghi nhớ La Cà ở nhóm C, người đã chặn ở nhóm E | account.md §2.10, 2.1 |
| FR-TK-11 | `GET`, `PATCH /account/me/settings` · `GET /settings/exchange-rates` | account.md §2.10, 2.17 |
| FR-TK-12 | `GET`, `PATCH /account/me/settings` · `PUT /account/me/devices/{deviceId}` | account.md §2.10, 2.15 |
| FR-TK-13 | Không có endpoint riêng: hàng đợi trên máy gọi lại endpoint của nhóm C, D, giữ `Idempotency-Key` và `version` (NFR-13) | account.md §4 ghi chú |
| FR-TK-15 | `POST /feedback` | feedback.md §2.1 |

## 5. Câu hỏi của contract

| Mã | Câu hỏi | Chặn | Trạng thái |
|---|---|---|---|
| CQ-A01 | Đăng ký, đăng nhập email qua Backend | §1.2 | Sang chốt 15/12 (mục 47). Chờ sửa ADR-E06 |
| CQ-A02 | RD-72 "Tiếp tục" | account.md §2.2 | Sang chốt 15/12 (mục 48): tự đăng nhập |
| OQ-03 | Email Google trùng email đăng ký bằng mật khẩu | account.md §2.4 | Mở, ghi `[chờ xác nhận]` |
| OQ-04 | Thời hạn liên kết xác minh, đặt lại mật khẩu | web-account.md §2.1, 2.2 | Mở |
| OQ-05 | Đang khoá 15 phút, đăng nhập Google được không | account.md §2.4 | Mở |
| OQ-06 | Giới hạn trên của tuổi | account.md §3.2 | Mở, tạm 120 như prototype |
| OQ-09 | Nguồn tỷ giá, tần suất cập nhật | account.md §2.17 | Mở |
| OQ-12 | Giới hạn tần suất | README §1.4 | Mở |
| OQ-13 | Tài khoản bị khoá tự xoá được không | account.md §2.14, web-account.md §2.3 | Mở |
| OQ-14 | Dịch vụ gửi email | Mọi endpoint gửi email | Mở, không đổi hình dạng API |
| OQ-28 | Độ dài tối đa và ký tự cho phép của tên hiển thị | account.md §2.2, §3.1 | Mở, tạm 50 ký tự, mockup chưa giới hạn |
| OQ-29 | Tài khoản Google mà token không có tên thì `displayName` là gì | account.md §2.5, §3.1 | Mở, tạm `null` |
