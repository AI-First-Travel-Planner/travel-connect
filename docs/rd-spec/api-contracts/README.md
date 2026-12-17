# API contract nháp — RD (travel-connect)

> **Trạng thái: nháp đề xuất cho Backend**, chưa `signed`. Nguồn: [PRD.md](../PRD.md) v0.8 (88 FR), [USERFLOW.md](../USERFLOW.md), [FEATURE-LIST.md](../FEATURE-LIST.md) v1.5.
> App là CONSUMER, `afp-backend` là PROVIDER. Bản chính thức nằm ở `specs/afp-ecosystem/api-contracts/` (chỉ đọc ở repo này). Backend duyệt bản nháp này thì chuyển sang đó qua PR của repo spec, cùng dòng `registry.md` và `CASC-E`.
> Viết theo từng nhóm như PRD, mỗi nhóm dừng chờ Sang duyệt. Đã viết: **khung chung + nhóm A + nhóm B + nhóm C** (Lịch trình và trợ lý; nhóm C chờ duyệt).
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
| Hạn mức AI theo ngày, loại lên lịch | Mức do quản trị đặt `[chờ xác nhận — CQ-B05]`; đặt lại 00:00 giờ Việt Nam | `429 PLANNER_QUOTA_EXCEEDED` | plan.md §2.1, §2.7 · R-00.3, NFR-17 |
| Hạn mức AI theo ngày, loại trợ lý | Mặc định đề xuất 30 câu mỗi ngày (R-00.3, chưa đo); quản trị đổi ở AD-08; đặt lại 00:00 giờ Việt Nam | `429 ASSISTANT_QUOTA_EXCEEDED` | assistant.md §2.2, §2.11 · R-00.3, NFR-17 |
| Hạn mức AI theo ngày, loại quét hoá đơn | Khai ở nhóm D | Khai ở nhóm D | R-00.3, NFR-17 |
| Một lượt lên lịch chạy mỗi lúc cho mỗi người | 1 | `409 PLANNER_JOB_ALREADY_RUNNING` | plan.md §2.1 · R-03.1 |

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
| B | [trip.md](trip.md) | app | Nháp, chờ duyệt |
| B | [plan.md](plan.md) | app | Nháp, chờ duyệt |
| C | [itinerary.md](itinerary.md) | app | Nháp, chờ duyệt |
| C | [optimize.md](optimize.md) | app | Nháp, chờ duyệt |
| C | [tour.md](tour.md) | app | Nháp, chờ duyệt |
| C | [assistant.md](assistant.md) | app | Nháp, chờ duyệt |
| D → G | Chưa viết | | |

## 3. So với contract GĐ1 (nhóm A)

| Contract GĐ1 | Thay đổi đề xuất | Căn cứ |
|---|---|---|
| `account-api.md` §1.1: app gọi thẳng IdP để đăng ký, đăng nhập | Đi qua Backend, trả custom token (§1.2) | journal mục 47; BR-03; AC-TK-05 |
| `POST /account/password-reset-requests` trả `409 ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE` theo lý do | Luôn `202` cùng một kết quả | BR-03, AC-TK-04.1 |
| `web-account-deletion.md`: email không có tài khoản trả `404`; xác nhận bằng mã 6 số | Luôn `202`; xác nhận bằng liên kết dùng 24 giờ | BR-03, AC-TK-08.4 |
| `TravelProfile.preferredTransport` một giá trị | Hai danh sách: đi xa, đi gần | FR-TK-07, RD-73 |
| `emailVerification = not_required` cho Google | Google là `verified` | PRD Mục 5 vòng đời Tài khoản |

Các thay đổi trên là breaking với contract GĐ1. Backend nhận thì bump major cho `account-api.md` và `web-account-deletion.md`, kèm `CASC-E`.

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
| FR-AI-16 | `POST /trip/trips/from-narrative` · `POST /planner/trips/{tripId}/plan-jobs` · `GET /planner/quota` | trip.md §2.3 · plan.md §2.1, 2.7 |
| FR-AI-17 | `GET /trip/destinations` · `POST /trip/trips` · `POST /planner/trips/{tripId}/plan-jobs` | trip.md §2.1, 2.2 · plan.md §2.1 |
| FR-AI-18 | `GET /routing/destination-order` | trip.md §2.6 |
| FR-AI-19 | `GET /planner/plan-jobs/{jobId}` · `POST …/cancel` | plan.md §2.2, 2.3. Thông báo đẩy: chưa có contract |
| FR-AI-20 | `GET /planner/plan-jobs/{jobId}/options` · `POST /itinerary/trips/{tripId}/itinerary/selection`. Sửa phương án trước khi chọn: nhóm C | plan.md §2.4, 2.6 |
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
| CQ-B01 | Nguồn dữ liệu địa điểm và cách nạp cho điểm đến ngoài 6 nơi; điểm đến `limited` cho ít phương án hay lỗi | trip.md §2.1, §2.6 · plan.md §2.1 | Mở, tạm: `limited` vẫn chọn được, app nhắc dữ liệu còn ít |
| CQ-B02 | Độ dài tối đa của câu kể và `extraNarrative`; có nhắc "đừng nhập thông tin cá nhân" không | trip.md §2.3 · plan.md §2.1, §3.8 | Mở, tạm 500 ký tự |
| CQ-B03 | Ngày đi mặc định khi chỉ chọn số ngày; số ngày mặc định khi thiếu | trip.md §2.3 | Mở, tạm ngày mai theo `Asia/Ho_Chi_Minh`, 3 ngày |
| CQ-B04 | Quy đổi "Nhóm bạn", "Cả nhà" sang số người | trip.md §2.3 | Mở, app quy đổi, chưa có số |
| CQ-B05 | Mức hạn mức lượt lên lịch mỗi ngày, ai đặt, hiển thị ra sao | plan.md §2.1, §2.7 | Mở, tạm 5 lần lên lịch mỗi ngày theo PRD R-00.3 (chưa đo). Quản trị đổi ở AD-08 |
| CQ-B06 | Lưu phần sửa tay trên phương án chưa chọn (RD-63e): endpoint ở đâu | plan.md §2.4 | Mở, chờ nhóm C |
| CQ-B07 | Chuyến không có ngân sách: xếp hạng phương án theo gì, có "Vượt ngân sách" không | plan.md §2.4 | Mở, tạm theo tổng thấp nhất và không có dòng vượt |
| OQ-17 | Phương án chờ chọn giữ bao lâu | plan.md §2.4 | Mở, tạm không tự hết hạn như GĐ1 |
| OQ-18 | Báo phương án: lý do bắt buộc không; ai đọc báo cáo | plan.md §2.5 | Mở, tạm không bắt buộc, ≤ 1.000 ký tự |
| CQ-C01 | Thứ tự trong ngày độc lập với giờ hay suy từ giờ như GĐ1 | itinerary.md §2.6 | Mở, tạm độc lập, `position` riêng (AC-LT-25.3) |
| CQ-C02 | Hoàn tác do Backend giữ hay app tự gửi thao tác ngược | itinerary.md §2.19 | Mở, tạm Backend giữ 30 giây |
| CQ-C03 | Bỏ ràng buộc loại phương tiện nội thành, liên tỉnh của GĐ1 | itinerary.md §2.14 | Mở, tạm bỏ, 8 phương tiện cho mọi chặng |
| CQ-C04 | Nơi tuỳ chọn lưu và xoá cùng chuyến; chỗ ở là hoạt động có giờ | itinerary.md §2.3 | Mở |
| CQ-C05 | Thêm hoặc xoá ngày có đổi ngày về của chuyến | itinerary.md §2.11, 2.13 | Mở, tạm có, kèm `Trip.version` + 1 |
| CQ-C06 | Người sửa được thêm, chuyển, xoá ngày không | itinerary.md §2.11 → 2.13 | Mở, tạm chỉ Chủ chuyến thêm và xoá ngày |
| CQ-C07 | Tối ưu có dùng AI và tính hạn mức không | optimize.md §1.2 | Đã chốt 17/12/2026 (Sang): không dùng AI, không tính hạn mức |
| CQ-C08 | Hạn chờ tối ưu và thời gian giữ kết quả | optimize.md §1.2 | Mở, tạm 30 giây, giữ 24 giờ |
| CQ-C09 | Có đề xuất đổi hoạt động đã sửa tay không | optimize.md §2.1 | Mở, tạm có, người dùng quyết từng thay đổi |
| CQ-C10 | Bỏ một thay đổi mà thay đổi khác phụ thuộc vào nó | optimize.md §2.3 | Mở, tạm Backend bỏ theo và báo |
| CQ-C11 | Tour đã thêm vào lịch rồi bị ẩn: giữ bản chụp hay đọc lại | tour.md §2.2 | Mở, tạm giữ bản chụp |
| CQ-C12 | Thứ tự danh sách tour, thang điểm đánh giá (OQ-21) | tour.md §2.1, §3.1 | Mở, tạm quản trị đặt thứ tự, `rating = null` |
| CQ-C13 | Ảnh người dùng gửi cho La Cà: tải lên bằng dịch vụ nào, `mediaId` từ đâu | assistant.md §2.2 | Sang chốt hướng 17/12/2026: viết `media.md` sau nhóm D. Chờ |
| CQ-C14 | Giới hạn câu hỏi trợ lý, hạn 60 giây, một câu chờ mỗi cuộc, hạn đề xuất 24 giờ | assistant.md §1.2, §2.2 | Đã chốt 17/12/2026 (Sang): 1.000 ký tự, 60 giây, một câu, 24 giờ |
| CQ-C15 | `note` hoạt động có gửi cho AI không; số điều nhớ tối đa | assistant.md §3.8, §2.8 | Đã chốt 17/12/2026 (Sang): không gửi, tối đa 100 điều |
