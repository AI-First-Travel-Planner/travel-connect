---
version: v0.2-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-LT-34
calls_ai: no
---
# optimize.md — Tối ưu lịch trình (nhóm C, phần 2)

> Contract giữa app Android và Backend cho tính năng tối ưu lịch đã lưu (RD-65): chọn mục tiêu gần hơn, rẻ hơn hoặc sắp lại điểm dừng; xem trước và sau; bỏ từng thay đổi không muốn; áp dụng; hoặc được báo thẳng là không tìm được cách tốt hơn.
> Lịch trình đã lưu, các thao tác sửa và hoàn tác ở [itinerary.md](itinerary.md). Quy ước đường dẫn, envelope, header, kiểu dữ liệu: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Đây là tính năng mới của bộ RD, GĐ1 không có contract tương ứng.** GĐ1 chỉ có "tạo lại lịch trình" (`itinerary-api.md` §2.1, `kind = regenerate`), dùng AI và dùng lượt lên lịch; tối ưu thì không dùng lượt AI lên lịch (PRD FR-LT-34 `[derived]`).
> Contract này **không gọi AI** (`calls_ai: no`): tính tất định ở Backend bằng thời gian, khoảng cách, giá đã có. Nếu Backend quyết định dùng AI cho việc này (màn chờ ghi "AI đang so các cách đi"), phải đổi `calls_ai: yes`, khai dữ liệu gửi và tính hạn mức (CQ-C07).

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-LT-34 | Tối ưu lịch trình | Tính các thay đổi theo mục tiêu, so trước và sau, báo không tìm được, áp dụng các thay đổi đã chọn (§2.1 → §2.4) | Chọn mục tiêu, bỏ chọn từng thay đổi, màn chờ "AI đang so các cách đi", câu "Lịch trình chỉ đổi khi bạn áp dụng." (AC-LT-34.1) |

Ai được dùng: Chủ chuyến và Người sửa (FR-LT-34 Actor CC, NS; R-07.4).

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** domain `itinerary`, tiền tố `/api/app/v1/`. Header, envelope, kiểu dữ liệu, lỗi theo trường: [trip.md](trip.md) §1.2. Quyền sửa lịch: [itinerary.md](itinerary.md) §1.2 (`TRIP_NOT_EDITOR` 403).
- **Thao tác chạy lâu:** `202` + `optimizationId`, app hỏi trạng thái 2 giây một lần (`_conventions.md` §6, NFR-09). Quá 30 giây thì dừng với `failed` `OPTIMIZE_TIMEOUT` `[Sang chốt 17/12/2026 — CQ-C08]`.
- **Không dùng hạn mức AI** (loại `plan`, `assistant`, `receipt_scan`): tối ưu không tính lượt (PRD FR-LT-34, AC-LT-39). (Sang chốt 17/12/2026, CQ-C07)
- **Mỗi chuyến tối đa một lượt tối ưu đang chạy** (`queued` hoặc `running`).
- **Lịch trình chỉ đổi khi người dùng áp dụng** (AC-LT-34.1, R-05.7): tạo và xem kết quả không đổi lịch.

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Lượt tối ưu (`Optimization`) | Một lần Backend tìm cách đổi lịch theo một mục tiêu |
| Mục tiêu (`goal`) | `nearer` gần hơn · `cheaper` rẻ hơn · `reorder` sắp lại điểm dừng |
| Thay đổi (`OptimizationChange`) | Một đổi cụ thể: dời giờ, đổi thứ tự trong ngày, đổi quán hay chỗ ở, đổi phương tiện của chặng |
| Trước, sau | Phút đi lại và tiền đi lại của lịch hiện có so với lịch nếu áp dụng |

### 1.4 Luồng gọi

| Bước | Màn | Gọi |
|---|---|---|
| Chọn mục tiêu, bấm tối ưu | RD-65 | §2.1 |
| Chờ | RD-65b | §2.2 hỏi 2 giây một lần |
| Xem các thay đổi, bỏ một thay đổi | RD-65c → 65e | §2.3 mỗi lần bỏ hoặc chọn lại |
| Áp dụng | RD-65h | §2.4 rồi thanh báo "Đã đổi lịch: <mục tiêu>" kèm Hoàn tác ([itinerary.md](itinerary.md) §2.19) |
| Không có cách tốt hơn | RD-65g | §2.2 trả `no_improvement` |
| "Tìm cách rẻ hơn" ở chi phí | RD-64 → RD-65 | §2.1 với `goal = cheaper` (AC-LT-33.5) |

## 2. Endpoint

### 2.0 Đối chiếu backend staging (22/12/2026)

| § | Staging | Ghi chú |
|---|---|---|
| 2.1 | `POST /itinerary/trips/{tripId}/itinerary/optimizations` | Body `{version, goal: less_travel_time}`; **trả `200` ngay** `ItineraryOptimization {baseVersion, goal, outcome, travelMinutes, days[]}`, không tạo job, không đổi lịch (`itinerary-api.md` v0.11 §2.10, §3.12) |
| 2.2 | — | Không có trạng thái: kết quả trả ngay ở §2.1 |
| 2.3 | — | Bật tắt từng ngày làm trên app |
| 2.4 | Qua `PUT …/itinerary/activities` | App gửi giờ mới của ngày giữ bật với `version = baseVersion`; hoàn tác cũng qua `PUT` (`itinerary-api.md` §2.10 mục Áp dụng) |

Khi vênh, theo contract đã ký.


### 2.1 `POST /api/app/v1/itinerary/trips/{tripId}/itinerary/optimizations` — xem trước đề xuất tối ưu (staging: đồng bộ, trả kết quả ngay)

- **Mục đích:** bắt đầu tìm cách đổi lịch theo một mục tiêu.
- **Phủ:** AC-LT-34.1 · AC-LT-33.5 · R-05.8.
- **Màn gọi và luồng:** RD-65 khi bấm tối ưu; RD-64 khi bấm "Tìm cách rẻ hơn" với lịch đã lưu.
- **Auth:** Bearer; Chủ chuyến, Người sửa.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `goal` | enum | ✔ | `nearer` · `cheaper` · `reorder` | thường | Mục tiêu |
| body | `itineraryVersion` | integer | ✔ | Bản app đang giữ | thường | Kết quả chỉ áp dụng được cho đúng bản này |

```json
{ "goal": "nearer", "itineraryVersion": 7 }
```

- **Response `202`:** `Optimization` (§3.1), `status = queued`.

```json
{ "success": true, "data": {
  "id": "01900000-0000-7000-8000-0000000c0101", "tripId": "01900000-0000-7000-8000-0000000b0001",
  "goal": "nearer", "itineraryVersion": 7, "status": "queued", "result": null, "failure": null,
  "createdAt": "2026-12-17T09:50:00Z", "finishedAt": null } }
```

- **Quy tắc nghiệp vụ:**
  1. Ràng buộc luôn giữ (AC-LT-34.6, R-05.8, R-05.3): nơi đã cố định (`isPinned`), ngày đã qua và hôm nay không đổi; không sinh thêm trùng giờ hay ngoài giờ mở cửa; ngày thiếu dữ liệu chặng thì **không so** và được ghi lý do ở kết quả.
  2. Hoạt động đã sửa tay (`isManuallyEdited`) có thể được đề xuất đổi, vì người dùng chọn áp dụng từng thay đổi; Backend không tự đổi `isManuallyEdited` `[Sang chốt 17/12/2026 — CQ-C09]`.
  3. Không đổi lịch ở bước này, không trừ lượt nào.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `TRIP_NOT_FOUND`, `ITINERARY_NOT_FOUND` | 404 | | Về chuyến |
| `TRIP_NOT_EDITOR` | 403 | Người xem | Ẩn nút |
| `ITINERARY_VERSION_CONFLICT` | 409 | `itineraryVersion` cũ | Tải lại lịch ([itinerary.md](itinerary.md) §2.1) |
| `OPTIMIZE_ALREADY_RUNNING` | 409 | Chuyến đang có lượt tối ưu chạy; `details.activeOptimizationId` | Theo dõi lượt đó |
| `OPTIMIZE_GOAL_INVALID` | 422 (fieldError) | `goal` lạ | Lỗi lập trình |
| `COMMON_IDEMPOTENCY_KEY_REQUIRED`, `COMMON_IDEMPOTENCY_IN_PROGRESS` | 400, 409 | | Như [trip.md](trip.md) §2.2 |

- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng lượt. Hai thiết bị bấm cùng lúc: một bên nhận `409 OPTIMIZE_ALREADY_RUNNING`.
- **Dữ liệu và quyền riêng tư:** không gửi dữ liệu ra dịch vụ ngoài, không ghi log nội dung lịch.
- **Khác GĐ1:** **endpoint mới**, không có tương đương. Hiện trạng Backend (24ed059): chưa có (TECH-ARCHITECTURE v0.3 §1.3, nhóm mức dựng 2).

### 2.2 `GET /api/app/v1/itinerary/optimizations/{optimizationId}` — trạng thái và kết quả `[chưa có trên staging]`

- **Mục đích:** hỏi lượt tối ưu đã xong chưa và lấy các thay đổi đề xuất.
- **Phủ:** AC-LT-34.2, 34.5.
- **Màn gọi và luồng:** RD-65b hỏi 2 giây một lần; khi `succeeded` mở RD-65c, khi `no_improvement` mở RD-65g.
- **Auth:** Bearer; Chủ chuyến, Người sửa.
- **Header:** `Authorization`.
- **Response `200`:** `Optimization` (§3.1).

```jsonc
{ "success": true, "data": {
  "id": "01900000-0000-7000-8000-0000000c0101", "tripId": "01900000-0000-7000-8000-0000000b0001",
  "goal": "nearer", "itineraryVersion": 7, "status": "succeeded", "failure": null,
  "result": {
    "summary": { "before": { "travelMinutes": 215, "travelCostVnd": 540000 }, "after": { "travelMinutes": 160, "travelCostVnd": 420000 } },
    "changes": [ {
      "id": "01900000-0000-7000-8000-0000000c0111", "date": "2027-01-10", "kind": "reorder",
      "description": "Đưa Chợ Hàn lên trước Bảo tàng Chăm",
      "before": { "activityIds": ["…a1002", "…a1003"], "startTimes": ["11:00", "13:00"] },
      "after":  { "activityIds": ["…a1003", "…a1002"], "startTimes": ["11:00", "13:00"] },
      "delta": { "travelMinutes": -35, "travelCostVnd": -60000 }
    } ],
    "skippedDays": [ { "date": "2027-01-11", "reason": "leg_data_missing" } ],
    "noImprovementReasons": []
  },
  "createdAt": "2026-12-17T09:50:00Z", "finishedAt": "2026-12-17T09:50:08Z" } }
```

- **Quy tắc nghiệp vụ:**
  1. `status = succeeded` ⇒ có ít nhất một `changes[]`; liệt kê theo ngày, ghi giờ cũ hoặc quán cũ (AC-LT-34.2); `delta` âm là tốt hơn.
  2. `status = no_improvement` ⇒ `changes = []` và `noImprovementReasons[] = { date, reason }` nói rõ lý do theo ngày (vd `already_optimal`, `all_pinned`, `leg_data_missing`, `past_day`); lịch giữ nguyên (AC-LT-34.5, R-05.7). App ghi "Lịch trình của bạn giữ nguyên."
  3. Ngày thiếu dữ liệu chặng nằm ở `skippedDays` và không có thay đổi (R-05.8).
  4. `summary` là số khi áp dụng **tất cả** `changes`. Khi người dùng bỏ một thay đổi, app dùng §2.3 để có số mới; không tự cộng trừ.
- **Lỗi:** `OPTIMIZE_NOT_FOUND` 404 · `TRIP_NOT_EDITOR` 403 · `AUTH_*` như [trip.md](trip.md) §2.1.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** kết quả gắn với chuyến, xoá cùng chuyến (§3 Lưu trữ).
- **Khác GĐ1:** **endpoint mới**.

### 2.3 `POST /api/app/v1/itinerary/optimizations/{optimizationId}/preview` — tính lại khi bỏ một thay đổi `[chưa có trên staging]`

- **Mục đích:** khi người dùng bỏ hoặc chọn lại một thay đổi, lấy số so sánh đúng cho tập thay đổi còn lại (AC-LT-34.3).
- **Phủ:** AC-LT-34.3.
- **Màn gọi và luồng:** RD-65e mỗi lần bật tắt một thay đổi.
- **Auth:** Bearer; Chủ chuyến, Người sửa.
- **Header:** `Authorization`.
- **Request:** `excludedChangeIds` (UUIDv7[], 0 phần tử trở lên, mỗi id thuộc lượt này).
- **Response `200`:** `{ "summary": { "before", "after" }, "includedChangeIds": [...] }`. Backend loại các thay đổi phụ thuộc vào thay đổi đã bỏ (ví dụ đổi giờ dựa trên thứ tự mới) và báo ở `includedChangeIds`; app tắt hiển thị thay đổi không còn áp dụng được `[Sang chốt 17/12/2026 — CQ-C10]`.
- **Lỗi:** `OPTIMIZE_NOT_FOUND` 404 · `OPTIMIZE_NOT_COMPLETED` 409 · `OPTIMIZE_CHANGE_NOT_FOUND` 422 (fieldError) · `TRIP_NOT_EDITOR` 403.
- **Gọi lại và đồng thời:** POST chỉ tính, không ghi; gọi lại bao nhiêu lần cũng được, không cần `Idempotency-Key`.
- **Dữ liệu và quyền riêng tư:** không có.
- **Khác GĐ1:** **endpoint mới**.

### 2.4 `POST /api/app/v1/itinerary/optimizations/{optimizationId}/apply` — áp dụng `[chưa có trên staging]`: staging áp dụng bằng `PUT …/itinerary/activities`

- **Mục đích:** đổi lịch theo các thay đổi còn lại.
- **Phủ:** AC-LT-34.4 · R-05.3, R-05.8.
- **Màn gọi và luồng:** RD-65h sau khi người dùng bấm áp dụng; thanh báo "Đã đổi lịch: <mục tiêu>" kèm Hoàn tác.
- **Auth:** Bearer; Chủ chuyến, Người sửa.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:** `excludedChangeIds` (UUIDv7[], tuỳ chọn), `itineraryVersion` (✔).
- **Response `200`:** `ItineraryResult` ([itinerary.md](itinerary.md) §3.1) với `undo` để hoàn tác cả lần áp dụng một lượt.
- **Quy tắc nghiệp vụ:**
  1. Chỉ áp dụng khi lịch vẫn đúng `itineraryVersion` của lượt; nếu đã đổi thì `409 OPTIMIZE_STALE`, **không áp dụng gì** và app chạy lại tối ưu.
  2. Lịch đổi theo đúng các thay đổi còn lại, không thêm gì khác (AC-LT-34.4). Hoạt động bị đổi tăng `version`; chặng và chi phí tính lại.
  3. Áp dụng một lượt chỉ một lần. Áp dụng lần hai cùng `Idempotency-Key` trả lại kết quả cũ.
- **Lỗi:** `OPTIMIZE_STALE` 409 · `OPTIMIZE_NOT_COMPLETED` 409 · `OPTIMIZE_NO_CHANGES_TO_APPLY` 422 (đã bỏ hết) · `OPTIMIZE_ALREADY_APPLIED` 409 (khác key, lượt đã áp dụng) · `OPTIMIZE_NOT_FOUND` 404 · `TRIP_NOT_EDITOR` 403 · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng key ⇒ cùng kết quả. Hai người áp dụng cùng lúc: một bên thắng, bên kia `OPTIMIZE_STALE` hoặc `OPTIMIZE_ALREADY_APPLIED`.
- **Dữ liệu và quyền riêng tư:** không có.
- **Khác GĐ1:** **endpoint mới**. Mọi thay đổi vào nhật ký của chuyến (R-07.6) `[vai trò và nhật ký khai ở collab.md]`.

## 3. Mô hình dữ liệu

### 3.1 `Optimization`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | |
| `tripId` | UUIDv7 | — | | thường | |
| `goal` | enum | — | | thường | `nearer` · `cheaper` · `reorder` |
| `itineraryVersion` | integer | — | | thường | Bản lịch lượt này tính trên đó |
| `status` | enum | — | | thường | `queued` · `running` · `succeeded` · `no_improvement` · `failed` · `applied` |
| `result` | `OptimizationResult` | ✔ | Chưa xong hoặc `failed` | thường | |
| `failure` | `{ code, messageVi, messageEn }` | ✔ | Không `failed` | thường | `code` ∈ §4 |
| `createdAt`, `finishedAt` | ISO UTC | — · ✔ | Chưa xong | thường | |

### 3.2 `OptimizationResult` và `OptimizationChange`

| Field | Kiểu | Null | Mô tả |
|---|---|---|---|
| `summary` | `{ before, after }` | — | Mỗi bên `{ travelMinutes: integer \| null, travelCostVnd: integer \| null }`; `null` = thiếu dữ liệu, hiện "chưa xác định" (BR-01) |
| `changes[]` | `OptimizationChange[]` | — | Rỗng khi `no_improvement` |
| `skippedDays[]` | `{ date, reason }` | — | `reason` ∈ `leg_data_missing` · `all_pinned` · `past_day` |
| `noImprovementReasons[]` | `{ date, reason }` | — | `reason` ∈ `already_optimal` · `all_pinned` · `leg_data_missing` · `past_day` |

`OptimizationChange`: `id` (UUIDv7), `date`, `kind` ∈ `reorder` · `move_time` · `swap_place` · `change_transport`, `description` (câu tiếng Việt do Backend sinh), `before`, `after` (nội dung theo `kind`: danh sách hoạt động và giờ, hoặc nơi, hoặc phương tiện), `delta` `{ travelMinutes, travelCostVnd }`.

### Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `goal` | `nearer` gần hơn · `cheaper` rẻ hơn · `reorder` sắp lại điểm dừng | AC-LT-34 |
| `Optimization.status` | `queued` · `running` · `succeeded` có thay đổi · `no_improvement` không tìm được cách tốt hơn · `failed` · `applied` đã áp dụng | R-05.7 |

App gặp giá trị lạ: README §1.1 (`kind` lạ: hiện `description`, vẫn cho chọn áp dụng hoặc bỏ).

### Vòng đời

| Từ | Sang | Do việc gì |
|---|---|---|
| (chưa có) | `queued` | §2.1 |
| `queued` | `running` | Máy chủ nhận việc |
| `running` | `succeeded` hoặc `no_improvement` | Tính xong |
| `running` | `failed` | Quá 30 giây hoặc lỗi |
| `succeeded` | `applied` | §2.4 |
| `succeeded`, `no_improvement`, `failed` | (bỏ) | Lịch đổi (version khác), hoặc xoá chuyến; `409 OPTIMIZE_STALE` khi áp dụng |

### Lỗi theo trường

Dùng khuôn `fieldErrors` của [trip.md](trip.md) §3.

### Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Lượt tối ưu và kết quả | thường | Cơ sở dữ liệu Backend | 24 giờ sau khi xong, hoặc tới khi lịch đổi `[Sang chốt 17/12/2026 — CQ-C08]` | Xoá |

Không gửi dữ liệu ra dịch vụ ngoài. Dịch vụ tuyến đường nhận toạ độ khi cần tính chặng mới (như [itinerary.md](itinerary.md) §3).

## 4. Mã lỗi

Mã chung: README §1.3. `TRIP_NOT_FOUND`, `TRIP_NOT_EDITOR`, `ITINERARY_NOT_FOUND`, `ITINERARY_VERSION_CONFLICT`: [itinerary.md](itinerary.md) §4.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `OPTIMIZE_NOT_FOUND` | 404 | Không tìm thấy lượt tối ưu. | Optimization not found. | Về lịch |
| `OPTIMIZE_ALREADY_RUNNING` | 409 | Lịch trình đang được tối ưu, vui lòng chờ. | An optimization is already running. | Theo dõi lượt đang chạy |
| `OPTIMIZE_NOT_COMPLETED` | 409 | Lượt tối ưu chưa xong. | The optimization has not completed. | Quay lại §2.2 |
| `OPTIMIZE_STALE` | 409 | Lịch trình đã đổi sau khi tính. Hãy tối ưu lại. | The itinerary changed since this was calculated. Please try again. | Chạy lại §2.1 |
| `OPTIMIZE_ALREADY_APPLIED` | 409 | Lượt này đã được áp dụng. | This optimization was already applied. | Mở lịch |
| `OPTIMIZE_NO_CHANGES_TO_APPLY` | 422 | Bạn đã bỏ hết thay đổi. | All changes were excluded. | Giữ màn |
| `OPTIMIZE_CHANGE_NOT_FOUND` | 422 (fieldError) | Thay đổi này không còn. | This change is no longer available. | Tải lại §2.2 |
| `OPTIMIZE_GOAL_INVALID` | 422 (fieldError) | Mục tiêu chưa hợp lệ. | Invalid goal. | |

Mã thất bại của lượt (`failure.code`, trong response `200`):

| Code | messageVi | messageEn | App làm gì |
|---|---|---|---|
| `OPTIMIZE_TIMEOUT` | Tính quá lâu, vui lòng thử lại. | Optimization took too long, please retry. | Nút Thử lại |
| `OPTIMIZE_INTERNAL_ERROR` | Có lỗi khi tối ưu lịch trình, vui lòng thử lại. | Something went wrong, please retry. | Nút Thử lại |

## 5. Mock

Kịch bản chọn theo `goal`, mỗi giai đoạn 1,5 giây, trừ khi ghi khác.

| Đầu vào | Kết quả |
|---|---|
| `goal = nearer` | `succeeded`, 1 thay đổi `reorder`, `delta` âm, `skippedDays` có ngày 2 `leg_data_missing` |
| `goal = cheaper` | `succeeded`, 2 thay đổi (`change_transport`, `swap_place`) |
| `goal = reorder` | `no_improvement`, `noImprovementReasons = [{ already_optimal }]` |
| Chuyến mẫu có mọi hoạt động `isPinned` | `no_improvement`, lý do `all_pinned` |
| `itineraryVersion` khác bản hiện tại | `409 ITINERARY_VERSION_CONFLICT` ở §2.1; `409 OPTIMIZE_STALE` ở §2.4 |
| Lượt thứ hai khi lượt đầu còn chạy | `409 OPTIMIZE_ALREADY_RUNNING` |
| `POST …/preview` bỏ một thay đổi | `200`, `summary.after` đổi, `includedChangeIds` ít hơn |
| `POST …/apply` bỏ hết | `422 OPTIMIZE_NO_CHANGES_TO_APPLY` |
| `POST …/apply` hợp lệ rồi hoàn tác ([itinerary.md](itinerary.md) §2.19) | `200`, lịch về như cũ |
| Bearer `mock:viewer` | `403 TRIP_NOT_EDITOR` |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.2-draft | 22/12/2026 | Khớp backend staging (Sang chốt 22/12/2026): tối ưu là một lời gọi đồng bộ trả đề xuất ngay; áp dụng và hoàn tác qua `PUT …/itinerary/activities`; §2.2, §2.3 ghi `[chưa có trên staging]`. Theo `itinerary-api.md` v0.11 §2.10 | Không. Theo contract đã ký trên staging |
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm C phần 2: bắt đầu tối ưu, trạng thái và kết quả, xem trước khi bỏ thay đổi, áp dụng. Nguồn: PRD v0.8 FR-LT-34. Chờ duyệt | Chưa. Endpoint mới, Backend chưa có |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-C07 | Tối ưu có dùng AI không? Có tính hạn mức không? | calls_ai, §1.2 | **Đã chốt 17/12/2026 (Sang):** không dùng AI, không tính hạn mức |
| CQ-C08 | Hạn chờ tối ưu và thời gian giữ kết quả | §1.2, §3 Lưu trữ | **Đã chốt 17/12/2026 như bản nháp:** 30 giây; giữ 24 giờ hoặc tới khi lịch đổi |
| CQ-C09 | Có đề xuất đổi hoạt động đã sửa tay (`isManuallyEdited`) không | §2.1 | **Đã chốt 17/12/2026 như bản nháp:** Có, người dùng quyết từng thay đổi |
| CQ-C10 | Khi bỏ một thay đổi mà thay đổi khác phụ thuộc vào nó: Backend tự bỏ theo hay báo người dùng | §2.3 | **Đã chốt 17/12/2026 như bản nháp:** Backend tự bỏ theo và báo ở `includedChangeIds` |
