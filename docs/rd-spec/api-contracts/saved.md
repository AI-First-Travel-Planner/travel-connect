---
version: v0.2-draft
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

- **Đường dẫn:** theo staging, domain `community`, mỗi loại một đường dẫn: `/api/app/v1/community/me/saved/places/{placeId}`, `/api/app/v1/community/me/saved/shared-trips/{sharedTripId}`, danh sách `/api/app/v1/community/me/saved`. Khớp `community-api.md` v0.1.3 §2.10 đã ký. Header, envelope: [trip.md](trip.md) §1.2. Danh sách: `limit`, `offset`, `pagination` (README §1.5).
- **Loại có thể lưu** (`kind`): staging có `place` nơi · `shared_trip` lịch trình chia sẻ của người khác. `check_in` bài check-in và `event` sự kiện là `[chưa có trên staging]`; khi Backend làm, đường dẫn theo cùng khuôn: `/community/me/saved/check-ins/{postId}`, `/community/me/saved/events/{eventId}`.
- **Ghi chú** chỉ có với `place` (AC-KP-59.1, RD-36n): staging nhận tối đa 200 ký tự (bản trước đề xuất 300). Các loại khác `note = null`.
- **Lưu là upsert theo (người, loại, mã):** lưu lần hai không tạo bản trùng, chỉ cập nhật ghi chú.
- **Nội dung gốc biến mất thì mục Đã lưu cũng không hiện** (AC-KP-59.3): bài bị gỡ hoặc ẩn bởi quản trị, bài chuyển `private`, tác giả chặn mình hoặc mình chặn tác giả, sự kiện đã rời app, nơi đã xoá. Backend **bỏ mục đó khỏi danh sách** nhưng giữ bản ghi; nội dung hiện lại (vd bỏ chặn) thì mục hiện lại. Danh sách và `total` đều không tính mục ẩn.
- **Ẩn bài** ([safety.md](safety.md) §2.1) không bỏ lưu; bài đã ẩn vẫn nằm trong Đã lưu của mình vì chính mình đã chọn lưu `[Sang chốt 17/12/2026 — CQ-E17]`.
- **Giới hạn:** tối đa 1.000 mục mỗi người `[Sang chốt 17/12/2026 — CQ-E17]`: `[chưa có trên staging]`.
- **Số lượt lưu:** CQ-E17 chốt tác giả không thấy số lượt lưu, nhưng staging trả `SharedTrip.saveCount` (`community-api.md` §3.4). Lệch, ghi ở README §1.7.

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Mục đã lưu (`SavedItem`) | Một tham chiếu tới nơi, bài, lịch trình hoặc sự kiện mình đã lưu |
| Ghi chú lúc lưu | Dòng chữ mình ghi kèm khi lưu một nơi |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Lưu một nơi | RD-06h | Nhập ghi chú (tuỳ chọn) → §2.1 |
| Lưu lịch trình chia sẻ | Thẻ bài, RD-10 | §2.2 |
| Lưu bài check-in, sự kiện | Thẻ bài, RD-25 | `[chưa có trên staging]` |
| Bỏ lưu | Mọi nơi có biểu tượng lưu | `DELETE` của §2.1 hoặc §2.2; Hoàn tác = `PUT` lại |
| Xem Đã lưu | RD-36m | §2.3 theo `kind` |
| Sửa ghi chú | RD-36n | §2.1 (cùng nơi, `note` mới) |

## 2. Endpoint

### 2.1 `PUT`, `DELETE /api/app/v1/community/me/saved/places/{placeId}` — lưu nơi, sửa ghi chú, bỏ lưu

- **Mục đích:** lưu một nơi kèm ghi chú, sửa ghi chú, hoặc bỏ lưu.
- **Phủ:** AC-KP-59.1, 59.2.
- **Màn gọi và luồng:** RD-06h (lưu nơi), RD-36n (sửa ghi chú); bỏ lưu kèm "Đã bỏ lưu" và Hoàn tác (PUT lại, app nhớ `note` cũ).
- **Auth:** Bearer. PUT tự idempotent, không cần `Idempotency-Key`.
- **Request PUT:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `note` | string \| null | — | ≤ 200 ký tự | PII | PUT lại ⇒ thay ghi chú |

```json
{ "note": "Quán này hợp ăn sáng, nhớ đến trước 8 giờ." }
```

- **Response `200`:** PUT `SavedItem` (§3.1) · DELETE `{ "isSaved": false }`.

```json
{ "success": true, "data": {
  "kind": "place", "savedAt": "2027-01-09T02:00:00Z", "note": "Quán này hợp ăn sáng, nhớ đến trước 8 giờ.",
  "place": { "id": "01900000-0000-7000-8000-0000000e0101", "destinationId": "01900000-0000-7000-8000-000000000002", "type": "dining", "name": "Quán Bà Dưỡng", "rating": 4.4, "…": "…" },
  "sharedTrip": null } }
```

- **Quy tắc nghiệp vụ:** lưu lần hai không tạo bản trùng, chỉ thay ghi chú; `savedAt` giữ lần đầu. DELETE khi chưa lưu: `200`. Bỏ lưu xoá cả ghi chú.
- **Lỗi:** `COMMUNITY_PLACE_NOT_FOUND` 404 · `COMMON_VALIDATION_FAILED` 422 (`note` quá dài, `fieldErrors`).
- **Dữ liệu và quyền riêng tư:** `note` là PII, không ghi log.
- **Staging:** có. `community-api.md` §2.10.

### 2.2 `PUT`, `DELETE /api/app/v1/community/me/saved/shared-trips/{sharedTripId}` — lưu, bỏ lưu lịch trình chia sẻ

- **Phủ:** AC-KP-59.1, 59.2. **Màn:** thẻ bài lịch trình, RD-10. **Auth:** Bearer.
- **Request:** không có thân.
- **Response `200`:** PUT `SavedItem` (`kind = shared_trip`, `note = null`) · DELETE `{ "isSaved": false }`.
- **Quy tắc nghiệp vụ:** kiểm "Quyền trên chuyến được chia sẻ" (`community-api.md` §2) cho cả PUT và DELETE: mất quyền ⇒ `404`. Không lưu chuyến của chính mình `[Sang chốt 17/12/2026 — CQ-E17]`: `422 COMMUNITY_SAVE_OWN_TRIP`.
- **Lỗi:** `COMMUNITY_SHARED_TRIP_NOT_FOUND` 404 · `COMMUNITY_SAVE_OWN_TRIP` 422.
- **Staging:** có. `community-api.md` §2.10.

### 2.3 `GET /api/app/v1/community/me/saved` — danh sách Đã lưu

- **Mục đích:** hiện các mục đã lưu.
- **Phủ:** AC-KP-59.1, 59.3.
- **Màn gọi và luồng:** RD-36m (mục Đã lưu ở trang cá nhân), RD-36n.
- **Auth:** Bearer.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Mô tả |
|---|---|---|---|---|---|
| query | `kind` | enum | ✔ | `place` · `shared_trip` | Tab đang chọn. Staging bắt buộc; "mọi loại" là `[chưa có trên staging]` |
| query | `limit` | integer | — | 1–50, mặc định 20 | |
| query | `offset` | integer | — | ≥ 0 | |

- **Response `200`:** `SavedItem[]`, lưu gần nhất trước, kèm `pagination`.
- **Quy tắc nghiệp vụ:** bỏ mục có nội dung gốc không còn hiện (§1.2). Lọc theo `destinationId`: `[chưa có trên staging]`.
- **Lỗi:** `COMMON_VALIDATION_FAILED` 422.
- **Staging:** có. `community-api.md` §2.10.

## 3. Mô hình dữ liệu

### 3.1 `SavedItem`

Theo staging (`community-api.md` §3.9): `{ kind, savedAt, note, place: Place | null, sharedTrip: SharedTripSummary | null }`.

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `kind` | enum | — | | thường | `place` · `shared_trip`; `check_in`, `event` `[chưa có trên staging]` |
| `savedAt` | ISO UTC | — | | thường | |
| `note` | string | ✔ | Không ghi chú, hoặc loại khác `place` | PII | ≤ 200 ký tự |
| `place` | `Place` | ✔ | `kind` khác `place` | thường | `place-api.md` §3.1 đã ký |
| `sharedTrip` | `SharedTripSummary` | ✔ | `kind` khác `shared_trip` | PII | [shared-trip.md](shared-trip.md) §3 |

Bản trước có `targetId`, `post`, `event`, `PlaceBrief`: bỏ để khớp staging.

### 3.2 Enum và lỗi theo trường

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `SavedItem.kind` | `place` · `shared_trip`; `check_in`, `event` `[chưa có trên staging]` | AC-KP-59 |

App gặp `kind` lạ: bỏ mục đó, không báo lỗi (README §1.1). Trường lỗi §2.1: `note`.

### 3.3 Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Mục đã lưu và ghi chú | PII | Cơ sở dữ liệu Backend | Tới khi bỏ lưu | Xoá |

## 4. Mã lỗi

Mã chung: README §1.3. Theo staging (`community-api.md` §4):

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `COMMUNITY_PLACE_NOT_FOUND` | 404 | Không tìm thấy địa điểm. | Place not found. | Báo "Nội dung này không còn" |
| `COMMUNITY_SHARED_TRIP_NOT_FOUND` | 404 | Không tìm thấy chuyến đi được chia sẻ. | Shared trip not found. | Như trên |
| `COMMUNITY_SAVE_OWN_TRIP` | 422 | Đây là chuyến của bạn. | This is your own trip. | Ẩn nút |

`[chưa có trên staging]`, giữ làm đề xuất: `SAVED_LIMIT_REACHED` 422 (quá 1.000 mục). Các mã `SAVED_KIND_MISMATCH`, `SAVED_NOTE_NOT_ALLOWED`, `SAVED_NOTE_INVALID`, `SAVED_OWN_CONTENT` của bản trước bỏ: staging tách đường dẫn theo loại nên không cần kiểm `kind`, ghi chú sai trả `COMMON_VALIDATION_FAILED`.

## 5. Mock

Bearer `mock:user-a` (`community-api.md` §5). Staging thật dùng ID token Firebase (README §1.2).

| Đầu vào | Kết quả |
|---|---|
| §2.1 PUT nơi `…e0101`, `note` | `200`, hiện ở §2.3 `kind=place` |
| §2.1 PUT lần hai, `note` khác | `200`, ghi chú mới, `savedAt` cũ |
| §2.1 DELETE hai lần | `200` `{isSaved:false}` cả hai |
| §2.2 PUT chuyến `…c0001` của chính `mock:user-a` | `422 COMMUNITY_SAVE_OWN_TRIP` |
| §2.3 sau khi tác giả chuyến đã lưu chặn mình | Mục đó không còn trong danh sách |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.2-draft | 22/12/2026 | Khớp backend staging (Sang chốt 22/12/2026): `/saved/{kind}/{id}` → `/community/me/saved/places/{id}` và `/community/me/saved/shared-trips/{id}`; `GET /community/me/saved` bắt buộc `kind`, phân trang offset; bỏ lưu trả `200 {isSaved:false}`; `SavedItem` theo staging; ghi chú ≤ 200 ký tự; mã lỗi `COMMUNITY_*`. Bài check-in, sự kiện, giới hạn 1.000 mục, lọc theo điểm đến ghi `[chưa có trên staging]` | Không. Theo `community-api.md` v0.1.3 đã ký |
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm E phần 7: lưu, bỏ lưu, danh sách Đã lưu cho nơi, bài, lịch trình, sự kiện. Nguồn: PRD v0.8 FR-KP-59. Chờ duyệt | Chưa. Endpoint mới |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-E17 | Bài đã ẩn vẫn nằm trong Đã lưu; không lưu bài của mình; tối đa 1.000 mục; tác giả không thấy số lượt lưu | §1.2, §2.1 | **22/12/2026: lệch staging, chờ Sang chốt** (README §1.7): staging trả `saveCount`; giới hạn 1.000 mục `[chưa có trên staging]`. Các ý còn lại: như ghi bản 17/12 |
