# API contract nháp — RD (travel-connect)

> **Trạng thái: nháp đề xuất cho Backend**, chưa `signed`. Nguồn: [PRD.md](../PRD.md) v0.8 (88 FR), [USERFLOW.md](../USERFLOW.md), [FEATURE-LIST.md](../FEATURE-LIST.md) v1.5.
> App là CONSUMER, `afp-backend` là PROVIDER. Bản chính thức nằm ở `specs/afp-ecosystem/api-contracts/` (chỉ đọc ở repo này). Backend duyệt bản nháp này thì chuyển sang đó qua PR của repo spec, cùng dòng `registry.md` và `CASC-E`.
> Viết theo từng nhóm như PRD, mỗi nhóm dừng chờ Sang duyệt. Đã viết: **khung chung + nhóm A + nhóm B + nhóm C + nhóm D + dịch vụ ảnh `media.md` + nhóm E** (Khám phá và cộng đồng, 13 file; nhóm D, `media.md` và nhóm E chờ duyệt).
> Khuôn viết từng file và từng endpoint: [_TEMPLATE.md](_TEMPLATE.md).
> **Khớp backend staging (Sang chốt 22/12/2026):** endpoint nào staging đã có thì nháp theo đúng đường dẫn, request, response của staging. Nguồn: OpenAPI `GET {API_BASE_URL}/v3/api-docs`, cùng contract đã ký ở `specs/afp-ecosystem/api-contracts/` (mã HTTP và mã lỗi lấy theo contract đã ký, vì OpenAPI ghi `200` cho mọi lần gọi). Phần nháp có mà staging chưa có thì giữ lại, ghi `[chưa có trên staging]`, đặt tên theo quy ước staging. Bảng đối chiếu: §1.7.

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
| Danh sách | Mọi danh sách nhận `limit`, `offset` và trả `pagination {limit, offset, total}`, kể cả danh sách cuộn vô tận (§1.5, theo staging) |
| Phiên bản | vX.Y; thêm field là minor, đổi nghĩa hoặc bỏ field là breaking, cần consumer ACK |
| Riêng tư | Không trả mật khẩu, token. Lời gọi AI chỉ gửi dữ liệu chuyến, không gửi email, tên. Contract nào gọi AI phải ghi rõ |

### 1.2 Xác thực — theo staging (`account-api.md` v1.2 đã ký)

Đề xuất cũ "email đi qua Backend, trả custom token" (journal mục 47, 15/12) **bỏ** để khớp staging (Sang chốt 22/12/2026). Staging làm như sau:

1. **Email và Google:** app gọi thẳng Firebase Authentication (đăng ký, đăng nhập, Google). Backend không nhận mật khẩu email.
2. **Số điện thoại:** đi qua Backend (`POST /account/phone-registrations`, `POST /account/sessions`, `POST /account/phone-password-resets`), Backend trả `customToken`, app gọi `signInWithCustomToken`. Prototype RD chưa có màn đăng nhập bằng số điện thoại.
3. Mọi lời gọi sau gửi **ID token Firebase** ở `Authorization: Bearer`. Backend kiểm chữ ký, `iss`, `aud`, `exp`, lấy tài khoản từ token, không lấy từ tham số client.
4. Có ID token mà chưa có tài khoản ⇒ mọi endpoint trả `403 ACCOUNT_NOT_REGISTERED`; app gọi `POST /account/me` (đồng ý điều khoản, `displayName`) để tạo tài khoản ([account.md](account.md) §2.5).
5. Làm mới token do SDK Firebase lo. Làm mới hỏng ⇒ phiên hết hạn ⇒ app mở RD-71f (AC-TK-05.3).
6. Khoá sau nhiều lần sai mật khẩu email do Firebase tự áp (mã `auth/too-many-requests`), không phải mức "5 lần, 15 phút" của AC-TK-05.1; Backend không đếm. Chỗ lệch này ghi ở §1.7.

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
| Sai mật khẩu email | Firebase tự khoá tạm, mức do Firebase đặt; Backend không đếm (§1.2) | Lỗi Firebase `auth/too-many-requests` ở phía app | AC-TK-05.1 (lệch, §1.7) |
| Đăng ký, quên mật khẩu, xoá trên web, gửi lại email xác minh | `[chờ xác nhận — OQ-12]` | `429 COMMON_RATE_LIMITED` + `Retry-After` | NFR-17 |
| Hạn mức AI theo ngày, loại lên lịch `[chưa có trên staging]` | Mức do quản trị đặt `[Sang chốt 17/12/2026 — CQ-B05]`; đặt lại 00:00 giờ Việt Nam | `429 PLANNER_QUOTA_EXCEEDED` | plan.md §2.1, §2.7 · R-00.3, NFR-17 |
| Hạn mức AI theo ngày, loại trợ lý | Mặc định đề xuất 30 câu mỗi ngày (R-00.3, chưa đo); quản trị đổi ở AD-08; đặt lại 00:00 giờ Việt Nam | `429 ASSISTANT_QUOTA_EXCEEDED` | assistant.md §2.2, §2.11 · R-00.3, NFR-17 |
| Hạn mức AI theo ngày, loại quét hoá đơn | Mặc định đề xuất 10 lượt mỗi ngày (R-00.3, chưa đo); quản trị đổi ở AD-08; đặt lại 00:00 giờ Việt Nam | `429 RECEIPT_QUOTA_EXCEEDED` | receipt.md §2.1, §2.3 · R-00.3, NFR-17 |
| Xin tải ảnh lên | Tạm 60 lượt mỗi giờ mỗi người `[chờ xác nhận — OQ-12]` | `429 COMMON_RATE_LIMITED` + `Retry-After` | media.md §1.2, §2.1 |
| Một lượt lên lịch chạy mỗi lúc **cho mỗi chuyến** (staging; R-03.1 muốn mỗi người, lệch §1.7) | 1 | `409 PLANNER_JOB_ALREADY_RUNNING` + `details.activeJobId` | plan.md §2.1 |
| Gửi tin nhắn | 30 tin mỗi phút mỗi người `[chờ xác nhận — CQ-E21]` | `429 CHAT_RATE_LIMITED` | chat.md §2.5 |
| Gọi @La Cà trong nhóm | Dùng lượt trợ lý của người gọi; một câu chạy mỗi nhóm một lúc | `429 ASSISTANT_QUOTA_EXCEEDED`, `409 CHAT_ASSISTANT_BUSY` | chat.md §2.5 · R-12.3 |
| Tìm tổng hợp | 60 lần mỗi phút | `429 COMMON_RATE_LIMITED` | search.md §2.2 |
| Ghim bản đồ khám phá | 60 lần mỗi phút | `429 COMMON_RATE_LIMITED` | discover-map.md §2.1 |
| Kiểm link nơi mới; gửi đóng góp | 20 lần kiểm mỗi giờ; 10 đóng góp mỗi ngày `[chờ xác nhận — CQ-E12]` | `429 COMMON_RATE_LIMITED`, `429 CONTRIBUTION_LIMIT_EXCEEDED` | place.md §2.8, §2.9 |
| Báo cáo | 20 mỗi ngày `[chờ xác nhận — CQ-E16]` `[chưa có trên staging]` | `429 COMMON_RATE_LIMITED` | safety.md §2.6 |
| Kiểm tên người dùng | 30 lần mỗi phút | `429 COMMON_RATE_LIMITED` | profile.md §2.3 |
| Vé nối thời gian thực | 20 mỗi phút | `429 COMMON_RATE_LIMITED` | realtime.md §2.1 |

### 1.5 Phân trang

Mọi danh sách dùng `pagination {limit, offset, total}` của `_conventions.md`, như staging đang trả (gồm cả bảng tin, bình luận, theo dõi, đánh giá, Đã lưu, thông báo). Mặc định `limit=20`; nhóm cộng đồng tối đa `50`, nhóm khác tối đa `100`; `offset=0`. Tham số sai ⇒ `422 COMMON_VALIDATION_FAILED`.

Đề xuất con trỏ `cursor`, `page {nextCursor, hasMore}` (CQ-E01) **bỏ** để khớp staging (Sang chốt 22/12/2026). App tự lọc dòng trùng theo `id` khi tải trang sau của danh sách đổi liên tục. Riêng tin nhắn (`chat.md`, `[chưa có trên staging]`) vẫn cần `before`, `since` theo thời điểm; đặt khi Backend làm chat.

### 1.6 Mock

Mỗi file có mục 5 Mock, theo cách của GĐ1: token giả `Bearer mock:<tên>` và giá trị đặc biệt trong body để gọi ra từng nhánh lỗi. App code bằng mock, không chờ Backend (rule 09).

### 1.7 Đối chiếu với backend staging (22/12/2026)

Nguồn: OpenAPI staging `/v3/api-docs` (89 route) và contract đã ký trong `specs/afp-ecosystem/api-contracts/` (`account-api.md` v1.2, `trip-api.md` v0.2, `itinerary-api.md` v0.11, `place-api.md` v0.1, `route-api.md` v0.2, `media-api.md` v0.1.1, `notification-api.md` v0.1, `community-api.md` v0.1.3). Mã trạng thái lấy theo contract đã ký, vì OpenAPI ghi `200` cho cả chỗ thật trả `201`, `202`. Luồng AI đã chạy thử thật (tạo chuyến, tạo lượt, hỏi trạng thái, xem phương án, chọn, xem lịch, xoá chuyến).

Mỗi file đã đối chiếu có bảng ở §2.0 (file nhóm A đến D) hoặc ghi **Staging:** ở từng endpoint (file nhóm E viết lại v0.2). Mức có trên staging xem cột Trạng thái ở §2. File chưa có endpoint nào trên staging (`assistant`, `collab`, `expense`, `receipt`, `ontrip`, `tour`, `feedback`, `chat`, `realtime`, `event`, `search`, `discover-map`, `checkin`) giữ nguyên nội dung, chỉ sửa phân trang và tên domain cho đúng khuôn.

**Chỗ lệch PRD hoặc quyết định trước.** Sang chốt 23/12/2026: mọi dòng dưới đây **theo staging** (xác thực, lịch trình và AI, cộng đồng, không App Links); PRD sửa theo, cột "PRD hoặc bản nháp trước" giữ làm vết.

| Chỗ | PRD hoặc bản nháp trước | Staging | Ở đâu |
|---|---|---|---|
| Khoá sau nhiều lần sai mật khẩu | AC-TK-05.1: Backend khoá theo luật riêng | Firebase tự khoá (`auth/too-many-requests`) | §1.2 · account.md §2.0 |
| Xác thực qua Backend | journal mục 47, 48 | Email, Google gọi thẳng Firebase; Backend chỉ số điện thoại | §1.2, §3 · account.md |
| Một lượt lên lịch | R-03.1: một lượt mỗi người | Một lượt mỗi chuyến | §1.4 · plan.md §2.0 |
| Phân trang | CQ-E01: con trỏ | Offset | §1.5 |
| Số lượt lưu | CQ-E17: tác giả không thấy | Trả `saveCount` | saved.md |
| Liên kết chia sẻ | CQ-D13: App Links | Trang web chờ, không App Links (rule 02) | share.md §2.5 |
| Phần được xem của chuyến chia sẻ | CQ-E08: `visibleParts` | Hai công tắc `showDates`, `showCost` | shared-trip.md §3 |
| Chép chuyến chia sẻ | CQ-E09: chép ngay | Hỏi ngày đi và ngân sách | shared-trip.md §2.3 |
| Độ dài bình luận | CQ-E03: 1.000 ký tự | 300 ký tự | feed.md §2.4 |
| Tên người dùng | CQ-E14: cho dấu chấm, danh sách giữ chỗ, đổi 30 ngày một lần | `a–z 0–9 _`, không giới hạn đổi | profile.md §1.2 |
| Xoá tài khoản với bài cộng đồng | Bài còn hiện "Người dùng đã xoá" | Xoá ngay hồ sơ, chia sẻ, bình luận, thích | profile.md §1.2 |
| Công tắc thông báo | Tắt `community` thì không ghi hộp | Chỉ không đẩy, hộp luôn ghi (CQ-NT-01) | notification.md §2.0 |
| Sửa lịch trình | Thao tác riêng, `version` từng hoạt động, hoàn tác | Một `PUT` cả lịch kèm `version` | itinerary.md §2.0 |
| Tối ưu | Job bất đồng bộ, áp dụng riêng | Đồng bộ, áp dụng qua `PUT …/activities` | optimize.md §2.0 |

## 2. Danh sách file

| Nhóm | File | Bề mặt | Trạng thái |
|---|---|---|---|
| A | [account.md](account.md) | app | Nháp, chờ duyệt · staging: một phần, §2.0 |
| A | [web-account.md](web-account.md) | web | Nháp, chờ duyệt · staging: chưa đối chiếu |
| A | [feedback.md](feedback.md) | app | Nháp, chờ duyệt · staging: chưa có |
| B | [trip.md](trip.md) | app | Nháp, chờ duyệt · staging: phần lớn, §2.0 |
| B | [plan.md](plan.md) | app | Nháp, chờ duyệt · staging: phần lớn, §2.0 |
| C | [itinerary.md](itinerary.md) | app | Nháp, chờ duyệt · staging: một phần, §2.0 |
| C | [optimize.md](optimize.md) | app | Nháp, chờ duyệt · staging: xem trước, §2.0 |
| C | [tour.md](tour.md) | app | Nháp, chờ duyệt · staging: chưa có |
| C | [assistant.md](assistant.md) | app | Nháp, chờ duyệt · staging: chưa có |
| D | [trip-manage.md](trip-manage.md) | app | Nháp, chờ duyệt · staging: danh sách, xoá; §2.0 |
| D | [collab.md](collab.md) | app | Nháp, chờ duyệt · staging: chưa có |
| D | [share.md](share.md) | app | Nháp, chờ duyệt · staging: có, v0.2 |
| D | [expense.md](expense.md) | app | Nháp, chờ duyệt · staging: chưa có |
| D | [receipt.md](receipt.md) | app | Nháp, chờ duyệt · staging: chưa có |
| D | [ontrip.md](ontrip.md) | app | Nháp, chờ duyệt · staging: chưa có |
| D | [media.md](media.md) | app | Nháp, chờ duyệt · staging: có đủ, §2.0 (dịch vụ ảnh dùng chung; nhóm C, D, E dùng) |
| E | [feed.md](feed.md) | app | Nháp, chờ duyệt · staging: một phần, v0.2 (bảng tin, bài, bình luận, thích, dịch) |
| E | [checkin.md](checkin.md) | app | Nháp, chờ duyệt · staging: chưa có |
| E | [shared-trip.md](shared-trip.md) | app | Nháp, chờ duyệt · staging: một phần, v0.2; **gọi AI** |
| E | [place.md](place.md) | app | Nháp, chờ duyệt · staging: đánh giá, §2.0 (chi tiết nơi, chấm sao, đóng góp) |
| E | [saved.md](saved.md) | app | Nháp, chờ duyệt · staging: một phần, v0.2 |
| E | [search.md](search.md) | app | Nháp, chờ duyệt · staging: chưa có |
| E | [discover-map.md](discover-map.md) | app | Nháp, chờ duyệt · staging: chưa có |
| E | [event.md](event.md) | app | Nháp, chờ duyệt · staging: chưa có |
| E | [profile.md](profile.md) | app | Nháp, chờ duyệt · staging: một phần, v0.2 (`AuthorRef`) |
| E | [safety.md](safety.md) | app | Nháp, chờ duyệt · staging: một phần, v0.2 |
| E | [chat.md](chat.md) | app | Nháp, chờ duyệt · staging: chưa có; **gọi AI** khi @La Cà |
| E | [realtime.md](realtime.md) | app | Nháp, chờ duyệt · staging: chưa có (WebSocket) |
| E | [notification.md](notification.md) | app | Nháp, chờ duyệt · staging: phần lớn, §2.0 (hộp thông báo, FCM) |
| F → G | Chưa viết | | |

## 3. So với contract GĐ1 (nhóm A)

| Contract GĐ1 | Thay đổi đề xuất | Căn cứ |
|---|---|---|
| `account-api.md` §1.1: app gọi thẳng IdP để đăng ký, đăng nhập | **Bỏ đề xuất 22/12/2026**, giữ như staging (§1.2) | journal mục 47 (đã bỏ); BR-03; AC-TK-05 |
| `POST /account/password-reset-requests` trả `409 ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE` theo lý do | Luôn `202` cùng một kết quả | BR-03, AC-TK-04.1 |
| `web-account-deletion.md`: email không có tài khoản trả `404`; xác nhận bằng mã 6 số | Luôn `202`; xác nhận bằng liên kết dùng 24 giờ | BR-03, AC-TK-08.4 |
| `TravelProfile.preferredTransport` một giá trị | Hai danh sách: đi xa, đi gần | FR-TK-07, RD-73 |
| `emailVerification = not_required` cho Google | Google là `verified` | PRD Mục 5 vòng đời Tài khoản |

Dòng đầu đã bỏ để khớp staging (22/12/2026); các dòng còn lại là breaking với contract GĐ1, chưa có trên staging. Backend nhận thì bump major cho `account-api.md` và `web-account-deletion.md`, kèm `CASC-E`.

### Nhóm B

| Contract GĐ1 | Thay đổi đề xuất | Căn cứ | Mức |
|---|---|---|---|
| `trip-api.md` §2.1 danh sách 6 điểm đến cố định; `route-api.md` giả định 6 nơi | Điểm đến là nơi bất kỳ ở Việt Nam: tìm theo tên, thêm `province`, `dataCoverage` (trip.md §2.1) | Sang chốt 17/12/2026 | Breaking với giả định 6 nơi; chạm ADR-E04 và schema, cần CR |
| `TripInput.budgetVnd` | Số tiền VND nhập tay; chuyến từ câu kể có thể `null` (trip.md §2.3, §3.4) | Sang chốt 17/12/2026, FR-AI-16 | Additive (nullable mới) |
| Chỉ tạo chuyến bằng form đầy đủ | Thêm `POST /trip/trips/from-narrative` (trip.md §2.3) | FR-AI-16 | Additive, endpoint mới |
| `Trip` | Thêm `narrative`, `destinationsPending`, `destinations[].dataCoverage` (trip.md §3.4) | FR-AI-16, OQ-16 | Additive |
| `TRIP_RETURN_BEFORE_DEPARTURE` chưa có (GĐ1 CQ-TR-06 mở) | Thêm mã, chặn lưu | AC-AI-17.4 | Additive |
| `itinerary-api.md` §2.1 giới hạn một lượt chạy theo chuyến | Một lượt chạy mỗi lúc cho mỗi người dùng (plan.md §2.1) | R-03.1, AC-AI-22.6 | Thay đổi hành vi, cần CR |
| `POST …/plan-jobs` body `{}` | Thêm `adjustments`, `extraNarrative`; thân `{}` vẫn chạy (plan.md §2.1) | FR-AI-22 | Additive |
| Không có hạn mức theo ngày (OQ-16 GĐ1 mở) | `GET /planner/quota`, `429 PLANNER_QUOTA_EXCEEDED`, trả lượt khi lỗi, huỷ, bị bỏ (plan.md §2.1, §2.7) | R-00.3, AC-LT-39 | Endpoint mới, cần bảng đếm |
| `POST …/cancel` chờ DX-03, app chưa dựng | Bỏ điều kiện chờ, thêm `quotaRefunded` (plan.md §2.3) | AC-AI-19.6 | Backend chưa làm đường huỷ |
| `PlanOption` không có tên, điểm đến | Thêm `title`, `destinations`, `destinationsChosenByAi` (plan.md §3.2) | AC-AI-20.1, 16.8 | Additive; AI phải trả thêm tên và chọn điểm đến |
| Chọn phương án không đổi điểm đến chuyến | Chuyến lấy điểm đến của phương án, `destinationsPending = false` (plan.md §2.6) | OQ-16 | Additive |
| `itinerary-api.md` chỉ sửa được lịch đã lưu | Nhóm endpoint sửa phương án chờ chọn, thêm `PlanOption.version` (plan.md §2.8, CQ-B06) | AC-AI-20.3, R-03.8 | Endpoint mới, cần CR |
| `PlanOption.rank` luôn theo tổng tiền | Chuyến không có ngân sách thì xếp theo tỷ lệ hoạt động khớp nhãn sở thích (plan.md §2.4, CQ-B07) | Sang chốt 18/12/2026 | Đổi hành vi, chỉ khi `budgetVnd = null` |
| Phương án chờ chọn không tự hết hạn | Tự bỏ sau ngày đi của chuyến (plan.md §2.4, OQ-17) | Sang chốt 18/12/2026 | Đổi hành vi, cần việc dọn hằng ngày |
| §3.11 dữ liệu gửi AI | Thêm `narrative`, `adjustments`, `extraNarrative` (plan.md §3.8) | FR-AI-16, 22 | Cập nhật khai Data safety |

Ghi chú: `trip.md` và `plan.md` đọc theo Backend ở commit `24ed059` (16/12/2026); mỗi endpoint có dòng "Hiện trạng Backend". Các thay đổi ở nhóm B đều cần phiếu CR trước khi Backend làm, vì chạm cấu trúc, schema hoặc contract (hard rule #6).

### Nhóm C

| Contract GĐ1 | Thay đổi đề xuất | Căn cứ | Mức |
|---|---|---|---|
| `itinerary-api.md` §2.4 sửa bằng `PUT` cả danh sách, một `version` của cả lịch | Sửa theo thao tác (thêm, sửa một phần, xoá, đổi thứ tự), mỗi hoạt động có `version` riêng; sai bản trả `ITINERARY_ACTIVITY_VERSION_CONFLICT` (itinerary.md §2.3 → §2.6) | FR-LT-25, R-07.6 | Breaking. Backend chưa có; cần CR, chạm schema |
| Thứ tự hoạt động suy từ giờ bắt đầu | `position` độc lập giờ; kéo đổi thứ tự không đổi giờ (itinerary.md §2.6) | AC-LT-25.3 | Breaking. Thêm cột, cần CR |
| Chỉ nơi trong danh mục | Thêm nơi tuỳ chọn (nhập tay, ghim từ bản đồ), chỗ ở là một hoạt động (itinerary.md §2.3) | FR-LT-30, 28 | Additive; PII mới (tên và địa chỉ nơi) |
| 7 loại phương tiện, ràng buộc nội thành hoặc liên tỉnh | Thêm `ferry`, bỏ ràng buộc loại phương tiện (itinerary.md §2.14, CQ-C03) | FR-LT-31 | Đổi hành vi, cần CR |
| Không có chặng tự nhập | `POST` và `DELETE` chặng tự nhập, `origin`, `lateByMinutes` (itinerary.md §2.15, §2.16) | FR-LT-32 | Endpoint mới |
| Không có hoàn tác | Hoàn tác ở Backend 30 giây, `undoToken` (itinerary.md §2.19, CQ-C02) | FR-LT-25, 26, 29 | Endpoint mới; cần bảng lịch sử |
| Chi phí tổng theo loại | Thêm `items[]` từng khoản (itinerary.md §2.17) | FR-LT-33 | Additive |
| Chưa có quản lý ngày | Thêm, chuyển, xoá ngày; đổi ngày về của chuyến (itinerary.md §2.11 → §2.13, CQ-C05, C06) | FR-LT-26 | Endpoint mới; thay đổi `Trip` |
| Chưa có tối ưu lịch | `optimize.md`: bắt đầu, hỏi kết quả, xem trước, áp dụng; tất định, không dùng AI (CQ-C07) | FR-LT-34 | Endpoint mới |
| Chưa có tour | `tour.md`: danh sách, chi tiết tour (CQ-C11, C12) | FR-LT-36 | Endpoint mới; cần nguồn dữ liệu tour |
| Chưa có trợ lý | `assistant.md`: cuộc trò chuyện, tin nhắn, đề xuất sửa lịch, ghi nhớ, hạn mức trợ lý | FR-LT-37, 38, 39 | Endpoint mới; **gọi AI**, dữ liệu gửi mới (ảnh, câu hỏi, ghi nhớ) cần khai Data safety |

Ghi chú: các file nhóm C đọc theo Backend ở commit `24ed059` (16/12/2026); mỗi endpoint có dòng "Hiện trạng Backend" hoặc "Khác GĐ1". Mọi thay đổi ở nhóm C cần phiếu CR trước khi Backend làm (hard rule #6). Phần sửa theo thao tác là thay đổi lớn nhất, nên tách phiếu CR riêng.

### Nhóm D

| Contract GĐ1 | Thay đổi đề xuất | Căn cứ | Mức |
|---|---|---|---|
| `trip-api.md` §2.3 danh sách chỉ chuyến của chủ, sắp theo `updatedAt` | Mọi chuyến là thành viên; thêm `phase`, `scheduleStatus`, `membership`, `myRole`, `nextActivity`, `counts` (trip-manage.md §2.1) | FR-CD-40, R-07.3 | Breaking về shape và phạm vi; cần bảng `trip_member` |
| `trip-api.md` §2.6 xoá chuyến, một chủ | Chỉ Chủ chuyến xoá, thêm `deletion-preview`, xoá cả dữ liệu cộng tác (trip-manage.md §2.2, §2.3) | FR-CD-41, R-10.4 | Đổi hành vi |
| Chưa có ảnh bìa, ghi chú, kỷ niệm | trip-manage.md §2.4 → §2.12; ảnh qua `media.md` | FR-CD-42, 43, 44 | Endpoint mới |
| Chưa có tải ảnh, kho ảnh | media.md: xin chữ ký, tải thẳng lên kho (Cloudinary), báo xong và kiểm nội dung, trạng thái, xoá ảnh chưa dùng; mã `MEDIA_*` | FR-NN-87, NFR-03 | Endpoint mới; **app tải thẳng lên dịch vụ ngoài cần ADR** (rule 09); khai Data safety mục ảnh, chia sẻ với kho ảnh |
| Chuyến thuộc một tài khoản (`trip.account_id`) | Thành viên, lời mời, mã tham gia, xin vào, người chỉ có tên, đổi vai trò, rời chuyến, chuyển quyền Chủ chuyến (collab.md §2.1 → §2.12, §2.18) | FR-CD-45, R-07.1 → 07.4, 07.7 | Endpoint mới; thay cách kiểm quyền của mọi contract (itinerary, route, place, plan) |
| Chưa có bình chọn | Tạo, bầu, đóng; nơi thắng vào lịch (collab.md §2.13 → §2.16) | FR-CD-46, R-07.5 | Endpoint mới |
| Chưa có nhật ký thay đổi | `GET …/activity-log`; xung đột cùng hoạt động do itinerary.md §2.4 báo (collab.md §2.17) | FR-CD-47, R-07.6 | Endpoint mới; cần `trip_change_log` |
| Chưa có chia sẻ | Ba mức, link, phần cho xem, bài Khám phá, trang web chờ ngoài `/api` (share.md) | FR-CD-48, R-08.1 → 08.4, 08.7 | Endpoint mới; trang web chờ là việc ngoài `/api` |
| Chưa có chi tiêu | `expense`: tổng hợp, khoản chi, chia tiền, ai đưa ai, Ví (expense.md) | FR-CD-54, 55, 56, R-09.5, 09.8 | Module mới |
| Chưa có quét hoá đơn | receipt.md: gửi ảnh, kết quả, hạn mức; **gọi AI**, ảnh hoá đơn là dữ liệu gửi mới | FR-CD-57, R-09.4 | Endpoint mới; cần khai Data safety |
| Chưa có màn Hôm nay | ontrip.md: `POST …/today` (vị trí trong thân, không lưu), `POST …/today/adjustments`, quy tắc nhắc 30 phút | FR-CD-52, 53, R-09.1 → 09.3 | Endpoint mới; gọi dịch vụ ngoài (thời tiết) |
| FR-CD-49, 50, 51 (xuất PDF, mẫu visa, nhìn lại) | **Không có API**: dựng trên máy (R-10.2, R-10.3, NFR-04) | FR-CD-49, 50, 51 | — |

Ghi chú: các file nhóm D đọc theo Backend ở commit `24ed059` (16/12/2026). Nhóm D gần như toàn bộ là mới; việc lớn nhất là bảng `trip_member` và kiểm quyền theo vai trò, vì mọi endpoint hiện có lọc theo `trip.account_id`. Nên tách phiếu CR riêng cho "chuyến chung" (vai trò, thành viên, nhật ký) và cho "chi tiêu".

### Nhóm E

| Contract GĐ1 hoặc nhóm trước | Thay đổi đề xuất | Căn cứ | Mức |
|---|---|---|---|
| `_conventions.md` §3 phân trang `offset` | Giữ offset như staging (§1.5); đề xuất con trỏ bỏ 22/12/2026 | CQ-E01 | Không đổi quy ước |
| Chưa có bảng tin, bài, bình luận, thích | feed.md, checkin.md: bảng tin ba tab, bài check-in, bình luận hai tầng, thích, dịch bài | FR-KP-61 → 63, 78 | Module mới; cần ADR dịch máy (E-11) và khai Data safety |
| Chưa có trang chi tiết nơi, chấm sao | place.md: mở rộng `Place` GĐ1 bằng `PlaceDetail`, nơi gần 15 km, chuyến thêm được, đánh giá | FR-KP-58, 60 | Endpoint mới; thêm `address`, ảnh nơi, điểm cộng đồng |
| Chưa có đóng góp nơi | place.md §2.8 → §2.12: kiểm link, gửi, Đóng góp của tôi (hàng AD-05 ở web quản trị) | FR-KP-74, 75 | Cần CR; gọi tên miền Google Maps (chống SSRF) |
| Chưa có tên người dùng, ảnh đại diện, theo dõi | profile.md; `Account.username`, `Account.avatar` (account.md §3.1) | FR-KP-68 → 70 | Endpoint mới; additive với account.md |
| Chưa có chặn, ẩn, báo cáo | safety.md; mọi endpoint nhóm E coi người đã chặn nhau là không tồn tại | FR-KP-71, R-12.1, R-12.2 | Module mới; hàng AD-02 ở web quản trị |
| Chưa có chat, thời gian thực | chat.md, realtime.md: nhóm chuyến, nhắn riêng, @La Cà, WebSocket với con trỏ `since` | FR-KP-72, 73, FR-NN-89 | Module mới, **gọi AI**; giao thức WebSocket cần ADR; app cần thêm thư viện (CQ-E22, rule 00 §C) |
| Chưa có hộp thông báo, FCM | notification.md; thêm trạng thái quyền vào bản ghi máy (account.md §3.7); `Settings.autoTranslatePosts` | FR-KP-76, 77, FR-NN-90 | Module mới; Data safety khai FCM |
| Chưa có sự kiện, tham gia | event.md; `itinerary.md` §2.3 thêm `source = event`, `eventId` | FR-KP-67 | Cần CR; dữ liệu do web quản trị nhập (AD-07) |
| Chưa có tìm tổng hợp, bản đồ khám phá | search.md, discover-map.md (6 lớp, không có lớp tour) | FR-KP-65, 66 | Cần CR; truy vấn theo khung (PostGIS) |
| Chưa có Đã lưu | saved.md | FR-KP-59 | Endpoint mới |
| Chưa có chép, nhờ AI chỉnh chuyến chia sẻ | shared-trip.md; `PlanJob.source`, `PlanOption.droppedFromSource` (plan.md §3) | FR-KP-64 | Endpoint mới, **gọi AI** (một lượt `plan`) |
| Loại ảnh | media.md thêm `chat_image`, `contribution`; dùng `checkin`, `avatar` | FR-NN-87 | Additive |

Ghi chú: các file nhóm E đọc theo Backend ở commit `24ed059` (16/12/2026); gần như toàn bộ là mới (chưa có `username`, bài, theo dõi, chặn, chat, FCM, sự kiện). Việc lớn nhất: (1) đổi quy ước phân trang; (2) WebSocket và FCM; (3) bảng quan hệ người dùng (theo dõi, chặn, ẩn) làm đổi cách kiểm quyền xem của bài, bình luận, tin nhắn, tìm kiếm; (4) quản trị (AD-02, AD-05, AD-07) ở web ngoài file này. Nên tách phiếu CR riêng cho từng cụm đó (hard rule #6).

## 4. Truy vết FR → endpoint

| FR | Endpoint | File |
|---|---|---|
| FR-TK-01 | `GET /account/legal` · email: Firebase rồi `POST /account/me` · số điện thoại: `POST /account/phone-registrations`, `POST /account/sessions` | account.md §2.0, §2.1, §2.5 |
| FR-TK-02 | Google: Firebase rồi `POST /account/me` | account.md §2.0, §2.5 |
| FR-TK-03 | `GET /account/me` · `POST /account/me/email-verification` · trang WB-01 | account.md §2.6, 2.7 · web-account.md §2.1 |
| FR-TK-04 | `POST /account/password-reset-requests` · trang WB-02 | account.md §2.8 · web-account.md §2.2 |
| FR-TK-05 | Email, Google: Firebase · số điện thoại: `POST /account/sessions` · `ACCOUNT_SUSPENDED` | account.md §2.0, §2.3 · README §1.3 |
| FR-TK-06 | Không cần API: cờ "đã xem" lưu trên máy (rule 02) | — |
| FR-TK-07 | `GET`, `PUT /account/me/travel-profile` | account.md §2.11, 2.12 |
| FR-TK-08 | `GET /account/me/deletion-preview` · `DELETE /account/me` · `POST /web/v1/account/deletion-requests` · `POST /web/v1/account/deletion-confirmations` | account.md §2.13, 2.14 · web-account.md §2.3, 2.4 |
| FR-TK-09 | `DELETE /notification/devices/{deviceId}` · `POST /account/sign-out` | notification.md §2.5 · account.md §2.9 |
| FR-TK-10 | `GET`, `PATCH /account/me/settings` · `GET /account/legal`. Ghi nhớ La Cà ở nhóm C, người đã chặn ở nhóm E | account.md §2.10, 2.1 |
| FR-TK-11 | `GET`, `PATCH /account/me/settings` · `GET /settings/exchange-rates` | account.md §2.10, 2.17 |
| FR-TK-12 | `GET`, `PATCH /notification/settings` · `PUT /notification/devices/{deviceId}` · cài đặt chung `[chưa có trên staging]` | notification.md §2.0, §2.5 · account.md §2.10 |
| FR-TK-13 | Không có endpoint riêng: hàng đợi trên máy gọi lại endpoint của nhóm C, D, giữ `Idempotency-Key` và `version` (NFR-13) | account.md §4 ghi chú |
| FR-TK-15 | `POST /feedback` | feedback.md §2.1 |
| FR-AI-16 | `POST /trip/trips/from-narrative` · `POST /planner/trips/{tripId}/plan-jobs` · `GET /planner/quota` | trip.md §2.3 · plan.md §2.1, 2.7 |
| FR-AI-17 | `GET /trip/destinations` · `POST /trip/trips` · `POST /planner/trips/{tripId}/plan-jobs` | trip.md §2.1, 2.2 · plan.md §2.1 |
| FR-AI-18 | `GET /routing/destination-order` | trip.md §2.6 |
| FR-AI-19 | `GET /planner/plan-jobs/{jobId}` · `POST …/cancel` | plan.md §2.2, 2.3. Thông báo đẩy: chưa có contract |
| FR-AI-20 | `GET /planner/plan-jobs/{jobId}/options` · `POST /itinerary/trips/{tripId}/itinerary/selection` · sửa trước khi chọn: `…/options/{optionId}/itinerary/…` | plan.md §2.4, 2.6, 2.8 |
| FR-AI-21 | `POST /planner/plan-jobs/{jobId}/options/{optionId}/report` | plan.md §2.5 |
| FR-AI-22 | `POST /planner/trips/{tripId}/plan-jobs` kèm `adjustments`, `extraNarrative` · `GET /planner/quota` | plan.md §2.1, 2.7 |
| FR-AI-23 | `GET`, `PATCH /trip/trips/{tripId}` | trip.md §2.4, 2.5 |
| FR-LT-24 | `GET …/itinerary` · `GET /routing/trips/{tripId}/itinerary/map` | itinerary.md §2.1, 2.18 |
| FR-LT-25 | `PATCH`, `DELETE …/activities/{activityId}` · `PUT …/days/{date}/order` · `POST …/itinerary/undo` | itinerary.md §2.4, 2.5, 2.6, 2.19 |
| FR-LT-26 | `POST …/days` · `POST …/days/{date}/move` · `DELETE …/days/{date}` | itinerary.md §2.11, 2.12, 2.13 |
| FR-LT-27 | `POST …/unscheduled-suggestions/{suggestionId}/schedule` | itinerary.md §2.7 |
| FR-LT-28 | `PATCH …/activities/{activityId}` (ghi chú, ngân sách) · `POST …/activities/{activityId}/backup-swap` · `POST …/activities` (chỗ ở) | itinerary.md §2.3, 2.4, 2.8 |
| FR-LT-29 | `GET …/activities/{activityId}/alternatives` · `POST …/activities/{activityId}/replacement` | itinerary.md §2.9, 2.10 |
| FR-LT-30 | `GET /place/trips/{tripId}/places` · `POST …/activities` | itinerary.md §2.2, 2.3 |
| FR-LT-31 | `PATCH …/legs/{legId}` | itinerary.md §2.14 |
| FR-LT-32 | `POST …/legs` · `DELETE …/legs/{legId}` | itinerary.md §2.15, 2.16 |
| FR-LT-33 | `GET …/itinerary/cost` | itinerary.md §2.17 |
| FR-LT-34 | `POST …/itinerary/optimizations` · `GET`, `POST …/preview`, `POST …/apply` của `/itinerary/optimizations/{id}` | optimize.md §2.1 → 2.4 |
| FR-LT-35 | `GET /routing/trips/{tripId}/itinerary/map` | itinerary.md §2.18 |
| FR-LT-36 | `GET /tour/tours` · `GET /tour/tours/{tourId}` · thêm vào lịch bằng `POST …/activities` với `source = tour` | tour.md §2.1, 2.2 · itinerary.md §2.3 |
| FR-LT-37 | `POST /assistant/messages` · `GET /assistant/messages/{messageId}` · `GET /assistant/conversations` · `GET`, `DELETE /assistant/conversations/{id}` · `POST /assistant/proposals/{id}/accept`, `decline` | assistant.md §2.1 → 2.7 |
| FR-LT-38 | `GET`, `DELETE /assistant/memories` · `DELETE /assistant/memories/{id}` · công tắc `assistantMemoryEnabled` | assistant.md §2.8 → 2.10 · account.md §2.10 |
| FR-LT-39 | `GET /planner/quota` (lên lịch) · `GET /assistant/quota` (trợ lý) · quản trị AD-08: nhóm F | plan.md §2.7 · assistant.md §2.11 |
| FR-CD-40 | `GET /trip/trips` | trip-manage.md §2.1 |
| FR-CD-41 | `GET …/deletion-preview` · `DELETE /trip/trips/{tripId}` · `DELETE …/members/me` (rời chuyến) | trip-manage.md §2.2, 2.3 · collab.md §2.11 |
| FR-NN-87 | `POST /media/uploads` · `POST …/{mediaId}/complete` · `GET`, `DELETE /media/{mediaId}`. Nhóm E dùng cùng luồng (bài check-in, ảnh đại diện, tin nhắn, đóng góp) | media.md §2.1 → 2.4 |
| FR-CD-42 | `PUT`, `DELETE …/cover`; ảnh tải bằng media.md | trip-manage.md §2.4 · media.md |
| FR-CD-43 | `GET`, `POST …/notes` · `PATCH`, `DELETE …/notes/{noteId}` | trip-manage.md §2.5 → 2.8 |
| FR-CD-44 | `GET`, `POST …/memories` · `PATCH`, `DELETE …/memories/{memoryId}`; ảnh tải bằng media.md. Ảnh từ check-in: checkin.md §2.2 | trip-manage.md §2.9 → 2.12 · media.md |
| FR-CD-45 | `GET …/members` · `POST …/ownership-transfer` · `POST …/invitations` · `GET`, `POST …/join-code`, `…/rotate` · `POST /trip/join-requests` · `POST …/members/named` · `GET /trip/invitations` · `POST …/accept`, `…/decline` · `POST …/decision` · `PATCH`, `DELETE …/members/{memberId}` | collab.md §2.1 → 2.12 |
| FR-CD-46 | `GET`, `POST …/polls` · `PUT …/polls/{pollId}/vote` · `POST …/close` | collab.md §2.13 → 2.16 |
| FR-CD-47 | `GET …/activity-log`; xung đột: `409` của itinerary.md §2.4 | collab.md §2.17 · itinerary.md §2.4 |
| FR-CD-48 | `GET`, `PUT /community/trips/{tripId}/share` (`level` private, link, public) · `POST …/share/link-rotation` · `GET /community/me/shares` · trang chờ `{WEB_BASE_URL}/s/{linkToken}` `[chưa có]` | share.md §2.1 → 2.7 |
| FR-CD-49, 50, 51 | Không có API: dựng trên máy; đọc lịch bằng itinerary.md §2.1, §2.17, §2.18 | share.md §1.1 |
| FR-CD-52 | `POST …/today` · `POST …/today/adjustments` | ontrip.md §2.1, 2.2 |
| FR-CD-53 | Không có endpoint riêng: quy tắc và thông điệp đẩy; công tắc và thiết bị ở notification.md §2.0, §2.5 | ontrip.md §1.4, §3.3 |
| FR-CD-54 | `GET …/summary` · `GET`, `POST …/expenses` · `PATCH`, `DELETE …/expenses/{expenseId}`. Đặt ngân sách: trip.md §2.5 | expense.md §2.1 → 2.5 |
| FR-CD-55 | `POST`, `PATCH …/expenses` (`split`) · `GET …/settlement` · `POST`, `DELETE …/payments` | expense.md §2.3, 2.4, 2.6 → 2.8 |
| FR-CD-56 | `GET /expense/wallet` | expense.md §2.9 |
| FR-CD-57 | `POST …/receipt-scans` · `GET /expense/receipt-scans/{scanId}` · `GET /expense/receipt-quota`; ảnh tải bằng media.md | receipt.md §2.1 → 2.3 · media.md |
| FR-KP-58 | Chi tiết nơi, nơi gần, chuyến thêm được `[chưa có trên staging]` · tìm nơi `GET /place/destinations/{destinationId}/places` | place.md §2.0, §2.1, 2.2, 2.4 |
| FR-KP-59 | `PUT`, `DELETE /community/me/saved/places/{placeId}`, `…/shared-trips/{sharedTripId}` · `GET /community/me/saved?kind` | saved.md §2.1 → 2.3 |
| FR-KP-60 | `PUT`, `DELETE /community/places/{placeId}/reviews/me` · `GET …/reviews`, `…/review-summary` · `GET /community/places/{placeId}/shared-trips` | place.md §2.3, 2.5 → 2.7 |
| FR-KP-61 | `GET /community/feed?tab&destinationId` · bài check-in `[chưa có]` | feed.md §2.1, 2.2 |
| FR-KP-62 | `[chưa có trên staging]`: `/community/checkin/place-suggestions`, `/community/posts/…` | checkin.md §2.1 → 2.5 |
| FR-KP-63 | `GET`, `POST /community/posts/{postId}/comments` · `DELETE …/comments/{commentId}` · `PUT`, `DELETE …/like`, `…/comments/{commentId}/like` · gửi bài qua chat `[chưa có]` | feed.md §2.3 → 2.8 · chat.md §2.6 |
| FR-KP-64 | `GET /community/feed`, `/community/profiles/{id}/shared-trips`, `/community/places/{id}/shared-trips` · `GET /community/shared-trips/{id}`, `…/by-link/{linkToken}` · `POST …/copies` · nhờ AI chỉnh `[chưa có]` | shared-trip.md §2.1 → 2.4 |
| FR-KP-65 | `GET /search/home` · `POST /search/results` · `POST`, `DELETE /search/recent` | search.md §2.1 → 2.5 |
| FR-KP-66 | `GET /discover/map/pins` (gần bạn và đổi thành phố xử lý ở máy, trip.md §2.1) | discover-map.md §2.1 |
| FR-KP-67 | `GET /event/events` · `GET …/{eventId}` · `PUT`, `DELETE …/participation` · `GET …/participants` · `GET …/addable-trips` · thêm vào lịch bằng itinerary.md §2.3 `source = event` | event.md §2.1 → 2.5 · itinerary.md §2.3 |
| FR-KP-68 | `GET`, `PUT /community/me/profile` · `GET /community/usernames/{username}/availability` · ảnh đại diện, thành phố đã tới `[chưa có]` | profile.md §2.1 → 2.6 |
| FR-KP-69 | `PUT`, `DELETE /community/profiles/{accountId}/follow` · `GET …/followers`, `…/following` | profile.md §2.10 → 2.12 |
| FR-KP-70 | `GET /community/profiles/{accountId}`, `…/by-username/{username}` · `GET …/shared-trips` · chuyến đi cùng `[chưa có]` · mời vào chuyến: collab.md §2.2 | profile.md §2.7 → 2.9 |
| FR-KP-71 | `PUT`, `DELETE /community/hidden-posts/{postId}`, `/community/hidden-authors/{accountId}`, `/community/blocks/{accountId}` · `GET /community/me/blocks` · `POST /community/reports` | safety.md §2.1 → 2.6 |
| FR-KP-72 | `GET /chat/conversations` · `POST /chat/trips/{tripId}/group` · `GET`, `POST …/messages` · thu hồi, thả tim, đã đọc, tắt thông báo | chat.md §2.1, 2.3 → 2.5, 2.7 → 2.10 |
| FR-KP-73 | `POST /chat/direct` · gửi nơi đã lưu, bài | chat.md §2.2, 2.5, 2.6 |
| FR-KP-74 | `POST /place/contributions/check-link` · `POST /place/contributions` · `GET …/mine` · `PATCH`, `DELETE …/{id}` | place.md §2.8 → 2.12 |
| FR-KP-75 | `POST /place/contributions` (`kind = correction`, `closed_report`) | place.md §2.9 |
| FR-KP-76 | `GET /notification/notifications` · `POST …/{id}/read` · `POST …/read-all` · `GET …/unread-count` | notification.md §2.1 → 2.4 |
| FR-KP-77 | `PUT`, `DELETE /notification/devices/{deviceId}` (gồm `permission`) · `GET`, `PATCH /notification/settings` · đẩy FCM | notification.md §2.0, §2.5, 2.6 |
| FR-KP-78 | `[chưa có trên staging]`: `POST /community/posts/{postId}/translation` · công tắc `autoTranslatePosts` | feed.md §2.9 · account.md §2.10 |
| FR-NN-89 | `POST /realtime/tickets` · WebSocket `…/realtime/socket` | realtime.md §2.1, §3 |
| FR-NN-90 | Không có endpoint riêng: nhắc 30 phút và đẩy theo loại | notification.md §1.4, §2.6 · ontrip.md §1.4 |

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
| CQ-B01 | Nguồn dữ liệu địa điểm và cách nạp cho điểm đến ngoài 6 nơi; điểm đến `limited` cho ít phương án hay lỗi | trip.md §2.1, §2.6 · plan.md §2.1 | **Đã chốt 17/12/2026 như bản nháp:** Mở, tạm: `limited` vẫn chọn được, app nhắc dữ liệu còn ít |
| CQ-B02 | Độ dài tối đa của câu kể và `extraNarrative`; có nhắc "đừng nhập thông tin cá nhân" không | trip.md §2.3 · plan.md §2.1, §3.8 | **Đã chốt 18/12/2026:** 500 ký tự, có dòng nhắc |
| CQ-B03 | Ngày đi mặc định khi chỉ chọn số ngày; số ngày mặc định khi thiếu | trip.md §2.3 | **Đã chốt 18/12/2026: bắt buộc chọn ngày đi và số ngày** (khác đề xuất; PRD FR-AI-16, RD-01 cần sửa) |
| CQ-B04 | Quy đổi "Nhóm bạn", "Cả nhà" sang số người | trip.md §2.3 | **Đã chốt 18/12/2026: bắt buộc hỏi số người cụ thể** (khác đề xuất) |
| CQ-B05 | Mức hạn mức lượt lên lịch mỗi ngày, ai đặt, hiển thị ra sao | plan.md §2.1, §2.7 | **Đã chốt 17/12/2026 như bản nháp:** 5 lần lên lịch mỗi ngày theo PRD R-00.3 (chưa đo). Quản trị đổi ở AD-08 |
| CQ-B06 | Lưu phần sửa tay trên phương án chưa chọn (RD-63e): endpoint ở đâu | plan.md §2.4 | **Đã chốt 18/12/2026:** nhóm endpoint sửa phương án, plan.md §2.8 |
| CQ-B07 | Chuyến không có ngân sách: xếp hạng phương án theo gì, có "Vượt ngân sách" không | plan.md §2.4 | **Đã chốt 18/12/2026: hợp sở thích nhất trước**, đo bằng tỷ lệ hoạt động khớp nhãn; không có dòng vượt |
| OQ-17 | Phương án chờ chọn giữ bao lâu | plan.md §2.4 | **Đã chốt 18/12/2026:** tự bỏ sau ngày đi của chuyến |
| OQ-18 | Báo phương án: lý do bắt buộc không; ai đọc báo cáo | plan.md §2.5 | **Đã chốt 18/12/2026:** không bắt buộc; nhóm phát triển đọc từ cơ sở dữ liệu |
| CQ-B08 | Phương án của lượt lên lịch lại tạo trong lúc đang đi giữ tới lúc nào | plan.md §2.4 | Mở, tạm tới hết ngày về |
| CQ-B09 | Phương án chưa chọn có thêm, xoá ngày được không | plan.md §2.8 | Mở, tạm không |
| CQ-C01 | Thứ tự trong ngày độc lập với giờ hay suy từ giờ như GĐ1 | itinerary.md §2.6 | **Đã chốt 17/12/2026 như bản nháp:** độc lập, `position` riêng (AC-LT-25.3) |
| CQ-C02 | Hoàn tác do Backend giữ hay app tự gửi thao tác ngược | itinerary.md §2.19 | **Đã chốt 17/12/2026 như bản nháp:** Backend giữ 30 giây |
| CQ-C03 | Bỏ ràng buộc loại phương tiện nội thành, liên tỉnh của GĐ1 | itinerary.md §2.14 | **Đã chốt 17/12/2026 như bản nháp:** bỏ, 8 phương tiện cho mọi chặng |
| CQ-C04 | Nơi tuỳ chọn lưu và xoá cùng chuyến; chỗ ở là hoạt động có giờ | itinerary.md §2.3 | **Đã chốt 17/12/2026 như bản nháp:** Mở |
| CQ-C05 | Thêm hoặc xoá ngày có đổi ngày về của chuyến | itinerary.md §2.11, 2.13 | **Đã chốt 17/12/2026 như bản nháp:** có, kèm `Trip.version` + 1 |
| CQ-C06 | Người sửa được thêm, chuyển, xoá ngày không | itinerary.md §2.11 → 2.13 | **Đã chốt 17/12/2026 như bản nháp:** chỉ Chủ chuyến thêm và xoá ngày |
| CQ-C07 | Tối ưu có dùng AI và tính hạn mức không | optimize.md §1.2 | Đã chốt 17/12/2026 (Sang): không dùng AI, không tính hạn mức |
| CQ-C08 | Hạn chờ tối ưu và thời gian giữ kết quả | optimize.md §1.2 | **Đã chốt 17/12/2026 như bản nháp:** 30 giây, giữ 24 giờ |
| CQ-C09 | Có đề xuất đổi hoạt động đã sửa tay không | optimize.md §2.1 | **Đã chốt 17/12/2026 như bản nháp:** có, người dùng quyết từng thay đổi |
| CQ-C10 | Bỏ một thay đổi mà thay đổi khác phụ thuộc vào nó | optimize.md §2.3 | **Đã chốt 17/12/2026 như bản nháp:** Backend bỏ theo và báo |
| CQ-C11 | Tour đã thêm vào lịch rồi bị ẩn: giữ bản chụp hay đọc lại | tour.md §2.2 | **Đã chốt 17/12/2026 như bản nháp:** giữ bản chụp |
| CQ-C12 | Thứ tự danh sách tour, thang điểm đánh giá (OQ-21) | tour.md §2.1, §3.1 | **Đã chốt 17/12/2026 như bản nháp:** quản trị đặt thứ tự, `rating = null` |
| CQ-C13 | Ảnh người dùng gửi cho La Cà: tải lên bằng dịch vụ nào, `mediaId` từ đâu | assistant.md §2.2 | Đã giải bằng media.md (loại `assistant_attachment`), chờ duyệt cùng media.md |
| CQ-C14 | Giới hạn câu hỏi trợ lý, hạn 60 giây, một câu chờ mỗi cuộc, hạn đề xuất 24 giờ | assistant.md §1.2, §2.2 | Đã chốt 17/12/2026 (Sang): 1.000 ký tự, 60 giây, một câu, 24 giờ |
| CQ-C15 | `note` hoạt động có gửi cho AI không; số điều nhớ tối đa | assistant.md §3.8, §2.8 | Đã chốt 17/12/2026 (Sang): không gửi, tối đa 100 điều |
| CQ-D01 | Ngày về còn tính "đang đi"; thứ tự Trang chủ | trip-manage.md §2.1 | **Đã chốt 17/12/2026:** đang đi tới hết ngày về; Trang chủ xếp theo ngày đi gần nhất (khác đề xuất; PRD AC-CD-40.5 cần sửa) |
| CQ-D02 | Xoá chuyến xoá hẳn hay giữ để khôi phục; ảnh xoá khỏi kho sau bao lâu | trip-manage.md §2.3 | **Đã chốt 17/12/2026 như bản nháp:** xoá hẳn, ảnh sau 7 ngày |
| CQ-D03 | Giới hạn ghi chú và ảnh kỷ niệm | trip-manage.md §2.6, 2.10 | **Đã chốt 17/12/2026 như bản nháp:** 1.000 ký tự, 200 mục, 100 ảnh |
| CQ-D04 | Người xem thêm ảnh kỷ niệm được không | trip-manage.md §2.10 | **Đã chốt 17/12/2026 như bản nháp:** không |
| CQ-D05 | Số thành viên tối đa mỗi chuyến | collab.md §1.2 | **Đã chốt 17/12/2026: 10** (khác đề xuất 20) |
| CQ-D06 | Mã tham gia có hết hạn không | collab.md §2.3 | **Đã chốt 17/12/2026: hết hạn sau 7 ngày, tự đổi** (khác đề xuất) |
| CQ-D07 | Người chỉ có tên sau có tài khoản thì gộp thế nào | collab.md §2.5 | **Đã chốt 17/12/2026 như bản nháp:** không gộp |
| CQ-D08 | Chủ chuyến rời chuyến khi còn thành viên khác | collab.md §2.11, §2.18 | **Đã chốt 17/12/2026: phải chuyển quyền trước, chỉ một mình thì xoá chuyến** (khác bản nháp đầu; thêm endpoint §2.18, RD chưa có màn) |
| CQ-D25 | Thông báo đẩy cho người mới nhận quyền Chủ chuyến | collab.md §2.18 | Mở, tạm không |
| CQ-D09 | Phiếu bầu: ai thấy theo người, giới hạn, bỏ phiếu; nơi thắng của bình chọn nơi vào đâu | collab.md §2.13 → 2.16 | Đã chốt 17/12/2026 (Sang): Chủ chuyến thấy ai bầu gì; nơi thắng vào "gợi ý chưa xếp giờ". Còn tạm: 10 bình chọn mở, không bỏ phiếu |
| CQ-D10 | Nhật ký giữ bao lâu | collab.md §2.17 | **Đã chốt 17/12/2026 như bản nháp:** 90 ngày |
| CQ-D11 | Người sửa, người xem thấy `shareUrl` không | share.md §2.1 | **Đã chốt 17/12/2026 như bản nháp:** có |
| CQ-D12 | Danh sách phần cho xem; gỡ bài có đổi mức không | share.md §2.2, 2.4 | **Sang chốt 23/12/2026: theo staging** (§1.7): staging có hai công tắc `showDates`, `showCost`, lịch trình luôn có; `map`, `memories`, chống ghi đè `[chưa có trên staging]`; gỡ bài giữ mức. Bản 17/12: 4 phần, giữ mức |
| CQ-D13 | "Mở app" truyền token cho app thế nào khi không dùng App Links | share.md §2.5, collab.md §2.3 | **Sang chốt 23/12/2026: theo staging** (§1.7): staging và `community-api.md` §3.12 mở trang web chờ, không dùng App Links (rule 02). Bản 17/12: dùng App Links (đảo OQ-23 và rule 02; cần ADR) |
| CQ-D14 | Ngân sách ở tab Chi tiêu có phải `budgetVnd` chuyến | expense.md §2.1 | **Đã chốt 17/12/2026: hai số riêng** `budgetVnd`, `spendingBudgetVnd` (khác đề xuất) |
| CQ-D15 | Nhóm chi cố định hay tự thêm | expense.md §3.2 | **Đã chốt 17/12/2026 như bản nháp:** 6 nhóm cố định |
| CQ-D16 | Giới hạn số tiền một khoản chi | expense.md §2.3 | **Đã chốt 17/12/2026 như bản nháp:** 1 tới 10 tỷ VND |
| CQ-D17 | Người sửa sửa, xoá khoản chi của người khác, ghi đã đưa giúp | expense.md §2.4, 2.5, 2.7 | **Đã chốt 17/12/2026 như bản nháp:** có |
| CQ-D18 | Hạn 30 giây quét hoá đơn; giữ kết quả 24 giờ | receipt.md §1.2 | **Đã chốt 17/12/2026 như bản nháp:** như vậy |
| CQ-D19 | Hoá đơn ngoại tệ | receipt.md §2.2 | **Đã chốt 17/12/2026 như bản nháp:** để trống số tiền |
| CQ-D20 | "Bỏ qua, đi thẳng nơi sau" xử lý hoạt động thế nào | ontrip.md §2.2 | **Đã chốt 17/12/2026 như bản nháp:** chuyển sang "gợi ý chưa xếp giờ" |
| CQ-D21 | Nhắc 30 phút do Backend đẩy hay app đặt cục bộ (PRD FR-NN-90 khác TECH-ARCHITECTURE §4.9) | ontrip.md §1.4 | Đã chốt 17/12/2026 (Sang): Backend đẩy qua FCM. TECH-ARCHITECTURE §4.9 cần sửa theo |
| CQ-D22 | Dữ liệu địa điểm có `isIndoor` không | ontrip.md §3.2 | **Đã chốt 17/12/2026 như bản nháp:** cần bổ sung |
| CQ-D23 | Tính thời gian đi từ vị trí thiết bị có gửi vị trí ra dịch vụ ngoài không | ontrip.md §2.1, §3.4 | Đã chốt 17/12/2026 (Sang): gửi vị trí cho dịch vụ tuyến đường khi người dùng đã bật; khai Data safety |
| CQ-D24 | Giờ hiện tại theo máy chủ; làm mới 5 phút; đệm dự báo 30 phút | ontrip.md §1.2 | **Đã chốt 17/12/2026 như bản nháp:** như vậy |
| CQ-M01 | App tải thẳng lên kho ảnh là ngoại lệ mới của "chỉ qua Backend" (rule 09); sửa ADR hay tải qua Backend | media.md §2.1, §2.2 | Đã chốt hướng 17/12/2026 (Sang): tải thẳng lên Cloudinary. Còn viết và duyệt ADR |
| CQ-M02 | Bỏ toạ độ GPS ở kho ảnh, trên máy, hay cả hai | media.md §1.2, §2.1, §3.4 | Đã chốt 17/12/2026 (Sang): cả hai. Còn chọn package bỏ GPS trên máy (rule 02, license, bảo trì) |
| CQ-M03 | Kiểm nội dung loại ảnh nào | media.md §1.2 | Đã chốt 17/12/2026 (Sang): mọi loại trừ hoá đơn và ảnh gửi La Cà |
| CQ-M04 | Định dạng ảnh (HEIC), cạnh dài tối đa, "10 MB" tính thế nào | media.md §1.2, §2.1 | Mở, tạm JPEG, PNG, WebP, HEIC, HEIF; 2.048 px; 10.485.760 byte |
| CQ-M05 | Chữ ký 15 phút; ảnh chưa gắn xoá sau 24 giờ; kiểm quá 60 giây là lỗi | media.md §1.2, §2.2, §3.3 | Mở, tạm như vậy |
| CQ-M06 | URL ký có tự hết hạn không | media.md §1.2, §2.3 | Mở, tạm không; ẩn hoặc xoá thì đổi sang `private` |
| OQ-15 | Nguồn dự báo thời tiết theo giờ | ontrip.md §2.1 | Mở |
| CQ-E01 | Phân trang theo con trỏ cho danh sách cuộn vô tận | §1.5 · feed.md §2.1 | **22/12/2026: bỏ để khớp staging**, dùng offset (§1.5, §1.7). Bản 17/12 chốt con trỏ |
| CQ-E02 | Cách xếp tab "Dành cho bạn"; thứ tự chuyến chia sẻ | feed.md §2.1 · shared-trip.md §2.1 | **Đã chốt 17/12/2026**, giữ như bản nháp: Hợp điểm đến và sở thích rồi mới trước; nhiều lượt thích rồi mới trước |
| CQ-E03 | Bình luận 1.000 ký tự, hai tầng, không danh sách người thích, xoá tài khoản; lời kể check-in 2.000 ký tự | feed.md §2.4 · checkin.md §2.2 | **Sang chốt 23/12/2026: theo staging** (§1.7): bình luận tối đa 300 ký tự. Các ý còn lại giữ như bản chốt 17/12; lời kể check-in `[chưa có trên staging]`. Bản 17/12: 1.000 ký tự |
| CQ-E04 | Giới hạn tần suất dịch bài | feed.md §2.9 | **Đã chốt 17/12/2026**, giữ như bản nháp: Theo OQ-12 |
| CQ-E05 | Bộ mức "ai xem được" của bài: `public`, `followers`, `private`, bắt buộc chọn | feed.md §3.1 · checkin.md §1.2 | **Đã chốt 17/12/2026**, giữ như bản nháp |
| CQ-E06 | Bán kính "nơi gần chỗ đang đứng" khi check-in | checkin.md §2.1 | **Đã chốt 17/12/2026**, giữ như bản nháp: 2 km |
| CQ-E07 | Khoản chi tự tạo từ check-in: chia cho ai, gỡ chuyến có xoá khi đã sửa tay | checkin.md §2.2 → 2.4 | **Đã chốt 17/12/2026**, giữ như bản nháp: Chỉ người đăng; gỡ cả khi đã sửa tay |
| CQ-E08 | Ngày lịch của chuyến chưa kết thúc có lộ cho người lạ không | shared-trip.md §1.2, §2.2 | **Sang chốt 23/12/2026: theo staging** (§1.7): ngày đi theo công tắc `showDates` của chủ chuyến. Bản 17/12: luôn hiện ngày đi, không có công tắc (khác đề xuất giấu ngày) |
| CQ-E09 | Số người, ngày đi của chuyến chép; chủ chuyến có nhận thông báo khi có người chép | shared-trip.md §2.3 | **Sang chốt 23/12/2026: theo staging** (§1.7): staging hỏi ngày đi (`startDate`) và ngân sách (`budgetVnd`) khi chép. Bản 17/12: chép ngay, 1 người, ngày mai, không thông báo |
| CQ-E10 | Điểm chung gộp chấm sao và bốn tiêu chí check-in; nhận xét 500 ký tự; không cần đã đến nơi | place.md §1.2, §2.5 | **Đã chốt 17/12/2026**, giữ như bản nháp |
| CQ-E11 | Ảnh nơi lấy từ đâu ngoài bài check-in (B-06) | place.md §2.1 | **Đã chốt 17/12/2026**, giữ như bản nháp: Chỉ ảnh bài check-in |
| CQ-E12 | Trùng nơi (50 m và tên gần giống); hạn mức kiểm link, đóng góp; giữ đóng góp 12 tháng | place.md §2.8, §2.9 | **Đã chốt 17/12/2026**, giữ như bản nháp |
| CQ-E13 | Đóng góp có kèm ảnh (loại `contribution`) | place.md §2.9 | **Đã chốt 17/12/2026**, giữ như bản nháp: Có, tối đa 3 |
| CQ-E14 | Luật tên người dùng, đổi 1 lần mỗi 30 ngày, nền tảng liên kết, trả tên sau 30 ngày | profile.md §1.2, §2.2 | **Sang chốt 23/12/2026: theo staging** (§1.7): staging cho 3–30 ký tự `a–z 0–9 _`, không giới hạn số lần đổi. Bản 17/12: cho dấu chấm, danh sách giữ chỗ, đổi 1 lần mỗi 30 ngày |
| CQ-E15 | Hồ sơ `private` ẩn gì; theo dõi không cần chấp nhận; chuyến đi cùng; chỉ trả thành phố đã tới | profile.md §1.2, §2.7, §2.9 | **Đã chốt 17/12/2026**, giữ như bản nháp |
| CQ-E16 | Chặn trong chuyến chung; bài ẩn mở bằng đường dẫn; hạn mức chặn, báo cáo; `note` khi `other`; giữ báo cáo 12 tháng | safety.md §1.2, §2.1, §2.3, §2.6 | **Đã chốt 17/12/2026**, giữ như bản nháp |
| CQ-E17 | Bài đã ẩn vẫn ở Đã lưu; không lưu bài của mình; tối đa 1.000 mục; tác giả không thấy số lượt lưu | saved.md §1.2, §2.1 | **Sang chốt 23/12/2026: theo staging** (§1.7): staging trả `saveCount`; giới hạn 1.000 mục `[chưa có trên staging]`. Các ý còn lại giữ như bản chốt 17/12 |
| CQ-E18 | Ai đổi âm sang dương (Backend, khác PRD "app đổi"); tham gia tự lưu; người hồ sơ riêng tư chỉ được đếm; chuyến xa vẫn thêm được | event.md §1.2, §2.3 → 2.5 | **Đã chốt 17/12/2026**, giữ như bản nháp |
| CQ-E19 | Tìm gần đây lưu ở máy chủ; tìm người theo tên hiển thị; nguồn gợi ý; lớp "Lịch trình" ghim ở điểm dừng đầu tiên | search.md §1.2, §2.1 · discover-map.md §2.1 | **Đã chốt 17/12/2026**, giữ như bản nháp |
| CQ-E20 | Có đưa tour lên bản đồ khám phá không | discover-map.md §2.1 | **Đã chốt 17/12/2026: không**; bỏ `meetingPoint`, bản đồ 6 lớp (PRD FR-KP-66, RD-02 cần sửa) |
| CQ-E21 | Người mới vào nhóm chỉ thấy tin từ lúc vào; thu hồi bất kỳ lúc nào; nhóm một người gọi được La Cà; 30 tin mỗi phút; không có "đã xem" | chat.md §1.2, §2.3, §2.5, §2.7, §2.9 | **Đã chốt 17/12/2026**, giữ như bản nháp |
| CQ-E22 | App cần thêm thư viện WebSocket (`web_socket_channel`) ngoài `02-tech-stack.md` | realtime.md §2.1, §3 | **Đã chốt 17/12/2026: dùng WebSocket**; đã thêm dòng chờ ghim ở `02-tech-stack.md`, còn ADR giao thức |
| CQ-E23 | Hộp thông báo 90 ngày; loại tắt vẫn ghi hộp trừ `community`; chat không vào hộp; `plan.job.completed`, `event.changed` theo `tripChanges`; không đẩy `delayAndWeather`; đẩy chat chỉ "Tin nhắn mới" | notification.md §1.2, §1.4, §2.6 | **Đã chốt 17/12/2026**, giữ như bản nháp |
| OQ-25 | Nhà cung cấp dịch máy; có giữ nội dung gửi tới không | feed.md §3.5 | Sang chốt hướng 15/12 (dịch máy riêng); nhà cung cấp chốt ở ADR phía Backend |
| OQ-27 | Nhà cung cấp AI có giữ nội dung gửi đến không (ảnh, câu hỏi, lịch chuyến) | receipt.md §3.5, assistant.md §3.8, shared-trip.md §3.5, chat.md §3.6 | Mở, chờ ADR-E03 |
