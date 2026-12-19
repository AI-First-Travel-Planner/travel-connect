---
version: v0.1-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-CD-54, 55, 56
calls_ai: no
---
# expense.md — Chi tiêu của chuyến, chia tiền nhóm, ai đưa ai, Ví (nhóm D, phần 4)

> Contract giữa app Android và Backend cho tab Chi tiêu của chuyến (RD-22 đến 22g): ghi, sửa, xoá khoản chi, cảnh báo ngân sách 80% và 100%, xem theo ngày hoặc theo nhóm chi; chia tiền nhóm (RD-22h, 22i, 22k) gồm bảng ai đưa ai và đánh dấu đã đưa; và Ví gom chi tiêu mọi chuyến (RD-22l, RD-36).
> **Chỉ ghi lại, không chuyển tiền** (R-09.8, FR-CD-54): không có thanh toán, không có cổng ngân hàng.
> Quét hoá đơn để điền khoản chi ở [receipt.md](receipt.md). Thành viên chuyến, người chỉ có tên ở [collab.md](collab.md). Ngân sách chi tiêu là `spendingBudgetVnd` của chuyến, riêng với `budgetVnd` là ngân sách lịch cho AI ([trip.md](trip.md) §2.5). Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Contract này không gọi AI.** Ảnh hoá đơn đính kèm tải lên bằng dịch vụ ảnh [media.md](media.md) (loại `receipt`).

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-CD-54 | Chi tiêu | Tổng hợp và cảnh báo ngân sách, danh sách, ghi, sửa, xoá khoản chi, gắn hoạt động (§2.1 → §2.5) | Hiện theo ngày hoặc theo nhóm, đổi tiền hiển thị (FR-TK-11) |
| FR-CD-55 | Chia tiền nhóm | Chia từng khoản theo ba cách, bảng ai đưa ai, đánh dấu đã đưa (§2.3, §2.6 → §2.8) | Màn nhập phần chia, đưa số người chia về chia đều khi đổi người (AC-CD-55.3) |
| FR-CD-56 | Ví | Gom chi tiêu mọi chuyến mình là thành viên (§2.9) | Hiện theo chuyến |

**Ngoài file này:**
- Đặt ngân sách cả chuyến (AC-CD-54.3): dùng `PATCH /trip/trips/{tripId}` với `spendingBudgetVnd` ([trip.md](trip.md) §2.5); chỉ Chủ chuyến sửa được thông tin chuyến (OQ-19). Tab Chi tiêu chỉ **đọc** `spendingBudgetVnd`. Hai số `budgetVnd` (lịch) và `spendingBudgetVnd` (chi tiêu) độc lập (Sang chốt 17/12/2026, CQ-D14; đổi từ đề xuất cùng một số): đổi số này không đổi số kia, app ghi rõ "Ngân sách chi tiêu" để không nhầm.
- Chi phí ước tính của lịch trình: [itinerary.md](itinerary.md) §2.17. Khác với chi tiêu thực tế ở file này.
- Quy đổi tiền ra ngoại tệ để hiển thị: [account.md](account.md) §2.17. Mọi số tiền trong contract này là VND số nguyên.

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** domain `expense`, tiền tố `/api/app/v1/expense/`. Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2. Tiền VND là số nguyên, hậu tố `Vnd` (BR, `_conventions.md` §4); Backend không làm tròn lại.
- **Ai làm được gì** (FR-CD-54 Actor, R-07.4): ghi, sửa, xoá khoản chi và đánh dấu đã đưa: `owner`, `editor`. Xem: `owner`, `editor`, `viewer`. `named_only` không có tài khoản nên không gọi API; họ chỉ xuất hiện như người trả hoặc người chia (R-07.1). Người sửa được sửa và xoá khoản chi do người khác ghi `[Sang chốt 17/12/2026 — CQ-D17]`.
- **Không chặn khi vượt ngân sách** (R-09.5, AC-CD-54.2): ghi khoản chi luôn thành công về mặt ngân sách; Backend chỉ báo ngưỡng đã chạm.
- **Sửa theo `version` từng khoản chi** (giống [trip-manage.md](trip-manage.md) §2.7): hai người sửa cùng một khoản ⇒ `409 EXPENSE_VERSION_CONFLICT`.
- **Chia tiền** (R-09.8):
  - Có ba cách chia: `equal` chia đều, `shares` chia theo phần (mỗi người một số phần nguyên ≥ 1), `amounts` chia theo số tiền (tổng phải bằng khoản chi).
  - Phần dư khi chia không hết (đơn vị đồng) **cộng cho người trả**. Người trả không nằm trong những người chia thì cộng cho **người đầu danh sách chia** (AC-CD-55.1).
  - Phải có ít nhất một người chia (AC-CD-55.1).
  - Chia theo số tiền mà tổng chưa đủ: từ chối, kèm phần còn thiếu (AC-CD-55.2).
- **Ai đưa ai bao nhiêu** (AC-CD-55.4): Backend tính số dư ròng của từng người (đã trả − phần phải chịu − tiền đã đưa/nhận ghi nhận), rồi ghép **người nợ nhiều nhất với người được nhận nhiều nhất** để ít lần đưa tiền nhất. Cùng số dư thì xếp theo mã thành viên tăng dần, để mọi thiết bị thấy cùng kết quả.
- **Thành viên đã rời**: khoản chi cũ giữ tên họ để sổ chi không lệch (AC-CD-45.7); không chọn được họ cho khoản mới. Phần họ còn nợ hoặc được nhận vẫn hiện ở bảng ai đưa ai.

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Khoản chi (`Expense`) | Một lần chi: số tiền, nhóm, ngày, người trả, cách chia |
| Nhóm chi (`category`) | Loại chi: ăn uống, đi lại, chỗ ở, vé, mua sắm, khác |
| Người trả (`paidBy`) | Thành viên đã trả tiền khoản này, có thể là người chỉ có tên |
| Phần chia (`split`) | Ai chịu bao nhiêu của khoản chi |
| Số dư ròng | Đã trả trừ phần phải chịu, cộng trừ các lần đưa tiền đã ghi; dương là được nhận, âm là còn nợ |
| Lần đưa tiền (`Payment`) | Ghi nhận "A đưa B số tiền" ngoài app; không phải chuyển tiền qua app |
| Ví | Danh sách chi tiêu của mọi chuyến mình là thành viên |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Mở Chi tiêu của chuyến | RD-22 | §2.1, §2.2 |
| Chưa có chi tiêu, chưa có ngân sách | RD-22b | §2.1 (`budget = null`); đặt ngân sách ở [trip.md](trip.md) §2.5 |
| Ghi khoản chi | RD-22c–22g | §2.3 |
| Chia tiền | RD-22h, 22i | §2.3 hoặc §2.4 với `split` |
| Chi tiêu từ một hoạt động | RD-57h | §2.3 với `activityId`; chi tiết hoạt động đọc §2.2 `activityId` |
| Ai đưa ai | RD-22k | §2.6, rồi §2.7 khi bấm đã đưa |
| Ví | RD-22l, RD-36 | §2.9 |

## 2. Endpoint

### 2.1 `GET /api/app/v1/expense/trips/{tripId}/summary` — tổng hợp chi tiêu và ngân sách

- **Mục đích:** số tổng chi, ngân sách còn lại, mức đã dùng, ngưỡng đã chạm, chi theo ngày và theo nhóm.
- **Phủ:** AC-CD-54.2, 54.3 · R-09.5.
- **Màn gọi và luồng:** RD-22 khi mở tab; RD-22b khi chưa có gì.
- **Auth:** Bearer; `owner`, `editor`, `viewer`.
- **Response `200`:** `ExpenseSummary` (§3.1).

```json
{ "success": true, "data": {
  "tripId": "01900000-0000-7000-8000-0000000b0001",
  "totalSpentVnd": 2150000, "expenseCount": 6,
  "budget": { "spendingBudgetVnd": 5000000, "usedPercent": 43, "remainingVnd": 2850000, "threshold": "none" },
  "byDay": [ { "date": "2027-01-10", "spentVnd": 1200000 }, { "date": "2027-01-11", "spentVnd": 950000 } ],
  "byCategory": [ { "category": "food", "spentVnd": 1100000 }, { "category": "transport", "spentVnd": 600000 } ]
} }
```

- **Quy tắc nghiệp vụ:**
  1. Chuyến chưa đặt ngân sách: `budget = null`, app hiện lối đặt ngân sách (AC-CD-54.3, BR-01: không hiện 0).
  2. `threshold` là `none`, `reached_80` (từ 80% tới dưới 100%), `exceeded_100` (từ 100% trở lên) (R-09.5). `usedPercent` làm tròn xuống, có thể trên 100.
  3. `byDay` chỉ gồm ngày có chi; khoản chi không có ngày dùng ngày ghi.
  4. Chưa có khoản nào: `expenseCount = 0`, `totalSpentVnd = 0`; đây là **không có chi**, không phải "không biết" nên 0 là đúng.
- **Lỗi:** `TRIP_NOT_FOUND` 404.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** tổng tiền theo chuyến là dữ liệu cá nhân của nhóm, không ghi log.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có module `expense` (TECH-ARCHITECTURE v0.3 §4.11).

### 2.2 `GET /api/app/v1/expense/trips/{tripId}/expenses` — danh sách khoản chi

- **Mục đích:** hiện từng khoản chi, lọc theo ngày, nhóm hoặc hoạt động.
- **Phủ:** AC-CD-54.1, 54.4.
- **Màn gọi và luồng:** RD-22 (xem theo ngày hoặc nhóm); chi tiết hoạt động RD-57h.
- **Auth:** Bearer; `owner`, `editor`, `viewer`.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| query | `date` | `YYYY-MM-DD` | — | | thường | Lọc theo ngày |
| query | `category` | enum | — | Xem §3.2 | thường | Lọc theo nhóm chi |
| query | `activityId` | UUIDv7 | — | Hoạt động của chuyến | thường | Lọc khoản gắn hoạt động |
| query | `limit` | integer | — | 1–100, mặc định 50 | thường | |
| query | `offset` | integer | — | ≥ 0 | thường | |

- **Response `200`:** danh sách `Expense` (§3.2) theo ngày giảm dần, rồi lúc ghi giảm dần, kèm `pagination`.

```json
{ "success": true, "data": [
  { "id": "01900000-0000-7000-8000-0000000e1001", "amountVnd": 450000, "category": "food", "description": "Bữa tối Quán Bà Dưỡng",
    "date": "2027-01-10", "paidBy": { "memberId": "01900000-0000-7000-8000-0000000c0001", "displayName": "Lan" },
    "split": { "mode": "equal", "parts": [
      { "memberId": "01900000-0000-7000-8000-0000000c0001", "displayName": "Lan", "amountVnd": 150000 },
      { "memberId": "01900000-0000-7000-8000-0000000c0002", "displayName": "Minh", "amountVnd": 150000 },
      { "memberId": "01900000-0000-7000-8000-0000000c0003", "displayName": "Bà ngoại", "amountVnd": 150000 } ] },
    "activityId": "01900000-0000-7000-8000-0000000a1004", "receiptUrl": null,
    "createdBy": { "accountId": "01900000-0000-7000-8000-000000000a01", "displayName": "Lan" },
    "createdAt": "2027-01-10T13:00:00Z", "version": 1 }
], "pagination": { "limit": 50, "offset": 0, "total": 1 } }
```

- **Quy tắc nghiệp vụ:** `description` là tên nhóm chi nếu người dùng để trống lúc ghi (AC-CD-54.1); Backend lưu chữ đó để mọi máy hiện giống nhau. Khoản chi gắn hoạt động đã bị xoá khỏi lịch: `activityId = null`, khoản chi vẫn giữ.
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `EXPENSE_QUERY_INVALID` 422 (fieldError tại `date`, `category`, `activityId`).
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** `description`, tên người trả và người chia là PII, không ghi log. `receiptUrl` là ảnh hoá đơn, PII (xem §3.2).
- **Khác GĐ1:** **endpoint mới**.

### 2.3 `POST /api/app/v1/expense/trips/{tripId}/expenses` — ghi khoản chi

- **Mục đích:** ghi một khoản chi kèm cách chia.
- **Phủ:** AC-CD-54.1, 54.2, 54.4 · AC-CD-55.1, 55.2 · R-09.5, R-09.8.
- **Màn gọi và luồng:** RD-22c–22g; RD-22h, 22i khi chia; RD-57h khi thêm từ hoạt động. Thanh báo ngưỡng ngân sách hiện theo `budgetAlert` trong response.
- **Auth:** Bearer; `owner`, `editor`.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `amountVnd` | integer | ✔ | 1 đến 10.000.000.000 `[Sang chốt 17/12/2026 — CQ-D16]` | thường | Số tiền |
| body | `category` | enum | ✔ | Xem §3.2 | thường | Nhóm chi (AC-CD-54.1) |
| body | `description` | string \| null | — | ≤ 100 ký tự | PII | Mô tả; trống thì lấy tên nhóm |
| body | `date` | `YYYY-MM-DD` | — | Mặc định hôm nay theo `Asia/Ho_Chi_Minh` | thường | Ngày chi |
| body | `paidByMemberId` | UUIDv7 | — | Thành viên đang trong chuyến; mặc định là người gọi | thường | Người trả |
| body | `split` | object | — | `mode` ∈ `equal` · `shares` · `amounts`; `parts[]` mỗi phần: `memberId`, và `shares` (khi `shares`) hoặc `amountVnd` (khi `amounts`); mặc định chia đều cho mọi thành viên hiện có | thường | Cách chia |
| body | `activityId` | UUIDv7 \| null | — | Hoạt động của chuyến | thường | Gắn hoạt động (AC-CD-54.4) |
| body | `receiptMediaId` | UUIDv7 \| null | — | Ảnh loại `receipt` đã xử lý | PII | Ảnh hoá đơn đính kèm |

```json
{ "amountVnd": 450000, "category": "food", "description": "Bữa tối Quán Bà Dưỡng", "date": "2027-01-10",
  "paidByMemberId": "01900000-0000-7000-8000-0000000c0001",
  "split": { "mode": "equal", "parts": [ { "memberId": "01900000-0000-7000-8000-0000000c0001" }, { "memberId": "01900000-0000-7000-8000-0000000c0002" }, { "memberId": "01900000-0000-7000-8000-0000000c0003" } ] },
  "activityId": "01900000-0000-7000-8000-0000000a1004" }
```

- **Response `201`:** `{ "expense": Expense, "summary": ExpenseSummary, "budgetAlert": { "crossed": "reached_80" | "exceeded_100" | null } }`.
- **Quy tắc nghiệp vụ:**
  1. `budgetAlert.crossed` khác `null` khi **khoản chi này làm tổng chi vừa vượt** ngưỡng 80% hoặc 100% mà trước đó chưa vượt, để app báo "Đã dùng 80% ngân sách" hoặc báo vượt đúng một lần (AC-CD-54.2). Khoản chi vẫn được lưu.
  2. `split.parts` rỗng, hoặc chỉ chứa người không hợp lệ: `422 EXPENSE_SPLIT_NO_PARTICIPANT`, app hiện "Cần ít nhất một người" (AC-CD-55.1).
  3. `mode = amounts` mà tổng khác `amountVnd`: `422 EXPENSE_SPLIT_AMOUNTS_MISMATCH` kèm `details.missingVnd` (dương là còn thiếu, âm là vượt) để app báo phần còn thiếu, chưa nhận (AC-CD-55.2).
  4. Phần dư khi chia đều hoặc chia theo phần cộng cho người trả; người trả không chia thì cộng cho người đầu danh sách chia (R-09.8, AC-CD-55.1). Backend trả `parts[].amountVnd` đã chia sẵn để mọi máy hiện cùng số.
  5. Người trả hoặc người chia không phải thành viên đang ở trong chuyến: `422 EXPENSE_MEMBER_INVALID`.
  6. `activityId` không thuộc lịch của chuyến: `422 EXPENSE_ACTIVITY_INVALID`.
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `TRIP_NOT_EDITOR` 403 · `EXPENSE_VALIDATION_FAILED` 422 (fieldError tại `amountVnd`, `category`, `date`, `description`) · `EXPENSE_SPLIT_NO_PARTICIPANT` 422 · `EXPENSE_SPLIT_AMOUNTS_MISMATCH` 422 · `EXPENSE_MEMBER_INVALID` 422 · `EXPENSE_ACTIVITY_INVALID` 422 · `MEDIA_*` · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng khoản chi, không ghi hai lần (kể cả khi gửi lại từ hàng đợi mất mạng, R-00.4).
- **Dữ liệu và quyền riêng tư:** như §2.2.
- **Khác GĐ1:** **endpoint mới**.
- **Đã chốt 17/12/2026:** CQ-D16.

### 2.4 `PATCH /api/app/v1/expense/trips/{tripId}/expenses/{expenseId}` — sửa khoản chi

- **Mục đích:** đổi số tiền, nhóm, mô tả, ngày, người trả, cách chia, hoạt động gắn.
- **Phủ:** AC-CD-54.1 · AC-CD-55.1 → 55.3.
- **Màn gọi và luồng:** RD-22e khi sửa.
- **Auth:** Bearer; `owner`, `editor` `[Sang chốt 17/12/2026 — CQ-D17]`.
- **Header:** `Authorization`. `Content-Type: application/merge-patch+json`.
- **Request:** `version` (bắt buộc) cùng field nào của §2.3 muốn đổi. Gửi `split` là thay cả cách chia; đổi `amountVnd` mà không gửi `split` ⇒ Backend chia lại **theo cách chia và danh sách người chia cũ**: `equal` và `shares` chia lại, `amounts` thì từ chối `EXPENSE_SPLIT_AMOUNTS_MISMATCH`.
- **Response `200`:** `{ "expense": Expense, "summary": ExpenseSummary, "budgetAlert": … }`, `version` tăng 1.
- **Lỗi:** `EXPENSE_NOT_FOUND` 404 · `EXPENSE_VERSION_CONFLICT` 409 (`details.currentExpense`; app tải lại, không ghi đè) · các lỗi `EXPENSE_*` như §2.3 · `TRIP_NOT_EDITOR` 403.
- **Gọi lại và đồng thời:** gửi lại cùng thân với `version` cũ ⇒ `409`; app tải lại rồi so.
- **Dữ liệu và quyền riêng tư:** như §2.2.
- **Khác GĐ1:** **endpoint mới**.

### 2.5 `DELETE /api/app/v1/expense/trips/{tripId}/expenses/{expenseId}` — xoá khoản chi

- **Mục đích:** xoá một khoản chi.
- **Phủ:** AC-CD-54.5 (báo "Đã xoá khoản chi").
- **Màn gọi và luồng:** RD-22e.
- **Auth:** Bearer; `owner`, `editor` `[Sang chốt 17/12/2026 — CQ-D17]`.
- **Response `200`:** `{ "id": "<expenseId>", "deletedAt": ISO UTC, "summary": ExpenseSummary }`.
- **Quy tắc nghiệp vụ:** xoá khoản chi làm bảng ai đưa ai tính lại. Lần đưa tiền đã ghi (§2.7) **không** bị xoá theo; nếu thành ra đưa thừa thì số dư ròng của người nhận âm và hiện ở bảng ai đưa ai như khoản phải đưa lại.
- **Lỗi:** `EXPENSE_NOT_FOUND` 404 · `TRIP_NOT_EDITOR` 403.
- **Gọi lại và đồng thời:** gọi lại ⇒ `404`; app coi là đã xoá.
- **Dữ liệu và quyền riêng tư:** xoá hẳn; ảnh hoá đơn gắn khoản chi xoá khỏi kho trong 7 ngày `[Sang chốt 17/12/2026 — CQ-D02]`.
- **Khác GĐ1:** **endpoint mới**.

### 2.6 `GET /api/app/v1/expense/trips/{tripId}/settlement` — ai đưa ai bao nhiêu

- **Mục đích:** bảng số dư và danh sách các lần đưa tiền cần làm để cả nhóm huề.
- **Phủ:** AC-CD-55.4 · R-09.8.
- **Màn gọi và luồng:** RD-22k.
- **Auth:** Bearer; `owner`, `editor`, `viewer`.
- **Response `200`:** `Settlement` (§3.3).

```json
{ "success": true, "data": {
  "balances": [
    { "memberId": "01900000-0000-7000-8000-0000000c0001", "displayName": "Lan", "netVnd": 300000 },
    { "memberId": "01900000-0000-7000-8000-0000000c0002", "displayName": "Minh", "netVnd": -150000 },
    { "memberId": "01900000-0000-7000-8000-0000000c0003", "displayName": "Bà ngoại", "netVnd": -150000 } ],
  "transfers": [
    { "fromMemberId": "01900000-0000-7000-8000-0000000c0002", "toMemberId": "01900000-0000-7000-8000-0000000c0001", "amountVnd": 150000, "paid": false, "paymentId": null },
    { "fromMemberId": "01900000-0000-7000-8000-0000000c0003", "toMemberId": "01900000-0000-7000-8000-0000000c0001", "amountVnd": 150000, "paid": false, "paymentId": null } ],
  "allSettled": false
} }
```

- **Quy tắc nghiệp vụ:**
  1. `netVnd` dương: được nhận; âm: còn nợ; tổng mọi `netVnd` bằng 0.
  2. `transfers` do Backend ghép người nợ nhiều nhất với người được nhận nhiều nhất, lặp tới hết, để ít lần đưa nhất (AC-CD-55.4). Cùng số dư thì theo mã thành viên tăng dần.
  3. Lần đưa tiền đã ghi (§2.7) được trừ vào số dư trước khi ghép; `paid = true` chỉ ở dòng khớp đúng một lần đã ghi.
  4. `allSettled = true` khi mọi `netVnd = 0`.
  5. Chuyến chưa có khoản chi nào: `balances` chỉ có `netVnd = 0`, `transfers = []`.
- **Lỗi:** `TRIP_NOT_FOUND` 404.
- **Gọi lại và đồng thời:** GET tự idempotent; kết quả đổi khi có khoản chi hoặc lần đưa tiền mới.
- **Dữ liệu và quyền riêng tư:** số tiền ai nợ ai là dữ liệu cá nhân của nhóm; không gửi sang bên thứ ba.
- **Khác GĐ1:** **endpoint mới**.

### 2.7 `POST /api/app/v1/expense/trips/{tripId}/payments` — ghi "đã đưa"

- **Mục đích:** ghi nhận một người đã đưa tiền cho người khác (đưa ngoài app).
- **Phủ:** AC-CD-55.4 · R-09.8.
- **Màn gọi và luồng:** RD-22k khi bấm "Đã đưa"; thanh báo "Đã ghi: A đưa B <số tiền>".
- **Auth:** Bearer; `owner`, `editor`.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `fromMemberId` | UUIDv7 | ✔ | Thành viên trong chuyến | thường | Người đưa |
| body | `toMemberId` | UUIDv7 | ✔ | Khác `fromMemberId` | thường | Người nhận |
| body | `amountVnd` | integer | ✔ | ≥ 1 | thường | Số tiền |

```json
{ "fromMemberId": "01900000-0000-7000-8000-0000000c0002", "toMemberId": "01900000-0000-7000-8000-0000000c0001", "amountVnd": 150000 }
```

- **Response `201`:** `{ "payment": Payment, "settlement": Settlement }`.
- **Quy tắc nghiệp vụ:** app thường gửi đúng một dòng của `transfers`, nhưng Backend nhận bất kỳ số tiền hợp lệ giữa hai thành viên (đưa một phần). Không kiểm tra người đưa có đúng người đưa không: ai trong nhóm có quyền ghi đều ghi giúp được `[Sang chốt 17/12/2026 — CQ-D17]`.
- **Lỗi:** `EXPENSE_PAYMENT_INVALID` 422 (fieldError, hai người trùng nhau, số tiền ≤ 0) · `EXPENSE_MEMBER_INVALID` 422 · `TRIP_NOT_EDITOR` 403 · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng lần đưa, không ghi hai lần.
- **Dữ liệu và quyền riêng tư:** như §2.6.
- **Khác GĐ1:** **endpoint mới**.

### 2.8 `DELETE /api/app/v1/expense/trips/{tripId}/payments/{paymentId}` — bỏ ghi "đã đưa"

- **Mục đích:** gỡ một lần đưa tiền ghi nhầm; bảng ai đưa ai tính lại.
- **Phủ:** AC-CD-55.4 `[derived]`.
- **Màn gọi và luồng:** RD-22k, bấm lại dòng đã đưa.
- **Auth:** Bearer; `owner`, `editor`.
- **Response `200`:** `{ "id": "<paymentId>", "deletedAt": ISO UTC, "settlement": Settlement }`.
- **Lỗi:** `EXPENSE_PAYMENT_NOT_FOUND` 404 · `TRIP_NOT_EDITOR` 403.
- **Gọi lại và đồng thời:** gọi lại ⇒ `404`; app coi là đã gỡ.
- **Dữ liệu và quyền riêng tư:** xoá hẳn.
- **Khác GĐ1:** **endpoint mới**.

### 2.9 `GET /api/app/v1/expense/wallet` — Ví: chi tiêu mọi chuyến

- **Mục đích:** gom chi tiêu của mọi chuyến người gọi là thành viên.
- **Phủ:** AC-CD-56.1.
- **Màn gọi và luồng:** RD-22l, RD-36; rỗng thì hiện "Chưa có chi tiêu" và "Khoản chi của mọi chuyến đi sẽ gom ở đây."
- **Auth:** Bearer.
- **Request:** query `limit` (1–50, mặc định 20), `offset`; `scope` (`all` mặc định · `mine`, chỉ phần của tôi).
- **Response `200`:** danh sách `WalletTrip` (§3.4) theo chuyến, mới nhất trước, kèm `pagination`.

```json
{ "success": true, "data": [
  { "tripId": "01900000-0000-7000-8000-0000000b0001", "title": "Đà Nẵng · Hội An", "startDate": "2027-01-10", "endDate": "2027-01-12",
    "totalSpentVnd": 2150000, "myPaidVnd": 1350000, "myShareVnd": 716667, "myNetVnd": 633333, "expenseCount": 6 }
], "pagination": { "limit": 20, "offset": 0, "total": 1 } }
```

- **Quy tắc nghiệp vụ:**
  1. Chỉ chuyến người gọi đang là thành viên có tài khoản; chuyến đã rời không hiện.
  2. `myShareVnd` là tổng phần phải chịu của người gọi trong chuyến (đã gồm phần dư theo R-09.8); `myNetVnd = myPaidVnd − myShareVnd ± các lần đưa đã ghi`.
  3. Chuyến chưa có khoản chi: không có dòng trong Ví.
- **Lỗi:** `COMMON_VALIDATION_FAILED` 422.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** chỉ số tiền của chính người gọi và tổng chuyến; không trả khoản chi chi tiết của chuyến khác (đọc bằng §2.2 trong từng chuyến).
- **Khác GĐ1:** **endpoint mới**.

## 3. Mô hình dữ liệu

### 3.1 `ExpenseSummary`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `tripId` | UUIDv7 | — | | thường | |
| `totalSpentVnd` | integer | — | | thường | Tổng chi; 0 là "chưa chi gì" |
| `expenseCount` | integer | — | | thường | |
| `budget` | object | ✔ | Chuyến chưa đặt ngân sách chi tiêu | thường | `spendingBudgetVnd`, `usedPercent`, `remainingVnd` (có thể âm), `threshold` |
| `byDay` | `{date, spentVnd}[]` | — | | thường | |
| `byCategory` | `{category, spentVnd}[]` | — | | thường | |

### 3.2 `Expense`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | |
| `amountVnd` | integer | — | | thường | |
| `category` | enum | — | | thường | `food` · `transport` · `lodging` · `tickets` · `shopping` · `other` `[Sang chốt 17/12/2026 — CQ-D15]` |
| `description` | string | — | | PII | Không bao giờ rỗng (thay bằng tên nhóm) |
| `date` | `YYYY-MM-DD` | — | | thường | |
| `paidBy` | `{memberId, displayName}` | — | | PII | |
| `split` | object | — | | thường | `mode`; `parts[]`: `memberId`, `displayName`, `amountVnd` (đã chia sẵn), và `shares` khi `mode = shares` |
| `activityId` | UUIDv7 | ✔ | Không gắn hoạt động | thường | |
| `receiptUrl` | string | ✔ | Không có ảnh | PII | https; chỉ thành viên chuyến đọc |
| `createdBy` | `{accountId, displayName}` | — | | PII | |
| `createdAt` | ISO UTC | — | | thường | |
| `version` | integer | — | | thường | |

### 3.3 `Settlement`, `Payment`

`Settlement`: `balances[]` (`memberId`, `displayName`, `netVnd`), `transfers[]` (`fromMemberId`, `toMemberId`, `amountVnd`, `paid`, `paymentId`), `allSettled`. `Payment`: `id`, `fromMemberId`, `toMemberId`, `amountVnd`, `createdBy`, `createdAt`.

### 3.4 `WalletTrip`

`tripId`, `title`, `startDate`, `endDate` (`null` nếu chưa có ngày), `totalSpentVnd`, `myPaidVnd`, `myShareVnd`, `myNetVnd`, `expenseCount`; mọi số tiền là integer VND.

### Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `category` | `food` ăn uống · `transport` đi lại · `lodging` chỗ ở · `tickets` vé · `shopping` mua sắm · `other` khác | AC-CD-54.1 `[Sang chốt 17/12/2026 — CQ-D15]` |
| `split.mode` | `equal` chia đều · `shares` theo phần · `amounts` theo số tiền | FR-CD-55 |
| `budget.threshold` | `none` · `reached_80` · `exceeded_100` | R-09.5 |

App gặp giá trị lạ: README §1.1; `category` lạ hiện như `other`.

### Vòng đời

| Từ | Sang | Do việc gì |
|---|---|---|
| Khoản chi | Sửa (`version` + 1) | §2.4 |
| Khoản chi | Đã xoá | §2.5 |
| Lần đưa tiền | Đã ghi | §2.7 |
| Lần đưa tiền | Đã gỡ | §2.8 |

### Lỗi theo trường

Dùng khuôn `fieldErrors` của [trip.md](trip.md) §3.

### Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Khoản chi, phần chia, lần đưa tiền | PII | Cơ sở dữ liệu Backend | Tới khi xoá chuyến | Khoản chi do người đó ghi giữ lại trong chuyến chung, tên thành "Người dùng đã xoá" để sổ chi không lệch (BR-04, R-07.7); chuyến chỉ có mình người đó thì xoá cùng chuyến |
| Ảnh hoá đơn | PII | Kho ảnh | Tới khi xoá khoản chi hoặc chuyến | Như trên |

## 4. Mã lỗi

Mã chung: README §1.3. `TRIP_NOT_FOUND`: [trip.md](trip.md) §4. `TRIP_NOT_EDITOR`: [itinerary.md](itinerary.md) §4. `MEDIA_*`: [media.md](media.md) §4.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `EXPENSE_NOT_FOUND` | 404 | Không tìm thấy khoản chi này. | Expense not found. | Tải lại |
| `EXPENSE_VERSION_CONFLICT` | 409 | Khoản chi vừa được người khác sửa. | The expense was changed by someone else. | Tải lại, giữ phần đang gõ |
| `EXPENSE_VALIDATION_FAILED` | 422 (fieldError) | Khoản chi chưa hợp lệ. | The expense is invalid. | Hiện dưới ô |
| `EXPENSE_QUERY_INVALID` | 422 | Bộ lọc chưa hợp lệ. | Invalid filter. | |
| `EXPENSE_SPLIT_NO_PARTICIPANT` | 422 | Cần ít nhất một người. | At least one person is required. | Hiện dưới phần chia (AC-CD-55.1) |
| `EXPENSE_SPLIT_AMOUNTS_MISMATCH` | 422 | Tổng chia chưa khớp. Còn thiếu {missingVnd}. | The split doesn't add up. | Báo phần còn thiếu, chưa nhận (AC-CD-55.2) |
| `EXPENSE_MEMBER_INVALID` | 422 | Người này không còn trong chuyến. | This person isn't in the trip. | Chọn lại |
| `EXPENSE_ACTIVITY_INVALID` | 422 | Hoạt động này không còn trong lịch. | This activity is no longer in the itinerary. | Bỏ gắn hoạt động |
| `EXPENSE_PAYMENT_INVALID` | 422 (fieldError) | Lần đưa tiền chưa hợp lệ. | The payment is invalid. | Hiện dưới ô |
| `EXPENSE_PAYMENT_NOT_FOUND` | 404 | Không tìm thấy lần đưa tiền này. | Payment not found. | Tải lại §2.6 |

## 5. Mock

Bearer `mock:user-a` (Chủ chuyến), `mock:editor`, `mock:viewer`. Chuyến `…0b0001`: 3 thành viên (Lan, Minh, Bà ngoại), `spendingBudgetVnd = 5.000.000`, 6 khoản chi, tổng 2.150.000.

| Đầu vào | Kết quả |
|---|---|
| `GET …/summary` chuyến chưa có ngân sách | `budget = null` |
| `POST …/expenses` 100.000, chia đều 3 người, Lan trả | Lan 33.334, Minh 33.333, Bà ngoại 33.333 (phần dư cộng cho người trả) |
| `POST …/expenses` làm tổng chi từ 3.900.000 lên 4.050.000 | `201`, `budgetAlert.crossed = "reached_80"` |
| `POST …/expenses` làm tổng chi vượt 5.000.000 | `201`, `crossed = "exceeded_100"` |
| `split.parts = []` | `422 EXPENSE_SPLIT_NO_PARTICIPANT` |
| `mode = amounts`, tổng thiếu 20.000 | `422 EXPENSE_SPLIT_AMOUNTS_MISMATCH`, `details.missingVnd = 20000` |
| `PATCH` với `version` cũ | `409 EXPENSE_VERSION_CONFLICT` |
| `POST …/expenses` với `mock:viewer` | `403 TRIP_NOT_EDITOR` |
| `GET …/settlement` mẫu | 2 dòng `transfers`, mỗi dòng 150.000 |
| `POST …/payments` đúng một dòng rồi `GET …/settlement` | Dòng đó `paid = true` |
| `GET /expense/wallet` người dùng mới | `data = []` |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm D phần 4: tổng hợp và cảnh báo ngân sách, khoản chi, chia tiền ba cách, ai đưa ai, ghi đã đưa, Ví. Nguồn: PRD v0.8 FR-CD-54, 55, 56. Chờ duyệt | Chưa. Toàn bộ endpoint mới; cần module `expense` |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-D14 | Ngân sách ở tab Chi tiêu có phải `budgetVnd` của chuyến không; ai đặt | §1.1, §2.1 | **Đã chốt 17/12/2026: hai số riêng** (`budgetVnd` lịch, `spendingBudgetVnd` chi tiêu), chỉ Chủ chuyến đặt qua [trip.md](trip.md) §2.5. Khác đề xuất cùng một số |
| CQ-D15 | Danh sách nhóm chi cố định hay người dùng tự thêm | §3.2 | **Đã chốt 17/12/2026 như bản nháp:** Sáu nhóm cố định `food`, `transport`, `lodging`, `tickets`, `shopping`, `other` |
| CQ-D16 | Giới hạn số tiền một khoản chi | §2.3 | **Đã chốt 17/12/2026 như bản nháp:** Từ 1 tới 10.000.000.000 VND |
| CQ-D17 | Người sửa có sửa, xoá khoản chi do người khác ghi và ghi "đã đưa" giúp người khác không | §1.2, §2.4, §2.5, §2.7 | **Đã chốt 17/12/2026 như bản nháp:** Có |
