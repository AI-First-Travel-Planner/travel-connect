---
version: v0.2-draft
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

- **Đường dẫn:** theo staging, `§2.1` đến `§2.3` ở domain `community` (`/api/app/v1/community/…`), khớp `community-api.md` v0.1.3 §2.6, §2.7, §2.9, §2.11 đã ký; `§2.4` ở domain `planner` (`[chưa có trên staging]`). Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2. Danh sách: `limit`, `offset`, `pagination` (README §1.5).
- **Một bài chuyến = một chuyến đang chia sẻ ở mức `link` hoặc `public`** ([share.md](share.md) §2.2). Mã bài là `sharedTripId` (`TripShare.sharedTripId`). Người xem **không bao giờ** nhận `tripId` gốc của chuyến.
- **Chỉ thấy phần được cho xem** (R-08.7, AC-KP-64.1): staging có `showDates`, `showCost` ([share.md](share.md) §3.1). `showDates = false` ⇒ `startDate`, `endDate`, mọi `date` là `null`; `showCost = false` ⇒ `costEstimate` là `null`, `place.price` là `null`. Lịch trình luôn có khi chuyến còn lịch. Bản đồ, kỷ niệm: `[chưa có trên staging]`.
- **Quyền xem:** theo "Quyền trên chuyến được chia sẻ" của `community-api.md` §2: chủ chuyến; hoặc `public`; hoặc `link` và người gọi đã mở bằng `by-link` với link hiện tại.
- **Không lộ ai đi cùng, ghi chú, chi tiêu.** Người xem **không thấy**: danh sách thành viên, ghi chú và việc cần làm của chuyến, khoản chi và số dư, `note` và `budgetVnd` của từng hoạt động, nơi dự phòng. **Ngày lịch** theo công tắc `showDates` của chủ chuyến (staging): tắt thì mọi ngày là `null`, kể cả chuyến chưa kết thúc. Bản 17/12 (CQ-E08) luôn trả ngày và không có công tắc ẩn ngày; chỗ lệch này ghi ở README §1.7.
- **Bài bị ẩn** (quản trị) hoặc **chuyến về lại mức không công khai** thì bài biến mất; mọi endpoint của file này trả `404 COMMUNITY_SHARED_TRIP_NOT_FOUND`. Chuyến đã chép về giữ nguyên bản đã chép.
- **Chép là một bản độc lập** (R-08.5): sau khi chép, sửa chuyến gốc không đổi bản chép và ngược lại. Mỗi người chép **một lần** mỗi bài; chép lần hai trả lại bản đã chép.
- **Nhờ AI chỉnh** `[chưa có trên staging]` **dùng một lượt lên lịch** (R-08.6, R-00.3): trừ **một lượt** `plan` của người gọi; tuân quy tắc "một lượt chạy mỗi lúc" (R-03.1). Backend dựng ba phương án **từ lịch gốc**, không tạo lịch từ đầu. Phần của lịch gốc không giữ được (vd quá số ngày mới, vượt ngân sách mới, nơi không còn dữ liệu) bị bỏ và **ghi rõ đã bỏ gì** (§3.4).
- **Phân trang** `limit`, `offset` (README §1.5).

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Chuyến chia sẻ (`SharedTrip`) | Phần của một chuyến Công khai mà người xem được thấy |
| Phần cho xem | Ngày đi (`showDates`) và chi phí (`showCost`), hai công tắc chủ chuyến bật khi chia sẻ ([share.md](share.md) §3.1). Lịch trình luôn có; bản đồ, kỷ niệm `[chưa có trên staging]` |
| Chép | Tạo một chuyến mới của tôi, lịch trình sao từ bài, không thành viên |
| Nhờ AI chỉnh | Tạo chuyến mới của tôi, rồi AI dựng ba phương án dựa trên lịch của bài |
| Phần bị bỏ (`droppedFromSource`) | Hoạt động của lịch gốc không có trong phương án, kèm lý do |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Trang chủ "Lịch trình mọi người đã đi" | RD-01 | §2.1 |
| Mở một chuyến | RD-10 | §2.2 |
| Mở bằng link | RD-10 | §2.2 bản `by-link` |
| Chép | RD-10 → hỏi ngày đi, ngân sách | §2.3, rồi mở chuyến mới ([trip.md](trip.md) §2.4) |
| Nhờ AI chỉnh | RD-10 → bảng chỉnh → RD-31 chờ → RD-62 | §2.4 → [plan.md](plan.md) §2.2 (hỏi 2 giây một lần) → §2.4 → §2.6 |
| "Dùng lịch này" ở Trang chủ | RD-01 → RD-10 kèm tấm dùng lịch (31/12) | Theo lựa chọn: chép §2.3, hoặc nhờ AI chỉnh §2.4 khi staging có (AC-KP-64.5) |

## 2. Endpoint

### 2.1 Danh sách chuyến chia sẻ — `GET /api/app/v1/community/feed`, `…/profiles/{accountId}/shared-trips`, `…/places/{placeId}/shared-trips`

- **Mục đích:** hiện "Lịch trình mọi người đã đi" ở Trang chủ, Khám phá, trang người, trang nơi.
- **Phủ:** AC-KP-64.5 · AC-KP-60.3 · R-12.1 · R-08.7.
- **Màn gọi và luồng:** RD-01 mục "Lịch trình mọi người đã đi" và RD-60: `GET /community/feed` (`tab` ∈ `for_you` · `following`, bắt buộc; `destinationId` tuỳ chọn). RD-08: `GET /community/profiles/{accountId}/shared-trips`. RD-06l: `GET /community/places/{placeId}/shared-trips`.
- **Auth:** Bearer.
- **Request:** như trên, cùng `limit` (1–50, mặc định 20), `offset`. Lọc theo `dayCount`: `[chưa có trên staging]`.
- **Response `200`:** bảng tin trả `FeedItem[]` = `{ kind: "shared_trip", sharedTrip: SharedTripSummary }` ([feed.md](feed.md)); hai danh sách còn lại trả `SharedTripSummary[]` (§3.1); đều kèm `pagination`.

```json
{ "success": true, "data": [
  { "kind": "shared_trip", "sharedTrip": {
    "id": "01900000-0000-7000-8000-0000000c0001",
    "author": { "accountId": "01900000-0000-7000-8000-000000000a02", "displayName": "Hà", "username": "ha.tran", "isFollowing": false },
    "isMine": false, "level": "public", "caption": "3 ngày Đà Nẵng · Hội An, ăn là chính.",
    "destinations": [ { "id": "01900000-0000-7000-8000-000000000002", "name": "Đà Nẵng" }, { "id": "01900000-0000-7000-8000-000000000003", "name": "Hội An" } ],
    "dayCount": 3, "activityCount": 14, "travelerCount": 2, "startDate": null, "endDate": null,
    "costEstimate": { "totalVnd": 4200000, "isIncomplete": false },
    "stopCountsByType": [ { "type": "dining", "count": 6 }, { "type": "attraction", "count": 8 } ],
    "likeCount": 40, "commentCount": 6, "saveCount": 3, "isLiked": false, "isSaved": false, "copiedTripId": null,
    "publishedAt": "2027-01-12T03:00:00Z", "updatedAt": "2027-01-12T03:00:00Z" } } ],
  "pagination": { "limit": 20, "offset": 0, "total": 1 } }
```

- **Quy tắc nghiệp vụ:** bảng tin `for_you` xếp mới đăng hoặc mới cập nhật trước (staging, `community-api.md` CQ-CM-02); thứ tự "nhiều lượt thích rồi mới trước" (CQ-E02) `[chưa có trên staging]`. Bài của người đã chặn nhau, bài và người đã ẩn: không có (R-12.1). Tab `following` bỏ chuyến của chính mình; `for_you` vẫn có chuyến của mình (`isMine = true`), app không hiện nút "Dùng lịch này".
- **Lỗi:** `COMMON_VALIDATION_FAILED` 422 · `COMMUNITY_PROFILE_NOT_FOUND` 404, `COMMUNITY_PROFILE_PRIVATE` 403 (theo người) · `COMMUNITY_PLACE_NOT_FOUND` 404 (theo nơi).
- **Staging:** có. `community-api.md` §2.6, §2.7, §2.11.

### 2.2 `GET /api/app/v1/community/shared-trips/{sharedTripId}` · `GET /api/app/v1/community/shared-trips/by-link/{linkToken}` — xem một chuyến chia sẻ

- **Mục đích:** mở chuyến của người khác để xem; mở từ link chia sẻ.
- **Phủ:** AC-KP-64.1 · R-08.4, R-08.7.
- **Màn gọi và luồng:** RD-10 đến 10i. Mở từ link: app lấy `linkToken` từ `linkUrl` ([share.md](share.md) §1.2) rồi gọi `by-link`.
- **Auth:** Bearer.
- **Response `200`:** `SharedTrip` (§3.2), đọc từ lịch trình **hiện tại**.

```json
{ "success": true, "data": {
  "id": "01900000-0000-7000-8000-0000000c0001", "author": { "accountId": "…", "displayName": "Hà", "username": "ha.tran", "isFollowing": false },
  "isMine": false, "level": "public", "caption": "3 ngày Đà Nẵng · Hội An, ăn là chính.",
  "destinations": [ { "id": "…", "name": "Đà Nẵng" } ], "dayCount": 3, "activityCount": 14, "travelerCount": 2,
  "startDate": "2027-02-10", "endDate": "2027-02-12", "costEstimate": null,
  "itinerary": { "timezone": "Asia/Ho_Chi_Minh", "days": [ { "dayIndex": 1, "date": "2027-02-10", "destinationId": "…", "isIntercityTravelDay": false,
      "activities": [ { "date": "2027-02-10", "startTime": "12:00", "endTime": "13:00", "place": { "id": "01900000-0000-7000-8000-0000000e0101", "name": "Quán Bà Dưỡng", "type": "dining", "price": null } } ] } ] },
  "stopCountsByType": [ { "type": "dining", "count": 6 } ], "likeCount": 40, "commentCount": 6, "saveCount": 3,
  "isLiked": false, "isSaved": false, "copiedTripId": null, "publishedAt": "2027-01-12T03:00:00Z", "updatedAt": "2027-01-12T03:00:00Z" } }
```

- **Quy tắc nghiệp vụ:**
  1. `by-link` với link hiện tại ⇒ Backend ghi quyền cho người gọi rồi trả chuyến; sau đó gọi theo id được tới khi link đổi hoặc chuyến về `private`.
  2. `itinerary` chỉ có ngày, hoạt động đã xếp giờ, nơi; không có ghi chú, ngân sách hoạt động, nơi dự phòng, gợi ý chưa xếp giờ, gợi ý lưu trú, ăn uống. `itinerary = null` khi chuyến không còn lịch trình.
  3. `costEstimate` chỉ có tổng `{ totalVnd, isIncomplete }`; chi tiết theo nhóm, "chưa gồm" (`SharedCost` của bản trước): `[chưa có trên staging]`. Không phải khoản chi thật.
  4. Bản đồ, kỷ niệm, tên chuyến, ảnh bìa: `[chưa có trên staging]`. App vẽ bản đồ từ toạ độ của `place`.
  5. `copiedTripId` khác `null` ⇒ app đổi nút "Chép" thành "Mở bản đã chép" (AC-KP-64.2).
- **Lỗi:** `COMMUNITY_SHARED_TRIP_NOT_FOUND` 404 (không có, link đã đổi, chuyến về riêng tư, hoặc chặn nhau).
- **Staging:** có. `community-api.md` §2.6.

### 2.3 `POST /api/app/v1/community/shared-trips/{sharedTripId}/copies` — chép vào Chuyến đi của tôi

- **Mục đích:** tạo một chuyến của mình với lịch trình sao từ bài.
- **Phủ:** AC-KP-64.2 · R-08.5.
- **Màn gọi và luồng:** RD-10 nút "Chép" → app hỏi ngày đi, ngân sách (theo RD-31) → gọi; báo "Đã chép vào Chuyến đi của tôi"; app mở chuyến mới.
- **Auth:** Bearer. **Header:** `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `startDate` | `YYYY-MM-DD` | ✔ | Không trước hôm nay | thường | Người đăng bật `showDates` ⇒ app điền sẵn ngày gốc nếu chưa qua |
| body | `budgetVnd` | integer | ✔ | Như tạo chuyến ([trip.md](trip.md) §2.2) | thường | |
| body | `travelerCount` | integer | — | | thường | |

```json
{ "startDate": "2027-01-10", "budgetVnd": 8000000, "travelerCount": 2 }
```

- **Response `201`** (chép mới): `{ "tripId": "…", "isNew": true }` · **`200`** (đã chép trước): `{ "tripId": "…", "isNew": false }`.
- **Quy tắc nghiệp vụ:**
  1. Chuyến mới của người gọi, `private`, cùng điểm đến, số ngày, lịch trình; ngày thứ i của lịch gốc vào `startDate + i − 1`. Lịch trình mới đọc qua [itinerary.md](itinerary.md) như lịch tự tạo, `sourceOptionKind = valid`.
  2. Chỉ chép phần người xem thấy: ngày, hoạt động đã xếp giờ, nơi. **Không** sao: gợi ý chưa xếp giờ, gợi ý lưu trú, ăn uống, ghi chú, chi tiêu, kỷ niệm, ảnh bìa.
  3. Mỗi người chép một lần mỗi bài (R-08.5): lần hai trả `200`, `isNew = false`, bỏ qua thân request.
  4. Không chép được chuyến của chính mình: `422 COMMUNITY_COPY_OWN_TRIP`.
  5. Không trừ hạn mức AI.
  6. Bản 17/12 (CQ-E09: `startDate` = ngày mai, `travelerCount` = 1, không hỏi) lệch staging; theo staging app hỏi ngày đi và ngân sách trước khi chép.
- **Lỗi:** `COMMUNITY_SHARED_TRIP_NOT_FOUND` 404 · `COMMUNITY_COPY_NO_ITINERARY` 409 · `COMMUNITY_COPY_OWN_TRIP` 422 · `TRIP_START_DATE_IN_PAST`, `TRIP_VALIDATION_FAILED` 422 + `details.fieldErrors` · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng kết quả; hai thiết bị cùng chép: một bên `201`, bên kia `200`.
- **Staging:** có. `community-api.md` §2.9.

### 2.4 `POST /api/app/v1/planner/shared-trips/{sharedTripId}/plan-jobs` — nhờ AI chỉnh chuyến chia sẻ `[chưa có trên staging]`

- **Mục đích:** tạo một chuyến mới của mình và bắt đầu một lượt AI dựng ba phương án từ lịch của bài, theo số ngày, số người, ngân sách mới.
- **Phủ:** AC-KP-64.3, 64.4, 64.5 · R-08.6, R-03.1, R-00.3.
- **Màn gọi và luồng:** RD-10 nút "Nhờ AI chỉnh" → bảng đã chọn sẵn theo chuyến gốc → bấm gửi. Từ Trang chủ "Dùng lịch này" mở RD-10 kèm tấm chọn, chọn nhờ AI chỉnh thì cùng đường này.
- **Auth:** Bearer.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `dayCount` | integer | ✔ | 1–14 | thường | Số ngày mới; app điền sẵn số ngày gốc |
| body | `travelerCount` | integer | ✔ | ≥ 1 | thường | Số người |
| body | `budgetVnd` | integer \| null | — | ≥ 1; `null` = không đặt ngân sách | thường | Ngân sách cả chuyến; điền sẵn tổng chi phí gốc nếu chủ chuyến bật `showCost` |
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
  6. Lỗi, hết giờ: trả lượt như [plan.md](plan.md) §2.2; chuyến mới vẫn ở trạng thái "Chưa có lịch trình" để người dùng thử lại hoặc xoá.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `PLANNER_JOB_ALREADY_RUNNING` | 409 | Đang có lượt AI khác | Báo "AI đang lên lịch một chuyến khác. Bạn đợi một chút nhé" (AC-KP-64.4) |
| `PLANNER_QUOTA_EXCEEDED` | 429 | Hết lượt hôm nay. `details.resetsAt` | Báo giờ dùng lại; vẫn cho **chép** (§2.3) |
| `COMMUNITY_COPY_NO_ITINERARY` | 409 | Chuyến không còn lịch trình | Ẩn nút |
| `COMMUNITY_COPY_OWN_TRIP` | 422 | Chuyến của chính mình | Ẩn nút |
| `COMMUNITY_SHARED_TRIP_NOT_FOUND` | 404 | | |
| `COMMON_VALIDATION_FAILED` | 422 | `dayCount`, `travelerCount`, `budgetVnd`, `startDate` sai. `fieldErrors` | Hiện tại ô |
| `COMMON_IDEMPOTENCY_*` | | | |

- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng chuyến, cùng lượt, không trừ lượt hai lần.
- **Dữ liệu và quyền riêng tư:** gửi AI những gì: §3.5. Không gửi tên chủ chuyến, tên người dùng, ảnh, ghi chú.
- **Staging:** chưa có (`community-api.md` §1.2: cần `planner` nhận lịch gốc làm đầu vào). Đường dẫn đặt theo domain `planner` của staging.
- **CQ-E09:** Sang chốt 23/12/2026 theo staging (§6, README §1.7) · **Câu hỏi mở:** OQ-27.

## 3. Mô hình dữ liệu

### 3.1 `SharedTripSummary`

Theo staging: `SharedTrip` (§3.2) bỏ `itinerary` (`community-api.md` §3.5).

### 3.2 `SharedTrip`

Theo staging (`community-api.md` §3.4):

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | `sharedTripId` |
| `author` | `ProfileSummary` | — | | PII | [profile.md](profile.md) §3 |
| `isMine` | boolean | — | | thường | |
| `level` | enum | — | | thường | `link` · `public` (chủ chuyến thấy cả `private`) |
| `caption` | string | ✔ | Chưa viết | PII | |
| `destinations` | `{ id, name }[]` | — | | thường | Thứ tự chuyến đi |
| `dayCount`, `activityCount` | integer | — | | thường | |
| `travelerCount` | integer | ✔ | Chưa nhập | thường | |
| `startDate`, `endDate` | `YYYY-MM-DD` | ✔ | `showDates = false` | thường | |
| `costEstimate` | `{ totalVnd, isIncomplete }` | ✔ | `showCost = false` | thường | Chỉ tổng; không hiện 0 thay cho thiếu |
| `itinerary` | `SharedItinerary` | ✔ | Chuyến không còn lịch trình | PII | §3.3; không có ở `SharedTripSummary` |
| `stopCountsByType` | `{ type, count }[]` | — | | thường | "{n} Ăn uống", "{n} Điểm đến" (RD-10) |
| `likeCount`, `commentCount`, `saveCount` | integer | — | | thường | |
| `isLiked`, `isSaved` | boolean | — | | thường | |
| `copiedTripId` | UUIDv7 | ✔ | Chưa chép | thường | "Mở bản đã chép" |
| `publishedAt` | ISO UTC | ✔ | Chưa từng `public` | thường | |
| `updatedAt` | ISO UTC | — | | thường | |

`[chưa có trên staging]`, giữ làm đề xuất additive: `title`, `coverImage`, `tripEnded`, `map`, `memories`, chi phí chi tiết. Field `post`, `summary`, `visibleParts`, `copiedByMe` của bản trước bỏ để khớp staging.

### 3.3 `SharedItinerary`

`{ timezone, days: SharedDay[] }`. `SharedDay = { dayIndex, date, destinationId, isIntercityTravelDay, activities: SharedActivity[] }`; `SharedActivity = { date, startTime, endTime, place }` với `place` là `Place` của `place-api.md` §3.1 đã ký. `showDates = false` ⇒ mọi `date` là `null`; `showCost = false` ⇒ `place.price` là `null`.

### 3.4 `DroppedFromSource` (thêm vào `PlanOption`, [plan.md](plan.md) §3.2)

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `placeName` | string | — | | thường | Hoạt động của lịch gốc bị bỏ |
| `reason` | enum | — | | thường | `over_day_count` quá số ngày mới · `over_budget` vượt ngân sách · `no_place_data` nơi chưa có dữ liệu · `closed_on_date` nơi đóng cửa ngày đó · `conflict` trùng giờ không xếp được |

`PlanOption.droppedFromSource` là mảng, rỗng khi phương án không bỏ gì; chỉ có ở lượt từ chuyến chia sẻ.

### 3.5 Dữ liệu gửi nhà cung cấp AI — khai Data safety

| Gửi | Không gửi |
|---|---|
| Danh sách nơi và thứ tự, giờ, thời lượng của lịch gốc (lịch trình luôn có; ngày, giá theo `showDates`, `showCost`); `dayCount`, `travelerCount`, `budgetVnd`, ngày đi | Tên chủ chuyến, tên người dùng, ảnh, ghi chú, chi tiêu thật, thành viên, vị trí thiết bị |

Dữ liệu này nằm trong mục "dữ liệu chuyến" đã khai ở GĐ1; thêm một nguồn (lịch của người khác). Nhà cung cấp AI có giữ nội dung gửi không: `[chờ xác nhận — OQ-27]`.

### Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `level` | Như [share.md](share.md) Enum | R-08.7 |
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

Mã chung: README §1.3. `COMMUNITY_*`: `community-api.md` §4 đã ký. `PLANNER_JOB_ALREADY_RUNNING`, `PLANNER_QUOTA_EXCEEDED`: [plan.md](plan.md) §4.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `COMMUNITY_SHARED_TRIP_NOT_FOUND` | 404 | Không tìm thấy chuyến đi được chia sẻ. | Shared trip not found. | Đóng RD-10 |
| `COMMUNITY_COPY_NO_ITINERARY` | 409 | Chuyến này chưa có lịch trình để chép. | This trip has no itinerary to copy. | Ẩn nút chép |
| `COMMUNITY_COPY_OWN_TRIP` | 422 | Đây là chuyến của bạn. | This is your own trip. | Mở chuyến của mình |

Các mã `SHARED_TRIP_ITINERARY_HIDDEN`, `SHARED_TRIP_OWN` của bản trước bỏ để khớp staging.

## 5. Mock

Bearer `mock:user-a`, `mock:quota-empty`, `mock:running` (đang có lượt AI khác).

| Đầu vào | Kết quả |
|---|---|
| §2.1 | 3 chuyến |
| §2.2 bài bật `showDates` và `showCost` | `SharedTrip` đủ: có ngày, có `costEstimate` |
| §2.2 bài tắt `showDates` | `startDate`, `endDate`, mọi `date` là `null` |
| §2.2 bài tắt `showCost` | `costEstimate` và mọi `place.price` là `null` |
| §2.3 lần đầu | `201`, `isNew = true` |
| §2.3 lần hai | `200`, `isNew = false`, cùng `tripId` |
| §2.3 chuyến của chính mình | `422 COMMUNITY_COPY_OWN_TRIP` |
| §2.4 hợp lệ | `202`, chuyến mới và `job.source.kind = shared_trip`; 5 giây sau [plan.md](plan.md) §2.4 trả 3 phương án, một phương án có `droppedFromSource` |
| §2.4 `mock:running` | `409 PLANNER_JOB_ALREADY_RUNNING`, không tạo chuyến |
| §2.4 `mock:quota-empty` | `429 PLANNER_QUOTA_EXCEEDED`, không tạo chuyến |
| §2.4 `dayCount = 20` | `422`, fieldError `dayCount` |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.2-draft | 22/12/2026 | Khớp backend staging (Sang chốt 22/12/2026): danh sách dùng `/community/feed`, `…/profiles/{id}/shared-trips`, `…/places/{id}/shared-trips`; xem `/community/shared-trips/{id}` và `by-link/{linkToken}`; chép `/community/shared-trips/{id}/copies` hỏi `startDate`, `budgetVnd`, trả `isNew`; `SharedTrip` theo staging; phần cho xem theo `showDates`, `showCost`; phân trang offset; mã lỗi `COMMUNITY_*`. Nhờ AI chỉnh (§2.4), bản đồ, kỷ niệm, chi phí chi tiết, lọc `dayCount` ghi `[chưa có trên staging]` | Không. Theo `community-api.md` v0.1.3 đã ký |
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm E phần 3: danh sách chuyến chia sẻ, xem theo phần cho xem, chép, nhờ AI chỉnh. Nguồn: PRD v0.8 FR-KP-64. Chờ duyệt | Chưa. Endpoint mới, gọi AI; thêm `PlanJob.source`, `PlanOption.droppedFromSource` vào plan.md (additive) |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-E02 | Thứ tự danh sách chuyến chia sẻ | §2.1 | **Đã chốt 17/12/2026:** Nhiều lượt thích rồi mới trước |
| CQ-E08 | Ngày lịch của chuyến chưa kết thúc có được lộ cho người lạ không (AC-CD-48.4 ghi "nhắc ngày đi") | §1.2, §2.2 | **Sang chốt 23/12/2026: theo staging** (README §1.7): ngày đi theo công tắc `showDates`. Bản 17/12: luôn hiện ngày đi (khác đề xuất giấu ngày) |
| CQ-E09 | Số người và ngày đi của chuyến chép; chủ chuyến có nhận thông báo khi có người chép không | §2.3 | **Sang chốt 23/12/2026: theo staging** (README §1.7): staging hỏi `startDate`, `budgetVnd` khi chép. Bản 17/12: 1 người, ngày mai; không thông báo |
| OQ-27 | Nhà cung cấp AI có giữ nội dung gửi không | §3.5 | Mở, chờ ADR-E03 |
