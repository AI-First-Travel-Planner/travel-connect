---
version: v0.2-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-CD-40, 41, 42, 43, 44
calls_ai: no
---
# trip-manage.md — Danh sách chuyến, xoá chuyến, ảnh bìa, ghi chú, kỷ niệm (nhóm D, phần 1)

> Contract giữa app Android và Backend cho phần quản lý chuyến đã tạo: danh sách "Chuyến đi của tôi" chia Đang đi, Sắp đi, Đã đi (RD-11, RD-11b), màn Quản lý chuyến (RD-11c, 11d), xoá chuyến (RD-11f), ảnh bìa (RD-11e), ghi chú và việc cần làm (RD-11g), kỷ niệm (RD-11h, 11i, 11k).
> Tạo chuyến, đọc và sửa thông tin chuyến ở [trip.md](trip.md). Thành viên, lời mời, bình chọn, nhật ký ở [collab.md](collab.md). Chia sẻ ở [share.md](share.md). Chi tiêu ở [expense.md](expense.md). Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Contract này không gọi AI.** Ảnh bìa và ảnh kỷ niệm cần dịch vụ ảnh [media.md](media.md); trong file này ảnh được tham chiếu bằng `mediaId` do `media.md` cấp.

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-CD-40 | Danh sách chuyến | Danh sách chuyến của tôi kèm nhóm Đang đi, Sắp đi, Đã đi, nhãn trạng thái lịch, việc kế tiếp hôm nay (§2.1) | Dựng tab, hiện ảnh lớn cho chuyến đang đi, lấy hai chuyến gần nhất cho Trang chủ (AC-CD-40.5) |
| FR-CD-41 | Quản lý và xoá chuyến | Xem trước điều sẽ mất, xoá chuyến (§2.2, §2.3) | Hỏi xác nhận, ẩn mục xoá với người không phải Chủ chuyến, khoá mục xuất và nhìn lại khi chưa có lịch (AC-CD-41.1, 41.3) |
| FR-CD-42 | Đổi ảnh bìa | Đặt hoặc bỏ ảnh bìa (§2.4) | Chọn ảnh, chụp ảnh |
| FR-CD-43 | Ghi chú và việc cần làm | Danh sách, thêm, sửa, đánh dấu xong, xoá (§2.5 → §2.8) | Nút đổi giữa ghi chú và việc cần làm |
| FR-CD-44 | Kỷ niệm | Danh sách, thêm ảnh, sửa tiêu đề và lời kể, xoá (§2.9 → §2.12) | Chọn ảnh, chụp ảnh |

**Ngoài file này:**
- Ảnh gắn chuyến từ bài check-in vào Kỷ niệm (AC-CD-44.3) do Backend làm khi đăng bài, thuộc nhóm E; file này chỉ nói kết quả hiện ra ở §2.9.
- Xuất PDF (FR-CD-49), mẫu xin visa (FR-CD-50), nhìn lại chuyến (FR-CD-51) dựng trên máy, không có API (R-10.3, NFR-04). App đọc lịch từ [itinerary.md](itinerary.md) §2.1 và §2.17.

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** domain `trip`, tiền tố `/api/app/v1/trip/`. Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2.
- **Vai trò:** `owner` (Chủ chuyến), `editor` (Người sửa), `viewer` (Người xem), `named_only` (người chỉ có tên, không có tài khoản). Định nghĩa đầy đủ ở [collab.md](collab.md) §1.3.
- **Ai làm được gì trong file này:** đọc ghi chú và kỷ niệm: `owner`, `editor`, `viewer`. Thêm, sửa, xoá ghi chú, việc cần làm, kỷ niệm: `owner`, `editor` (R-07.4; PRD nói Người xem chỉ xem ghi chú `[derived]`). Đổi ảnh bìa: `owner`, `editor` `[derived]`. Xoá chuyến: chỉ `owner` (R-10.4).
- **Phân nhóm Đang đi, Sắp đi, Đã đi do Backend tính** theo ngày đi, ngày về và ngày hôm nay ở múi giờ `Asia/Ho_Chi_Minh` (AC-CD-40.1), để mọi thiết bị cho cùng kết quả. Chuyến còn là "đang đi" tới hết ngày về (23:59 giờ Việt Nam); sang ngày kế tiếp là "đã đi" ([Sang chốt 17/12/2026 — CQ-D01]).
- **Xoá là xoá hẳn** như GĐ1 ([trip-api.md](../../../specs/afp-ecosystem/api-contracts/trip-api.md) §2.6). Không có hoàn tác `[Sang chốt 17/12/2026 — CQ-D02]`; app hỏi xác nhận trước (AC-CD-41.2).

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Nhóm thời gian (`phase`) | `ongoing` đang đi, `upcoming` sắp đi, `past` đã đi |
| Trạng thái lịch (`scheduleStatus`) | Nhãn trạng thái lập lịch của chuyến ở dòng chuyến (xem §3.1) |
| Chờ duyệt (`membership.status = pending_approval`) | Người đã dùng mã xin vào, Chủ chuyến chưa đồng ý. Dòng này chỉ hiện tên người tạo chuyến (R-07.3) |
| Ghi chú chuyến (`TripNote`) | Một ghi chú chữ hoặc một việc cần làm có ô đánh dấu xong |
| Kỷ niệm (`TripMemory`) | Một ảnh của chuyến kèm tiêu đề và lời kể |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Mở Chuyến đi của tôi | RD-11 | §2.1 ba lần theo `phase`, hoặc một lần không `phase` rồi app chia nhóm theo `phase` trả về |
| Trang chủ | RD-01 | §2.1 với `phase` rỗng, `limit = 2` |
| Xoá chuyến | RD-11f | §2.2 → §2.3 |
| Đổi ảnh bìa | RD-11e | [media.md](media.md) §2.1, §2.2 cấp `mediaId` → §2.4 |
| Ghi chú | RD-11g | §2.5, rồi §2.6 → §2.8 |
| Kỷ niệm | RD-11h, 11i, 11k | §2.9, rồi §2.10 → §2.12 |

## 2. Endpoint

### 2.0 Đối chiếu backend staging (22/12/2026)

| § | Staging | Ghi chú |
|---|---|---|
| 2.1 | `GET /trip/trips?limit&offset` | `TripSummary` của staging (`trip-api.md` v0.2 §3.5); chưa chia nhóm thời gian, chưa lọc. App tự nhóm theo `startDate`, `endDate` |
| 2.2 | — | Xem trước khi xoá: chưa có |
| 2.3 | `DELETE /trip/trips/{tripId}` | Trả `{id, deletedAt}` |
| 2.4 đến 2.12 | — | Ảnh bìa, ghi chú, việc cần làm, kỷ niệm: chưa có |

Shape: `trip-api.md` v0.2 §2.3, §2.6 (đã ký). Khi vênh, theo contract đã ký.


### 2.1 `GET /api/app/v1/trip/trips` — danh sách chuyến của tôi

- **Mục đích:** trả mọi chuyến người gọi là thành viên, kèm nhóm thời gian, nhãn trạng thái lịch và việc kế tiếp.
- **Phủ:** AC-CD-40.1 → 40.5 · R-03.4, R-04.4, R-07.3.
- **Màn gọi và luồng:** RD-11 khi mở danh sách; RD-01 (Trang chủ) lấy chuyến đang đi và hai chuyến gần nhất; RD-11b khi trả `data = []`.
- **Auth:** Bearer.
- **Header:** `Authorization`.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| query | `phase` | enum | — | `ongoing` · `upcoming` · `past` | thường | Lọc một nhóm; bỏ trống ⇒ cả ba nhóm |
| query | `limit` | integer | — | 1–50, mặc định 20 | thường | |
| query | `offset` | integer | — | ≥ 0, mặc định 0 | thường | |

- **Response `200`:** danh sách `TripSummary` (§3.1) kèm `pagination` và `counts` (số chuyến mỗi nhóm, để app hiện số trên ba tab).

```json
{ "success": true, "data": [ {
  "id": "01900000-0000-7000-8000-0000000b0001",
  "title": "Đà Nẵng · Hội An",
  "destinations": [ { "destinationId": "01900000-0000-7000-8000-000000000002", "name": "Đà Nẵng", "order": 1 },
                    { "destinationId": "01900000-0000-7000-8000-000000000003", "name": "Hội An", "order": 2 } ],
  "startDate": "2027-01-10", "endDate": "2027-01-12", "calendarDays": 3,
  "phase": "ongoing", "scheduleStatus": "saved", "itineraryMismatch": false,
  "coverImageUrl": "https://cdn.example.test/trip/0b0001/cover.jpg",
  "memberCount": 3, "myRole": "owner",
  "membership": { "status": "active", "ownerDisplayName": null },
  "nextActivity": { "activityId": "01900000-0000-7000-8000-0000000a1004", "date": "2027-01-10", "startTime": "12:00", "placeName": "Quán Bà Dưỡng" },
  "updatedAt": "2027-01-10T03:00:00Z"
} ], "pagination": { "limit": 20, "offset": 0, "total": 1 },
  "counts": { "ongoing": 1, "upcoming": 0, "past": 0 } }
```

- **Quy tắc nghiệp vụ:**
  1. Chuyến chưa có ngày đi xếp vào `upcoming` (AC-CD-40.1 `[derived]`); `startDate`, `endDate`, `calendarDays` là `null`.
  2. `nextActivity` chỉ có khi `phase = ongoing`: hoạt động kế tiếp chưa qua giờ của hôm nay. Hôm nay đã xong hết, hoặc chuyến không đang đi: `null` (AC-CD-40.2, AC-CD-52.6). Là giờ địa phương của chuyến, không đoán từ vị trí người dùng (NFR-02).
  3. `scheduleStatus` lấy đúng một trong sáu giá trị ở §3.1; app hiện đúng chữ của PRD (AC-CD-40.3, BR-01) và không tự diễn đạt lại.
  4. Dòng chờ duyệt: `membership.status = pending_approval`; mọi field về chuyến là `null` trừ `id` và `membership.ownerDisplayName`. Lý do: người xin vào chỉ được biết tên người tạo chuyến cho tới khi được đồng ý (R-07.3, RD-13l).
  5. Thứ tự: `phase = ongoing` trước, rồi `upcoming` theo ngày đi tăng dần, rồi `past` theo ngày về giảm dần. **Trang chủ dùng cùng thứ tự này** (Sang chốt 17/12/2026, CQ-D01: xếp theo ngày đi gần nhất): không còn ngoại lệ `createdAt`. Khác AC-CD-40.5 "chuyến vừa tạo nằm trên cùng" của PRD v0.8, cần sửa PRD. Hệ quả: chuyến mới tạo ở xa trong tương lai không nằm trên cùng; chuyến chưa có ngày đi xếp cuối nhóm `upcoming`.
  6. Mọi chuyến người gọi là thành viên đều hiện, kể cả chuyến người khác là Chủ chuyến.
- **Lỗi:** `COMMON_VALIDATION_FAILED` 422 (`phase` không hợp lệ, fieldError tại `phase`) · lỗi `AUTH_*` như [trip.md](trip.md) §2.1.
- **Gọi lại và đồng thời:** GET tự idempotent; kết quả đổi khi sang ngày mới hoặc khi trạng thái lập lịch đổi.
- **Dữ liệu và quyền riêng tư:** `title`, tên điểm đến và tên nơi là dữ liệu chuyến, không ghi log. `ownerDisplayName` chỉ trả ở dòng chờ duyệt.
- **Khác GĐ1:** **breaking về shape**. GĐ1 [trip-api.md](../../../specs/afp-ecosystem/api-contracts/trip-api.md) §2.3 chỉ trả chuyến do người gọi sở hữu, không có `phase`, `scheduleStatus`, `membership`, `myRole`, `nextActivity`, `counts`; sắp theo `updatedAt`. Field mới là additive; thứ tự và phạm vi "mọi chuyến là thành viên" là đổi hành vi, phụ thuộc bảng `trip_member` (TECH-ARCHITECTURE v0.3 §4.5).
- **Hiện trạng Backend (24ed059):** có `GET /trip/trips` GĐ1, chưa có các field mới và chưa có thành viên.
- **Đã chốt 17/12/2026:** CQ-D01.

### 2.2 `GET /api/app/v1/trip/trips/{tripId}/deletion-preview` — xem trước điều sẽ mất khi xoá `[chưa có trên staging]`

- **Mục đích:** để RD-11f nói rõ "dữ liệu mất" và "cả nhóm mất chuyến" trước khi hỏi xác nhận.
- **Phủ:** AC-CD-41.2, 41.3, 41.4 · R-10.4.
- **Màn gọi và luồng:** RD-11f khi Chủ chuyến bấm xoá.
- **Auth:** Bearer; chỉ `owner`.
- **Request:** không có thân.
- **Response `200`:** `TripDeletionPreview` (§3.2).

```json
{ "success": true, "data": {
  "tripId": "01900000-0000-7000-8000-0000000b0001",
  "willDelete": { "itinerary": true, "activityCount": 12, "expenseCount": 4, "memoryCount": 6, "noteCount": 3, "pollCount": 1 },
  "otherMemberCount": 2,
  "planningInProgress": false
} }
```

- **Quy tắc nghiệp vụ:**
  1. `otherMemberCount > 0` ⇒ app nói rõ cả nhóm mất chuyến (AC-CD-41.2).
  2. `planningInProgress = true` ⇒ app nói lượt AI đang chạy sẽ bị bỏ và lượt được trả (AC-CD-41.4).
  3. Số đếm chỉ để hiển thị, không là điều kiện để xoá.
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `TRIP_NOT_OWNER` 403 (người sửa, người xem không có mục xoá, AC-CD-41.3).
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** chỉ trả số đếm, không trả nội dung.
- **Khác GĐ1:** **endpoint mới**.

### 2.3 `DELETE /api/app/v1/trip/trips/{tripId}` — xoá chuyến

- **Mục đích:** xoá chuyến và mọi thứ gắn với chuyến, cho mọi thành viên.
- **Phủ:** AC-CD-41.2 → 41.4 · R-10.4 · AC-AI-19.11 · BR-04.
- **Màn gọi và luồng:** RD-11f sau khi người dùng xác nhận lần cuối.
- **Auth:** Bearer; chỉ `owner`.
- **Header:** `Authorization`. `DELETE` không cần `Idempotency-Key`.
- **Request:** không có thân.
- **Response `200`:** `{ "id": "<tripId>", "deletedAt": ISO UTC }`.
- **Quy tắc nghiệp vụ:**
  1. Backend xoá lịch trình, phương án chờ chọn, ghi chú, kỷ niệm, bình chọn, nhật ký, khoản chi, lần đưa tiền, lời mời, mã tham gia, chia sẻ và bài đăng Khám phá dựng từ chuyến này.
  2. Lượt AI đang chạy bị bỏ (`cancelReason = trip_deleted`) và **trả lượt** (AC-CD-41.4, [plan.md](plan.md) §2.2).
  3. Thành viên khác nhận thông báo "Chuyến <tên> đã bị xoá" `[phụ thuộc nhóm E, hộp thông báo]`.
  4. Ảnh kỷ niệm, ảnh bìa, ảnh hoá đơn bị xoá khỏi kho ảnh trong vòng 7 ngày `[Sang chốt 17/12/2026 — CQ-D02]`.
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `TRIP_NOT_OWNER` 403.
- **Gọi lại và đồng thời:** gọi lại ⇒ `404 TRIP_NOT_FOUND`; app coi là đã xoá.
- **Dữ liệu và quyền riêng tư:** xoá hẳn dữ liệu cá nhân gắn chuyến; tin trong chuyện nhóm thuộc chuyến bị xoá cùng chuyến.
- **Khác GĐ1:** **đổi hành vi**: GĐ1 [trip-api.md](../../../specs/afp-ecosystem/api-contracts/trip-api.md) §2.6 chỉ có một chủ. Nay chỉ `owner` xoá được và dữ liệu cộng tác bị xoá theo.
- **Hiện trạng Backend (24ed059):** có `DELETE /trip/trips/{tripId}` GĐ1, chưa kiểm vai trò, chưa có dữ liệu cộng tác để xoá theo.
- **Đã chốt 17/12/2026:** CQ-D02.

### 2.4 `PUT /api/app/v1/trip/trips/{tripId}/cover` và `DELETE …/cover` — đặt hoặc bỏ ảnh bìa `[chưa có trên staging]`

- **Mục đích:** đổi ảnh bìa của chuyến, hoặc quay về ảnh mặc định.
- **Phủ:** AC-CD-42.1, 42.2 · NFR-03.
- **Màn gọi và luồng:** RD-11e sau khi chọn ảnh trong máy hoặc chụp; thanh báo "Đã đổi ảnh bìa".
- **Auth:** Bearer; `owner`, `editor`.
- **Header:** `Authorization`; `PUT` cần `Idempotency-Key`.
- **Request (`PUT`):**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `mediaId` | UUIDv7 | ✔ | Ảnh đã tải lên và xử lý xong bằng `media.md`, loại `trip_cover` | thường | Ảnh bìa mới |

```json
{ "mediaId": "01900000-0000-7000-8000-0000000e0101" }
```

- **Response `200`:** `{ "coverImageUrl": "https://cdn.example.test/trip/0b0001/cover.jpg" }`. Với `DELETE`: `{ "coverImageUrl": null }`, app dùng ảnh mặc định.
- **Quy tắc nghiệp vụ:** ảnh được Backend bỏ toạ độ GPS và giới hạn 10 MB ở bước tải lên (AC-CD-42.2, NFR-03); endpoint này chỉ gắn ảnh đã xử lý xong vào chuyến. Ảnh bìa cũ bị xoá khỏi kho ảnh.
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `TRIP_NOT_EDITOR` 403 · `MEDIA_NOT_FOUND` 404, `MEDIA_NOT_READY` 409, `MEDIA_KIND_MISMATCH` 422, `MEDIA_REJECTED` 422 (định nghĩa ở [media.md](media.md) §4) · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng kết quả. Hai người đổi cùng lúc: người sau thắng, không cần `version`.
- **Dữ liệu và quyền riêng tư:** ảnh có thể chứa người; chỉ thành viên chuyến và người xem chuyến theo mức chia sẻ ([share.md](share.md)) thấy được.
- **Khác GĐ1:** **endpoint mới**. Phụ thuộc `media.md`.

### 2.5 `GET /api/app/v1/trip/trips/{tripId}/notes` — danh sách ghi chú và việc cần làm `[chưa có trên staging]`

- **Mục đích:** hiện ghi chú và việc cần làm của chuyến.
- **Phủ:** AC-CD-43.1.
- **Màn gọi và luồng:** RD-11g khi mở; rỗng thì hiện "Chưa có ghi chú nào" và "Ghi điều cần nhớ, hoặc lập danh sách việc cần làm."
- **Auth:** Bearer; mọi thành viên có tài khoản (`owner`, `editor`, `viewer`).
- **Request:** query `kind` (`note` · `todo`, tuỳ chọn), `limit` (1–100, mặc định 50), `offset`.
- **Response `200`:** danh sách `TripNote` (§3.3) mới nhất trước, kèm `pagination`.

```json
{ "success": true, "data": [
  { "id": "01900000-0000-7000-8000-0000000f0001", "kind": "todo", "text": "Mua vé Bà Nà", "done": false,
    "createdBy": { "accountId": "01900000-0000-7000-8000-000000000a01", "displayName": "Lan" },
    "createdAt": "2027-01-08T02:00:00Z", "updatedAt": "2027-01-08T02:00:00Z", "version": 1 }
], "pagination": { "limit": 50, "offset": 0, "total": 1 } }
```

- **Quy tắc nghiệp vụ:** `done` chỉ có ý nghĩa với `kind = todo`; với `note` luôn là `null`.
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `COMMON_VALIDATION_FAILED` 422.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** `text` có thể chứa thông tin cá nhân (mã đặt phòng, số điện thoại), coi là PII, không ghi log.
- **Khác GĐ1:** **endpoint mới**.

### 2.6 `POST /api/app/v1/trip/trips/{tripId}/notes` — thêm ghi chú hoặc việc cần làm `[chưa có trên staging]`

- **Mục đích:** lưu một ghi chú hoặc một việc cần làm.
- **Phủ:** AC-CD-43.2.
- **Màn gọi và luồng:** RD-11g khi bấm gửi ở ô gõ; nút bên trái chọn `kind`.
- **Auth:** Bearer; `owner`, `editor`.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `kind` | enum | ✔ | `note` · `todo` | thường | Ghi chú hoặc việc cần làm |
| body | `text` | string | ✔ | 1–1.000 ký tự sau khi bỏ khoảng trắng hai đầu `[Sang chốt 17/12/2026 — CQ-D03]` | PII | Nội dung |

```json
{ "kind": "todo", "text": "Mua vé Bà Nà" }
```

- **Response `201`:** `TripNote` mới, `version = 1`.
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `TRIP_NOT_EDITOR` 403 · `TRIP_NOTE_INVALID` 422 (fieldError tại `kind`, `text`) · `TRIP_NOTE_LIMIT_REACHED` 422 (quá 200 mục `[Sang chốt 17/12/2026 — CQ-D03]`) · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng ghi chú, không tạo bản trùng.
- **Dữ liệu và quyền riêng tư:** như §2.5.
- **Khác GĐ1:** **endpoint mới**.

### 2.7 `PATCH /api/app/v1/trip/trips/{tripId}/notes/{noteId}` — sửa nội dung hoặc đánh dấu xong `[chưa có trên staging]`

- **Mục đích:** đổi nội dung, hoặc bật tắt `done` của một việc cần làm.
- **Phủ:** AC-CD-43.2.
- **Màn gọi và luồng:** RD-11g khi chạm ô đánh dấu hoặc sửa chữ.
- **Auth:** Bearer; `owner`, `editor`.
- **Header:** `Authorization`. `Content-Type: application/merge-patch+json`.
- **Request:** `version` (bắt buộc) cùng `text` hoặc `done`, tuỳ chọn. Đổi `kind` không cho phép; muốn đổi thì xoá và tạo lại.

```json
{ "version": 1, "done": true }
```

- **Response `200`:** `TripNote` sau khi sửa, `version` tăng 1.
- **Lỗi:** `TRIP_NOTE_NOT_FOUND` 404 · `TRIP_NOTE_VERSION_CONFLICT` 409 (`details.currentNote`; app tải lại, không ghi đè) · `TRIP_NOTE_INVALID` 422 (`done` trên `note`) · `TRIP_NOT_EDITOR` 403.
- **Gọi lại và đồng thời:** gửi lại cùng thân với `version` cũ ⇒ `409`; app tải lại rồi so.
- **Dữ liệu và quyền riêng tư:** như §2.5.
- **Khác GĐ1:** **endpoint mới**.

### 2.8 `DELETE /api/app/v1/trip/trips/{tripId}/notes/{noteId}` — xoá ghi chú `[chưa có trên staging]`

- **Mục đích:** xoá một ghi chú hoặc việc cần làm.
- **Phủ:** AC-CD-43.2 (báo "Đã xoá").
- **Màn gọi và luồng:** RD-11g, thanh báo "Đã xoá".
- **Auth:** Bearer; `owner`, `editor`.
- **Response `200`:** `{ "id": "<noteId>", "deletedAt": ISO UTC }`.
- **Lỗi:** `TRIP_NOTE_NOT_FOUND` 404 · `TRIP_NOT_EDITOR` 403.
- **Gọi lại và đồng thời:** gọi lại ⇒ `404`; app coi là đã xoá.
- **Dữ liệu và quyền riêng tư:** xoá hẳn.
- **Khác GĐ1:** **endpoint mới**.

### 2.9 `GET /api/app/v1/trip/trips/{tripId}/memories` — danh sách kỷ niệm `[chưa có trên staging]`

- **Mục đích:** hiện ảnh của chuyến kèm tiêu đề và lời kể, gồm cả ảnh từ bài check-in gắn chuyến.
- **Phủ:** AC-CD-44.1, 44.3 · R-09.7.
- **Màn gọi và luồng:** RD-11h; rỗng thì hiện "Thêm ảnh cho chuyến đi" và "Chụp ngay hoặc chọn ảnh có sẵn. Mỗi ảnh có tiêu đề và lời kể riêng."
- **Auth:** Bearer; mọi thành viên có tài khoản.
- **Request:** query `limit` (1–50, mặc định 30), `offset`.
- **Response `200`:** danh sách `TripMemory` (§3.4) mới nhất trước, kèm `pagination`.

```json
{ "success": true, "data": [
  { "id": "01900000-0000-7000-8000-0000000f1001", "photoUrl": "https://cdn.example.test/trip/0b0001/m1.jpg",
    "thumbUrl": "https://cdn.example.test/trip/0b0001/m1_t.jpg", "title": "Cầu Rồng phun lửa", "story": "Đến đúng giờ, đông lắm.",
    "source": "upload", "checkinPostId": null,
    "createdBy": { "accountId": "01900000-0000-7000-8000-000000000a01", "displayName": "Lan" },
    "createdAt": "2027-01-10T14:00:00Z", "version": 1 }
], "pagination": { "limit": 30, "offset": 0, "total": 1 } }
```

- **Quy tắc nghiệp vụ:** ảnh vào từ bài check-in có `source = checkin` và `checkinPostId` là mã bài; app mở bài từ đó. Xoá bài check-in thì ảnh bị gỡ khỏi Kỷ niệm. Tiêu đề và lời kể có thể rỗng (`null`).
- **Lỗi:** `TRIP_NOT_FOUND` 404.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** ảnh người dùng chụp là PII; toạ độ GPS đã bị bỏ khi tải lên (R-09.7). Tiêu đề, lời kể là PII, không ghi log.
- **Khác GĐ1:** **endpoint mới**.

### 2.10 `POST /api/app/v1/trip/trips/{tripId}/memories` — thêm ảnh kỷ niệm `[chưa có trên staging]`

- **Mục đích:** gắn một ảnh đã tải lên vào Kỷ niệm của chuyến.
- **Phủ:** AC-CD-44.2 · NFR-03.
- **Màn gọi và luồng:** RD-11i sau khi chọn hoặc chụp ảnh; mỗi ảnh một lần gọi.
- **Auth:** Bearer; `owner`, `editor` `[Sang chốt 17/12/2026 — CQ-D04]`.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `mediaId` | UUIDv7 | ✔ | Ảnh loại `trip_memory` đã xử lý xong | PII | Ảnh |
| body | `title` | string \| null | — | ≤ 100 ký tự | PII | Tiêu đề |
| body | `story` | string \| null | — | ≤ 1.000 ký tự | PII | Lời kể |

```json
{ "mediaId": "01900000-0000-7000-8000-0000000e0102", "title": "Cầu Rồng phun lửa", "story": "Đến đúng giờ, đông lắm." }
```

- **Response `201`:** `TripMemory`, `version = 1`.
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `TRIP_NOT_EDITOR` 403 · `TRIP_MEMORY_INVALID` 422 · `TRIP_MEMORY_LIMIT_REACHED` 422 (quá 100 ảnh mỗi chuyến `[Sang chốt 17/12/2026 — CQ-D03]`) · `MEDIA_*` ([media.md](media.md) §4) · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng ảnh, không trùng.
- **Dữ liệu và quyền riêng tư:** như §2.9. Ảnh được kiểm nội dung trước khi người khác ngoài chuyến thấy (NFR-03) `[phụ thuộc FR-NN-87]`.
- **Khác GĐ1:** **endpoint mới**. Phụ thuộc `media.md`.

### 2.11 `PATCH /api/app/v1/trip/trips/{tripId}/memories/{memoryId}` — sửa tiêu đề và lời kể `[chưa có trên staging]`

- **Mục đích:** đổi tiêu đề hoặc lời kể của một ảnh.
- **Phủ:** AC-CD-44.1.
- **Màn gọi và luồng:** RD-11k.
- **Auth:** Bearer; `owner`, `editor`.
- **Header:** `Authorization`. `Content-Type: application/merge-patch+json`.
- **Request:** `version` (bắt buộc) cùng `title`, `story` tuỳ chọn; `null` là xoá chữ.

```json
{ "version": 1, "story": "Đến đúng giờ, đông lắm, nên đứng xa." }
```

- **Response `200`:** `TripMemory`, `version` tăng 1.
- **Lỗi:** `TRIP_MEMORY_NOT_FOUND` 404 · `TRIP_MEMORY_VERSION_CONFLICT` 409 · `TRIP_MEMORY_INVALID` 422 · `TRIP_NOT_EDITOR` 403.
- **Gọi lại và đồng thời:** như §2.7.
- **Dữ liệu và quyền riêng tư:** như §2.9.
- **Khác GĐ1:** **endpoint mới**.

### 2.12 `DELETE /api/app/v1/trip/trips/{tripId}/memories/{memoryId}` — xoá ảnh kỷ niệm `[chưa có trên staging]`

- **Mục đích:** xoá một ảnh khỏi Kỷ niệm.
- **Phủ:** AC-CD-44.2 (báo "Đã xoá ảnh").
- **Màn gọi và luồng:** RD-11k.
- **Auth:** Bearer; `owner`, `editor`.
- **Response `200`:** `{ "id": "<memoryId>", "deletedAt": ISO UTC }`.
- **Quy tắc nghiệp vụ:** ảnh có `source = checkin` chỉ gỡ khỏi Kỷ niệm của chuyến, bài check-in giữ nguyên.
- **Lỗi:** `TRIP_MEMORY_NOT_FOUND` 404 · `TRIP_NOT_EDITOR` 403.
- **Gọi lại và đồng thời:** gọi lại ⇒ `404`; app coi là đã xoá.
- **Dữ liệu và quyền riêng tư:** ảnh xoá khỏi kho trong vòng 7 ngày `[Sang chốt 17/12/2026 — CQ-D02]`.
- **Khác GĐ1:** **endpoint mới**.

## 3. Mô hình dữ liệu

### 3.1 `TripSummary`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | |
| `title` | string | ✔ | Dòng chờ duyệt | thường | Tên chuyến, Backend ghép từ điểm đến nếu người dùng không đặt |
| `destinations` | `{destinationId, name, order}[]` | ✔ | Dòng chờ duyệt | thường | |
| `startDate`, `endDate` | `YYYY-MM-DD` | ✔ | Chưa có ngày | thường | |
| `calendarDays` | integer | ✔ | Chưa có ngày | thường | |
| `phase` | enum | ✔ | Dòng chờ duyệt | thường | `ongoing` · `upcoming` · `past` |
| `scheduleStatus` | enum | ✔ | Dòng chờ duyệt | thường | `none` · `planning` · `options_ready` · `failed` · `saved` · `mismatch` |
| `itineraryMismatch` | boolean | ✔ | Dòng chờ duyệt | thường | Cờ "chưa khớp" (R-04.4); `true` ⇔ `scheduleStatus = mismatch` |
| `coverImageUrl` | string \| null | ✔ | Chưa đặt bìa | thường | https |
| `memberCount` | integer | ✔ | Dòng chờ duyệt | thường | Thành viên có tài khoản |
| `myRole` | enum | ✔ | Dòng chờ duyệt | thường | `owner` · `editor` · `viewer` |
| `membership` | object | — | | thường | `status`: `active` · `pending_approval`; `ownerDisplayName`: string, chỉ khi chờ duyệt |
| `nextActivity` | object | ✔ | Không đang đi hoặc hôm nay đã xong | PII (tên nơi) | `activityId`, `date`, `startTime`, `placeName` |
| `updatedAt` | ISO UTC | — | | thường | |

### 3.2 `TripDeletionPreview`

| Field | Kiểu | Null | Mô tả |
|---|---|---|---|
| `tripId` | UUIDv7 | — | |
| `willDelete` | object | — | `itinerary` (boolean), `activityCount`, `expenseCount`, `memoryCount`, `noteCount`, `pollCount` (integer) |
| `otherMemberCount` | integer | — | Số thành viên có tài khoản trừ người gọi |
| `planningInProgress` | boolean | — | Có lượt AI đang chạy |

### 3.3 `TripNote`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | |
| `kind` | enum | — | | thường | `note` · `todo` |
| `text` | string | — | | PII | |
| `done` | boolean | ✔ | `kind = note` | thường | |
| `createdBy` | `{accountId, displayName}` | — | | PII | `accountId` là `null` nếu tài khoản đã xoá, `displayName` = "Người dùng đã xoá" (BR-04) |
| `createdAt`, `updatedAt` | ISO UTC | — | | thường | |
| `version` | integer | — | | thường | Tăng 1 mỗi lần sửa |

### 3.4 `TripMemory`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | |
| `photoUrl`, `thumbUrl` | string | — | | PII | https |
| `title` | string | ✔ | Chưa đặt | PII | ≤ 100 ký tự |
| `story` | string | ✔ | Chưa kể | PII | ≤ 1.000 ký tự |
| `source` | enum | — | | thường | `upload` · `checkin` |
| `checkinPostId` | UUIDv7 | ✔ | `source = upload` | thường | |
| `createdBy` | `{accountId, displayName}` | — | | PII | Như §3.3 |
| `createdAt` | ISO UTC | — | | thường | |
| `version` | integer | — | | thường | |

### Enum

| Enum | Giá trị → nghĩa (chữ hiện cho người dùng) | Nguồn |
|---|---|---|
| `phase` | `ongoing` Đang đi · `upcoming` Sắp đi · `past` Đã đi | AC-CD-40.1 |
| `scheduleStatus` | `none` "Chưa có lịch trình" · `planning` "AI đang lên lịch trình" · `options_ready` "Có 3 phương án, chọn một" · `failed` "Chưa lên được lịch trình" · `saved` "Đã lưu lịch trình" · `mismatch` "Lịch trình chưa khớp" | AC-CD-40.3, PRD Mục 5 |
| `membership.status` | `active` · `pending_approval` | R-07.3 |
| `TripNote.kind` | `note` ghi chú · `todo` việc cần làm | FR-CD-43 |
| `TripMemory.source` | `upload` tải lên · `checkin` từ bài check-in | AC-CD-44.3 |

App gặp giá trị lạ: README §1.1.

### Vòng đời

| Từ | Sang | Do việc gì |
|---|---|---|
| `upcoming` | `ongoing` | Hôm nay tới ngày đi |
| `ongoing` | `past` | Hôm nay quá ngày về |
| Ghi chú `todo`, `done = false` | `done = true` | §2.7 |
| Bất kỳ | Đã xoá | §2.3 (chuyến); §2.8, §2.12 (mục con) |

### Lỗi theo trường

Dùng khuôn `fieldErrors` của [trip.md](trip.md) §3.

### Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Ghi chú chuyến | PII | Cơ sở dữ liệu Backend | Tới khi xoá mục hoặc chuyến | Ghi chú giữ trong chuyến chung, tên người viết thành "Người dùng đã xoá"; chuyến chỉ có mình người đó thì xoá cùng chuyến (BR-04) |
| Ảnh và chữ kỷ niệm | PII | Kho ảnh và cơ sở dữ liệu | Như trên | Như trên |
| Ảnh bìa | PII | Kho ảnh | Tới khi đổi bìa hoặc xoá chuyến | Như trên |

## 4. Mã lỗi

Mã chung: README §1.3. `TRIP_NOT_FOUND`, `TRIP_NOT_OWNER`: [trip.md](trip.md) §4. `TRIP_NOT_EDITOR`: [itinerary.md](itinerary.md) §4. `MEDIA_*`: [media.md](media.md) §4.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `TRIP_NOTE_NOT_FOUND` | 404 | Không tìm thấy ghi chú này. | Note not found. | Tải lại danh sách |
| `TRIP_NOTE_VERSION_CONFLICT` | 409 | Ghi chú vừa được người khác sửa. | The note was changed by someone else. | Tải lại, giữ nội dung đang gõ để người dùng chọn |
| `TRIP_NOTE_INVALID` | 422 (fieldError) | Nội dung chưa hợp lệ. | Invalid note. | Hiện dưới ô |
| `TRIP_NOTE_LIMIT_REACHED` | 422 | Chuyến này đã đủ số ghi chú. | This trip has reached the note limit. | Báo, gợi ý xoá bớt |
| `TRIP_MEMORY_NOT_FOUND` | 404 | Không tìm thấy ảnh này. | Photo not found. | Tải lại |
| `TRIP_MEMORY_VERSION_CONFLICT` | 409 | Ảnh vừa được người khác sửa. | The photo was changed by someone else. | Tải lại |
| `TRIP_MEMORY_INVALID` | 422 (fieldError) | Nội dung chưa hợp lệ. | Invalid content. | Hiện dưới ô |
| `TRIP_MEMORY_LIMIT_REACHED` | 422 | Chuyến này đã đủ số ảnh. | This trip has reached the photo limit. | Báo |

## 5. Mock

Bearer `mock:user-a` (Chủ chuyến), `mock:editor` (Người sửa), `mock:viewer` (Người xem), `mock:pending` (người xin vào, chờ duyệt). Chuyến mẫu `…0b0001` đang đi, ngày 2, có 12 hoạt động.

| Đầu vào | Kết quả |
|---|---|
| `GET /trip/trips` với `mock:user-a` | 3 chuyến: 1 `ongoing`, 1 `upcoming`, 1 `past`, `counts` đúng |
| `GET /trip/trips` với `mock:pending` | 1 dòng chờ duyệt, mọi field chuyến `null` trừ `id`, `ownerDisplayName` |
| `GET /trip/trips` khi người dùng mới | `data = []`, `counts` toàn 0 |
| `GET …/deletion-preview` với `mock:editor` | `403 TRIP_NOT_OWNER` |
| `DELETE /trip/trips/{id}` hai lần | `200` rồi `404 TRIP_NOT_FOUND` |
| `POST …/notes` text trống | `422` fieldError `TRIP_NOTE_INVALID` |
| `PATCH …/notes/{id}` với `version` cũ | `409 TRIP_NOTE_VERSION_CONFLICT` |
| `POST …/notes` với `mock:viewer` | `403 TRIP_NOT_EDITOR` |
| `GET …/memories` khi chưa có ảnh | `data = []` |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.2-draft | 22/12/2026 | Đối chiếu backend staging (Sang chốt 22/12/2026): danh sách và xoá chuyến có, offset; các mục còn lại ghi `[chưa có trên staging]` | Không. Theo contract đã ký trên staging |
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm D phần 1: danh sách chuyến theo nhóm thời gian, xem trước và xoá chuyến, ảnh bìa, ghi chú và việc cần làm, kỷ niệm. Nguồn: PRD v0.8 FR-CD-40 đến 44. Chờ duyệt | Chưa. Đổi shape và hành vi `GET`, `DELETE /trip/trips`, cần CASC-E khi nhận |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-D01 | Ngày về của chuyến còn tính "đang đi" không; thứ tự Trang chủ | §1.2, §2.1 | **Đã chốt 17/12/2026:** đang đi tới hết ngày về (giờ Việt Nam); Trang chủ xếp theo ngày đi gần nhất (khác đề xuất `createdAt`; PRD AC-CD-40.5 cần sửa) |
| CQ-D02 | Xoá chuyến xoá hẳn hay giữ vài ngày để khôi phục; ảnh xoá khỏi kho sau bao lâu | §2.3, §2.12 | **Đã chốt 17/12/2026 như bản nháp:** Xoá hẳn, không khôi phục; ảnh xoá sau 7 ngày |
| CQ-D03 | Giới hạn: ghi chú 1.000 ký tự, 200 mục; kỷ niệm 100 ảnh mỗi chuyến | §2.6, §2.10 | **Đã chốt 17/12/2026 như bản nháp:** Như vừa nêu |
| CQ-D04 | Người xem có được thêm ảnh kỷ niệm không (PRD: "thành viên chuyến"; R-07.4 ghi Người xem chỉ xem, bình luận, bầu) | §2.10 | **Đã chốt 17/12/2026 như bản nháp:** Không, chỉ `owner`, `editor` |
