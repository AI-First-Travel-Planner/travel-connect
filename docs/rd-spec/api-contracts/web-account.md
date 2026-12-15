---
version: v0.2-draft
status: draft
provider: afp-backend
consumers: [web]
source: PRD v0.7 · FR-TK-03, 04, 08
calls_ai: no
---
# web-account.md — Trang web mở từ liên kết email (nhóm A)

> Contract cho ba trang web mà người dùng mở từ email hoặc từ một đường dẫn công khai: xác minh email, đặt mật khẩu mới, xoá tài khoản không cần app. Trang do module `web` của Backend phục vụ và chạy được trên máy không cài app. **App không gọi file này.** Các endpoint app gọi nằm ở [account.md](account.md).
> Quy ước gốc: [`_conventions.md`](../../../specs/afp-ecosystem/api-contracts/_conventions.md) v0.1. Quy ước chung của bộ nháp: [README.md](README.md) §1. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> Kế thừa contract GĐ1 `specs/afp-ecosystem/api-contracts/account-api.md` §2.10 (trang web) và thay `web-account-deletion.md` v0.2. Mỗi mục có dòng "Khác GĐ1"; tổng hợp ở README §3.
> Contract này **không gọi AI**.

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| Trang | FR | Việc người dùng làm | Phần máy chủ làm | Ghi chú |
|---|---|---|---|---|
| WB-01 Xác minh email | FR-TK-03 | Mở liên kết trong email xác minh | Kiểm liên kết, đổi tài khoản sang `verified` | Email xác minh do [account.md](account.md) §2.2 và §2.7 gửi |
| WB-02 Đặt mật khẩu mới | FR-TK-04 | Mở liên kết trong email đặt lại, nhập mật khẩu mới hai lần | Kiểm liên kết và mật khẩu, đổi mật khẩu, thu hồi phiên cũ | Email đặt lại do [account.md](account.md) §2.8 gửi |
| WB-03 Xoá tài khoản không cần app | FR-TK-08 | Nhập email, rồi mở liên kết xác nhận trong email và bấm xoá | Gửi liên kết, kiểm liên kết, xoá tài khoản | Đường dẫn công khai của WB-03 là đường dẫn khai ở Google Play (NFR-05) |

Các màn web tương ứng trong prototype: RD-74e, RD-74g, RD-74h (xoá trên web), RD-72i (đã đặt mật khẩu mới).

**AC không cần endpoint riêng:** phần "xoá như trong app" của AC-TK-08.5 dùng chung quy trình xoá của [account.md](account.md) §2.14, không viết lại ở đây.

### 1.2 Quy ước áp dụng cho file này

- **Hai loại đường dẫn.** Trang HTML nằm dưới `/web/...` và trả HTML cho trình duyệt. Endpoint JSON nằm dưới `/api/web/v1/...` (surface `web`, `_conventions.md` §2) và trả envelope JSON. Trang HTML tự gọi endpoint JSON khi cần.
- **Envelope** của endpoint JSON: thành công `{ "success": true, "data": … }`, lỗi `{ "success": false, "error": { "code", "messageVi", "messageEn", "details": { "correlationId" } } }` (`_conventions.md` §3). Trang HTML hiện lỗi thành chữ trên trang, không hiện JSON.
- **Header** (`_conventions.md` §5), áp cho endpoint JSON:

| Header | Khi nào gửi | Ghi chú |
|---|---|---|
| `Authorization` | **Không bao giờ.** Người mở liên kết không đăng nhập | Mã trong liên kết là bằng chứng quyền |
| `X-Correlation-Id` | Mọi lời gọi | Trang sinh UUIDv7; thiếu thì máy chủ sinh. Trả lại trong header và `error.details.correlationId` |
| `Accept-Language` | Không bắt buộc | Trang chỉ có tiếng Việt |
| `Idempotency-Key` | Mọi POST của endpoint JSON | Trang sinh UUIDv7 mỗi lần người dùng bấm; gọi lại giữ nguyên key |

- **Quy tắc bảo mật cho mọi trang trong file này** `[derived]`, vì mã nằm trong đường dẫn:
  1. Trang đặt `Referrer-Policy: no-referrer` để mã trong đường dẫn không lộ sang bên thứ ba qua tiêu đề Referer.
  2. Trang không nạp tài nguyên từ bên thứ ba (phông, script, ảnh theo dõi), vì tài nguyên đó sẽ thấy đường dẫn.
  3. Trang và endpoint đặt `Cache-Control: no-store`.
  4. Backend và các lớp phía trước (cân bằng tải, CDN) không ghi log phần query `?token=…`, và không ghi log mã trong body.
  5. Form của trang có mã chống CSRF (dùng cho POST từ trang HTML).
- **Kiểu dữ liệu** (`_conventions.md` §4): thời điểm là ISO 8601 UTC; field camelCase.

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Liên kết email | Đường dẫn có một mã dùng một lần, gửi tới email của người dùng để làm một việc: xác minh email, đặt lại mật khẩu, hoặc xác nhận xoá tài khoản |
| Mã liên kết | Chuỗi ngẫu nhiên ≥ 128 bit trong liên kết. Backend chỉ lưu dấu băm, không lưu mã thô |
| Còn hạn, Đã dùng, Hết hạn | Ba trạng thái của một liên kết email (PRD Mục 5) |
| Bị thay thế | Liên kết cũ mất hiệu lực vì Backend đã gửi liên kết mới cùng loại cho cùng tài khoản. Với người mở liên kết, trạng thái này hiển thị giống Hết hạn |
| Email che bớt | Email hiển thị trên trang, giữ hai ký tự đầu phần trước `@`, phần còn lại thay bằng `•••`, ví dụ `an•••@example.com`. Cách che `[derived]` |

### 1.4 Vòng đời liên kết email

Theo PRD Mục 5: Còn hạn sang Đã dùng hoặc sang Hết hạn; Đã dùng và Hết hạn không quay lại Còn hạn.

| Từ | Sang | Do việc gì |
|---|---|---|
| Còn hạn | Đã dùng | Người dùng hoàn tất việc: xác minh xong, đặt mật khẩu xong, hoặc xoá xong |
| Còn hạn | Hết hạn | Quá thời hạn. Thời hạn liên kết xác minh và đặt lại `[chờ xác nhận — OQ-04]`; liên kết xoá tài khoản 24 giờ (AC-TK-08.4) |
| Còn hạn | Bị thay thế | Backend gửi liên kết mới cùng loại cho cùng tài khoản |

## 2. Trang và endpoint

### 2.1 `GET /web/verify-email?token=…` — trang xác minh email (WB-01)

- **Mục đích:** người vừa đăng ký bằng email mở liên kết trong email để xác nhận email là của mình. Mở liên kết hợp lệ là đủ, không cần bấm thêm. Khi xong, dòng nhắc xác minh trong app tự mất ở lần app hỏi tài khoản kế tiếp.
- **Phủ:** AC-TK-03.3, 03.4, 03.5 · R-02.1.
- **Màn gọi và luồng:** người dùng bấm liên kết trong email xác minh. Email được gửi lúc đăng ký ([account.md](account.md) §2.2) hoặc khi bấm "Gửi lại email" ([account.md](account.md) §2.7). Trang mở trong trình duyệt, kể cả máy không có app.
- **Auth:** không đăng nhập; mã liên kết là bằng chứng.
- **Header:** không có header bắt buộc riêng.
- **HTTP:** trả HTML. `200` cho hai trường hợp thành công (vừa xác minh, đã xác minh trước), `410` cho liên kết không còn hiệu lực.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| query | `token` | string | ✔ | Mã liên kết, ≥ 128 bit | nhạy cảm | Không ghi log (mục 1.2) |

- **Response:** trang HTML, nội dung theo bảng dưới.

| Tình huống | Trang hiện | Dữ liệu thay đổi |
|---|---|---|
| Liên kết còn hạn | "Email `an•••@example.com` đã được xác minh. Bạn có thể quay lại ứng dụng." | Tài khoản từ `unverified` sang `verified`; liên kết sang Đã dùng. App thấy ở lần gọi `GET /account/me` kế tiếp (AC-TK-03.3) |
| Email đã xác minh rồi (liên kết đã dùng, hoặc tài khoản đã `verified` bằng đường khác) | "Email này đã được xác minh trước đó." | Không đổi (AC-TK-03.4) |
| Liên kết hết hạn, hoặc bị thay thế | "Liên kết không còn hiệu lực." kèm hướng dẫn: mở ứng dụng và bấm "Gửi lại email" ở dòng nhắc xác minh | Không đổi. Thời hạn `[chờ xác nhận — OQ-04]` |
| Mã không tồn tại hoặc sai | Giống dòng "Liên kết không còn hiệu lực" | Không đổi. Hiện giống hệt để không cho dò mã hợp lệ |

- **Quy tắc nghiệp vụ:**
  1. Backend tra dấu băm của `token`. Không thấy thì trả trang "không còn hiệu lực".
  2. Liên kết còn hạn thì Backend đổi tài khoản sang `verified` và đánh dấu liên kết Đã dùng trong một giao dịch, để không có trường hợp tài khoản đã xác minh mà liên kết vẫn còn dùng được.
  3. Liên kết đã dùng mà tài khoản vẫn `verified` thì hiện câu "đã xác minh trước đó" thay vì báo lỗi, vì người dùng chỉ bấm lại liên kết cũ.
  4. Trang này đổi dữ liệu ngay khi mở bằng GET, đúng AC-TK-03.3 (mở liên kết là xong). Rủi ro: công cụ quét email tự mở liên kết cũng làm tài khoản thành `verified`. Hậu quả nhỏ, vì liên kết chỉ xác minh, không cấp quyền gì thêm. Muốn chặn thì đổi sang trang có nút "Xác minh" `[chờ xác nhận — cần đổi AC-TK-03.3]`.
  - Trạng thái thay đổi: `Account.emailVerification` ([account.md](account.md) §3.5).
  - Tác dụng phụ: không gửi email nào.
- **Lỗi:** trang web không dùng mã lỗi; các tình huống ở bảng trên là toàn bộ kết quả. Lỗi máy chủ hiện "Có lỗi xảy ra, vui lòng thử lại." với HTTP `500`, và liên kết vẫn dùng được khi thử lại.
- **Gọi lại và đồng thời:** mở lại cùng liên kết cho kết quả "đã xác minh trước đó". Hai lần mở cùng lúc chỉ có một lần đổi trạng thái.
- **Dữ liệu và quyền riêng tư:** trang hiện email che bớt, không hiện email đầy đủ. Không ghi log `token`, không ghi log email.
- **Khác GĐ1:** GĐ1 không có liên kết xác minh cho tài khoản Google vì Google là `not_required`. Nay tài khoản Google là `verified` ngay từ lúc tạo, nên vẫn không có liên kết xác minh cho Google.
- **Câu hỏi mở:** thời hạn liên kết `[chờ xác nhận — OQ-04]`.

### 2.2 `GET` và `POST /web/reset-password` — trang đặt mật khẩu mới (WB-02)

- **Mục đích:** người quên mật khẩu mở liên kết trong email đặt lại, nhập mật khẩu mới hai lần để đặt. Đặt xong thì mọi phiên đăng nhập cũ đều bị đóng, để người đã biết mật khẩu cũ không còn vào được.
- **Phủ:** AC-TK-04.3, 04.4, 04.5, 04.6 · R-02.2, R-02.3.
- **Màn gọi và luồng:** người dùng gửi email ở app ([account.md](account.md) §2.8), nhận email, bấm liên kết, mở trang trong trình duyệt. Xong thì quay lại app và đăng nhập bằng mật khẩu mới.
- **Auth:** không đăng nhập; mã liên kết là bằng chứng.
- **Header:** `POST` có mã chống CSRF trong form. Không cần `Idempotency-Key`, vì đây là form của chính trang, không phải API cho app.

**`GET /web/reset-password?token=…`** trả trang có hai ô mật khẩu, nếu liên kết còn hạn. Mở trang **không** làm liên kết thành Đã dùng, để người dùng nhập sai vẫn thử lại được.

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| query | `token` | string | ✔ | Mã liên kết, ≥ 128 bit | nhạy cảm | Không ghi log |

**`POST /web/reset-password`** là form của trang. Body là `application/x-www-form-urlencoded`.

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `token` | string | ✔ | Mã liên kết | nhạy cảm | Trang giữ trong trường ẩn của form, để lúc gửi mã không còn nằm trong đường dẫn |
| body | `password` | string | ✔ | 8–128 ký tự | nhạy cảm | Mật khẩu mới |
| body | `passwordConfirm` | string | ✔ | Bằng `password` | nhạy cảm | Nhập lại để tránh gõ nhầm |
| body | `csrfToken` | string | ✔ | Do trang cấp | thường | Mã chống CSRF |

- **Response:** trang HTML, nội dung theo bảng dưới.

| Tình huống | Trang hiện | HTTP | Dữ liệu thay đổi |
|---|---|---|---|
| Mật khẩu dưới 8 ký tự | "Mật khẩu cần tối thiểu 8 ký tự." tại ô mật khẩu | 422 | Không đổi (AC-TK-04.3) |
| Hai ô không khớp | Báo lỗi tại ô nhập lại. Câu chữ `[chờ xác nhận — PRD chưa có]` | 422 | Không đổi (AC-TK-04.3) |
| Liên kết đã dùng, hết hạn, bị thay thế, hoặc mã sai | "Liên kết không còn hiệu lực." và "Liên kết đặt lại mật khẩu đã hết hạn hoặc đã được dùng. Mở ứng dụng, chọn "Quên mật khẩu?" để nhận liên kết mới." (AC-TK-04.4) | 410 | Không đổi |
| Hợp lệ | "Đã đặt mật khẩu mới", mời quay lại ứng dụng để đăng nhập | 200 | Xem bước 3 bên dưới |

- **Quy tắc nghiệp vụ:**
  1. Backend kiểm theo thứ tự: liên kết còn hạn trước, mật khẩu sau. Liên kết không hợp lệ thì không báo lỗi mật khẩu, để người không có liên kết không dò được quy tắc.
  2. Mật khẩu sai quy tắc thì trang hiện lại ở trạng thái lỗi, các ô mật khẩu để trống, liên kết vẫn Còn hạn.
  3. Mật khẩu hợp lệ thì Backend làm đủ các việc sau trong một thao tác: đặt mật khẩu mới qua Firebase Admin; đánh dấu liên kết Đã dùng; thu hồi mọi phiên của tài khoản, nên token cũ nhận `401 AUTH_SESSION_REVOKED` (AC-TK-04.5 `[derived]`); xoá bộ đếm khoá 15 phút của email, vì người dùng đã chứng minh quyền bằng email.
  4. Backend không tự lưu mật khẩu; chỉ chuyển cho Firebase.
  - Trạng thái thay đổi: mật khẩu của danh tính; liên kết sang Đã dùng.
  - Tác dụng phụ: không gửi email báo đổi mật khẩu `[chờ xác nhận — PRD chưa có]`.
  - Nguyên tử: Firebase lỗi thì Backend giữ liên kết Còn hạn và trả `503`, để người dùng thử lại.
- **Lỗi:**

| Tình huống | HTTP | Trang hiện |
|---|---|---|
| Mật khẩu sai quy tắc | 422 | Lỗi tại ô, như bảng trên |
| Liên kết không hợp lệ | 410 | "Liên kết không còn hiệu lực." |
| Firebase hoặc máy chủ lỗi | 503 | "Dịch vụ tạm thời gián đoạn, vui lòng thử lại." Liên kết vẫn dùng được |
| Gửi quá nhiều lần | 429 | "Bạn thao tác quá nhanh, vui lòng thử lại sau." Ngưỡng `[chờ xác nhận — OQ-12]` |

- **Gọi lại và đồng thời:** gửi lại form sau khi đã đặt xong thì liên kết là Đã dùng, nên nhận trang "không còn hiệu lực". Hai form gửi cùng lúc chỉ có một lần đặt thành công.
- **Dữ liệu và quyền riêng tư:** không ghi log `token`, `password`, `passwordConfirm`. Mật khẩu chỉ đi qua HTTPS và được chuyển cho Firebase.
- **Khác GĐ1:** GĐ1 ghi trang này ở `account-api.md` §2.10 nhưng không mô tả thu hồi phiên. Nay đặt mật khẩu xong thì thu hồi mọi phiên (AC-TK-04.5) và xoá khoá 15 phút.
- **Câu hỏi mở:** thời hạn liên kết `[chờ xác nhận — OQ-04]`; giới hạn tần suất `[chờ xác nhận — OQ-12]`.

### 2.3 `POST /api/web/v1/account/deletion-requests` — xin xoá tài khoản qua web

- **Mục đích:** người không mở được app (hoặc đã gỡ app) vào trang công khai WB-03, nhập email để xin xoá tài khoản. Google Play yêu cầu có lối xoá tài khoản ngoài app, và lối này không được để lộ email nào đã đăng ký. Vì vậy endpoint luôn trả cùng một kết quả cho mọi email đúng định dạng.
- **Phủ:** AC-TK-08.4 · BR-03 · NFR-05.
- **Màn gọi và luồng:** người dùng mở trang công khai `GET /web/delete-account` (không có `token`), trang hiện ô email. Bấm gửi thì trang gọi endpoint này, rồi hiện câu chung.
- **Auth:** không.
- **Header:** `Idempotency-Key` bắt buộc, vì endpoint gửi email. Trang sinh một lần mỗi lần mở form.
- **HTTP:** luôn `202` cho mọi email đúng định dạng (BR-03).
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `email` | string | ✔ | Định dạng email, ≤ 254 ký tự | PII | Backend chuẩn hoá: chữ thường, bỏ khoảng trắng hai đầu |

```json
{ "email": "an.nguyen@example.com" }
```

- **Response `202`:**

| Field | Kiểu | Null | Nghĩa của null | Nguồn | Mô tả |
|---|---|---|---|---|---|
| `accepted` | boolean | — | | máy chủ | Luôn `true` |

```json
{ "success": true, "data": { "accepted": true } }
```

  Trang hiện: "Nếu `<email>` có tài khoản, bạn sẽ nhận được email có liên kết xác nhận xoá trong vài phút. Liên kết dùng được trong 24 giờ."
- **Quy tắc nghiệp vụ:**
  1. Email sai định dạng thì trả `422`, không gửi gì.
  2. Email có tài khoản (cả tài khoản Google) thì Backend xếp vào hàng gửi một email có liên kết xác nhận xoá, dùng được **24 giờ** (AC-TK-08.4). Email có câu "Nếu không phải bạn, hãy bỏ qua email này, tài khoản vẫn giữ nguyên."
  3. Gửi yêu cầu mới cho cùng tài khoản thì liên kết cũ chuyển sang Bị thay thế.
  4. Email không có tài khoản thì không gửi gì, vẫn trả `202` với thời gian trả lời gần như nhau (email xếp hàng, không gửi trong lúc trả lời).
  5. Tài khoản đang bị quản trị viên khoá: `[chờ xác nhận — OQ-13]`. Google Play yêu cầu mọi người dùng có lối xoá, nên bản nháp đề xuất **vẫn gửi liên kết**.
  - Trạng thái thay đổi: tạo một liên kết email loại `account_deletion`. Chưa xoá gì.
  - Tác dụng phụ: email gửi qua hàng đợi; gửi lỗi thì Backend tự thử lại, không báo ra ngoài (báo ra sẽ lộ email nào có tài khoản).
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | Trang làm gì |
|---|---|---|---|
| `ACCOUNT_EMAIL_INVALID` | 422 | Email sai định dạng | Báo tại ô email |
| `COMMON_RATE_LIMITED` | 429 | Gửi quá nhiều lần theo email hoặc địa chỉ IP (`[chờ xác nhận — OQ-12]`) | Báo thử lại sau, chờ theo `Retry-After` |
| `COMMON_IDEMPOTENCY_KEY_REQUIRED` | 400 | Thiếu key | Lỗi của trang; không xảy ra nếu trang làm đúng |

  Endpoint này không có `404`, `409`, `503`. Đây là chỗ khác GĐ1: GĐ1 trả `404` cho email không có tài khoản.
- **Gọi lại và đồng thời:** gọi lại cùng key thì nhận lại `202` cũ, không gửi email lần hai. Hai yêu cầu khác key cho cùng tài khoản thì chỉ liên kết sau cùng còn dùng được.
- **Dữ liệu và quyền riêng tư:** không ghi log `email`. `email` được gửi cho dịch vụ gửi email `[chờ xác nhận — OQ-14]`.
- **Khác GĐ1:** thay `POST /deletion-requests` của GĐ1. GĐ1 trả `202` kèm `requestId` và gửi mã 6 chữ số, trả `404` khi email không có tài khoản, và đội vận hành xoá thủ công trong 7 ngày. Nay luôn trả `202 { accepted: true }`, gửi liên kết 24 giờ, và xoá ngay khi người dùng xác nhận. Breaking (README §3).

### 2.4 `GET /web/delete-account?token=…` và `POST /api/web/v1/account/deletion-confirmations` — xác nhận xoá

- **Mục đích:** người dùng mở liên kết trong email xác nhận xoá, thấy nút "Xoá tài khoản", bấm để xoá. Việc xoá chỉ xảy ra khi bấm nút, không xảy ra khi mở liên kết, để công cụ quét email không xoá nhầm tài khoản.
- **Phủ:** AC-TK-08.5 · BR-04 · NFR-15.
- **Màn gọi và luồng:** liên kết trong email mở `GET /web/delete-account?token=…`. Có `token` thì trang hiện nút "Xoá tài khoản" (khác trang xin xoá ở mục 2.3, không có `token`). Bấm nút thì trang gọi `POST` của mục này.
- **Auth:** không đăng nhập; mã liên kết là bằng chứng.
- **Header:** `Idempotency-Key` bắt buộc cho `POST`.

**`GET /web/delete-account?token=…`** trả trang xác nhận nếu liên kết còn hạn: nói rõ việc xoá không hoàn tác được, kèm nút "Xoá tài khoản". Liên kết không hợp lệ thì trả trang "Liên kết không còn hiệu lực" với HTTP `410`. Mở trang không làm liên kết thành Đã dùng.

**`POST /api/web/v1/account/deletion-confirmations`:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `token` | string | ✔ | Mã liên kết, ≥ 128 bit | nhạy cảm | Không ghi log |

```json
{ "token": "k7Hq2vN9xL0aPzR4mWc8TdYb3Ue6JgSf" }
```

- **Response `200`:** đã xoá xong.

| Field | Kiểu | Null | Nghĩa của null | Nguồn | Mô tả |
|---|---|---|---|---|---|
| `deletedAt` | ISO UTC | — | | máy chủ | Lúc xoá xong |

```json
{ "success": true, "data": { "deletedAt": "2026-12-15T10:00:00Z" } }
```

  Trang hiện "Đã xoá tài khoản" kèm "Tài khoản và dữ liệu của bạn đã được xoá. Bản sao lưu sẽ được xoá trong tối đa 30 ngày." (NFR-15).
- **Quy tắc nghiệp vụ:**
  1. Backend tra dấu băm của `token`. Liên kết không còn hạn, đã dùng, bị thay thế hoặc không có thì trả `410`.
  2. Liên kết hợp lệ thì Backend xoá đúng như trong app: các bước 1–7 ở [account.md](account.md) §2.14, kể cả chuyển chuyến cho Người sửa vào sớm nhất.
  3. Mọi phiên đăng nhập của tài khoản trên mọi máy bị thu hồi, vì danh tính đã bị xoá.
  4. Liên kết sang Đã dùng khi các bước xoá hoàn tất. Hỏng giữa chừng thì trả `503`, liên kết vẫn Còn hạn, gọi lại cùng key thì Backend chạy tiếp từ bước dở.
  - Trạng thái thay đổi: `Account` sang không còn ([account.md](account.md) §3.5).
  - Tác dụng phụ: không gửi email xác nhận sau khi xoá `[chờ xác nhận — PRD chưa có]`.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | Trang làm gì |
|---|---|---|---|
| `ACCOUNT_DELETION_LINK_INVALID` | 410 | Liên kết hết hạn, đã dùng, bị thay thế hoặc không có | Hiện "Liên kết không còn hiệu lực", mời xin xoá lại ở trang công khai |
| `COMMON_SERVICE_UNAVAILABLE` | 503 | Một bước xoá hỏng giữa chừng | Báo thử lại, giữ nút; gọi lại cùng key |
| `COMMON_RATE_LIMITED` | 429 | Gửi quá nhiều lần (`[chờ xác nhận — OQ-12]`) | Báo thử lại sau |
| `COMMON_IDEMPOTENCY_KEY_REQUIRED` | 400 | Thiếu key | Lỗi của trang |

- **Gọi lại và đồng thời:** gọi lại cùng key thì nhận lại `200` cũ. Gọi lại khác key sau khi đã xoá xong thì liên kết là Đã dùng, nhận `410`.
- **Dữ liệu và quyền riêng tư:** bảng lưu trữ và xoá ở [account.md](account.md) §3.7. Không ghi log `token`.
- **Khác GĐ1:** thay bước nhập mã của GĐ1 (`POST /deletion-requests/{requestId}/verification`). GĐ1 chỉ ghi nhận yêu cầu, đội vận hành xoá thủ công trong tối đa 7 ngày rồi báo email. Nay xoá ngay khi bấm nút. Bỏ năm mã lỗi của GĐ1 (mục 4). Breaking (README §3).
- **Câu hỏi mở:** tài khoản bị khoá có xoá được không `[chờ xác nhận — OQ-13]`, cùng câu với mục 2.3 bước 5.

## 3. Mô hình dữ liệu

### 3.1 Liên kết email (lưu ở Backend, không trả ra ngoài)

| Field | Kiểu | Null | Nghĩa của null | Ràng buộc | Phân loại | Nguồn | Mô tả |
|---|---|---|---|---|---|---|---|
| `type` | enum | — | | `email_verification` · `password_reset` · `account_deletion` | thường | máy chủ | Việc liên kết dùng để làm |
| `accountId` | UUIDv7 | — | | | thường | máy chủ | Tài khoản được tác động |
| `tokenHash` | string | — | | Dấu băm của mã ≥ 128 bit | nhạy cảm | máy chủ tính | Không lưu mã thô |
| `expiresAt` | ISO UTC | — | | | thường | máy chủ | Xác minh và đặt lại: `[chờ xác nhận — OQ-04]`. Xoá: lúc tạo + 24 giờ |
| `usedAt` | ISO UTC | ✔ | Chưa dùng | | thường | máy chủ | Lúc hoàn tất việc |
| `supersededAt` | ISO UTC | ✔ | Chưa bị thay thế | | thường | máy chủ | Lúc có liên kết mới cùng loại |

### 3.2 Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Liên kết email (dấu băm mã) | nhạy cảm | Cơ sở dữ liệu Backend | `[chờ xác nhận — OQ-10]` | Xoá cùng tài khoản |
| Email nhập ở form xin xoá | PII | Chỉ trong lời gọi; không lưu khi email không có tài khoản | Không lưu | Không áp dụng |
| Thư đã gửi (địa chỉ nhận) | PII | Dịch vụ gửi email | `[chờ xác nhận — OQ-14]` | Theo chính sách của dịch vụ |
| Nhật ký xoá | thường | Backend; chỉ dấu băm mã tài khoản và thời điểm | `[chờ xác nhận — OQ-10]` | Giữ theo nhật ký |

## 4. Mã lỗi

Mọi mã file này dùng. Mã GĐ1 giữ nguyên nghĩa. Bỏ năm mã GĐ1 vì không còn mã 6 chữ số và không còn đội vận hành xoá thủ công: `ACCOUNT_DELETION_EMAIL_NOT_FOUND`, `ACCOUNT_DELETION_REQUEST_NOT_FOUND`, `ACCOUNT_DELETION_CODE_INVALID`, `ACCOUNT_DELETION_CODE_EXPIRED`, `ACCOUNT_DELETION_TOO_MANY_ATTEMPTS`. Hai trang HTML ở mục 2.1 và 2.2 không dùng mã lỗi mà hiện chữ trên trang.

| Code | HTTP | messageVi | messageEn | Khi nào | Trang làm gì |
|---|---|---|---|---|---|
| `ACCOUNT_DELETION_LINK_INVALID` | 410 | Liên kết không còn hiệu lực. Vui lòng gửi lại yêu cầu xoá. | This link is no longer valid. Please submit a new deletion request. | §2.4 liên kết không hợp lệ | Mời xin xoá lại ở trang công khai |
| `ACCOUNT_EMAIL_INVALID` | 422 | Email không đúng định dạng. | Invalid email format. | §2.3 email sai | Báo tại ô email |
| `COMMON_IDEMPOTENCY_KEY_REQUIRED` | 400 | Thiếu mã chống gửi trùng. | Idempotency-Key header is required. | Thiếu key | Lỗi của trang |
| `COMMON_RATE_LIMITED` | 429 | Bạn thao tác quá nhanh, vui lòng thử lại sau. | Too many requests, please retry later. | Quá giới hạn tần suất | Chờ theo `Retry-After` |
| `COMMON_INTERNAL_ERROR` | 500 | Có lỗi xảy ra, vui lòng thử lại. | Something went wrong, please retry. | Máy chủ lỗi | Hiện trạng thái lỗi có nút thử lại |
| `COMMON_SERVICE_UNAVAILABLE` | 503 | Dịch vụ tạm thời gián đoạn, vui lòng thử lại. | Service temporarily unavailable. | Một bước hỏng giữa chừng | Giữ nút, gọi lại cùng key |

## 5. Mock

Môi trường thử bật mock theo ADR-E07. Giá trị mock chỉ có ở môi trường thử; production từ chối.

| Đầu vào | Kết quả |
|---|---|
| §2.1 `token = "mock:valid"` | Trang "đã xác minh" |
| §2.1 `token = "mock:used"` | Trang "đã xác minh trước đó" |
| §2.1 token khác | Trang "không còn hiệu lực", HTTP `410` |
| §2.2 `token = "mock:valid"`, mật khẩu hợp lệ | Trang "Đã đặt mật khẩu mới", `200` |
| §2.2 mật khẩu 5 ký tự | Lỗi tại ô, `422` |
| §2.2 `passwordConfirm` khác `password` | Lỗi tại ô nhập lại, `422` |
| §2.2 `token = "mock:expired"` | Trang "không còn hiệu lực", `410` |
| §2.3 mọi email đúng định dạng | `202 { accepted: true }` |
| §2.3 `email = "bad"` | `422 ACCOUNT_EMAIL_INVALID` |
| §2.3 `email = "ratelimit@example.com"` | `429 COMMON_RATE_LIMITED`, `Retry-After: 60` |
| §2.3 thiếu `Idempotency-Key` | `400 COMMON_IDEMPOTENCY_KEY_REQUIRED` |
| §2.4 `token = "mock:valid"` | `200` với `deletedAt` |
| §2.4 `token = "mock:flaky"` | Lần đầu `503 COMMON_SERVICE_UNAVAILABLE`, lần sau cùng key `200` |
| §2.4 token khác | `410 ACCOUNT_DELETION_LINK_INVALID` |

**Ca kiểm contract:** mỗi mã thành công và mã lỗi ở mục 2 có ít nhất một dòng trên.

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.1-draft | 15/12/2026 | Bản nháp đầu, từ PRD v0.7 nhóm A. Xoá trên web đổi từ mã 6 số sang liên kết 24 giờ, luôn trả cùng một kết quả (BR-03) | — |
| v0.2-draft | 16/12/2026 | Viết lại theo `_TEMPLATE.md` bản `_conventions.md` làm gốc (journal mục 50): thêm mục đích, quy ước áp dụng, thuật ngữ, vòng đời liên kết, bảng request và response có cột Mô tả, quy tắc viết thành câu có lý do, quy tắc bảo mật cho liên kết, bảng lưu trữ, mã lỗi đủ hai câu, mock. Không đổi hình dạng API. Thêm `[derived]`: GET đặt mật khẩu và GET xoá không tiêu thụ liên kết, việc xoá chỉ xảy ra khi bấm nút; cách che email | — |
