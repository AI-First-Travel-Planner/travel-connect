---
version: v0.1-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-CD-57 · R-09.4, R-00.3
calls_ai: yes
---
# receipt.md — Quét hoá đơn: AI đọc ảnh để điền khoản chi (nhóm D, phần 5)

> Contract giữa app Android và Backend cho việc chụp hoặc chọn ảnh hoá đơn, AI đọc số tiền, mô tả, nhóm, ngày rồi app điền vào biểu mẫu chi tiêu (RD-54 đến 54h). **AI chỉ đọc; không tự lưu khoản chi** (R-09.4). Người dùng kiểm rồi tự lưu bằng [expense.md](expense.md) §2.3.
> Hạn mức quét hoá đơn theo ngày dùng chung cơ chế hạn mức của [plan.md](plan.md) §3.4 (loại `receipt_scan`). Thành viên và vai trò: [collab.md](collab.md). Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Contract này có gọi nhà cung cấp AI** (đọc ảnh). Dữ liệu gửi đi khai ở §3.5 để phục vụ khai Data safety. Ảnh hoá đơn là dữ liệu cá nhân. Ảnh tải lên bằng dịch vụ ảnh [media.md](media.md) (loại `receipt`, không qua kiểm nội dung).

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-CD-57 | Quét hoá đơn | Nhận ảnh, trừ lượt quét, đọc, trả kết quả, trả lượt khi không đọc được (§2.1, §2.2); số lượt quét còn (§2.3) | Chụp hoặc chọn ảnh; **điền vào các ô còn trống**; giữ số tiền đã gõ và chỉ báo số trên hoá đơn khi khác (AC-CD-57.2); đính kèm ảnh khi hết lượt (AC-CD-57.4) |

**Ngoài file này:** lưu khoản chi ở [expense.md](expense.md) §2.3. Ảnh bỏ toạ độ GPS và giới hạn 10 MB ở bước tải lên [media.md](media.md) §1.2 (AC-CD-57.5, NFR-03).

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** domain `expense`, tiền tố `/api/app/v1/expense/`. Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2.
- **Ai quét được:** `owner`, `editor` của chuyến (cùng quyền ghi chi tiêu). `viewer` nhận `403 TRIP_NOT_EDITOR`.
- **Việc chạy lâu:** gửi ảnh nhận `202` + `scanId`, app hỏi kết quả 2 giây một lần (`_conventions.md` §6, NFR-09). Quá 30 giây thì `failed` và trả lượt `[Sang chốt 17/12/2026 — CQ-D18]`.
- **Hạn mức** (R-00.3, AC-CD-57.1, 57.3, 57.4):
  - Mỗi lượt quét trừ **một lượt** `receipt_scan` lúc Backend nhận ảnh hợp lệ. Mặc định đề xuất 10 lượt mỗi ngày (chưa đo), quản trị đổi ở AD-08, đặt lại 00:00 giờ Việt Nam.
  - **Trả lại lượt** khi không đọc được số tiền (`unreadable`), ảnh không phải hoá đơn (`not_a_receipt`), AI lỗi hoặc quá hạn (`failed`).
  - **Hết lượt**: Backend từ chối quét bằng `429 RECEIPT_QUOTA_EXCEEDED`; app vẫn cho đính kèm ảnh vào khoản chi qua `receiptMediaId` ([expense.md](expense.md) §2.3), ảnh **chỉ đính kèm, không đọc** (AC-CD-57.4).
- **Không tự lưu, chỉ điền ô còn trống** (R-09.4): Backend không bao giờ tạo khoản chi từ kết quả quét. Việc "chỉ điền ô trống" là của app; Backend chỉ trả những gì đọc được.
- **Kết quả đọc là gợi ý, có thể sai.** Mỗi field có thể `null` khi không chắc, và app không hiện `0` thay cho "không đọc được" (BR-01).

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Lượt quét (`ReceiptScan`) | Một lần gửi ảnh để đọc; có mã `scanId`, trạng thái và kết quả |
| Lượt quét còn | Số lần quét còn trong ngày, `PlanQuota` loại `receipt_scan` |
| Kết quả đọc (`ReceiptResult`) | Số tiền, mô tả, nhóm chi, ngày đọc được từ ảnh |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Mở quét | RD-54 | §2.3 (số lượt còn) |
| Gửi ảnh | RD-54b, 54c | [media.md](media.md) §2.1, §2.2 tải ảnh → §2.1 |
| Chờ đọc | RD-54c | §2.2 hỏi 2 giây một lần |
| Đã đọc, điền ô | RD-54d | App điền từ `result`; người dùng sửa rồi lưu bằng [expense.md](expense.md) §2.3 |
| Không đọc được số tiền | RD-54e | §2.2 trả `unreadable` |
| Số khác số đã gõ | RD-54f | App so `result.amountVnd` với ô đã gõ |
| Ảnh không có hoá đơn | RD-54g | §2.2 trả `not_a_receipt` |
| Hết lượt | RD-54h | §2.1 trả `429`, app chỉ đính kèm ảnh |

## 2. Endpoint

### 2.1 `POST /api/app/v1/expense/trips/{tripId}/receipt-scans` — gửi ảnh hoá đơn để đọc

- **Mục đích:** bắt đầu đọc một ảnh hoá đơn, trừ một lượt quét.
- **Phủ:** AC-CD-57.1, 57.4, 57.5 · R-09.4, R-00.3.
- **Màn gọi và luồng:** RD-54b, 54c sau khi chụp hoặc chọn ảnh.
- **Auth:** Bearer; `owner`, `editor`.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `mediaId` | UUIDv7 | ✔ | Ảnh loại `receipt`, đã xử lý xong, của người gọi | PII | Ảnh hoá đơn |

```json
{ "mediaId": "01900000-0000-7000-8000-0000000e0201" }
```

- **Response `202`:** `{ "scanId": "…", "status": "queued", "quota": PlanQuota }`.
- **Quy tắc nghiệp vụ:**
  1. Thứ tự kiểm: quyền → ảnh hợp lệ → hạn mức → tạo lượt quét → gọi AI. Hết lượt thì không tạo gì.
  2. Mỗi `scanId` gắn với một ảnh. Gửi lại cùng `mediaId` với `Idempotency-Key` khác là một lượt mới, trừ thêm lượt.
  3. Ảnh được Backend bỏ toạ độ GPS trước khi gửi nhà cung cấp AI (AC-CD-57.5, NFR-03).
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `RECEIPT_QUOTA_EXCEEDED` | 429 | Hết lượt quét hôm nay. `details.resetsAt` | RD-54h: ảnh chỉ đính kèm, không đọc (AC-CD-57.4) |
| `RECEIPT_MEDIA_INVALID` | 422 | Ảnh không có, chưa xử lý xong, không phải loại `receipt`, hoặc quá 10 MB | Báo, cho chọn lại |
| `TRIP_NOT_FOUND` | 404 | Chuyến không có hoặc không phải thành viên | |
| `TRIP_NOT_EDITOR` | 403 | Người xem | Ẩn nút quét |
| `COMMON_IDEMPOTENCY_KEY_REQUIRED`, `COMMON_IDEMPOTENCY_IN_PROGRESS` | 400, 409 | | Như [trip.md](trip.md) §2.2 |

- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng `scanId`, không trừ lượt lần hai, không gọi AI lần hai.
- **Dữ liệu và quyền riêng tư:** khai ở §3.5. Ảnh và kết quả đọc là PII, không ghi log.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có `expense`, `ai`, `media` (TECH-ARCHITECTURE v0.3 §4.6, 4.8).
- **Đã chốt 17/12/2026:** CQ-D18.

### 2.2 `GET /api/app/v1/expense/receipt-scans/{scanId}` — trạng thái và kết quả đọc

- **Mục đích:** app hỏi 2 giây một lần tới khi đọc xong.
- **Phủ:** AC-CD-57.1 → 57.3 · R-00.3.
- **Màn gọi và luồng:** RD-54c, rồi RD-54d, 54e hoặc 54g.
- **Auth:** Bearer; người đã gửi lượt quét.
- **Response `200`:** `ReceiptScan` (§3.1).

```json
{ "success": true, "data": {
  "scanId": "01900000-0000-7000-8000-0000000e0301", "tripId": "01900000-0000-7000-8000-0000000b0001", "status": "succeeded",
  "result": { "amountVnd": 450000, "description": "Quán Bà Dưỡng", "category": "food", "date": "2027-01-10" },
  "quotaRefunded": false, "createdAt": "2027-01-10T13:00:00Z", "finishedAt": "2027-01-10T13:00:07Z" } }
```

- **Quy tắc nghiệp vụ:**
  1. `succeeded`: `result` có ít nhất `amountVnd`. Các field khác có thể `null` (chưa đọc được); app **chỉ điền ô còn trống** (R-09.4, AC-CD-57.1).
  2. `unreadable`: không đọc được số tiền; `result = null`, `quotaRefunded = true` (AC-CD-57.3). App hiện RD-54e.
  3. `not_a_receipt`: ảnh không có hoá đơn; `result = null`, `quotaRefunded = true`. App hiện RD-54g.
  4. `failed`: AI lỗi hoặc quá hạn; `quotaRefunded = true`. App cho gửi lại, không tự gửi lại.
  5. `result.category` chỉ lấy giá trị `category` của [expense.md](expense.md) §3.2; giá trị AI không khớp thì `null`.
  6. `result.date` ngoài khoảng ngày của chuyến vẫn trả; app tự quyết dùng hay không.
  7. Số tiền không âm và là số nguyên VND; hoá đơn ngoại tệ: `result.amountVnd = null` `[Sang chốt 17/12/2026 — CQ-D19]`.
- **Lỗi:** `RECEIPT_SCAN_NOT_FOUND` 404.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** như §2.1. Kết quả giữ 24 giờ rồi xoá; ảnh theo vòng đời khoản chi nếu được đính kèm, ngược lại xoá cùng lúc `[Sang chốt 17/12/2026 — CQ-D18]`.
- **Khác GĐ1:** **endpoint mới**.
- **Đã chốt 17/12/2026:** CQ-D19.

### 2.3 `GET /api/app/v1/expense/receipt-quota` — số lượt quét còn

- **Mục đích:** để RD-54 hiện số lượt còn và RD-54h biết giờ dùng lại.
- **Phủ:** AC-CD-57.4 · R-00.3 · AC-LT-39.1 → 39.3.
- **Màn gọi và luồng:** RD-54 khi mở.
- **Auth:** Bearer.
- **Response `200`:** `PlanQuota` ([plan.md](plan.md) §3.4) với `kind = receipt_scan`.

```json
{ "success": true, "data": { "kind": "receipt_scan", "dailyLimit": 10, "used": 4, "remaining": 6, "resetsAt": "2026-12-17T17:00:00Z" } }
```

- **Quy tắc nghiệp vụ:** chỉ để hiển thị; máy chủ kiểm lại ở §2.1. Quản trị đổi mức ở AD-08 có hiệu lực ngay, lượt đã dùng vẫn tính (AC-LT-39.5).
- **Lỗi:** `AUTH_*`.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** chỉ số đếm của chính người gọi.
- **Khác GĐ1:** **endpoint mới**.

## 3. Mô hình dữ liệu

### 3.1 `ReceiptScan`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `scanId` | UUIDv7 | — | | thường | |
| `tripId` | UUIDv7 | — | | thường | |
| `status` | enum | — | | thường | `queued` · `running` · `succeeded` · `unreadable` · `not_a_receipt` · `failed` |
| `result` | `ReceiptResult` | ✔ | Chưa xong, hoặc không đọc được | PII | §3.2 |
| `quotaRefunded` | boolean | — | | thường | Đã trả lượt |
| `createdAt`, `finishedAt` | ISO UTC | ✔ (`finishedAt`) | Chưa xong | thường | |

### 3.2 `ReceiptResult`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `amountVnd` | integer | ✔ | Không đọc được hoặc ngoại tệ | PII | Tổng tiền trên hoá đơn; **không bao giờ 0 thay cho không biết** (BR-01) |
| `description` | string | ✔ | Không đọc được | PII | Tên cửa hàng hoặc nội dung chính, ≤ 100 ký tự |
| `category` | enum | ✔ | Không đoán được | thường | Như [expense.md](expense.md) §3.2 |
| `date` | `YYYY-MM-DD` | ✔ | Không đọc được | thường | Ngày trên hoá đơn |

### 3.3 `PlanQuota`

Như [plan.md](plan.md) §3.4; `kind` thêm giá trị `receipt_scan`.

### Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `ReceiptScan.status` | `queued` chờ · `running` đang đọc · `succeeded` đã đọc · `unreadable` không đọc được số tiền · `not_a_receipt` ảnh không có hoá đơn · `failed` lỗi hoặc quá hạn | AC-CD-57.3 |
| `PlanQuota.kind` | `plan` · `assistant` · `receipt_scan` | R-00.3 |

App gặp giá trị lạ: README §1.1.

### Vòng đời

| Từ | Sang | Do việc gì |
|---|---|---|
| (không có) | `queued` | §2.1, trừ 1 lượt |
| `queued` | `running` | Backend bắt đầu đọc |
| `running` | `succeeded` | Đọc được số tiền |
| `running` | `unreadable`, `not_a_receipt`, `failed` | Trả lượt |

### Lỗi theo trường

Dùng khuôn `fieldErrors` của [trip.md](trip.md) §3.

### 3.5 Dữ liệu gửi nhà cung cấp AI — khai Data safety

| Gửi | Không gửi |
|---|---|
| Một ảnh hoá đơn, đã bỏ toạ độ GPS và dữ liệu EXIF khác | Email, mã tài khoản, tên hiển thị, thông tin chuyến (điểm đến, ngày, thành viên), vị trí thiết bị, khoản chi khác, ảnh khác |

Ảnh hoá đơn có thể chứa tên người, số thẻ rút gọn, số điện thoại cửa hàng. Mục "ảnh hoá đơn" **mới so với GĐ1** và cần thêm vào khai Data safety. Nhà cung cấp AI có giữ ảnh không: `[chờ xác nhận — OQ-27]`.

### Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Lượt quét và kết quả | PII | Cơ sở dữ liệu Backend | 24 giờ `[Sang chốt 17/12/2026 — CQ-D18]` | Xoá |
| Ảnh hoá đơn | PII | Kho ảnh | Như khoản chi nếu đính kèm; không đính kèm thì xoá cùng lượt quét | Như [expense.md](expense.md) §3 |
| Bộ đếm hạn mức | thường | Cơ sở dữ liệu Backend | Theo ngày | Xoá |
| Dữ liệu ở nhà cung cấp AI | xem §3.5 | Nhà cung cấp AI | Chờ OQ-27 | Không xoá được ở phía nhà cung cấp |

## 4. Mã lỗi

Mã chung: README §1.3. `TRIP_NOT_FOUND`: [trip.md](trip.md) §4. `TRIP_NOT_EDITOR`: [itinerary.md](itinerary.md) §4.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `RECEIPT_QUOTA_EXCEEDED` | 429 | Hôm nay bạn đã hết lượt quét hoá đơn. | You've used all receipt scans for today. | RD-54h, ảnh chỉ đính kèm |
| `RECEIPT_MEDIA_INVALID` | 422 | Ảnh chưa dùng được. Hãy chọn lại ảnh khác. | This photo can't be used. | Chọn lại ảnh |
| `RECEIPT_SCAN_NOT_FOUND` | 404 | Không tìm thấy lượt quét này. | Scan not found. | Về form chi tiêu |

## 5. Mock

Bearer `mock:user-a`, `mock:viewer`, `mock:quota-empty`. Mỗi lượt đọc mất 3 giây.

| Đầu vào | Kết quả |
|---|---|
| `mediaId` kết thúc `…0201` | `succeeded`, `amountVnd = 450000`, `category = food` |
| `mediaId` kết thúc `…0202` | `unreadable`, `quotaRefunded = true` |
| `mediaId` kết thúc `…0203` | `not_a_receipt`, `quotaRefunded = true` |
| `mediaId` kết thúc `…0204` | `failed`, `quotaRefunded = true` |
| `mediaId` kết thúc `…0205` | `succeeded`, `amountVnd = null` (hoá đơn ngoại tệ) |
| Bearer `mock:quota-empty` | `429 RECEIPT_QUOTA_EXCEEDED` |
| Bearer `mock:viewer` | `403 TRIP_NOT_EDITOR` |
| `GET …/receipt-quota` | `dailyLimit = 10`, `remaining` giảm sau mỗi lượt không được trả |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm D phần 5: gửi ảnh hoá đơn, kết quả đọc, hạn mức quét. Nguồn: PRD v0.8 FR-CD-57. Chờ duyệt | Chưa. Endpoint mới, gọi AI; cần khai Data safety mục ảnh hoá đơn |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-D18 | Hạn 30 giây cho một lượt quét; kết quả và ảnh không đính kèm giữ 24 giờ | §1.2, §3 | **Đã chốt 17/12/2026 như bản nháp:** 30 giây; 24 giờ |
| CQ-D19 | Hoá đơn ngoại tệ: đọc ra số tiền ngoại tệ rồi quy đổi, hay để trống | §2.2 | **Đã chốt 17/12/2026 như bản nháp:** Để trống `amountVnd`, người dùng tự nhập |
| OQ-27 | Nhà cung cấp AI có giữ ảnh gửi đến không | §3.5 | Mở, chờ ADR-E03 |
