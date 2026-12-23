---
version: v0.2-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-AI-16, 17, 18, 23
calls_ai: no
---
# trip.md — Chuyến đi: tạo, xem, sửa, thứ tự điểm đến (nhóm B, phần 1)

> Contract giữa app Android (bên gọi) và Backend (bên cung cấp) cho phần "chuyến đi" của nhóm B: kể một câu để tạo chuyến (RD-01), tự điền thông tin chuyến (RD-31), so thứ tự điểm đến, sửa chuyến đã có. Phần lên lịch bằng AI, chờ, huỷ, chọn phương án, báo phương án, lên lịch lại nằm ở [plan.md](plan.md). Danh sách và xoá chuyến thuộc nhóm D (RD-11), chưa viết.
> Quy ước gốc: [`_conventions.md`](../../../specs/afp-ecosystem/api-contracts/_conventions.md) v0.1. Quy ước chung của bộ nháp: [README.md](README.md) §1. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> Kế thừa contract GĐ1 đã ký `specs/afp-ecosystem/api-contracts/trip-api.md` v0.2 và `route-api.md` v0.2 §2.2. Mỗi endpoint có dòng "Khác GĐ1" nói rõ chỗ đổi; tổng hợp ở README §3.
> Contract này **không gọi AI**. Câu kể người dùng gõ chỉ được lưu ở đây; việc gửi câu kể cho AI xảy ra ở [plan.md](plan.md) §2.1.
> **Hai quyết định của chủ dự án ngày 17/12/2026** (journal `2026-12-17-contract-nhom-b-quyet-dinh.md`) tạo ra phần lớn chỗ khác GĐ1 của file này: điểm đến là nơi bất kỳ ở Việt Nam, ngân sách là số tiền VND nhập tay.

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-AI-16 | Kể một câu rồi lên lịch với AI | Tạo chuyến từ câu kể, số ngày, số người, ngân sách (§2.3) | Nút "Lên lịch với AI" mờ khi ô kể trống; bảng chọn ngày, người, ngân sách; điền sẵn từ thẻ ý tưởng; bỏ chọn khi chạm lại |
| FR-AI-17 | Tự điền thông tin chuyến | Kiểm hợp lệ và lưu chuyến "Chưa có lịch trình" (§2.2); tìm điểm đến (§2.1) | Giới hạn 5 điểm đến khi chọn, lịch tháng chặn ngày về quá 13 ngày sau ngày đi, hỏi "Bỏ thông tin vừa nhập?" |
| FR-AI-18 | So thứ tự điểm đến | Tính tổng giờ di chuyển của thứ tự đang có và thứ tự đề xuất (§2.6) | Ẩn dòng "Thứ tự điểm đến" khi chuyến chỉ có 1 điểm đến; để người dùng tự xếp lại |
| FR-AI-23 | Sửa chuyến đã có lịch | Đọc chuyến (§2.4), lưu thay đổi, gắn hoặc bỏ cờ "chưa khớp", bỏ lượt đang chạy (§2.5) | Cảnh báo trước khi lưu (RD-31i), hỏi "Bỏ phương án đang có?" (RD-31l), nút "Lưu thay đổi" mờ khi chưa đổi |

**AC chỉ ở app, không cần API:**
- AC-AI-16.1, 16.2, 16.3: trạng thái nút và ô chọn ở Trang chủ, máy chủ không biết.
- AC-AI-16.6: app biết hết lượt từ [plan.md](plan.md) §2.2 rồi tự thay ô kể.
- AC-AI-17.1, 17.3, 17.4, 17.8: app chặn ngay trên màn; máy chủ vẫn kiểm lại (xem §2.2) để không tin app.
- AC-AI-18.1: quyết định hiện dòng ở app theo số điểm đến.
- AC-AI-23.6: nút lưu mờ khi chưa đổi, so ở app.

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** surface `app`, domain `trip` (riêng §2.6 thuộc domain `routing`, giữ đúng đường dẫn GĐ1), tiền tố `/api/app/v1/` (`_conventions.md` §2).
- **Envelope:** thành công `{ "success": true, "data": … }`; danh sách thêm `pagination`; lỗi `{ "success": false, "error": { "code", "messageVi", "messageEn", "details": { "correlationId", "fieldErrors" } } }` (`_conventions.md` §3). App hiển thị `messageVi`; `messageEn` có thể `null`.
- **Header** (`_conventions.md` §5):

| Header | Khi nào gửi | Ghi chú |
|---|---|---|
| `Authorization: Bearer <ID token Firebase>` | Mọi endpoint của file này | Lấy từ SDK Firebase sau `signInWithCustomToken` (account.md §1.2) |
| `X-Correlation-Id` | Mọi lời gọi | UUIDv7 do app sinh; thiếu thì máy chủ sinh và trả lại |
| `Accept-Language` | Không bắt buộc | App chỉ có tiếng Việt, gửi `vi`. Máy chủ luôn trả cả `messageVi` và `messageEn` |
| `Idempotency-Key` | Mọi POST ở file này (§2.2, §2.3) | UUIDv7 do app sinh cho mỗi lần người dùng bấm; thử lại giữ nguyên key |

- **Xác thực:** Backend lấy mã tài khoản từ ID token, **không bao giờ** từ tham số app gửi.
- **Kiểm quyền theo đối tượng:** chuyến không thuộc người gọi trả `404 TRIP_NOT_FOUND`, như chuyến không tồn tại, để không lộ chuyến của người khác (GĐ1 R-03). Từ nhóm D, thành viên của chuyến chung đọc được chuyến nhưng chỉ Chủ chuyến sửa thông tin (OQ-19, AC-AI-23.7).
- **Thử lại:** GET thử lại khi lỗi mạng hoặc 5xx. POST chỉ thử lại với cùng `Idempotency-Key`. PATCH không dùng `Idempotency-Key`, dùng `version` (§2.5).
- **Kiểu dữ liệu** (`_conventions.md` §4): ID UUIDv7; ngày `YYYY-MM-DD`, giờ `HH:mm` theo múi giờ địa phương của chuyến; thời điểm ISO 8601 UTC; tiền VND số nguyên, tên field có hậu tố `Vnd`; field camelCase; enum snake_case; dữ liệu thiếu là `null`, không bao giờ `0` (BR-01).

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Chuyến đi (`Trip`) | Bản ghi chuyến của một tài khoản: điểm đến theo thứ tự, ngày, ngân sách, số người, tuỳ chọn |
| Điểm đến (`Destination`) | Một nơi ở Việt Nam người dùng chọn đi: tỉnh, thành phố hoặc địa danh. Từ 17/12/2026 là nơi bất kỳ, không còn 6 nơi cố định |
| Mức dữ liệu (`dataCoverage`) | Cho biết Backend có đủ dữ liệu địa điểm để AI lên lịch ở điểm đến đó hay không: `curated` đủ, `limited` hạn chế |
| Câu kể (`narrative`) | Một câu tự do người dùng gõ ở Trang chủ, ví dụ "Đà Lạt, thích cà phê và đi bộ" |
| Chuyến "Chưa có lịch trình" | Chuyến đã lưu nhưng chưa chọn phương án nào (`hasItinerary = false`) |
| Lượt lên lịch | Một lần AI tạo phương án cho chuyến, khai ở [plan.md](plan.md) |
| Chưa khớp (`itineraryMismatch`) | Lịch trình đã lưu không còn khớp ngày hoặc điểm đến mới của chuyến (AC-AI-23.2) |
| Chủ chuyến | Người tạo chuyến; từ nhóm D chuyến có thể có thành viên khác |

### 1.4 Luồng gọi theo chức năng

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Kể một câu (FR-AI-16) | RD-01 → RD-61 | Người dùng bấm "Lên lịch với AI": app gọi §2.3 tạo chuyến, rồi gọi [plan.md](plan.md) §2.1 với `tripId` vừa nhận. Nếu bước hai báo hết lượt hoặc đang có lượt chạy, chuyến vẫn nằm ở trạng thái "Chưa có lịch trình" |
| Tự điền, lưu để sau (FR-AI-17) | RD-31 → RD-11 | Gõ ô tìm điểm đến thì gọi §2.1. Khi có từ 2 điểm đến thì gọi §2.6. Bấm "Lưu, lên lịch sau" thì gọi §2.2, mở Chuyến đi của tôi |
| Tự điền, lên lịch ngay (FR-AI-17) | RD-31 → RD-61 | Gọi §2.2, rồi [plan.md](plan.md) §2.1 |
| Mở chuyến để xem hoặc sửa (FR-AI-23) | RD-31 | Gọi §2.4. App đọc `planning` để biết còn lượt đang chạy hoặc phương án chờ chọn |
| Lưu thay đổi chuyến (FR-AI-23) | RD-31i, 31k, 31l | Bấm "Lưu thay đổi": app gọi §2.5 kèm `version` vừa đọc. Có `planning` thì app hỏi "Bỏ phương án đang có?" trước khi gọi |
| Danh sách chuyến ở Trang chủ | RD-01 | Nhóm D khai `GET /api/app/v1/trip/trips`. Hiện dùng contract GĐ1 `trip-api.md` §2.3 |

## 2. Endpoint

### 2.0 Đối chiếu backend staging (22/12/2026)

| § | Staging | Ghi chú |
|---|---|---|
| 2.1 | `GET /trip/destinations?limit&offset` | Danh mục cố định, chưa có tham số tìm `q` và nơi bất kỳ (R-11.1 nạp dần). `Destination {id, code, name, timezone}` |
| 2.2 | Có, `201` | Body `TripRequest` của staging (`trip-api.md` v0.2 §3.2): `destinationIds, startDate, endDate, budgetVnd, departureTime, returnTime, travelerCount, interests, preferredTransport, intercityTransport…`. Bắt buộc `Idempotency-Key` |
| 2.3 | — | Tạo chuyến từ câu kể: chưa có |
| 2.4 | Có | `Trip` của staging có `planning {jobId, jobStatus, optionsPending}` |
| 2.5 | Có | `PATCH` kèm `version`. `spendingBudgetVnd` (CQ-D14): chưa có |
| 2.6 | `GET /routing/destination-order?destinationIds&intercityTransport` | `route-api.md` v0.2 §2.2 |

Shape: `trip-api.md` v0.2, `route-api.md` v0.2 (đã ký). Khi vênh, theo contract đã ký.


### 2.1 `GET /api/app/v1/trip/destinations` — danh mục điểm đến (staging: chưa tìm theo chữ)

- **Mục đích:** app lấy danh sách điểm đến để người dùng chọn ở RD-31c, có thể gõ chữ để lọc. Từ 17/12/2026 người dùng chọn được nơi bất kỳ ở Việt Nam, nên danh sách không còn là 6 nơi cố định mà là một danh mục tìm được theo tên.
- **Phủ:** AC-AI-17.1 (giới hạn 5 do app) · E-06 (danh sách nơi) · quyết định chủ dự án 17/12/2026.
- **Màn gọi và luồng:** RD-31c "Tìm thành phố, tỉnh" gọi khi mở và mỗi khi người dùng ngừng gõ 300 ms. Chọn xong thì app giữ `id` và `name` trong bộ nhớ, gửi `id` ở §2.2 và §2.5.
- **Auth:** Bearer. Khách chưa đăng nhập không tạo chuyến (GĐ1 PRD-GD1 §6).
- **Header:** `Authorization`.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| query | `q` | string | — | 0–60 ký tự; so khớp không phân biệt hoa thường và dấu | thường | Từ khoá tên điểm đến. Bỏ trống thì trả điểm đến phổ biến |
| query | `limit` | integer | — | 1–50, mặc định 20 | thường | Số dòng mỗi trang |
| query | `offset` | integer | — | ≥ 0, mặc định 0 | thường | Vị trí bắt đầu |

- **Response `200`:** danh sách `Destination` (§3.1) kèm `pagination`.

```json
{ "success": true, "data": [
  { "id": "01900000-0000-7000-8000-000000000004", "code": "da_lat", "name": "Đà Lạt", "province": "Lâm Đồng",
    "timezone": "Asia/Ho_Chi_Minh", "dataCoverage": "curated" },
  { "id": "01900000-0000-7000-8000-0000000000a7", "code": null, "name": "Huế", "province": "Thừa Thiên Huế",
    "timezone": "Asia/Ho_Chi_Minh", "dataCoverage": "limited" }
], "pagination": { "limit": 20, "offset": 0, "total": 2 } }
```

- **Quy tắc nghiệp vụ:**
  1. Backend trả điểm đến có `dataCoverage = curated` lên đầu, vì AI lên lịch tốt nhất ở đó; các điểm đến còn lại sắp theo độ khớp với `q`.
  2. Điểm đến `limited` vẫn chọn được. App hiện dòng nhắc "Dữ liệu địa điểm ở đây còn ít" ở thẻ điểm đến, để người dùng biết lịch có thể thiếu nơi. `[chờ xác nhận — CQ-B01: nguồn dữ liệu và cách nạp địa điểm ngoài 6 nơi]`
  3. Thứ tự giữa hai lần gọi cùng `q` là cố định, để phân trang không lặp hay sót dòng.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `AUTH_TOKEN_MISSING`, `AUTH_TOKEN_INVALID`, `AUTH_TOKEN_EXPIRED` | 401 | Token thiếu, sai, hết hạn | Làm mới token; hỏng thì mở RD-71f (AC-TK-05.3) |
| `ACCOUNT_NOT_REGISTERED` | 403 | Có token Google nhưng chưa đồng ý điều khoản | Mở RD-71h |
| `TRIP_QUERY_INVALID` | 422 | `q` quá 60 ký tự hoặc `limit`, `offset` ngoài khoảng | Không xảy ra khi app giới hạn ô gõ; báo lỗi chung |

- **Gọi lại và đồng thời:** GET tự idempotent. Nên bỏ qua kết quả cũ khi người dùng đã gõ tiếp (app huỷ lời gọi trước).
- **Dữ liệu và quyền riêng tư:** `q` là tên địa danh, không phải dữ liệu cá nhân. Backend không ghi log `q` kèm mã tài khoản.
- **Khác GĐ1:** **có, breaking với giả định "chỉ 6 điểm đến"** nhưng additive về hình dạng. GĐ1 trả đúng 6 dòng và không có tham số `q`. Bản này thêm `q`, thêm field `province` và `dataCoverage`, và danh mục không còn giới hạn 6. App cũ bỏ qua field lạ được. Hiện trạng Backend (commit 24ed059): bảng `destination` chỉ có 6 dòng (V5) và dữ liệu địa điểm chỉ có 6 nơi, nên endpoint này cần CR contract và sửa ADR-E04 trước khi làm.
- **Đã chốt 17/12/2026:** CQ-B01.

### 2.2 `POST /api/app/v1/trip/trips` — tạo chuyến từ thông tin đầy đủ

- **Mục đích:** lưu một chuyến người dùng đã điền đủ thông tin ở RD-31 (điểm đến, ngày đi và về, ngân sách, và các mục tuỳ chọn). Chuyến ra ở trạng thái "Chưa có lịch trình"; muốn lên lịch thì app gọi tiếp [plan.md](plan.md) §2.1.
- **Phủ:** AC-AI-17.2, 17.3, 17.4, 17.5, 17.6, 17.7, 17.9 · R-01.7, R-04.1, R-04.3 · BR-01.
- **Màn gọi và luồng:** RD-31 khi bấm "Lưu, lên lịch sau" (mở RD-11, báo "Đã lưu chuyến đi") hoặc "Lên lịch với AI" (gọi tiếp [plan.md](plan.md) §2.1, mở RD-61). Việc lưu không trừ lượt lên lịch (AC-AI-17.6).
- **Auth:** Bearer.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc, vì POST tạo dữ liệu.
- **Request:** `TripInput` (§3.2).

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `destinationIds` | UUIDv7[] | ✔ | 1–5 phần tử, không trùng, có thứ tự, không nhiều hơn số ngày | thường | Điểm đến theo thứ tự đi |
| body | `startDate` | `YYYY-MM-DD` | ✔ | Không trước hôm nay (giờ `Asia/Ho_Chi_Minh`) | thường | Ngày đi |
| body | `endDate` | `YYYY-MM-DD` | ✔ | ≥ `startDate`; ngày lịch ≤ 14 | thường | Ngày về |
| body | `budgetVnd` | integer | ✔ | > 0, không trần | thường | Tổng ngân sách cả chuyến. Nhập tay ở RD-31e (quyết định 17/12/2026) |
| body | `departureTime` | `HH:mm` \| null | — | Giờ địa phương | thường | Giờ đi |
| body | `returnTime` | `HH:mm` \| null | — | Chuyến trong ngày thì phải sau `departureTime` (AC-AI-17.4) | thường | Giờ về |
| body | `travelerCount` | integer \| null | — | 1–20 | thường | Số người. Bỏ trống thì hỏi lúc lên lịch (RD-31m) |
| body | `interests` | `Interest[]` \| null | — | 1–8, không trùng; `null` là để trống | thường | Sở thích. Để trống thì AI lấy từ hồ sơ du lịch (AC-AI-17.9) |
| body | `preferredTransport` | `TransportMode` \| null | — | Một giá trị | thường | Phương tiện đi gần |
| body | `intercityTransport` | `TransportMode` \| null | — | Chỉ `plane`, `train`, `coach`, `private_car` | thường | Phương tiện đi giữa các điểm đến |

```json
{
  "destinationIds": ["01900000-0000-7000-8000-000000000002", "01900000-0000-7000-8000-000000000003"],
  "startDate": "2027-01-10",
  "endDate": "2027-01-12",
  "budgetVnd": 10000000,
  "departureTime": null,
  "returnTime": "18:00",
  "travelerCount": null,
  "interests": ["food", "culture_history"],
  "preferredTransport": null,
  "intercityTransport": "private_car"
}
```

- **Response `201`:** `Trip` (§3.4), chuyến vừa tạo.

```json
{ "success": true, "data": {
  "id": "01900000-0000-7000-8000-0000000b0007",
  "version": 1,
  "narrative": null,
  "destinations": [
    { "destinationId": "01900000-0000-7000-8000-000000000002", "name": "Đà Nẵng", "order": 1, "dataCoverage": "curated" },
    { "destinationId": "01900000-0000-7000-8000-000000000003", "name": "Hội An", "order": 2, "dataCoverage": "curated" }
  ],
  "destinationsPending": false,
  "startDate": "2027-01-10", "endDate": "2027-01-12", "calendarDays": 3, "timezone": "Asia/Ho_Chi_Minh",
  "budgetVnd": 10000000, "departureTime": null, "returnTime": "18:00",
  "travelerCount": null, "interests": ["food", "culture_history"],
  "preferredTransport": null, "intercityTransport": "private_car",
  "hasItinerary": false, "itineraryMismatch": false, "itineraryMismatchReasons": [],
  "planning": null,
  "createdAt": "2026-12-17T08:00:00Z", "updatedAt": "2026-12-17T08:00:00Z"
} }
```

- **Quy tắc nghiệp vụ:**
  1. Backend kiểm toàn bộ điều kiện ở bảng "Kiểm hợp lệ" ngay cả khi app đã chặn, vì app có thể bản cũ hoặc bị sửa. Mọi lỗi trả cùng lúc trong `fieldErrors`; có lỗi thì không tạo chuyến.
  2. Hồ sơ du lịch trống không chặn việc tạo (GĐ1 AC-F07.2). Mọi mục tuỳ chọn để `null` vẫn tạo được.
  3. Mục tuỳ chọn để `null` thì Backend không điền thay vào chuyến; giá trị lấy từ hồ sơ được dùng lúc lên lịch (xem GĐ1 `trip-api.md` §3.3) và app hiện "lấy từ hồ sơ" (R-04.1).
- **Kiểm hợp lệ:**

| Điều kiện | fieldError `code` | `field` | Nguồn |
|---|---|---|---|
| Thiếu trường bắt buộc | `TRIP_FIELD_REQUIRED` | trường thiếu | AC-AI-17.5 |
| Sai định dạng ngày hoặc giờ | `TRIP_FIELD_FORMAT_INVALID` | trường sai | — |
| `startDate` trước hôm nay | `TRIP_START_DATE_IN_PAST` | `startDate` | GĐ1 AC-F10.4 |
| `endDate` trước `startDate` | `TRIP_END_BEFORE_START` | `endDate` | GĐ1 AC-F10.4 |
| Quá 14 ngày lịch | `TRIP_TOO_MANY_DAYS` | `endDate` | AC-AI-17.3 |
| Ít hơn 1 hoặc hơn 5 điểm đến | `TRIP_DESTINATION_COUNT_INVALID` | `destinationIds` | AC-AI-17.1 |
| Điểm đến không có trong danh mục §2.1 | `TRIP_DESTINATION_NOT_SUPPORTED` | `destinationIds[i]` | E-06 |
| Số điểm đến lớn hơn số ngày | `TRIP_DESTINATIONS_EXCEED_DAYS` | `destinationIds` | AC-AI-17.2 |
| Một điểm đến xuất hiện hai lần | `TRIP_DESTINATION_DUPLICATED` | `destinationIds[i]` | GĐ1 CQ-TR-01 |
| `budgetVnd` ≤ 0 | `TRIP_BUDGET_NOT_POSITIVE` | `budgetVnd` | FL-04 |
| `travelerCount` ngoài 1–20 | `TRIP_TRAVELER_COUNT_OUT_OF_RANGE` | `travelerCount` | GĐ1 AC-F11.3 |
| Chuyến trong ngày có `returnTime` không sau `departureTime` | `TRIP_RETURN_BEFORE_DEPARTURE` | `returnTime` | AC-AI-17.4 |
| `interests` là mảng rỗng | `TRIP_INTERESTS_EMPTY` | `interests` | GĐ1 (để trống gửi `null`) |
| Giá trị enum lạ | `TRIP_ENUM_INVALID` | trường sai | GĐ1 AC-F07.6 |

- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `TRIP_VALIDATION_FAILED` | 422 | Có ít nhất một lỗi ở bảng trên | Đọc `details.fieldErrors`, hiện lỗi dưới từng ô; câu "Số điểm đến không được nhiều hơn số ngày của chuyến đi (N ngày)." hiện ngay dưới hàng điểm đến (AC-AI-17.2) |
| `COMMON_IDEMPOTENCY_KEY_REQUIRED` | 400 | Thiếu `Idempotency-Key` | Lỗi lập trình; sinh key rồi gửi lại |
| `COMMON_IDEMPOTENCY_IN_PROGRESS` | 409 | Cùng key đang được xử lý | Đợi 1 giây, gửi lại cùng key |
| `AUTH_TOKEN_*` | 401 | Token sai hoặc hết hạn | Như §2.1 |
| `ACCOUNT_NOT_REGISTERED` | 403 | Chưa đồng ý điều khoản | Mở RD-71h |

- **Gọi lại và đồng thời:**
  - Idempotency: gọi lại cùng `Idempotency-Key` thì nhận lại đúng chuyến đã tạo, không tạo bản thứ hai (GĐ1 NFR-GD1-06). Kho key giữ 24 giờ.
  - Đồng thời: hai request khác key tạo hai chuyến khác nhau; không có ràng buộc duy nhất giữa các chuyến.
- **Dữ liệu và quyền riêng tư:** không gửi dữ liệu ra dịch vụ ngoài ở endpoint này. Ngày đi và điểm đến thuộc loại dữ liệu chuyến đi của người dùng; không ghi log cùng mã tài khoản.
- **Khác GĐ1:** thêm `intercityTransport` vào ví dụ (đã có ở GĐ1 v0.2), thêm mã `TRIP_RETURN_BEFORE_DEPARTURE` đóng GĐ1 CQ-TR-06 (chặn, theo AC-AI-17.4), thêm `narrative`, `destinationsPending`, `dataCoverage` ở response. Những thay đổi này là **additive**. Điểm đến nay là nơi bất kỳ (xem §2.1) — cần CR.

### 2.3 `POST /api/app/v1/trip/trips/from-narrative` — tạo chuyến từ câu kể `[chưa có trên staging]`

- **Mục đích:** ở Trang chủ người dùng gõ một câu, chọn ngày đi và số ngày, có thể chọn thêm số người, ngân sách. Endpoint này tạo ra một chuyến "Chưa có lịch trình" từ chừng đó thông tin; AI chọn điểm đến và lập phương án ở bước lên lịch kế tiếp. Tách riêng khỏi §2.2 vì chuyến từ câu kể chưa có điểm đến và không bắt buộc ngân sách.
- **Phủ:** AC-AI-16.4, 16.7, 16.8 · R-03.2, R-03.3 · OQ-16.
- **Màn gọi và luồng:** RD-01 khi bấm "Lên lịch với AI". App gọi endpoint này, nhận `tripId`, rồi gọi [plan.md](plan.md) §2.1 và mở RD-61. Câu kể được lưu để lần lên lịch lại sau vẫn dùng (AC-AI-22.1 có ô "Hoặc kể thêm cho AI").
- **Auth:** Bearer.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `narrative` | string | ✔ | 1–500 ký tự sau khi bỏ khoảng trắng hai đầu `[Sang chốt 18/12/2026 — CQ-B02]` | PII | Câu kể. Có thể chứa tên, nơi ở nên coi là dữ liệu cá nhân; app có dòng nhắc người dùng đừng nhập thông tin cá nhân |
| body | `durationDays` | integer | ✔ | 1–14; app chỉ cho 1–5 và "1 tuần" (= 7) | thường | Số ngày. Bắt buộc `[Sang chốt 18/12/2026 — CQ-B03]` |
| body | `startDate` | `YYYY-MM-DD` | ✔ | Không trước hôm nay (giờ `Asia/Ho_Chi_Minh`) | thường | Ngày đi. Bắt buộc, Backend không tự điền `[Sang chốt 18/12/2026 — CQ-B03]` |
| body | `travelerCount` | integer \| null | — | 1–20; "Một mình" = 1, "2 người" = 2, chọn "Nhóm bạn" hoặc "Cả nhà" thì app **bắt buộc hỏi số người cụ thể** rồi gửi số đó, không tự quy đổi `[Sang chốt 18/12/2026 — CQ-B04]` | thường | Số người |
| body | `budgetVnd` | integer \| null | — | > 0 nếu có | thường | Ngân sách **lịch** (đầu vào cho AI và so "vượt ngân sách" của chi phí lịch). Bỏ trống thì `null`, hiện "chưa xác định" (BR-01) |

```json
{
  "narrative": "Đà Lạt, thích cà phê và đi bộ",
  "durationDays": 3,
  "startDate": "2026-12-18",
  "travelerCount": 2,
  "budgetVnd": 3000000
}
```

- **Response `201`:** `Trip` (§3.4) với `destinations` có thể rỗng, `destinationsPending = true` khi câu kể chưa nêu điểm đến.

```json
{ "success": true, "data": {
  "id": "01900000-0000-7000-8000-0000000b0008",
  "version": 1,
  "narrative": "Đà Lạt, thích cà phê và đi bộ",
  "destinations": [],
  "destinationsPending": true,
  "startDate": "2026-12-18", "endDate": "2026-12-20", "calendarDays": 3, "timezone": "Asia/Ho_Chi_Minh",
  "budgetVnd": 3000000, "departureTime": null, "returnTime": null,
  "travelerCount": 2, "interests": null,
  "preferredTransport": null, "intercityTransport": null,
  "hasItinerary": false, "itineraryMismatch": false, "itineraryMismatchReasons": [],
  "planning": null,
  "createdAt": "2026-12-17T08:05:00Z", "updatedAt": "2026-12-17T08:05:00Z"
} }
```

- **Quy tắc nghiệp vụ:**
  1. Backend chỉ lưu câu kể và các giá trị người dùng chọn; **không gọi AI ở bước này**, nên tạo chuyến không tốn lượt (AC-AI-17.6 đi cùng tinh thần). Việc trừ lượt xảy ra ở [plan.md](plan.md) §2.1.
  2. Backend không tự suy điểm đến từ câu kể ở endpoint này. `destinations` để rỗng và `destinationsPending = true`; điểm đến do AI chọn ở lượt lên lịch và mỗi phương án ghi rõ điểm đến đã chọn (AC-AI-16.8, OQ-16). Chọn phương án thì chuyến lấy điểm đến của phương án đó ([plan.md](plan.md) §2.5).
  3. `endDate = startDate + durationDays − 1`. Thiếu `startDate` hoặc `durationDays` ⇒ `422`, fieldError `TRIP_FIELD_REQUIRED`; Backend không tự điền ngày mai hay 3 ngày (Sang chốt 18/12/2026, CQ-B03). App giữ nút "Lên lịch với AI" mờ tới khi đủ câu kể, ngày đi, số ngày. Khác PRD v0.8 FR-AI-16 (chỉ bắt buộc câu kể, AC-AI-16.1) và RD-01 chưa có ô chọn ngày đi: cần sửa PRD và vẽ lại trước khi dựng.
  4. Người dùng **không chọn mục nào** ở ô "Mấy người": `travelerCount = null`, chuyến vẫn tạo; app hỏi số người một lần ở RD-31m, bỏ qua thì chi phí ghi "tạm tính 1 người" (AC-AI-16.7, R-03.2).
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `TRIP_VALIDATION_FAILED` | 422 | `narrative` trống hoặc quá dài, `durationDays` thiếu hoặc ngoài 1–14, `startDate` thiếu hoặc trong quá khứ, `travelerCount` ngoài 1–20, `budgetVnd` ≤ 0 | Đọc `fieldErrors`; với `narrative` thì giữ nguyên câu người dùng gõ |
| `COMMON_IDEMPOTENCY_KEY_REQUIRED`, `COMMON_IDEMPOTENCY_IN_PROGRESS` | 400, 409 | Như §2.2 | Như §2.2 |
| `AUTH_TOKEN_*`, `ACCOUNT_NOT_REGISTERED` | 401, 403 | Như §2.2 | Như §2.2 |

- **Gọi lại và đồng thời:** Idempotency như §2.2: cùng key trả lại cùng chuyến, không tạo bản hai. Hai lần bấm nhanh liên tiếp dùng chung một key nên không sinh hai chuyến.
- **Dữ liệu và quyền riêng tư:** `narrative` là `PII`: không ghi log, không gửi cho dịch vụ nào ở endpoint này. Nó chỉ được gửi cho AI ở [plan.md](plan.md) §2.1, nơi contract khai rõ. Câu kể được lưu cùng chuyến và xoá cùng chuyến hoặc cùng tài khoản (§3 Lưu trữ).
- **Khác GĐ1:** **endpoint mới**, GĐ1 không có. Additive. Hiện trạng Backend (24ed059): chưa có; `TripInput` GĐ1 bắt buộc `destinationIds` và `startDate`, `endDate` nên cần CR contract `trip-api` (TINH-NANG, RD-01 "Lệch cần xử lý").
- **Đã chốt 18/12/2026:** CQ-B02, CQ-B03, CQ-B04.

### 2.4 `GET /api/app/v1/trip/trips/{tripId}` — xem chi tiết chuyến

- **Mục đích:** app đọc một chuyến để hiện thông tin ở RD-31, để biết `planning` (còn lượt đang chạy hoặc phương án chờ chọn) và để mở lại trạng thái chờ AI từ máy chủ khi người dùng thoát app rồi quay lại (AC-AI-19.1, R-03.3).
- **Phủ:** AC-AI-19.1 · AC-AI-23.1 → 23.5 (đọc trạng thái) · GĐ1 AC-F26.2 → F26.5.
- **Màn gọi và luồng:** RD-31 khi mở chuyến có sẵn; RD-61 và RD-11 khi mở lại chuyến đang chờ. Dùng `version` ở đây cho lần `PATCH` kế tiếp (§2.5).
- **Auth:** Bearer. Chuyến không thuộc người gọi: `404 TRIP_NOT_FOUND`.
- **Header:** `Authorization`.
- **Request:** không có tham số ngoài `tripId` (UUIDv7) trên đường dẫn.
- **Response `200`:** `Trip` (§3.4).

```json
{ "success": true, "data": {
  "id": "01900000-0000-7000-8000-0000000b0001",
  "version": 4,
  "narrative": null,
  "destinations": [
    { "destinationId": "01900000-0000-7000-8000-000000000002", "name": "Đà Nẵng", "order": 1, "dataCoverage": "curated" },
    { "destinationId": "01900000-0000-7000-8000-000000000003", "name": "Hội An", "order": 2, "dataCoverage": "curated" }
  ],
  "destinationsPending": false,
  "startDate": "2027-01-10", "endDate": "2027-01-13", "calendarDays": 4, "timezone": "Asia/Ho_Chi_Minh",
  "budgetVnd": 10000000, "departureTime": null, "returnTime": "18:00",
  "travelerCount": 3, "interests": ["food", "culture_history"],
  "preferredTransport": null, "intercityTransport": "private_car",
  "hasItinerary": true, "itineraryMismatch": true, "itineraryMismatchReasons": ["dates_changed"],
  "planning": { "jobId": "01900000-0000-7000-8000-0000000c0002", "jobStatus": "running", "optionsPending": false },
  "createdAt": "2026-12-10T07:00:00Z", "updatedAt": "2026-12-17T09:12:00Z"
} }
```

- **Quy tắc nghiệp vụ:**
  1. `planning` là lượt lên lịch gần nhất chưa kết thúc vòng đời: đang chạy, hoặc đã xong và còn phương án chờ chọn. Không có thì `null`.
  2. `itineraryMismatch` bật khi chuyến đã có lịch trình mà ngày hoặc điểm đến bị sửa khác lúc lịch được lập; `itineraryMismatchReasons` nói lý do (AC-AI-23.2).
  3. Chuyến chưa có điểm đến vì AI sẽ chọn có `destinationsPending = true` và `destinations = []`.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `TRIP_NOT_FOUND` | 404 | Không có chuyến, đã xoá, hoặc của người khác | Về RD-11, báo chuyến không còn |
| `AUTH_TOKEN_*`, `ACCOUNT_NOT_REGISTERED` | 401, 403 | Như §2.1 | Như §2.1 |

- **Gọi lại và đồng thời:** GET tự idempotent. App hỏi lại khi quay về từ nền để thấy `planning` mới.
- **Dữ liệu và quyền riêng tư:** `narrative` chỉ trả cho chủ chuyến; không ghi log.
- **Khác GĐ1:** **additive**: thêm `narrative`, `destinationsPending` và `destinations[].dataCoverage`. Hiện trạng Backend (24ed059): endpoint có; các field thêm chưa có.

### 2.5 `PATCH /api/app/v1/trip/trips/{tripId}` — sửa thông tin chuyến

- **Mục đích:** lưu thay đổi người dùng làm ở RD-31 trên một chuyến có sẵn: đổi điểm đến, ngày, ngân sách, số người, tuỳ chọn. Sửa thông tin **không tự đổi lịch trình** (AC-AI-23); lịch cũ giữ nguyên và bị đánh dấu "chưa khớp" khi ngày hoặc điểm đến khác đi.
- **Phủ:** AC-AI-23.1 → 23.5, 23.7 · AC-AI-19.10 · R-03.12, R-04.4, R-04.5 · OQ-19, OQ-20.
- **Màn gọi và luồng:** RD-31 khi bấm "Lưu thay đổi". Trước đó app gọi §2.4. Nếu `planning` khác `null` và thay đổi chạm ngày, điểm đến, ngân sách hoặc số người, app hiện hộp "Bỏ phương án đang có?" trước (AC-AI-23.5), chỉ gọi khi người dùng chọn "Lưu và bỏ phương án".
- **Auth:** Bearer. Chỉ Chủ chuyến được sửa thông tin chuyến (OQ-19); Người sửa và Người xem nhận `403 TRIP_NOT_OWNER` (AC-AI-23.7). `[vai trò và nhật ký khai ở collab.md]`
- **Header:** `Authorization`; `Content-Type: application/merge-patch+json`. Không cần `Idempotency-Key` vì `version` đã chặn ghi hai lần.
- **Request:** `version` (bắt buộc) cộng bất kỳ field nào của `TripInput` §3.2, `narrative`, và `spendingBudgetVnd` (integer > 0 hoặc `null`; ngân sách **chi tiêu thực** của tab Chi tiêu, riêng với `budgetVnd`, CQ-D14; chỉ đặt được ở endpoint này, không có lúc tạo chuyến). Field vắng thì giữ nguyên; field tuỳ chọn gửi `null` thì xoá giá trị; `destinationIds` thay cả mảng, đổi thứ tự là gửi mảng theo thứ tự mới.

```json
{ "version": 4, "endDate": "2027-01-14", "travelerCount": 3 }
```

- **Response `200`:** `Trip` sau khi sửa, `version` tăng 1.
- **Quy tắc nghiệp vụ:**
  1. Backend kiểm hợp lệ như §2.2 trên chuyến **sau khi sửa**. `TRIP_START_DATE_IN_PAST` chỉ kiểm khi request có `startDate`, để chuyến đã bắt đầu vẫn sửa được ngân sách và số người (GĐ1 CQ-TR-03).
  2. Hiệu ứng, thực hiện trong cùng một giao dịch:

| Thay đổi | Chuyến đã có lịch trình | Có lượt đang chạy hoặc phương án chờ chọn | Nguồn |
|---|---|---|---|
| `startDate`, `endDate`, `destinationIds` (kể cả đổi thứ tự) | Lịch giữ nguyên; `itineraryMismatch = true`, ghi lý do. Backend không tự sửa lịch | Lượt đang chạy bị huỷ (`cancelReason = trip_changed`), lượt được trả lại, phương án chờ chọn bị bỏ | AC-AI-23.1, 23.2, 19.10 · R-03.12 |
| `budgetVnd`, `travelerCount` | Hoạt động giữ nguyên; chi phí và số tiền vượt tính lại khi đọc lịch | Như trên | AC-AI-23.4, 23.5 |
| `spendingBudgetVnd` | Không ảnh hưởng lịch, chi phí ước tính | Không huỷ lượt, không bỏ phương án | CQ-D14 |
| `departureTime`, `returnTime`, `interests`, `preferredTransport`, `intercityTransport`, `narrative` | Không đổi lịch, không gắn "chưa khớp" | Không huỷ lượt `[chờ xác nhận — GĐ1 CQ-TR-04]` | AC-AI-23.4 |

  3. Đổi `startDate`, `endDate`, `destinationIds` về đúng giá trị lúc lịch được lập thì Backend bỏ cờ "chưa khớp" (AC-AI-23.3).
  4. Chỉ sửa `narrative` hoặc tuỳ chọn khi đang có lượt chạy thì không bỏ lượt, vì kết quả của lượt đó không phụ thuộc vào các field ấy ngoài `narrative` đã gửi cho AI; app nên hỏi người dùng nếu muốn lên lịch lại.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `TRIP_VALIDATION_FAILED` | 422 | Dữ liệu sau khi sửa không hợp lệ | Như §2.2 |
| `TRIP_NOT_FOUND` | 404 | Chuyến không có hoặc của người khác | Như §2.4 |
| `TRIP_NOT_OWNER` | 403 | Người gọi không phải Chủ chuyến | Chuyển Thông tin chuyến sang chỉ đọc, ẩn nút lưu |
| `TRIP_VERSION_CONFLICT` | 409 | `version` không phải bản mới nhất, vì đã sửa từ thiết bị khác | Gọi lại §2.4, so với bản đang sửa, không ghi đè, hỏi người dùng. `details.currentVersion` cho biết bản hiện tại |
| `COMMON_VALIDATION_FAILED` | 422 | Thiếu `version` | Lỗi lập trình |

- **Gọi lại và đồng thời:**
  - Idempotency: gửi lại cùng body với `version` cũ thì nhận `409 TRIP_VERSION_CONFLICT`; app gọi lại §2.4 để thấy lần lưu đã thành công, không cần `Idempotency-Key`.
  - Đồng thời: hai thiết bị sửa cùng lúc thì chỉ một bên thắng; bên kia nhận `409` (GĐ1 OQ-25).
- **Dữ liệu và quyền riêng tư:** như §2.2 và §2.3 cho `narrative`. Backend không ghi log nội dung sửa.
- **Khác GĐ1:** **additive**: thêm `narrative`, mã `TRIP_NOT_OWNER` (vai trò khai ở collab.md), trả lại lượt khi bị bỏ (OQ-20 đã chốt 15/12). Hiện trạng Backend (24ed059): PATCH merge-patch có `version` đã chạy; hai mục thêm chưa có.

### 2.6 `GET /api/app/v1/routing/destination-order` — đề xuất thứ tự điểm đến

- **Mục đích:** với chuyến có từ 2 điểm đến, app so thứ tự người dùng nhập với thứ tự đề xuất có tổng giờ di chuyển ngắn nhất, để người dùng chọn dùng đề xuất hay tự xếp. Dùng được cả trước khi lưu chuyến (RD-31 đang điền) và khi sửa.
- **Phủ:** AC-AI-18.2, 18.3, 18.4, 18.5 · R-04.2 · BR-01.
- **Màn gọi và luồng:** RD-31f khi người dùng mở dòng "Thứ tự điểm đến". Người dùng chọn đề xuất hoặc tự xếp, bấm "Dùng" thì app đổi thứ tự trong form (khi chưa lưu) hoặc gọi §2.5 (khi đã lưu). Không gọi AI, không trừ lượt (AC-AI-18.5).
- **Auth:** Bearer.
- **Header:** `Authorization`.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| query | `destinationIds` | UUIDv7, ngăn bằng dấu phẩy | ✔ | 2–5 id có trong danh mục §2.1, không trùng, theo thứ tự người dùng nhập | thường | Điểm đến theo thứ tự đang có |
| query | `intercityTransport` | enum | ✔ | `plane`, `train`, `coach`, `private_car` | thường | Phương tiện đi giữa các điểm đến; chọn riêng với phương tiện trong thành phố |

- **Response `200`:** `DestinationOrderSuggestion` (§3.3).

```json
{ "success": true, "data": {
  "status": "suggested",
  "intercityTransport": "plane",
  "inputOrder": ["01900000-0000-7000-8000-000000000001", "01900000-0000-7000-8000-000000000005", "01900000-0000-7000-8000-000000000002"],
  "suggestedOrder": ["01900000-0000-7000-8000-000000000001", "01900000-0000-7000-8000-000000000002", "01900000-0000-7000-8000-000000000005"],
  "inputTotalTravelMinutes": 300,
  "suggestedTotalTravelMinutes": 215,
  "source": { "name": "Bảng chặng liên tỉnh", "isEstimate": true, "updatedAt": "2026-12-09T00:00:00Z" }
} }
```

- **Quy tắc nghiệp vụ:**
  1. Tổng đề xuất không lớn hơn tổng thứ tự nhập. Thứ tự nhập đã ngắn nhất thì `suggestedOrder` bằng `inputOrder` (AC-AI-18.3).
  2. Thời gian mỗi cặp lấy từ bảng chặng liên tỉnh theo chiều đi và đúng `intercityTransport`, cùng nguồn với chặng liên tỉnh của lịch trình. Tổng cộng các cặp liền nhau, không tính chặng quay về.
  3. Thiếu thời gian của bất kỳ cặp nào ở thứ tự nhập thì `status = insufficient_data`, `suggestedOrder = null`, hai tổng bằng `null`. Backend không dùng giờ của phương tiện khác để thay. App giữ thứ tự đang có và hiện tổng "chưa xác định" (AC-AI-18.4, BR-01). **Với điểm đến mới ngoài 6 nơi, hầu như mọi cặp chưa có dữ liệu nên kết quả thường là `insufficient_data`**; đây là hành vi đúng, không phải lỗi `[Sang chốt 17/12/2026 — CQ-B01]`.
  4. Không gọi AI, không gọi dịch vụ tuyến đường lúc xử lý; không gửi dữ liệu tài khoản ra ngoài. Giờ di chuyển làm tròn 15 phút ở lớp hiển thị (AC-AI-18.2).
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `ROUTING_ORDER_NOT_APPLICABLE` | 422 | Ít hơn 2 điểm đến | Không xảy ra vì app ẩn dòng này khi có 1 điểm đến (AC-AI-18.1) |
| `ROUTING_QUERY_INVALID` | 422 | Id lạ, trùng, quá 5, thiếu hoặc sai `intercityTransport` | Báo lỗi chung, giữ thứ tự đang có |
| `AUTH_TOKEN_*`, `ACCOUNT_NOT_REGISTERED` | 401, 403 | Như §2.1 | Như §2.1 |

- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** chỉ gửi id điểm đến, không có dữ liệu cá nhân. Không ghi log theo mã tài khoản.
- **Khác GĐ1:** không về hình dạng. Khác ở **phạm vi dữ liệu**: danh mục điểm đến mở rộng làm tăng tỉ lệ `insufficient_data`. Hiện trạng Backend (24ed059): endpoint có và chạy với 6 điểm đến.

## 3. Mô hình dữ liệu

### 3.1 `Destination`

Một điểm đến trong danh mục, endpoint §2.1 trả.

| Field | Kiểu | Null | Nghĩa của null | Ràng buộc | Phân loại | Nguồn | Mô tả |
|---|---|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | Ổn định giữa các môi trường | thường | máy chủ | Mã điểm đến |
| `code` | string | ✔ | Điểm đến ngoài 6 nơi ban đầu chưa có mã kỹ thuật | snake_case | thường | máy chủ | Mã kỹ thuật; 6 nơi đầu: `ha_noi`, `da_nang`, `hoi_an`, `da_lat`, `tp_hcm`, `vung_tau` |
| `name` | string | — | | ≤ 100 ký tự | thường | máy chủ | Tên hiển thị |
| `province` | string | ✔ | Chưa rõ tỉnh | | thường | máy chủ | Tỉnh hoặc thành phố chứa điểm đến, để phân biệt nơi trùng tên |
| `timezone` | IANA | — | | `Asia/Ho_Chi_Minh` | thường | máy chủ | Múi giờ |
| `dataCoverage` | enum | — | | `curated` · `limited` | thường | máy chủ tính | Mức dữ liệu địa điểm cho AI |

### 3.2 `TripInput`

Thân request của §2.2 và các field sửa được ở §2.5 (bảng ở §2.2). Ngoài ra §2.5 nhận thêm `narrative` (string ≤ 500, nullable) và `version`.

### 3.3 `DestinationOrderSuggestion`

Endpoint §2.6 trả.

| Field | Kiểu | Null | Nghĩa của null | Nguồn | Mô tả |
|---|---|---|---|---|---|
| `status` | enum | — | | máy chủ tính | `suggested` · `insufficient_data` |
| `intercityTransport` | enum | — | | người nhập | Như request |
| `inputOrder` | UUIDv7[] | — | | người nhập | Như request |
| `suggestedOrder` | UUIDv7[] | ✔ | `insufficient_data`: không đủ dữ liệu để đề xuất | máy chủ tính | Thứ tự đề xuất |
| `inputTotalTravelMinutes` | integer | ✔ | Thiếu thời gian của một cặp | máy chủ tính | Tổng phút theo thứ tự nhập |
| `suggestedTotalTravelMinutes` | integer | ✔ | Như trên | máy chủ tính | Tổng phút theo thứ tự đề xuất; ≤ tổng nhập |
| `source` | `{ name, isEstimate, updatedAt }` | — | | bên ngoài | `isEstimate` luôn `true` (NFR-ATP-05); `updatedAt` là mới nhất trong các dòng bảng đã dùng, `null` khi `insufficient_data` |

### 3.4 `Trip`

Chuyến đi, các endpoint §2.2 → §2.5 trả. Gồm các field của `TripInput` (trừ `destinationIds`) cộng:

| Field | Kiểu | Null | Nghĩa của null | Ràng buộc | Phân loại | Nguồn | Mô tả |
|---|---|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | | thường | máy chủ | Mã chuyến |
| `version` | integer | — | | ≥ 1 | thường | máy chủ | Tăng 1 mỗi lần sửa (GĐ1 OQ-25) |
| `narrative` | string | ✔ | Chuyến tạo từ form đầy đủ, không có câu kể | ≤ 500 | PII | người nhập | Câu kể gốc |
| `destinations` | `{ destinationId, name, order, dataCoverage }[]` | — | | 0–5; rỗng khi `destinationsPending` | thường | máy chủ | Điểm đến theo thứ tự |
| `destinationsPending` | boolean | — | | | thường | máy chủ tính | `true` khi AI sẽ chọn điểm đến ở lượt lên lịch (AC-AI-16.8) |
| `startDate`, `endDate` | `YYYY-MM-DD` | — | | | thường | người nhập hoặc máy chủ | Ngày đi và về |
| `calendarDays` | integer | — | | 1–14 | thường | máy chủ tính | Số ngày lịch |
| `timezone` | IANA | — | | | thường | máy chủ | `Asia/Ho_Chi_Minh` |
| `budgetVnd` | integer | ✔ | Chuyến từ câu kể không nhập ngân sách: hiện "chưa xác định" | > 0 nếu có | thường | người nhập | Ngân sách lịch (cho AI) |
| `spendingBudgetVnd` | integer | ✔ | Chưa đặt ngân sách chi tiêu | > 0 nếu có | thường | Chủ chuyến | Ngân sách chi tiêu thực của tab Chi tiêu (CQ-D14). Không dùng cho AI |
| `hasItinerary` | boolean | — | | | thường | máy chủ tính | Đã chọn phương án |
| `itineraryMismatch` | boolean | — | | | thường | máy chủ tính | Lịch lệch thông tin chuyến |
| `itineraryMismatchReasons` | enum[] | — | | rỗng khi không lệch | thường | máy chủ tính | `dates_changed` · `destinations_changed` · `destination_order_changed` |
| `planning` | `PlanningSummary` \| null | ✔ | Không có lượt chưa kết thúc | | thường | máy chủ tính | Lượt lên lịch gần nhất chưa kết thúc |
| `createdAt`, `updatedAt` | ISO UTC | — | | | thường | máy chủ | |

`PlanningSummary` = `{ "jobId": UUIDv7, "jobStatus": "queued" | "running" | "succeeded", "optionsPending": boolean }`; chi tiết lượt ở [plan.md](plan.md).

### Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `dataCoverage` | `curated` có đủ dữ liệu · `limited` dữ liệu hạn chế | CQ-B01 |
| `itineraryMismatchReasons[]` | `dates_changed` đổi ngày · `destinations_changed` đổi điểm đến · `destination_order_changed` đổi thứ tự điểm đến | GĐ1 trip-api §3.4 |
| `intercityTransport` | `plane` máy bay · `train` tàu · `coach` xe khách · `private_car` ô tô riêng | GĐ1 BRULE-ATP-32 |
| `Interest`, `TransportMode` | Như [account.md](account.md) §3 | account.md |

App gặp giá trị lạ: theo README §1.1 (coi như "chưa xác định", không ẩn cả mục).

### Vòng đời

| Từ | Sang | Do việc gì, endpoint nào |
|---|---|---|
| (chưa có) | Chưa có lịch trình | §2.2 hoặc §2.3 |
| Chưa có lịch trình | Đang lên lịch | [plan.md](plan.md) §2.1 |
| Đang lên lịch | Có phương án chờ chọn | Lượt xong ([plan.md](plan.md) §2.2) |
| Có phương án chờ chọn | Đã có lịch trình | Chọn phương án ([plan.md](plan.md) §2.5) |
| Đã có lịch trình | Chưa khớp | §2.5 đổi ngày hoặc điểm đến |
| Chưa khớp | Đã có lịch trình | §2.5 đổi lại đúng như cũ, hoặc lên lịch lại |

### Lỗi theo trường

```json
{ "success": false, "error": {
  "code": "TRIP_VALIDATION_FAILED",
  "messageVi": "Thông tin chuyến đi chưa hợp lệ.",
  "messageEn": "Trip details are invalid.",
  "details": { "correlationId": "01900000-0000-7000-8000-0000000d0001",
    "fieldErrors": [
      { "field": "destinationIds", "code": "TRIP_DESTINATIONS_EXCEED_DAYS", "messageVi": "Số điểm đến không được nhiều hơn số ngày của chuyến đi." },
      { "field": "budgetVnd", "code": "TRIP_BUDGET_NOT_POSITIVE", "messageVi": "Ngân sách phải lớn hơn 0." }
    ] } } }
```

`field` là đường dẫn tới field trong body (`destinationIds[1]` là phần tử thứ hai). App hiện từng `messageVi` dưới ô tương ứng.

### Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Chuyến (điểm đến, ngày, ngân sách, số người, tuỳ chọn) | thường | Cơ sở dữ liệu Backend | Tới khi người dùng xoá chuyến | Xoá cùng tài khoản (FR-TK-08) |
| `narrative` | PII | Cơ sở dữ liệu Backend | Như chuyến | Xoá cùng tài khoản |
| Kho `Idempotency-Key` | thường | Cơ sở dữ liệu Backend | 24 giờ | Hết hạn tự xoá |

Câu kể chỉ đi ra dịch vụ ngoài (AI) ở [plan.md](plan.md) §2.1; khai ở đó.

## 4. Mã lỗi

Mã chung dùng lại từ GĐ1 `account-api.md` §4.1 và README §1.3: `AUTH_TOKEN_MISSING`, `AUTH_TOKEN_INVALID`, `AUTH_TOKEN_EXPIRED`, `ACCOUNT_NOT_REGISTERED`, `COMMON_IDEMPOTENCY_KEY_REQUIRED`, `COMMON_IDEMPOTENCY_IN_PROGRESS`, `COMMON_VALIDATION_FAILED`.

| Code | HTTP | messageVi | messageEn | Khi nào | App làm gì |
|---|---|---|---|---|---|
| `TRIP_VALIDATION_FAILED` | 422 | Thông tin chuyến đi chưa hợp lệ. | Trip details are invalid. | Có lỗi theo trường | Đọc `fieldErrors` |
| `TRIP_NOT_FOUND` | 404 | Không tìm thấy chuyến đi. | Trip not found. | Chuyến không có hoặc của người khác | Về danh sách chuyến |
| `TRIP_NOT_OWNER` | 403 | Chỉ chủ chuyến mới sửa được thông tin chuyến đi. | Only the trip owner can edit trip details. | Người sửa hoặc người xem gọi PATCH | Chuyển sang chỉ đọc |
| `TRIP_VERSION_CONFLICT` | 409 | Chuyến đi vừa được sửa ở thiết bị khác. Vui lòng tải lại. | The trip was changed on another device. Please reload. | `version` cũ | Tải lại và hỏi người dùng |
| `TRIP_QUERY_INVALID` | 422 | Từ khoá tìm chưa hợp lệ. | Invalid search query. | `q`, `limit`, `offset` sai | Báo lỗi chung |
| `TRIP_FIELD_REQUIRED` | 422 (fieldError) | Vui lòng nhập trường này. | This field is required. | Thiếu trường bắt buộc | Hiện dưới ô |
| `TRIP_FIELD_FORMAT_INVALID` | 422 (fieldError) | Định dạng chưa đúng. | Invalid format. | Sai ngày, giờ | Hiện dưới ô |
| `TRIP_START_DATE_IN_PAST` | 422 (fieldError) | Ngày đi không được trước hôm nay. | Start date cannot be in the past. | | Hiện dưới ô |
| `TRIP_END_BEFORE_START` | 422 (fieldError) | Ngày về không được trước ngày đi. | End date cannot be before start date. | | Hiện dưới ô |
| `TRIP_TOO_MANY_DAYS` | 422 (fieldError) | Chuyến đi tối đa 14 ngày. | A trip can last at most 14 days. | | Hiện dưới ô |
| `TRIP_DESTINATION_COUNT_INVALID` | 422 (fieldError) | Chọn từ 1 đến 5 điểm đến. | Choose 1 to 5 destinations. | | Hiện dưới ô |
| `TRIP_DESTINATION_NOT_SUPPORTED` | 422 (fieldError) | Điểm đến chưa được hỗ trợ. | Destination not supported. | Id không có trong danh mục | Bỏ điểm đến đó |
| `TRIP_DESTINATIONS_EXCEED_DAYS` | 422 (fieldError) | Số điểm đến không được nhiều hơn số ngày của chuyến đi. | Number of destinations cannot exceed trip days. | | Hiện dưới hàng điểm đến |
| `TRIP_DESTINATION_DUPLICATED` | 422 (fieldError) | Điểm đến bị chọn trùng. | Duplicate destination. | | Hiện dưới ô |
| `TRIP_BUDGET_NOT_POSITIVE` | 422 (fieldError) | Ngân sách phải lớn hơn 0. | Budget must be greater than 0. | | Hiện dưới ô |
| `TRIP_TRAVELER_COUNT_OUT_OF_RANGE` | 422 (fieldError) | Số người từ 1 đến 20. | Travelers must be between 1 and 20. | | Hiện dưới ô |
| `TRIP_RETURN_BEFORE_DEPARTURE` | 422 (fieldError) | Đi trong ngày thì giờ về phải sau giờ đi. | For a same-day trip, return time must be after departure time. | Mới | Hiện dưới ô giờ về |
| `TRIP_NARRATIVE_TOO_LONG` | 422 (fieldError) | Câu kể quá dài. | The description is too long. | `narrative` quá giới hạn | Hiện dưới ô kể |
| `TRIP_DURATION_OUT_OF_RANGE` | 422 (fieldError) | Số ngày từ 1 đến 14. | Duration must be between 1 and 14 days. | `durationDays` ngoài khoảng | Hiện dưới ô số ngày |
| `TRIP_INTERESTS_EMPTY` | 422 (fieldError) | Danh sách sở thích trống — để trống thì bỏ chọn tất cả. | Empty interests — send null to clear. | | Hiện dưới ô |
| `TRIP_ENUM_INVALID` | 422 (fieldError) | Giá trị không có trong danh sách. | Value is not in the allowed list. | | Hiện dưới ô |
| `ROUTING_ORDER_NOT_APPLICABLE` | 422 | Cần ít nhất 2 điểm đến để đề xuất thứ tự. | At least 2 destinations are required. | | Không xảy ra khi app ẩn dòng |
| `ROUTING_QUERY_INVALID` | 422 | Danh sách điểm đến chưa hợp lệ. | Invalid destination list. | | Báo lỗi chung |

## 5. Mock

Backend bật mock khi `INTEGRATION_*` đặt `mock` (môi trường dev, staging chưa có dữ liệu thật). Production từ chối khởi động nếu còn adapter giả. Token giả `Bearer mock:<tên>`.

| Đầu vào | Kết quả |
|---|---|
| `GET /trip/destinations` không `q` | 3 dòng mẫu: Đà Lạt `curated`, Hội An `curated`, Huế `limited` |
| `GET /trip/destinations?q=hue` | Chỉ Huế (khớp không dấu) |
| `GET /trip/destinations?q=` quá 60 ký tự | `422 TRIP_QUERY_INVALID` |
| `POST /trip/trips` hợp lệ như §2.2 | `201`, `version = 1`, `hasItinerary = false` |
| `POST /trip/trips` với 3 điểm đến, 2 ngày | `422 TRIP_VALIDATION_FAILED`, fieldError `TRIP_DESTINATIONS_EXCEED_DAYS` |
| `POST /trip/trips` với `startDate` hôm qua và thiếu `endDate` | `422`, hai fieldError `TRIP_START_DATE_IN_PAST`, `TRIP_FIELD_REQUIRED` |
| Cùng `Idempotency-Key` gửi lại | `201` cùng chuyến, không tạo bản hai |
| `POST /trip/trips/from-narrative` với `narrative = "Đà Lạt, thích cà phê"` | `201`, `destinationsPending = true`, `destinations = []` |
| `POST /trip/trips/from-narrative` với `narrative` trống | `422`, fieldError `TRIP_FIELD_REQUIRED` |
| `POST /trip/trips/from-narrative` thiếu `startDate` hoặc `durationDays` | `422`, fieldError `TRIP_FIELD_REQUIRED` tại field thiếu |
| `POST /trip/trips/from-narrative` với `narrative` 501 ký tự | `422`, fieldError `TRIP_NARRATIVE_TOO_LONG` |
| `POST /trip/trips/from-narrative` với `durationDays = 15` | `422`, fieldError `TRIP_DURATION_OUT_OF_RANGE` |
| `GET /trip/trips/…b0001` (Bearer `mock:user-a`) | Chuyến Đà Nẵng – Hội An, đã có lịch |
| Cùng id với Bearer `mock:user-b` | `404 TRIP_NOT_FOUND` |
| `PATCH` với `version` khác hiện tại | `409 TRIP_VERSION_CONFLICT`, `details.currentVersion` |
| `PATCH` đổi `endDate` khi `hasItinerary = true` | `200`, `itineraryMismatch = true`, lý do `dates_changed` |
| `PATCH` bởi Bearer `mock:viewer` của chuyến chung | `403 TRIP_NOT_OWNER` |
| `GET /routing/destination-order` Hà Nội, TP.HCM, Đà Nẵng · `plane` | `suggested`: Hà Nội → Đà Nẵng → TP.HCM, 300 → 215 phút |
| `GET /routing/destination-order` với một điểm đến | `422 ROUTING_ORDER_NOT_APPLICABLE` |
| `GET /routing/destination-order` với điểm đến `limited` | `200`, `insufficient_data` |

Mỗi mã thành công và lỗi của từng endpoint có ít nhất một dòng ở trên; riêng `TRIP_RETURN_BEFORE_DEPARTURE` chưa có dòng mock.

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.2-draft | 22/12/2026 | Khớp backend staging (Sang chốt 22/12/2026): thêm bảng đối chiếu; §2.1 là danh mục, chưa tìm theo chữ; §2.3 tạo chuyến từ câu kể ghi `[chưa có trên staging]`; shape theo `trip-api.md` v0.2 | Không. Theo contract đã ký trên staging |
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm B phần 1: §2.1 tìm điểm đến (nơi bất kỳ), §2.2 tạo chuyến đầy đủ, §2.3 tạo chuyến từ câu kể (mới), §2.4 xem, §2.5 sửa, §2.6 thứ tự điểm đến. Nguồn: PRD v0.8 FR-AI-16, 17, 18, 23; quyết định chủ dự án 17/12/2026 về điểm đến và ngân sách. Chờ duyệt | Chưa. Cần CASC-E khi Backend nhận: đổi phạm vi danh mục điểm đến, thêm endpoint §2.3 |
| v0.1-draft | 18/12/2026 | Sang chốt CQ-B02 (500 ký tự, có dòng nhắc), CQ-B03 (§2.3 bắt buộc `startDate`, `durationDays`), CQ-B04 (hỏi số người cụ thể). Sửa chỗ đặt `spendingBudgetVnd` (CQ-D14): thuộc §2.5, không thuộc §2.3 | Chưa |
