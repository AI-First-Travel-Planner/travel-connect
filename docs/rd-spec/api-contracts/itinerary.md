---
version: v0.3-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-LT-24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 35
calls_ai: no
---
# itinerary.md — Lịch trình đã lưu: xem, sửa hoạt động, ngày, chặng, chi phí, bản đồ (nhóm C, phần 1)

> Contract giữa app Android (bên gọi) và Backend (bên cung cấp) cho lịch trình đã lưu của một chuyến: xem từng ngày (RD-63), sửa hoạt động (RD-57), quản lý ngày (RD-63f), gợi ý chưa xếp giờ, đổi quán hay chỗ ở (RD-63c), thêm vào lịch (RD-18), chặng di chuyển và chặng tự nhập (RD-58, RD-63k), chi phí ước tính (RD-64), bản đồ chuyến (RD-56).
> Phần tạo lịch bằng AI và chọn phương án nằm ở [plan.md](plan.md). Chuyến, ngày đi, điểm đến nằm ở [trip.md](trip.md). Tối ưu lịch ở [optimize.md](optimize.md), tour ở [tour.md](tour.md), trợ lý La Cà ở [assistant.md](assistant.md).
> Quy ước gốc: [`_conventions.md`](../../../specs/afp-ecosystem/api-contracts/_conventions.md) v0.1. Quy ước chung của bộ nháp: [README.md](README.md) §1. Quy ước đường dẫn, envelope, header, kiểu dữ liệu: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> Kế thừa contract GĐ1 đã ký `specs/afp-ecosystem/api-contracts/itinerary-api.md` v0.8 §2.7 → §2.9, §3.3 → §3.9, `place-api.md` §2.1, §3 và `route-api.md` §2.1. Mỗi endpoint có dòng "Khác GĐ1".
> Contract này **không gọi AI**. Việc tính lại chặng và chi phí sau mỗi lần sửa do Backend làm bằng dữ liệu tuyến đường và bảng giá đã có (GĐ1 AC-F28.8).

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-LT-24 | Xem lịch từng ngày | Trả lịch theo ngày, chặng, "gợi ý chưa xếp giờ" (§2.1) | Thanh trên đổi nền khi cuộn, bốn tab ở lại đầu trang (AC-LT-24.2) |
| FR-LT-25 | Sửa hoạt động | Đổi giờ, chuyển ngày, đổi thứ tự, xoá, cố định, cảnh báo trùng giờ và ngoài giờ mở cửa kèm giờ gợi ý (§2.4 → §2.6) | Giữ lâu rồi kéo, bảng chọn giờ M01, thanh "Hoàn tác" 5 giây |
| FR-LT-26 | Quản lý ngày | Thêm ngày trước hoặc sau, chuyển ngày, xoá ngày (§2.11 → §2.13) | Hỏi "Xoá <ngày>?" |
| FR-LT-27 | Gợi ý chưa xếp giờ | Đưa nơi từ gợi ý vào một ngày (§2.7) | Kéo thả |
| FR-LT-28 | Dự phòng, ghi chú, ngân sách của hoạt động | Lưu ba trường, đổi sang dự phòng (§2.4, §2.8) | Chấm nghìn khi gõ tiền |
| FR-LT-29 | Đổi quán ăn hoặc chỗ ở | Trả 3 lựa chọn, thay đúng chỗ đó (§2.9, §2.10) | |
| FR-LT-30 | Thêm vào lịch | Tìm nơi và tour, thêm hoạt động từ nơi có sẵn, nhập tay hoặc ghim (§2.2, §2.3) | Tấm 4 loại, ô tìm nhớ chữ đã gõ (AC-LT-30.7) |
| FR-LT-31 | Chặng di chuyển | Đổi phương tiện, tính lại thời gian và chi phí, báo trễ (§2.14) | |
| FR-LT-32 | Chặng tự nhập | Thêm, sửa, xoá chuyến bay, xe khách, tàu (§2.14 → §2.16) | Bảng chọn điểm đầu, điểm cuối |
| FR-LT-33 | Chi phí ước tính | Tổng, 6 nhóm, từng khoản, phần "chưa gồm" (§2.17) | Lối đặt ngân sách, số người (qua [trip.md](trip.md) §2.5) |
| FR-LT-35 | Bản đồ chuyến đi | Dữ liệu ghim, tuyến, nơi không định vị được (§2.18, giữ GĐ1) | Vẽ bản đồ bằng SDK, vuốt tấm dưới |

Hoàn tác (mọi thao tác ở trên) xử lý ở §2.19.

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** domain `itinerary` (và `place` ở §2.2, `routing` ở §2.18), tiền tố `/api/app/v1/`. Phần còn lại như [trip.md](trip.md) §1.2.
- **Ai sửa được:** Chủ chuyến và Người sửa. Người xem chỉ xem; máy chủ từ chối nếu vẫn gửi với `403 TRIP_NOT_EDITOR` (R-07.4) `[vai trò và nhật ký khai ở collab.md]`. Chuyến không thuộc người gọi và không phải thành viên: `404 TRIP_NOT_FOUND`.
- **Phiên bản hai cấp:** `Itinerary.version` tăng mỗi lần lịch đổi (như GĐ1); mỗi `Activity` có `version` riêng. Thao tác trên một hoạt động gửi `version` của **hoạt động** đó; xung đột chỉ khi cùng một hoạt động bị sửa ở hai nơi (R-07.6, AC-LT-25.7). Thao tác trên ngày hoặc cả lịch gửi `itineraryVersion`. Đây là **khác GĐ1**: GĐ1 chỉ có một `version` cho cả lịch và `PUT` thay cả danh sách.
- **Mọi thao tác sửa trả `ItineraryResult`** (§3.1): lịch mới, danh sách hoạt động vừa đổi và mã hoàn tác. App không tự tính lại chặng, chi phí, cảnh báo.
- **Idempotency:** POST tạo (§2.3, §2.7, §2.11, §2.15) và hoàn tác (§2.19) gửi `Idempotency-Key`. PATCH, PUT, DELETE dựa vào `version`, không cần key.
- **Chỉ đổi đúng chỗ được sửa** (R-05.1): Backend chỉ tính lại chặng nối với hoạt động vừa sửa và chi phí; không tự xếp lại phần khác, không tự dời giờ (AC-LT-31.3).
- **Cảnh báo không chặn:** trùng giờ, ngoài giờ mở cửa, thiếu giờ mở cửa, tới trễ chỉ là cảnh báo (R-05.2). Chỉ chặn khi giờ bắt đầu không trước giờ kết thúc.

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Lịch trình (`Itinerary`) | Lịch đã lưu của một chuyến, tối đa một lịch mỗi chuyến |
| Hoạt động (`Activity`) | Một dòng trong lịch: nơi tham quan, quán ăn, chỗ ở hoặc tour, gắn một ngày và giờ |
| Nơi tuỳ chọn | Nơi người dùng tự thêm: `user_manual` (nhập tay, có thể không có toạ độ) hoặc `user_pinned` (ghim trên bản đồ) |
| Dự phòng | Nơi thay thế gắn với một hoạt động (RD-57f) |
| Chặng (`Leg`) | Phần di chuyển giữa hai hoạt động liền nhau. `computed` do máy chủ tính, `manual` do người dùng nhập |
| Gợi ý chưa xếp giờ | Nơi chưa có thời lượng hoặc giờ, nằm riêng khỏi các ngày |

### 1.4 Luồng gọi theo chức năng

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Mở lịch | RD-63 | §2.1. Mở bản đồ: §2.18 |
| Sửa giờ, chuyển ngày, cố định, ghi chú | RD-57, 57c | §2.4 |
| Kéo đổi thứ tự trong ngày | RD-63i | §2.6 |
| Thêm vào lịch | RD-18 | §2.2 tìm → §2.3 thêm. Nơi chưa có thời lượng vào "gợi ý chưa xếp giờ" |
| Đổi quán, chỗ ở | RD-63c | §2.9 lấy 3 lựa chọn → §2.10 chọn |
| Thêm, chuyển, xoá ngày | RD-63f, 63g | §2.11 → §2.13 |
| Đổi phương tiện, thêm chặng | RD-58, 63k, 58b | §2.14 → §2.16 |
| Xem chi phí | RD-64 | §2.17 |
| Bấm Hoàn tác trên thanh báo | | §2.19 trong 30 giây từ thao tác |

## 2. Endpoint

### 2.0 Đối chiếu backend staging (22/12/2026)

| § | Staging | Ghi chú |
|---|---|---|
| 2.1 | `GET /itinerary/trips/{tripId}/itinerary` | `Itinerary` của staging (`itinerary-api.md` v0.11 §3.9): `tripId, version, sourceOptionKind, timezone, mismatch, days, unscheduledSuggestions, …` |
| 2.2 | `GET /place/destinations/{destinationId}/places?type&q&limit&offset` | Theo điểm đến, không theo chuyến (`place-api.md` v0.1) |
| 2.3, 2.5, 2.6 | `PUT /itinerary/trips/{tripId}/itinerary/activities` | **Một lần lưu cả lịch**: `{version, days[{date, activities[{id\|null, placeId, startTime, endTime, isPinned?}]}]}`. Thêm là `id = null`, xoá là bỏ khỏi mảng, đổi thứ tự là đổi giờ (`itinerary-api.md` §2.8). Thao tác riêng lẻ theo `version` từng hoạt động: chưa có |
| 2.4 | `PATCH …/activities/{activityId}` | Chỉ `{version, isPinned}` (§2.9). Sửa giờ, nơi, ghi chú: qua `PUT …/activities` |
| 2.7 | Qua `PUT …/activities` | Đưa nơi từ "gợi ý chưa xếp giờ" vào mảng là xếp |
| 2.8 đến 2.17, 2.19 | — | Dự phòng, thay thế, quản lý ngày, chặng tự nhập, chi phí riêng, hoàn tác: chưa có. Chi phí nằm trong `Itinerary.cost` |
| 2.18 | `GET /routing/trips/{tripId}/itinerary/map?date` | `route-api.md` v0.2 §2.1 |
| Tối ưu | `POST …/itinerary/optimizations` | Xem [optimize.md](optimize.md) |

Shape: `itinerary-api.md` v0.11, `place-api.md` v0.1, `route-api.md` v0.2 (đã ký). Khi vênh, theo contract đã ký.


### 2.1 `GET /api/app/v1/itinerary/trips/{tripId}/itinerary` — xem lịch trình

- **Mục đích:** lấy lịch theo ngày để hiện ở RD-63.
- **Phủ:** AC-LT-24.1, 24.3, 24.4 · AC-LT-27.3 · BR-01.
- **Màn gọi và luồng:** RD-63 khi mở, và sau khi nhận `409` ở bất kỳ thao tác sửa nào.
- **Auth:** Bearer; thành viên của chuyến (mọi vai trò).
- **Header:** `Authorization`.
- **Request:** `tripId` trên đường dẫn.
- **Response `200`:** `Itinerary` (§3.2).

```jsonc
{ "success": true, "data": {
  "tripId": "01900000-0000-7000-8000-0000000b0001", "version": 7, "timezone": "Asia/Ho_Chi_Minh",
  "mismatch": { "isMismatched": false, "reasons": [] },
  "days": [ {
    "date": "2027-01-10", "dayIndex": 1, "destinationId": "01900000-0000-7000-8000-000000000002",
    "isIntercityTravelDay": false,
    "activities": [ {
      "id": "01900000-0000-7000-8000-0000000a1001", "version": 3, "position": 1, "kind": "attraction",
      "date": "2027-01-10", "startTime": "08:30", "endTime": "10:30", "durationMinutes": 120,
      "place": { "id": "01900000-0000-7000-8000-0000000e0201", "origin": "catalog", "type": "attraction", "name": "Bán đảo Sơn Trà" /* + các field của Place GĐ1 */ },
      "tourId": null, "isPinned": true, "isManuallyEdited": false,
      "backup": null, "note": null, "budgetVnd": null,
      "warnings": []
    } ],
    "legs": [], "diningOptions": []
  }, { "date": "2027-01-11", "dayIndex": 2, "destinationId": "01900000-0000-7000-8000-000000000002",
       "isIntercityTravelDay": false, "activities": [], "legs": [], "diningOptions": [] } ],
  "unscheduledSuggestions": [ { "id": "01900000-0000-7000-8000-0000000a3001",
    "place": { "id": "01900000-0000-7000-8000-0000000e0203", "origin": "catalog", "type": "attraction", "name": "Chợ Hàn" },
    "reason": "visit_duration_unknown", "date": null } ],
  "lodgingOptions": [],
  "costEstimate": { /* §3.7, rút gọn ở đây */ },
  "selectedAt": "2026-12-17T08:30:00Z", "updatedAt": "2026-12-17T09:40:00Z"
} }
```

- **Quy tắc nghiệp vụ:**
  1. Ngày không có hoạt động vẫn có trong `days` với `activities = []` (AC-LT-24.3, R-05.6). `unscheduledSuggestions` rỗng thì app ẩn mục (AC-LT-27.3).
  2. Hoạt động trong ngày xếp theo `position` tăng dần. `position` **độc lập với giờ** (AC-LT-25.3 "giờ từng nơi giữ nguyên" khi kéo đổi thứ tự) `[Sang chốt 17/12/2026 — CQ-C01, mở lại CQ-IT-03 của GĐ1]`.
  3. Giờ mở cửa, đánh giá, quãng đường thiếu: `null` kèm `status = unknown`, app ghi "chưa xác định" (AC-LT-24.4).
  4. Chi phí tính theo `budgetVnd` và `travelerCount` **hiện tại** của chuyến, như GĐ1.
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `ITINERARY_NOT_FOUND` 404 (chuyến chưa chọn phương án; app mở RD-62 hoặc chuyến) · `AUTH_*`, `ACCOUNT_NOT_REGISTERED` như [trip.md](trip.md) §2.1.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** `note` là PII; chỉ thành viên chuyến đọc được, không ghi log.
- **Khác GĐ1:** additive: thêm vào `Activity` các field `version`, `position`, `kind`, `durationMinutes`, `tourId`, `backup`, `note`, `budgetVnd`; thêm `Place.origin`; `unscheduledSuggestions[].id`; ngày trống là hợp lệ. Hiện trạng Backend (24ed059): endpoint có; các field thêm chưa có.

### 2.2 `GET /api/app/v1/place/destinations/{destinationId}/places` — tìm nơi để thêm vào lịch

- **Mục đích:** tấm "Thêm vào lịch" tìm nơi trong dữ liệu của một điểm đến của chuyến.
- **Phủ:** AC-LT-30.1 → 30.3.
- **Màn gọi và luồng:** RD-18; gọi khi mở tấm và khi người dùng ngừng gõ 300 ms. Chuyến nhiều điểm đến: app gọi theo điểm đến của ngày đang chọn (`days[].destinationId`, §2.1). Nơi không có trong dữ liệu: nhập tay hoặc ghim, đi qua §2.3.
- **Auth:** Bearer. Endpoint theo điểm đến, không kiểm vai trò trong chuyến; app chỉ mở tấm cho Chủ chuyến, Người sửa.
- **Header:** `Authorization`.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| path | `destinationId` | UUIDv7 | ✔ | Điểm đến có trong `trip-api.md` §2.1 | thường | Điểm đến đang tìm |
| query | `type` | enum | — | `attraction` · `lodging` · `dining`; vắng = mọi loại | thường | Loại đang chọn. Khi có `q`, app bỏ `type` để tìm mọi loại (AC-LT-30.1) |
| query | `q` | string | — | 2–100 ký tự | thường | Khớp một phần tên; không phân biệt hoa thường và dấu còn ⏳ ở staging (AC-LT-30.2) |
| query | `limit`, `offset` | integer | — | 1–50 (mặc định 20), ≥ 0 | thường | |

- **Response `200`:** `Place[]` + `pagination {limit, offset, total}`. Shape `Place` theo `place-api.md` v0.1 §2.1, §3.1 (đã ký); file này không chép lại. [place.md](place.md) §2.0 cũng trỏ về đó.

```json
{ "success": true, "data": [
  { "id": "01900000-0000-7000-8000-0000000e0101", "destinationId": "01900000-0000-7000-8000-000000000003", "type": "attraction", "name": "Chùa Cầu" /* + các field khác của Place, place-api.md §3.1 */ }
], "pagination": { "limit": 20, "offset": 0, "total": 1 } }
```

- **Quy tắc nghiệp vụ:** thứ tự như `place-api.md` §2.1 (điểm đánh giá, số đánh giá giảm dần, thiếu đánh giá xếp cuối). Không có kết quả thì trả danh sách rỗng; app ghi "Không tìm thấy địa điểm phù hợp trong dữ liệu của <thành phố>" kèm lối nhập tay, ghim (AC-LT-30.3). Điểm đến `dataCoverage = limited` ([trip.md](trip.md) §3.1) cho ít kết quả `[Sang chốt 17/12/2026 — CQ-B01]`.
- **Tìm tour cùng nơi** (loại `tour`, `PlaceSearchResult` §3.4) và **tìm trên mọi điểm đến của chuyến một lần**: `[chưa có trên staging]`, giữ làm đề xuất.
- **Lỗi:** `PLACE_DESTINATION_NOT_FOUND` 404 · `PLACE_QUERY_INVALID` 422 (fieldError tại `type`, `q`, `limit`, `offset`) · `AUTH_*`, `ACCOUNT_NOT_REGISTERED` như [trip.md](trip.md) §2.1.
- **Gọi lại và đồng thời:** GET tự idempotent; app bỏ kết quả cũ khi người dùng gõ tiếp.
- **Dữ liệu và quyền riêng tư:** `q` là tên địa danh, không ghi log kèm tài khoản.
- **Khác GĐ1:** giữ nguyên endpoint GĐ1 `place-api.md` §2.1 (theo điểm đến, `type`, `q`, phân trang offset). Bản nháp 17/12 đề xuất endpoint mới theo chuyến (`kind`, có tour); bỏ 22/12/2026 để khớp staging.

### 2.3 `POST /api/app/v1/itinerary/trips/{tripId}/itinerary/activities` — thêm hoạt động (staging: qua `PUT …/itinerary/activities`)

- **Mục đích:** thêm một nơi vào lịch: nơi có sẵn, nơi nhập tay, nơi ghim trên bản đồ, hoặc tour.
- **Phủ:** AC-LT-30.4 → 30.6 · AC-LT-27.1 · R-05.4.
- **Màn gọi và luồng:** RD-18 sau khi chọn ngày và giờ (M01). Thêm từ ngoài chuyến (M02): app chọn chuyến rồi gọi với `tripId` đó.
- **Auth:** Bearer; Chủ chuyến, Người sửa.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `itineraryVersion` | integer | ✔ | Bản app đang giữ | thường | |
| body | `source` | enum | ✔ | `catalog` · `manual` · `pinned` · `tour` · `event` | thường | Cách chọn nơi |
| body | `placeId` | UUIDv7 | khi `catalog` | Có trong §2.2 | thường | |
| body | `tourId` | UUIDv7 | khi `tour` | Có trong [tour.md](tour.md) | thường | |
| body | `eventId` | UUIDv7 | khi `event` | Có trong [event.md](event.md) §2.2, chưa kết thúc | thường | Sự kiện (FR-KP-67); `date` phải là một lần diễn ra khi sự kiện đã có lịch |
| body | `custom` | object | khi `manual`, `pinned` | `{ name, kind, address, coordinates }` | PII (tên, địa chỉ có thể là nơi ở) | `name` 1–100 ký tự bắt buộc; `kind` ∈ `attraction` · `dining` · `lodging`; `address` ≤ 200 ký tự, tuỳ chọn; `coordinates` bắt buộc khi `pinned`, `null` khi `manual` (AC-LT-30.4, 30.5) |
| body | `date` | `YYYY-MM-DD` | ✔ | Một ngày của lịch | thường | |
| body | `startTime` | `HH:mm` \| null | — | | thường | `null` ⇒ vào "gợi ý chưa xếp giờ" |
| body | `durationMinutes` | integer \| null | — | 5–1.440 | thường | Người dùng nhập khi nơi chưa có thời lượng (GĐ1 AC-F28.5). `null` cùng `startTime` ⇒ gợi ý chưa xếp giờ |

```json
{ "itineraryVersion": 7, "source": "catalog", "placeId": "01900000-0000-7000-8000-0000000e0101",
  "date": "2027-01-10", "startTime": "14:00", "durationMinutes": 60 }
```

- **Response `201`:** `ItineraryResult` (§3.1). Hoạt động mới có `isManuallyEdited = true`. Cảnh báo `time_overlap`, `outside_opening_hours`, `opening_hours_unknown` nằm trên hoạt động (AC-LT-30.6).
- **Quy tắc nghiệp vụ:**
  1. Nơi chưa có thời lượng và người dùng chưa nhập thì vào `unscheduledSuggestions` và **không** thuộc ngày nào (R-05.4, AC-LT-27.1). Response có `unscheduledSuggestionId`.
  2. Nơi `manual` không toạ độ: chặng nối tới nó có `duration.status = unknown` (AC-LT-30.4). Nơi `pinned` dùng đúng toạ độ ghim.
  3. Nơi tuỳ chọn không thuộc danh mục nơi chung; chỉ nằm trong lịch của chuyến này, xoá cùng chuyến. Backend không xét giờ mở cửa, giá cho nó: `openingHours.status = unknown`, `price.status = unknown`.
  4. `tour` ghi `kind = tour`, `tourId`; thời lượng lấy từ tour nếu có (AC-LT-36.3, xem [tour.md](tour.md)).
  5. `event` ghi `kind = attraction`, `eventId` và **bản chụp** tên sự kiện, nơi tổ chức, toạ độ, giờ, phí tại lúc thêm (AC-KP-67.4: quản trị ẩn sự kiện hoặc đổi giờ sau đó thì hoạt động **giữ nguyên**, không tự đổi). Sự kiện đã có lịch: `date` phải nằm trong `upcomingDates` ([event.md](event.md) §3.1), không thì `422` fieldError `ITINERARY_EVENT_DATE_INVALID`. Sự kiện chưa rõ ngày: người dùng chọn `date` tuỳ ý (AC-KP-67.2). `startTime` và `durationMinutes` lấy giờ sự kiện nếu có và người dùng không nhập. Phí miễn phí ghi `budgetVnd = 0` có nhãn miễn phí; phí chưa rõ ghi `null` (BR-01).
  6. Backend chỉ tính lại chặng nối với hoạt động mới và chi phí (R-05.1).
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `ITINERARY_VERSION_CONFLICT` | 409 | `itineraryVersion` cũ. `details.currentVersion` | Gọi §2.1 rồi thử lại nếu người dùng muốn |
| `ITINERARY_VALIDATION_FAILED` | 422 | fieldError: `ITINERARY_PLACE_NOT_ALLOWED` (`placeId` không thuộc điểm đến của chuyến), `ITINERARY_CUSTOM_PLACE_INVALID` (thiếu tên, thiếu toạ độ khi ghim), `ITINERARY_DAYS_MISMATCH` (`date` ngoài lịch), `ITINERARY_ACTIVITY_TIME_INVALID`, `ITINERARY_TIME_FORMAT_INVALID`, `ITINERARY_DURATION_OUT_OF_RANGE`, `ITINERARY_EVENT_DATE_INVALID` (`date` không phải ngày diễn ra của sự kiện) | Hiện dưới ô |
| `TOUR_NOT_FOUND` | 404 | Tour không còn hoặc đã bị ẩn | Báo "Tour không còn" |
| `EVENT_NOT_FOUND`, `EVENT_ENDED` | 404, 409 | Sự kiện không còn, bị ẩn hoặc đã kết thúc | Báo "Sự kiện không còn" |
| `TRIP_NOT_EDITOR`, `TRIP_NOT_FOUND`, `ITINERARY_NOT_FOUND`, `COMMON_IDEMPOTENCY_*` | | Như §1.2 | |

- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ nhận lại đúng kết quả, không thêm lần hai. Hai thiết bị thêm cùng lúc: một bên nhận `409` do `itineraryVersion`.
- **Dữ liệu và quyền riêng tư:** `custom.name` và `custom.address` là PII, không ghi log, không gửi ra ngoài. Toạ độ ghim do người dùng chọn, không phải vị trí thiết bị.
- **Khác GĐ1:** **endpoint mới**. GĐ1 chỉ thêm qua `PUT …/activities` và chỉ nơi có trong dữ liệu điểm đến hoặc "gợi ý chưa xếp giờ" (AC-F28.7). Thêm nơi tuỳ chọn là **thay đổi hành vi** (R-01 của GĐ1 "chỉ nơi có trong dữ liệu"), cần CR. Hiện trạng Backend (24ed059): chưa có nơi tuỳ chọn.
- **Đã chốt 17/12/2026:** CQ-C04.

### 2.4 `PATCH /api/app/v1/itinerary/trips/{tripId}/itinerary/activities/{activityId}` — sửa một hoạt động (staging: chỉ `isPinned`; sửa khác qua `PUT …/activities`)

- **Mục đích:** đổi giờ, thời lượng, chuyển ngày, cố định, ghi chú, ngân sách, nơi dự phòng của một hoạt động.
- **Phủ:** AC-LT-25.1, 25.2, 25.4, 25.6, 25.7 · AC-LT-28.1 → 28.3 · R-05.1 → R-05.3, R-07.6.
- **Màn gọi và luồng:** RD-57 (đổi giờ, M01), RD-57c, RD-57f (ghi chú, ngân sách, dự phòng), nút Cố định, chuyển ngày.
- **Auth:** Bearer; Chủ chuyến, Người sửa.
- **Header:** `Authorization`; `Content-Type: application/merge-patch+json`.
- **Request:** `version` (của hoạt động, bắt buộc) và field cần đổi; vắng = giữ; tuỳ chọn gửi `null` = xoá.

| Field | Kiểu | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|
| `version` | integer | ✔ | thường | `Activity.version` app đang giữ |
| `date` | `YYYY-MM-DD` | Một ngày của lịch | thường | Chuyển ngày. Hoạt động vào đúng chỗ theo giờ ở ngày đó (AC-LT-25.4) |
| `startTime`, `durationMinutes` | `HH:mm`, integer | | thường | Đổi giờ. `endTime = startTime + durationMinutes` |
| `isPinned` | boolean | | thường | Cố định (AC-LT-25.6). Không đổi `isManuallyEdited` |
| `note` | string \| null | ≤ 500 ký tự | PII | |
| `budgetVnd` | integer \| null | > 0 | thường | Thay giá ước tính của hoạt động ở chi phí (AC-LT-28.2). `null` ⇒ dùng giá của nơi |
| `backupPlaceId` | UUIDv7 \| null | Nơi có trong §2.2, cùng điểm đến | thường | Đặt hoặc bỏ nơi dự phòng |

```json
{ "version": 3, "startTime": "09:00", "durationMinutes": 120 }
```

- **Response `200`:** `ItineraryResult` (§3.1). `Activity.version` tăng 1, `isManuallyEdited = true` khi đổi ngày, giờ hoặc nơi (không phải khi chỉ cố định, ghi chú, ngân sách).
- **Quy tắc nghiệp vụ:**
  1. Giờ mới trùng nơi khác hoặc ngoài giờ mở cửa: **vẫn lưu**, trả cảnh báo `time_overlap` hoặc `outside_opening_hours` kèm `suggestedStartTime` là giờ gần nhất hợp lệ; không có giờ hợp lệ thì `suggestedStartTime = null` (AC-LT-25.2, R-05.2).
  2. Chặng nối với hoạt động tính lại; phần khác của lịch giữ nguyên (R-05.1). Chi phí tính lại.
  3. Chuyển ngày: ngày đích phải đã có trong lịch; không đổi ngày đi, ngày về của chuyến.
  4. Nơi dự phòng gắn một hoạt động, cùng loại, không có giờ riêng. Đổi sang dự phòng: §2.8.
  5. Sửa tay hoạt động đã cố định được phép (GĐ1 AC-F29.3).
- **Lỗi:** `ITINERARY_ACTIVITY_VERSION_CONFLICT` 409 (`details.currentActivity` = bản hiện tại của hoạt động; app báo ngay trên lịch và cho chọn bản giữ lại, AC-LT-25.7) · `ITINERARY_ACTIVITY_NOT_FOUND` 404 · `ITINERARY_VALIDATION_FAILED` 422 (các fieldError ở §2.3, cộng `ITINERARY_NOTE_TOO_LONG`, `ITINERARY_BUDGET_NOT_POSITIVE`, `ITINERARY_BACKUP_NOT_ALLOWED`) · `TRIP_NOT_EDITOR` 403.
- **Gọi lại và đồng thời:** gửi lại cùng body với `version` cũ sau khi lần đầu đã lưu ⇒ `409`; app đọc §2.1 để thấy đã lưu. Hai người sửa **hoạt động khác nhau** không xung đột (R-07.6).
- **Dữ liệu và quyền riêng tư:** `note` là PII, không ghi log nội dung. Mọi lần sửa vào nhật ký thay đổi của chuyến (R-07.6) `[vai trò và nhật ký khai ở collab.md]`.
- **Khác GĐ1:** **thay đổi cách sửa**: GĐ1 chỉ có `PUT …/activities` (thay cả danh sách) và `PATCH …/activities/{id}` chỉ cho `isPinned`, kèm `version` của cả lịch. Bản này sửa theo thao tác và `version` của hoạt động. Breaking với client GĐ1; GĐ1 chưa có app thật nên ảnh hưởng chủ yếu ở Backend. Hiện trạng Backend (24ed059): `PUT` cả danh sách và `PATCH isPinned` đã chạy.
- **Đã chốt 17/12/2026:** CQ-C01, CQ-C02.

### 2.5 `DELETE /api/app/v1/itinerary/trips/{tripId}/itinerary/activities/{activityId}` — xoá hoạt động (staging: qua `PUT …/itinerary/activities`)

- **Mục đích:** xoá một hoạt động; các nơi khác giữ nguyên giờ.
- **Phủ:** AC-LT-25.5 · R-05.1.
- **Màn gọi và luồng:** RD-57 sau khi người dùng đồng ý "Xoá hoạt động <tên>?"; thanh báo "Đã xoá" kèm Hoàn tác (§2.19).
- **Auth:** Bearer; Chủ chuyến, Người sửa.
- **Header:** `Authorization`.
- **Request:** query `version` (của hoạt động, bắt buộc).
- **Response `200`:** `ItineraryResult`. Chặng nối hoạt động bị xoá tính lại giữa hai hoạt động liền nhau còn lại.
- **Quy tắc nghiệp vụ:** hoạt động bị xoá khôi phục được qua §2.19 trong 30 giây. Xoá hoạt động cố định được. Bỏ một "gợi ý chưa xếp giờ" không có endpoint (CQ-C04).
- **Lỗi:** `ITINERARY_ACTIVITY_VERSION_CONFLICT` 409 · `ITINERARY_ACTIVITY_NOT_FOUND` 404 · `TRIP_NOT_EDITOR` 403.
- **Gọi lại và đồng thời:** xoá lại hoạt động đã xoá ⇒ `404 ITINERARY_ACTIVITY_NOT_FOUND`; app coi là đã xong.
- **Dữ liệu và quyền riêng tư:** xoá hẳn ghi chú sau thời hạn hoàn tác.
- **Khác GĐ1:** **endpoint mới**; GĐ1 xoá bằng cách bỏ khỏi danh sách `PUT`.

### 2.6 `PUT /api/app/v1/itinerary/trips/{tripId}/itinerary/days/{date}/order` — đổi thứ tự trong ngày (staging: qua `PUT …/itinerary/activities`, đổi giờ)

- **Mục đích:** lưu thứ tự mới sau khi người dùng giữ lâu rồi kéo.
- **Phủ:** AC-LT-25.3 · R-05.1.
- **Màn gọi và luồng:** RD-63i khi người dùng thả. Giờ từng nơi giữ nguyên, thanh báo "Đã đổi thứ tự. Giờ từng nơi giữ nguyên" kèm Hoàn tác.
- **Auth:** Bearer; Chủ chuyến, Người sửa.
- **Header:** `Authorization`.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| path | `date` | `YYYY-MM-DD` | ✔ | Một ngày của lịch | thường | |
| body | `items` | `{ activityId, version }[]` | ✔ | Đúng tập hoạt động hiện có trong ngày, mỗi cái một lần | thường | Thứ tự trong mảng là thứ tự mới |

```json
{ "items": [ { "activityId": "01900000-0000-7000-8000-0000000a1002", "version": 2 },
             { "activityId": "01900000-0000-7000-8000-0000000a1001", "version": 3 } ] }
```

- **Response `200`:** `ItineraryResult`; `position` và `version` của các hoạt động đổi chỗ tăng. `startTime`, `durationMinutes` **không đổi**.
- **Quy tắc nghiệp vụ:** chặng giữa các hoạt động liền kề tính lại theo thứ tự mới (R-05.1). Thứ tự không theo giờ có thể tạo cảnh báo `time_overlap` hoặc chặng "tới trễ" (§3.5); đó là cảnh báo, không chặn.
- **Lỗi:** `ITINERARY_ACTIVITY_VERSION_CONFLICT` 409 (kể cả khi **một** hoạt động trong danh sách đã đổi) · `ITINERARY_VALIDATION_FAILED` 422 (`ITINERARY_ORDER_MISMATCH`: thiếu, thừa hoặc trùng hoạt động; `ITINERARY_DAYS_MISMATCH`) · `TRIP_NOT_EDITOR` 403.
- **Gọi lại và đồng thời:** như §2.4.
- **Dữ liệu và quyền riêng tư:** không có dữ liệu mới.
- **Khác GĐ1:** **endpoint mới**. GĐ1: thứ tự = thứ tự `startTime`, "đổi thứ tự" trên app gửi lên dưới dạng đổi giờ (GĐ1 §2.8). Bản này tách thứ tự khỏi giờ theo AC-LT-25.3.
- **Đã chốt 17/12/2026:** CQ-C01.

### 2.7 `POST /api/app/v1/itinerary/trips/{tripId}/itinerary/unscheduled-suggestions/{suggestionId}/schedule` — xếp một gợi ý vào ngày `[chưa có trên staging]`

- **Mục đích:** kéo một nơi từ "gợi ý chưa xếp giờ" vào một ngày và chọn giờ.
- **Phủ:** AC-LT-27.2, 27.3 · GĐ1 AC-F28.5.
- **Màn gọi và luồng:** RD-63 khi kéo thả hoặc bấm thêm vào ngày, rồi bảng giờ M01.
- **Auth:** Bearer; Chủ chuyến, Người sửa.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:** `itineraryVersion` (✔), `date` (✔), `startTime` (✔), `durationMinutes` (✔ khi nơi chưa có thời lượng, 5–1.440).
- **Response `201`:** `ItineraryResult`. Gợi ý rời mục; hoạt động mới `isManuallyEdited = true`.
- **Quy tắc nghiệp vụ:** như §2.3. Gợi ý có lý do `no_time_slot` xếp được vào ngày bất kỳ.
- **Lỗi:** `ITINERARY_SUGGESTION_NOT_FOUND` 404 · `ITINERARY_VERSION_CONFLICT` 409 · `ITINERARY_VALIDATION_FAILED` 422 · `TRIP_NOT_EDITOR` 403.
- **Gọi lại và đồng thời:** cùng key ⇒ cùng kết quả.
- **Dữ liệu và quyền riêng tư:** không có dữ liệu mới.
- **Khác GĐ1:** **endpoint mới** thay cho việc gửi trong `PUT` (GĐ1 AC-F28.5).

### 2.8 `POST /api/app/v1/itinerary/trips/{tripId}/itinerary/activities/{activityId}/backup-swap` — đổi sang nơi dự phòng `[chưa có trên staging]`

- **Mục đích:** đổi hoạt động sang nơi dự phòng, nơi cũ lui về làm dự phòng, giờ giữ nguyên.
- **Phủ:** AC-LT-28.1.
- **Màn gọi và luồng:** RD-57f, nút "Đổi sang dự phòng"; thanh báo "Đã đổi sang <tên>" kèm Hoàn tác.
- **Auth:** Bearer; Chủ chuyến, Người sửa.
- **Header:** `Authorization`. Request: `version` (✔, của hoạt động).
- **Response `200`:** `ItineraryResult`. `place` và `backup.place` đổi chỗ; `startTime`, `durationMinutes` giữ; hai chặng nối với hoạt động tính lại.
- **Lỗi:** `ITINERARY_NO_BACKUP` 422 (hoạt động chưa có dự phòng) · `ITINERARY_ACTIVITY_VERSION_CONFLICT` 409 · `ITINERARY_ACTIVITY_NOT_FOUND` 404 · `TRIP_NOT_EDITOR` 403.
- **Gọi lại và đồng thời:** gọi hai lần với cùng `version` ⇒ lần hai `409` (không đổi ngược).
- **Dữ liệu và quyền riêng tư:** không có.
- **Khác GĐ1:** **endpoint mới**. Dự phòng là khái niệm mới của bộ RD.

### 2.9 `GET /api/app/v1/itinerary/trips/{tripId}/itinerary/activities/{activityId}/alternatives` — 3 lựa chọn thay thế `[chưa có trên staging]`

- **Mục đích:** lấy 3 lựa chọn thay cho một hoạt động `kind = dining` hoặc `lodging`.
- **Phủ:** AC-LT-29.1.
- **Màn gọi và luồng:** RD-63c khi mở bảng đổi quán hoặc chỗ ở.
- **Auth:** Bearer; thành viên (đổi chỉ Chủ chuyến, Người sửa).
- **Request:** không tham số.
- **Response `200`:** `{ "activityId", "choices": [ { "rank", "place": Place, "distance": { "meters", "status" }, "price": PlacePrice, "isCurrent" } ] }`, tối đa 3; lựa chọn đang dùng có `isCurrent = true`. Giá thiếu: `price.status = unknown`, app ghi "chưa xác định" (AC-LT-29.1).
- **Lỗi:** `ITINERARY_ACTIVITY_NOT_FOUND` 404 · `ITINERARY_ACTIVITY_NOT_REPLACEABLE` 422 (`kind` không phải `dining`, `lodging`) · `TRIP_NOT_FOUND` 404.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** không có dữ liệu mới.
- **Khác GĐ1:** **endpoint mới**. GĐ1 trả `diningOptions`, `lodgingOptions` trong lịch. Mốc đo `distance`: CQ-IT-05 của GĐ1 vẫn mở.

### 2.10 `POST /api/app/v1/itinerary/trips/{tripId}/itinerary/activities/{activityId}/replacement` — thay quán hoặc chỗ ở `[chưa có trên staging]`

- **Mục đích:** thay đúng hoạt động đó bằng một lựa chọn khác.
- **Phủ:** AC-LT-29.2, 29.3 · R-05.1.
- **Màn gọi và luồng:** RD-63c khi chọn; thanh báo "Đã đổi chỗ ở sang <tên>" kèm Hoàn tác.
- **Auth:** Bearer; Chủ chuyến, Người sửa.
- **Header:** `Authorization`. Request: `version` (✔), `placeId` (✔, một trong các lựa chọn của §2.9).
- **Response `200`:** `ItineraryResult`. Giờ giữ nguyên; hai chặng nối tính lại; chi phí lưu trú hoặc ăn uống tính lại.
- **Lỗi:** `ITINERARY_PLACE_NOT_ALLOWED` 422 · `ITINERARY_ACTIVITY_VERSION_CONFLICT` 409 · `ITINERARY_ACTIVITY_NOT_FOUND` 404 · `TRIP_NOT_EDITOR` 403.
- **Gọi lại và đồng thời:** như §2.4.
- **Dữ liệu và quyền riêng tư:** không có.
- **Khác GĐ1:** **endpoint mới**. GĐ1 không có API đổi lựa chọn riêng.
- **Đã chốt 17/12/2026:** CQ-C04 (chỗ ở là hoạt động có giờ).

### 2.11 `POST /api/app/v1/itinerary/trips/{tripId}/itinerary/days` — thêm ngày `[chưa có trên staging]`

- **Mục đích:** thêm một ngày trống trước ngày đầu hoặc sau ngày cuối.
- **Phủ:** AC-LT-26.4 · R-05.6.
- **Màn gọi và luồng:** RD-63f "Thêm ngày trước" hoặc "Thêm ngày sau".
- **Auth:** Bearer; Chủ chuyến (Người sửa không được, CQ-C06 đã chốt).
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:** `itineraryVersion` (✔), `position` ∈ `before_first` · `after_last` (✔).
- **Response `201`:** `ItineraryResult`. Ngày đi hoặc ngày về của chuyến đổi theo; `Trip.version` tăng 1, `calendarDays` tăng 1. Không gắn "chưa khớp" vì thay đổi do chính lịch (CQ-C05).
- **Lỗi:** `ITINERARY_TOO_MANY_DAYS` 422 (vượt 14 ngày, AC-AI-17.3) · `ITINERARY_VERSION_CONFLICT` 409 · `TRIP_NOT_EDITOR` 403 · `TRIP_NOT_OWNER` 403.
- **Gọi lại và đồng thời:** cùng key ⇒ cùng kết quả.
- **Dữ liệu và quyền riêng tư:** không có.
- **Khác GĐ1:** **endpoint mới**. GĐ1 đổi `endDate` qua `PATCH` chuyến và mọi hoạt động giữ nguyên. Bản này thêm ngày ngay trong lịch và đồng bộ chuyến; chạm quyền sửa thông tin chuyến (OQ-19) nên CQ-C06.

### 2.12 `POST /api/app/v1/itinerary/trips/{tripId}/itinerary/days/{date}/move` — chuyển ngày `[chưa có trên staging]`

- **Mục đích:** chuyển cả một ngày sang chỗ khác; giờ trong ngày giữ nguyên.
- **Phủ:** AC-LT-26.1.
- **Màn gọi và luồng:** RD-63g "Chuyển ngày"; thanh báo "Đã chuyển tới <ngày>" kèm Hoàn tác.
- **Auth:** Bearer; Chủ chuyến, Người sửa.
- **Header:** `Authorization`. Request: `itineraryVersion` (✔), `toDate` (✔, một ngày của lịch khác `date`).
- **Response `200`:** `ItineraryResult`. Nội dung các ngày dịch chuyển theo thứ tự mới; `date` của hoạt động đổi theo; `dayIndex` giữ thứ tự `1..N`; ngày đi và ngày về của chuyến **không đổi**.
- **Lỗi:** `ITINERARY_VALIDATION_FAILED` 422 (`ITINERARY_DAYS_MISMATCH`) · `ITINERARY_VERSION_CONFLICT` 409 · `TRIP_NOT_EDITOR` 403.
- **Gọi lại và đồng thời:** gọi lại với `itineraryVersion` cũ ⇒ `409`.
- **Dữ liệu và quyền riêng tư:** không có.
- **Khác GĐ1:** **endpoint mới**. `destinationId` và chặng liên tỉnh đi theo nội dung ngày `[Sang chốt 17/12/2026 — CQ-C06]`.

### 2.13 `DELETE /api/app/v1/itinerary/trips/{tripId}/itinerary/days/{date}` — xoá ngày `[chưa có trên staging]`

- **Mục đích:** xoá một ngày cùng hoạt động và chặng của ngày đó.
- **Phủ:** AC-LT-26.2, 26.3 · R-05.6.
- **Màn gọi và luồng:** RD-63g sau khi hỏi "Xoá <ngày>?" kèm số hoạt động và số chuyến di chuyển bị xoá. Hai số này app lấy từ §2.1.
- **Auth:** Bearer; Chủ chuyến (Người sửa không được, CQ-C06 đã chốt).
- **Header:** `Authorization`. Request: query `itineraryVersion` (✔).
- **Response `200`:** `ItineraryResult`. Các ngày sau dồn lên; chuyến rút một ngày (`Trip.version` + 1).
- **Quy tắc nghiệp vụ:** xoá hết hoạt động của một ngày **không** xoá ngày (AC-LT-26.3); chỉ endpoint này xoá ngày. Lịch còn 1 ngày thì không xoá được.
- **Lỗi:** `ITINERARY_CANNOT_DELETE_LAST_DAY` 422 · `ITINERARY_VERSION_CONFLICT` 409 · `ITINERARY_VALIDATION_FAILED` 422 · `TRIP_NOT_EDITOR`, `TRIP_NOT_OWNER` 403.
- **Gọi lại và đồng thời:** như trên.
- **Dữ liệu và quyền riêng tư:** xoá hẳn nội dung ngày sau thời hạn hoàn tác.
- **Khác GĐ1:** **endpoint mới**.

### 2.14 `PATCH /api/app/v1/itinerary/trips/{tripId}/itinerary/legs/{legId}` — đổi phương tiện hoặc sửa chặng `[chưa có trên staging]`

- **Mục đích:** chặng `computed`: đổi phương tiện, thời gian và chi phí tính lại. Chặng `manual`: sửa điểm đầu, điểm cuối, giờ đi, giờ tới, chi phí.
- **Phủ:** AC-LT-31.1 → 31.4 · AC-LT-32.3 · R-05.1.
- **Màn gọi và luồng:** RD-58 mở chặng; RD-63k đổi phương tiện; RD-58b → 58f sửa chặng tự nhập.
- **Auth:** Bearer; Chủ chuyến, Người sửa.
- **Header:** `Authorization`; `Content-Type: application/merge-patch+json`.
- **Request:**

| Field | Kiểu | Áp cho | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `itineraryVersion` | integer | cả hai | ✔ | thường | |
| `transportMode` | enum | cả hai | `walking`, `motorbike`, `private_car`, `coach`, `train`, `ferry`, `plane`, `taxi_ride_hailing` | thường | Chặng `manual` chỉ nhận `plane`, `train`, `coach`, `ferry`, `private_car` |
| `from`, `to` | `LegEndpoint` | `manual` | `{ activityId }` hoặc `{ name }` | PII nhẹ | |
| `departAt`, `arriveAt` | `{ date, time }` | `manual` | `arriveAt` sau `departAt` | thường | Dời `departAt` mà không gửi `arriveAt` thì `arriveAt` dời theo, giữ độ dài chuyến; sửa `arriveAt` thì `departAt` đứng yên (AC-LT-32.3) |
| `costVnd` | integer \| null | `manual` | > 0 | thường | |

- **Response `200`:** `ItineraryResult`. Chỉ chặng đó đổi (R-05.1).
- **Quy tắc nghiệp vụ:**
  1. Thiếu dữ liệu: `duration`, `distance`, `cost` ghi `null` + `unknown` (AC-LT-31.1).
  2. Phương tiện `coach`, `train`, `plane`, `ferry`: Backend **không ước tính** thời gian theo quãng đường (AC-LT-31.4); chặng trả `duration.status = unknown` và `requiresManualEntry = true`; app mở chặng tự nhập (§2.15).
  3. Giờ tới muộn hơn giờ bắt đầu nơi kế tiếp: `lateByMinutes = N` (> 0); không dời giờ (AC-LT-31.3).
- **Lỗi:** `ITINERARY_LEG_NOT_FOUND` 404 · `ITINERARY_LEG_TIME_INVALID` 422 · `ITINERARY_ENUM_INVALID` 422 · `ITINERARY_LEG_ENDPOINT_INVALID` 422 · `ITINERARY_VERSION_CONFLICT` 409 · `TRIP_NOT_EDITOR` 403.
- **Gọi lại và đồng thời:** theo `itineraryVersion`; như §2.4.
- **Dữ liệu và quyền riêng tư:** tên bến, sân bay gõ tay là dữ liệu của chuyến, không ghi log.
- **Khác GĐ1:** **endpoint mới**. `TransportMode` thêm `ferry`; GĐ1 chia nội thành và liên tỉnh (BRULE-ATP-32), bản này cho mọi chặng `computed` chọn 1 trong 8 (AC-LT-31) — **đổi hành vi** `[Sang chốt 17/12/2026 — CQ-C03]`.

### 2.15 `POST /api/app/v1/itinerary/trips/{tripId}/itinerary/legs` — thêm chặng tự nhập `[chưa có trên staging]`

- **Mục đích:** thêm chuyến bay, xe khách, tàu: điểm đầu, điểm cuối, giờ đi, giờ tới (qua đêm được).
- **Phủ:** AC-LT-32.1, 32.2, 32.4 · R-05.5, R-05.2.
- **Màn gọi và luồng:** RD-58b → 58f.
- **Auth:** Bearer; Chủ chuyến, Người sửa.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:** các field như bảng §2.14 cột `manual`, cộng `itineraryVersion` (✔), `transportMode` (✔), `from`, `to`, `departAt`, `arriveAt` (✔), `costVnd` (tuỳ chọn). `from` hoặc `to` có thể là nơi trong lịch, bến xe, nhà ga, sân bay hoặc tên gõ tay (AC-LT-32.1).

```json
{ "itineraryVersion": 7, "transportMode": "plane",
  "from": { "name": "Sân bay Nội Bài" }, "to": { "activityId": "01900000-0000-7000-8000-0000000a1001" },
  "departAt": { "date": "2027-01-10", "time": "22:30" }, "arriveAt": { "date": "2027-01-11", "time": "00:40" }, "costVnd": 1450000 }
```

- **Response `201`:** `ItineraryResult`. Chặng nằm trước nơi bắt đầu sau nó; không có thì cuối ngày (AC-LT-32.4). Trùng giờ ghi `time_overlap` ở hoạt động liên quan, không chặn.
- **Lỗi:** `ITINERARY_LEG_TIME_INVALID` 422 (giờ tới không sau giờ đi) · `ITINERARY_LEG_ENDPOINT_INVALID` 422 · `ITINERARY_VALIDATION_FAILED` 422 · `ITINERARY_VERSION_CONFLICT` 409 · `COMMON_IDEMPOTENCY_*` · `TRIP_NOT_EDITOR` 403.
- **Gọi lại và đồng thời:** cùng key ⇒ cùng kết quả.
- **Dữ liệu và quyền riêng tư:** tên bến, sân bay gõ tay không ghi log.
- **Khác GĐ1:** **endpoint mới**. GĐ1: chi phí chặng liên tỉnh luôn `unknown`; chặng `manual` cho phép nhập `costVnd` tuỳ chọn.

### 2.16 `DELETE /api/app/v1/itinerary/trips/{tripId}/itinerary/legs/{legId}` — xoá chặng tự nhập `[chưa có trên staging]`

- **Mục đích:** xoá một chặng `manual`.
- **Phủ:** AC-LT-32.5.
- **Màn gọi và luồng:** RD-58; thanh báo "Đã xoá di chuyển" kèm Hoàn tác.
- **Auth:** Bearer; Chủ chuyến, Người sửa.
- **Header:** `Authorization`. Request: query `itineraryVersion` (✔).
- **Response `200`:** `ItineraryResult`.
- **Quy tắc nghiệp vụ:** chặng `computed` không xoá được (`ITINERARY_LEG_NOT_DELETABLE`).
- **Lỗi:** `ITINERARY_LEG_NOT_FOUND` 404 · `ITINERARY_LEG_NOT_DELETABLE` 422 · `ITINERARY_VERSION_CONFLICT` 409 · `TRIP_NOT_EDITOR` 403.
- **Gọi lại và đồng thời:** xoá lại ⇒ `404`; app coi là đã xong.
- **Dữ liệu và quyền riêng tư:** như §2.5.
- **Khác GĐ1:** **endpoint mới**.

### 2.17 `GET /api/app/v1/itinerary/trips/{tripId}/itinerary/cost` — chi phí ước tính `[chưa có trên staging]`

- **Mục đích:** lấy tổng, 6 nhóm, từng khoản và phần "chưa gồm" để hiện ở RD-64.
- **Phủ:** AC-LT-33.1 → 33.6 · R-05.9 · BR-01.
- **Màn gọi và luồng:** RD-64 khi mở và sau khi đổi số người hay ngân sách ([trip.md](trip.md) §2.5). "Tìm cách rẻ hơn" mở [optimize.md](optimize.md) khi lịch đã lưu, hoặc [plan.md](plan.md) §2.1 với `adjustments = ["cheaper"]` khi đang xem phương án (AC-LT-33.5).
- **Auth:** Bearer; thành viên.
- **Request:** không tham số.
- **Response `200`:** `CostEstimate` (§3.7) của lịch đã lưu.

```json
{ "success": true, "data": { "isEstimate": true, "totalVnd": 2870000, "budgetVnd": 3000000,
  "isOverBudget": false, "overBudgetVnd": 0, "isIncomplete": true, "excludesIntercityTransport": false,
  "notIncluded": ["attraction_tickets"], "travelerCountUsed": 2, "isTravelerCountAssumed": false,
  "categories": [ { "category": "attraction_tickets", "amountVnd": 360000, "status": "partial", "basedOnTopChoice": false,
    "sources": [ { "name": "Nguồn dữ liệu địa điểm", "updatedAt": "2026-10-20T00:00:00Z" } ],
    "items": [
      { "activityId": "01900000-0000-7000-8000-0000000a1001", "label": "Bán đảo Sơn Trà", "amountVnd": 360000, "status": "known", "isIncluded": true },
      { "activityId": "01900000-0000-7000-8000-0000000a1002", "label": "Bảo tàng Điêu khắc Chăm", "amountVnd": null, "status": "unknown", "isIncluded": false } ] } ],
  "calculatedAt": "2026-12-17T09:41:00Z" } }
```

- **Quy tắc nghiệp vụ:**
  1. Công thức như GĐ1 `itinerary-api.md` §3.8 (dự phòng 10% làm tròn lên nghìn, lưu trú theo ⌈người/2⌉ phòng × đêm, ăn uống 3 bữa, vé × người) (AC-LT-33.1, 33.6).
  2. Khoản thiếu giá: `isIncluded = false`, nhóm có `status = partial` và `notIncluded`; tổng `isIncomplete = true`; **không cộng như 0** (AC-LT-33.2).
  3. Chưa có số người: tính cho 1 người, `isTravelerCountAssumed = true` (AC-LT-33.3). Chưa đặt ngân sách: `budgetVnd = null`, `isOverBudget = false` (AC-LT-33.4, [plan.md](plan.md) §2.4 quy tắc 2).
  4. Hoạt động có `budgetVnd` riêng (AC-LT-28.2) dùng số đó thay giá của nơi.
  5. Chặng `manual` có `costVnd` tính vào `transport`; chặng liên tỉnh `computed` vẫn `unknown`, giữ `excludesIntercityTransport` như GĐ1.
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `ITINERARY_NOT_FOUND` 404.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** không có dữ liệu cá nhân ngoài chuyến.
- **Khác GĐ1:** additive: thêm `categories[].items[]`; endpoint riêng (GĐ1 chỉ có `costEstimate` trong lịch). Hiện trạng Backend (24ed059): `costing` có công thức, chưa có `items`.

### 2.18 `GET /api/app/v1/routing/trips/{tripId}/itinerary/map` — bản đồ chuyến đi

Giữ nguyên hình dạng và quy tắc của GĐ1 `route-api.md` §2.1 (`ItineraryMap`). Thay đổi cho bộ RD:

| Điểm | Thay đổi | Căn cứ |
|---|---|---|
| Chọn ngày hoặc cả chuyến | Giữ query `date`; vắng = mọi ngày (RD-56d) | AC-LT-35.1, 35.2 |
| Nơi không có toạ độ | Nằm trong `unlocatable`, không đặt ghim giả; giữ số thứ tự | AC-LT-35.3, R-05.10 |
| Ngày không có hoạt động | `points = []`; app ghi "Ngày này chưa có hoạt động" | AC-LT-35.4 |
| Chặng xe khách, tàu, máy bay | `segments[].status = unavailable`; thời gian theo giờ đã nhập ở chặng `manual` | AC-LT-35.5 |
| Nơi tuỳ chọn ghim | Có `coordinates`, hiện như nơi thường | AC-LT-30.5 |
| Thứ tự ghim | Theo `position` (không phải giờ) | CQ-C01 |

Auth, quyền, lỗi như GĐ1; thành viên mọi vai trò xem được. Hiện trạng Backend (24ed059): endpoint có. Khác GĐ1: không đổi shape, thứ tự ghim đổi theo `position`.

### 2.19 `POST /api/app/v1/itinerary/trips/{tripId}/itinerary/undo` — hoàn tác thao tác sửa `[chưa có trên staging]`

- **Mục đích:** quay lại đúng trạng thái trước một thao tác sửa vừa làm.
- **Phủ:** AC-LT-25.1, 25.3 → 25.5 · AC-LT-26.1 · AC-LT-28.1 · AC-LT-29.3 · AC-LT-32.5 · mọi thanh báo "Hoàn tác" (5 giây ở app).
- **Màn gọi và luồng:** thanh báo "Hoàn tác" trong 5 giây trên màn; Backend giữ khôi phục được 30 giây để chịu độ trễ mạng.
- **Auth:** Bearer; người đã làm thao tác.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:** `undoToken` (✔, từ `ItineraryResult.undo.token`).
- **Response `200`:** `ItineraryResult` sau khi hoàn tác. Hoàn tác không động tới lượt AI.
- **Quy tắc nghiệp vụ:**
  1. Chỉ hoàn tác khi các hoạt động, chặng, ngày liên quan **chưa bị ai sửa tiếp** từ lúc thao tác; nếu đã sửa: `409 ITINERARY_UNDO_CONFLICT`, lịch giữ nguyên.
  2. Mỗi thao tác hoàn tác một lần. Không có "làm lại".
  3. Hoàn tác tính lại chặng và chi phí như thao tác thường.
- **Lỗi:** `ITINERARY_UNDO_EXPIRED` 410 · `ITINERARY_UNDO_CONFLICT` 409 · `ITINERARY_UNDO_NOT_FOUND` 404 · `TRIP_NOT_EDITOR` 403.
- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng kết quả.
- **Dữ liệu và quyền riêng tư:** giữ bản sao ngắn hạn của phần bị đổi (gồm `note`), xoá sau 30 giây.
- **Khác GĐ1:** **endpoint mới**. Cách khác là app tự gửi thao tác ngược, sẽ mất `note`, `backup` của hoạt động đã xoá. Chờ chốt ở CQ-C02.
- **Đã chốt 17/12/2026:** CQ-C02.

## 3. Mô hình dữ liệu

### 3.1 `ItineraryResult`

Thân response của mọi thao tác sửa.

| Field | Kiểu | Null | Mô tả |
|---|---|---|---|
| `itinerary` | `Itinerary` | — | Lịch sau khi sửa (§3.2) |
| `changedActivityIds` | UUIDv7[] | — | Hoạt động bị thêm, đổi hoặc xoá, để app tô sáng |
| `unscheduledSuggestionId` | UUIDv7 | ✔ | Có khi §2.3 đưa nơi vào "gợi ý chưa xếp giờ" |
| `undo` | `{ token, expiresAt }` | ✔ | `null` với thao tác không hoàn tác được |

### 3.2 `Itinerary`

Giữ GĐ1 §3.9 (`tripId`, `version`, `timezone`, `mismatch`, `days`, `unscheduledSuggestions`, `lodgingOptions`, `costEstimate`, `selectedAt`, `updatedAt`). Khác: ngày trống hợp lệ; `unscheduledSuggestions[].id`.

### 3.3 `Activity`

Giữ GĐ1 §3.4 và thêm:

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `version` | integer | — | | thường | ≥ 1, tăng mỗi lần hoạt động đổi (R-07.6) |
| `position` | integer | — | | thường | Thứ tự trong ngày, từ 1 |
| `kind` | enum | — | | thường | `attraction` · `dining` · `lodging` · `tour` |
| `durationMinutes` | integer | ✔ | Chưa biết thời lượng | thường | |
| `tourId` | UUIDv7 | ✔ | Không phải tour | thường | |
| `eventId` | UUIDv7 | ✔ | Không phải sự kiện | thường | Sự kiện đã thêm ([event.md](event.md)); tên, nơi, giờ là bản chụp lúc thêm |
| `backup` | `{ place: Place }` | ✔ | Chưa có dự phòng | thường | |
| `note` | string | ✔ | Chưa có ghi chú | PII | ≤ 500 ký tự |
| `budgetVnd` | integer | ✔ | Dùng giá của nơi | thường | |
| `warnings[]` | `{ type, relatedActivityId, suggestedStartTime }` | — | | thường | `type` ∈ `time_overlap` · `outside_opening_hours` · `opening_hours_unknown`; `suggestedStartTime` `HH:mm` \| null |

`Place.origin`: `catalog` · `user_manual` · `user_pinned`. Nơi `user_manual` có `coordinates = null`.

### 3.4 `PlaceSearchResult` `[chưa có trên staging]`

`{ kind, place, tour }`: đúng một trong `place`, `tour` khác `null`. `kind = tour` thì `tour` là `TourSummary` ([tour.md](tour.md) §3.1). Staging §2.2 trả `Place[]`; kiểu này chỉ cần khi có tìm tour.

### 3.5 `Leg`

Giữ GĐ1 §3.6 và thêm:

| Field | Kiểu | Null | Nghĩa của null | Mô tả |
|---|---|---|---|---|
| `origin` | enum | — | | `computed` · `manual` |
| `transportMode` | enum | ✔ | Chưa chọn | 8 loại: `walking`, `motorbike`, `private_car`, `coach`, `train`, `ferry`, `plane`, `taxi_ride_hailing` |
| `lateByMinutes` | integer | ✔ | Không trễ hoặc không biết | Tới nơi sau giờ bắt đầu nơi kế tiếp (AC-LT-31.3) |
| `requiresManualEntry` | boolean | — | | `true` với `coach`, `train`, `plane`, `ferry` chưa nhập giờ |
| `from`, `to` | `LegEndpoint` | ✔ | Chặng `computed` dùng `fromActivityId`, `toActivityId` | Chặng `manual` |
| `departAt`, `arriveAt` | `{ date, time }` | ✔ | Chặng `computed` | Chặng `manual`; `arriveAt.date` có thể là ngày sau |

### 3.6 Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `Activity.kind` | `attraction` tham quan · `dining` quán ăn · `lodging` chỗ ở · `tour` | AC-LT-30 |
| `Place.origin` | `catalog` · `user_manual` · `user_pinned` | AC-LT-30.4, 30.5 |
| `TransportMode` | 8 loại ở §3.5; thêm `ferry` so với GĐ1 | AC-LT-31 |
| `ActivityWarning.type` | Như GĐ1 §3.4 | |

App gặp giá trị lạ: README §1.1.

### 3.7 `CostEstimate`

Giữ GĐ1 §3.8 và thêm `categories[].items[] = { activityId \| legId, label, amountVnd (null khi thiếu), status (known · unknown), isIncluded }`. `budgetVnd` có thể `null`.

### Vòng đời

| Từ | Sang | Do việc gì |
|---|---|---|
| (chưa có) | Lịch `version = 1` | Chọn phương án ([plan.md](plan.md) §2.6) |
| Lịch `version = n` | `n + 1` | Mọi thao tác sửa ở file này, và hoàn tác |
| Hoạt động tồn tại | Đã xoá, khôi phục được 30 giây | §2.5, §2.19 |
| Đã xoá | Mất hẳn | Hết 30 giây |

### Lỗi theo trường

Dùng khuôn `fieldErrors` của [trip.md](trip.md) §3. `field` là đường dẫn trong body (`custom.coordinates`, `items[0].activityId`).

### Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Lịch, hoạt động, chặng | thường | Cơ sở dữ liệu Backend | Tới khi xoá chuyến | Xoá cùng chuyến |
| `note`, tên và địa chỉ nơi tuỳ chọn | PII | Cơ sở dữ liệu Backend | Như lịch | Xoá |
| Bản sao hoàn tác | PII (gồm `note`) | Cơ sở dữ liệu Backend | 30 giây | Xoá |

Không gửi dữ liệu của file này ra dịch vụ ngoài, trừ dịch vụ tuyến đường nhận toạ độ hai nơi liền nhau khi tính chặng (GĐ1). Nơi `manual` không toạ độ không gửi.

## 4. Mã lỗi

Mã chung: README §1.3. `TRIP_NOT_FOUND`, `TRIP_NOT_OWNER`: [trip.md](trip.md) §4. `ITINERARY_NOT_FOUND`, `ITINERARY_VERSION_CONFLICT`, `ITINERARY_VALIDATION_FAILED`, `ITINERARY_ACTIVITY_NOT_FOUND`, `ITINERARY_ACTIVITY_TIME_INVALID`, `ITINERARY_TIME_FORMAT_INVALID`, `ITINERARY_DAYS_MISMATCH`, `ITINERARY_PLACE_NOT_ALLOWED`: GĐ1 `itinerary-api.md` §4.1. `TOUR_NOT_FOUND`: [tour.md](tour.md) §4. `EVENT_NOT_FOUND`, `EVENT_ENDED`: [event.md](event.md) §4.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `TRIP_NOT_EDITOR` | 403 | Bạn chỉ xem được lịch trình này, không sửa được. | You can view this itinerary but not edit it. | Ẩn nút sửa (R-07.4) |
| `ITINERARY_ACTIVITY_VERSION_CONFLICT` | 409 | Hoạt động này vừa được người khác sửa. | This activity was just changed by someone else. | Hiện bản mới, cho chọn bản giữ |
| `ITINERARY_CUSTOM_PLACE_INVALID` | 422 (fieldError) | Cần nhập tên nơi; nơi ghim cần có vị trí. | A name is required; a pinned place needs a location. | Hiện dưới ô |
| `ITINERARY_DURATION_OUT_OF_RANGE` | 422 (fieldError) | Thời lượng từ 5 phút đến 24 giờ. | Duration must be 5 minutes to 24 hours. | Hiện dưới ô |
| `ITINERARY_NOTE_TOO_LONG` | 422 (fieldError) | Ghi chú quá dài. | Note is too long. | Hiện dưới ô |
| `ITINERARY_BUDGET_NOT_POSITIVE` | 422 (fieldError) | Ngân sách hoạt động phải lớn hơn 0. | Activity budget must be greater than 0. | Hiện dưới ô |
| `ITINERARY_BACKUP_NOT_ALLOWED` | 422 (fieldError) | Nơi dự phòng không hợp lệ. | Invalid backup place. | Hiện dưới ô |
| `ITINERARY_NO_BACKUP` | 422 | Hoạt động này chưa có nơi dự phòng. | This activity has no backup place. | Ẩn nút đổi |
| `ITINERARY_ORDER_MISMATCH` | 422 (fieldError) | Danh sách thứ tự không khớp các hoạt động trong ngày. | The order list does not match the day's activities. | Tải lại §2.1 |
| `ITINERARY_SUGGESTION_NOT_FOUND` | 404 | Gợi ý này không còn. | This suggestion is no longer available. | Tải lại §2.1 |
| `ITINERARY_ACTIVITY_NOT_REPLACEABLE` | 422 | Hoạt động này không đổi được. | This activity cannot be replaced. | |
| `ITINERARY_TOO_MANY_DAYS` | 422 | Chuyến đi tối đa 14 ngày. | A trip can last at most 14 days. | |
| `ITINERARY_CANNOT_DELETE_LAST_DAY` | 422 | Không xoá được ngày cuối cùng của chuyến. | The last remaining day cannot be deleted. | |
| `ITINERARY_LEG_NOT_FOUND` | 404 | Không tìm thấy chặng di chuyển. | Leg not found. | Tải lại §2.1 |
| `ITINERARY_LEG_NOT_DELETABLE` | 422 | Chặng này do hệ thống tính, không xoá được. | This leg is computed and cannot be deleted. | |
| `ITINERARY_LEG_TIME_INVALID` | 422 (fieldError) | Giờ tới phải sau giờ đi. | Arrival must be after departure. | Hiện dưới ô |
| `ITINERARY_LEG_ENDPOINT_INVALID` | 422 (fieldError) | Điểm đầu hoặc điểm cuối chưa hợp lệ. | Invalid start or end point. | Hiện dưới ô |
| `ITINERARY_ENUM_INVALID` | 422 (fieldError) | Giá trị không có trong danh sách. | Value is not in the allowed list. | Hiện dưới ô |
| `ITINERARY_UNDO_EXPIRED` | 410 | Đã quá thời gian hoàn tác. | The undo window has passed. | Bỏ nút |
| `ITINERARY_UNDO_CONFLICT` | 409 | Không hoàn tác được vì lịch đã đổi tiếp. | Cannot undo because the itinerary changed since. | Giữ lịch, báo |
| `ITINERARY_UNDO_NOT_FOUND` | 404 | Không có thao tác nào để hoàn tác. | Nothing to undo. | |
| `PLACE_QUERY_INVALID` | 422 (fieldError) | Từ khoá tìm chưa hợp lệ. | Invalid search query. | |

## 5. Mock

Bearer `mock:user-a` (Chủ chuyến), `mock:editor` (Người sửa), `mock:viewer` (Người xem). Chuyến mẫu `…0b0001` có lịch `version = 7`, 3 ngày, một ngày trống.

| Đầu vào | Kết quả |
|---|---|
| `GET …/itinerary` | Lịch mẫu, ngày 2 trống, 1 gợi ý chưa xếp giờ |
| `GET …/itinerary` với `mock:viewer` | `200` |
| Bất kỳ thao tác sửa với `mock:viewer` | `403 TRIP_NOT_EDITOR` |
| `GET /place/trips/…/places?q=bien` | Trả "Biển Mỹ Khê" (khớp không dấu) |
| `POST …/activities` `source = catalog` hợp lệ | `201`, hoạt động mới `isManuallyEdited = true` |
| `POST …/activities` `source = pinned` thiếu `coordinates` | `422`, fieldError `ITINERARY_CUSTOM_PLACE_INVALID` |
| `POST …/activities` nơi chưa có thời lượng, không gửi `durationMinutes` | `201`, vào gợi ý chưa xếp giờ |
| `PATCH …/activities/{id}` giờ trùng hoạt động khác | `200`, cảnh báo `time_overlap` kèm `suggestedStartTime` |
| `PATCH …/activities/{id}` `version` cũ | `409 ITINERARY_ACTIVITY_VERSION_CONFLICT`, `currentActivity` |
| `PATCH` hai hoạt động khác nhau song song | Cả hai `200` |
| `PUT …/days/{date}/order` hợp lệ | `200`, `startTime` giữ nguyên, `position` đổi |
| `POST …/backup-swap` khi chưa có dự phòng | `422 ITINERARY_NO_BACKUP` |
| `POST …/replacement` | `200`, giờ giữ nguyên |
| `POST …/days` `after_last` khi chuyến đã 14 ngày | `422 ITINERARY_TOO_MANY_DAYS` |
| `DELETE …/days/{date}` khi còn 1 ngày | `422 ITINERARY_CANNOT_DELETE_LAST_DAY` |
| `PATCH …/legs/{legId}` `transportMode = plane` | `200`, `duration.status = unknown`, `requiresManualEntry = true` |
| `POST …/legs` giờ tới trước giờ đi | `422 ITINERARY_LEG_TIME_INVALID` |
| `GET …/cost` | Mẫu §2.17, `isIncomplete = true` |
| `POST …/undo` trong 30 giây | `200` |
| `POST …/undo` khi lịch đã đổi tiếp | `409 ITINERARY_UNDO_CONFLICT` |
| `POST …/undo` sau 30 giây | `410 ITINERARY_UNDO_EXPIRED` |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.3-draft | 23/12/2026 | Sửa theo review PR 56: thân §2.2 theo `/place/destinations/{destinationId}/places` (`destinationId` là path, `kind` → `type`, bỏ tour và lỗi `TRIP_NOT_FOUND`, `TRIP_NOT_EDITOR`, thêm `PLACE_DESTINATION_NOT_FOUND`; trỏ shape `Place` sang `place-api.md` §2.1); tìm tour và `PlaceSearchResult` ghi `[chưa có trên staging]` | Không. Theo `place-api.md` v0.1 đã ký |
| v0.2-draft | 22/12/2026 | Khớp backend staging (Sang chốt 22/12/2026): thêm, xoá, đổi thứ tự là một `PUT …/itinerary/activities` cả lịch kèm `version`; `PATCH` hoạt động chỉ đổi `isPinned`; tìm nơi theo điểm đến `/place/destinations/{destinationId}/places`; các mục chưa có ghi `[chưa có trên staging]`. Shape theo `itinerary-api.md` v0.11 | Không. Theo contract đã ký trên staging |
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm C phần 1: xem lịch, tìm nơi, thêm, sửa, xoá hoạt động, đổi thứ tự, gợi ý chưa xếp giờ, dự phòng, đổi quán hay chỗ ở, quản lý ngày, chặng, chặng tự nhập, chi phí chi tiết, bản đồ (giữ GĐ1), hoàn tác. Nguồn: PRD v0.8 FR-LT-24 → 33, 35. Chờ duyệt | Chưa. Cần CASC-E khi Backend nhận: sửa theo thao tác với `version` từng hoạt động, nơi tuỳ chọn, thứ tự tách khỏi giờ, `ferry`, hoàn tác |
| v0.1-draft | 17/12/2026 | Nhóm E: thêm `source = event`, `eventId`, bản chụp sự kiện, lỗi `ITINERARY_EVENT_DATE_INVALID` ([event.md](event.md) §2.5) | Chưa. Additive |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-C01 | Thứ tự trong ngày độc lập với giờ (AC-LT-25.3) hay suy từ giờ như GĐ1 (CQ-IT-03)? | §2.1, §2.6, §2.18 | **Đã chốt 17/12/2026 như bản nháp:** Độc lập, `position` riêng |
| CQ-C02 | Hoàn tác do Backend giữ (mã `undo`, 30 giây) hay app tự gửi thao tác ngược? | §2.19 | **Đã chốt 17/12/2026 như bản nháp:** Backend giữ |
| CQ-C03 | Bỏ ràng buộc "nội thành chỉ đi bộ, xe máy, taxi, ô tô; liên tỉnh chỉ máy bay, tàu, xe khách, ô tô" của GĐ1 để mọi chặng chọn 1 trong 8? | §2.14 | **Đã chốt 17/12/2026 như bản nháp:** Cho chọn 1 trong 8 |
| CQ-C04 | Nơi tuỳ chọn (nhập tay, ghim) lưu và xoá cùng chuyến? Chỗ ở là hoạt động có giờ (nhận phòng) hay chỉ là lựa chọn theo điểm đến như GĐ1? Có bỏ được một gợi ý chưa xếp giờ không? | §2.3, §2.10 | **Đã chốt 17/12/2026 như bản nháp:** Có; chỗ ở là hoạt động; chưa có cách bỏ gợi ý |
| CQ-C05 | Thêm hoặc xoá ngày trong lịch có đổi ngày về của chuyến không | §2.11, §2.13 | **Đã chốt 17/12/2026 như bản nháp:** Có, kèm `Trip.version` + 1 |
| CQ-C06 | Người sửa được thêm, chuyển, xoá ngày không (đổi ngày chuyến là quyền Chủ chuyến theo OQ-19)? | §2.11 → §2.13 | **Đã chốt 17/12/2026 như bản nháp:** Chỉ Chủ chuyến thêm và xoá ngày; chuyển ngày cho cả Người sửa |
