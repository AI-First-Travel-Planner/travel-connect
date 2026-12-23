---
version: v0.2-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-AI-19, 20, 21, 22 (kèm FR-AI-16, 17 ở phần gọi AI)
calls_ai: yes
---
# plan.md — Lên lịch bằng AI: lượt chạy, chờ, huỷ, phương án, chọn, báo, lên lịch lại (nhóm B, phần 2)

> Contract giữa app Android (bên gọi) và Backend (bên cung cấp) cho phần lên lịch bằng AI: bắt đầu một lượt lên lịch, chờ và hỏi trạng thái (RD-61), huỷ, xem hạn mức lượt, so sánh phương án và chọn (RD-62), báo phương án chưa ổn (RD-62c), lên lịch lại (RD-62 → "Bạn muốn đổi gì?").
> Phần tạo chuyến, đọc, sửa chuyến, tìm điểm đến, thứ tự điểm đến nằm ở [trip.md](trip.md). Xem và sửa lịch trình đã lưu (RD-63) nằm ở [itinerary.md](itinerary.md); sửa phương án chưa chọn (RD-63e) ở §2.8.
> Quy ước gốc: [`_conventions.md`](../../../specs/afp-ecosystem/api-contracts/_conventions.md) v0.1 (§6 thao tác chạy lâu). Quy ước chung của bộ nháp: [README.md](README.md) §1. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> Kế thừa contract GĐ1 đã ký `specs/afp-ecosystem/api-contracts/itinerary-api.md` v0.8 §2.1 → §2.6 và §3.1 → §3.8. Mỗi endpoint có dòng "Khác GĐ1" nói rõ chỗ đổi; tổng hợp ở README §3.
> **Contract này có gọi nhà cung cấp AI.** Dữ liệu gửi đi khai ở §3.8 để phục vụ khai Data safety (`_conventions.md` §8). Câu kể (`narrative`) là dữ liệu cá nhân và là thứ mới so với GĐ1.

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-AI-19 | Chờ AI lên lịch | Tạo lượt, chạy AI, báo giai đoạn, dừng quá 60 giây, huỷ, trả lượt (§2.1, §2.2, §2.3) | Màn chờ kể việc AI làm, thu nhỏ về Trang chủ, tự mở RD-62 khi xong (AC-AI-19.2 → 19.5) |
| FR-AI-20 | So sánh 3 phương án và chọn | Trả phương án đã xếp hạng, phương án thay thế kèm vi phạm, lưu phần chỉnh trước khi chọn, lưu phương án được chọn thành lịch trình (§2.4, §2.6, §2.8) | Mở sẵn phương án đầu, hộp xác nhận "Chọn …?", đóng màn khi chưa chọn (AC-AI-20.1, 20.4, 20.6) |
| FR-AI-21 | Báo phương án không phù hợp | Lưu báo cáo kèm bản chụp phương án, không báo hai lần (§2.5) | Đổi cờ thành "Đã báo phương án này" (AC-AI-21.3) |
| FR-AI-22 | Lên lịch lại | Nhận điều muốn đổi, giữ nơi đã cố định, trừ lượt của Chủ chuyến (§2.1 cùng endpoint tạo lượt) | Bảng "Bạn muốn đổi gì?", dòng "Giữ nguyên A, B và N nơi khác" (AC-AI-22.1 → 22.3) |
| FR-AI-16, 17 (phần AI) | Bắt đầu lượt từ Trang chủ hoặc form | Kiểm lượt đang chạy và hạn mức, trừ lượt (§2.1, §2.7) | Màn RD-01u "Hết lượt lên lịch hôm nay" (AC-AI-16.6) |

**Ngoài file này:**
- Thông báo "đã có 3 phương án" khi người dùng ở màn khác (AC-AI-19.5, AC-AI-19.8) cần đẩy thông báo; Backend hiện chưa có (TECH-ARCHITECTURE v0.3 §1.1). App tự hỏi §2.2 khi đang mở; thông báo đẩy thuộc contract riêng của nhóm thông báo.
- Số lượt còn của loại "trợ lý" và "quét hoá đơn" (AC-LT-39) thuộc nhóm khác; file này chỉ khai loại `plan`.

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** surface `app`; domain `planner` cho §2.1 → §2.5, §2.7 và §2.8, domain `itinerary` cho §2.6 (giữ đúng đường dẫn GĐ1); tiền tố `/api/app/v1/`.
- **Envelope, kiểu dữ liệu, xác thực:** như [trip.md](trip.md) §1.2. App hiển thị `messageVi`; `messageEn` có thể `null`.
- **Header:**

| Header | Khi nào gửi | Ghi chú |
|---|---|---|
| `Authorization: Bearer <ID token Firebase>` | Mọi endpoint | |
| `X-Correlation-Id` | Mọi lời gọi | UUIDv7 do app sinh |
| `Idempotency-Key` | POST ở §2.1, §2.5, §2.6, và POST của §2.8 | UUIDv7 mỗi lần người dùng bấm; thử lại giữ nguyên key. §2.3 không cần |

- **Kiểm quyền theo đối tượng:** tài nguyên không thuộc người gọi trả `404`, như không tồn tại (GĐ1 R-03). Lên lịch lại và huỷ lượt là việc của Chủ chuyến (OQ-19); người khác trong chuyến chung nhận `403 TRIP_NOT_OWNER` `[vai trò và nhật ký khai ở collab.md]`.
- **Hỏi trạng thái:** 2 giây một lần tới khi `status` ∈ `succeeded`, `failed`, `cancelled` (AC-AI-19.1, ADR-E03 Decision 5). Đóng rồi mở lại chuyến: lấy `jobId` từ `Trip.planning` ([trip.md](trip.md) §3.4), không gửi lại yêu cầu.
- **Một lượt chạy mỗi lúc theo từng người dùng** (R-03.1, AC-AI-16.5, AC-AI-22.6): đây là chỗ khác GĐ1, nơi giới hạn tính theo chuyến.
- **Hạn mức lượt:** loại `plan`, tính theo ngày giờ Việt Nam, đặt lại lúc 00:00 (AC-LT-39.3); mức do quản trị đổi (AD-08). Trừ một lượt khi lượt bắt đầu; trả lại khi lượt lỗi, quá 60 giây, huỷ, hoặc bị bỏ vì đổi thông tin hay xoá chuyến (R-00.3, AC-LT-39.4).

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Lượt (`PlanJob`) | Một lần AI lên lịch cho một chuyến |
| Phương án (`PlanOption`) | Một lịch trình AI đề xuất. Mỗi lượt thành công có 1 tới 3 phương án |
| Phương án thay thế | Khi không có lịch đúng hết yêu cầu, máy chủ trả đúng một phương án `kind = alternative` kèm từng chỗ chưa đúng (AC-AI-20.7) |
| Phương án chờ chọn | Phương án của lượt `succeeded`, chưa được chọn, chưa bị bỏ |
| Hạn mức lượt | Số lượt lên lịch tối đa mỗi người mỗi ngày |
| Lên lịch lại | Lượt mới cho chuyến đã có phương án hoặc đã có lịch trình, kèm điều muốn đổi |
| Nơi cố định | Hoạt động có `isPinned = true`; lượt mới giữ đúng ngày và giờ |

### 1.4 Luồng gọi theo chức năng

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Kể một câu rồi lên lịch | RD-01 → RD-61 | [trip.md](trip.md) §2.3 tạo chuyến → §2.1 tạo lượt → §2.2 hỏi 2 giây một lần → xong thì §2.4 lấy phương án |
| Tự điền rồi lên lịch | RD-31 → RD-61 | [trip.md](trip.md) §2.2 tạo chuyến → §2.1 → §2.2 → §2.4 |
| Hỏi số lượt còn | RD-01, RD-01u, RD-62f | §2.7 khi mở Trang chủ và trước khi hiện nút lên lịch lại |
| Huỷ khi đang chờ | RD-61 | §2.3, rồi §2.2 một lần nữa để lấy trạng thái cuối |
| Chọn phương án | RD-62 | §2.4 xem → §2.6 chọn |
| Báo phương án | RD-62c | §2.5 |
| Lên lịch lại | RD-62 hoặc RD-63 → bảng "Bạn muốn đổi gì?" | §2.7 kiểm còn lượt → §2.1 kèm `adjustments`, `extraNarrative` → §2.2 |

## 2. Endpoint

### 2.0 Đối chiếu backend staging (22/12/2026)

| § | Staging | Ghi chú |
|---|---|---|
| 2.1 | Có, `202` | Đã chạy thử 22/12/2026. Một lượt đang chạy **mỗi chuyến** (`409 PLANNER_JOB_ALREADY_RUNNING` + `activeJobId`), không theo người dùng như R-03.1; không có `adjustments`, `extraNarrative`, hạn mức theo ngày. Bắt buộc `Idempotency-Key` |
| 2.2 | Có | `stage`: `generating_candidates` → `validating_and_costing`; xong khoảng 11 giây ở lần thử |
| 2.3 | — | Huỷ đã gỡ ở `itinerary-api.md` v0.10 |
| 2.4 | Có | `409 PLANNER_JOB_NOT_COMPLETED` khi chưa xong; `410 PLANNER_OPTIONS_DISCARDED` sau khi đã chọn. Không có `title`, `destinationsChosenByAi`, `version` |
| 2.5 | Có | Body `{reason}` |
| 2.6 | Có, trả `201` | Body `{jobId, optionId}`; trả `Itinerary` `version = 1` |
| 2.7, 2.8 | — | Hạn mức, sửa phương án chờ chọn: chưa có |

Shape: `itinerary-api.md` v0.11 §2.1 đến §2.6, §3.1, §3.2 (đã ký). Khi vênh, theo contract đã ký.


### 2.1 `POST /api/app/v1/planner/trips/{tripId}/plan-jobs` — bắt đầu một lượt lên lịch

- **Mục đích:** tạo lượt AI cho một chuyến. Dùng cho bốn việc: lên lịch lần đầu chuyến từ câu kể, lên lịch lần đầu chuyến tự điền, thử lại sau lỗi (AC-AI-19.9) và lên lịch lại (FR-AI-22). Kết quả trả ngay `202`, phương án lấy ở §2.4 khi lượt xong.
- **Phủ:** AC-AI-16.4, 16.5, 16.8 · AC-AI-17.7 · AC-AI-19.1, 19.9 · AC-AI-22.2, 22.4 → 22.7 · R-03.1, R-03.10, R-00.3 · OQ-16, OQ-19.
- **Màn gọi và luồng:** RD-01 và RD-31 khi bấm "Lên lịch với AI"; RD-61f khi bấm "Thử lại"; bảng "Bạn muốn đổi gì?" khi bấm gửi.
- **Auth:** Bearer; chỉ Chủ chuyến.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| path | `tripId` | UUIDv7 | ✔ | Chuyến của người gọi | thường | |
| body | `adjustments` | `PlanAdjustment[]` | — | 0–5 phần tử, không trùng | thường | Điều muốn đổi ở bảng "Bạn muốn đổi gì?". Chỉ có ý nghĩa khi lên lịch lại; lần đầu bỏ trống |
| body | `extraNarrative` | string \| null | — | 1–500 ký tự sau khi bỏ khoảng trắng hai đầu `[Sang chốt 18/12/2026 — CQ-B02]` | PII | Ô "Hoặc kể thêm cho AI". Gửi kèm `narrative` đã lưu của chuyến; không ghi đè nó |

`PlanAdjustment` (§3.3): `more_relaxed` Thong thả hơn · `less_travel` Ít di chuyển · `cheaper` Tiết kiệm hơn · `more_food` Nhiều món ngon · `more_outdoor` Nhiều nơi ngoài trời.

Thân rỗng `{}` vẫn hợp lệ và là cách gọi của GĐ1.

```json
{ "adjustments": ["less_travel", "more_food"], "extraNarrative": "Sáng nào cũng muốn dậy muộn" }
```

- **Response `202`:** `PlanJob` (§3.1), `status = queued`.

```json
{ "success": true, "data": {
  "id": "01900000-0000-7000-8000-0000000c0010",
  "tripId": "01900000-0000-7000-8000-0000000b0008",
  "kind": "initial", "status": "queued", "stage": null,
  "optionCount": null, "failure": null, "cancelReason": null,
  "quotaCharged": true, "quotaRefunded": false,
  "createdAt": "2026-12-17T08:06:00Z", "startedAt": null, "finishedAt": null
} }
```

- **Quy tắc nghiệp vụ:**
  1. Thứ tự kiểm: quyền sở hữu → lượt đang chạy của người dùng → hạn mức → hợp lệ của chuyến. Chỉ khi qua cả bốn mới trừ lượt và tạo lượt (AC-AI-16.5: bị chặn vì lượt khác đang chạy thì không trừ lượt).
  2. `kind = initial` khi chuyến chưa có lịch trình; `regenerate` khi đã có. `regenerate` giữ nguyên các hoạt động `isPinned` và `isManuallyEdited` (đúng ngày và giờ), chỉ tạo lại phần còn lại (GĐ1 AC-F30.1; PRD AC-AI-22.2).
  3. Lịch trình đã lưu **chỉ đổi khi người dùng chọn phương án mới** (§2.6), không đổi ở bước này (AC-AI-22.3).
  4. Tạo lượt mới khi còn phương án chờ chọn của lượt trước: phương án cũ và các lần báo trên chúng bị bỏ (AC-AI-22.4, GĐ1 AC-F16.5).
  5. Chuyến có `destinationsPending = true` ([trip.md](trip.md) §3.4): AI tự chọn điểm đến từ `narrative` và ghi rõ trên từng phương án (§3.2 `destinationsChosenByAi`); không hỏi lại người dùng (OQ-16, đã chốt 15/12).
  6. Thiếu `travelerCount` thì AI tính tạm 1 người và phương án ghi `isTravelerCountAssumed = true` (GĐ1 §3.8). App đã hỏi số người một lần ở RD-31m trước khi gọi (AC-AI-16.7).
  7. Phương án chỉ chứa địa điểm có trong dữ liệu địa điểm của điểm đến; tính hợp lệ do bộ kiểm tất định của Backend quyết, không phải AI (GĐ1 R-01, R-06). Điểm đến `dataCoverage = limited` ([trip.md](trip.md) §3.1) có thể cho ít phương án hơn hoặc lượt `failed` với `PLANNER_PLACE_DATA_UNAVAILABLE` `[Sang chốt 17/12/2026 — CQ-B01]`.
  8. Lượt kết thúc trong 60 giây; quá thì `failed` với `PLANNER_TIMEOUT` (AC-AI-19.7, NFR-09).
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `TRIP_NOT_FOUND` | 404 | Chuyến không có hoặc của người khác | Về RD-11 |
| `TRIP_NOT_OWNER` | 403 | Người gọi không phải Chủ chuyến | Ẩn nút (AC-AI-22.7) |
| `PLANNER_JOB_ALREADY_RUNNING` | 409 | Người dùng đang có lượt chạy ở bất kỳ chuyến nào. `details.activeJobId`, `details.activeTripId` | Mở lượt đang chạy, hiện "AI đang lên lịch một chuyến khác. Bạn đợi một chút nhé" khi `activeTripId` khác chuyến này; cùng chuyến thì "Chuyến này sắp xong. Bạn đợi một chút rồi lên chuyến tiếp nhé" (AC-AI-16.5, 22.6). Không trừ lượt |
| `PLANNER_QUOTA_EXCEEDED` | 429 | Hết lượt lên lịch hôm nay. `details.resetsAt` | Mở RD-01u hoặc RD-62f (AC-AI-16.6, 22.5). Không trừ lượt |
| `PLANNER_ADJUSTMENT_INVALID` | 422 | `adjustments` có giá trị lạ, trùng, hơn 5 | Báo lỗi chung |
| `TRIP_VALIDATION_FAILED` | 422 | `extraNarrative` quá dài hoặc trống chỉ có khoảng trắng; chuyến thiếu thông tin bắt buộc để lên lịch | Đọc `fieldErrors` |
| `COMMON_IDEMPOTENCY_KEY_REQUIRED`, `COMMON_IDEMPOTENCY_IN_PROGRESS` | 400, 409 | Như [trip.md](trip.md) §2.2 | Như [trip.md](trip.md) §2.2 |
| `AUTH_TOKEN_*`, `ACCOUNT_NOT_REGISTERED` | 401, 403 | | Như [trip.md](trip.md) §2.1 |

- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng lượt, không trừ lượt lần hai, không gọi AI lần hai. Hai thiết bị bấm cùng lúc với key khác nhau: một bên thắng, bên kia nhận `409 PLANNER_JOB_ALREADY_RUNNING`.
- **Dữ liệu và quyền riêng tư:** gửi sang nhà cung cấp AI những gì khai ở §3.8. `narrative` và `extraNarrative` là PII, không ghi log.
- **Khác GĐ1:** giới hạn một lượt chạy tính **theo người dùng** (GĐ1: theo chuyến); thêm `adjustments`, `extraNarrative` vào body (thân `{}` vẫn chạy); thêm `quotaCharged`, `quotaRefunded` vào `PlanJob`; thay `COMMON_RATE_LIMITED` (chờ OQ-16 ở GĐ1) bằng `PLANNER_QUOTA_EXCEEDED`. Đổi giới hạn theo người dùng là **thay đổi hành vi**, cần CR. Hiện trạng Backend (24ed059): endpoint có, giới hạn theo chuyến, chưa có hạn mức theo ngày.
- **Đã chốt:** CQ-B05 (17/12/2026), CQ-B02 (18/12/2026).

### 2.2 `GET /api/app/v1/planner/plan-jobs/{jobId}` — trạng thái và giai đoạn

- **Mục đích:** app hỏi lượt đang ở đâu để màn chờ kể lần lượt việc AI làm, và biết khi nào mở RD-62 hoặc RD-61f.
- **Phủ:** AC-AI-19.1, 19.2, 19.4, 19.7 → 19.8 · NFR-09.
- **Màn gọi và luồng:** RD-61 hỏi 2 giây một lần khi đang mở; Trang chủ hỏi mỗi lần mở lại và khi quay từ nền.
- **Auth:** Bearer.
- **Header:** `Authorization`.
- **Response `200`:** `PlanJob` (§3.1).

```json
{ "success": true, "data": {
  "id": "01900000-0000-7000-8000-0000000c0010",
  "tripId": "01900000-0000-7000-8000-0000000b0008",
  "kind": "initial", "status": "running", "stage": "generating_candidates",
  "optionCount": null, "failure": null, "cancelReason": null,
  "quotaCharged": true, "quotaRefunded": false,
  "createdAt": "2026-12-17T08:06:00Z", "startedAt": "2026-12-17T08:06:01Z", "finishedAt": null
} }
```

Ví dụ lỗi (AI lỗi hoặc quá 60 giây; lượt đã được trả):

```json
{ "success": true, "data": {
  "id": "01900000-0000-7000-8000-0000000c0011", "tripId": "01900000-0000-7000-8000-0000000b0008",
  "kind": "initial", "status": "failed", "stage": null, "optionCount": null,
  "failure": { "code": "PLANNER_TIMEOUT", "messageVi": "Tạo lịch trình quá lâu, vui lòng thử lại.", "messageEn": "Generation took too long, please retry." },
  "cancelReason": null, "quotaCharged": true, "quotaRefunded": true,
  "createdAt": "2026-12-17T08:10:00Z", "startedAt": "2026-12-17T08:10:01Z", "finishedAt": "2026-12-17T08:11:01Z"
} }
```

- **Quy tắc nghiệp vụ:**
  1. `stage` có giá trị khi `status = running`; app kể việc theo giai đoạn, **không ghi phần trăm** (AC-AI-19.2). Giá trị lạ thì hiện chung "đang lên lịch".
  2. `failed` hoặc `cancelled` thì `quotaRefunded = true` (AC-AI-19.6, 19.7); app ghi "Lượt này không bị tính".
  3. Lượt bị bỏ vì đổi thông tin chuyến hay xoá chuyến (AC-AI-19.10, 19.11) có `status = cancelled`, `cancelReason = trip_changed`, `quotaRefunded = true`. App không báo gì thêm với trường hợp xoá chuyến.
  4. Lượt `succeeded` kèm `optionCount` 1–3. Chưa chọn thì phương án chờ ở §2.4.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `PLANNER_JOB_NOT_FOUND` | 404 | Không có lượt hoặc của người khác | Về Trang chủ |
| `AUTH_TOKEN_*`, `ACCOUNT_NOT_REGISTERED` | 401, 403 | | Như [trip.md](trip.md) §2.1 |

- **Gọi lại và đồng thời:** GET tự idempotent. Không dùng `Idempotency-Key`.
- **Dữ liệu và quyền riêng tư:** không có dữ liệu cá nhân trong response; `failure.messageVi` là câu cố định.
- **Khác GĐ1:** additive: thêm `quotaCharged`, `quotaRefunded`; ngưỡng dừng chờ chốt 60 giây (đóng OQ-22 GĐ1). Hiện trạng Backend (24ed059): endpoint có, hạn 55 giây (`PlanJobRunner`), chưa có hai field mới.

### 2.3 `POST /api/app/v1/planner/plan-jobs/{jobId}/cancel` — huỷ lượt đang chạy `[chưa có trên staging]`

- **Mục đích:** người dùng bấm Huỷ ở màn chờ. Máy chủ dừng lượt, bỏ kết quả về sau, trả lượt.
- **Phủ:** AC-AI-19.6 · R-03.5 · R-00.3. Đóng DX-03 của GĐ1: PRD bộ RD đã duyệt nút Huỷ ở màn chờ.
- **Màn gọi và luồng:** RD-61 sau khi người dùng bấm Huỷ rồi đồng ý. App gọi, rồi đọc `Trip.planning` để thấy chuyến về trạng thái "Chưa có lịch trình" hoặc giữ lịch cũ.
- **Auth:** Bearer; chỉ Chủ chuyến.
- **Header:** `Authorization`. Không cần `Idempotency-Key`.
- **Request:** không có body.
- **Response `200`:** `PlanJob` với `status = cancelled`, `cancelReason = user_request`, `quotaRefunded = true`.
- **Quy tắc nghiệp vụ:**
  1. Chuyến chưa có lịch: giữ nguyên thông tin đã nhập, `hasItinerary = false`. App báo "Đã huỷ. Chuyến đi vẫn được lưu".
  2. Chuyến đang lên lịch lại: lịch đã lưu giữ nguyên. App báo "Đã huỷ. Lịch trình cũ giữ nguyên".
  3. Kết quả AI về sau khi huỷ bị bỏ.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `PLANNER_JOB_NOT_FOUND` | 404 | | Về Trang chủ |
| `PLANNER_JOB_NOT_CANCELLABLE` | 409 | Lượt đã `succeeded` hoặc `failed` ngay trước khi bấm | Gọi §2.2 lấy trạng thái thật và đi theo kết quả đó |
| `TRIP_NOT_OWNER` | 403 | Không phải Chủ chuyến | Ẩn nút Huỷ |

- **Gọi lại và đồng thời:** huỷ lại lượt đã `cancelled` ⇒ `200` cùng dữ liệu. Huỷ đúng lúc AI vừa xong: một bên thắng; bên thua nhận `409 PLANNER_JOB_NOT_CANCELLABLE`.
- **Dữ liệu và quyền riêng tư:** không có dữ liệu mới.
- **Khác GĐ1:** endpoint đã ký ở GĐ1 §2.3 nhưng ghi "App không dựng nút Huỷ tới khi DX-03 duyệt". PRD bộ RD duyệt nút này, nên bản này **bỏ điều kiện chờ**. Thêm `quotaRefunded`. Hiện trạng Backend (24ed059): endpoint có sườn nhưng chưa làm (`PlanJobRunner` chưa có đường huỷ); cần làm trước khi app dựng nút.

### 2.4 `GET /api/app/v1/planner/plan-jobs/{jobId}/options` — phương án chờ chọn

- **Mục đích:** lấy các phương án của lượt `succeeded` để so sánh ở RD-62.
- **Phủ:** AC-AI-20.1, 20.2, 20.7 → 20.8 · AC-AI-16.8 · OQ-16 · GĐ1 F-GD1-14 → 24.
- **Màn gọi và luồng:** RD-62 khi mở. Nếu người dùng đóng rồi mở lại từ dòng "Có 3 phương án, chọn một" thì gọi lại (AC-AI-20.6).
- **Auth:** Bearer.
- **Header:** `Authorization`.
- **Request:** `limit` 1–3 (mặc định 3), `offset` 0–2. Tối đa 3 phương án nên app lấy một trang.
- **Response `200`:** danh sách `PlanOption` (§3.2) theo `rank` tăng dần, kèm `pagination`. Có ít hơn 3 phương án hợp lệ thì chỉ trả số thực có, không có phương án giả. Không có phương án hợp lệ thì trả đúng một phương án `kind = alternative`; có từ một phương án hợp lệ thì không có phương án thay thế (GĐ1 AC-F17.1, F17.4).

Ví dụ rút gọn (một phương án; `days`, `lodgingOptions`, `costEstimate` giữ hình dạng GĐ1 §3.3 → §3.8):

```jsonc
{ "success": true, "data": [ {
  "id": "01900000-0000-7000-8000-0000000f0010",
  "jobId": "01900000-0000-7000-8000-0000000c0010",
  "rank": 1, "kind": "valid", "violations": [],
  "title": "Đà Lạt thong thả, nhiều quán cà phê",
  "destinations": [ { "destinationId": "01900000-0000-7000-8000-000000000004", "name": "Đà Lạt", "order": 1, "dataCoverage": "curated" } ],
  "destinationsChosenByAi": false,
  "calendarDays": 3, "timezone": "Asia/Ho_Chi_Minh",
  "days": [ /* GĐ1 §3.3 */ ],
  "unscheduledSuggestions": [],
  "lodgingOptions": [ /* GĐ1 §3.7 */ ],
  "costEstimate": {
    "isEstimate": true, "totalVnd": 2870000, "budgetVnd": 3000000,
    "isOverBudget": false, "overBudgetVnd": 0,
    "isIncomplete": true, "excludesIntercityTransport": false, "notIncluded": ["attraction_tickets"],
    "travelerCountUsed": 2, "isTravelerCountAssumed": false,
    "categories": [ /* GĐ1 §3.8 */ ], "calculatedAt": "2026-12-17T08:06:40Z"
  },
  "createdAt": "2026-12-17T08:06:40Z"
} ], "pagination": { "limit": 3, "offset": 0, "total": 1 } }
```

Ví dụ phương án thay thế (rút gọn `violations`):

```json
{ "rank": 1, "kind": "alternative",
  "violations": [ { "activityId": "01900000-0000-7000-8000-0000000a1002", "type": "outside_opening_hours" } ] }
```

- **Quy tắc nghiệp vụ:**
  1. Thứ tự `rank` do máy chủ quyết theo GĐ1 (không vượt ngân sách lên trước; trong nhóm không vượt, tổng cao nhất đứng đầu; đều vượt thì vượt ít nhất đứng đầu). App **không xếp lại** (AC-AI-20.1).
  2. `budgetVnd = null` ([trip.md](trip.md) §3.4, chuyến từ câu kể không nhập ngân sách) thì `costEstimate.budgetVnd = null`, `isOverBudget = false`, `overBudgetVnd = 0` và không có dòng "Vượt ngân sách"; xếp hạng theo **mức hợp sở thích** thay cho tổng tiền `[Sang chốt 18/12/2026 — CQ-B07]`:
     - Sở thích dùng để so: `Trip.interests`; trống thì lấy từ hồ sơ du lịch (AC-AI-17.9).
     - Điểm = số hoạt động có ít nhất một nhãn `interestTags` trùng sở thích, chia cho số hoạt động có nhãn. Nơi không có nhãn không tính (GĐ1 `place-api.md`, AC-F34.6). Không hoạt động nào có nhãn thì điểm = 0.
     - Điểm cao đứng trước. Bằng điểm, hoặc không có sở thích nào: ít khoản "chưa gồm" hơn đứng trước, rồi tới thứ tự sinh.
     - Tính ở Backend, tất định, không hỏi AI. Chuyến **có** ngân sách giữ nguyên quy tắc 1.
  3. `destinationsChosenByAi = true` khi điểm đến của phương án do AI chọn (chuyến `destinationsPending`); app ghi rõ trên thẻ (AC-AI-16.8). Phương án khác nhau có thể có điểm đến khác nhau.
  4. Phần đã sửa tay trên phương án (RD-63e) hiện lại trên thẻ (AC-AI-20.3). Phần sửa lưu ở Backend qua §2.8 `[Sang chốt 18/12/2026 — CQ-B06]`; response của endpoint này đã gồm phần sửa. `rank` **không tính lại** sau khi sửa, để thẻ không đổi chỗ.
  5. Phương án chờ chọn giữ tới khi người dùng chọn, tạo lượt mới, đổi thông tin chuyến hay xoá chuyến. Người dùng không làm gì thì **tự bỏ sau 23:59 ngày đi** của chuyến, giờ Việt Nam `[Sang chốt 18/12/2026 — OQ-17]`; khác GĐ1 (không tự hết hạn). Chuyến chưa có lịch thì về "Chưa có lịch trình"; chuyến đã có lịch giữ lịch đang dùng. Lượt đã dùng không được trả. Lượt lên lịch lại tạo từ ngày đi trở đi: tạm giữ tới hết ngày về `[chờ xác nhận — CQ-B08]`.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `PLANNER_JOB_NOT_FOUND` | 404 | | Về Trang chủ |
| `PLANNER_JOB_NOT_COMPLETED` | 409 | Lượt chưa `succeeded` | Quay lại §2.2 |
| `PLANNER_OPTIONS_DISCARDED` | 410 | Đã chọn phương án, tạo lượt mới, đổi chuyến hoặc đã qua ngày đi | Mở chuyến để xem trạng thái hiện tại |

- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** không có dữ liệu cá nhân ngoài chuyến của chính người gọi.
- **Khác GĐ1:** additive: thêm `title`, `destinations`, `destinationsChosenByAi` vào `PlanOption`; `costEstimate.budgetVnd` nay có thể `null`. Hiện trạng Backend (24ed059): endpoint có; ba field mới chưa có và AI chưa được hỏi tên phương án hay chọn điểm đến.
- **Đã chốt 18/12/2026:** CQ-B06, CQ-B07, OQ-17. **Câu hỏi mở:** CQ-B08.

### 2.5 `POST /api/app/v1/planner/plan-jobs/{jobId}/options/{optionId}/report` — báo phương án không phù hợp

- **Mục đích:** ghi nhận người dùng thấy phương án chưa ổn, kèm lý do. Chỉ ghi nhận, không đổi gì.
- **Phủ:** AC-AI-21.1 → 21.4 · R-03.9.
- **Màn gọi và luồng:** RD-62c khi bấm "Gửi báo cáo". Không trừ lượt, không lên lịch lại.
- **Auth:** Bearer.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `reason` | string \| null | — | ≤ 1.000 ký tự | PII | Lý do. Không bắt buộc, như RD-62c `[Sang chốt 18/12/2026 — OQ-18]` |

```json
{ "reason": "Ngày 2 lịch quá dày, có chỗ đã đóng cửa." }
```

- **Response `201`** (báo lần đầu) hoặc **`200`** (đã báo phương án này, không tạo bản trùng): `{ "reportId": UUIDv7, "tripId": UUIDv7, "optionId": UUIDv7, "createdAt": ISO UTC }`.
- **Quy tắc nghiệp vụ:**
  1. Backend lưu báo cáo kèm chuyến và **bản chụp phương án** tại lúc báo, để đội dự án xem lại sau khi phương án bị bỏ. Báo cáo không đổi phương án hay lịch trình, không trừ lượt, không lên lịch lại (AC-AI-21.4).
  2. Đã có báo cáo của người dùng cho `optionId` ⇒ `200` kèm báo cáo cũ, không ghi đè `reason`, kể cả khi phương án đã bị bỏ sau lần báo đầu. Báo **lần đầu** khi phương án đã bị bỏ ⇒ `410`.
  3. `reason` **không gửi** cho nhà cung cấp AI.
  4. **Nhóm phát triển đọc báo cáo** từ cơ sở dữ liệu để cải thiện chất lượng AI; không có màn quản trị đọc báo cáo `[Sang chốt 18/12/2026 — OQ-18]`. `reason` là PII nên quyền đọc giới hạn trong nhóm phát triển.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `PLANNER_OPTION_NOT_FOUND` | 404 | | Tải lại §2.4 |
| `PLANNER_OPTIONS_DISCARDED` | 410 | Phương án đã bị bỏ, chưa có báo cáo cũ | Mở chuyến |
| `PLANNER_REPORT_INVALID` | 422 | `reason` quá dài (fieldError `PLANNER_REPORT_REASON_TOO_LONG`) | Hiện dưới ô lý do |
| `COMMON_IDEMPOTENCY_KEY_REQUIRED`, `COMMON_IDEMPOTENCY_IN_PROGRESS` | 400, 409 | | Như [trip.md](trip.md) §2.2 |

- **Gọi lại và đồng thời:** idempotent theo `Idempotency-Key` và theo cặp (tài khoản, `optionId`).
- **Dữ liệu và quyền riêng tư:** `reason` là PII, lưu cùng báo cáo; xoá khi xoá tài khoản (account.md). Không ghi log.
- **Khác GĐ1:** không về hình dạng. Chỉ thêm ghi chú OQ-18. Hiện trạng Backend (24ed059): có.

### 2.6 `POST /api/app/v1/itinerary/trips/{tripId}/itinerary/selection` — chọn phương án làm lịch trình

- **Mục đích:** người dùng chọn một phương án; nó thành lịch trình của chuyến, các phương án còn lại bị bỏ.
- **Phủ:** AC-AI-20.4, 20.5, 20.8 · R-03.8 · GĐ1 F-GD1-16, 26.
- **Màn gọi và luồng:** RD-62 sau khi đồng ý ở hộp "Chọn “<tên>”?". Thành công thì mở RD-63.
- **Auth:** Bearer; Chủ chuyến `[vai trò và nhật ký khai ở collab.md]`.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `jobId` | UUIDv7 | ✔ | Lượt `succeeded` gần nhất của chuyến | thường | |
| body | `optionId` | UUIDv7 | ✔ | Thuộc `jobId` | thường | |

- **Response `201`:** `Itinerary` (GĐ1 §3.9; nhóm C sẽ viết lại ở contract lịch trình), `version = 1` nếu chuyến chưa có lịch, hoặc `version` cũ + 1 nếu thay lịch hiện có. **`200`** nếu phương án này đã được chọn từ trước.
- **Quy tắc nghiệp vụ:**
  1. Chỉ phương án được chọn thành lịch trình; các phương án còn lại bị bỏ, không lưu (AC-AI-20.5).
  2. Lịch trình cũ (khi lên lịch lại) bị thay tại bước này, không sớm hơn (AC-AI-22.3).
  3. Chọn phương án thay thế: mỗi vi phạm thành cảnh báo trên hoạt động tương ứng (AC-AI-20.8).
  4. Sau khi chọn: `Trip.hasItinerary = true`, `itineraryMismatch = false`, `planning = null`.
  5. Chuyến có `destinationsPending = true` thì chuyến **lấy điểm đến của phương án** được chọn: `Trip.destinations` điền theo `PlanOption.destinations`, `destinationsPending = false`, `version` của chuyến tăng 1.
  6. Phần đã sửa tay trên phương án đi theo phương án khi được chọn (AC-AI-20.3, R-03.8).
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `TRIP_NOT_FOUND` | 404 | | Về RD-11 |
| `PLANNER_OPTION_NOT_FOUND` | 404 | `optionId` không thuộc `jobId` | Tải lại §2.4 |
| `PLANNER_JOB_NOT_COMPLETED` | 409 | | Quay lại §2.2 |
| `PLANNER_OPTIONS_DISCARDED` | 410 | Thiết bị khác đã chọn phương án khác, hoặc chuyến đã đổi | Tải lại lịch trình hoặc chuyến |

- **Gọi lại và đồng thời:** cùng key ⇒ cùng kết quả; khác key nhưng cùng `optionId` đã chọn ⇒ `200` lịch trình hiện tại. Hai thiết bị chọn hai phương án khác nhau cùng lúc: một bên thắng, bên kia nhận `410`.
- **Dữ liệu và quyền riêng tư:** không gửi dữ liệu ra ngoài.
- **Khác GĐ1:** thêm quy tắc 5 (chuyến lấy điểm đến của phương án), additive. Hiện trạng Backend (24ed059): endpoint có; quy tắc 5 chưa có vì chưa có `destinationsPending`.

### 2.7 `GET /api/app/v1/planner/quota` — số lượt lên lịch còn lại `[chưa có trên staging]`

- **Mục đích:** để Trang chủ và bảng lên lịch lại biết còn lượt hay không trước khi cho bấm, và hiện giờ dùng lại khi hết.
- **Phủ:** AC-AI-16.6, 22.5 · AC-LT-39.2, 39.3 · R-00.3.
- **Màn gọi và luồng:** RD-01 khi mở Trang chủ (quyết định thay ô kể bằng RD-01u); bảng "Bạn muốn đổi gì?" khi mở.
- **Auth:** Bearer.
- **Header:** `Authorization`.
- **Request:** không có tham số.
- **Response `200`:** `PlanQuota` (§3.4).

```json
{ "success": true, "data": { "kind": "plan", "dailyLimit": 5, "used": 5, "remaining": 0, "resetsAt": "2026-12-17T17:00:00Z" } }
```

- **Quy tắc nghiệp vụ:**
  1. `dailyLimit` là mức chung cho mọi người, do quản trị đổi và áp dụng ngay; lượt đã dùng hôm nay vẫn tính (AC-LT-39.5). PRD R-00.3 đề xuất mặc định 5 lần lên lịch mỗi ngày, chưa đo `[Sang chốt 17/12/2026 — CQ-B05]`.
  2. `resetsAt` là 00:00 giờ Việt Nam kế tiếp, trả bằng giờ UTC (ví dụ trên ứng với 00:00 ngày 18/12 giờ Việt Nam).
  3. Số trả chỉ để hiển thị; máy chủ vẫn kiểm lại ở §2.1. App không tự trừ.
- **Lỗi:** `AUTH_TOKEN_*`, `ACCOUNT_NOT_REGISTERED` như [trip.md](trip.md) §2.1.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** chỉ số đếm của chính người gọi.
- **Khác GĐ1:** **endpoint mới**. GĐ1 không có hạn mức theo ngày (OQ-16 mở). Hiện trạng Backend (24ed059): chưa có; cần CR và bảng đếm theo người dùng, ngày, loại (PRD Mục 5, "Hạn mức AI theo ngày").
- **Đã chốt 17/12/2026:** CQ-B05.

### 2.8 Sửa phương án chờ chọn — `/api/app/v1/planner/plan-jobs/{jobId}/options/{optionId}/itinerary/…`

- **Mục đích:** người dùng bấm "Xem và chỉnh" trên một thẻ, sửa phương án **trước khi chọn**. Phần sửa lưu ở Backend nên đóng app hay đổi máy vẫn còn (CQ-B06).
- **Phủ:** AC-AI-20.3 · R-03.8 · UF-05 ("một màn cho hai lúc").
- **Màn gọi và luồng:** RD-62 "Xem và chỉnh" → RD-63e. Dữ liệu ban đầu là phương án đã có từ §2.4. Sửa xong, bấm "Chọn phương án này" → §2.6.
- **Auth:** Bearer; chỉ Chủ chuyến, như §2.6.
- **Đường dẫn và thân:** đây là một nhóm thao tác, **không** phải contract mới cho từng thao tác. Phần đuôi đường dẫn, header, thân request, ràng buộc của mỗi thao tác **giống hệt** mục tương ứng ở [itinerary.md](itinerary.md); chỉ đổi tiền tố `/itinerary/trips/{tripId}/itinerary` thành tiền tố ở tên mục này.

| Thao tác | Phương thức và phần đuôi | Theo mục |
|---|---|---|
| Thêm hoạt động | `POST activities` | itinerary.md §2.3 |
| Sửa một hoạt động | `PATCH activities/{activityId}` | §2.4 |
| Xoá hoạt động | `DELETE activities/{activityId}` | §2.5 |
| Đổi thứ tự trong ngày | `PUT days/{date}/order` | §2.6 |
| Xếp một gợi ý vào ngày | `POST unscheduled-suggestions/{suggestionId}/schedule` | §2.7 |
| Đổi sang nơi dự phòng | `POST activities/{activityId}/backup-swap` | §2.8 |
| Xem 3 lựa chọn thay thế, thay quán hoặc chỗ ở | `GET activities/{activityId}/alternatives` · `POST activities/{activityId}/replacement` | §2.9, §2.10 |
| Chuyển ngày | `POST days/{date}/move` | §2.12 |
| Đổi phương tiện, thêm hoặc xoá chặng tự nhập | `PATCH legs/{legId}` · `POST legs` · `DELETE legs/{legId}` | §2.14 → §2.16 |
| Hoàn tác | `POST undo` | §2.19 |

Không có ở đây:
  - **Thêm ngày, xoá ngày** (itinerary.md §2.11, §2.13): hai thao tác đó đổi ngày của chuyến (CQ-C05), mà đổi ngày chuyến thì mọi phương án chờ chọn bị bỏ ([trip.md](trip.md) §2.5). App ẩn hai mục này ở RD-63e `[chờ xác nhận — CQ-B09]`.
  - **Chi phí:** đọc từ `costEstimate` của phương án trong response.

- **Response:** mã HTTP như mục tương ứng. Thân `{ "option": PlanOption, "changedActivityIds": UUIDv7[], "undo": { … } | null }`; `undo` có hình dạng như `ItineraryResult` ([itinerary.md](itinerary.md) §3.1). `GET …/alternatives` trả đúng như itinerary.md §2.9.
- **Quy tắc nghiệp vụ:**
  1. Chỉ đổi phương án được sửa; hai phương án còn lại, lịch trình đã lưu và chuyến không đổi.
  2. Backend tính lại chặng nối và `costEstimate`, trả cảnh báo như khi sửa lịch đã lưu; cảnh báo không chặn (R-05.2). **Không gọi AI, không trừ lượt.**
  3. Hoạt động đã sửa có `isManuallyEdited = true`; phần sửa đi theo phương án khi được chọn (§2.6 quy tắc 6).
  4. Phương án thay thế (`kind = alternative`): vi phạm nào đã hết sau khi sửa thì bỏ khỏi `violations`. `kind` và `rank` không đổi.
  5. Phương án bị bỏ thì phần sửa mất theo. App nhắc trước khi lên lịch lại nếu có phương án đã sửa.
- **Lỗi:** các mã của mục tương ứng ở itinerary.md (trừ `ITINERARY_NOT_FOUND`), và:

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `PLANNER_JOB_NOT_FOUND`, `PLANNER_OPTION_NOT_FOUND` | 404 | Lượt hoặc phương án không có, hoặc của người khác | Tải lại §2.4 |
| `PLANNER_JOB_NOT_COMPLETED` | 409 | Lượt chưa `succeeded` | Quay lại §2.2 |
| `PLANNER_OPTIONS_DISCARDED` | 410 | Phương án đã bị bỏ: đã chọn, lên lịch lại, đổi chuyến, qua ngày đi | Mở chuyến |
| `TRIP_NOT_OWNER` | 403 | Người gọi không phải Chủ chuyến | Ẩn nút "Xem và chỉnh" |

- **Gọi lại và đồng thời:** như itinerary.md §1.2: hai cấp phiên bản, `PlanOption.version` thay `Itinerary.version`. Chọn phương án (§2.6) và sửa cùng lúc: thao tác tới sau nhận `410`.
- **Dữ liệu và quyền riêng tư:** `note`, nơi nhập tay là PII, không ghi log. Xoá cùng phương án.
- **Khác GĐ1:** **nhóm endpoint mới**; GĐ1 chỉ sửa được lịch đã lưu. Hiện trạng Backend (24ed059): chưa có. Cần CR.
- **Đã chốt 18/12/2026:** CQ-B06. **Câu hỏi mở:** CQ-B09.

## 3. Mô hình dữ liệu

### 3.1 `PlanJob`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | |
| `tripId` | UUIDv7 | — | | thường | |
| `kind` | enum | — | | thường | `initial` · `regenerate` |
| `status` | enum | — | | thường | `queued` · `running` · `succeeded` · `failed` · `cancelled` |
| `stage` | enum | ✔ | Không đang chạy | thường | `analyzing_request` → `loading_place_data` → `generating_candidates` → `validating_and_costing` |
| `optionCount` | integer | ✔ | Chưa `succeeded` | thường | 1–3 |
| `failure` | `{ code, messageVi, messageEn }` | ✔ | Không `failed` | thường | `code` ∈ §4.2 |
| `cancelReason` | enum | ✔ | Không `cancelled` | thường | `trip_changed` · `user_request` |
| `quotaCharged` | boolean | — | | thường | Đã trừ một lượt khi tạo; luôn `true` với lượt được tạo |
| `quotaRefunded` | boolean | — | | thường | Đã trả lại lượt (`failed`, `cancelled`) |
| `source` | `{ kind, postId, authorDisplayName }` | ✔ | Lượt lên lịch thường, không dựa lịch của người khác | PII (`authorDisplayName`) | Chỉ có `kind = shared_trip` khi lượt tạo từ chuyến chia sẻ của người khác ([shared-trip.md](shared-trip.md) §2.4); RD-62 ghi "3 phương án từ lịch của <tên>" |
| `createdAt`, `startedAt`, `finishedAt` | ISO UTC | — · ✔ · ✔ | Chưa tới giai đoạn đó | thường | |

### 3.2 `PlanOption`

Giữ nguyên GĐ1 §3.2 (`id`, `jobId`, `rank`, `kind`, `violations`, `calendarDays`, `timezone`, `days`, `unscheduledSuggestions`, `lodgingOptions`, `costEstimate`, `createdAt`) và thêm:

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Nguồn | Mô tả |
|---|---|---|---|---|---|---|
| `title` | string | — | | thường | AI | Tên kiểu đi hiện trên thẻ, ≤ 60 ký tự. Backend cắt hoặc thay bằng tên mặc định nếu AI trả sai |
| `destinations` | `{ destinationId, name, order, dataCoverage }[]` | — | | thường | máy chủ | Điểm đến của phương án, 1–5 |
| `version` | integer | — | | thường | máy chủ | Phiên bản của phương án, bắt đầu từ 1, tăng mỗi lần sửa ở §2.8; gửi làm `itineraryVersion` |
| `destinationsChosenByAi` | boolean | — | | thường | máy chủ | `true` khi chuyến chưa có điểm đến và AI chọn |
| `droppedFromSource` | `{ placeName, reason }[]` | — | Rỗng khi không bỏ gì hoặc lượt không từ chuyến chia sẻ | thường | máy chủ | Hoạt động của lịch gốc không có trong phương án, kèm lý do (`over_day_count` · `over_budget` · `no_place_data` · `closed_on_date` · `conflict`); [shared-trip.md](shared-trip.md) §3.4 |
| `addedByAi` | boolean (trên từng hoạt động) | — | | thường | máy chủ | `true` cho nơi AI thêm để lấp ngày khi lịch gốc ngắn hơn số ngày mới ([shared-trip.md](shared-trip.md) §2.4 quy tắc 5); app có thể đánh dấu |

`costEstimate.budgetVnd` nay có thể `null` (§2.4 quy tắc 2).

Hoạt động và chặng trong `days` dùng hình dạng `Activity`, `Leg` của [itinerary.md](itinerary.md) §3 (có `position`, `version`), để RD-63 và RD-63e dùng chung một màn.

### 3.3 `PlanAdjustment`

Enum: `more_relaxed` Thong thả hơn · `less_travel` Ít di chuyển · `cheaper` Tiết kiệm hơn · `more_food` Nhiều món ngon · `more_outdoor` Nhiều nơi ngoài trời. App gặp giá trị lạ: bỏ mục đó, không chặn gửi.

### 3.4 `PlanQuota`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `kind` | enum | — | | thường | `plan` (loại khác thuộc nhóm khác) |
| `dailyLimit` | integer | — | | thường | Mức tối đa mỗi ngày |
| `used` | integer | — | | thường | Đã dùng hôm nay (không gồm lượt đã trả) |
| `remaining` | integer | — | | thường | `max(0, dailyLimit − used)` |
| `resetsAt` | ISO UTC | — | | thường | 00:00 giờ Việt Nam kế tiếp |

### Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `PlanJob.status` | `queued` chờ · `running` đang chạy · `succeeded` xong · `failed` lỗi · `cancelled` đã dừng | GĐ1 §3.1 |
| `PlanJob.stage` | Như bảng trên | GĐ1 §3.1 |
| `PlanOption.kind` | `valid` hợp lệ · `alternative` thay thế | GĐ1 §3.2 |
| `Violation.type` | `outside_opening_hours` · `time_overlap` | GĐ1 §3.2 |

### Vòng đời

| Từ | Sang | Do việc gì |
|---|---|---|
| (chưa có) | `queued` | §2.1 |
| `queued` | `running` | Máy chủ nhận việc |
| `running` | `succeeded` | Có từ một phương án |
| `running` | `failed` | AI lỗi, quá 60 giây, không có phương án; lượt được trả |
| `queued`, `running` | `cancelled` | §2.3 (`user_request`), hoặc đổi thông tin hay xoá chuyến (`trip_changed`); lượt được trả |
| `succeeded` | (bỏ) | Chọn phương án §2.6, tạo lượt mới §2.1, đổi thông tin chuyến, xoá chuyến, qua ngày đi (OQ-17) |

### Lỗi theo trường

Dùng khuôn `fieldErrors` của [trip.md](trip.md) §3. Ví dụ:

```json
{ "success": false, "error": {
  "code": "PLANNER_REPORT_INVALID",
  "messageVi": "Nội dung báo chưa hợp lệ.", "messageEn": "Invalid report.",
  "details": { "correlationId": "01900000-0000-7000-8000-0000000d0002",
    "fieldErrors": [ { "field": "reason", "code": "PLANNER_REPORT_REASON_TOO_LONG", "messageVi": "Lý do quá dài." } ] } } }
```

### Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Lượt, phương án chờ chọn | thường | Cơ sở dữ liệu Backend | Tới khi bỏ (§Vòng đời) | Xoá |
| `extraNarrative` | PII | Cơ sở dữ liệu Backend, cùng lượt | Cùng lượt | Xoá |
| Báo phương án (`reason`, bản chụp phương án) | PII | Cơ sở dữ liệu Backend | Cùng tài khoản | Xoá |
| Bộ đếm hạn mức theo ngày | thường | Cơ sở dữ liệu Backend | Theo ngày | Xoá |
| Dữ liệu gửi nhà cung cấp AI | xem §3.8 | Nhà cung cấp AI | Chờ OQ-27 (GĐ1) | Không xoá được ở phía nhà cung cấp `[chờ xác nhận — OQ-27]` |

### 3.8 Dữ liệu gửi nhà cung cấp AI — khai Data safety

| Gửi | Không gửi |
|---|---|
| Điểm đến và thứ tự (hoặc, khi chuyến chưa có điểm đến, **câu kể `narrative`** để AI chọn điểm đến); ngày đi, ngày về, số ngày lịch; khung giờ mỗi ngày; ngân sách (khi có); số người (hoặc 1 tạm tính); sở thích và phương tiện hiệu lực; hoạt động cố định hoặc sửa tay khi lên lịch lại; **`adjustments` và `extraNarrative`** khi lên lịch lại; danh sách địa điểm ứng viên của điểm đến (id, tên, loại, nhãn sở thích, giờ mở cửa, thời lượng, giá); id địa điểm của các phương án ở lần gọi trước trong cùng lượt khi gọi thêm vì các phương án quá giống nhau | Email, mã tài khoản, mã danh tính IdP, **tên hiển thị**, tuổi và phong cách trong hồ sơ, `reason` khi báo phương án, dữ liệu của tài khoản khác |

Hàng "Gửi" có ba mục **mới so với GĐ1**: `narrative`, `adjustments`, `extraNarrative`. Câu kể là văn bản tự do nên có thể chứa tên, nơi ở; app có dòng nhắc người dùng đừng nhập thông tin cá nhân ở cả hai ô `[Sang chốt 18/12/2026 — CQ-B02]`. Khai Data safety phải thêm mục này.

## 4. Mã lỗi

Mã chung dùng lại từ GĐ1 `account-api.md` §4.1 và README §1.3: `AUTH_TOKEN_*`, `ACCOUNT_NOT_REGISTERED`, `COMMON_IDEMPOTENCY_KEY_REQUIRED`, `COMMON_IDEMPOTENCY_IN_PROGRESS`, `COMMON_VALIDATION_FAILED`. `TRIP_NOT_FOUND`, `TRIP_NOT_OWNER`, `TRIP_VALIDATION_FAILED`: [trip.md](trip.md) §4.

### 4.1 Lỗi HTTP

| Code | HTTP | messageVi | messageEn | Khi nào | App làm gì |
|---|---|---|---|---|---|
| `PLANNER_JOB_NOT_FOUND` | 404 | Không tìm thấy lượt tạo lịch trình. | Generation job not found. | | Về Trang chủ |
| `PLANNER_JOB_ALREADY_RUNNING` | 409 | AI đang lên lịch một chuyến khác. Bạn đợi một chút nhé. | An itinerary is already being generated. | Người dùng có lượt khác đang chạy | Mở lượt đang chạy |
| `PLANNER_JOB_NOT_CANCELLABLE` | 409 | Lượt tạo đã kết thúc, không huỷ được. | The job has already finished. | | Gọi §2.2 |
| `PLANNER_JOB_NOT_COMPLETED` | 409 | Lịch trình chưa tạo xong. | The job has not completed yet. | | Quay lại §2.2 |
| `PLANNER_QUOTA_EXCEEDED` | 429 | Hết lượt lên lịch hôm nay. | You have used all planning requests for today. | Hết lượt, kèm `details.resetsAt` | Mở RD-01u hoặc RD-62f |
| `PLANNER_ADJUSTMENT_INVALID` | 422 | Điều muốn đổi chưa hợp lệ. | Invalid adjustment. | | Báo lỗi chung |
| `PLANNER_OPTION_NOT_FOUND` | 404 | Không tìm thấy phương án. | Option not found. | | Tải lại §2.4 |
| `PLANNER_OPTIONS_DISCARDED` | 410 | Các phương án này không còn. Vui lòng mở lại chuyến đi. | These options are no longer available. Please reopen the trip. | | Mở chuyến |
| `PLANNER_REPORT_INVALID` | 422 | Nội dung báo chưa hợp lệ. | Invalid report. | | Hiện dưới ô lý do |
| `PLANNER_REPORT_REASON_TOO_LONG` | 422 (fieldError) | Lý do quá dài. | Reason is too long. | | Hiện dưới ô lý do |

### 4.2 Mã thất bại của lượt (`PlanJob.failure.code`, trong response `200`)

| Code | messageVi | messageEn | App làm gì |
|---|---|---|---|
| `PLANNER_AI_UNAVAILABLE` | Chưa tạo được lịch trình do dịch vụ AI đang lỗi. Lịch trình đã lưu (nếu có) được giữ nguyên. | Could not generate itineraries: AI service error. Your saved itinerary is unchanged. | RD-61f, nút Thử lại |
| `PLANNER_TIMEOUT` | Tạo lịch trình quá lâu, vui lòng thử lại. | Generation took too long, please retry. | RD-61f |
| `PLANNER_NO_OPTION` | Chưa tạo được phương án nào cho chuyến đi này. Bạn thử đổi ngày hoặc điểm đến. | No itinerary option could be generated for this trip. | RD-61f, gợi ý đổi thông tin |
| `PLANNER_PLACE_DATA_UNAVAILABLE` | Điểm đến chưa đủ dữ liệu để tạo lịch trình. | Not enough place data for this destination yet. | RD-61f, gợi ý chọn nơi khác |
| `PLANNER_INTERNAL_ERROR` | Có lỗi khi tạo lịch trình, vui lòng thử lại. | Something went wrong, please retry. | RD-61f |

Mọi lượt `failed` đều có `quotaRefunded = true`.

## 5. Mock

Backend bật mock khi `INTEGRATION_*` đặt `mock`. Kịch bản lượt chọn theo `budgetVnd` của chuyến như GĐ1 §5; mỗi giai đoạn 1,5 giây trừ khi ghi khác.

| Điều kiện | Kết quả |
|---|---|
| `budgetVnd` khác bảng này | `succeeded`, 3 phương án `valid`; `rank 1` không vượt, `rank 3` vượt |
| `budgetVnd = 1000001` | `failed` · `PLANNER_AI_UNAVAILABLE`, `quotaRefunded = true` |
| `budgetVnd = 1000002` | `failed` · `PLANNER_NO_OPTION` |
| `budgetVnd = 1000003` | `succeeded`, đúng 1 phương án `alternative` có 2 vi phạm |
| `budgetVnd = 1000004` | Mỗi giai đoạn 10 giây (thử thu nhỏ, mở lại, huỷ) rồi `succeeded` |
| `budgetVnd = 1000005` | `succeeded`, 2 phương án |
| `budgetVnd = 1000008` | `failed` · `PLANNER_TIMEOUT` sau 60 giây |
| `budgetVnd = null` | `succeeded`, 3 phương án, `costEstimate.budgetVnd = null`, không có dòng vượt |
| Chuyến `destinationsPending = true` | `succeeded`; phương án 1 Đà Lạt, phương án 2 Đà Nẵng, phương án 3 Hội An; `destinationsChosenByAi = true` |
| Bearer `mock:quota-empty` | `GET /planner/quota` → `remaining = 0`; `POST …/plan-jobs` → `429 PLANNER_QUOTA_EXCEEDED` |
| Bearer `mock:busy` | `POST …/plan-jobs` → `409 PLANNER_JOB_ALREADY_RUNNING`, `activeTripId` khác chuyến này |
| `POST …/cancel` khi `running` | `200`, `cancelled`, `quotaRefunded = true`; lần hai cũng `200` |
| `POST …/cancel` khi `succeeded` | `409 PLANNER_JOB_NOT_CANCELLABLE` |
| Bearer `mock:viewer` của chuyến chung | `403 TRIP_NOT_OWNER` ở §2.1, §2.3 |
| `adjustments` gồm giá trị lạ | `422 PLANNER_ADJUSTMENT_INVALID` |
| `POST …/report` lần hai cùng `optionId` | `200` cùng `reportId` |
| `POST …/selection` với chuyến `destinationsPending` | `201`; `Trip.destinations` điền theo phương án, `destinationsPending = false` |
| `GET …/options` sau khi chọn | `410 PLANNER_OPTIONS_DISCARDED` |
| `GET …/options` của chuyến đã qua ngày đi | `410 PLANNER_OPTIONS_DISCARDED` |
| `GET …/options`, chuyến `budgetVnd = null`, `interests = ["food"]` | `rank 1` là phương án có tỷ lệ hoạt động nhãn `food` cao nhất |
| `PATCH …/options/{optionId}/itinerary/activities/{activityId}` đổi giờ | `200`, `option.version` tăng 1, `rank` giữ nguyên; `GET …/options` trả phần đã sửa |
| Như trên sau khi đã chọn phương án | `410 PLANNER_OPTIONS_DISCARDED` |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.2-draft | 22/12/2026 | Khớp backend staging (Sang chốt 22/12/2026), đã chạy thử luồng thật: thêm bảng đối chiếu; huỷ lượt và hạn mức ghi `[chưa có trên staging]`; một lượt mỗi chuyến (lệch R-03.1); `selection` trả `201`. Shape theo `itinerary-api.md` v0.11 | Không. Theo contract đã ký trên staging |
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm B phần 2: §2.1 tạo lượt (thêm `adjustments`, `extraNarrative`, giới hạn một lượt theo người dùng, hạn mức theo ngày), §2.2 hỏi trạng thái, §2.3 huỷ (bỏ điều kiện chờ DX-03), §2.4 phương án (thêm `title`, `destinations`, `destinationsChosenByAi`), §2.5 báo phương án, §2.6 chọn phương án (chuyến lấy điểm đến của phương án), §2.7 hạn mức lượt (mới). Nguồn: PRD v0.8 FR-AI-19 → 22; quyết định chủ dự án 17/12/2026. Chờ duyệt | Chưa. Cần CASC-E khi Backend nhận: đổi giới hạn lượt theo người dùng, hạn mức theo ngày, `narrative` gửi AI (khai Data safety) |
| v0.1-draft | 17/12/2026 | Nhóm E: thêm `PlanJob.source`, `PlanOption.droppedFromSource`, `addedByAi` cho lượt AI từ chuyến chia sẻ ([shared-trip.md](shared-trip.md) §2.4) | Chưa. Additive |
| v0.1-draft | 18/12/2026 | Sang chốt nhóm B: thêm §2.8 sửa phương án chờ chọn và `PlanOption.version` (CQ-B06); xếp hạng theo sở thích khi không có ngân sách (CQ-B07); phương án tự bỏ sau ngày đi (OQ-17); nhóm phát triển đọc báo cáo (OQ-18); dòng nhắc thông tin cá nhân (CQ-B02) | Chưa. Cần CR cho §2.8 |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-B08 | Lượt lên lịch lại tạo từ ngày đi trở đi (đang trong chuyến) thì phương án giữ tới lúc nào | §2.4 | Tới hết ngày về |
| CQ-B09 | Phương án chưa chọn có được thêm, xoá ngày không | §2.8 | Không, vì đổi ngày chuyến làm mọi phương án bị bỏ |
