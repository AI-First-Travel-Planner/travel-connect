---
version: v0.2-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-KP-62 · R-09.1, R-09.6, R-09.7 · NFR-03
calls_ai: no
---
# checkin.md — Đăng, sửa, xoá bài check-in (nhóm E, phần 2)

> Contract giữa app Android và Backend cho **bài check-in**: chọn nơi, đăng ảnh kèm lời kể và điểm bốn mặt, chọn ai xem được, gắn vào chuyến (ảnh vào Kỷ niệm, tiền vào Chi tiêu), sửa, gỡ chuyến, xoá. Màn: RD-50 (ba bước), M05 (xin quyền vị trí).
> Mô hình `Post`, bảng tin, bình luận: [feed.md](feed.md). Ảnh tải bằng [media.md](media.md) (loại `checkin`, có kiểm nội dung). Kỷ niệm: [trip-manage.md](trip-manage.md) §2.9 → §2.12. Chi tiêu: [expense.md](expense.md). Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Contract này không gọi AI và không gọi dịch vụ ngoài** ngoài việc tải ảnh ở [media.md](media.md). **Vị trí thiết bị** chỉ được gửi nếu người dùng đã cho phép, nằm trong thân, không lưu, không ghi log (R-09.1).

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-KP-62 | Check-in | Gợi ý nơi (§2.1); đăng bài, tính "đã xác thực" (§2.2); sửa (§2.3); gắn và gỡ chuyến, tạo và gỡ ảnh Kỷ niệm, khoản chi (§2.4); xoá (§2.5) | Bước 1 chụp hoặc chọn ảnh, **bộ lọc và khung ảnh dựng trên máy** (ảnh đã áp bộ lọc mới tải lên); đếm tới 6 ảnh và báo "Mỗi bài tối đa 6 ảnh"; xin quyền vị trí lúc cần (M05); dựng định dạng chữ (in đậm, nghiêng, danh sách) |

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** cả file `[chưa có trên staging]` (`community-api.md` §1.2: bài check-in ở v0.2). Đặt theo khuôn staging, domain `community`, tiền tố `/api/app/v1/community/` (bài ở `/community/posts/…`, cùng chỗ bình luận và thích của [feed.md](feed.md)). Phân trang offset (README §1.5). Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2.
- **Chỉ cần ảnh và nơi** (AC-KP-62): `placeId` và `mediaIds` bắt buộc; lời kể, điểm bốn mặt, chi phí, chuyến để trống được. `visibility` do người dùng chọn ở bước 3 nên **bắt buộc**, Backend không tự đặt mặc định `[Sang chốt 17/12/2026 — CQ-E05]`.
- **Ảnh** (AC-KP-62.1, NFR-03): 1 đến 6 ảnh, mỗi ảnh đã tải bằng [media.md](media.md) loại `checkin` và `status = ready` (đã qua kiểm nội dung). Ảnh chưa xong trả `409 MEDIA_NOT_READY`; ảnh bị từ chối trả `422 MEDIA_REJECTED` và app báo "Ảnh này không phù hợp quy tắc cộng đồng", cho bỏ ảnh đó rồi đăng (AC-NN-87.3). Thứ tự `mediaIds` là thứ tự hiển thị.
- **Điểm bốn mặt** (AC-KP-62.4): `food`, `price`, `space`, `service`, mỗi mặt 1–5 hoặc bỏ trống. Nơi **không bán đồ ăn** (`type` khác `dining`) thì không có mặt `food`: gửi `food` thì `422`.
- **Lời kể** (AC-KP-62.6): tối đa 2.000 ký tự `[Sang chốt 17/12/2026 — CQ-E03]`, định dạng giới hạn ([feed.md](feed.md) §3.7).
- **Chi phí:** `costVnd` số nguyên VND, 1 tới 10.000.000.000 (như [expense.md](expense.md) CQ-D16), bỏ trống được.
- **Đã xác thực** (R-09.6, AC-KP-62.3): `verified = true` khi **cả hai** đúng: vị trí gửi kèm cách nơi dưới **1 km**, và `visitedOn` là hôm nay (giờ Việt Nam). Ở xa, hoặc không gửi vị trí, hoặc đăng bù ngày khác: vẫn đăng được, `verified = false`, app báo lý do. Vị trí chỉ dùng để tính cờ này, **không lưu**.
- **Gắn chuyến** (AC-KP-62.5, R-09.7): chỉ chuyến **đã bắt đầu** (`phase` = `ongoing` hoặc `past`) mà người đăng là `owner` hoặc `editor`. Gắn thì: mỗi ảnh thành một mục Kỷ niệm (`source = checkin`, [trip-manage.md](trip-manage.md) §3.4); nếu có `costVnd` thì tạo một khoản chi (§2.2 quy tắc 5). Gỡ chuyến thì gỡ **đúng** những ảnh và khoản chi đó, không động vào mục khác.
- **Chuyến gợi ý sẵn:** khi người dùng đang đi một chuyến và nơi nằm trong vùng của chuyến (có điểm đến trùng `destinationId` của nơi), §2.1 trả `suggestedTripId` để app gắn sẵn. Người dùng đổi hoặc bỏ được.
- **Idempotency:** `POST` đăng bài cần `Idempotency-Key`. Sửa dùng `version`.
- **Giới hạn tần suất:** `429 COMMON_RATE_LIMITED`; mức tạm 20 bài mỗi ngày mỗi người `[chờ xác nhận — OQ-12]`.

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Đã xác thực | Bài đăng trong 1 km quanh nơi và trong ngày ghé |
| Ngày ghé (`visitedOn`) | Ngày người dùng ghé nơi đó; mặc định hôm nay |
| Gắn chuyến | Nối bài với một chuyến để ảnh vào Kỷ niệm và tiền vào Chi tiêu |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Chọn ảnh | RD-50, bước 1 | [media.md](media.md) §2.1, §2.2 mỗi ảnh |
| Chọn nơi | RD-50, bước 2 | §2.1 (gợi ý hoặc tìm theo tên) |
| Đăng | RD-50, bước 3 | §2.2 |
| Sửa bài của mình | RD-09 | §2.3 |
| Gắn, gỡ chuyến | RD-09, RD-50 | §2.4 |
| Xoá bài | RD-09 | §2.5, báo "Đã xoá bài" |

## 2. Endpoint

### 2.1 `POST /api/app/v1/community/checkin/place-suggestions` — gợi ý nơi để check-in `[chưa có trên staging]`

- **Mục đích:** hiện các nơi trong lịch trình hôm nay và nơi gần chỗ đang đứng; hoặc tìm theo tên.
- **Phủ:** AC-KP-62.2 · AC-KP-62.5 (chuyến gợi ý) · R-09.1.
- **Màn gọi và luồng:** RD-50 bước 2. Không cho vị trí thì vẫn tìm nơi được bằng `q`.
- **Auth:** Bearer.
- **Header:** `Authorization`. Đọc, không cần `Idempotency-Key`.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `location` | `{lat,lng}` \| null | — | Người dùng đã cho phép vị trí | **nhạy cảm** | Chỉ để tìm nơi gần, **không lưu, không log** |
| body | `q` | string \| null | — | 2–100 ký tự; gõ không dấu cũng khớp | thường | Tìm theo tên, mọi nơi ở Việt Nam |
| body | `limit` | integer | — | 1–30, mặc định 20 | thường | Mỗi nhóm |

```json
{ "location": { "lat": 16.0678, "lng": 108.2208 }, "q": null, "limit": 20 }
```

- **Response `200`:**

```json
{ "success": true, "data": {
  "todayPlaces": [ { "placeId": "01900000-0000-7000-8000-0000000e0101", "name": "Quán Bà Dưỡng", "type": "dining", "destinationName": "Đà Nẵng",
                     "tripId": "01900000-0000-7000-8000-0000000b0001", "activityId": "01900000-0000-7000-8000-0000000a1004" } ],
  "nearbyPlaces": [ { "placeId": "01900000-0000-7000-8000-0000000e0102", "name": "Chùa Cầu", "type": "attraction", "destinationName": "Hội An", "distanceMeters": 180 } ],
  "searchResults": [],
  "suggestedTripId": "01900000-0000-7000-8000-0000000b0001" } }
```

- **Quy tắc nghiệp vụ:**
  1. `todayPlaces`: nơi trong lịch trình của chuyến **đang đi** hôm nay (theo giờ Việt Nam) của người gọi. Không có chuyến đang đi thì rỗng.
  2. `nearbyPlaces`: nơi trong **2 km** quanh `location`, gần trước; không có `location` thì rỗng `[Sang chốt 17/12/2026 — CQ-E06]`.
  3. `searchResults`: có khi `q` khác `null`; tìm trong dữ liệu địa điểm mọi điểm đến, xếp theo độ khớp.
  4. `suggestedTripId`: chuyến đang đi mà điểm đến trùng nơi đầu của `todayPlaces` hoặc `nearbyPlaces`; không có thì `null`.
  5. Nơi chưa có dữ liệu địa điểm không hiện ở đây; muốn thêm nơi mới thì gửi đóng góp ([place.md](place.md) §2.8).
- **Lỗi:** `COMMON_VALIDATION_FAILED` 422 (`q` ngắn quá, `limit` ngoài khoảng).
- **Gọi lại và đồng thời:** đọc, tự idempotent.
- **Dữ liệu và quyền riêng tư:** như §1 đầu file; `location` không lưu, không ghi log.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có tìm nơi gần theo toạ độ (PostGIS có sẵn, chưa dùng cho việc này).
- **Đã chốt 17/12/2026:** CQ-E06.

### 2.2 `POST /api/app/v1/community/posts` — đăng bài check-in `[chưa có trên staging]`

- **Mục đích:** tạo một bài check-in.
- **Phủ:** AC-KP-62.1 → 62.6 · R-09.6, R-09.7 · NFR-03.
- **Màn gọi và luồng:** RD-50 bước 3 khi bấm "Đăng".
- **Auth:** Bearer.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `placeId` | UUIDv7 | ✔ | Nơi có trong dữ liệu địa điểm | thường | Nơi check-in |
| body | `mediaIds` | UUIDv7[] | ✔ | 1–6 phần tử, không trùng; ảnh `checkin`, `ready`, của người gọi | PII | Ảnh theo thứ tự |
| body | `story` | string \| null | — | ≤ 2.000 ký tự `[Sang chốt 17/12/2026 — CQ-E03]` | PII | Lời kể |
| body | `ratings` | `FourRatings` \| null | — | Mỗi mặt 1–5 hoặc `null`; `food` chỉ khi nơi là `dining` | thường | Điểm bốn mặt ([feed.md](feed.md) §3.2) |
| body | `costVnd` | integer \| null | — | 1 tới 10.000.000.000 | thường | Chi phí |
| body | `visibility` | enum | ✔ | `public` · `followers` · `private` | thường | Ai xem được |
| body | `tripId` | UUIDv7 \| null | — | Chuyến đã bắt đầu, người gọi `owner` hoặc `editor` | thường | Gắn chuyến |
| body | `visitedOn` | `YYYY-MM-DD` \| null | — | Không sau hôm nay; mặc định hôm nay | thường | Ngày ghé |
| body | `location` | `{lat,lng}` \| null | — | Người dùng đã cho phép vị trí | **nhạy cảm** | Chỉ để tính `verified`, **không lưu, không log** |

```json
{ "placeId": "01900000-0000-7000-8000-0000000e0101", "mediaIds": ["01900000-0000-7000-8000-0000000e0301"],
  "story": "Mì Quảng **rất đậm vị**, đi sớm đỡ đông.", "ratings": { "food": 5, "price": 4, "space": 3, "service": 4 },
  "costVnd": 60000, "visibility": "public", "tripId": "01900000-0000-7000-8000-0000000b0001", "visitedOn": null,
  "location": { "lat": 16.0679, "lng": 108.2209 } }
```

- **Response `201`:** `Post` ([feed.md](feed.md) §3.1) với `version = 1`, kèm `effects`:

```json
{ "success": true, "data": { "post": { "id": "01900000-0000-7000-8000-0000000d1001", "kind": "checkin", "verified": true, "version": 1 },
  "effects": { "memoryIds": ["01900000-0000-7000-8000-0000000f1010"], "expenseId": "01900000-0000-7000-8000-0000000f2010" } } }
```

  (`post` rút gọn trong ví dụ; thực tế là đủ `Post`.) `effects` có khi bài gắn chuyến; không gắn thì `memoryIds = []`, `expenseId = null`.
- **Quy tắc nghiệp vụ:**
  1. Thứ tự kiểm: quyền gắn chuyến → ảnh → nơi → hợp lệ trường → tạo. Một bước hỏng thì không tạo gì.
  2. Bài đăng đồng thời với kiểm nội dung đã xong (mọi ảnh `ready`), nên không có trạng thái "chờ kiểm" của bài. Ảnh chưa xong: `409 MEDIA_NOT_READY`.
  3. `language` do Backend nhận dạng từ `story` (rỗng thì `null`).
  4. `verified` theo §1.2. Ở xa nơi hoặc không có vị trí vẫn `201`; app báo "Bài chưa được xác thực vì bạn ở xa nơi này" (AC-KP-62.3).
  5. **Gắn chuyến**, nếu có `tripId`: (a) tạo một mục Kỷ niệm cho **mỗi ảnh**, tiêu đề trống, lời kể trống, `source = checkin`; (b) nếu `costVnd` khác `null`, tạo một khoản chi của chuyến: `amountVnd = costVnd`, `description` = tên nơi, `category` = `food` nếu nơi `dining`, `lodging` nếu `lodging`, `tickets` nếu `attraction`, ngày = `visitedOn`, người trả là người đăng và **chia chỉ cho người đăng** (khoản chi cá nhân; người đăng sửa ở Chi tiêu nếu muốn chia nhóm) `[Sang chốt 17/12/2026 — CQ-E07]`. Các thay đổi này ghi nhật ký chuyến ([collab.md](collab.md) §2.17) với người làm là người đăng.
  6. Bài `visibility = private` không hiện ở bảng tin của ai, kể cả người theo dõi; vẫn gắn chuyến được.
  7. Người theo dõi (bật loại thông báo cộng đồng) nhận `feed.post.created` khi bài `public` hoặc `followers` ([notification.md](notification.md) §1.4).
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `FEED_POST_INVALID` | 422 | Thiếu `placeId`, `mediaIds` rỗng, `food` cho nơi không bán đồ ăn, `costVnd` ngoài khoảng, `visitedOn` ở tương lai. `fieldErrors` tại từng trường | Hiện lỗi tại ô |
| `FEED_PHOTO_LIMIT_EXCEEDED` | 422 | Quá 6 ảnh | Báo "Mỗi bài tối đa 6 ảnh" |
| `FEED_TRIP_NOT_STARTED` | 422 | Chuyến chưa bắt đầu | Báo "Chuyến này chưa bắt đầu"; bỏ chọn chuyến |
| `TRIP_NOT_FOUND` | 404 | Chuyến không có hoặc không phải thành viên | |
| `TRIP_NOT_EDITOR` | 403 | Người xem | Không cho gắn |
| `PLACE_NOT_FOUND` | 404 | Nơi không có | Chọn lại nơi |
| `MEDIA_NOT_FOUND` 404, `MEDIA_NOT_READY` 409, `MEDIA_KIND_MISMATCH` 422, `MEDIA_REJECTED` 422 | | Ảnh | Như [media.md](media.md) §4 |
| `COMMON_RATE_LIMITED` 429, `COMMON_IDEMPOTENCY_*` | | | |

- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng bài, không trùng bài, không trùng Kỷ niệm, không trùng khoản chi.
- **Dữ liệu và quyền riêng tư:** ảnh, lời kể là PII; **vị trí không lưu**. Bài `public` thấy được với mọi người dùng app (không có trang web công khai, OQ-24). Không ghi log nội dung bài.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có `post`, `trip_memory`, `expense`.
- **Đã chốt 17/12/2026:** CQ-E05, CQ-E07.

### 2.3 `PATCH /api/app/v1/community/posts/{postId}` — sửa bài của mình `[chưa có trên staging]`

- **Mục đích:** sửa lời kể, điểm, chi phí, mức xem, danh sách ảnh của bài mình đăng.
- **Phủ:** AC-KP-62.7.
- **Màn gọi và luồng:** RD-09 (bài của mình) → Sửa; báo "Đã lưu bài".
- **Auth:** Bearer; chỉ tác giả.
- **Header:** `Authorization`.
- **Request:** một phần của §2.2 (`story`, `ratings`, `costVnd`, `visibility`, `mediaIds`) và **`version` bắt buộc**. **Không** đổi `placeId`, `tripId` (gắn chuyến: §2.4). Field không gửi thì giữ nguyên; `null` xoá giá trị.

```json
{ "version": 1, "story": "Mì Quảng rất đậm vị. Nhớ gọi thêm bánh tráng!", "visibility": "followers" }
```

- **Response `200`:** `Post` với `version` tăng 1.
- **Quy tắc nghiệp vụ:**
  1. `mediaIds` mới thay danh sách cũ; ảnh bị bỏ khỏi bài thì bỏ giữ ảnh (xoá khỏi kho theo [media.md](media.md) §3.3) **và** bỏ mục Kỷ niệm tương ứng nếu bài gắn chuyến. Ảnh mới phải `checkin`, `ready`.
  2. Sửa `story` thì nhận dạng lại `language` và xoá bản dịch cũ ([feed.md](feed.md) §2.9).
  3. Sửa `costVnd` khi bài gắn chuyến: cập nhật khoản chi đã tạo **nếu** người dùng chưa sửa nó ở Chi tiêu; đã sửa tay thì không đụng và trả `effects.expenseUpdated = false` `[Sang chốt 17/12/2026 — CQ-E07]`.
  4. Đổi `visibility` sang hẹp hơn (vd từ `public` sang `private`): bài biến mất khỏi bảng tin ngay; bình luận và lượt thích giữ nguyên, người không còn xem được thì không thấy.
  5. `verified` không đổi khi sửa.
- **Lỗi:** `FEED_POST_NOT_FOUND` 404 · `FEED_POST_VERSION_CONFLICT` 409 (`details.currentVersion`; app tải lại rồi sửa tiếp) · `FEED_POST_INVALID` 422 · `FEED_PHOTO_LIMIT_EXCEEDED` 422 · `MEDIA_*`.
- **Gọi lại và đồng thời:** `version` chặn ghi đè; hai thiết bị sửa cùng lúc, bên sau nhận `409`.
- **Dữ liệu và quyền riêng tư:** như §2.2.
- **Khác GĐ1:** **endpoint mới**.

### 2.4 `PUT` và `DELETE /api/app/v1/community/posts/{postId}/trip` — gắn chuyến, gỡ chuyến `[chưa có trên staging]`

- **Mục đích:** gắn một bài đã đăng vào chuyến, hoặc gỡ.
- **Phủ:** AC-KP-62.5 · R-09.7.
- **Màn gọi và luồng:** RD-09 (bài của mình) → "Gắn vào chuyến" / "Gỡ khỏi chuyến".
- **Auth:** Bearer; tác giả của bài; với `PUT` còn phải là `owner` hoặc `editor` của chuyến.
- **Request (`PUT`):** `{ "tripId": "…" }`.
- **Response `200`:** `{ "post": Post, "effects": { "memoryIds": [...], "expenseId": "…" | null } }` (`PUT`); `DELETE`: `{ "post": Post, "removed": { "memoryCount": 1, "expenseRemoved": true } }`.
- **Quy tắc nghiệp vụ:**
  1. `PUT` làm đúng như §2.2 quy tắc 5. Bài đã gắn một chuyến khác: gỡ chuyến cũ (như `DELETE`) rồi gắn mới, trong một giao dịch.
  2. `DELETE` gỡ **đúng** các mục Kỷ niệm có `checkinPostId` = bài này và khoản chi do bài tạo (AC-KP-62.5). Khoản chi người dùng đã sửa tay vẫn bị gỡ nếu nó còn liên kết với bài `[Sang chốt 17/12/2026 — CQ-E07]`.
  3. Gỡ khoản chi đã có phần chia hay đã ghi "đã đưa" ở chuyến: không xảy ra vì khoản chi do bài tạo chỉ chia cho người đăng.
- **Lỗi:** `FEED_POST_NOT_FOUND` 404 · `FEED_TRIP_NOT_STARTED` 422 · `TRIP_NOT_FOUND` 404 · `TRIP_NOT_EDITOR` 403 · `FEED_POST_NOT_ATTACHED` 409 (`DELETE` khi chưa gắn; app coi là xong) · `COMMON_IDEMPOTENCY_*` (`PUT` cần `Idempotency-Key` vì tạo Kỷ niệm và khoản chi).
- **Gọi lại và đồng thời:** `PUT` cùng chuyến khi đã gắn ⇒ `200` giữ nguyên, không tạo thêm.
- **Dữ liệu và quyền riêng tư:** như §2.2.
- **Khác GĐ1:** **endpoint mới**.

### 2.5 `DELETE /api/app/v1/community/posts/{postId}` — xoá bài `[chưa có trên staging]`

- **Mục đích:** xoá một bài check-in của mình.
- **Phủ:** AC-KP-62.7.
- **Màn gọi và luồng:** RD-09 → Xoá, báo "Đã xoá bài".
- **Auth:** Bearer; chỉ tác giả.
- **Response `200`:** `{ "postId": "…", "deleted": true }`.
- **Quy tắc nghiệp vụ:**
  1. Xoá cả bình luận, lượt thích, mục "Đã lưu" của người khác trỏ tới bài (họ không còn thấy mục đó, AC-KP-59.3), bản dịch.
  2. Nếu bài gắn chuyến: làm như `DELETE …/trip` trước (gỡ ảnh Kỷ niệm và khoản chi do bài tạo).
  3. Bỏ giữ ảnh; ảnh bị xoá khỏi kho trong vòng 7 ngày ([media.md](media.md) §3.3).
  4. Bài chuyến (`kind = trip`) **không** xoá ở đây: gỡ bằng [share.md](share.md) §2.4.
- **Lỗi:** `FEED_POST_NOT_FOUND` 404 (không có, hoặc không phải của mình, hoặc là bài chuyến).
- **Gọi lại và đồng thời:** gọi lại ⇒ `404`; app coi là đã xoá.
- **Dữ liệu và quyền riêng tư:** xoá hẳn.
- **Khác GĐ1:** **endpoint mới**.

## 3. Mô hình dữ liệu

Mô hình `Post`, `FourRatings`: [feed.md](feed.md) §3.1, §3.2. Mô hình `MediaRef`: [media.md](media.md) §3.1.

### 3.1 `CheckinEffects`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `memoryIds` | UUIDv7[] | — | | thường | Mục Kỷ niệm đã tạo; rỗng khi không gắn chuyến |
| `expenseId` | UUIDv7 | ✔ | Không gắn chuyến, hoặc không nhập chi phí | thường | Khoản chi đã tạo |
| `expenseUpdated` | boolean | ✔ | Chỉ có ở §2.3 | thường | Khoản chi có được cập nhật theo bài không |

### 3.2 `PlaceSuggestion`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `placeId` | UUIDv7 | — | | thường | |
| `name`, `type`, `destinationName` | string, enum, string | — | | thường | `type`: `attraction` · `lodging` · `dining` |
| `distanceMeters` | integer | ✔ | Không phải `nearbyPlaces` | thường | Làm tròn 10 m |
| `tripId`, `activityId` | UUIDv7 | ✔ | Không phải `todayPlaces` | thường | Hoạt động trong lịch hôm nay |

### Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `Post.visibility` | Như [feed.md](feed.md) Enum | AC-KP-62 `[Sang chốt 17/12/2026 — CQ-E05]` |

### Lỗi theo trường

Dùng khuôn `fieldErrors` của [trip.md](trip.md) §3. Trường: `placeId`, `mediaIds`, `story`, `ratings.food`, `ratings.price`, `ratings.space`, `ratings.service`, `costVnd`, `visibility`, `tripId`, `visitedOn`.

### Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Bài check-in | PII | Cơ sở dữ liệu Backend | Tới khi tác giả xoá | Xoá |
| Cờ `verified` | thường | Cơ sở dữ liệu Backend | Như bài | Xoá |
| Vị trí gửi kèm | nhạy cảm | Không lưu | Chỉ trong lời gọi | — |
| Mục Kỷ niệm, khoản chi do bài tạo | PII | Cơ sở dữ liệu Backend | Như chuyến, hoặc tới khi gỡ chuyến khỏi bài | Theo chuyến |

## 4. Mã lỗi

Mã chung: README §1.3. `MEDIA_*`: [media.md](media.md) §4. `FEED_POST_NOT_FOUND`: [feed.md](feed.md) §4. `TRIP_NOT_FOUND`: [trip.md](trip.md) §4. `TRIP_NOT_EDITOR`: [itinerary.md](itinerary.md) §4. `PLACE_NOT_FOUND`: [place.md](place.md) §4.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `FEED_POST_INVALID` | 422 | Bài chưa đăng được. Hãy kiểm tra lại các ô. | Your post couldn't be published. | Hiện lỗi tại ô theo `fieldErrors` |
| `FEED_PHOTO_LIMIT_EXCEEDED` | 422 | Mỗi bài tối đa 6 ảnh. | Each post can have up to 6 photos. | Bỏ bớt ảnh |
| `FEED_TRIP_NOT_STARTED` | 422 | Chuyến này chưa bắt đầu nên chưa gắn được. | This trip hasn't started yet. | Bỏ chọn chuyến |
| `FEED_POST_VERSION_CONFLICT` | 409 | Bài này vừa được sửa ở nơi khác. Hãy tải lại rồi sửa tiếp. | This post was just edited elsewhere. | Tải lại bài |
| `FEED_POST_NOT_ATTACHED` | 409 | Bài này chưa gắn với chuyến nào. | This post isn't attached to a trip. | Cập nhật lại màn |

## 5. Mock

Bearer `mock:user-a` (có chuyến đang đi `…b0001`), `mock:viewer` (người xem của chuyến đó), `mock:user-c` (không có chuyến).

| Đầu vào | Kết quả |
|---|---|
| §2.1 có `location` | `todayPlaces` 1 nơi, `nearbyPlaces` 3 nơi, `suggestedTripId = …b0001` |
| §2.1 `q = "mi quang"` | `searchResults` có "Mì Quảng Bà Mua" (không dấu vẫn khớp) |
| §2.2 hợp lệ, `location` cách nơi 100 m | `201`, `verified = true` |
| §2.2 `location` cách nơi 5 km | `201`, `verified = false` |
| §2.2 7 ảnh | `422 FEED_PHOTO_LIMIT_EXCEEDED` |
| §2.2 `ratings.food` cho nơi `attraction` | `422 FEED_POST_INVALID`, fieldError `ratings.food` |
| §2.2 `tripId` chuyến chưa bắt đầu | `422 FEED_TRIP_NOT_STARTED` |
| §2.2 `mock:viewer` gắn chuyến | `403 TRIP_NOT_EDITOR` |
| §2.2 ảnh `mediaId` kết thúc `…0f01` | `422 MEDIA_REJECTED` |
| §2.3 `version` cũ | `409 FEED_POST_VERSION_CONFLICT` |
| §2.4 `DELETE` chuyến | `200`, `removed.memoryCount = 1`, `expenseRemoved = true` |
| §2.5 xoá bài của người khác | `404 FEED_POST_NOT_FOUND` |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.2-draft | 22/12/2026 | Khớp khuôn backend staging (Sang chốt 22/12/2026): domain `feed` → `community` (`/community/posts/…`, `/community/checkin/place-suggestions`); mọi endpoint ghi `[chưa có trên staging]` | Không. Chờ `community-api.md` v0.2 |
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm E phần 2: gợi ý nơi, đăng, sửa, gắn và gỡ chuyến, xoá bài check-in. Nguồn: PRD v0.8 FR-KP-62. Chờ duyệt | Chưa. Endpoint mới; liên quan trip-manage.md (Kỷ niệm), expense.md (khoản chi tự tạo) |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-E03 | Lời kể tối đa 2.000 ký tự | §1.2, §2.2 | **Đã chốt 17/12/2026:** 2.000 |
| CQ-E05 | Bộ mức "ai xem được", bắt buộc chọn | §1.2 | **Đã chốt 17/12/2026:** `public`, `followers`, `private`; bắt buộc |
| CQ-E06 | Bán kính "nơi gần chỗ đang đứng" | §2.1 | **Đã chốt 17/12/2026:** 2 km |
| CQ-E07 | Khoản chi tự tạo từ chi phí check-in: chia cho ai, sửa tay rồi thì gỡ chuyến có xoá không | §2.2, §2.3, §2.4 | **Đã chốt 17/12/2026:** Chỉ người đăng; cập nhật theo bài nếu chưa sửa tay; gỡ chuyến thì gỡ cả khi đã sửa tay |
| OQ-12 | Giới hạn tần suất đăng bài | §1.2 | Mở, tạm 20 bài mỗi ngày |
