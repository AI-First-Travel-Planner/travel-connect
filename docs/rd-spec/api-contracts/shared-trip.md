---
version: v0.1-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-KP-64 · R-08.5 → R-08.7, R-03.1, R-00.3
calls_ai: yes
---
# shared-trip.md — Xem chuyến được chia sẻ, chép, nhờ AI chỉnh (nhóm E, phần 3)

> Contract giữa app Android và Backend cho **chuyến của người khác đã đăng lên Khám phá**: danh sách "Lịch trình mọi người đã đi", xem theo các phần chủ chuyến cho xem, **chép nguyên** vào Chuyến đi của tôi, hoặc **nhờ AI chỉnh** theo số ngày, số người, ngân sách. Màn: RD-10 đến 10i (xem), RD-01 (Trang chủ), RD-62 (3 phương án).
> Bài chuyến do Chủ chuyến đăng ở [share.md](share.md) §2.3. Mô hình `Post`: [feed.md](feed.md) §3.1. Lên lịch bằng AI: [plan.md](plan.md). Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Contract này có gọi nhà cung cấp AI ở §2.4** (dựng ba phương án từ lịch của người khác). Dữ liệu gửi đi khai ở §3.5 để phục vụ khai Data safety. §2.1 đến §2.3 không gọi AI.

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-KP-64 | Xem chuyến được chia sẻ, chép, nhờ AI chỉnh | Danh sách chuyến chia sẻ (§2.1); chuyến theo phần cho xem (§2.2); chép, không tạo bản trùng (§2.3); tạo chuyến mới và chạy lượt AI từ lịch gốc (§2.4) | Hai kiểu xem "câu chuyện" và "gọn"; mở bảng "nhờ AI chỉnh" đã điền sẵn từ chuyến gốc; báo "Đã chép vào Chuyến đi của tôi"; hiện nút "Dùng lịch này" ở Trang chủ |

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** `§2.1` đến `§2.3` ở domain `feed` (`/api/app/v1/feed/shared-trips…`); `§2.4` ở domain `planner` (`/api/app/v1/planner/shared-trips/…`). Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2.
- **Một bài chuyến = một chuyến Công khai đang được đăng** ([share.md](share.md) §2.3). `postId` ở đây chính là `SharePost.id`. Người xem **không bao giờ** nhận `tripId` gốc của chuyến.
- **Chỉ thấy phần được cho xem** (R-08.7, AC-KP-64.1): chủ chuyến chọn `visibleParts` ∈ `itinerary` · `cost` · `map` · `memories` ([share.md](share.md) §3.1). Phần không được xem trả `null` và `visibleParts` cho app biết vì sao; Backend **không** gửi dữ liệu phần đó.
- **Không lộ ai đi cùng, ghi chú, chi tiêu.** Người xem **không thấy**: danh sách thành viên, ghi chú và việc cần làm của chuyến, khoản chi và số dư, `note` và `budgetVnd` của từng hoạt động, nơi dự phòng. **Ngày lịch (`startDate`, `endDate`, `date` mỗi ngày) được trả cho cả chuyến chưa kết thúc**: Sang chốt 17/12/2026 (CQ-E08), khác bản nháp đầu vốn giấu ngày để tránh lộ lúc chủ chuyến vắng nhà. Rủi ro đã nêu và được chấp nhận: người lạ biết chủ chuyến đi khi nào. Hệ quả: chủ chuyến không có công tắc ẩn ngày riêng; muốn giấu thì để bài `followers` hoặc `private` (CQ-E05).
- **Bài bị ẩn** (quản trị) hoặc **chuyến về lại mức không công khai** thì bài biến mất; mọi endpoint của file này trả `404 FEED_POST_NOT_FOUND`. Chuyến đã chép về giữ nguyên bản đã chép.
- **Chép là một bản độc lập** (R-08.5): sau khi chép, sửa chuyến gốc không đổi bản chép và ngược lại. Mỗi người chép **một lần** mỗi bài; chép lần hai trả lại bản đã chép.
- **Nhờ AI chỉnh dùng một lượt lên lịch** (R-08.6, R-00.3): trừ **một lượt** `plan` của người gọi; tuân quy tắc "một lượt chạy mỗi lúc" (R-03.1). Backend dựng ba phương án **từ lịch gốc**, không tạo lịch từ đầu. Phần của lịch gốc không giữ được (vd quá số ngày mới, vượt ngân sách mới, nơi không còn dữ liệu) bị bỏ và **ghi rõ đã bỏ gì** (§3.4).
- **Phân trang theo con trỏ** như [feed.md](feed.md) §1.2.

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Chuyến chia sẻ (`SharedTrip`) | Phần của một chuyến Công khai mà người xem được thấy |
| Phần cho xem | Một trong `itinerary`, `cost`, `map`, `memories` mà chủ chuyến bật |
| Chép | Tạo một chuyến mới của tôi, lịch trình sao từ bài, không thành viên |
| Nhờ AI chỉnh | Tạo chuyến mới của tôi, rồi AI dựng ba phương án dựa trên lịch của bài |
| Phần bị bỏ (`droppedFromSource`) | Hoạt động của lịch gốc không có trong phương án, kèm lý do |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Trang chủ "Lịch trình mọi người đã đi" | RD-01 | §2.1 |
| Mở một chuyến | RD-10 | §2.2 |
| Chép | RD-10 | §2.3, rồi mở chuyến mới ([trip.md](trip.md) §2.4) |
| Nhờ AI chỉnh | RD-10 → bảng chỉnh → RD-31 chờ → RD-62 | §2.4 → [plan.md](plan.md) §2.2 (hỏi 2 giây một lần) → §2.4 → §2.6 |
| "Dùng lịch này" ở Trang chủ | RD-01 → RD-62 | Như nhờ AI chỉnh (AC-KP-64.5) |

## 2. Endpoint

### 2.1 `GET /api/app/v1/feed/shared-trips` — danh sách chuyến chia sẻ

- **Mục đích:** hiện "Lịch trình mọi người đã đi" ở Trang chủ và ở Khám phá.
- **Phủ:** AC-KP-64.5 · R-12.1 · R-08.7.
- **Màn gọi và luồng:** RD-01 mục "Lịch trình mọi người đã đi"; màn xem tất cả.
- **Auth:** Bearer.
- **Request:** query `destinationId` (UUIDv7, tuỳ chọn; lọc theo điểm đến), `dayCount` (integer 1–14, tuỳ chọn), `limit` (1–50, mặc định 10), `cursor`.
- **Response `200`:** danh sách `Post` ([feed.md](feed.md) §3.1) với `kind = trip` và `sharedTrip` (§3.1), `page`.

```json
{ "success": true, "data": [
  { "id": "01900000-0000-7000-8000-0000000d3001", "kind": "trip", "status": "visible",
    "author": { "accountId": "01900000-0000-7000-8000-000000000a02", "username": "ha.tran", "displayName": "Hà", "avatar": null },
    "place": null, "photos": [], "story": null, "caption": "3 ngày Đà Nẵng · Hội An, ăn là chính.", "ratings": null, "costVnd": null,
    "visibility": "public", "verified": false, "language": "vi", "translation": null,
    "likeCount": 40, "commentCount": 6, "likedByMe": false, "savedByMe": false, "distanceMeters": null, "attachedTrip": null,
    "sharedTrip": { "title": "3 ngày Đà Nẵng · Hội An", "coverImage": { "mediaId": "01900000-0000-7000-8000-0000000e0401", "url": "https://cdn.example.test/afp/trip_cover/e0401.jpg", "thumbUrl": "https://cdn.example.test/afp/trip_cover/e0401_t.jpg", "width": 1600, "height": 900 },
                    "dayCount": 3, "destinations": ["Đà Nẵng", "Hội An"], "tripEnded": true, "visibleParts": ["itinerary", "cost", "map"],
                    "totalCostVnd": 4200000, "copiedByMe": false, "copiedTripId": null },
    "createdAt": "2027-01-12T03:00:00Z", "updatedAt": "2027-01-12T03:00:00Z", "version": 1 }
], "page": { "nextCursor": null, "hasMore": false } }
```

- **Quy tắc nghiệp vụ:** thứ tự mặc định: nhiều lượt thích rồi mới trước `[Sang chốt 17/12/2026 — CQ-E02]`. Bài của người đã chặn nhau, bài đã ẩn: không có (R-12.1). Chuyến **của chính mình** vẫn hiện (người dùng xem bài mình đăng); app không hiện nút "Dùng lịch này" cho bài của mình.
- **Lỗi:** `COMMON_VALIDATION_FAILED` 422.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** như §1.2. `totalCostVnd` chỉ có khi `cost` được cho xem.
- **Khác GĐ1:** **endpoint mới**.

### 2.2 `GET /api/app/v1/feed/shared-trips/{postId}` — xem một chuyến chia sẻ

- **Mục đích:** mở chuyến của người khác để xem.
- **Phủ:** AC-KP-64.1 · R-08.7.
- **Màn gọi và luồng:** RD-10 đến 10i.
- **Auth:** Bearer.
- **Response `200`:** `SharedTrip` (§3.2).

```json
{ "success": true, "data": {
  "post": { "id": "01900000-0000-7000-8000-0000000d3001", "kind": "trip", "caption": "3 ngày Đà Nẵng · Hội An, ăn là chính." },
  "summary": { "title": "3 ngày Đà Nẵng · Hội An", "dayCount": 3, "destinations": ["Đà Nẵng", "Hội An"], "tripEnded": false, "visibleParts": ["itinerary", "cost"],
               "totalCostVnd": null, "copiedByMe": false, "copiedTripId": null, "startDate": "2027-02-10", "endDate": "2027-02-12" },
  "itinerary": { "days": [ { "dayIndex": 1, "date": "2027-02-10", "activities": [
      { "placeId": "01900000-0000-7000-8000-0000000e0101", "placeName": "Quán Bà Dưỡng", "type": "dining",
        "startTime": "12:00", "durationMinutes": 60, "isFixed": false, "coordinates": { "lat": 16.0678, "lng": 108.2208 } } ] } ],
      "unscheduledSuggestions": [ { "placeId": "01900000-0000-7000-8000-0000000e0102", "placeName": "Chùa Cầu", "type": "attraction" } ] },
  "cost": { "estimatedTotalVnd": 4200000, "isEstimate": true, "byCategory": [ { "category": "food", "amountVnd": 1500000 } ], "excluded": ["Vé máy bay"] },
  "map": null, "memories": null } }
```

- **Quy tắc nghiệp vụ:**
  1. Phần nào không có trong `visibleParts` thì field tương ứng (`itinerary`, `cost`, `map`, `memories`) là `null` và Backend không tính nó.
  2. `itinerary` chỉ có tên nơi, loại, giờ, thời lượng, cờ cố định, toạ độ **của nơi trong danh mục** (không có toạ độ do người dùng ghim). Không có `note`, `budgetVnd`, nơi dự phòng, chặng tự nhập, chỗ ở người dùng đã đặt tên riêng.
  3. `cost` là ước tính của lịch ([itinerary.md](itinerary.md) §2.17), có "chưa gồm" như gốc (không hiện 0 thay cho thiếu, BR-01). **Không** là khoản chi thật từ tab Chi tiêu.
  4. `memories` là ảnh Kỷ niệm đã qua kiểm nội dung ([media.md](media.md)), kèm tiêu đề và lời kể; ảnh `source = checkin` cũng có.
  5. Chuyến chưa kết thúc (`tripEnded = false`): vẫn trả `startDate`, `endDate`, `date` mỗi ngày (§1.2, CQ-E08); chuyến chưa có ngày đi (`startDate` của chuyến gốc là `null`) thì các field này `null`; app ghi "Chuyến này chưa kết thúc, lịch có thể còn đổi" (AC-CD-48.4).
  6. `copiedByMe = true` thì app đổi nút "Chép" thành "Mở bản đã chép" (AC-KP-64.2).
- **Lỗi:** `FEED_POST_NOT_FOUND` 404.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** như §1.2. Không ghi log nội dung lịch.
- **Khác GĐ1:** **endpoint mới**.
- **Đã chốt 17/12/2026:** CQ-E08.

### 2.3 `POST /api/app/v1/feed/shared-trips/{postId}/copy` — chép vào Chuyến đi của tôi

- **Mục đích:** tạo một chuyến của mình với lịch trình sao từ bài.
- **Phủ:** AC-KP-64.2 · R-08.5.
- **Màn gọi và luồng:** RD-10 nút "Chép"; báo "Đã chép vào Chuyến đi của tôi"; app mở chuyến mới.
- **Auth:** Bearer.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:** thân `{}`.
- **Response `201`** (chép mới) hoặc **`200`** (đã chép trước đó): `{ "tripId": "…", "alreadyCopied": false }`.
- **Quy tắc nghiệp vụ:**
  1. Cần phần `itinerary` được cho xem; không thì `422 SHARED_TRIP_ITINERARY_HIDDEN`.
  2. Chuyến mới: người gọi là `owner`, **không thành viên khác**, tên = tên chuyến gốc, `destinations` như gốc, `dayCount` như gốc, `startDate` = ngày mai (giờ Việt Nam; riêng cho chép chuyến, khác [trip.md](trip.md) §2.3 bắt buộc chọn ngày), `travelerCount` = 1 `[Sang chốt 17/12/2026 — CQ-E09]`. `narrative = null`. Có lịch trình đã lưu: các hoạt động, giờ, thời lượng, cờ cố định, nơi trong danh mục, chỗ ở nếu có trong danh mục.
  3. **Không** sao: ghi chú hoạt động, ngân sách hoạt động, nơi dự phòng, nơi do người dùng ghim hay nhập tay, Kỷ niệm, ghi chú chuyến, chi tiêu, bình chọn, ảnh bìa.
  4. Mỗi người chép một lần mỗi bài: lần hai trả `200` với `alreadyCopied = true` và `tripId` cũ (AC-KP-64.2). Xoá bản chép rồi chép lại: cho phép, tạo bản mới.
  5. Không chép được bài của chính mình: `422 SHARED_TRIP_OWN`.
  6. Không trừ hạn mức AI (chép không gọi AI).
  7. Bài vẫn đếm số lần chép; chủ chuyến không nhận thông báo `[Sang chốt 17/12/2026 — CQ-E09]`.
- **Lỗi:** `FEED_POST_NOT_FOUND` 404 · `SHARED_TRIP_ITINERARY_HIDDEN` 422 · `SHARED_TRIP_OWN` 422 · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng kết quả; hai thiết bị cùng chép: một bên tạo, bên kia nhận `alreadyCopied = true`.
- **Dữ liệu và quyền riêng tư:** chuyến mới thuộc riêng người gọi; không có liên kết hiển thị tới chuyến gốc, Backend chỉ ghi cặp (người, bài) để chống trùng.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có.
- **Đã chốt 17/12/2026:** CQ-E09.

### 2.4 `POST /api/app/v1/planner/shared-trips/{postId}/plan-jobs` — nhờ AI chỉnh chuyến chia sẻ

- **Mục đích:** tạo một chuyến mới của mình và bắt đầu một lượt AI dựng ba phương án từ lịch của bài, theo số ngày, số người, ngân sách mới.
- **Phủ:** AC-KP-64.3, 64.4, 64.5 · R-08.6, R-03.1, R-00.3.
- **Màn gọi và luồng:** RD-10 nút "Nhờ AI chỉnh" → bảng đã chọn sẵn theo chuyến gốc → bấm gửi. Từ Trang chủ "Dùng lịch này" cùng đường này.
- **Auth:** Bearer.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `dayCount` | integer | ✔ | 1–14 | thường | Số ngày mới; app điền sẵn số ngày gốc |
| body | `travelerCount` | integer | ✔ | ≥ 1 | thường | Số người |
| body | `budgetVnd` | integer \| null | — | ≥ 1; `null` = không đặt ngân sách | thường | Ngân sách cả chuyến; điền sẵn tổng chi phí gốc nếu phần `cost` được cho xem |
| body | `startDate` | `YYYY-MM-DD` \| null | — | Không trước hôm nay; vắng = ngày mai | thường | Ngày đi |

```json
{ "dayCount": 3, "travelerCount": 2, "budgetVnd": 5000000, "startDate": null }
```

- **Response `202`:** chuyến mới và lượt AI.

```json
{ "success": true, "data": {
  "tripId": "01900000-0000-7000-8000-0000000b0009",
  "job": { "id": "01900000-0000-7000-8000-0000000c0011", "tripId": "01900000-0000-7000-8000-0000000b0009", "kind": "initial", "status": "queued",
           "stage": null, "optionCount": null, "failure": null, "cancelReason": null, "quotaCharged": true, "quotaRefunded": false,
           "source": { "kind": "shared_trip", "postId": "01900000-0000-7000-8000-0000000d3001", "authorDisplayName": "Hà" },
           "createdAt": "2027-01-12T04:00:00Z", "startedAt": null, "finishedAt": null } } }
```

- **Quy tắc nghiệp vụ:**
  1. Thứ tự kiểm: quyền xem bài và phần `itinerary` → lượt đang chạy → hạn mức → tạo chuyến và lượt (một giao dịch). Bị chặn vì lượt khác đang chạy hoặc hết lượt thì **không tạo chuyến** và không trừ lượt.
  2. Chuyến mới giống §2.3 quy tắc 2 nhưng `dayCount`, `travelerCount`, `budgetVnd`, `startDate` theo thân; **chưa có lịch trình** cho tới khi người dùng chọn một phương án ([plan.md](plan.md) §2.6).
  3. Lượt chạy như [plan.md](plan.md) §2.1 (`kind = initial`), kết quả hỏi ở [plan.md](plan.md) §2.2, phương án ở §2.4. `PlanJob.source` (thêm field, [plan.md](plan.md) §3.1) cho RD-62 ghi **"3 phương án từ lịch của <tên>"** (AC-KP-64.5); `authorDisplayName` do Backend ghép, không phải dữ liệu gửi AI.
  4. Ba phương án dựng **từ lịch gốc**: giữ nơi và thứ tự theo ý gốc, co giãn cho vừa số ngày, số người, ngân sách. Không giữ được hết thì phương án có `droppedFromSource[]` (§3.4) liệt kê từng hoạt động bị bỏ và lý do; app hiện "đã bỏ gì" (AC-KP-64.3).
  5. Đổi số ngày sang **nhiều hơn** gốc: Backend có thể thêm nơi từ dữ liệu điểm đến để lấp ngày; các nơi thêm có cờ `addedByAi = true` ([plan.md](plan.md) §3.2).
  6. Huỷ, lỗi, hết giờ: trả lượt như [plan.md](plan.md) §2.3; chuyến mới vẫn ở trạng thái "Chưa có lịch trình" để người dùng thử lại hoặc xoá.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `PLANNER_JOB_ALREADY_RUNNING` | 409 | Đang có lượt AI khác | Báo "AI đang lên lịch một chuyến khác. Bạn đợi một chút nhé" (AC-KP-64.4) |
| `PLANNER_QUOTA_EXCEEDED` | 429 | Hết lượt hôm nay. `details.resetsAt` | Báo giờ dùng lại; vẫn cho **chép** (§2.3) |
| `SHARED_TRIP_ITINERARY_HIDDEN` | 422 | Phần `itinerary` không được cho xem | Ẩn nút |
| `SHARED_TRIP_OWN` | 422 | Bài của chính mình | Ẩn nút |
| `FEED_POST_NOT_FOUND` | 404 | | |
| `COMMON_VALIDATION_FAILED` | 422 | `dayCount`, `travelerCount`, `budgetVnd`, `startDate` sai. `fieldErrors` | Hiện tại ô |
| `COMMON_IDEMPOTENCY_*` | | | |

- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng chuyến, cùng lượt, không trừ lượt hai lần.
- **Dữ liệu và quyền riêng tư:** gửi AI những gì: §3.5. Không gửi tên chủ chuyến, tên người dùng, ảnh, ghi chú.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có.
- **Đã chốt 17/12/2026:** CQ-E09 · **Câu hỏi mở:** OQ-27.

## 3. Mô hình dữ liệu

### 3.1 `SharedTripSummary`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `title` | string | — | | thường | Tên chuyến |
| `coverImage` | `MediaRef` | ✔ | Chưa có ảnh bìa | PII | |
| `dayCount` | integer | — | | thường | |
| `destinations` | string[] | — | | thường | Tên điểm đến theo thứ tự |
| `tripEnded` | boolean | — | | thường | |
| `visibleParts` | enum[] | — | | thường | `itinerary` · `cost` · `map` · `memories` |
| `totalCostVnd` | integer | ✔ | Phần `cost` không được cho xem, hoặc ước tính chưa đủ | thường | Không hiện 0 thay cho thiếu |
| `copiedByMe` | boolean | — | | thường | |
| `copiedTripId` | UUIDv7 | ✔ | Chưa chép | thường | Để mở bản đã chép |
| `startDate`, `endDate` | `YYYY-MM-DD` | ✔ | Chuyến gốc chưa đặt ngày đi | thường | §1.2, CQ-E08 |

### 3.2 `SharedTrip`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `post` | `Post` | — | | PII | `kind = trip` |
| `summary` | `SharedTripSummary` | — | | thường | |
| `itinerary` | `SharedItinerary` | ✔ | Không cho xem lịch trình | PII | §3.3 |
| `cost` | `SharedCost` | ✔ | Không cho xem chi phí | thường | `{ estimatedTotalVnd, isEstimate, byCategory[], excluded[] }` như [itinerary.md](itinerary.md) §2.17 rút gọn |
| `map` | `{ points[] }` | ✔ | Không cho xem bản đồ | thường | `points[] = { dayIndex, order, placeName, coordinates }`; không có tuyến chi tiết |
| `memories` | `SharedMemory[]` | ✔ | Không cho xem kỷ niệm | PII | `{ photo: MediaRef, title, story }` |

### 3.3 `SharedItinerary`

`{ days: [ { dayIndex, date, activities: [ SharedActivity ] } ], unscheduledSuggestions: [ { placeId, placeName, type } ] }`. `SharedActivity = { placeId, placeName, type, startTime, durationMinutes, isFixed, coordinates }`; `startTime`, `durationMinutes`, `coordinates` có thể `null` (chưa xác định, BR-01). `date` là `null` khi chuyến chưa kết thúc.

### 3.4 `DroppedFromSource` (thêm vào `PlanOption`, [plan.md](plan.md) §3.2)

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `placeName` | string | — | | thường | Hoạt động của lịch gốc bị bỏ |
| `reason` | enum | — | | thường | `over_day_count` quá số ngày mới · `over_budget` vượt ngân sách · `no_place_data` nơi chưa có dữ liệu · `closed_on_date` nơi đóng cửa ngày đó · `conflict` trùng giờ không xếp được |

`PlanOption.droppedFromSource` là mảng, rỗng khi phương án không bỏ gì; chỉ có ở lượt từ chuyến chia sẻ.

### 3.5 Dữ liệu gửi nhà cung cấp AI — khai Data safety

| Gửi | Không gửi |
|---|---|
| Danh sách nơi và thứ tự, giờ, thời lượng của lịch gốc (chỉ phần `itinerary` được cho xem); `dayCount`, `travelerCount`, `budgetVnd`, ngày đi | Tên chủ chuyến, tên người dùng, ảnh, ghi chú, chi tiêu thật, thành viên, vị trí thiết bị |

Dữ liệu này nằm trong mục "dữ liệu chuyến" đã khai ở GĐ1; thêm một nguồn (lịch của người khác). Nhà cung cấp AI có giữ nội dung gửi không: `[chờ xác nhận — OQ-27]`.

### Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `visibleParts[]` | Như [share.md](share.md) Enum | R-08.7 |
| `DroppedFromSource.reason` | Như §3.4 | AC-KP-64.3 |
| `PlanJob.source.kind` | `shared_trip` | AC-KP-64.5 |

App gặp giá trị lạ: README §1.1. `reason` lạ: hiện "đã bỏ" không kèm lý do.

### Lỗi theo trường

Dùng khuôn `fieldErrors` của [trip.md](trip.md) §3. Trường §2.4: `dayCount`, `travelerCount`, `budgetVnd`, `startDate`.

### Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Cặp (người chép, bài) | thường | Cơ sở dữ liệu Backend | Tới khi xoá bản chép hoặc xoá bài | Xoá |
| Chuyến chép, chuyến nhờ AI chỉnh | PII | Như chuyến thường ([trip.md](trip.md)) | Như chuyến | Như chuyến |
| Dữ liệu gửi AI | xem §3.5 | Nhà cung cấp AI | Chờ OQ-27 | Không xoá được ở phía nhà cung cấp |

## 4. Mã lỗi

Mã chung: README §1.3. `FEED_POST_NOT_FOUND`: [feed.md](feed.md) §4. `PLANNER_JOB_ALREADY_RUNNING`, `PLANNER_QUOTA_EXCEEDED`: [plan.md](plan.md) §4.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `SHARED_TRIP_ITINERARY_HIDDEN` | 422 | Người đăng chưa cho xem lịch trình của chuyến này. | The author hasn't shared this itinerary. | Ẩn nút chép và nhờ AI chỉnh |
| `SHARED_TRIP_OWN` | 422 | Đây là chuyến của bạn. | This is your own trip. | Mở chuyến của mình |

## 5. Mock

Bearer `mock:user-a`, `mock:quota-empty`, `mock:running` (đang có lượt AI khác).

| Đầu vào | Kết quả |
|---|---|
| §2.1 | 3 chuyến, một chuyến `tripEnded = false` |
| §2.2 bài đủ bốn phần | `SharedTrip` đủ |
| §2.2 bài chỉ cho xem `itinerary` | `cost`, `map`, `memories` đều `null` |
| §2.2 chuyến chưa kết thúc, có ngày đi | `startDate`, `endDate`, mọi `date` có giá trị (CQ-E08) |
| §2.3 lần đầu | `201`, `alreadyCopied = false` |
| §2.3 lần hai | `200`, `alreadyCopied = true`, cùng `tripId` |
| §2.3 bài của chính mình | `422 SHARED_TRIP_OWN` |
| §2.4 hợp lệ | `202`, chuyến mới và `job.source.kind = shared_trip`; 5 giây sau [plan.md](plan.md) §2.4 trả 3 phương án, một phương án có `droppedFromSource` |
| §2.4 `mock:running` | `409 PLANNER_JOB_ALREADY_RUNNING`, không tạo chuyến |
| §2.4 `mock:quota-empty` | `429 PLANNER_QUOTA_EXCEEDED`, không tạo chuyến |
| §2.4 `dayCount = 20` | `422`, fieldError `dayCount` |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm E phần 3: danh sách chuyến chia sẻ, xem theo phần cho xem, chép, nhờ AI chỉnh. Nguồn: PRD v0.8 FR-KP-64. Chờ duyệt | Chưa. Endpoint mới, gọi AI; thêm `PlanJob.source`, `PlanOption.droppedFromSource` vào plan.md (additive) |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-E02 | Thứ tự danh sách chuyến chia sẻ | §2.1 | **Đã chốt 17/12/2026:** Nhiều lượt thích rồi mới trước |
| CQ-E08 | Ngày lịch của chuyến chưa kết thúc có được lộ cho người lạ không (AC-CD-48.4 ghi "nhắc ngày đi") | §1.2, §2.2 | **Đã chốt 17/12/2026: hiện ngày đi** (khác đề xuất giấu ngày) |
| CQ-E09 | Số người và ngày đi của chuyến chép; chủ chuyến có nhận thông báo khi có người chép không | §2.3 | **Đã chốt 17/12/2026:** 1 người, ngày mai; không thông báo |
| OQ-27 | Nhà cung cấp AI có giữ nội dung gửi không | §3.5 | Mở, chờ ADR-E03 |
