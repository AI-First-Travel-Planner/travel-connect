---
version: v0.3-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-KP-58, 60, 74, 75 · R-11.1, R-11.2, R-11.5 · BR-01
calls_ai: no
---
# place.md — Chi tiết nơi, chấm sao, đóng góp nơi (nhóm E, phần 4)

> Contract giữa app Android và Backend cho **trang chi tiết một nơi** (ảnh, đánh giá, giờ mở cửa, nơi gần, "có trong lịch trình của ai"), **thêm nơi vào chuyến**, **chấm sao**, và **đóng góp**: gửi nơi mới, đề xuất sửa, báo đóng cửa, xem kết quả. Màn: RD-06 đến 06n, RD-42 đến 42j.
> Mô hình `Place` và `OpeningHours`, `VisitDuration`, `PlacePrice` là của GĐ1 (`place-api.md` §3); file này **mở rộng** bằng `PlaceDetail` (§3.1) và không đổi field cũ. Tìm nơi theo điểm đến ở GĐ1: `place-api.md` §2.1. Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Contract này không gọi AI.**

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-KP-58 | Chi tiết địa điểm | Chi tiết nơi (§2.1); nơi gần trong 15 km (§2.2); chuyến thêm được (§2.4); thêm vào chuyến ([itinerary.md](itinerary.md)) | Bản đồ nhỏ (Mapbox, ADR-E05), mở liên kết nhà cung cấp, chọn ngày giờ khi thêm |
| FR-KP-60 | Chấm sao, đánh giá | Chấm, xoá, danh sách đánh giá (§2.5 đến §2.7); "có trong lịch trình của ai" (§2.3) | Hiện sao, ô viết nhận xét |
| FR-KP-74 | Đóng góp nơi mới | Kiểm link (§2.8); gửi (§2.9); Đóng góp của tôi (§2.10); sửa, rút lại (§2.11, §2.12) | Ghim trên bản đồ (Mapbox) |
| FR-KP-75 | Đề xuất sửa, báo đóng cửa | Gửi đề xuất (§2.9, `kind = correction` hoặc `closed_report`) | Biểu mẫu |

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** domain `place` (`/api/app/v1/place/…`), cùng domain với `place-api.md` GĐ1. Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2.
- **Thiếu ≠ 0** (BR-01): giờ mở cửa, giá, thời lượng, điểm đánh giá không biết thì `null` kèm `status = unknown`; app hiện "chưa xác định" **từng phần** (AC-KP-58.1), không hiện 0.
- **Nơi chưa hỗ trợ** (R-11.1, AC-KP-58.4): nơi ở thành phố chưa có dữ liệu không có `Place`; Backend trả `PLACE_NOT_FOUND` và app, khi người dùng đến từ một nơi tìm bằng bản đồ, hiện "chưa hỗ trợ" và mời **đóng góp** (§2.9). Mọi nơi ở Việt Nam chọn được ở bước chọn điểm đến (AC-NN-88.1), dữ liệu nạp dần.
- **Nơi gần** chỉ trong **15 km** quanh nơi này, gần trước (AC-KP-58.2). Đây là khoảng cách giữa hai nơi trong danh mục, **không dùng vị trí thiết bị**.
- **Điểm chung** (`ReviewSummary.averageStars`, §2.6) tính từ lần chấm sao của người dùng (§2.5). Gộp thêm bốn tiêu chí chấm trong bài check-in ([feed.md](feed.md) `FourRatings`, `[Sang chốt 17/12/2026 — CQ-E10]`) là `[chưa có trên staging]`. Chưa ai chấm: `null`, app hiện "Đánh giá: chưa xác định" (AC-KP-60.1). Điểm của nguồn ngoài ở GĐ1 (`Place.rating`) **giữ riêng**, không trộn.
- **Đóng góp vào hàng AD-05** (R-11.2): người dùng chỉ **gửi**; quản trị duyệt ở web quản trị. Người dùng thấy trạng thái và, khi chưa nhận, **đúng lý do quản trị chọn** (AC-KP-74.4).
- **Không gửi trùng** (R-11.5, AC-KP-74.2): nơi đã có thì Backend trả nơi có sẵn, không nhận đóng góp.
- **Chặn nhau:** đánh giá và chuyến của người đã chặn nhau không hiện.

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Nơi (`Place`) | Một bản ghi trong danh mục địa điểm của Backend |
| Đánh giá | Lần chấm sao 1 đến 5 kèm nhận xét ngắn tuỳ chọn của một người cho một nơi |
| Đóng góp | Một đề xuất gửi lên quản trị: nơi mới, sửa thông tin, hoặc báo đóng cửa |
| Chuyến thêm được | Chuyến mình là `owner` hoặc `editor`, chưa kết thúc |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Mở nơi | RD-06 đến 06g | §2.1, rồi §2.2 và §2.6 khi cuộn |
| Thêm vào chuyến | RD-06h, 06i, M02 | §2.4 → [itinerary.md](itinerary.md) §2.3 (thêm hoạt động) hoặc §2.10 (thay chỗ ở đã có) |
| Chấm sao | RD-06k | §2.5, xoá §2.7 |
| "Có trong lịch trình của ai" | RD-06l | §2.3 |
| Báo sai, đóng cửa | RD-06m, 06n | §2.9 |
| Gửi nơi mới | RD-42 đến 42h | §2.8 → §2.9 |
| Đóng góp của tôi | RD-42i, 42j | §2.10 → §2.11 / §2.12 |

## 2. Endpoint

### 2.0 Đối chiếu backend staging (22/12/2026)

| § | Staging | Ghi chú |
|---|---|---|
| Tìm nơi | `GET /place/destinations/{destinationId}/places?type&q&limit&offset` | Có trên staging, chưa có mục riêng ở file này: `place-api.md` v0.1 §2.1. Trả `Place` của staging (không `address`, ảnh, điểm cộng đồng) |
| 2.1, 2.2 | — | Chi tiết nơi, nơi gần: chưa có. Màn chi tiết nơi dùng dữ liệu `Place` từ lịch trình hoặc danh sách tìm nơi |
| 2.3 | `GET /community/places/{placeId}/shared-trips` | `SharedTripSummary[]`, offset (`community-api.md` §2.11) |
| 2.4 | — | Chưa có |
| 2.5 | `PUT /community/places/{placeId}/reviews/me` | Body `{stars 1–5, content ≤1000}`; trả `Review` (`community-api.md` §2.11, §3.10) |
| 2.6 | `GET /community/places/{placeId}/reviews`, `GET …/review-summary` | `Review[]` offset; tóm tắt `{placeId, count, averageStars, myReview}` |
| 2.7 | `DELETE /community/places/{placeId}/reviews/me` | |
| 2.8 đến 2.12 | — | Đóng góp địa điểm: chưa có |


### 2.1 `GET /api/app/v1/place/places/{placeId}` — chi tiết nơi `[chưa có trên staging]`

- **Mục đích:** mở trang chi tiết một nơi.
- **Phủ:** AC-KP-58.1, 58.4 · R-11.1.
- **Màn gọi và luồng:** RD-06, 06b, 06d đến 06g; mở từ bài ([feed.md](feed.md)), từ lịch trình, từ tìm kiếm ([search.md](search.md)), từ bản đồ ([discover-map.md](discover-map.md)).
- **Auth:** Bearer.
- **Response `200`:** `PlaceDetail` (§3.1).

```json
{ "success": true, "data": {
  "place": { "id": "01900000-0000-7000-8000-0000000e0101", "destinationId": "01900000-0000-7000-8000-0000000a0001", "type": "dining",
             "name": "Quán Bà Dưỡng", "coordinates": { "lat": 16.0678, "lng": 108.2208 }, "interestTags": ["food"], "dishes": ["Mì Quảng"],
             "openingHours": { "status": "unknown", "weekly": null, "closedDates": [] },
             "visitDuration": { "minutes": null, "status": "unknown", "source": null, "updatedAt": null },
             "price": { "amountVnd": 45000, "status": "known", "unit": "per_person", "isEstimate": true, "source": "catalog", "updatedAt": "2026-11-01T00:00:00Z" },
             "rating": 4.4, "ratingCount": 312, "providerUrl": null, "source": "catalog", "updatedAt": "2026-11-01T00:00:00Z" },
  "address": "10 Trần Bình Trọng, Hải Châu, Đà Nẵng",
  "photos": [ { "mediaId": "01900000-0000-7000-8000-0000000e0501", "url": "https://cdn.example.test/afp/place/e0501.jpg", "thumbUrl": "https://cdn.example.test/afp/place/e0501_t.jpg", "width": 1200, "height": 800 } ],
  "reviewSummary": { "placeId": "01900000-0000-7000-8000-0000000e0101", "count": 18, "averageStars": 4.2, "myReview": null },
  "savedByMe": false, "inItinerariesCount": 6 } }
```

- **Quy tắc nghiệp vụ:**
  1. `place` giữ nguyên hình dạng GĐ1; không đổi nghĩa field.
  2. `address` là `null` khi nguồn chưa có (app hiện "chưa xác định"); **thêm mới** (§3.1).
  3. `photos` là ảnh của nơi từ nguồn danh mục **và** ảnh từ bài check-in công khai (đã qua kiểm nội dung); tối đa 12, mới trước. Rỗng thì app hiện ô biểu tượng (B-06 trong BLOCKERS: GĐ1 chưa có ảnh nơi `[Sang chốt 17/12/2026 — CQ-E11]`).
  4. `reviewSummary` cùng shape `ReviewSummary` (§3.2a) của §2.6; `myReview` là đánh giá của người gọi (§3.2) hoặc `null`.
  5. `inItinerariesCount` đếm chuyến công khai ghé nơi này (AC-KP-60.3), không đếm chuyến riêng.
- **Lỗi:** `PLACE_NOT_FOUND` 404.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** không có dữ liệu cá nhân của người khác ở endpoint này.
- **Khác GĐ1:** **endpoint mới** (GĐ1 chỉ có tìm theo điểm đến). Hiện trạng Backend (24ed059): có bảng nơi và `GET` theo điểm đến; chưa có `address`, ảnh nơi, điểm cộng đồng.
- **Đã chốt 17/12/2026:** CQ-E10, CQ-E11.

### 2.2 `GET /api/app/v1/place/places/{placeId}/nearby` — nơi gần `[chưa có trên staging]`

- **Mục đích:** hiện "Nơi gần đây" ở trang chi tiết.
- **Phủ:** AC-KP-58.2.
- **Màn gọi và luồng:** RD-06f.
- **Auth:** Bearer.
- **Request:** query `type` (`attraction` · `lodging` · `dining`, tuỳ chọn), `limit` (1–30, mặc định 10), `offset`.
- **Response `200`:** `PlaceBrief[]` (§3.3) kèm `distanceMeters`, `pagination {limit, offset, total}` (README §1.5); chỉ nơi trong 15 km, gần trước.

```json
{ "success": true, "data": [
  { "placeId": "01900000-0000-7000-8000-0000000e0102", "name": "Chùa Cầu", "type": "attraction", "destinationName": "Hội An", "distanceMeters": 800, "rating": 4.6, "coverImage": null } ],
  "pagination": { "limit": 10, "offset": 0, "total": 1 } }
```

- **Quy tắc nghiệp vụ:** nơi không có toạ độ không thuộc danh sách (không tính được khoảng cách, không đoán). Rỗng thì app hiện "Chưa có nơi nào gần đây".
- **Lỗi:** `PLACE_NOT_FOUND` 404 · `COMMON_VALIDATION_FAILED` 422.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Khác GĐ1:** **endpoint mới**.

### 2.3 `GET /api/app/v1/community/places/{placeId}/shared-trips` — có trong lịch trình của ai

- **Mục đích:** hiện các chuyến công khai có ghé nơi này.
- **Phủ:** AC-KP-60.3.
- **Màn gọi và luồng:** RD-06l.
- **Auth:** Bearer.
- **Request:** query `limit` (1–30, mặc định 10), `offset`.
- **Response `200`:** `SharedTripSummary[]` ([shared-trip.md](shared-trip.md) §3.1) + `pagination {limit, offset, total}` (`community-api.md` §2.11); mở tiếp bằng [shared-trip.md](shared-trip.md) §2.2.
- **Quy tắc nghiệp vụ:** chỉ chuyến `public` có hoạt động ở nơi này; chuyến **của mình** chỉ khi đã `public`; bỏ chuyến của người đã chặn nhau. Thứ tự: theo staging; "nhiều lượt thích trước" `[chưa có trên staging]`.
- **Lỗi:** `COMMUNITY_PLACE_NOT_FOUND` 404.
- **Khác GĐ1:** **endpoint mới**.

### 2.4 `GET /api/app/v1/place/places/{placeId}/addable-trips` — chuyến thêm được `[chưa có trên staging]`

- **Mục đích:** hiện bảng chọn chuyến khi bấm "Thêm vào chuyến".
- **Phủ:** AC-KP-58.3.
- **Màn gọi và luồng:** RD-06h, 06i, M02.
- **Auth:** Bearer.
- **Response `200`:** danh sách chuyến mình là `owner` hoặc `editor`, **chưa kết thúc**.

```json
{ "success": true, "data": [
  { "tripId": "01900000-0000-7000-8000-0000000b0001", "title": "Đà Nẵng 3 ngày", "startDate": "2027-01-10", "endDate": "2027-01-12",
    "destinations": ["Đà Nẵng"], "farFromPlace": false, "alreadyHasPlace": false, "role": "owner" } ] }
```

- **Quy tắc nghiệp vụ:**
  1. Chuyến đã kết thúc, chuyến mình chỉ là `viewer` hoặc `named_only`: không có trong danh sách (quyền sửa: `TRIP_NOT_EDITOR`, [itinerary.md](itinerary.md) §4).
  2. `farFromPlace = true` khi nơi này **không thuộc điểm đến nào** của chuyến; app nói trước "Nơi này ở xa chuyến của bạn" (AC-KP-58.3) nhưng vẫn cho thêm.
  3. `alreadyHasPlace = true` khi nơi đã có trong lịch trình của chuyến; app báo, vẫn cho thêm lần nữa vào ngày khác.
  4. Nơi `type = lodging`: thêm là **đổi chỗ ở của chuyến**; app báo "Đã đổi chỗ ở của chuyến <tên>": chuyến đã có chỗ ở thì app gọi thay chỗ ở ([itinerary.md](itinerary.md) §2.10), chưa có thì thêm hoạt động `kind = lodging` ([itinerary.md](itinerary.md) §2.3); chỗ ở là hoạt động hay chỉ lựa chọn: CQ-C04. Nơi khác: người dùng chọn ngày và giờ như thêm hoạt động ([itinerary.md](itinerary.md) §2.3, FR-LT-30).
  5. Việc **thêm** không nằm ở endpoint này.
- **Lỗi:** `PLACE_NOT_FOUND` 404.
- **Khác GĐ1:** **endpoint mới**.

### 2.5 `PUT /api/app/v1/community/places/{placeId}/reviews/me` — chấm sao

- **Mục đích:** chấm sao (và nhận xét ngắn) một nơi; chấm lại thì thay lần trước.
- **Phủ:** AC-KP-60.1.
- **Màn gọi và luồng:** RD-06k. Sau khi lưu, app gọi `…/review-summary` (§2.6) để lấy điểm chung mới.
- **Auth:** Bearer. **Header:** `Idempotency-Key` không bắt buộc (PUT idempotent).
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `stars` | integer | ✔ | 1–5 | thường | |
| body | `content` | string \| null | — | ≤ 1000 ký tự | PII | Nhận xét ngắn |

```json
{ "stars": 4, "content": "Cảnh đẹp, nên đi sớm." }
```

- **Response:** `201` khi tạo mới, `200` khi thay; thân là `Review` (§3.2).
- **Quy tắc nghiệp vụ:** mỗi người một đánh giá cho mỗi nơi; nơi không có trong dữ liệu điểm đến hoặc đã ngừng dùng: `404 COMMUNITY_PLACE_NOT_FOUND`; không cần đã đến nơi `[Sang chốt 17/12/2026 — CQ-E10]`.
- **Lỗi:** `COMMUNITY_PLACE_NOT_FOUND` 404 · `COMMON_VALIDATION_FAILED` 422 (`fieldErrors` `stars`, `content`).
- **Dữ liệu và quyền riêng tư:** `content` là PII; không ghi log.
- **Khác GĐ1:** **endpoint mới**. Theo `community-api.md` v0.1.3 §2.11 (đã ký).

### 2.6 `GET /api/app/v1/community/places/{placeId}/reviews` · `…/review-summary` — danh sách đánh giá và điểm chung

- **Mục đích:** hiện đánh giá của mọi người và điểm chung.
- **Phủ:** AC-KP-60.1.
- **Màn gọi và luồng:** RD-06k.
- **Auth:** Bearer.
- **`GET …/reviews`:** query `limit`, `offset` (README §1.5). Response `200`: `Review[]` (§3.2), mới trước, + `pagination {limit, offset, total}`. Bỏ đánh giá của người đã chặn nhau.
- **`GET …/review-summary`:** Response `200`: `ReviewSummary` (§3.2a).

```json
{ "success": true, "data": { "placeId": "01900000-0000-7000-8000-0000000e0101", "count": 3, "averageStars": 4.3, "myReview": null } }
```

- **Quy tắc nghiệp vụ:** `count = 0` ⇒ `averageStars = null`, app ghi "Đánh giá: chưa xác định" (AC-KP-60.1). "Đánh giá của mình đứng đầu danh sách" `[chưa có trên staging]`: app lấy đánh giá của mình từ `myReview`.
- **Lỗi:** `COMMUNITY_PLACE_NOT_FOUND` 404.
- **Khác GĐ1:** **endpoint mới**. Theo `community-api.md` §2.11, §3.10, §3.11.

### 2.7 `DELETE /api/app/v1/community/places/{placeId}/reviews/me` — xoá đánh giá của mình

- **Phủ:** AC-KP-60.2. **Auth:** Bearer.
- **Response `200`:** `{ "deletedAt": "…" }`; điểm chung tính lại, app gọi lại `…/review-summary` (§2.6). App báo "Đã xoá đánh giá".
- **Quy tắc nghiệp vụ:** chỉ xoá được của mình. Chưa có đánh giá: `404 COMMUNITY_REVIEW_NOT_FOUND`; app coi như đã xoá.
- **Lỗi:** `COMMUNITY_PLACE_NOT_FOUND` 404 · `COMMUNITY_REVIEW_NOT_FOUND` 404.

### 2.8 `POST /api/app/v1/place/contributions/check-link` — kiểm link Google Maps `[chưa có trên staging]`

- **Mục đích:** người dùng dán link, Backend cho biết link có dùng được không và nơi đã có trong app chưa. Kết quả hiện ngay dưới ô nhập.
- **Phủ:** AC-KP-74.1, 74.2 · R-11.5.
- **Màn gọi và luồng:** RD-42b đến 42d.
- **Auth:** Bearer.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `url` | string | ✔ | URL ≤ 2.000 ký tự; nhận link rút gọn (`maps.app.goo.gl`) và link đầy đủ | thường | |

- **Response `200`:**

```json
{ "success": true, "data": { "status": "ok", "name": "Quán Bà Dưỡng", "coordinates": { "lat": 16.0678, "lng": 108.2208 }, "existingPlaceId": null } }
```

- `status`: `ok` dùng được · `no_name` link đúng nhưng không thấy tên nơi (người dùng tự nhập tên) · `unsupported` không phải link bản đồ nhận được · `unreachable` Backend không mở được link. `existingPlaceId` khác `null` nghĩa là nơi **đã có**; app mở nơi đó, không cho gửi (R-11.5).
- **Quy tắc nghiệp vụ:** Backend mở link rút gọn để lấy địa chỉ đầy đủ; **chỉ** chấp nhận tên miền của Google Maps (chống SSRF); không tải nội dung trang ngoài tên và toạ độ; hết giờ 5 giây thì `unreachable`. Trùng nơi: so toạ độ trong 50 m **và** tên gần giống `[Sang chốt 17/12/2026 — CQ-E12]`.
- **Lỗi:** `COMMON_VALIDATION_FAILED` 422 · `COMMON_RATE_LIMITED` 429 (tối đa 20 lần mỗi giờ mỗi tài khoản `[Sang chốt 17/12/2026 — CQ-E12]`).
- **Dữ liệu và quyền riêng tư:** link người dùng dán là dữ liệu của họ; không ghi log URL.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có.

### 2.9 `POST /api/app/v1/place/contributions` — gửi đóng góp `[chưa có trên staging]`

- **Mục đích:** gửi một trong ba loại: nơi mới, sửa thông tin, báo đóng cửa.
- **Phủ:** AC-KP-74.1, 74.2, 75.1 · R-11.2, R-11.5.
- **Màn gọi và luồng:** RD-42e đến 42h (nơi mới); RD-06m (sửa); RD-06n (báo đóng cửa). Báo "Đã gửi đề xuất. Cảm ơn bạn".
- **Auth:** Bearer. **Header:** `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `kind` | enum | ✔ | `new_place` · `correction` · `closed_report` | thường | |
| body | `placeId` | UUIDv7 | có điều kiện | Bắt buộc với `correction`, `closed_report`; không có với `new_place` | thường | |
| body | `name` | string | có điều kiện | `new_place`: 1–120 ký tự | PII | |
| body | `type` | enum | có điều kiện | `new_place`: `attraction` · `lodging` · `dining` | thường | |
| body | `coordinates` | `{lat,lng}` | có điều kiện | `new_place`: ghim trên bản đồ hoặc lấy từ §2.8 | PII | Nằm trong thân |
| body | `mapUrl` | string \| null | — | Link đã qua §2.8 | thường | |
| body | `address` | string \| null | — | ≤ 300 ký tự | PII | |
| body | `fields` | object | có điều kiện | `correction`: nhóm trường sửa, §3.4 | thường | Ít nhất một trường |
| body | `note` | string \| null | — | ≤ 500 ký tự | PII | Lý do, nguồn |
| body | `mediaIds` | UUIDv7[] | — | ≤ 3, loại `contribution` | PII | Ảnh minh hoạ `[Sang chốt 17/12/2026 — CQ-E13]` |

- **Response `201`:** `Contribution` (§3.4) với `status = pending`.
- **Quy tắc nghiệp vụ:**
  1. `new_place`: nếu nơi đã có (so như §2.8), trả `409 PLACE_ALREADY_EXISTS` kèm `details.placeId`; app mở nơi có sẵn (AC-KP-74.2).
  2. `closed_report`: một người chỉ có **một** báo đóng cửa đang chờ cho mỗi nơi; gửi lần hai trả bản đang chờ.
  3. Đóng góp **không đổi dữ liệu nơi ngay**; chỉ khi quản trị nhận ([place.md](place.md) §3.4 `accepted`) dữ liệu mới đổi.
  4. Hạn mức: tối đa 10 đóng góp mỗi ngày mỗi tài khoản `[Sang chốt 17/12/2026 — CQ-E12]`.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `PLACE_ALREADY_EXISTS` | 409 | Nơi mới đã có trong danh mục | Mở nơi có sẵn |
| `PLACE_NOT_FOUND` | 404 | `placeId` sai (sửa, báo đóng cửa) | Báo lỗi |
| `CONTRIBUTION_INVALID` | 422 | Thiếu trường theo `kind`; `fields` rỗng. `fieldErrors` | Hiện tại ô |
| `CONTRIBUTION_LIMIT_EXCEEDED` | 429 | Quá hạn mức ngày. `details.resetsAt` | Báo giờ gửi lại |
| `MEDIA_*` | | [media.md](media.md) §4 | |
| `COMMON_IDEMPOTENCY_*` | | | |

- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng đóng góp.
- **Dữ liệu và quyền riêng tư:** `name`, `address`, `note`, toạ độ là PII; không ghi log. Người gửi được quản trị xem tên hiển thị để liên hệ khi cần; không lộ cho người dùng khác.
- **Khác GĐ1:** **endpoint mới**; thuộc "Cần CR" (PRD FR-KP-74, 75). Hiện trạng Backend (24ed059): chưa có.
- **Đã chốt 17/12/2026:** CQ-E12, CQ-E13.

### 2.10 `GET /api/app/v1/place/contributions/mine` — Đóng góp của tôi `[chưa có trên staging]`

- **Phủ:** AC-KP-74.3, 74.4, 75.1. **Màn:** RD-42i, 42j. **Auth:** Bearer.
- **Request:** query `status` (`pending` · `accepted` · `declined`, tuỳ chọn), `limit` (1–50, mặc định 20), `offset`.
- **Response `200`:** `Contribution[]` (§3.4), mới trước, `pagination {limit, offset, total}` (README §1.5).

```json
{ "success": true, "data": [
  { "id": "01900000-0000-7000-8000-0000000f0001", "kind": "new_place", "status": "declined", "declineReason": "duplicate",
    "name": "Quán Bà Dưỡng", "placeId": null, "createdAt": "2027-01-05T03:00:00Z", "decidedAt": "2027-01-06T08:00:00Z", "version": 2 } ],
  "pagination": { "limit": 20, "offset": 0, "total": 1 } }
```

- **Quy tắc nghiệp vụ:** `declineReason` chỉ có khi `declined`, là **mã lý do quản trị chọn** (§3.4); app hiện chữ tương ứng. Không có lý do tự do.
- **Khác GĐ1:** **endpoint mới**.

### 2.11 `PATCH /api/app/v1/place/contributions/{contributionId}` — sửa đóng góp đang chờ `[chưa có trên staging]`

- **Phủ:** AC-KP-74.3. **Màn:** RD-42i. **Auth:** Bearer.
- **Request:** `version` (integer, bắt buộc) và các field của §2.9 được sửa (`name`, `type`, `coordinates`, `address`, `fields`, `note`, `mediaIds`); không đổi `kind`, `placeId`.
- **Response `200`:** `Contribution`.
- **Quy tắc nghiệp vụ:** chỉ sửa khi `pending`; đã nhận hoặc chưa nhận thì `409 CONTRIBUTION_NOT_PENDING`. Sai `version` thì `409 CONTRIBUTION_VERSION_CONFLICT`.
- **Lỗi:** `CONTRIBUTION_NOT_FOUND` 404 · `CONTRIBUTION_NOT_PENDING` 409 · `CONTRIBUTION_VERSION_CONFLICT` 409 · `CONTRIBUTION_INVALID` 422.

### 2.12 `DELETE /api/app/v1/place/contributions/{contributionId}` — rút lại `[chưa có trên staging]`

- **Phủ:** AC-KP-74.3. **Màn:** RD-42i, 42j. **Auth:** Bearer.
- **Response `204`.** App báo "Đã rút lại".
- **Quy tắc nghiệp vụ:** chỉ rút khi `pending`; đã có kết quả thì `409 CONTRIBUTION_NOT_PENDING`. Rút lại là xoá đóng góp khỏi hàng AD-05. Rút lần hai: `404`.
- **Lỗi:** `CONTRIBUTION_NOT_FOUND` 404 · `CONTRIBUTION_NOT_PENDING` 409.

## 3. Mô hình dữ liệu

### 3.1 `PlaceDetail`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `place` | `Place` | — | | thường | `place-api.md` §3.1, không đổi |
| `address` | string | ✔ | Nguồn chưa có | thường | **Mới** |
| `photos` | `MediaRef[]` | — | Rỗng = chưa có ảnh | thường | Tối đa 12 |
| `reviewSummary` | `ReviewSummary` | — | | thường | §3.2a; như §2.6 `…/review-summary` |
| `savedByMe` | boolean | — | | thường | [saved.md](saved.md) |
| `inItinerariesCount` | integer | — | | thường | |

### 3.2 `Review`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | |
| `placeId` | UUIDv7 | — | | thường | |
| `author` | `ProfileSummary` | — | | PII | [profile.md](profile.md) §3.3 |
| `stars` | integer | — | | thường | 1–5 |
| `content` | string | ✔ | Không viết | PII | ≤ 1000 ký tự |
| `isMine` | boolean | — | | thường | |
| `createdAt`, `updatedAt` | ISO UTC | — | | thường | |

Theo `community-api.md` §3.10.

### 3.2a `ReviewSummary`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `placeId` | UUIDv7 | — | | thường | |
| `count` | integer | — | | thường | Số lượt chấm của người dùng app |
| `averageStars` | number | ✔ | `count = 0`: "chưa xác định" | thường | Làm tròn 1 chữ số |
| `myReview` | `Review` | ✔ | Mình chưa chấm | PII | |

Theo `community-api.md` §3.11.

### 3.3 `PlaceBrief`

`{ placeId, name, type, destinationName, distanceMeters, rating, coverImage }`. `distanceMeters` và `rating` có thể `null`; `coverImage` là `MediaRef` hoặc `null`.

### 3.4 `Contribution`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | |
| `kind` | enum | — | | thường | `new_place` · `correction` · `closed_report` |
| `status` | enum | — | | thường | `pending` đang chờ · `accepted` đã nhận · `declined` chưa nhận |
| `declineReason` | enum | ✔ | Chưa `declined` | thường | `duplicate` đã có trong app · `insufficient_info` chưa đủ thông tin · `not_a_place` không phải địa điểm du lịch · `out_of_scope` ngoài phạm vi · `cannot_verify` chưa kiểm chứng được |
| `placeId` | UUIDv7 | ✔ | `new_place` chưa nhận | thường | Sau khi nhận, là nơi mới |
| `name`, `type`, `coordinates`, `address`, `mapUrl`, `note`, `fields`, `media` | | ✔ | | PII | Như §2.9 |
| `createdAt`, `decidedAt` | ISO UTC | ✔ (`decidedAt`) | Chưa quyết | thường | |
| `version` | integer | — | | thường | Tăng mỗi lần sửa |

`fields` của `correction`: một hay nhiều trong `name`, `openingHours`, `priceVnd`, `visitDurationMinutes`, `address`, `phone`, `other`; giá trị theo kiểu trường tương ứng của `Place`.

### Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `Contribution.kind` | Như §3.4 | R-11.2 |
| `Contribution.status` | Như §3.4 | AC-KP-74.4 |
| `declineReason` | Như §3.4 | AC-KP-74.4 |
| `CheckLink.status` | `ok` · `no_name` · `unsupported` · `unreachable` | AC-KP-74.1 |

App gặp giá trị lạ: README §1.1; `declineReason` lạ hiện "Chưa nhận".

### Lỗi theo trường

Khuôn `fieldErrors` của [trip.md](trip.md) §3. Trường §2.5: `stars`, `content`. Trường §2.9: `name`, `type`, `coordinates`, `placeId`, `fields`, `note`, `mediaIds`.

### Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Đánh giá | PII | Cơ sở dữ liệu Backend | Tới khi xoá | Xoá; điểm chung tính lại |
| Đóng góp | PII | Cơ sở dữ liệu Backend | Đang chờ: tới khi có kết quả; đã có kết quả: 12 tháng `[Sang chốt 17/12/2026 — CQ-E12]` | Xoá phần cá nhân; nơi đã nhận vào danh mục thì giữ, mất liên kết với người gửi |
| Link kiểm | PII | Không lưu | — | — |

## 4. Mã lỗi

Mã chung: README §1.3. `MEDIA_*`: [media.md](media.md) §4.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `PLACE_NOT_FOUND` | 404 | Chưa có thông tin về nơi này. | We don't have this place yet. | Hiện "chưa hỗ trợ", mời đóng góp |
| `COMMUNITY_PLACE_NOT_FOUND` | 404 | Không tìm thấy địa điểm. | Place not found. | §2.3, §2.5–2.7; hiện "chưa hỗ trợ" (`community-api.md` §4) |
| `COMMUNITY_REVIEW_NOT_FOUND` | 404 | Bạn chưa đánh giá địa điểm này. | You have not reviewed this place. | §2.7; coi như đã xoá |
| `PLACE_ALREADY_EXISTS` | 409 | Nơi này đã có trong ứng dụng. | This place is already in the app. | Mở nơi có sẵn |
| `CONTRIBUTION_NOT_FOUND` | 404 | Không tìm thấy đóng góp này. | Contribution not found. | Làm mới danh sách |
| `CONTRIBUTION_NOT_PENDING` | 409 | Đóng góp này đã có kết quả nên không đổi được nữa. | This contribution has already been reviewed. | Làm mới |
| `CONTRIBUTION_VERSION_CONFLICT` | 409 | Đóng góp vừa được cập nhật. Bạn tải lại nhé. | The contribution changed. Please reload. | Tải lại |
| `CONTRIBUTION_INVALID` | 422 | Đóng góp chưa đủ thông tin. | The contribution is incomplete. | Hiện tại ô |
| `CONTRIBUTION_LIMIT_EXCEEDED` | 429 | Hôm nay bạn đã gửi đủ số đóng góp. Mai gửi tiếp nhé. | Daily contribution limit reached. | Báo giờ gửi lại |

## 5. Mock

Bearer `mock:user-a`, `mock:no-data` (mọi nơi `PLACE_NOT_FOUND`).

| Đầu vào | Kết quả |
|---|---|
| §2.1 nơi đủ dữ liệu | `PlaceDetail` đủ, 3 ảnh, `reviewSummary.averageStars = 4.2` |
| §2.1 nơi thiếu giờ, thời lượng, đánh giá | `openingHours.status = unknown`, `visitDuration.minutes = null`, `reviewSummary.averageStars = null` |
| §2.2 | 3 nơi trong 15 km, gần trước |
| §2.4 | 2 chuyến, một chuyến `farFromPlace = true` |
| §2.5 `stars = 5` rồi §2.6 `review-summary` | `201`; `count` tăng 1, `averageStars` đổi |
| §2.6 `review-summary` nơi `…0000000e0102` | `count = 0`, `averageStars = null` |
| §2.7 hai lần | `200`, rồi `404 COMMUNITY_REVIEW_NOT_FOUND` |
| §2.8 link nơi đã có | `existingPlaceId` khác `null` |
| §2.8 link lạ | `status = unsupported` |
| §2.9 `new_place` trùng | `409 PLACE_ALREADY_EXISTS` |
| §2.9 hợp lệ → §2.10 | `pending`; sau 10 giây mock đổi `declined`, `declineReason = duplicate` |
| §2.12 khi `pending` | `204`; khi `declined`: `409 CONTRIBUTION_NOT_PENDING` |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.3-draft | 23/12/2026 | Sửa theo review PR 56: §2.5–2.7 theo bảng §2.0 (`{stars, content ≤1000}`, `review-summary {placeId, count, averageStars, myReview}`, DELETE trả `{deletedAt}`; bỏ `comment`, `community {averageRating, reviewCount}`; lỗi `COMMUNITY_PLACE_NOT_FOUND`, `COMMUNITY_REVIEW_NOT_FOUND`); thêm §3.2a `ReviewSummary`, `Review` theo `community-api.md` §3.10; §2.3 trả `SharedTripSummary[]`; §2.2, §2.6, §2.10 dùng `pagination {limit, offset, total}`; §2.1 (chưa có trên staging) dùng `reviewSummary` thay `community` | Không. Theo `community-api.md` v0.1.3 đã ký |
| v0.2-draft | 22/12/2026 | Khớp backend staging (Sang chốt 22/12/2026): đánh giá và "có trong lịch trình của ai" chuyển sang `/community/places/{placeId}/…` (`community-api.md` v0.1.3 §2.11); thêm bảng đối chiếu, ghi tìm nơi `place-api.md` §2.1. Chi tiết nơi, nơi gần, chuyến thêm được, đóng góp ghi `[chưa có trên staging]`. Shape vênh: theo contract đã ký | Không. Theo contract đã ký trên staging |
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm E phần 4: chi tiết nơi, nơi gần, thêm vào chuyến, chấm sao, đóng góp. Nguồn: PRD v0.8 FR-KP-58, 60, 74, 75. Chờ duyệt | Chưa. Endpoint mới; thêm `address`, ảnh, điểm cộng đồng bên cạnh `Place` GĐ1 (additive) |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-E10 | Điểm chung gộp chấm sao và bốn tiêu chí bài check-in; nhận xét ≤ 500 ký tự; có cần đã đến nơi mới được chấm | §1.2, §2.5 | **Đã chốt 17/12/2026:** Gộp cả hai; có nhận xét; không cần đã đến |
| CQ-E11 | Ảnh nơi lấy từ đâu ngoài bài check-in (GĐ1 chưa có field ảnh, B-06) | §2.1 | **Đã chốt 17/12/2026:** Chỉ ảnh bài check-in |
| CQ-E12 | Trùng nơi (50 m và tên gần giống); hạn mức kiểm link 20 mỗi giờ, đóng góp 10 mỗi ngày; giữ đóng góp 12 tháng | §2.8, §2.9 | **Đã chốt 17/12/2026:** Như ghi |
| CQ-E13 | Đóng góp có kèm ảnh (cần thêm loại `contribution` vào media.md) | §2.9 | **Đã chốt 17/12/2026:** Có, tối đa 3 |
