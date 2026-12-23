---
version: v0.1-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-KP-67 · R-11.3, R-11.4 · AC-QT-83.2, 83.4, 83.5 · BR-01
calls_ai: no
---
# event.md — Sự kiện (nhóm E, phần 8)

> Contract giữa app Android và Backend cho **sự kiện** do quản trị đăng (lễ hội, biểu diễn, triển lãm…): danh sách theo thời gian, trang một sự kiện, tham gia, ai tham gia, thêm vào chuyến đúng ngày diễn ra. Màn: RD-25, RD-04f, 04g, lớp Sự kiện của RD-02.
> Quản trị **tạo, sửa, ẩn** sự kiện ở web quản trị (AD-07, FR-QT-83), ngoài file này. Người dùng chỉ **đọc, tham gia, lưu** và **thêm vào chuyến**. Lưu: [saved.md](saved.md). Bản đồ: [discover-map.md](discover-map.md). Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Contract này không gọi AI.**

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-KP-67 | Sự kiện | Danh sách (§2.1); chi tiết (§2.2); tham gia, huỷ (§2.3); ai tham gia (§2.4); chuyến thêm được (§2.5); thêm vào chuyến ([itinerary.md](itinerary.md) §2.3, `eventId`); lưu ([saved.md](saved.md)) | Nhãn trạng thái, sắp xếp trong ngày, hiện lịch, bản đồ nhỏ, nút Check-in (mở [checkin.md](checkin.md)) |

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** domain `event` (`/api/app/v1/event/…`). Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2.
- **Dữ liệu sự kiện do quản trị nhập** (R-14.7): lưu là hiện trong app ngay, không duyệt lần hai (AC-QT-83.3). Muốn bỏ thì **ẩn**, không xoá (AC-QT-83.4).
- **Năm kiểu lịch** (`schedule.type`, AC-QT-83.2): `unannounced` chưa công bố · `single_day` một ngày · `date_range` từ ngày đến ngày · `weekly` hằng tuần theo thứ · `monthly_lunar` hằng tháng theo ngày âm lịch.
- **Backend tính ngày dương** (AC-KP-67.3): với `weekly` và `monthly_lunar`, Backend tính sẵn `upcomingDates[]` (ngày dương lịch, giờ Việt Nam, 90 ngày tới) để app **không** phải đổi âm sang dương. `[Sang chốt 17/12/2026 — CQ-E18]` (PRD ghi "app đổi", ở đây giao cho Backend để một nơi duy nhất sở hữu phép đổi).
- **Trạng thái** (`status`) do Backend tính từ lịch và giờ hiện tại: `ongoing` đang diễn ra · `upcoming` sắp tới (còn ít nhất một ngày diễn ra) · `unscheduled` chưa rõ ngày · `ended` đã kết thúc. App hiện nhãn "Đang diễn ra", "Tối nay", "Còn n ngày", "Chưa rõ ngày" theo `status` và `nextDate` (AC-KP-67.1).
- **Thiếu ≠ 0** (BR-01): ngày, giờ, phí chưa rõ thì `null` và app hiện "chưa xác định", "Giờ chưa xác định", "Vé chưa xác định". Phí **miễn phí** là một giá trị riêng (`free`), không phải `0` thay cho không biết.
- **Sự kiện kết thúc** (AC-QT-83.5): quá ngày kết thúc thì **rời** danh sách chung và bản đồ; người đã tham gia vẫn thấy ở tab "Đã kết thúc" (`joinedByMe=true`, `status=ended`).
- **Ẩn bởi quản trị:** biến khỏi danh sách, bản đồ, tìm kiếm; trang chi tiết `404 EVENT_NOT_FOUND`; **hoạt động đã thêm vào chuyến giữ nguyên** (AC-KP-67.4), vì hoạt động giữ bản chụp tên, nơi tổ chức, giờ khi thêm.
- **Đổi lịch:** quản trị đổi ngày hoặc giờ thì mọi người **đã tham gia** nhận thông báo `event.changed` ([notification.md](notification.md) §1.4) (AC-KP-67.4). Hoạt động đã thêm vào chuyến **không tự đổi giờ** (nguyên tắc "không tự đổi lịch trình"); thông báo báo người dùng tự xem lại.

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Sự kiện (`Event`) | Một hoạt động có tên, nơi tổ chức, lịch và phí do quản trị đăng |
| Loại (`kind`) | Nhãn từ danh mục do quản trị đặt: Biểu diễn, Lễ hội, Ngắm cảnh, Ẩm thực, Âm nhạc, Triển lãm, … |
| Lần diễn ra | Một ngày dương lịch cụ thể mà sự kiện diễn ra |
| Tham gia | Người dùng báo mình sẽ đi; không phải đặt vé |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Danh sách sự kiện | RD-04f, lớp Sự kiện RD-02 | §2.1 |
| Mở sự kiện | RD-25 | §2.2, §2.4 |
| Tham gia, huỷ | RD-25 | §2.3; app báo "Đã tham gia. Xem ở Đã lưu" hoặc "Đã huỷ tham gia" |
| Thêm vào chuyến | RD-04g | §2.5 → [itinerary.md](itinerary.md) §2.3 |
| Check-in tại sự kiện | RD-25 nút Check-in | [checkin.md](checkin.md) §2.1 (nơi tổ chức) |

## 2. Endpoint

### 2.1 `GET /api/app/v1/event/events` — danh sách sự kiện

- **Mục đích:** hiện sự kiện theo thời gian.
- **Phủ:** AC-KP-67.1.
- **Màn gọi và luồng:** RD-04f; lớp Sự kiện của bản đồ lấy theo vùng ở [discover-map.md](discover-map.md), không dùng endpoint này.
- **Auth:** Bearer.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Mô tả |
|---|---|---|---|---|---|
| query | `destinationId` | UUIDv7 | — | Điểm đến | Vắng = mọi điểm đến |
| query | `status` | enum | — | `ongoing` · `upcoming` · `unscheduled` · `ended`; vắng = `ongoing` và `upcoming` | |
| query | `on` | `YYYY-MM-DD` | — | | Sự kiện diễn ra đúng ngày đó |
| query | `kind` | string | — | Loại | |
| query | `joinedByMe` | boolean | — | | `true` = chỉ sự kiện mình đã tham gia (kể cả `ended`) |
| query | `limit` | integer | — | 1–50, mặc định 20 | |
| query | `offset` | integer | — | ≥ 0, mặc định 0 (README §1.5) | |

- **Response `200`:** `EventBrief[]` (§3.2) và `pagination {limit, offset, total}` (README §1.5). Thứ tự: đang diễn ra, rồi sắp tới theo `nextDate` gần trước; chưa rõ ngày cuối.

```json
{ "success": true, "data": [
  { "id": "01900000-0000-7000-8000-0000000c2001", "name": "Cầu Rồng phun lửa, phun nước", "kind": "Biểu diễn",
    "destination": { "id": "01900000-0000-7000-8000-0000000a0001", "name": "Đà Nẵng" }, "venueName": "Cầu Rồng",
    "coverImage": { "mediaId": "01900000-0000-7000-8000-0000000e0701", "url": "https://cdn.example.test/afp/event/e0701.jpg", "thumbUrl": "https://cdn.example.test/afp/event/e0701_t.jpg", "width": 1200, "height": 800 },
    "status": "upcoming", "nextDate": "2027-01-09", "startTime": "21:00", "endTime": "21:15", "allDay": false,
    "fee": { "status": "free", "amountVnd": null }, "participantCount": 128, "joinedByMe": false, "savedByMe": false } ],
  "pagination": { "limit": 20, "offset": 0, "total": 1 } }
```

- **Quy tắc nghiệp vụ:** sự kiện ẩn không có. `on` với sự kiện `weekly`, `monthly_lunar` dựa vào `upcomingDates`. Danh sách rỗng thì app hiện "Chưa có sự kiện nào".
- **Lỗi:** `COMMON_VALIDATION_FAILED` 422.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có sự kiện, quản trị, tham gia. Cần CR (PRD: "Cần CR").

### 2.2 `GET /api/app/v1/event/events/{eventId}` — chi tiết sự kiện

- **Phủ:** AC-KP-67.1, 67.3.
- **Màn gọi và luồng:** RD-25.
- **Auth:** Bearer.
- **Response `200`:** `Event` (§3.1).

```json
{ "success": true, "data": {
  "brief": { "id": "01900000-0000-7000-8000-0000000c2002", "name": "Đêm rằm phố cổ", "kind": "Lễ hội",
             "destination": { "id": "01900000-0000-7000-8000-0000000a0002", "name": "Hội An" }, "venueName": "Phố cổ Hội An",
             "coverImage": null, "status": "upcoming", "nextDate": "2027-01-21", "startTime": "18:00", "endTime": "21:30", "allDay": false,
             "fee": { "status": "unknown", "amountVnd": null }, "participantCount": 76, "joinedByMe": true, "savedByMe": false },
  "summary": "Phố cổ tắt bớt đèn điện, thắp đèn lồng và thả hoa đăng trên sông Hoài.",
  "description": "Khu phố cổ chỉ dành cho người đi bộ. Hoa đăng bán dọc bờ sông, giá tuỳ nơi.",
  "tip": "Đẹp nhất sau 19:00, khi phố tắt bớt đèn điện",
  "photos": [], "organizerUrl": "https://example.test/hoian",
  "venue": { "placeId": null, "name": "Phố cổ Hội An", "address": "Phố cổ, Hội An", "coordinates": { "lat": 15.8794, "lng": 108.3350 } },
  "schedule": { "type": "monthly_lunar", "lunarDay": 14, "label": "Tối 14 âm lịch", "date": null, "from": null, "to": null, "weekdays": null },
  "upcomingDates": ["2027-01-21", "2027-02-19"], "updatedAt": "2026-12-10T03:00:00Z" } }
```

- **Quy tắc nghiệp vụ:** `photos` ≥ 1 do quản trị bắt buộc (AC-QT-83.2); mảng rỗng ở ví dụ chỉ là minh hoạ lỗi dữ liệu, app hiện ô biểu tượng. `schedule.label` là câu hiển thị Backend ghép (vd "Thứ bảy và chủ nhật hằng tuần", "Tối 14 âm lịch"). `coordinates` có thể `null` (chưa định vị): sự kiện không lên bản đồ (AC-KP-66.3 chỉ ghim đúng nơi tổ chức khi có toạ độ).
- **Lỗi:** `EVENT_NOT_FOUND` 404.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Khác GĐ1:** **endpoint mới**.
- **Đã chốt 17/12/2026:** CQ-E18.

### 2.3 `PUT`, `DELETE /api/app/v1/event/events/{eventId}/participation` — tham gia, huỷ tham gia

- **Mục đích:** báo mình sẽ đi, hoặc huỷ.
- **Phủ:** FR-KP-67.
- **Màn gọi và luồng:** RD-25 nút Tham gia; app báo "Đã tham gia. Xem ở Đã lưu" và "Đã huỷ tham gia" kèm Hoàn tác.
- **Auth:** Bearer.
- **Response `200`:** `{ "joinedByMe": true, "participantCount": 129 }`.
- **Quy tắc nghiệp vụ:**
  1. PUT hai lần, DELETE hai lần đều `200` (idempotent).
  2. Tham gia **tự thêm sự kiện vào Đã lưu** (`kind = event`, [saved.md](saved.md) §2.1), theo thông báo "Xem ở Đã lưu" ở mockup; huỷ tham gia **không** bỏ lưu `[Sang chốt 17/12/2026 — CQ-E18]`.
  3. Sự kiện `ended`: `409 EVENT_ENDED`.
  4. Tham gia không đặt vé, không giữ chỗ; chỉ để hiện "ai tham gia" và để nhận thông báo đổi lịch.
- **Lỗi:** `EVENT_NOT_FOUND` 404 · `EVENT_ENDED` 409.
- **Dữ liệu và quyền riêng tư:** việc ai tham gia sự kiện nào là dữ liệu cá nhân; chỉ hiện theo §2.4.
- **Khác GĐ1:** **endpoint mới**.

### 2.4 `GET /api/app/v1/event/events/{eventId}/participants` — ai tham gia

- **Phủ:** FR-KP-67.
- **Màn gọi và luồng:** RD-25 mục "Ai tham gia", bấm mở danh sách.
- **Auth:** Bearer.
- **Request:** query `limit` (1–50, mặc định 20), `offset`.
- **Response `200`:** `{ "total": 128, "people": ProfileCard[] }` (người mình theo dõi trước, rồi tới người khác), `pagination {limit, offset, total}` (README §1.5). Hai số khác nhau: `total` là mọi người tham gia, kể cả người không hiện tên; `pagination.total` là số dòng `people` tải được.
- **Quy tắc nghiệp vụ:** `total` đếm mọi người tham gia (trừ người đã chặn nhau). `people` chỉ gồm người mình **theo dõi** và người có hồ sơ `public` (hồ sơ `private` mà mình không theo dõi chỉ được đếm trong `total`, không hiện tên) `[Sang chốt 17/12/2026 — CQ-E18]`. Chính mình đứng đầu nếu đã tham gia. Chưa ai tham gia: `total = 0`, app hiện "Chưa có ai. Bạn có thể là người đầu tiên."
- **Lỗi:** `EVENT_NOT_FOUND` 404.
- **Khác GĐ1:** **endpoint mới**.

### 2.5 `GET /api/app/v1/event/events/{eventId}/addable-trips` — chuyến thêm được

- **Phủ:** AC-KP-67.2.
- **Màn gọi và luồng:** RD-04g (chọn chuyến để thêm).
- **Auth:** Bearer.
- **Response `200`:** danh sách chuyến mình là `owner` hoặc `editor`, chưa kết thúc, **có ngày trùng một lần diễn ra** của sự kiện:

```json
{ "success": true, "data": [
  { "tripId": "01900000-0000-7000-8000-0000000b0001", "title": "Hội An cuối tuần", "matchingDates": ["2027-01-21"], "needsDatePick": false } ],
  "meta": { "eventDateKnown": true } }
```

- **Quy tắc nghiệp vụ:**
  1. `matchingDates` là các ngày vừa nằm trong chuyến vừa là lần diễn ra; chỉ chuyến có ít nhất một ngày trùng mới hiện (AC-KP-67.2). `needsDatePick = false` khi chỉ có một ngày trùng, app tự chọn; nhiều ngày trùng thì người dùng chọn.
  2. Sự kiện **chưa rõ ngày** (`unscheduled`): `meta.eventDateKnown = false`, trả mọi chuyến mình sửa được, chưa kết thúc, `needsDatePick = true`, `matchingDates = []`; người dùng **tự chọn ngày** trong chuyến (AC-KP-67.2).
  3. Điểm đến của chuyến không buộc phải trùng; app báo trước nếu xa (như [place.md](place.md) §2.4 `farFromPlace`, `[Sang chốt 17/12/2026 — CQ-E18]`).
  4. **Thêm** thật là [itinerary.md](itinerary.md) §2.3 với `eventId` (thêm field, xem "Sửa kèm" ở README §3); hoạt động mới có `source = event`, lưu bản chụp tên, nơi tổ chức, toạ độ, giờ và phí (nếu biết).
- **Lỗi:** `EVENT_NOT_FOUND` 404 · `EVENT_ENDED` 409.
- **Khác GĐ1:** **endpoint mới**.

## 3. Mô hình dữ liệu

### 3.1 `Event`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `brief` | `EventBrief` | — | | thường | §3.2 |
| `summary` | string | — | | thường | Một dòng giới thiệu |
| `description` | string | ✔ | Chưa viết | thường | Có xuống dòng |
| `tip` | string | ✔ | Chưa có | thường | Lưu ý ngắn |
| `photos` | `MediaRef[]` | — | | thường | Quản trị bắt buộc ≥ 1; tối đa 10 |
| `organizerUrl` | string | ✔ | Không có | thường | Chỉ `https` (AC-QT-83.2); app mở trình duyệt |
| `venue` | `{ placeId, name, address, coordinates }` | — | | thường | `placeId`, `address`, `coordinates` có thể `null` |
| `schedule` | `EventSchedule` | — | | thường | §3.3 |
| `upcomingDates` | `YYYY-MM-DD[]` | — | Rỗng khi `unannounced` hoặc đã kết thúc | thường | Ngày dương lịch, 90 ngày tới, tối đa 40 ngày |
| `updatedAt` | ISO UTC | — | | thường | |

### 3.2 `EventBrief`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | |
| `name` | string | — | | thường | |
| `kind` | string | — | | thường | Loại từ danh mục |
| `destination` | `{ id, name }` | — | | thường | |
| `venueName` | string | — | | thường | |
| `coverImage` | `MediaRef` | ✔ | Lỗi dữ liệu | thường | Ảnh đầu |
| `status` | enum | — | | thường | `ongoing` · `upcoming` · `unscheduled` · `ended` |
| `nextDate` | `YYYY-MM-DD` | ✔ | `unscheduled`, hoặc `ended` | thường | Lần diễn ra gần nhất (hôm nay nếu đang diễn ra và buổi hôm nay còn) |
| `startTime`, `endTime` | `HH:mm` | ✔ | Giờ chưa xác định | thường | Giờ địa phương |
| `allDay` | boolean | — | | thường | `true` = "Cả ngày" |
| `fee` | `{ status, amountVnd }` | — | | thường | `status` ∈ `free` miễn phí · `paid` có phí (kèm `amountVnd`) · `unknown` chưa rõ (`amountVnd = null`) |
| `participantCount` | integer | — | | thường | |
| `joinedByMe`, `savedByMe` | boolean | — | | thường | |

### 3.3 `EventSchedule`

| Field | Kiểu | Null | Nghĩa của null | Mô tả |
|---|---|---|---|---|
| `type` | enum | — | | `unannounced` · `single_day` · `date_range` · `weekly` · `monthly_lunar` |
| `date` | `YYYY-MM-DD` | ✔ | Khác `single_day` | |
| `from`, `to` | `YYYY-MM-DD` | ✔ | Khác `date_range` | |
| `weekdays` | integer[] | ✔ | Khác `weekly` | 1 (thứ Hai) đến 7 (Chủ nhật), ISO 8601 |
| `lunarDay` | integer | ✔ | Khác `monthly_lunar` | 1–30 |
| `label` | string | — | | Câu hiển thị do Backend ghép |

### 3.4 Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `EventBrief.status` | Như §3.2 | AC-KP-67.1 |
| `EventSchedule.type` | Như §3.3 | AC-QT-83.2 |
| `fee.status` | `free` · `paid` · `unknown` | AC-QT-83.2 |

App gặp giá trị lạ: README §1.1; `kind` lạ vẫn hiện nguyên chữ.

### 3.5 Lỗi theo trường và lưu trữ

Không có endpoint ghi dữ liệu người dùng nhập. Người tham gia: cặp (người, sự kiện), PII; xoá khi xoá tài khoản; không ghi log.

## 4. Mã lỗi

Mã chung: README §1.3.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `EVENT_NOT_FOUND` | 404 | Sự kiện này không còn. | This event is no longer available. | Quay lại danh sách |
| `EVENT_ENDED` | 409 | Sự kiện này đã kết thúc. | This event has ended. | Ẩn nút |

## 5. Mock

Bearer `mock:user-a`.

| Đầu vào | Kết quả |
|---|---|
| §2.1 | 4 sự kiện: một `ongoing` (triển lãm), hai `upcoming`, một `unscheduled` |
| §2.2 sự kiện `monthly_lunar` | `upcomingDates` có 2 ngày dương |
| §2.2 sự kiện `unannounced` | `nextDate = null`, `startTime = null`, `fee.status = unknown` |
| §2.3 PUT rồi DELETE | `participantCount` +1 rồi −1; PUT tự có ở [saved.md](saved.md) §2.3 |
| §2.3 sự kiện đã kết thúc | `409 EVENT_ENDED` |
| §2.4 | `total = 3`, `people` 2 người mình theo dõi |
| §2.5 sự kiện có ngày | 1 chuyến trùng ngày |
| §2.5 sự kiện chưa rõ ngày | Mọi chuyến sửa được, `needsDatePick = true` |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm E phần 8: danh sách, chi tiết, tham gia, ai tham gia, chuyến thêm được. Nguồn: PRD v0.8 FR-KP-67, FR-QT-83. Chờ duyệt | Chưa. Endpoint mới; thêm `eventId` vào [itinerary.md](itinerary.md) §2.3, `source = event` |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-E18 | Ai đổi âm sang dương (Backend, khác PRD "app đổi"); tham gia tự lưu; người hồ sơ riêng tư tham gia chỉ được đếm; chuyến xa điểm đến sự kiện vẫn thêm được | §1.2, §2.3, §2.4, §2.5 | **Đã chốt 17/12/2026:** Như ghi |
