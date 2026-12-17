---
version: v0.1-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-KP-59 · FR-KP-67 (lưu sự kiện) · AC-KP-59.1 → 59.3
calls_ai: no
---
# saved.md — Đã lưu (nhóm E, phần 7)

> Contract giữa app Android và Backend cho **mục Đã lưu**: lưu một nơi kèm ghi chú, lưu một bài check-in, lưu một lịch trình của người khác, lưu một sự kiện; xem danh sách Đã lưu ở trang cá nhân. Màn: RD-06h, RD-36m, 36n, RD-02.
> Một nơi hay một bài đã lưu chỉ là **tham chiếu** tới nội dung gốc, không sao chép. Nơi: [place.md](place.md). Bài và lịch trình chia sẻ: [feed.md](feed.md), [shared-trip.md](shared-trip.md). Sự kiện: [event.md](event.md). Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Contract này không gọi AI.**

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-KP-59 | Đã lưu | Lưu hoặc sửa ghi chú (§2.1); bỏ lưu (§2.2); danh sách (§2.3) | Biểu tượng lưu, bảng nhập ghi chú, thanh "Đã bỏ lưu" kèm Hoàn tác |
| FR-KP-67 | Lưu sự kiện | Cùng §2.1 với `kind = event` | Nút lưu ở trang sự kiện |

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** domain `saved` (`/api/app/v1/saved/…`). Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2.
- **Bốn loại có thể lưu** (`kind`): `place` nơi · `post` bài check-in · `trip_post` bài lịch trình chia sẻ của người khác · `event` sự kiện. `trip_post` và `post` cùng là `Post` ở [feed.md](feed.md) và dùng chung mã bài; tách `kind` để app chia hai mục "Bài" và "Lịch trình" (AC-KP-59 mô tả lưu lịch trình riêng). Backend kiểm `kind` khớp loại bài: sai thì `422 SAVED_KIND_MISMATCH`.
- **Ghi chú** chỉ có với `place` (AC-KP-59.1, RD-36n): tối đa 300 ký tự, nhập lúc lưu và sửa sau được. Các loại khác `note = null`.
- **Lưu là upsert theo (người, loại, mã):** lưu lần hai không tạo bản trùng, chỉ cập nhật ghi chú.
- **Nội dung gốc biến mất thì mục Đã lưu cũng không hiện** (AC-KP-59.3): bài bị gỡ hoặc ẩn bởi quản trị, bài chuyển `private`, tác giả chặn mình hoặc mình chặn tác giả, sự kiện đã rời app, nơi đã xoá. Backend **bỏ mục đó khỏi danh sách** nhưng giữ bản ghi; nội dung hiện lại (vd bỏ chặn) thì mục hiện lại. Danh sách và `total` đều không tính mục ẩn.
- **Ẩn bài** ([safety.md](safety.md) §2.1) không bỏ lưu; bài đã ẩn vẫn nằm trong Đã lưu của mình vì chính mình đã chọn lưu `[Sang chốt 17/12/2026 — CQ-E17]`.
- **Giới hạn:** tối đa 1.000 mục mỗi người `[Sang chốt 17/12/2026 — CQ-E17]`.

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Mục đã lưu (`SavedItem`) | Một tham chiếu tới nơi, bài, lịch trình hoặc sự kiện mình đã lưu |
| Ghi chú lúc lưu | Dòng chữ mình ghi kèm khi lưu một nơi |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Lưu một nơi | RD-06h | Nhập ghi chú (tuỳ chọn) → §2.1 |
| Lưu bài, lịch trình, sự kiện | Thẻ bài, RD-10, RD-25 | §2.1 |
| Bỏ lưu | Mọi nơi có biểu tượng lưu | §2.2; Hoàn tác = §2.1 |
| Xem Đã lưu | RD-36m | §2.3 theo `kind` |
| Sửa ghi chú | RD-36n | §2.1 (cùng nơi, `note` mới) |

## 2. Endpoint

### 2.1 `PUT /api/app/v1/saved/{kind}/{targetId}` — lưu hoặc sửa ghi chú

- **Mục đích:** lưu một mục, hoặc sửa ghi chú của mục đã lưu.
- **Phủ:** AC-KP-59.1.
- **Màn gọi và luồng:** RD-06h (lưu nơi), thẻ bài, RD-10, RD-25; RD-36n (sửa ghi chú).
- **Auth:** Bearer. **Header:** `Authorization`; `Idempotency-Key` không bắt buộc (PUT idempotent).
- **Request:** đường dẫn `kind` ∈ `place` · `post` · `trip_post` · `event`; `targetId` UUIDv7. Thân:

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `note` | string \| null | — | ≤ 300 ký tự; chỉ `kind = place`; `null` hoặc vắng = không ghi chú (khi đã có ghi chú, vắng giữ nguyên, `null` xoá) | PII | |

```json
{ "note": "Quán này hợp ăn sáng, nhớ đến trước 8 giờ." }
```

- **Response `200`** (đã có) hoặc **`201`** (mới): `SavedItem` (§3.1).

```json
{ "success": true, "data": {
  "kind": "place", "targetId": "01900000-0000-7000-8000-0000000e0101", "note": "Quán này hợp ăn sáng, nhớ đến trước 8 giờ.", "savedAt": "2027-01-09T02:00:00Z",
  "place": { "placeId": "01900000-0000-7000-8000-0000000e0101", "name": "Quán Bà Dưỡng", "type": "dining", "destinationName": "Đà Nẵng", "distanceMeters": null, "rating": 4.4, "coverImage": null },
  "post": null, "event": null } }
```

- **Quy tắc nghiệp vụ:** đối tượng không có hoặc không thấy được (đã chặn nhau, bài `private` của người khác, bài bị gỡ): `404` đúng mã của loại. `note` với loại không phải `place`: `422 SAVED_NOTE_NOT_ALLOWED`. Không cho lưu bài **của chính mình** ở `post`, `trip_post` (đã có "Bài của tôi"): `422 SAVED_OWN_CONTENT` `[Sang chốt 17/12/2026 — CQ-E17]`.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `PLACE_NOT_FOUND`, `FEED_POST_NOT_FOUND`, `EVENT_NOT_FOUND` | 404 | Theo `kind` | Báo "Nội dung này không còn" |
| `SAVED_KIND_MISMATCH` | 422 | `kind` không khớp loại thật (vd `post` mà là bài chuyến) | Gọi lại với `kind` đúng |
| `SAVED_NOTE_NOT_ALLOWED` | 422 | `note` với loại khác `place` | Ẩn ô ghi chú |
| `SAVED_NOTE_INVALID` | 422 | `note` quá dài, toàn khoảng trắng. `fieldErrors` | Hiện tại ô |
| `SAVED_OWN_CONTENT` | 422 | Lưu bài của mình | Ẩn nút |
| `SAVED_LIMIT_REACHED` | 422 | Quá 1.000 mục | Mời bỏ bớt |

- **Gọi lại và đồng thời:** idempotent theo (người, loại, mã); `savedAt` giữ lần lưu đầu.
- **Dữ liệu và quyền riêng tư:** `note` là PII, không ghi log. Danh sách Đã lưu là dữ liệu riêng; người khác không thấy, tác giả bài không biết bài của mình được lưu (không có "số lượt lưu" lộ ra) `[Sang chốt 17/12/2026 — CQ-E17]`.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có.
- **Đã chốt 17/12/2026:** CQ-E17.

### 2.2 `DELETE /api/app/v1/saved/{kind}/{targetId}` — bỏ lưu

- **Phủ:** AC-KP-59.2.
- **Màn gọi và luồng:** mọi nơi có biểu tượng lưu; app báo "Đã bỏ lưu" kèm Hoàn tác (gọi lại §2.1, giữ `note` cũ do app nhớ).
- **Auth:** Bearer.
- **Response `204`.**
- **Quy tắc nghiệp vụ:** chưa lưu hoặc đã bỏ: vẫn `204` (idempotent). Bỏ lưu xoá cả ghi chú. Đối tượng đã không còn: vẫn bỏ được.
- **Lỗi:** `COMMON_VALIDATION_FAILED` 422 (`kind` lạ).
- **Khác GĐ1:** **endpoint mới**.

### 2.3 `GET /api/app/v1/saved` — danh sách Đã lưu

- **Mục đích:** hiện các mục đã lưu.
- **Phủ:** AC-KP-59.1, 59.3.
- **Màn gọi và luồng:** RD-36m (mục Đã lưu ở trang cá nhân), RD-36n.
- **Auth:** Bearer.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Mô tả |
|---|---|---|---|---|---|
| query | `kind` | enum | — | `place` · `post` · `trip_post` · `event`; vắng = mọi loại | Tab đang chọn |
| query | `destinationId` | UUIDv7 | — | Chỉ cho `place` | Lọc theo điểm đến |
| query | `limit` | integer | — | 1–50, mặc định 20 | |
| query | `cursor` | string | — | | |

- **Response `200`:** `SavedItem[]`, mới lưu trước, `page`.
- **Quy tắc nghiệp vụ:** bỏ mục có nội dung gốc không còn hiện (§1.2); một trang có thể ít hơn `limit` mà `hasMore = true`, app cứ gọi tiếp. Ghi chú trả đủ.
- **Lỗi:** `COMMON_VALIDATION_FAILED` 422.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Khác GĐ1:** **endpoint mới**.

## 3. Mô hình dữ liệu

### 3.1 `SavedItem`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `kind` | enum | — | | thường | `place` · `post` · `trip_post` · `event` |
| `targetId` | UUIDv7 | — | | thường | Mã nơi, bài hoặc sự kiện |
| `note` | string | ✔ | Không ghi chú, hoặc loại khác `place` | PII | ≤ 300 ký tự |
| `savedAt` | ISO UTC | — | | thường | |
| `place` | `PlaceBrief` | ✔ | `kind` khác `place` | thường | [place.md](place.md) §3.3 |
| `post` | `Post` | ✔ | `kind` là `place` hoặc `event` | PII | [feed.md](feed.md) §3.1 (kể cả `trip_post`, có `sharedTrip`) |
| `event` | `EventBrief` | ✔ | `kind` khác `event` | thường | [event.md](event.md) §3.2 |

Đúng một trong ba field `place`, `post`, `event` khác `null`.

### 3.2 Enum và lỗi theo trường

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `SavedItem.kind` | Như §3.1 | AC-KP-59 |

App gặp `kind` lạ: bỏ mục đó, không báo lỗi (README §1.1). Trường lỗi §2.1: `note`.

### 3.3 Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Mục đã lưu và ghi chú | PII | Cơ sở dữ liệu Backend | Tới khi bỏ lưu | Xoá |

## 4. Mã lỗi

Mã chung: README §1.3. `PLACE_NOT_FOUND`: [place.md](place.md) §4. `FEED_POST_NOT_FOUND`: [feed.md](feed.md) §4. `EVENT_NOT_FOUND`: [event.md](event.md) §4.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `SAVED_KIND_MISMATCH` | 422 | Không lưu được mục này. Bạn thử lại nhé. | We couldn't save this item. | Gọi lại đúng `kind` |
| `SAVED_NOTE_NOT_ALLOWED` | 422 | Chỉ ghi chú được cho địa điểm. | Notes are only for places. | Ẩn ô |
| `SAVED_NOTE_INVALID` | 422 | Ghi chú tối đa 300 ký tự. | Notes can be up to 300 characters. | Hiện tại ô |
| `SAVED_OWN_CONTENT` | 422 | Đây là bài của bạn. | This is your own post. | Ẩn nút |
| `SAVED_LIMIT_REACHED` | 422 | Danh sách Đã lưu đã đầy. Bạn bỏ bớt rồi lưu tiếp nhé. | Your saved list is full. | Mở Đã lưu |

## 5. Mock

Bearer `mock:user-a`.

| Đầu vào | Kết quả |
|---|---|
| §2.1 `place`, `note` | `201`, hiện ở §2.3 `kind=place` |
| §2.1 lần hai, `note` khác | `200`, ghi chú mới, `savedAt` cũ |
| §2.1 `post` mà là bài chuyến | `422 SAVED_KIND_MISMATCH` |
| §2.1 `event`, `note` có | `422 SAVED_NOTE_NOT_ALLOWED` |
| §2.2 hai lần | `204` cả hai |
| §2.3 sau khi tác giả bài đã lưu bị chặn | Mục đó không còn trong danh sách |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm E phần 7: lưu, bỏ lưu, danh sách Đã lưu cho nơi, bài, lịch trình, sự kiện. Nguồn: PRD v0.8 FR-KP-59. Chờ duyệt | Chưa. Endpoint mới |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-E17 | Bài đã ẩn vẫn nằm trong Đã lưu; không lưu bài của mình; tối đa 1.000 mục; tác giả không thấy số lượt lưu | §1.2, §2.1 | **Đã chốt 17/12/2026:** Như ghi |
