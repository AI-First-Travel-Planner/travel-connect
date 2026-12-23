---
version: v0.5-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-TK-01..13
calls_ai: no
---
# account.md — Tài khoản, phiên, hồ sơ, cài đặt (nhóm A)

> Contract giữa app Android (bên gọi) và Backend (bên cung cấp) cho nhóm A của PRD: đăng ký, đăng nhập, xác minh email, quên mật khẩu, hồ sơ du lịch, cài đặt, đăng xuất, xoá tài khoản trong app. Trang web mở từ email nằm ở [web-account.md](web-account.md); góp ý và báo lỗi nằm ở [feedback.md](feedback.md).
> Quy ước gốc: [`_conventions.md`](../../../specs/afp-ecosystem/api-contracts/_conventions.md) v0.1. Quy ước chung của bộ nháp: [README.md](README.md) §1. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> Kế thừa contract GĐ1 đã ký `specs/afp-ecosystem/api-contracts/account-api.md` v0.2. Mỗi endpoint có dòng "Khác GĐ1" nói rõ chỗ đổi; tổng hợp ở README §3.
> Contract này **không gọi AI**.

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-TK-01 | Đăng ký và đăng nhập bằng email | Tạo tài khoản và lưu tên hiển thị, gửi email xác minh, kiểm mật khẩu, đếm số lần sai | Kiểm tên không trống, định dạng email, độ dài mật khẩu, ô xác nhận ngay tại ô trước khi gửi |
| FR-TK-02 | Đăng nhập bằng Google | Kiểm ID token Google, cấp phiên, tạo tài khoản sau khi khách đồng ý điều khoản | Bước chọn tài khoản Google; khách huỷ thì đóng, không báo lỗi (AC-TK-02.1) |
| FR-TK-03 | Xác minh email | Trả trạng thái xác minh, gửi lại email xác minh | Dòng nhắc trên danh sách chuyến và Cài đặt |
| FR-TK-04 | Quên mật khẩu | Nhận yêu cầu, gửi email đặt lại khi đủ điều kiện | Màn RD-72e, RD-72g |
| FR-TK-05 | Khoá đăng nhập, phiên hết hạn, tài khoản bị khoá | Khoá 15 phút sau 5 lần sai, từ chối tài khoản bị khoá | Giữ bản đang sửa khi phiên hết hạn, đưa người dùng về đúng màn cũ (AC-TK-05.3) |
| FR-TK-06 | Hướng dẫn lần đầu | Không có | Cờ "đã xem" lưu ở `shared_preferences` trên máy |
| FR-TK-07 | Hồ sơ du lịch | Đọc, lưu hồ sơ | Hỏi trước khi bỏ thay đổi chưa lưu (AC-TK-07.3) |
| FR-TK-08 | Xoá tài khoản | Đếm chuyến bị ảnh hưởng, chuyển chuyến, xoá dữ liệu | Hai bước xác nhận, hộp thoại khoá trong lúc xoá |
| FR-TK-09 | Đăng xuất | Thu hồi phiên, gỡ máy nhận thông báo | Báo khi còn thay đổi chưa gửi, xoá dữ liệu trên máy |
| FR-TK-10 | Quyền riêng tư | Lưu công tắc báo cáo lỗi và ghi nhớ của trợ lý | Tắt gửi báo cáo lỗi trên máy, ngừng dùng vị trí |
| FR-TK-11 | Tiền tệ hiển thị, giao diện tối | Lưu lựa chọn, trả tỷ giá | Quy đổi số tiền ở lớp hiển thị |
| FR-TK-12 | Chọn loại thông báo | Lưu công tắc, không đẩy loại đã tắt, biết máy nào nhận thông báo | Hỏi quyền thông báo của máy lúc bật công tắc đầu tiên |
| FR-TK-13 | Dùng khi mất mạng | Không có endpoint riêng; dùng endpoint của nhóm C, D | Tải trước, mã hoá trên máy, hàng đợi thao tác |

**AC chỉ ở app, không cần API:**
- AC-TK-06.1, 06.2, 06.3, 06.4: cờ hướng dẫn chỉ nằm trên máy.
- AC-TK-09.2: máy chủ không biết hàng đợi thay đổi trên máy.
- AC-TK-10.2, 10.3: quyền vị trí là của máy, máy chủ không lưu.
- AC-TK-12.2, 12.3: quyền thông báo là của máy.
- AC-TK-13.1, 13.2, 13.5: bản tải trước, màn RD-39k và việc mã hoá đều trên máy.

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** mọi endpoint thuộc surface `app`, domain `account` hoặc `settings`, tiền tố `/api/app/v1/` (`_conventions.md` §2).
- **Envelope:** thành công trả `{ "success": true, "data": … }`; danh sách thêm `pagination`; lỗi trả `{ "success": false, "error": { "code", "messageVi", "messageEn", "details": { "correlationId" } } }` (`_conventions.md` §3). App hiển thị `messageVi`; `messageEn` có thể `null`.
- **Header** (`_conventions.md` §5):

| Header | Khi nào gửi | Ghi chú |
|---|---|---|
| `Authorization: Bearer <ID token Firebase>` | Mọi endpoint ghi "Auth: Bearer" | ID token lấy từ SDK Firebase sau `signInWithCustomToken` |
| `X-Correlation-Id` | Mọi lời gọi | UUIDv7 do app sinh; thiếu thì máy chủ sinh. Máy chủ trả lại trong header và trong `error.details.correlationId` để tra lỗi |
| `Accept-Language` | Không bắt buộc | App chỉ có tiếng Việt, gửi `vi` |
| `Idempotency-Key` | Mọi POST tạo dữ liệu hoặc gửi email | UUIDv7 do app sinh cho mỗi lần người dùng bấm; thử lại giữ nguyên key |

- **Xác thực** (README §1.2, chờ sửa ADR-E06): đăng ký và đăng nhập bằng email đi qua Backend. Backend trả custom token Firebase; app đổi nó lấy ID token bằng `signInWithCustomToken` và gửi ID token ở `Authorization`. Backend lấy mã tài khoản từ token, **không bao giờ** lấy từ tham số app gửi.
- **Kiểm quyền theo đối tượng:** mọi endpoint `/me` chỉ đọc, ghi dữ liệu của tài khoản trong token, nên không có cách đọc tài khoản người khác.
- **Thử lại:** GET thử lại khi lỗi mạng hoặc 5xx. POST chỉ thử lại với cùng `Idempotency-Key`. Nhận `429` thì chờ theo header `Retry-After`.
- **Kiểu dữ liệu** (`_conventions.md` §4): ID là UUIDv7; thời điểm là ISO 8601 UTC; tiền là VND số nguyên, tên field có hậu tố `Vnd`; field camelCase, giá trị enum snake_case; dữ liệu thiếu là `null`, không dùng `0`.

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Tài khoản | Bản ghi `Account` của app, gắn một-một với một danh tính ở Firebase Authentication |
| Danh tính | Bản ghi đăng nhập ở Firebase Authentication (email và mật khẩu, hoặc tài khoản Google) |
| Custom token | Chuỗi Backend ký, app đưa cho SDK Firebase một lần để mở phiên. App không lưu |
| ID token | Chuỗi SDK Firebase cấp sau khi mở phiên, app gửi ở `Authorization` mỗi lần gọi. SDK tự làm mới |
| Bị khoá (tài khoản) | Quản trị viên khoá vì vi phạm quy tắc cộng đồng (FR-QT-81). Khác với khoá 15 phút do sai mật khẩu |
| Khoá 15 phút | Tạm từ chối đăng nhập bằng mật khẩu sau 5 lần sai liên tiếp (AC-TK-05.1) |
| Máy nhận thông báo | Một bản cài app trên một điện thoại, có mã `deviceId` và token FCM để nhận thông báo đẩy |

### 1.4 Luồng gọi theo chức năng

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Mở app | Màn chào hoặc Trang chủ | App có ID token thì gọi §2.6. Nhận `401` thì mở RD-71f. Nhận `403 ACCOUNT_NOT_REGISTERED` thì mở RD-71h |
| Đăng ký email (FR-TK-01) | RD-71b → RD-72 → RD-01 | Gọi §2.1 lấy điều khoản. Người dùng bấm "Tạo tài khoản" thì gọi §2.2, mở RD-72. Bấm "Tiếp tục" thì gọi §2.3 bằng email và mật khẩu vừa nhập, gọi `signInWithCustomToken`, gọi §2.15, mở RD-01 |
| Đăng nhập email (FR-TK-01) | RD-71d → RD-01 | Gọi §2.3, gọi `signInWithCustomToken`, gọi §2.15, mở RD-01 |
| Đăng nhập Google (FR-TK-02) | RD-71g → RD-71h → RD-01 | Gọi §2.4, gọi `signInWithCustomToken`. Nếu `registered = false`: gọi §2.1, mở RD-71h, người dùng tích ô rồi gọi §2.5. Cuối cùng gọi §2.15, mở RD-01 |
| Gửi lại email xác minh (FR-TK-03) | Dòng nhắc, RD-39l | Bấm "Gửi lại email" thì gọi §2.7. Khi app quay lại từ nền, gọi §2.6 để biết đã xác minh chưa |
| Quên mật khẩu (FR-TK-04) | RD-72e → RD-72g | Gọi §2.8. Đặt mật khẩu mới trên web: [web-account.md](web-account.md) §2.2 |
| Hồ sơ du lịch (FR-TK-07) | RD-73 | Mở màn thì gọi §2.11. Bấm "Lưu" thì gọi §2.12 |
| Xoá tài khoản (FR-TK-08) | RD-74 → 74b → 74c → 74d | Mở RD-74 thì gọi §2.13. Sau xác nhận lần hai thì gọi §2.14, giữ hộp thoại tới khi có kết quả, xoá token trên máy, về màn chào |
| Đăng xuất (FR-TK-09) | RD-39o → RD-39p | Gọi §2.16, rồi §2.9, rồi xoá token và chuyến đã tải trước khỏi máy |
| Cài đặt (FR-TK-10, 11, 12) | RD-39, RD-47, RD-39b → 39e | Mở màn thì gọi `GET` §2.10. Mỗi lần bật tắt thì gọi `PATCH` §2.10. Mở danh sách tiền tệ RD-39c thì gọi §2.17 |

## 2. Endpoint

### 2.0 Đối chiếu backend staging (22/12/2026)

| § | Staging | Ghi chú |
|---|---|---|
| 2.1 | Có | `{termsVersion, termsUrl, privacyPolicyUrl}` |
| 2.2 | Không có | Email: app gọi thẳng Firebase (tạo tài khoản, gửi thư xác minh), rồi §2.5. Lý do: `account-api.md` v1.2 §1.1 (xác thực không phụ thuộc nhà cung cấp) |
| 2.3 | `POST /account/sessions` | Chỉ `{phoneNumber, password}` → `{customToken, account}` (`account-api.md` §2.12). Email: Firebase. Khoá sau nhiều lần sai: Firebase `auth/too-many-requests` (lệch AC-TK-05.1) |
| 2.4 | Không có | Google: app gọi thẳng Firebase, rồi §2.5 |
| 2.5 | `POST /account/me` | `{consent{accepted, termsVersion}, displayName}`; `displayName` bắt buộc với tài khoản email (`account-api.md` v1.2 §2.2). Đã chạy thử: trả `201`. Gọi API khi chưa tạo ⇒ `403 ACCOUNT_NOT_REGISTERED` |
| 2.6 | `GET /account/me` | `Account` của staging: `id, displayName, email, phoneNumber, signInMethods, emailVerification, consent, …` (§3.1). Không có `username`, `avatar` (ở [profile.md](profile.md)) |
| Đổi tên | `PATCH /account/me` `{displayName}` | `account-api.md` §2.16; cùng tên với hồ sơ cộng đồng |
| 2.7, 2.8, 2.9 | Có | |
| 2.10 | — | Cài đặt chung (tiền tệ, giao diện, tự dịch): chưa có. Công tắc thông báo ở [notification.md](notification.md) |
| 2.11, 2.12 | Có | `TravelProfile {age, interests, travelStyle, usualBudgetVnd, preferredTransport}` |
| 2.13 | — | Xem trước khi xoá: chưa có |
| 2.14 | `DELETE /account/me` | Trả `{deletedAt}` |
| 2.15, 2.16 | `PUT` · `DELETE /notification/devices/{deviceId}` | Chuyển sang [notification.md](notification.md) §2.5 |
| 2.17 | — | Tỷ giá: chưa có |
| Số điện thoại | `POST /account/phone-registrations`, `/account/phone-password-resets` | `account-api.md` §2.11, §2.13; chưa có mục ở file này |
| Email liên hệ | `PUT` · `DELETE /account/me/contact-email`, `POST …/contact-email/verification` | `account-api.md` §2.14, §2.15; chưa có mục ở file này |

Shape: `account-api.md` v1.2 (đã ký). Khi vênh, theo contract đã ký. Đề xuất xác thực qua Backend (journal mục 47, 48) bỏ để khớp staging.


### 2.1 `GET /api/app/v1/account/legal` — lấy điều khoản hiện hành

- **Mục đích:** app lấy phiên bản điều khoản đang hiệu lực và đường dẫn tới trang điều khoản, trang chính sách quyền riêng tư. App cần phiên bản để gửi kèm khi người dùng đồng ý (§2.2, §2.5), và cần đường dẫn để mở hai trang này ngay trong app.
- **Phủ:** AC-TK-01.1 (ô đồng ý) · AC-TK-02.2 · AC-TK-10.4.
- **Màn gọi và luồng:** RD-71b và RD-71h gọi trước khi hiện ô đồng ý. Màn đăng ký và RD-47 gọi khi người dùng bấm "Chính sách quyền riêng tư" hoặc "Điều khoản". Khách chưa đăng nhập vẫn gọi được (AC-TK-10.4).
- **Auth:** không. Khách chưa có tài khoản cũng cần đọc điều khoản trước khi đăng ký.
- **Header:** không có header bắt buộc riêng.
- **Request:** không có tham số.
- **Response `200`:** trả điều khoản hiện hành.

| Field | Kiểu | Null | Nghĩa của null | Nguồn | Mô tả |
|---|---|---|---|---|---|
| `termsVersion` | string | — | | máy chủ | Mã phiên bản điều khoản đang hiệu lực, ≤ 32 ký tự |
| `termsUrl` | string (URL HTTPS) | — | | máy chủ | Trang điều khoản sử dụng công khai |
| `privacyPolicyUrl` | string (URL HTTPS) | — | | máy chủ | Trang chính sách quyền riêng tư công khai, trùng đường dẫn khai trên Google Play |

```json
{ "success": true, "data": {
  "termsVersion": "2026-12-15",
  "termsUrl": "https://travel.example.vn/terms",
  "privacyPolicyUrl": "https://travel.example.vn/privacy"
} }
```

- **Quy tắc nghiệp vụ:**
  1. Backend luôn trả đúng một phiên bản: phiên bản đang hiệu lực.
  2. App được giữ kết quả trong bộ nhớ tới khi nhận `409 ACCOUNT_TERMS_VERSION_OUTDATED` ở §2.2 hoặc §2.5; lúc đó app gọi lại endpoint này để lấy bản mới.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `COMMON_INTERNAL_ERROR` | 500 | Máy chủ lỗi | Hiện trạng thái lỗi có nút Thử lại; chưa cho bấm "Tạo tài khoản" |

- **Gọi lại và đồng thời:** GET, gọi lại bao nhiêu lần cũng cho cùng kết quả.
- **Dữ liệu và quyền riêng tư:** không nhận, không trả dữ liệu cá nhân.
- **Khác GĐ1:** không. Chỉ thêm AC-TK-10.4 vào phần Phủ.

### 2.2 `POST /api/app/v1/account/registrations` — đăng ký bằng email `[không qua Backend trên staging]`: app gọi thẳng Firebase rồi §2.5

- **Mục đích:** khách tạo tài khoản bằng email và mật khẩu, kèm xác nhận đủ 18 tuổi và đồng ý điều khoản. Endpoint luôn trả cùng một kết quả cho mọi email đúng định dạng, kể cả email đã có tài khoản, để không ai dùng màn đăng ký dò được email nào đã đăng ký.
- **Phủ:** AC-TK-01.1, 01.2, 01.3, 01.6, 01.7 · BR-03 · R-01.2. AC-TK-01.6, 01.7 mới ở PRD v0.8 (chờ duyệt), theo phiếu `docs/progress/cr-drafts/CR-NHAP-ten-hien-thi-dang-ky.md`.
- **Màn gọi và luồng:** RD-71b, người dùng bấm "Tạo tài khoản" khi các ô đã hợp lệ tại chỗ. Trước đó app đã gọi §2.1 để có `termsVersion`. Nhận `202` thì app mở RD-72 "Kiểm tra hộp thư". Người dùng bấm "Tiếp tục" thì app gọi §2.3 bằng chính email và mật khẩu vừa nhập (journal mục 48).
- **Auth:** không. Người gọi chưa có tài khoản.
- **Header:** `Idempotency-Key` bắt buộc, vì endpoint tạo dữ liệu và gửi email.
- **HTTP:** trả `202 Accepted`, không phải `201 Created`. Nếu trả `201` cho email mới và mã khác cho email đã có, người ngoài sẽ biết email nào đã đăng ký (BR-03). Response gắn `Cache-Control: no-store`.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `displayName` | string | ✔ | Sau khi bỏ khoảng trắng hai đầu: 1–50 ký tự `[chờ xác nhận — OQ-28]` | PII | Tên người dùng nhập ở ô "Tên của bạn". Backend chuẩn hoá: bỏ khoảng trắng hai đầu |
| body | `email` | string | ✔ | Định dạng email, ≤ 254 ký tự | PII | Backend chuẩn hoá: chữ thường, bỏ khoảng trắng hai đầu |
| body | `password` | string | ✔ | 8–128 ký tự | nhạy cảm | Backend chuyển cho Firebase một lần, không lưu |
| body | `consent.accepted` | boolean | ✔ | Phải là `true` | thường | Một ô: xác nhận đủ 18 tuổi và đồng ý điều khoản |
| body | `consent.termsVersion` | string | ✔ | Bằng `termsVersion` của §2.1 | thường | Phiên bản điều khoản người dùng đã thấy |

```json
{ "displayName": "Nguyễn An",
  "email": "an.nguyen@example.com",
  "password": "MatKhau#2026",
  "consent": { "accepted": true, "termsVersion": "2026-12-15" } }
```

- **Response `202`:** trả cho mọi email đúng định dạng, dù email đó mới hay đã có tài khoản.

| Field | Kiểu | Null | Nghĩa của null | Nguồn | Mô tả |
|---|---|---|---|---|---|
| `accepted` | boolean | — | | máy chủ | Luôn `true` |

```json
{ "success": true, "data": { "accepted": true } }
```

- **Quy tắc nghiệp vụ:**
  1. Backend kiểm định dạng. Tên hiển thị trống sau khi bỏ khoảng trắng hoặc quá dài, email sai, mật khẩu dưới 8 ký tự, hoặc `consent.accepted` khác `true` thì trả `422` kèm lỗi theo từng ô, không tạo gì (AC-TK-01.1). Bước này chạy trước khi tra email đã có tài khoản chưa, nên mọi lỗi ô chỉ phụ thuộc dữ liệu gửi lên, không lộ email nào đã đăng ký (BR-03).
  2. Backend so `consent.termsVersion` với bản hiện hành. Khác nhau thì trả `409`, vì người dùng chưa thấy điều khoản mới.
  3. Email chưa có tài khoản: Backend tạo danh tính ở Firebase, tạo tài khoản ở trạng thái `unverified`, lưu `displayName`, phiên bản và thời điểm đồng ý, rồi xếp email xác minh vào hàng gửi (AC-TK-01.2).
  4. Email đã có tài khoản, bằng mật khẩu hay Google: Backend không tạo tài khoản mới, không đổi mật khẩu cũ, không đổi tên hiển thị cũ, mà xếp vào hàng gửi một email báo "đã có tài khoản" kèm lối đăng nhập và đặt lại mật khẩu (AC-TK-01.3).
  5. Bước 3 và bước 4 trả cùng `202`, với thời gian trả lời gần như nhau. Vì vậy email được xếp hàng gửi sau, không gửi trong lúc trả lời.
  - Trạng thái thay đổi: `Account` từ chưa có sang `unverified` (§3.5).
  - Tác dụng phụ: email gửi qua hàng đợi. Gửi lỗi không huỷ tài khoản; người dùng gửi lại được ở §2.7.
  - Nguyên tử: tạo danh tính Firebase và tạo bản ghi tài khoản phải cùng thành công. Nếu danh tính đã tạo mà bản ghi lỗi, Backend xoá danh tính vừa tạo và trả `503`; app gọi lại với cùng key `[derived]`.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `ACCOUNT_REGISTRATION_INVALID` | 422 | Có ô sai; chi tiết trong `fieldErrors` gồm `ACCOUNT_DISPLAY_NAME_REQUIRED`, `ACCOUNT_DISPLAY_NAME_TOO_LONG`, `ACCOUNT_EMAIL_INVALID`, `ACCOUNT_PASSWORD_TOO_SHORT`, `ACCOUNT_CONSENT_REQUIRED` | Báo lỗi tại đúng ô (AC-TK-01.1) |
| `ACCOUNT_TERMS_VERSION_OUTDATED` | 409 | Điều khoản vừa đổi sau lúc app gọi §2.1 | Gọi lại §2.1, hiện điều khoản mới, bỏ tích ô đồng ý để người dùng tích lại `[derived]` |
| `COMMON_RATE_LIMITED` | 429 | Gửi quá nhiều lần trong thời gian ngắn | Báo thử lại sau; chờ theo `Retry-After` |
| `COMMON_IDEMPOTENCY_KEY_REQUIRED` | 400 | Thiếu `Idempotency-Key` | Lỗi của app; không xảy ra nếu app làm đúng |
| `COMMON_SERVICE_UNAVAILABLE` | 503 | Tạo tài khoản hỏng giữa chừng | Gọi lại với cùng key |

```json
{ "success": false, "error": {
  "code": "ACCOUNT_REGISTRATION_INVALID",
  "messageVi": "Thông tin đăng ký chưa hợp lệ.",
  "messageEn": "Some registration fields are invalid.",
  "details": {
    "correlationId": "c-01940000-0000-7000-8000-000000000001",
    "fieldErrors": [
      { "field": "password", "code": "ACCOUNT_PASSWORD_TOO_SHORT", "messageVi": "Mật khẩu cần tối thiểu 8 ký tự." }
    ]
  }
} }
```

- **Gọi lại và đồng thời:**
  - Idempotency: gọi lại cùng key thì nhận lại đúng `202` lần trước, không tạo thêm, không gửi email lần hai.
  - Đồng thời: hai request cùng email nhưng khác key chỉ tạo một tài khoản, vì email là duy nhất; request sau đi theo bước 4.
  - Giới hạn tần suất: `[chờ xác nhận — OQ-12]`.
- **Dữ liệu và quyền riêng tư:** không ghi log `password`, `email` và `displayName`. `displayName` là dữ liệu cá nhân, lưu ở `Account` (§3.7). `email` và `password` được gửi cho Firebase Authentication đúng một lần qua HTTPS. `email` được gửi cho dịch vụ gửi email (`[chờ xác nhận — OQ-14]`).
- **Khác GĐ1:** endpoint mới. Ở GĐ1, app tự tạo danh tính ở nhà cung cấp danh tính rồi gọi `POST /account/me`. Nay đăng ký đi qua Backend để giữ BR-03 và đếm lần sai mật khẩu (journal mục 47, chờ sửa ADR-E06). Đây là thay đổi breaking với GĐ1 (README §3).

### 2.3 `POST /api/app/v1/account/sessions` — đăng nhập (staging: chỉ số điện thoại; email gọi thẳng Firebase)

- **Mục đích:** người đã có tài khoản đăng nhập bằng email và mật khẩu. Backend kiểm mật khẩu, đếm số lần sai, từ chối tài khoản bị khoá, và trả custom token để app mở phiên Firebase. Đếm và khoá phải làm ở Backend để chỉ báo "tài khoản bị khoá" sau khi mật khẩu đã đúng (AC-TK-05.4, 05.5).
- **Phủ:** AC-TK-01.4, 01.5 · AC-TK-05.1, 05.4, 05.5 · R-01.4, R-01.5.
- **Màn gọi và luồng:** RD-71d, người dùng bấm "Đăng nhập". RD-72, người dùng bấm "Tiếp tục" sau đăng ký. RD-71f, người dùng đăng nhập lại khi phiên hết hạn. Nhận `200` thì app gọi `signInWithCustomToken`, gọi §2.15, rồi mở RD-01; nếu đến từ RD-71f thì về đúng màn đang dùng (AC-TK-05.3).
- **Auth:** không. Đây là bước lấy phiên.
- **Header:** không cần `Idempotency-Key`, vì endpoint không tạo dữ liệu.
- **HTTP:** response chứa token nên gắn `Cache-Control: no-store`.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `email` | string | ✔ | Định dạng email, ≤ 254 ký tự | PII | Backend chuẩn hoá như §2.2 |
| body | `password` | string | ✔ | 1–128 ký tự | nhạy cảm | Không kiểm độ dài tối thiểu ở đây, để không lộ quy tắc mật khẩu cho người dò |

```json
{ "email": "an.nguyen@example.com", "password": "MatKhau#2026" }
```

- **Response `200`:** đăng nhập đúng và tài khoản không bị khoá.

| Field | Kiểu | Null | Nghĩa của null | Nguồn | Mô tả |
|---|---|---|---|---|---|
| `customToken` | string | — | | máy chủ tính | Dùng một lần cho `signInWithCustomToken`. App không lưu |
| `account` | `Account` (§3.1) | — | | máy chủ | Để app mở Trang chủ ngay, không phải gọi thêm §2.6 (AC-TK-01.5) |

```json
{ "success": true, "data": {
  "customToken": "eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1aWQiOiIwMTk0In0.sig",
  "account": {
    "id": "01940000-0000-7000-8000-0000000a0001",
    "email": "an.nguyen@example.com",
    "displayName": "Nguyễn An",
    "signInMethods": ["email_password"],
    "emailVerification": "unverified",
    "consent": { "termsVersion": "2026-12-15", "acceptedAt": "2026-12-15T02:10:00Z" },
    "createdAt": "2026-12-15T02:10:00Z"
  }
} }
```

- **Quy tắc nghiệp vụ** (thứ tự bắt buộc, để không lộ thông tin):
  1. Email đang trong 15 phút khoá thì Backend trả `429` ngay, không kiểm mật khẩu. Bộ đếm tính theo email đã chuẩn hoá, kể cả email chưa có tài khoản, để việc khoá cũng không lộ email nào tồn tại.
  2. Email không có tài khoản, hoặc mật khẩu sai, thì Backend trả `401` với đúng một câu chung và tăng bộ đếm (AC-TK-01.4). Lần sai thứ 5 liên tiếp thì Backend trả `429` và bắt đầu khoá 15 phút (AC-TK-05.1). Bộ đếm tự hết sau 15 phút kể từ lần sai cuối (journal mục 47) `[derived]`.
  3. Mật khẩu đúng nhưng tài khoản bị quản trị viên khoá thì Backend trả `403 ACCOUNT_SUSPENDED` và không cấp token (AC-TK-05.5). Tài khoản bị khoá mà nhập sai mật khẩu thì đi theo bước 2, nên người dò không biết tài khoản bị khoá (AC-TK-05.4).
  4. Mật khẩu đúng và tài khoản bình thường thì Backend đặt lại bộ đếm về 0 và trả `200`.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `AUTH_INVALID_CREDENTIALS` | 401 | Email không có tài khoản, hoặc mật khẩu sai | Hiện câu chung ở RD-71d, không đánh dấu ô nào là sai (AC-TK-01.4) |
| `AUTH_PASSWORD_SIGN_IN_LOCKED` | 429 | Lần sai thứ 5, hoặc đang trong 15 phút khoá. Có header `Retry-After` và `details.retryAfterSeconds` | Mở RD-71e, khoá nút đăng nhập bằng mật khẩu tới hết thời gian; nút Google vẫn bấm được (OQ-05) |
| `ACCOUNT_SUSPENDED` | 403 | Mật khẩu đúng, tài khoản bị khoá | Mở RD-71i, không mở phiên |
| `ACCOUNT_EMAIL_INVALID` | 422 | Email sai định dạng | Báo tại ô email |

- **Gọi lại và đồng thời:**
  - Idempotency: không tạo dữ liệu, không cần `Idempotency-Key`. Gọi lại là một lần đăng nhập mới.
  - Đồng thời: nhiều lần sai gửi cùng lúc đều được đếm, vì bộ đếm tăng nguyên tử.
- **Dữ liệu và quyền riêng tư:** không ghi log `password`, `email`, `customToken`. `email` và `password` được gửi cho Firebase Authentication để kiểm. Bộ đếm sai mật khẩu lưu theo dấu băm của email, không lưu email thô (§3.7).
- **Khác GĐ1:** endpoint mới. Ở GĐ1 app đăng nhập thẳng ở nhà cung cấp danh tính. Breaking với GĐ1 (README §3).

### 2.4 `POST /api/app/v1/account/google-sessions` — đăng nhập bằng Google `[không qua Backend trên staging]`: app gọi thẳng Firebase rồi §2.5

- **Mục đích:** khách đăng nhập bằng tài khoản Google đã chọn trên máy. Backend kiểm ID token Google, cấp custom token, và cho app biết tài khoản này đã đồng ý điều khoản chưa. Lần đầu dùng Google thì khách phải tích ô xác nhận rồi mới có tài khoản.
- **Phủ:** AC-TK-02.2, 02.3, 02.4 · AC-TK-05.2, 05.5 · R-01.6.
- **Màn gọi và luồng:** RD-71g, sau khi khách chọn xong tài khoản Google. Khách huỷ ở bước chọn thì app không gọi (AC-TK-02.1). Nhận `200` thì app gọi `signInWithCustomToken`. Nếu `registered = false`, app gọi §2.1, mở RD-71h, khách tích ô rồi app gọi §2.5. Nếu `registered = true`, app gọi §2.15 rồi mở RD-01 (AC-TK-02.3).
- **Auth:** không. Đây là bước lấy phiên.
- **Header:** không cần `Idempotency-Key`; endpoint không tạo tài khoản (tài khoản tạo ở §2.5).
- **HTTP:** response chứa token nên gắn `Cache-Control: no-store`.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `googleIdToken` | string | ✔ | ID token Google còn hạn | nhạy cảm | Lấy từ bước chọn tài khoản Google trên máy |

```json
{ "googleIdToken": "eyJhbGciOiJSUzI1NiIsImtpZCI6Imc0In0.eyJlbWFpbCI6ImJpbmgifQ.sig" }
```

- **Response `200`:** token Google hợp lệ và tài khoản không bị khoá.

| Field | Kiểu | Null | Nghĩa của null | Nguồn | Mô tả |
|---|---|---|---|---|---|
| `customToken` | string | — | | máy chủ tính | Như §2.3 |
| `registered` | boolean | — | | máy chủ | `false` khi tài khoản Google này chưa đồng ý điều khoản |
| `account` | `Account` (§3.1) | ✔ | Chưa có tài khoản, tức `registered = false` | máy chủ | Có khi `registered = true` |

```json
{ "success": true, "data": {
  "customToken": "eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1aWQiOiIwMTk1In0.sig",
  "registered": false,
  "account": null
} }
```

- **Quy tắc nghiệp vụ:**
  1. Backend kiểm ID token Google: chữ ký, `aud` phải là client ID của app, `exp` còn hạn, `email_verified` là `true`. Không đạt thì trả `401 AUTH_GOOGLE_TOKEN_INVALID`.
  2. Email Google trùng với tài khoản đã đăng ký bằng mật khẩu: `[chờ xác nhận — OQ-03]`. Hai đường để Backend báo giá: gộp vào tài khoản cũ, `signInMethods` thêm `google`; hoặc trả `409 AUTH_USE_ORIGINAL_SIGN_IN_METHOD`.
  3. Email đang trong 15 phút khoá vì sai mật khẩu: `[chờ xác nhận — OQ-05]`. Bản nháp đề xuất vẫn cho đăng nhập Google, vì câu trên RD-71e chỉ khoá "đăng nhập bằng mật khẩu".
  4. Tài khoản bị quản trị viên khoá thì trả `403 ACCOUNT_SUSPENDED` (AC-TK-05.5).
  - Trạng thái thay đổi: không. Lần đầu dùng Google, tài khoản chỉ được tạo ở §2.5.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `AUTH_GOOGLE_TOKEN_INVALID` | 401 | Token Google sai, hết hạn hoặc không dành cho app này | Báo trên màn chào, cho chọn lại tài khoản Google |
| `ACCOUNT_SUSPENDED` | 403 | Tài khoản bị quản trị viên khoá | Mở RD-71i |
| `AUTH_USE_ORIGINAL_SIGN_IN_METHOD` | 409 | Chỉ có nếu OQ-03 chọn đường 2 | `[chờ xác nhận — OQ-03]` |

- **Gọi lại và đồng thời:** không tạo dữ liệu, gọi lại là một lần đăng nhập mới.
- **Dữ liệu và quyền riêng tư:** không ghi log `googleIdToken`, `customToken`, và email trong token.
- **Khác GĐ1:** endpoint mới; ở GĐ1 app đăng nhập Google thẳng với nhà cung cấp danh tính. Breaking với GĐ1 (README §3).

### 2.5 `POST /api/app/v1/account/me` — tạo tài khoản kèm đồng ý (mọi cách đăng nhập Firebase)

- **Mục đích:** sau khi khách đăng nhập Google lần đầu và tích ô xác nhận đủ 18 tuổi, đồng ý điều khoản ở RD-71h, app gửi bản đồng ý để Backend tạo tài khoản. Chưa đồng ý thì chưa có tài khoản.
- **Phủ:** AC-TK-02.2, 02.5.
- **Màn gọi và luồng:** RD-71h, khách bấm "Tiếp tục" sau khi tích ô. Thành công thì app gọi §2.15 rồi mở RD-01.
- **Auth:** Bearer ID token Firebase. Người gọi đã có danh tính Google nhưng chưa có tài khoản.
- **Header:** `Idempotency-Key` bắt buộc, vì endpoint tạo tài khoản.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `consent.accepted` | boolean | ✔ | Phải là `true` | thường | Một ô: đủ 18 tuổi và đồng ý điều khoản |
| body | `consent.termsVersion` | string | ✔ | Bằng `termsVersion` của §2.1 | thường | Phiên bản khách đã thấy |

```json
{ "consent": { "accepted": true, "termsVersion": "2026-12-15" } }
```

- **Response `201`:** tạo tài khoản mới. **Response `200`:** danh tính này đã có tài khoản, gửi lại không tạo bản thứ hai. Cả hai trả `Account` (§3.1).

```json
{ "success": true, "data": {
  "id": "01940000-0000-7000-8000-0000000a0002",
  "email": "binh.tran@gmail.com",
  "displayName": "Trần Bình",
  "signInMethods": ["google"],
  "emailVerification": "verified",
  "consent": { "termsVersion": "2026-12-15", "acceptedAt": "2026-12-15T03:00:00Z" },
  "createdAt": "2026-12-15T03:00:00Z"
} }
```

- **Quy tắc nghiệp vụ:**
  1. Backend chỉ nhận endpoint này cho danh tính Google chưa có tài khoản. Tài khoản email đã đồng ý ngay lúc đăng ký ở §2.2.
  2. Backend lưu phiên bản và thời điểm đồng ý.
  3. Tài khoản Google được tạo với `emailVerification = verified`, vì Google đã xác minh email; Backend không gửi email xác minh.
  4. RD-71h không hỏi tên, nên Backend lấy `displayName` từ claim `name` trong ID token. Token không có `name` thì `displayName = null` `[chờ xác nhận — OQ-29]`.
  - Trạng thái thay đổi: `Account` từ chưa có sang `verified` (§3.5).
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `ACCOUNT_CONSENT_REQUIRED` | 422 | `consent.accepted` khác `true` | Báo tại ô xác nhận |
| `ACCOUNT_TERMS_VERSION_OUTDATED` | 409 | Điều khoản vừa đổi | Gọi lại §2.1, hiện điều khoản mới, bắt tích lại `[derived]` |
| `AUTH_TOKEN_EXPIRED`, `AUTH_TOKEN_INVALID` | 401 | ID token hết hạn hoặc sai | Làm mới token một lần; vẫn lỗi thì về màn chào |
| `COMMON_IDEMPOTENCY_KEY_REQUIRED` | 400 | Thiếu key | Lỗi của app |
| `COMMON_IDEMPOTENCY_IN_PROGRESS` | 409 | Lần gửi trước cùng key đang xử lý | Chờ 1 giây rồi gọi lại cùng key |

- **Gọi lại và đồng thời:** idempotent theo `Idempotency-Key` và theo danh tính: một danh tính chỉ có một tài khoản.
- **Dữ liệu và quyền riêng tư:** không nhận dữ liệu cá nhân mới từ app; email và tên hiển thị lấy từ token Google.
- **Khác GĐ1:** thu hẹp. GĐ1 dùng endpoint này cho cả tài khoản email và Google; nay chỉ cho Google. Tài khoản Google là `verified`, GĐ1 là `not_required`. Breaking với GĐ1 (README §3).

### 2.6 `GET /api/app/v1/account/me` — lấy tài khoản hiện tại

- **Mục đích:** app biết người đang đăng nhập là ai, đã đồng ý điều khoản chưa, đã xác minh email chưa, và tài khoản có bị khoá không. Kết quả quyết định app mở màn nào khi khởi động và có hiện dòng nhắc xác minh hay không.
- **Phủ:** AC-TK-03.1, 03.3 · AC-TK-05.3, 05.5.
- **Màn gọi và luồng:** khi mở app, khi app quay lại từ nền, và sau đăng nhập nếu app chưa có `Account`. `emailVerification` chuyển sang `verified` thì app bỏ dòng nhắc (AC-TK-03.3).
- **Auth:** Bearer ID token Firebase.
- **Header:** không có header bắt buộc riêng.
- **Request:** không có tham số.
- **Response `200`:** tài khoản tồn tại và không bị khoá. Trả `Account` (§3.1).

```json
{ "success": true, "data": {
  "id": "01940000-0000-7000-8000-0000000a0001",
  "email": "an.nguyen@example.com",
  "displayName": "Nguyễn An",
  "signInMethods": ["email_password"],
  "emailVerification": "verified",
  "consent": { "termsVersion": "2026-12-15", "acceptedAt": "2026-12-15T02:10:00Z" },
  "createdAt": "2026-12-15T02:10:00Z"
} }
```

- **Quy tắc nghiệp vụ:**
  1. Backend đọc tài khoản theo mã trong ID token.
  2. Danh tính có mà chưa có tài khoản (Google chưa đồng ý) thì trả `403 ACCOUNT_NOT_REGISTERED`.
  3. Tài khoản bị khoá thì trả `403 ACCOUNT_SUSPENDED`.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `ACCOUNT_NOT_REGISTERED` | 403 | Chưa đồng ý điều khoản | Mở RD-71h, rồi gọi §2.5 |
| `ACCOUNT_SUSPENDED` | 403 | Tài khoản bị khoá | Mở RD-71i, xoá token trên máy |
| `AUTH_TOKEN_EXPIRED` | 401 | ID token hết hạn | Làm mới token một lần rồi gọi lại; vẫn lỗi thì mở RD-71f, giữ bản đang sửa (AC-TK-05.3) |
| `AUTH_SESSION_REVOKED` | 401 | Đã đăng xuất, hoặc mật khẩu vừa đặt lại (AC-TK-04.5) | Mở RD-71f |

- **Gọi lại và đồng thời:** GET.
- **Dữ liệu và quyền riêng tư:** trả `email` của chính người gọi; không ghi log `email`.
- **Khác GĐ1:** thêm lỗi `403 ACCOUNT_SUSPENDED` (additive). `emailVerification` không còn giá trị `not_required` (breaking, README §3).

### 2.7 `POST /api/app/v1/account/me/email-verification` — gửi lại email xác minh

- **Mục đích:** người dùng chưa xác minh email xin một email xác minh mới, ví dụ vì email cũ bị lạc hoặc liên kết đã hết hạn. Liên kết mới làm liên kết cũ hết hiệu lực.
- **Phủ:** AC-TK-03.2 · R-02.1.
- **Màn gọi và luồng:** dòng nhắc trên danh sách chuyến và trong Cài đặt (RD-39l), người dùng bấm "Gửi lại email". Thành công thì app báo đã gửi tới địa chỉ lấy từ `Account.email` (AC-TK-03.2).
- **Auth:** Bearer ID token Firebase.
- **Header:** `Idempotency-Key` bắt buộc, vì endpoint gửi email.
- **Request:** body rỗng.

```json
{}
```

- **Response `202`:** email đã được xếp vào hàng gửi.

| Field | Kiểu | Null | Nghĩa của null | Nguồn | Mô tả |
|---|---|---|---|---|---|
| `sentAt` | ISO UTC | — | | máy chủ | Lúc xếp email vào hàng gửi |

```json
{ "success": true, "data": { "sentAt": "2026-12-15T04:20:00Z" } }
```

- **Quy tắc nghiệp vụ:**
  1. Tài khoản đã `verified` thì trả `409`, không gửi gì.
  2. Tài khoản `unverified` thì Backend tạo liên kết mới, huỷ liên kết cũ, xếp email vào hàng gửi.
  3. Backend không đưa được email vào hàng gửi thì trả `503`, để người dùng biết và bấm gửi lại.
  - Thời hạn liên kết: `[chờ xác nhận — OQ-04]`.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `ACCOUNT_EMAIL_ALREADY_VERIFIED` | 409 | Đã xác minh rồi (ví dụ vừa xác minh trên máy khác) | Gọi §2.6 rồi bỏ dòng nhắc |
| `ACCOUNT_EMAIL_SEND_FAILED` | 503 | Không xếp được email vào hàng gửi | Báo chưa gửi được, giữ nút "Gửi lại email" |
| `COMMON_RATE_LIMITED` | 429 | Bấm gửi lại quá nhiều lần (`[chờ xác nhận — OQ-12]`) | Báo thử lại sau, chờ theo `Retry-After` |

- **Gọi lại và đồng thời:** gọi lại cùng key thì nhận lại `202` cũ, không gửi email lần hai.
- **Dữ liệu và quyền riêng tư:** `email` của người dùng được gửi cho dịch vụ gửi email (`[chờ xác nhận — OQ-14]`).
- **Khác GĐ1:** bỏ mã `ACCOUNT_EMAIL_VERIFICATION_NOT_REQUIRED`, vì tài khoản Google nay là `verified` và sẽ nhận `409 ACCOUNT_EMAIL_ALREADY_VERIFIED`. Breaking nhẹ (README §3).

### 2.8 `POST /api/app/v1/account/password-reset-requests` — xin liên kết đặt lại mật khẩu

- **Mục đích:** người quên mật khẩu nhập email để nhận liên kết đặt mật khẩu mới trên web. Mọi email đúng định dạng nhận cùng một câu trả lời, để không ai dò được email nào có tài khoản.
- **Phủ:** AC-TK-04.1, 04.2 · R-02.2 · BR-03.
- **Màn gọi và luồng:** RD-72e, người dùng bấm "Gửi liên kết". Nhận `202` thì app mở RD-72g với câu chung. Liên kết trong email mở trang WB-02 ([web-account.md](web-account.md) §2.2).
- **Auth:** không. Người quên mật khẩu không đăng nhập được.
- **Header:** `Idempotency-Key` bắt buộc, vì endpoint có thể gửi email.
- **HTTP:** luôn `202` cho mọi email đúng định dạng (BR-03).
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `email` | string | ✔ | Định dạng email, ≤ 254 ký tự | PII | Backend chuẩn hoá như §2.2 |

```json
{ "email": "an.nguyen@example.com" }
```

- **Response `202`:** trả cho mọi email đúng định dạng.

| Field | Kiểu | Null | Nghĩa của null | Nguồn | Mô tả |
|---|---|---|---|---|---|
| `accepted` | boolean | — | | máy chủ | Luôn `true` |

```json
{ "success": true, "data": { "accepted": true } }
```

- **Quy tắc nghiệp vụ:**
  1. Email sai định dạng thì trả `422`.
  2. Email có tài khoản, có cách đăng nhập bằng mật khẩu và đã xác minh thì Backend xếp email đặt lại vào hàng gửi (AC-TK-04.2).
  3. Mọi trường hợp khác (email chưa đăng ký, tài khoản chỉ có Google, email chưa xác minh) thì Backend không gửi gì, vẫn trả `202` (AC-TK-04.1).
  - Tác dụng phụ: gửi email lỗi thì Backend tự thử lại, không báo ra ngoài, vì báo ra sẽ lộ email nào có tài khoản.
  - Thời hạn liên kết: `[chờ xác nhận — OQ-04]`.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `ACCOUNT_EMAIL_INVALID` | 422 | Email sai định dạng | Báo tại ô email |
| `COMMON_RATE_LIMITED` | 429 | Gửi quá nhiều lần (`[chờ xác nhận — OQ-12]`) | Báo thử lại sau, chờ theo `Retry-After` |
| `COMMON_IDEMPOTENCY_KEY_REQUIRED` | 400 | Thiếu key | Lỗi của app |

  Endpoint này không có `409` và không có `503`.

- **Gọi lại và đồng thời:** gọi lại cùng key thì nhận lại `202` cũ, không gửi email lần hai.
- **Dữ liệu và quyền riêng tư:** không ghi log `email`. `email` được gửi cho dịch vụ gửi email khi đủ điều kiện ở bước 2.
- **Khác GĐ1:** GĐ1 trả `409 ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE` kèm lý do; nay luôn `202`. Breaking (README §3).

### 2.9 `POST /api/app/v1/account/sign-out` — đăng xuất

- **Mục đích:** người dùng đăng xuất trên máy này. Backend thu hồi ID token đang dùng, để token đó không gọi được nữa dù chưa hết hạn. Phiên trên máy khác không bị ảnh hưởng, và dữ liệu chuyến đi không bị xoá.
- **Phủ:** AC-TK-09.1, 09.3 · R-13.3.
- **Màn gọi và luồng:** RD-39o, sau khi người dùng xác nhận đăng xuất. App gọi §2.16 trước, rồi endpoint này. Sau đó app đăng xuất Firebase trên máy, xoá token và chuyến đã tải trước của tài khoản, rồi mở RD-39p. Còn thay đổi chưa gửi thì app báo trước khi gọi (AC-TK-09.2).
- **Auth:** Bearer ID token Firebase.
- **Header:** không cần `Idempotency-Key`.
- **Request:** body rỗng.

```json
{}
```

- **Response `200`:** token đã bị thu hồi.

| Field | Kiểu | Null | Nghĩa của null | Nguồn | Mô tả |
|---|---|---|---|---|---|
| `signedOutAt` | ISO UTC | — | | máy chủ | Lúc thu hồi |

```json
{ "success": true, "data": { "signedOutAt": "2026-12-15T09:00:00Z" } }
```

- **Quy tắc nghiệp vụ:**
  1. Backend lưu dấu băm của token đang dùng vào danh sách thu hồi, giữ tới khi token hết hạn.
  2. Mọi lời gọi sau đó bằng token này nhận `401 AUTH_SESSION_REVOKED`.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `AUTH_TOKEN_EXPIRED`, `AUTH_SESSION_REVOKED`, `AUTH_TOKEN_INVALID` | 401 | Token đã hết hạn hoặc đã thu hồi | Coi như đã đăng xuất, làm tiếp các bước trên máy |

- **Gọi lại và đồng thời:** gọi lại bằng token đã thu hồi thì nhận `401 AUTH_SESSION_REVOKED`; app coi là đã xong.
- **Dữ liệu và quyền riêng tư:** chỉ lưu dấu băm của token, không lưu token.
- **Khác GĐ1:** không.

### 2.10 `GET`, `PATCH /api/app/v1/account/me/settings` — xem, đổi cài đặt `[chưa có trên staging]`

- **Mục đích:** app đọc và lưu các lựa chọn của người dùng: tiền tệ hiển thị, giao diện tối, gửi báo cáo lỗi, ghi nhớ của trợ lý La Cà, và từng loại thông báo. Lưu ở máy chủ để cài lại app hoặc đổi máy vẫn giữ, và để máy chủ biết không gửi loại thông báo đã tắt.
- **Phủ:** FR-TK-10, 11, 12 · AC-TK-10.1, 11.1, 11.2, 12.1.
- **Màn gọi và luồng:** `GET` khi mở RD-39, RD-47, RD-39b, RD-39e. `PATCH` mỗi lần người dùng bật tắt một công tắc hoặc chọn tiền tệ.
- **Auth:** Bearer ID token Firebase.
- **Header:** không cần `Idempotency-Key`; PATCH gửi lại cho cùng kết quả.
- **Request `GET`:** không có tham số.
- **Request `PATCH`:** một phần của `Settings` (§3.3). Field không gửi thì giữ nguyên. Trong `notifications`, khoá không gửi thì giữ nguyên. Field lạ thì trả `422`.

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | mọi field của `Settings` | xem §3.3 | Không | Theo §3.3 | thường | Chỉ gửi field cần đổi |

```json
{ "displayCurrency": "USD", "notifications": { "community": true } }
```

- **Response `200`** (cả `GET` và `PATCH`): `Settings` đầy đủ sau khi lưu. Người dùng chưa từng lưu thì trả giá trị mặc định ở §3.3.

```json
{ "success": true, "data": {
  "displayCurrency": "USD",
  "darkMode": false,
  "crashReportsEnabled": true,
  "assistantMemoryEnabled": true,
  "autoTranslatePosts": false,
  "notifications": {
    "activityReminder": true, "delayAndWeather": true,
    "invitesAndRequests": true, "tripChanges": true,
    "messages": true, "community": true
  }
} }
```

- **Quy tắc nghiệp vụ:**
  1. Loại thông báo đang tắt thì Backend không gửi thông báo đẩy loại đó; hộp thông báo trong app vẫn ghi, trừ loại `community` ([notification.md](notification.md) §1.2) (AC-TK-12.1 `[derived]`).
  2. `crashReportsEnabled` do app áp ngay trên máy; máy chủ chỉ lưu để cài lại app vẫn giữ lựa chọn (AC-TK-10.1).
  3. `displayCurrency` chỉ đổi cách hiển thị. Mọi số tiền app gửi lên và máy chủ lưu vẫn là VND (AC-TK-11.2).
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `ACCOUNT_SETTINGS_INVALID` | 422 | Có field sai; chi tiết trong `fieldErrors` gồm `ACCOUNT_SETTINGS_ENUM_INVALID` | Trả công tắc về giá trị cũ, báo lỗi chung |
| `AUTH_TOKEN_EXPIRED` | 401 | Token hết hạn | Làm mới token một lần; vẫn lỗi thì mở RD-71f |

- **Gọi lại và đồng thời:**
  - Idempotency: PATCH gửi lại cho cùng kết quả.
  - Đồng thời: ghi sau thắng, tính theo từng khoá. Hai máy đổi hai khoá khác nhau thì giữ cả hai.
- **Dữ liệu và quyền riêng tư:** không có dữ liệu cá nhân. Không có field ngôn ngữ, vì app chỉ có tiếng Việt (AC-TK-11.3). Không có field vị trí, vì quyền vị trí là của máy (AC-TK-10.2, 10.3).
- **Khác GĐ1:** endpoint mới (additive).

### 2.11 `GET /api/app/v1/account/me/travel-profile` — xem hồ sơ du lịch

- **Mục đích:** app lấy hồ sơ du lịch để hiện trên RD-73, và để điền giá trị mặc định khi người dùng tạo chuyến mới mà không chọn riêng.
- **Phủ:** FR-TK-07 · AC-TK-07.1, 07.4.
- **Màn gọi và luồng:** mở RD-73; mở màn tạo chuyến (AC-TK-07.4).
- **Auth:** Bearer ID token Firebase.
- **Header:** không có header bắt buộc riêng.
- **Request:** không có tham số.
- **Response `200`:** `TravelProfile` (§3.2). Người dùng chưa từng lưu thì mọi trường là `null`, kể cả `updatedAt`; hồ sơ trống không chặn tạo chuyến.

```json
{ "success": true, "data": {
  "interests": ["food", "beach"],
  "travelStyle": "balanced",
  "longDistanceTransports": ["plane"],
  "localTransports": ["motorbike", "taxi_ride_hailing"],
  "usualBudgetVnd": 8000000,
  "age": 29,
  "updatedAt": "2026-12-15T05:00:00Z"
} }
```

- **Quy tắc nghiệp vụ:** Backend trả hồ sơ của tài khoản trong token.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `AUTH_TOKEN_EXPIRED` | 401 | Token hết hạn | Làm mới token một lần; vẫn lỗi thì mở RD-71f |

- **Gọi lại và đồng thời:** GET.
- **Dữ liệu và quyền riêng tư:** `age` là dữ liệu cá nhân; không ghi log nội dung hồ sơ.
- **Khác GĐ1:** `TravelProfile` đổi: bỏ `preferredTransport` (một giá trị), thay bằng hai danh sách `longDistanceTransports` và `localTransports` (FR-TK-07, RD-73). Breaking (README §3).

### 2.12 `PUT /api/app/v1/account/me/travel-profile` — lưu hồ sơ du lịch

- **Mục đích:** người dùng lưu sở thích, phong cách, phương tiện, ngân sách thường dùng và tuổi. Mọi trường bỏ trống được. Chuyến mới không chọn riêng sẽ lấy giá trị từ hồ sơ.
- **Phủ:** AC-TK-07.1, 07.2, 07.4, 07.5 · R-01.7, R-04.1.
- **Màn gọi và luồng:** RD-73, người dùng bấm "Lưu". Thành công thì app báo đã lưu và rời màn. Lỗi theo trường thì app ở lại RD-73.
- **Auth:** Bearer ID token Firebase.
- **Header:** không cần `Idempotency-Key`; PUT thay toàn bộ nên tự idempotent.
- **Request:** `TravelProfile` (§3.2) không có `updatedAt`. PUT thay toàn bộ hồ sơ: field không gửi hoặc gửi `null` nghĩa là để trống (AC-TK-07.1). Ràng buộc từng field ở §3.2.

```json
{ "interests": ["food", "beach"], "travelStyle": "balanced",
  "longDistanceTransports": ["plane"], "localTransports": ["motorbike", "taxi_ride_hailing"],
  "usualBudgetVnd": 8000000, "age": 29 }
```

- **Response `200`:** hồ sơ đã lưu, kèm `updatedAt`. Hình dạng như §2.11.
- **Quy tắc nghiệp vụ:**
  1. Backend kiểm mọi field theo §3.2 và trả hết lỗi trong `fieldErrors`, không dừng ở lỗi đầu tiên, để app báo đúng mọi ô sai trong một lần.
  2. Lưu hồ sơ không đổi chuyến đã có. Chuyến mới không chọn riêng thì lấy giá trị hồ sơ lúc tạo, và chuyến ghi rõ nguồn là hồ sơ (AC-TK-07.4; field nguồn khai ở nhóm B). Chuyến đã chọn riêng giữ giá trị riêng (AC-TK-07.5 `[derived]`).
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `ACCOUNT_PROFILE_INVALID` | 422 | Có field sai; chi tiết trong `fieldErrors` | Báo tại từng ô, ở lại RD-73 |
| `ACCOUNT_PROFILE_AGE_OUT_OF_RANGE` | 422 (trong `fieldErrors`) | Tuổi ngoài 18–120 | Báo tại ô tuổi (AC-TK-07.2) |
| `ACCOUNT_PROFILE_BUDGET_NOT_POSITIVE` | 422 (trong `fieldErrors`) | Ngân sách ≤ 0 | Báo tại ô ngân sách |
| `ACCOUNT_PROFILE_ENUM_INVALID` | 422 (trong `fieldErrors`) | Giá trị không có trong danh sách | Lỗi của app; báo lỗi chung |
| `ACCOUNT_PROFILE_LIST_EMPTY` | 422 (trong `fieldErrors`) | Gửi mảng rỗng thay vì `null` | Lỗi của app; báo lỗi chung |

  Ví dụ lỗi theo trường: §3.6.

- **Gọi lại và đồng thời:**
  - Idempotency: PUT gửi lại cho cùng kết quả.
  - Đồng thời: ghi sau thắng. Chỉ chủ tài khoản sửa hồ sơ, nên không dùng `version`.
- **Dữ liệu và quyền riêng tư:** `age` là dữ liệu cá nhân; không ghi log nội dung hồ sơ.
- **Khác GĐ1:** `TravelProfile` đổi như §2.11. Thêm mã `ACCOUNT_PROFILE_BUDGET_NOT_POSITIVE` vào bảng của file (GĐ1 đã dùng mã này trong ví dụ). Breaking (README §3).

### 2.13 `GET /api/app/v1/account/me/deletion-preview` — đếm chuyến bị ảnh hưởng khi xoá `[chưa có trên staging]`

- **Mục đích:** trước khi người dùng xác nhận xoá tài khoản, app cần cho họ biết chuyện gì sẽ xảy ra với các chuyến: chuyến nào được chuyển cho người đi cùng, chuyến nào người đi cùng cũng mất, chuyến nào chỉ có mình.
- **Phủ:** AC-TK-08.1.
- **Màn gọi và luồng:** mở RD-74. App hiện ba con số, người dùng xác nhận hai lần rồi app gọi §2.14.
- **Auth:** Bearer ID token Firebase.
- **Header:** không có header bắt buộc riêng.
- **Request:** không có tham số.
- **Response `200`:**

| Field | Kiểu | Null | Nghĩa của null | Nguồn | Mô tả |
|---|---|---|---|---|---|
| `tripsToTransfer` | integer ≥ 0 | — | | máy chủ tính lúc gọi | Chuyến mình là Chủ chuyến và có Người sửa. Khi xoá, chuyến chuyển cho Người sửa vào chuyến sớm nhất |
| `sharedTripsToDelete` | integer ≥ 0 | — | | máy chủ tính lúc gọi | Chuyến mình là Chủ chuyến, có người đi cùng nhưng không có Người sửa. Khi xoá, người đi cùng cũng mất chuyến |
| `ownTripsToDelete` | integer ≥ 0 | — | | máy chủ tính lúc gọi | Chuyến chỉ có mình |

```json
{ "success": true, "data": { "tripsToTransfer": 2, "sharedTripsToDelete": 1, "ownTripsToDelete": 3 } }
```

- **Quy tắc nghiệp vụ:**
  1. Chuyến của người khác mà mình chỉ là thành viên không đếm vào đây; khi xoá, mình rời các chuyến đó.
  2. Người nhận chuyến là Người sửa vào chuyến sớm nhất (journal mục 28, 31).
  3. Số có thể đổi trước khi người dùng bấm xoá (có người vào hoặc rời chuyến). §2.14 tính lại lúc xoá, không dùng số này.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `AUTH_TOKEN_EXPIRED` | 401 | Token hết hạn | Làm mới token một lần; vẫn lỗi thì mở RD-71f |

- **Gọi lại và đồng thời:** GET.
- **Dữ liệu và quyền riêng tư:** chỉ trả số đếm, không trả thông tin người đi cùng.
- **Khác GĐ1:** endpoint mới (additive).

### 2.14 `DELETE /api/app/v1/account/me` — xoá tài khoản trong app

- **Mục đích:** người dùng xoá tài khoản ngay trong app, đúng yêu cầu của Google Play. Backend chuyển chuyến cho người đi cùng khi có thể, xoá mọi dữ liệu người dùng tạo, rồi xoá danh tính để không đăng nhập lại được. Backend chỉ trả kết quả khi đã xoá xong, để app không báo "đã xoá" khi dữ liệu còn đó.
- **Phủ:** AC-TK-08.2, 08.3, 08.6 · R-13.4, R-13.5, R-13.6 · BR-04 · NFR-05, NFR-15.
- **Màn gọi và luồng:** RD-74b, sau xác nhận lần hai. App giữ hộp thoại RD-74c, không cho đóng, tới khi có kết quả (AC-TK-08.2). Thành công thì app xoá token và dữ liệu trên máy, mở RD-74d rồi màn chào với câu "Tài khoản của bạn đã được xoá." (AC-TK-08.3).
- **Auth:** Bearer ID token Firebase. Không hỏi lại mật khẩu, không bắt gõ chữ xác nhận (FR-TK-08).
- **Header:** không cần `Idempotency-Key`; DELETE gọi lại chạy tiếp từ bước dở.
- **Request:** không có body.
- **Response `200`:** đã xoá xong.

| Field | Kiểu | Null | Nghĩa của null | Nguồn | Mô tả |
|---|---|---|---|---|---|
| `deletedAt` | ISO UTC | — | | máy chủ | Lúc xoá xong |

```json
{ "success": true, "data": { "deletedAt": "2026-12-15T10:00:00Z" } }
```

- **Quy tắc nghiệp vụ** (Backend làm đủ các bước rồi mới trả `200`):
  1. Huỷ các lượt lên lịch bằng AI đang chạy của mọi chuyến người dùng sở hữu.
  2. Chuyển chuyến theo quy tắc §2.13, tính lại tại thời điểm này.
  3. Xoá ngay dữ liệu chính: tài khoản, bản ghi đồng ý, hồ sơ, cài đặt, chuyến và lịch trình không được chuyển, và mọi dữ liệu người dùng tạo (BR-04, bảng §3.7). Tin nhắn trong nhóm chat được giữ, người gửi hiện "Người dùng đã xoá" (AC-TK-08.6).
  4. Gỡ mọi máy nhận thông báo của tài khoản.
  5. Xoá danh tính ở Firebase Authentication, để không đăng nhập lại được.
  6. Ghi nhật ký xoá không chứa dữ liệu cá nhân: chỉ dấu băm của mã tài khoản và thời điểm.
  7. Bản sao lưu và nhật ký hệ thống hết dữ liệu này trong tối đa 30 ngày (NFR-15).
  - Trạng thái thay đổi: `Account` từ bất kỳ trạng thái nào sang không còn (§3.5). Email đó đăng ký lại được, thành tài khoản mới không có dữ liệu cũ (AC-TK-08.3).
  - Nguyên tử: các bước chạy theo nhật ký xoá. Hỏng giữa chừng thì Backend trả `503`; app gọi lại và Backend chạy tiếp từ bước dở.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `COMMON_SERVICE_UNAVAILABLE` | 503 | Một bước hỏng giữa chừng | Giữ hộp thoại, gọi lại cùng request |
| `AUTH_TOKEN_INVALID`, `AUTH_SESSION_REVOKED` | 401 | Danh tính đã bị xoá ở lần gọi trước (mất kết nối trước khi nhận `200`) | Coi như đã xoá, làm tiếp các bước trên máy |
| `AUTH_TOKEN_EXPIRED` | 401 | Token hết hạn trước khi xoá | Làm mới token một lần rồi gọi lại |

- **Gọi lại và đồng thời:**
  - Gọi lại sau khi đã xoá một phần thì Backend chạy tiếp và trả `200`.
  - Hiệu năng: app chờ tối đa 60 giây cho một lần gọi; quá thì gọi lại cùng request `[derived]`.
- **Dữ liệu và quyền riêng tư:** xem bảng §3.7, cột "Khi xoá tài khoản".
- **Khác GĐ1:** thêm bước 2 (chuyển chuyến), phần tin nhắn nhóm ở bước 3, và bước 4 (gỡ máy). Additive về hình dạng.
- **Câu hỏi mở:** tài khoản đang bị khoá có tự xoá được không `[chờ xác nhận — OQ-13]`. Tài khoản bị khoá không có token (§2.3 bước 3), nên trong app chỉ xoá được nếu RD-71i có lối xoá; trên web xem [web-account.md](web-account.md) §2.3.

### 2.15 `PUT /api/app/v1/notification/devices/{deviceId}` — đăng ký máy nhận thông báo

- **Mục đích:** Backend cần biết gửi thông báo đẩy tới máy nào. App đăng ký máy đang dùng kèm token FCM, sau mỗi lần đăng nhập và mỗi khi FCM cấp token mới.
- **Phủ:** FR-TK-12 · E-03.
- **Màn gọi và luồng:** không có màn. App gọi ngay sau đăng nhập (§2.3, §2.4, §2.5), và khi SDK FCM báo token đổi.
- **Auth:** Bearer ID token Firebase.
  - Kiểm quyền theo đối tượng: một máy chỉ gắn với một tài khoản. `deviceId` đang gắn tài khoản khác thì Backend gắn lại sang tài khoản đang gọi, vì đó là trường hợp đăng nhập tài khoản khác trên cùng máy.
- **Header:** không cần `Idempotency-Key`; PUT thay toàn bộ nên tự idempotent.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| path | `deviceId` | UUIDv7 | ✔ | | thường | App sinh một lần khi cài, lưu trong kho bảo mật |
| body | `fcmToken` | string | ✔ | ≤ 4096 ký tự | nhạy cảm | Token FCM hiện tại của máy |
| body | `platform` | string | ✔ | Chỉ `android` | thường | App chỉ phát hành Android |
| body | `appVersion` | string | ✔ | Dạng `X.Y.Z` | thường | Phiên bản app đang cài |

```json
{ "fcmToken": "dQw4w9WgXcQ:APA91bH-mau-token-fcm", "platform": "android", "appVersion": "1.0.0" }
```

- **Response `200`:** đã lưu.

| Field | Kiểu | Null | Nghĩa của null | Nguồn | Mô tả |
|---|---|---|---|---|---|
| `deviceId` | UUIDv7 | — | | người gửi | Như trong path |
| `updatedAt` | ISO UTC | — | | máy chủ | Lúc lưu |

```json
{ "success": true, "data": { "deviceId": "01940000-0000-7000-8000-0000000d0001", "updatedAt": "2026-12-15T02:11:00Z" } }
```

- **Quy tắc nghiệp vụ:** Backend lưu hoặc thay bản ghi máy theo `deviceId`, gắn với tài khoản trong token.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `ACCOUNT_DEVICE_INVALID` | 422 | Field sai | Không báo người dùng; ghi báo cáo lỗi nếu được bật, thử lại ở lần đăng nhập sau |

- **Gọi lại và đồng thời:** PUT gửi lại cho cùng kết quả; hai lần gửi cùng lúc thì ghi sau thắng.
- **Dữ liệu và quyền riêng tư:** không ghi log `fcmToken`. `fcmToken` được gửi cho Firebase Cloud Messaging khi Backend gửi thông báo.
- **Khác GĐ1:** endpoint mới (additive).

### 2.16 `DELETE /api/app/v1/notification/devices/{deviceId}` — gỡ máy khi đăng xuất

- **Mục đích:** sau khi đăng xuất, máy này không được nhận thông báo của tài khoản nữa.
- **Phủ:** AC-TK-09.1.
- **Màn gọi và luồng:** RD-39o, app gọi ngay trước §2.9.
- **Auth:** Bearer ID token Firebase.
- **Header:** không có header bắt buộc riêng.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| path | `deviceId` | UUIDv7 | ✔ | | thường | Mã máy app đã đăng ký ở §2.15 |

- **Response `204`:** không có body.
- **Quy tắc nghiệp vụ:** `deviceId` không có, hoặc không thuộc tài khoản đang gọi, thì Backend vẫn trả `204` và không gỡ gì. Như vậy app không phải xử lý riêng, và không ai gỡ được máy của người khác.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `AUTH_TOKEN_EXPIRED`, `AUTH_SESSION_REVOKED` | 401 | Token hết hạn hoặc đã thu hồi | Bỏ qua, đăng xuất tiếp |

- **Gọi lại và đồng thời:** DELETE gọi lại cho cùng kết quả.
- **Dữ liệu và quyền riêng tư:** xoá `fcmToken` của máy khỏi máy chủ.
- **Khác GĐ1:** endpoint mới (additive).

### 2.17 `GET /api/app/v1/settings/exchange-rates` — lấy tỷ giá hiển thị `[chờ xác nhận — OQ-09]` `[chưa có trên staging]`

- **Mục đích:** người dùng chọn tiền tệ khác VND thì app cần tỷ giá để quy đổi số tiền khi hiển thị. Số quy đổi luôn là ước tính; dữ liệu và ô nhập vẫn là đồng.
- **Phủ:** AC-TK-11.1, 11.4 · E-10.
- **Màn gọi và luồng:** RD-39c khi mở danh sách tiền tệ; khi mở app nếu `displayCurrency` khác `VND`.
- **Auth:** Bearer ID token Firebase.
- **Header:** không có header bắt buộc riêng.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| query | `limit` | integer | Không | 1–100, mặc định 20 | thường | Theo README §1.5 |
| query | `offset` | integer | Không | ≥ 0, mặc định 0 | thường | Theo README §1.5 |

- **Response `200`:** danh sách tỷ giá, có `pagination`.

| Field | Kiểu | Null | Nghĩa của null | Nguồn | Mô tả |
|---|---|---|---|---|---|
| `currency` | string | — | | máy chủ | Mã ISO 4217. Danh sách theo RD-39c: USD, EUR, GBP, JPY, KRW, THB, SGD, AUD, CAD, TWD, RUB, INR |
| `vndPerUnit` | number | — | | bên ngoài | Bao nhiêu đồng cho 1 đơn vị; có số thập phân |
| `isEstimate` | boolean | — | | máy chủ | Luôn `true`, vì tỷ giá là ước tính |
| `source` | string | ✔ | Chưa chốt nguồn tỷ giá (OQ-09) | bên ngoài | Tên nguồn tỷ giá |
| `updatedAt` | ISO UTC | — | | bên ngoài | Lúc lấy tỷ giá |

```json
{ "success": true, "data": [
  { "currency": "USD", "vndPerUnit": 25350.5, "isEstimate": true, "source": null, "updatedAt": "2026-12-15T00:00:00Z" },
  { "currency": "JPY", "vndPerUnit": 168.2, "isEstimate": true, "source": null, "updatedAt": "2026-12-15T00:00:00Z" }
], "pagination": { "limit": 20, "offset": 0, "total": 12 } }
```

- **Quy tắc nghiệp vụ:** app quy đổi ở lớp hiển thị và ghi kèm "số quy đổi ước tính"; ô nhập tiền vẫn nhận đồng (AC-TK-11.1). App giữ tỷ giá đã nhận tới lần gọi sau.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `SETTINGS_EXCHANGE_RATES_UNAVAILABLE` | 503 | Chưa lấy được tỷ giá từ nguồn | Hiện mọi số bằng đồng kèm câu báo |

- **Gọi lại và đồng thời:** GET.
- **Dữ liệu và quyền riêng tư:** không có dữ liệu cá nhân.
- **Khác GĐ1:** endpoint mới (additive).

## 3. Mô hình dữ liệu

### 3.1 `Account`

Tài khoản của người đang đăng nhập. Trả ở §2.3, §2.5, §2.6.

| Field | Kiểu | Null | Nghĩa của null | Ràng buộc | Phân loại | Nguồn | Mô tả |
|---|---|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | | thường | máy chủ | Mã tài khoản |
| `email` | string | — | | Chữ thường | PII | người nhập | Không ghi log |
| `displayName` | string | ✔ | Tài khoản Google mà token không có tên `[chờ xác nhận — OQ-29]` | Đăng ký email: 1–50 ký tự sau khi bỏ khoảng trắng hai đầu `[chờ xác nhận — OQ-28]` | PII | người nhập (email) · token Google (Google) | Tên hiển thị. Không ghi log |
| `username` | string | ✔ | Chưa đặt tên người dùng | 3–30 ký tự, luật ở [profile.md](profile.md) §1.2 | PII | người nhập | Tên người dùng duy nhất, người khác gõ để mời vào chuyến. Chỉ đọc ở đây; đặt và đổi ở [profile.md](profile.md) §2.2. Không ghi log |
| `avatar` | `MediaRef` | ✔ | Chưa có ảnh đại diện | | PII | người chọn | Ảnh đại diện ([media.md](media.md) §3, đặt ở [profile.md](profile.md) §2.4) |
| `signInMethods` | `SignInMethod[]` | — | | ≥ 1 phần tử | thường | máy chủ | Cách đăng nhập tài khoản có |
| `emailVerification` | enum | — | | `verified` · `unverified` | thường | máy chủ | Google luôn `verified` (PRD Mục 5) |
| `consent.termsVersion` | string | — | | | thường | người nhập | Phiên bản điều khoản đã đồng ý |
| `consent.acceptedAt` | ISO UTC | — | | | thường | máy chủ | Lúc đồng ý |
| `createdAt` | ISO UTC | — | | | thường | máy chủ | Lúc tạo tài khoản |

`displayName` có từ nhóm A vì ô "Tên của bạn" ở RD-71b. Nhóm E thêm `username` và `avatar` (F-68, chỉ đọc ở đây) và endpoint để người dùng đổi `displayName`, `username`, ảnh đại diện ở trang cá nhân (RD-36): [profile.md](profile.md) §2.2, §2.4. Không có field trạng thái khoá: tài khoản bị khoá không gọi được endpoint nào, mọi lời gọi trả `403 ACCOUNT_SUSPENDED`.

### 3.2 `TravelProfile`

Hồ sơ du lịch. Trả ở §2.11, §2.12; gửi ở §2.12. Mọi trường tuỳ chọn (AC-TK-07.1).

| Field | Kiểu | Null | Nghĩa của null | Ràng buộc | Phân loại | Nguồn | Mô tả |
|---|---|---|---|---|---|---|---|
| `interests` | `Interest[]` | ✔ | Người dùng để trống | 1–8 phần tử, không trùng. Để trống gửi `null`, không gửi mảng rỗng | thường | người nhập | Sở thích |
| `travelStyle` | `TravelStyle` | ✔ | Người dùng để trống | | thường | người nhập | Phong cách |
| `longDistanceTransports` | `LongDistanceTransport[]` | ✔ | Người dùng để trống | 1–4 phần tử, không trùng | thường | người nhập | Phương tiện đi giữa các thành phố |
| `localTransports` | `LocalTransport[]` | ✔ | Người dùng để trống | 1–4 phần tử, không trùng | thường | người nhập | Phương tiện đi trong thành phố |
| `usualBudgetVnd` | integer | ✔ | Người dùng để trống | > 0 | thường | người nhập | Ngân sách thường dùng cho một chuyến, VND |
| `age` | integer | ✔ | Người dùng để trống | 18–120. Giới hạn trên `[chờ xác nhận — OQ-06]` | PII | người nhập | Tuổi |
| `updatedAt` | ISO UTC | ✔ | Chưa từng lưu | Chỉ có trong response | thường | máy chủ | Lúc lưu gần nhất |

### 3.3 `Settings`

Cài đặt của người dùng. Trả và nhận ở §2.10. Không trường nào `null`; người dùng chưa từng lưu thì trả giá trị mặc định.

| Field | Kiểu | Mặc định | Phân loại | Nguồn | Mô tả |
|---|---|---|---|---|---|
| `displayCurrency` | string ISO 4217 | `VND` | thường | người chọn | `VND` hoặc một mã ở §2.17 |
| `darkMode` | boolean | `false` | thường | người chọn | Giao diện tối |
| `crashReportsEnabled` | boolean | `true` | thường | người chọn | Gửi báo cáo lỗi. Mặc định bật như RD-47 `[derived]` |
| `assistantMemoryEnabled` | boolean | `true` | thường | người chọn | La Cà nhớ sở thích; hành vi khai ở nhóm C (FR-LT-38) |
| `autoTranslatePosts` | boolean | `false` | thường | người chọn | Tự động dịch bài viết tiếng khác sang tiếng Việt ([feed.md](feed.md) §1.2, §2.9; FR-KP-78, RD-39) |
| `notifications.activityReminder` | boolean | `true` | thường | người chọn | Nhắc lịch 30 phút trước mỗi hoạt động |
| `notifications.delayAndWeather` | boolean | `true` | thường | người chọn | Trễ giờ và thời tiết |
| `notifications.invitesAndRequests` | boolean | `true` | thường | người chọn | Lời mời và yêu cầu |
| `notifications.tripChanges` | boolean | `true` | thường | người chọn | Thay đổi trong chuyến |
| `notifications.messages` | boolean | `true` | thường | người chọn | Tin nhắn |
| `notifications.community` | boolean | `false` | thường | người chọn | Người theo dõi và bài mới. Mặc định tắt theo RD-39e |

### 3.4 Enum

| Enum | Giá trị (snake_case) → nghĩa | Nguồn |
|---|---|---|
| `Interest` | `food` ẩm thực · `nature` thiên nhiên · `beach` biển · `culture_history` văn hoá, lịch sử · `shopping` mua sắm · `entertainment` vui chơi giải trí · `photography` chụp ảnh · `relaxation` nghỉ dưỡng | Giữ GĐ1; RD-73 cùng 8 mục |
| `TravelStyle` | `budget` Tiết kiệm · `balanced` Cân bằng · `comfort` Thoải mái | RD-73 |
| `LongDistanceTransport` | `plane` máy bay · `train` tàu hoả · `coach` xe khách · `private_car` ô tô cá nhân | RD-31, RD-73 |
| `LocalTransport` | `walking` đi bộ · `motorbike` xe máy · `taxi_ride_hailing` taxi hoặc xe công nghệ · `private_car` ô tô cá nhân | RD-31, RD-73 |
| `SignInMethod` | `email_password` email và mật khẩu · `google` Google | |

App gặp giá trị enum lạ thì coi như "chưa xác định", không báo lỗi (README §1.1).

### 3.5 Vòng đời `Account`

| Từ | Sang | Do việc gì, endpoint nào |
|---|---|---|
| chưa có | `unverified` | Đăng ký bằng email, §2.2 |
| chưa có | `verified` | Khách Google đồng ý điều khoản lần đầu, §2.5 |
| `unverified` | `verified` | Mở liên kết xác minh, [web-account.md](web-account.md) §2.1 |
| bất kỳ | bị khoá | Quản trị viên khoá (nhóm F, FR-QT-81). Mọi lời gọi trả `403 ACCOUNT_SUSPENDED` |
| bị khoá | trạng thái trước đó | Quản trị viên mở khoá (nhóm F) |
| bất kỳ | không còn | Xoá trong app §2.14, hoặc xoá trên web [web-account.md](web-account.md) §2.4 |

### 3.6 Lỗi theo trường (`error.details.fieldErrors`)

Dùng cho mọi lỗi `*_INVALID` của file này, để app báo lỗi đúng tại ô (AC-TK-01.1, 07.2). `field` là đường dẫn JSON trong request, ví dụ `email`, `consent.accepted`, `interests[2]`. `code` thuộc bảng mã ở §4.

```json
{ "success": false, "error": {
  "code": "ACCOUNT_PROFILE_INVALID",
  "messageVi": "Hồ sơ có trường chưa hợp lệ.",
  "messageEn": "Some profile fields are invalid.",
  "details": {
    "correlationId": "c-01940000-0000-7000-8000-000000000002",
    "fieldErrors": [
      { "field": "age", "code": "ACCOUNT_PROFILE_AGE_OUT_OF_RANGE", "messageVi": "Tuổi không hợp lệ." },
      { "field": "usualBudgetVnd", "code": "ACCOUNT_PROFILE_BUDGET_NOT_POSITIVE", "messageVi": "Ngân sách thường dùng phải lớn hơn 0 đ." }
    ]
  }
} }
```

### 3.7 Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản (BR-04) |
|---|---|---|---|---|
| Email, mật khẩu (Firebase giữ dạng băm), danh tính Google | PII, nhạy cảm | Firebase Authentication | Tới khi xoá | Xoá ở §2.14 bước 5 |
| `Account`, bản ghi đồng ý | PII | Cơ sở dữ liệu Backend | Tới khi xoá | Xoá ngay |
| `TravelProfile`, `Settings` | PII (`age`), thường | Cơ sở dữ liệu Backend | Tới khi xoá | Xoá ngay |
| Máy nhận thông báo (`deviceId`, `fcmToken`, trạng thái quyền `granted`/`denied`/`unknown` theo [notification.md](notification.md) §2.5) | nhạy cảm | Cơ sở dữ liệu Backend | Tới khi đăng xuất hoặc xoá | Xoá ngay |
| Bộ đếm sai mật khẩu | PII | Bộ nhớ đệm của Backend. Khoá là dấu băm có khoá bí mật (HMAC) của email, không lưu email thô `[derived]` | 15 phút kể từ lần sai cuối | Không gắn với tài khoản; tự hết |
| Danh sách token đã thu hồi | thường | Backend, chỉ lưu dấu băm token | Tới khi token hết hạn | Tự hết |
| `Idempotency-Key` và response đã trả | thường | Backend | 24 giờ `[derived]` | Tự hết |
| Nhật ký xoá | thường | Backend | `[chờ xác nhận — OQ-10]` | Chỉ có dấu băm mã tài khoản và thời điểm |
| Bản sao lưu, nhật ký hệ thống | theo dữ liệu gốc | Hạ tầng Backend | ≤ 30 ngày | Hết trong tối đa 30 ngày (NFR-15) |
| Thư đã gửi (địa chỉ nhận) | PII | Dịch vụ gửi email | `[chờ xác nhận — OQ-14]` | Theo chính sách của dịch vụ |

Sự kiện phát cho hệ khác: không có. GĐ1 không thu analytics (NFR-07).

## 4. Mã lỗi

Mọi mã file này dùng, gồm cả mã chung (README §1.3, `account-api.md` §4.1). Mã GĐ1 giữ nguyên nghĩa. Bỏ hai mã GĐ1: `ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE` (§2.8 luôn `202`) và `ACCOUNT_EMAIL_VERIFICATION_NOT_REQUIRED` (tài khoản Google là `verified`).

**Mã riêng của account**

| Code | HTTP | messageVi | messageEn | Khi nào | App làm gì |
|---|---|---|---|---|---|
| `ACCOUNT_REGISTRATION_INVALID` | 422 | Thông tin đăng ký chưa hợp lệ. | Some registration fields are invalid. | §2.2 có ô sai | Báo tại từng ô theo `fieldErrors` |
| `ACCOUNT_EMAIL_INVALID` | 422 (`fieldErrors` hoặc lỗi chính) | Email không đúng định dạng. | Invalid email format. | Email sai định dạng | Báo tại ô email |
| `ACCOUNT_PASSWORD_TOO_SHORT` | 422 (`fieldErrors`) | Mật khẩu cần tối thiểu 8 ký tự. | Password must be at least 8 characters. | Mật khẩu dưới 8 ký tự | Báo tại ô mật khẩu |
| `ACCOUNT_DISPLAY_NAME_REQUIRED` | 422 (`fieldErrors`) | Nhập tên của bạn. | Enter your name. | `displayName` trống sau khi bỏ khoảng trắng hai đầu | Báo tại ô tên |
| `ACCOUNT_DISPLAY_NAME_TOO_LONG` | 422 (`fieldErrors`) | Tên tối đa 50 ký tự. `[chờ xác nhận — OQ-28]` | Name must be at most 50 characters. | `displayName` dài quá giới hạn | Báo tại ô tên |
| `ACCOUNT_CONSENT_REQUIRED` | 422 | Bạn cần xác nhận đủ 18 tuổi và đồng ý điều khoản để tạo tài khoản. | You must confirm you are 18+ and accept the terms. | Chưa tích ô xác nhận | Báo tại ô xác nhận |
| `ACCOUNT_TERMS_VERSION_OUTDATED` | 409 | Điều khoản đã được cập nhật, vui lòng xem lại. | The terms have been updated, please review them. | Điều khoản đổi sau lúc app gọi §2.1 | Gọi lại §2.1, hiện điều khoản mới, bỏ tích ô đồng ý `[derived]` |
| `AUTH_INVALID_CREDENTIALS` | 401 | Email hoặc mật khẩu không đúng. | Incorrect email or password. | Email không có hoặc mật khẩu sai | Hiện câu chung, không đánh dấu ô nào |
| `AUTH_PASSWORD_SIGN_IN_LOCKED` | 429 | Bạn đã nhập sai mật khẩu 5 lần. Đăng nhập bằng mật khẩu tạm khoá 15 phút. Vui lòng thử lại sau. | Too many failed attempts. Password sign-in is locked for 15 minutes. | Sai lần thứ 5, hoặc đang khoá | Mở RD-71e, khoá nút đăng nhập mật khẩu theo `retryAfterSeconds` |
| `AUTH_GOOGLE_TOKEN_INVALID` | 401 | Chưa đăng nhập được bằng Google. Vui lòng thử lại. | Could not sign in with Google. Please retry. | Token Google không hợp lệ | Cho chọn lại tài khoản Google |
| `AUTH_USE_ORIGINAL_SIGN_IN_METHOD` | 409 | `[chờ xác nhận — OQ-03]` | — | Chỉ có nếu OQ-03 chọn đường 2 | `[chờ xác nhận — OQ-03]` |
| `ACCOUNT_EMAIL_ALREADY_VERIFIED` | 409 | Email đã được xác minh. | Email is already verified. | §2.7 khi đã xác minh | Gọi §2.6, bỏ dòng nhắc |
| `ACCOUNT_EMAIL_SEND_FAILED` | 503 | Chưa gửi được email, vui lòng thử lại. | Could not send the email, please retry. | §2.7 không xếp được email | Giữ nút "Gửi lại email" |
| `ACCOUNT_PROFILE_INVALID` | 422 | Hồ sơ có trường chưa hợp lệ. | Some profile fields are invalid. | §2.12 có field sai | Báo tại từng ô |
| `ACCOUNT_PROFILE_AGE_OUT_OF_RANGE` | 422 (`fieldErrors`) | Tuổi không hợp lệ. | Invalid age. | Tuổi ngoài 18–120 | Báo tại ô tuổi (AC-TK-07.2) |
| `ACCOUNT_PROFILE_BUDGET_NOT_POSITIVE` | 422 (`fieldErrors`) | Ngân sách thường dùng phải lớn hơn 0 đ. | Budget must be greater than 0. | Ngân sách ≤ 0 | Báo tại ô ngân sách |
| `ACCOUNT_PROFILE_ENUM_INVALID` | 422 (`fieldErrors`) | Giá trị không có trong danh sách. | Value is not in the allowed list. | Giá trị lạ | Lỗi của app; báo lỗi chung |
| `ACCOUNT_PROFILE_LIST_EMPTY` | 422 (`fieldErrors`) | Danh sách trống, để trống thì bỏ chọn tất cả. | Empty list, send null to clear. | Gửi mảng rỗng | Lỗi của app; báo lỗi chung |
| `ACCOUNT_SETTINGS_INVALID` | 422 | Cài đặt chưa hợp lệ. | Invalid settings. | §2.10 có field sai | Trả công tắc về giá trị cũ |
| `ACCOUNT_SETTINGS_ENUM_INVALID` | 422 (`fieldErrors`) | Giá trị không có trong danh sách. | Value is not in the allowed list. | Mã tiền tệ lạ | Như dòng trên |
| `ACCOUNT_DEVICE_INVALID` | 422 | Thông tin máy chưa hợp lệ. | Invalid device data. | §2.15 field sai | Không báo người dùng, thử lại lần đăng nhập sau |
| `SETTINGS_EXCHANGE_RATES_UNAVAILABLE` | 503 | Chưa lấy được tỷ giá. Giá đang hiện bằng đồng. | Exchange rates are unavailable. | Nguồn tỷ giá lỗi | Hiện số bằng đồng kèm câu báo |

**Mã chung file này dùng**

| Code | HTTP | messageVi | messageEn | Khi nào | App làm gì |
|---|---|---|---|---|---|
| `ACCOUNT_SUSPENDED` | 403 | Tài khoản của bạn đã bị khoá vì vi phạm quy tắc cộng đồng, nên bạn chưa đăng nhập được. Nếu bạn cho là có nhầm lẫn, hãy gửi yêu cầu xem lại. | Your account has been suspended. | Tài khoản bị quản trị viên khoá | Mở RD-71i, xoá token trên máy (AC-TK-05.5) |
| `ACCOUNT_NOT_REGISTERED` | 403 | Vui lòng xác nhận đủ 18 tuổi và đồng ý điều khoản để tiếp tục. | Please confirm you are 18+ and accept the terms to continue. | Danh tính Google chưa đồng ý | Mở RD-71h, rồi gọi §2.5 |
| `AUTH_TOKEN_MISSING` | 401 | Vui lòng đăng nhập. | Please sign in. | Thiếu `Authorization` | Lỗi của app; về màn chào |
| `AUTH_TOKEN_INVALID` | 401 | Phiên đăng nhập không hợp lệ. Vui lòng đăng nhập lại. | Invalid session. Please sign in again. | Token sai | Mở RD-71f |
| `AUTH_TOKEN_EXPIRED` | 401 | Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại. | Session expired. Please sign in again. | Token hết hạn | Làm mới token một lần; vẫn lỗi thì mở RD-71f, giữ bản đang sửa |
| `AUTH_SESSION_REVOKED` | 401 | Bạn đã đăng xuất. Vui lòng đăng nhập lại. | You have signed out. Please sign in again. | Token đã thu hồi | Mở RD-71f |
| `COMMON_IDEMPOTENCY_KEY_REQUIRED` | 400 | Thiếu mã chống gửi trùng. | Idempotency-Key header is required. | Thiếu key | Lỗi của app |
| `COMMON_IDEMPOTENCY_IN_PROGRESS` | 409 | Yêu cầu trước đang được xử lý, vui lòng chờ. | The previous request is still being processed. | Lần gửi trước cùng key chưa xong | Chờ 1 giây, gọi lại cùng key |
| `COMMON_RATE_LIMITED` | 429 | Bạn thao tác quá nhanh, vui lòng thử lại sau. | Too many requests, please retry later. | Quá giới hạn tần suất | Chờ theo `Retry-After` |
| `COMMON_INTERNAL_ERROR` | 500 | Có lỗi xảy ra, vui lòng thử lại. | Something went wrong, please retry. | Máy chủ lỗi | Trạng thái lỗi có Thử lại (NFR-10) |
| `COMMON_SERVICE_UNAVAILABLE` | 503 | Dịch vụ tạm thời gián đoạn, vui lòng thử lại. | Service temporarily unavailable. | Dịch vụ tạm lỗi | Ở §2.14 giữ hộp thoại, gọi lại; nơi khác hiện Thử lại |

**Ghi chú FR-TK-13 (dùng khi mất mạng):** không có endpoint riêng. Mỗi thao tác trong hàng đợi trên máy giữ nguyên `Idempotency-Key` và `version` lúc sửa, và được gửi lại đúng thứ tự (AC-TK-13.3). Xung đột `version` trả mã của nhóm C (hoạt động) và nhóm D (chuyến chung); app mở RD-39h (AC-TK-13.4). Mã cụ thể khai khi viết nhóm C.

## 5. Mock

Môi trường thử bật mock theo ADR-E07. Giá trị mock chỉ có ở môi trường thử; production từ chối.

| Đầu vào | Kết quả |
|---|---|
| `Bearer mock:user-a` | Tài khoản `01940000-0000-7000-8000-0000000a0001`, email đã xác minh, `displayName = "Nguyễn An"` |
| `Bearer mock:google-no-name` | §2.5 trả `201` với `displayName = null` `[chờ xác nhận — OQ-29]` |
| `Bearer mock:unverified` | `emailVerification = unverified`, để thử dòng nhắc (AC-TK-03.1) |
| `Bearer mock:suspended` | Mọi endpoint trả `403 ACCOUNT_SUSPENDED` |
| `Bearer mock:expired` | Mọi endpoint trả `401 AUTH_TOKEN_EXPIRED` |
| `Bearer mock:revoked` | Mọi endpoint trả `401 AUTH_SESSION_REVOKED` |
| `Bearer mock:new-google` | §2.6 trả `403 ACCOUNT_NOT_REGISTERED`; §2.5 trả `201` |
| Không có `Authorization` ở endpoint cần đăng nhập | `401 AUTH_TOKEN_MISSING` |
| §2.1 bất kỳ | `termsVersion = "mock-1"`, URL trỏ trang mẫu |
| §2.1 header `X-Mock: fail` | `500 COMMON_INTERNAL_ERROR` |
| §2.2 `email = "bad"` | `422 ACCOUNT_REGISTRATION_INVALID`, `fieldErrors` có `ACCOUNT_EMAIL_INVALID` |
| §2.2 `password = "short"` | `422 ACCOUNT_REGISTRATION_INVALID`, `fieldErrors` có `ACCOUNT_PASSWORD_TOO_SHORT` |
| §2.2 `displayName = "   "` (chỉ khoảng trắng) hoặc thiếu | `422 ACCOUNT_REGISTRATION_INVALID`, `fieldErrors` có `ACCOUNT_DISPLAY_NAME_REQUIRED` |
| §2.2 `displayName` dài 51 ký tự | `422 ACCOUNT_REGISTRATION_INVALID`, `fieldErrors` có `ACCOUNT_DISPLAY_NAME_TOO_LONG` `[chờ xác nhận — OQ-28]` |
| §2.2, §2.5 `consent.accepted = false` | `422`, có `ACCOUNT_CONSENT_REQUIRED` |
| §2.2, §2.5 `consent.termsVersion = "old"` | `409 ACCOUNT_TERMS_VERSION_OUTDATED` |
| §2.2 `email = "flaky@example.com"` | Lần đầu `503 COMMON_SERVICE_UNAVAILABLE`, gọi lại cùng key thì `202` |
| §2.2, §2.8 `email = "ratelimit@example.com"` | `429 COMMON_RATE_LIMITED`, `Retry-After: 60` |
| §2.2, §2.5, §2.7, §2.8 thiếu `Idempotency-Key` | `400 COMMON_IDEMPOTENCY_KEY_REQUIRED` |
| §2.5 `Idempotency-Key = "01940000-0000-7000-8000-00000000busy"` | `409 COMMON_IDEMPOTENCY_IN_PROGRESS` |
| §2.3, §2.8 `email = "bad"` | `422 ACCOUNT_EMAIL_INVALID` |
| §2.3 `password = "wrong"` | `401 AUTH_INVALID_CREDENTIALS` |
| §2.3 `email = "locked@example.com"` | `429 AUTH_PASSWORD_SIGN_IN_LOCKED`, `Retry-After: 900` |
| §2.3 `email = "suspended@example.com"`, mật khẩu đúng | `403 ACCOUNT_SUSPENDED` |
| §2.4 `googleIdToken = "mock:new"` | `registered = false`, `account = null` |
| §2.4 `googleIdToken = "mock:invalid"` | `401 AUTH_GOOGLE_TOKEN_INVALID` |
| §2.7 `Bearer mock:user-a` | `409 ACCOUNT_EMAIL_ALREADY_VERIFIED` |
| §2.7 `Bearer mock:email-down` | `503 ACCOUNT_EMAIL_SEND_FAILED` |
| §2.7 `Bearer mock:unverified-ratelimit` | `429 COMMON_RATE_LIMITED` |
| §2.10 `PATCH { "displayCurrency": "XXX" }` | `422 ACCOUNT_SETTINGS_INVALID` + `ACCOUNT_SETTINGS_ENUM_INVALID` |
| §2.12 `age = 15` | `422 ACCOUNT_PROFILE_INVALID` + `ACCOUNT_PROFILE_AGE_OUT_OF_RANGE` |
| §2.12 `usualBudgetVnd = 0` | `422 ACCOUNT_PROFILE_INVALID` + `ACCOUNT_PROFILE_BUDGET_NOT_POSITIVE` |
| §2.12 `travelStyle = "luxury"` | `422 ACCOUNT_PROFILE_INVALID` + `ACCOUNT_PROFILE_ENUM_INVALID` |
| §2.12 `interests = []` | `422 ACCOUNT_PROFILE_INVALID` + `ACCOUNT_PROFILE_LIST_EMPTY` |
| §2.13 `Bearer mock:owner-shared` | `tripsToTransfer = 2`, `sharedTripsToDelete = 1`, `ownTripsToDelete = 3` |
| §2.14 `Bearer mock:delete-flaky` | Lần đầu `503 COMMON_SERVICE_UNAVAILABLE`, lần sau `200` |
| §2.15 `platform = "ios"` | `422 ACCOUNT_DEVICE_INVALID` |
| §2.17 `Bearer mock:fx-down` | `503 SETTINGS_EXCHANGE_RATES_UNAVAILABLE` |

**Ca kiểm contract:** mỗi mã thành công và mỗi mã lỗi ở mục 2 có ít nhất một dòng trên. Còn thiếu một mã: `409 AUTH_USE_ORIGINAL_SIGN_IN_METHOD`, chờ OQ-03.

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.5-draft | 22/12/2026 | Khớp backend staging (Sang chốt 22/12/2026): đăng ký và đăng nhập email, Google gọi thẳng Firebase rồi `POST /account/me` (bỏ đề xuất xác thực qua Backend, journal mục 47, 48); `POST /account/sessions` chỉ cho số điện thoại; máy nhận đẩy chuyển sang `/notification/devices/{deviceId}`; thêm bảng đối chiếu gồm số điện thoại, email liên hệ, `PATCH /account/me`. Cài đặt chung, xem trước khi xoá, tỷ giá ghi `[chưa có trên staging]`. Shape theo `account-api.md` v1.2 | Không. Theo contract đã ký trên staging |
| v0.1-draft | 15/12/2026 | Bản nháp đầu, từ PRD v0.7 nhóm A. Đăng ký, đăng nhập qua Backend (journal mục 47, 48) | — |
| v0.2-draft | 15/12/2026 | Viết lại theo `_TEMPLATE.md` bản đầu (journal mục 49). Không đổi hình dạng API | — |
| v0.3-draft | 15/12/2026 | Viết lại theo `_TEMPLATE.md` bản `_conventions.md` làm gốc (journal mục 50): mọi endpoint viết đủ, có mục đích, đường dẫn đầy đủ, JSON mẫu request và response đủ envelope, quy tắc viết thành câu có lý do, bảng lỗi có cột "App làm gì"; thêm §1.2 quy ước áp dụng, §1.3 thuật ngữ, §3.6 lỗi theo trường; §4 ghi đủ hai câu thông báo cho mọi mã, kể cả mã chung. Không đổi hình dạng API. Câu `ACCOUNT_PROFILE_AGE_OUT_OF_RANGE` theo AC-TK-07.2 ("Tuổi không hợp lệ."), khác GĐ1 ("Tuổi chưa hợp lệ.") | — |
| v0.4-draft | 17/12/2026 | Thêm `displayName`: bắt buộc ở §2.2, thêm vào `Account` (§3.1) nên §2.3, §2.5, §2.6 trả thêm field này, §2.5 lấy từ token Google; thêm mã lỗi `ACCOUNT_DISPLAY_NAME_REQUIRED`, `ACCOUNT_DISPLAY_NAME_TOO_LONG` và mock tương ứng. Theo phiếu `docs/progress/cr-drafts/CR-NHAP-ten-hien-thi-dang-ky.md` và PRD v0.8 (AC-TK-01.6, 01.7, 02.5; OQ-28, OQ-29). Đổi hình dạng API: request §2.2 thêm field bắt buộc, `Account` thêm field. Hai câu hỏi mở: OQ-28, OQ-29 | — (cấp khi chuyển sang `specs/`) |
| v0.1-draft | 17/12/2026 | Nhóm E: thêm `Account.username`, `Account.avatar` (chỉ đọc), `Settings.autoTranslatePosts`, trạng thái quyền thông báo của máy ([profile.md](profile.md), [feed.md](feed.md), [notification.md](notification.md) §2.5) | Chưa. Additive |
