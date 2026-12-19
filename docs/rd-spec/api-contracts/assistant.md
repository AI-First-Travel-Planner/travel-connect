---
version: v0.1-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-LT-37, 38, 39 (phần trợ lý)
calls_ai: yes
---
# assistant.md — Trợ lý La Cà: trò chuyện, đề xuất sửa lịch, ghi nhớ, hạn mức trợ lý (nhóm C, phần 4)

> Contract giữa app Android và Backend cho trợ lý La Cà (RD-28): hỏi đáp, gợi ý nơi nên đi, gửi ảnh để hỏi, nhờ sửa lịch kèm so trước và sau, nhiều cuộc trò chuyện, ghi nhớ sở thích, số lượt trợ lý còn.
> Sửa lịch do La Cà đề xuất đi qua cùng cơ chế sửa ở [itinerary.md](itinerary.md) (phiên bản hoạt động, hoàn tác). Công tắc "La Cà nhớ sở thích" là `assistantMemoryEnabled` ở [account.md](account.md) §2.10. Hạn mức lên lịch bằng AI ở [plan.md](plan.md) §2.7. Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Đây là tính năng mới của bộ RD, GĐ1 không có contract tương ứng.** PRD ghi hỏi đáp và gửi ảnh là "Cần CR" (FR-LT-37 Priority); sửa lịch bằng câu nói là "Should · SOW".
> **Contract này có gọi nhà cung cấp AI.** Dữ liệu gửi đi khai ở §3.8 để phục vụ khai Data safety. Câu hỏi, ảnh người dùng gửi và nội dung lịch là dữ liệu cá nhân.

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-LT-37 | Trợ lý La Cà | Nhận câu hỏi hoặc ảnh, trừ lượt, trả lời, gợi ý nơi, đề xuất sửa lịch, áp dụng khi đồng ý, lưu cuộc trò chuyện (§2.1 → §2.7) | Mở cuộc mới từ Trang chủ hoặc nói tiếp cuộc gần nhất từ một chuyến, chọn ảnh, hiện so trước và sau (AC-LT-37.1) |
| FR-LT-38 | Ghi nhớ sở thích | Liệt kê, quên từng điều, xoá hết, khôi phục (§2.8 → §2.10) | Công tắc ở Quyền riêng tư (RD-47b, 47c) là `assistantMemoryEnabled` ([account.md](account.md) §2.10) |
| FR-LT-39 | Hạn mức AI theo ngày | Số lượt trợ lý còn, trừ lượt, trả lượt (§2.11) | Khoá ô gõ và báo giờ dùng lại (RD-28k) |

**Ngoài file này:**
- Gọi La Cà trong chuyện nhóm của chuyến (FR-KP-72, R-12.3) dùng lượt trợ lý của người gọi; thuộc nhóm E.
- Quét hoá đơn có hạn mức riêng (nhóm D, RD-54h). Quản trị đổi mức ở AD-08 (nhóm F).
- Ảnh người dùng gửi tải lên bằng dịch vụ ảnh [media.md](media.md), loại `assistant_attachment` (CQ-C13 đã giải bằng file đó, chờ duyệt).

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** domain `assistant`, tiền tố `/api/app/v1/`. Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2.
- **Trả lời chạy lâu:** hỏi xong trả `202`; app hỏi kết quả 2 giây một lần tới khi xong (`_conventions.md` §6). Quá 60 giây thì `failed` và trả lượt (Sang chốt 17/12/2026, CQ-C14).
- **Chỉ đề xuất, không tự đổi lịch** (R-06.1): lịch chỉ đổi khi người dùng bấm đồng ý (§2.6).
- **Quyền sửa lịch:** chỉ Chủ chuyến và Người sửa nhận được đề xuất sửa lịch và áp dụng được (FR-LT-37 Actor). Người xem hỏi đáp được, không nhận đề xuất sửa; áp dụng nhận `403 TRIP_NOT_EDITOR` `[vai trò và nhật ký khai ở collab.md]`.
- **Cuộc chưa hỏi gì không lưu** (R-06.4): cuộc trò chuyện chỉ tồn tại sau tin đầu tiên (§2.2); mở trợ lý không tạo gì ở máy chủ.
- **Hạn mức:** loại `assistant`, tính theo ngày giờ Việt Nam, đặt lại 00:00 (AC-LT-39.3). Trừ một lượt khi nhận câu hỏi hoặc ảnh (AC-LT-37.2); **trả lại** khi AI lỗi, quá hạn hoặc La Cà không hiểu hoặc không làm được (AC-LT-37.6, AC-LT-39.4, R-06.2).

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Cuộc trò chuyện (`Conversation`) | Chuỗi tin giữa người dùng và La Cà, có thể gắn một chuyến |
| Tin (`Message`) | Một câu hỏi, ảnh, hoặc một câu trả lời. Câu trả lời có thể gồm chữ, nơi gợi ý và một đề xuất sửa lịch |
| Đề xuất sửa lịch (`ChangeProposal`) | Danh sách thay đổi kèm so trước và sau; lịch chưa đổi |
| Ghi nhớ (`Memory`) | Một điều La Cà nhớ về sở thích người dùng (vd ăn chay) |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Mở trợ lý từ Trang chủ | RD-28 | Không gọi gì; cuộc mới chưa lưu |
| Mở từ một chuyến | RD-28d | §2.1 `latest` để nói tiếp; không có thì cuộc mới chưa lưu |
| Hỏi | RD-28b, 28c | §2.2 → §2.4 hỏi 2 giây một lần |
| Xem cuộc | RD-28i, 28d | §2.1 danh sách → §2.3 chi tiết |
| Đồng ý hoặc không đồng ý đề xuất | RD-28e | §2.6 hoặc §2.7 |
| Xoá cuộc | RD-28i | §2.5, hoàn tác bằng §2.5 `restore` |
| Số lượt và ghi nhớ | RD-28h | §2.11, §2.8 |
| Quên một điều, xoá hết | RD-28h, RD-47b, 47c | §2.9, §2.10 |

## 2. Endpoint

### 2.1 `GET /api/app/v1/assistant/conversations` — danh sách cuộc trò chuyện

- **Mục đích:** liệt kê các cuộc đã lưu, hoặc lấy cuộc gần nhất của một chuyến để nói tiếp.
- **Phủ:** AC-LT-37.1, 37.7.
- **Màn gọi và luồng:** RD-28i khi mở danh sách; RD-28d khi mở từ một chuyến (`tripId` + `latest = true`).
- **Auth:** Bearer; người dùng thấy cuộc của chính mình.
- **Header:** `Authorization`.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| query | `tripId` | UUIDv7 | — | Chuyến của người gọi hoặc người gọi là thành viên | thường | Lọc cuộc về một chuyến |
| query | `latest` | boolean | — | Chỉ có nghĩa cùng `tripId` | thường | `true` ⇒ trả tối đa 1 cuộc gần nhất; không có cuộc nào thì `data = []` |
| query | `limit`, `offset` | integer | — | 1–50 (mặc định 20), ≥ 0 | thường | |

- **Response `200`:** danh sách `ConversationSummary` (§3.1) mới nhất trước, kèm `pagination`.

```json
{ "success": true, "data": [
  { "id": "01900000-0000-7000-8000-0000000d0201", "tripId": "01900000-0000-7000-8000-0000000b0001",
    "title": "Quán ăn chay ở Hội An", "lastMessageAt": "2026-12-17T10:02:00Z", "messageCount": 6 }
], "pagination": { "limit": 20, "offset": 0, "total": 1 } }
```

- **Quy tắc nghiệp vụ:** không giới hạn số cuộc; cuộc giữ tới khi người dùng xoá cuộc hoặc xoá tài khoản (AC-LT-37.7, OQ-22 Sang chốt 15/12). `title` do Backend đặt từ tin đầu (≤ 60 ký tự, PII).
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `ASSISTANT_QUERY_INVALID` 422 · `AUTH_*`, `ACCOUNT_NOT_REGISTERED` như [trip.md](trip.md) §2.1.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** `title` là PII; chỉ chủ cuộc đọc được, không ghi log.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có module `assistant` (TECH-ARCHITECTURE v0.3 §1.3, nhóm mức dựng 6).

### 2.2 `POST /api/app/v1/assistant/messages` — gửi câu hỏi hoặc ảnh

- **Mục đích:** gửi một câu hỏi hoặc ảnh. Tin đầu tiên tạo cuộc trò chuyện (R-06.4).
- **Phủ:** AC-LT-37.1 → 37.3, 37.6 · AC-LT-39.2, 39.4 · R-00.3, R-06.1, R-06.2.
- **Màn gọi và luồng:** RD-28b, 28c khi bấm gửi. Hết lượt thì app không cho gửi (RD-28k).
- **Auth:** Bearer.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `conversationId` | UUIDv7 \| null | — | Cuộc của người gọi | thường | `null` ⇒ tạo cuộc mới |
| body | `tripId` | UUIDv7 \| null | — | Chỉ khi `conversationId = null` | thường | Gắn cuộc mới với một chuyến để La Cà đọc lịch |
| body | `text` | string | ✔ nếu không có ảnh | 1–1.000 ký tự (Sang chốt 17/12/2026, CQ-C14) | PII | Câu hỏi |
| body | `attachments` | `{ mediaId }[]` | — | 0–3 ảnh, mỗi ảnh loại `assistant_attachment`, `status = ready`, của người gọi; lỗi `MEDIA_*` ở [media.md](media.md) §4 | PII (ảnh người dùng) | Ảnh đã tải lên bằng [media.md](media.md) §2.1, §2.2 |

```json
{ "conversationId": null, "tripId": "01900000-0000-7000-8000-0000000b0001",
  "text": "Dời bữa trưa ngày 2 sang quán nào gần hơn được không?", "attachments": [] }
```

- **Response `202`:** `{ "conversationId", "userMessage": Message, "reply": { "id", "status": "pending" } }` (§3.2).
- **Quy tắc nghiệp vụ:**
  1. Thứ tự kiểm: hợp lệ → hạn mức → tạo tin và cuộc → chạy AI. Hết lượt trả `429 ASSISTANT_QUOTA_EXCEEDED`, không tạo gì.
  2. Gửi cùng lúc hai câu hỏi trong một cuộc: câu thứ hai nhận `409 ASSISTANT_REPLY_PENDING` cho tới khi câu trước xong (Sang chốt 17/12/2026, CQ-C14).
  3. Khi cuộc gắn một chuyến, Backend đưa vào ngữ cảnh lịch của chuyến theo quyền người gọi (§3.8). Người xem chỉ nhận hỏi đáp, không nhận đề xuất sửa lịch.
  4. La Cà không đặt vé, không thanh toán, không làm việc ngoài khả năng: trả `status = unsupported` kèm lời giải thích và **trả lượt** (AC-LT-37.6).
  5. Ghi nhớ (§2.8): nếu `assistantMemoryEnabled = true`, La Cà có thể lưu thêm điều người dùng kể về sở thích; nếu `false` thì không ghi điều mới (AC-LT-38.3).
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `ASSISTANT_QUOTA_EXCEEDED` | 429 | Hết lượt trợ lý hôm nay. `details.resetsAt` | Khoá ô gõ, báo giờ dùng lại (RD-28k) |
| `ASSISTANT_REPLY_PENDING` | 409 | Câu trước chưa trả lời xong. `details.pendingMessageId` | Chờ |
| `ASSISTANT_MESSAGE_INVALID` | 422 (fieldError) | `text` trống khi không có ảnh, quá dài, quá 3 ảnh | Hiện dưới ô |
| `ASSISTANT_CONVERSATION_NOT_FOUND` | 404 | Cuộc không có hoặc đã xoá | Mở cuộc mới |
| `TRIP_NOT_FOUND` | 404 | Chuyến không có hoặc không phải thành viên | |
| `COMMON_IDEMPOTENCY_KEY_REQUIRED`, `COMMON_IDEMPOTENCY_IN_PROGRESS` | 400, 409 | | Như [trip.md](trip.md) §2.2 |

- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng tin, không trừ lượt lần hai, không gọi AI lần hai.
- **Dữ liệu và quyền riêng tư:** gửi sang nhà cung cấp AI những gì khai ở §3.8. `text` và ảnh là PII, không ghi log.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có.
- **Câu hỏi mở:** CQ-C13 đã giải bằng [media.md](media.md); còn các câu hỏi mở của chính file đó (CQ-M01 → M06).

### 2.3 `GET /api/app/v1/assistant/conversations/{conversationId}` — nội dung một cuộc

- **Mục đích:** lấy các tin của một cuộc để hiện ở RD-28d.
- **Phủ:** AC-LT-37.1, 37.3, 37.4.
- **Màn gọi và luồng:** RD-28d khi mở cuộc.
- **Auth:** Bearer; chủ cuộc.
- **Request:** query `limit` (1–100, mặc định 50), `before` (UUIDv7 của tin, tuỳ chọn, để lấy tin cũ hơn).
- **Response `200`:** `Conversation` (§3.1) với `messages[]` (§3.2) theo thứ tự thời gian, kèm `hasMore`.
- **Quy tắc nghiệp vụ:** tin trả lời có `blocks[]`: chữ, nơi gợi ý (tên, ảnh, lý do), đề xuất sửa lịch (§3.3). Đề xuất đã `accepted`, `declined` hay `expired` giữ nguyên trong lịch sử.
- **Lỗi:** `ASSISTANT_CONVERSATION_NOT_FOUND` 404.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** nội dung cuộc là PII, chỉ chủ cuộc đọc; thành viên khác của chuyến **không** đọc được cuộc của người khác.
- **Khác GĐ1:** **endpoint mới**.

### 2.4 `GET /api/app/v1/assistant/messages/{messageId}` — hỏi kết quả trả lời

- **Mục đích:** app hỏi 2 giây một lần tới khi câu trả lời xong.
- **Phủ:** AC-LT-37.2, 37.3, 37.6 · AC-LT-39.4.
- **Màn gọi và luồng:** RD-28b, 28c sau §2.2.
- **Auth:** Bearer; chủ cuộc.
- **Response `200`:** `Message` (§3.2) của câu trả lời, `status` ∈ `pending` · `completed` · `unsupported` · `failed`.

```jsonc
{ "success": true, "data": {
  "id": "01900000-0000-7000-8000-0000000d0211", "role": "assistant", "status": "completed",
  "quotaRefunded": false, "createdAt": "2026-12-17T10:02:08Z",
  "blocks": [
    { "type": "text", "text": "Quán B cách khách sạn 400 m, mở từ 11:00, hợp lý hơn quán hiện tại." },
    { "type": "change_proposal", "proposal": {
      "id": "01900000-0000-7000-8000-0000000d0221", "status": "pending", "tripId": "01900000-0000-7000-8000-0000000b0001",
      "baseItineraryVersion": 7,
      "changes": [ { "id": "01900000-0000-7000-8000-0000000d0231", "kind": "replace_place",
        "activityId": "01900000-0000-7000-8000-0000000a1004", "baseActivityVersion": 2, "date": "2027-01-11",
        "description": "Đổi quán trưa sang Quán B",
        "before": { "placeName": "Quán A", "startTime": "12:00" }, "after": { "placeName": "Quán B", "startTime": "12:00" } } ] } } ] } }
```

- **Quy tắc nghiệp vụ:**
  1. `unsupported`: La Cà nói rõ không làm được; lịch giữ nguyên; `quotaRefunded = true` (AC-LT-37.6, R-06.2).
  2. `failed`: AI lỗi hoặc quá hạn; `quotaRefunded = true`; app hiện lỗi và cho gửi lại (không tự gửi lại).
  3. Đề xuất sửa lịch **không** tự áp dụng; lịch chưa đổi (AC-LT-37.3, R-06.1).
- **Lỗi:** `ASSISTANT_MESSAGE_NOT_FOUND` 404.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** như §2.3.
- **Khác GĐ1:** **endpoint mới**.

### 2.5 `DELETE /api/app/v1/assistant/conversations/{conversationId}` và khôi phục — xoá cuộc

- **Mục đích:** xoá một cuộc; hoàn tác được ngắn hạn.
- **Phủ:** AC-LT-37.7.
- **Màn gọi và luồng:** RD-28i; thanh báo "Đã xoá cuộc trò chuyện" kèm Hoàn tác (5 giây ở app).
- **Auth:** Bearer; chủ cuộc.
- **Header:** `Authorization`. `DELETE` không cần `Idempotency-Key`.
- **Response `200`:** `{ "restoreToken": "…", "restorableUntil": ISO UTC }`; cuộc ẩn ngay, xoá hẳn sau 30 giây.
- **Khôi phục:** `POST /api/app/v1/assistant/conversations/{conversationId}/restore` với `restoreToken` (✔). Response `200` `ConversationSummary`. Quá hạn: `410 ASSISTANT_RESTORE_EXPIRED`.
- **Quy tắc nghiệp vụ:** xoá cuộc không trả lượt đã trừ. Đề xuất sửa lịch `pending` của cuộc bị xoá chuyển `expired`; lịch giữ nguyên.
- **Lỗi:** `ASSISTANT_CONVERSATION_NOT_FOUND` 404 · `ASSISTANT_RESTORE_EXPIRED` 410.
- **Gọi lại và đồng thời:** `DELETE` lại cuộc đã xoá ⇒ `404`; app coi là xong. `restore` cùng token hai lần ⇒ lần hai `200` cùng dữ liệu.
- **Dữ liệu và quyền riêng tư:** xoá hẳn nội dung và ảnh sau thời hạn khôi phục.
- **Khác GĐ1:** **endpoint mới**.

### 2.6 `POST /api/app/v1/assistant/proposals/{proposalId}/accept` — đồng ý đề xuất sửa lịch

- **Mục đích:** áp dụng đề xuất vào lịch.
- **Phủ:** AC-LT-37.4, 37.5 · R-06.1.
- **Màn gọi và luồng:** RD-28e khi bấm đồng ý; thanh báo "Đã đổi lịch trình" kèm Hoàn tác ([itinerary.md](itinerary.md) §2.19).
- **Auth:** Bearer; Chủ chuyến, Người sửa.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:** không có thân.
- **Response `200`:** `{ "result": ItineraryResult, "applied": [changeId…], "skipped": [ { "changeId", "reason": "activity_changed" } ] }`.
- **Quy tắc nghiệp vụ:**
  1. Chỉ áp dụng thay đổi mà hoạt động đích **chưa bị sửa** sau lúc đề xuất (`Activity.version` còn bằng `baseActivityVersion`). Phần đã sửa tay **không bị đè** (AC-LT-37.5); liệt kê ở `skipped` để app báo.
  2. Mọi thay đổi được áp dụng đi qua cùng kiểm tra như sửa tay ([itinerary.md](itinerary.md) §2.4): cảnh báo trùng giờ, chặng tính lại, `isManuallyEdited` đặt theo loại thay đổi.
  3. Đề xuất chuyển `accepted`. Không áp dụng lại lần hai.
- **Lỗi:** `ASSISTANT_PROPOSAL_NOT_FOUND` 404 · `ASSISTANT_PROPOSAL_STALE` 409 (không còn thay đổi nào áp dụng được; lịch giữ nguyên) · `ASSISTANT_PROPOSAL_NOT_PENDING` 409 (đã đồng ý, từ chối hoặc hết hạn) · `TRIP_NOT_EDITOR` 403 · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng key ⇒ cùng kết quả. Hai thiết bị cùng bấm: một bên thắng, bên kia `409 ASSISTANT_PROPOSAL_NOT_PENDING`.
- **Dữ liệu và quyền riêng tư:** không gửi dữ liệu ra ngoài; chỉ áp dụng nội dung đề xuất đã lưu.
- **Khác GĐ1:** **endpoint mới**. Mọi thay đổi vào nhật ký của chuyến (R-07.6) `[vai trò và nhật ký khai ở collab.md]`.

### 2.7 `POST /api/app/v1/assistant/proposals/{proposalId}/decline` — không đồng ý đề xuất

- **Mục đích:** ghi người dùng không đồng ý; lịch giữ nguyên.
- **Phủ:** AC-LT-37.4 (nhánh không đồng ý).
- **Màn gọi và luồng:** RD-28e khi bấm "Không đổi".
- **Auth:** Bearer; chủ cuộc.
- **Header:** `Authorization`. Không cần `Idempotency-Key`.
- **Response `200`:** `ChangeProposal` với `status = declined`.
- **Quy tắc nghiệp vụ:** không trừ, không trả lượt.
- **Lỗi:** `ASSISTANT_PROPOSAL_NOT_FOUND` 404 · `ASSISTANT_PROPOSAL_NOT_PENDING` 409.
- **Gọi lại và đồng thời:** từ chối lại ⇒ `200` cùng dữ liệu.
- **Dữ liệu và quyền riêng tư:** không có.
- **Khác GĐ1:** **endpoint mới**.

### 2.8 `GET /api/app/v1/assistant/memories` — những điều La Cà nhớ

- **Mục đích:** hiện từng điều La Cà nhớ.
- **Phủ:** AC-LT-38.1.
- **Màn gọi và luồng:** RD-28h.
- **Auth:** Bearer.
- **Response `200`:** `{ "enabled": boolean, "items": [ Memory ] }` (§3.4). `enabled` lấy từ `assistantMemoryEnabled`; tắt thì `items = []`.
- **Quy tắc nghiệp vụ:** `items` mới nhất trước, không phân trang (tối đa 100 điều (Sang chốt 17/12/2026, CQ-C15)).
- **Lỗi:** `AUTH_*`.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** ghi nhớ là sở thích cá nhân (PII), chỉ chủ đọc.
- **Khác GĐ1:** **endpoint mới**.

### 2.9 `DELETE /api/app/v1/assistant/memories/{memoryId}` — quên một điều

- **Mục đích:** xoá một điều La Cà nhớ.
- **Phủ:** AC-LT-38.1.
- **Màn gọi và luồng:** RD-28h.
- **Auth:** Bearer.
- **Response `200`:** `{ "restoreToken", "restorableUntil" }`; khôi phục bằng `POST /api/app/v1/assistant/memories/restore` (§2.10).
- **Lỗi:** `ASSISTANT_MEMORY_NOT_FOUND` 404.
- **Gọi lại và đồng thời:** xoá lại ⇒ `404`; app coi là xong.
- **Dữ liệu và quyền riêng tư:** xoá hẳn sau 30 giây.
- **Khác GĐ1:** **endpoint mới**.

### 2.10 `DELETE /api/app/v1/assistant/memories` và khôi phục — xoá hết, tắt ghi nhớ

- **Mục đích:** xoá toàn bộ ghi nhớ; dùng khi người dùng tắt ghi nhớ.
- **Phủ:** AC-LT-38.2, 38.4 · R-06.3, BR-04.
- **Màn gọi và luồng:** RD-47b, 47c khi tắt "La Cà nhớ sở thích": app gọi `DELETE` rồi `PATCH /account/me/settings` đặt `assistantMemoryEnabled = false` ([account.md](account.md) §2.10). Thanh báo "Đã tắt và xoá hết ghi nhớ" kèm Hoàn tác.
- **Auth:** Bearer.
- **Response `200`:** `{ "restoreToken", "restorableUntil" }`.
- **Khôi phục:** `POST /api/app/v1/assistant/memories/restore` với `restoreToken`; app đặt lại `assistantMemoryEnabled = true`. Quá hạn: `410 ASSISTANT_RESTORE_EXPIRED`. Token của §2.9 và §2.10 dùng chung đường dẫn này.
- **Quy tắc nghiệp vụ:** khi `assistantMemoryEnabled = false`, La Cà không ghi điều mới (AC-LT-38.3). Xoá tài khoản xoá mọi ghi nhớ (AC-LT-38.4).
- **Lỗi:** `ASSISTANT_RESTORE_EXPIRED` 410.
- **Gọi lại và đồng thời:** `DELETE` khi không còn gì ⇒ `200` với token rỗng hợp lệ; app coi là xong.
- **Dữ liệu và quyền riêng tư:** xoá hẳn sau 30 giây.
- **Khác GĐ1:** **endpoint mới**.

### 2.11 `GET /api/app/v1/assistant/quota` — số lượt trợ lý còn

- **Mục đích:** để RD-28h hiện số lượt còn và RD-28k biết giờ dùng lại.
- **Phủ:** AC-LT-39.1 → 39.3, 39.5.
- **Màn gọi và luồng:** RD-28 khi mở và sau mỗi câu trả lời.
- **Auth:** Bearer.
- **Response `200`:** `PlanQuota` ([plan.md](plan.md) §3.4) với `kind = assistant`.

```json
{ "success": true, "data": { "kind": "assistant", "dailyLimit": 30, "used": 12, "remaining": 18, "resetsAt": "2026-12-17T17:00:00Z" } }
```

- **Quy tắc nghiệp vụ:** mức mặc định đề xuất 30 câu mỗi ngày (R-00.3, chưa đo, `[Sang chốt 17/12/2026 — CQ-B05]`); quản trị đổi ở AD-08 và áp dụng ngay, lượt đã dùng vẫn tính (AC-LT-39.5). Chỉ để hiển thị; máy chủ kiểm lại ở §2.2.
- **Lỗi:** `AUTH_*`.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** chỉ số đếm của chính người gọi.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có.

## 3. Mô hình dữ liệu

### 3.1 `ConversationSummary` và `Conversation`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | |
| `tripId` | UUIDv7 | ✔ | Cuộc hỏi chung | thường | |
| `title` | string | — | | PII | ≤ 60 ký tự |
| `lastMessageAt` | ISO UTC | — | | thường | |
| `messageCount` | integer | — | | thường | |
| `messages` | `Message[]` | — | Chỉ có ở `Conversation` | PII | §3.2 |
| `hasMore` | boolean | — | Chỉ có ở `Conversation` | thường | Còn tin cũ hơn |

### 3.2 `Message`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | |
| `role` | enum | — | | thường | `user` · `assistant` |
| `status` | enum | — | | thường | `pending` · `completed` · `unsupported` · `failed` (tin `user` luôn `completed`) |
| `blocks` | `Block[]` | — | | PII | §3.3 |
| `attachments` | `{ mediaId, url }[]` | — | | PII | Ảnh người dùng gửi |
| `quotaRefunded` | boolean | — | | thường | Trả lượt (`unsupported`, `failed`) |
| `createdAt` | ISO UTC | — | | thường | |

### 3.3 `Block`, `ChangeProposal`

`Block`: `{ type: "text", text }` · `{ type: "place_suggestions", items: [ { place: Place, imageUrl, reason } ] }` · `{ type: "change_proposal", proposal }`. Giá trị `type` lạ: app bỏ khối đó, không lỗi.

`ChangeProposal`:

| Field | Kiểu | Null | Mô tả |
|---|---|---|---|
| `id` | UUIDv7 | — | |
| `status` | enum | — | `pending` · `accepted` · `declined` · `expired` |
| `tripId` | UUIDv7 | — | |
| `baseItineraryVersion` | integer | — | Bản lịch lúc đề xuất |
| `changes[]` | object[] | — | Mỗi thay đổi: `id`, `kind` ∈ `move_time` · `replace_place` · `add_activity` · `remove_activity` · `reorder` · `change_transport`, `activityId` (null khi `add_activity`), `baseActivityVersion`, `date`, `description` (câu tiếng Việt), `before`, `after` (so trước và sau, AC-LT-37.3) |

`expired` khi lịch đã đổi nhiều khiến mọi thay đổi không áp dụng được, hoặc cuộc bị xoá, hoặc quá 24 giờ (Sang chốt 17/12/2026, CQ-C14).

### 3.4 `Memory`

| Field | Kiểu | Null | Mô tả | Phân loại |
|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường |
| `text` | string | — | Một điều nhớ, ≤ 200 ký tự (vd "Ăn chay") | PII |
| `createdAt` | ISO UTC | — | Lúc ghi | thường |

### 3.5 `PlanQuota`

Như [plan.md](plan.md) §3.4; `kind` ∈ `plan` · `assistant`.

### Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `Message.status` | `pending` · `completed` · `unsupported` không làm được · `failed` | R-06.2 |
| `ChangeProposal.status` | `pending` · `accepted` · `declined` · `expired` | R-06.1 |
| `ChangeProposal.changes[].kind` | 6 loại ở §3.3 | AC-LT-37.3 |

App gặp giá trị lạ: README §1.1.

### Vòng đời

| Từ | Sang | Do việc gì |
|---|---|---|
| (không có cuộc) | Cuộc có 1 tin | §2.2 tin đầu |
| Câu hỏi | `pending` → `completed` | AI trả lời |
| Câu hỏi | `pending` → `unsupported` hoặc `failed` | Không làm được hoặc lỗi; trả lượt |
| Đề xuất `pending` | `accepted` | §2.6 |
| Đề xuất `pending` | `declined` | §2.7 |
| Đề xuất `pending` | `expired` | Cuộc bị xoá, lịch đổi, hết hạn |
| Cuộc | Ẩn → xoá hẳn | §2.5, sau 30 giây |

### Lỗi theo trường

Dùng khuôn `fieldErrors` của [trip.md](trip.md) §3.

### Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Cuộc trò chuyện, tin, ảnh gửi | PII | Cơ sở dữ liệu Backend, kho ảnh | Tới khi xoá cuộc hoặc xoá tài khoản (OQ-22) | Xoá |
| Ghi nhớ | PII (sở thích cá nhân) | Cơ sở dữ liệu Backend | Tới khi quên, tắt hoặc xoá tài khoản | Xoá (BR-04) |
| Bộ đếm hạn mức | thường | Cơ sở dữ liệu Backend | Theo ngày | Xoá |
| Dữ liệu gửi nhà cung cấp AI | xem §3.8 | Nhà cung cấp AI | Chờ OQ-27 (GĐ1) | Không xoá được ở phía nhà cung cấp `[chờ xác nhận — OQ-27]` |

### 3.8 Dữ liệu gửi nhà cung cấp AI — khai Data safety

| Gửi | Không gửi |
|---|---|
| Câu hỏi; ảnh người dùng gửi; vài tin gần nhất của cuộc; khi cuộc gắn chuyến và người gọi sửa được lịch: tóm tắt lịch (điểm đến, ngày, tên nơi, giờ, chặng, ngân sách, số người); các điều La Cà nhớ **khi** `assistantMemoryEnabled = true`; danh sách nơi ứng viên của điểm đến khi cần gợi ý nơi | Email, mã tài khoản, mã danh tính IdP, tên hiển thị, tuổi và phong cách trong hồ sơ, vị trí thiết bị, cuộc trò chuyện khác, dữ liệu của tài khoản khác, ghi chú `note` của hoạt động (Sang chốt 17/12/2026, CQ-C15) |

Hàng "Gửi" có ba mục **mới so với GĐ1** (GĐ1 `itinerary-api.md` §3.11 không có trợ lý): **ảnh người dùng**, **câu hỏi tự do**, **ghi nhớ sở thích**. Khai Data safety phải thêm các mục này. Người dùng có thể gõ thông tin nhạy cảm vào câu hỏi; app nhắc đừng nhập thông tin cá nhân nhạy cảm `[Sang chốt 18/12/2026 — CQ-B02]`.

## 4. Mã lỗi

Mã chung: README §1.3. `TRIP_NOT_FOUND`: [trip.md](trip.md) §4. `TRIP_NOT_EDITOR`: [itinerary.md](itinerary.md) §4.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `ASSISTANT_QUOTA_EXCEEDED` | 429 | Hết lượt hỏi La Cà hôm nay. | You have used all assistant requests for today. | Khoá ô gõ, báo giờ dùng lại |
| `ASSISTANT_REPLY_PENDING` | 409 | La Cà đang trả lời, bạn đợi một chút nhé. | The assistant is still replying. | Chờ |
| `ASSISTANT_MESSAGE_INVALID` | 422 (fieldError) | Nội dung chưa hợp lệ. | Invalid message. | Hiện dưới ô |
| `ASSISTANT_QUERY_INVALID` | 422 | Bộ lọc chưa hợp lệ. | Invalid filter. | |
| `ASSISTANT_CONVERSATION_NOT_FOUND` | 404 | Không tìm thấy cuộc trò chuyện. | Conversation not found. | Mở cuộc mới |
| `ASSISTANT_MESSAGE_NOT_FOUND` | 404 | Không tìm thấy tin nhắn. | Message not found. | |
| `ASSISTANT_PROPOSAL_NOT_FOUND` | 404 | Không tìm thấy đề xuất. | Proposal not found. | |
| `ASSISTANT_PROPOSAL_NOT_PENDING` | 409 | Đề xuất này đã được xử lý. | This proposal was already handled. | Tải lại cuộc |
| `ASSISTANT_PROPOSAL_STALE` | 409 | Lịch trình đã đổi, đề xuất không còn áp dụng được. | The itinerary changed; this proposal no longer applies. | Giữ lịch, báo |
| `ASSISTANT_MEMORY_NOT_FOUND` | 404 | Không tìm thấy điều này. | Memory not found. | Tải lại §2.8 |
| `ASSISTANT_RESTORE_EXPIRED` | 410 | Đã quá thời gian hoàn tác. | The undo window has passed. | Bỏ nút |

## 5. Mock

Bearer `mock:user-a` (Chủ chuyến), `mock:viewer` (Người xem). Mỗi câu trả lời mất 3 giây.

| Đầu vào | Kết quả |
|---|---|
| `text` chứa "dời bữa trưa" và cuộc gắn `…0b0001` | `completed`, 1 đề xuất `replace_place` |
| `text` chứa "đặt vé" | `unsupported`, `quotaRefunded = true` |
| `text` chứa "lỗi" | `failed`, `quotaRefunded = true` |
| `text` trống, không ảnh | `422`, fieldError `ASSISTANT_MESSAGE_INVALID` |
| Bearer `mock:quota-empty` | `429 ASSISTANT_QUOTA_EXCEEDED` |
| Gửi khi câu trước còn `pending` | `409 ASSISTANT_REPLY_PENDING` |
| `GET /conversations?tripId=…&latest=true` khi chưa có cuộc | `data = []` |
| `POST …/accept` khi hoạt động đích đã đổi version | `409 ASSISTANT_PROPOSAL_STALE` |
| `POST …/accept` khi một trong hai thay đổi đã đổi | `200`, `applied` 1, `skipped` 1 |
| `POST …/accept` với `mock:viewer` | `403 TRIP_NOT_EDITOR` |
| `DELETE` cuộc rồi `restore` trong 30 giây | `200` rồi `200`; sau 30 giây `410` |
| `DELETE /memories` rồi `restore` | Như trên |
| `GET /memories` khi `assistantMemoryEnabled = false` | `enabled = false`, `items = []` |
| `GET /assistant/quota` | `dailyLimit = 30`, `remaining` giảm sau mỗi câu |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm C phần 4: cuộc trò chuyện, gửi câu hỏi hoặc ảnh, trả lời, đề xuất sửa lịch và đồng ý hoặc không, xoá cuộc, ghi nhớ, hạn mức trợ lý. Nguồn: PRD v0.8 FR-LT-37, 38, 39. Chờ duyệt | Chưa. Endpoint mới, Backend chưa có; cần CASC-E khi nhận: dữ liệu gửi AI mới (ảnh, câu hỏi tự do, ghi nhớ) |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-C13 | Ảnh người dùng gửi cho La Cà: tải lên bằng dịch vụ ảnh nào, `mediaId` từ đâu | §2.2 | Sang chốt 17/12/2026: viết `media.md` sau nhóm D, dùng chung với quét hoá đơn và ảnh nhật ký. **Đã giải:** [media.md](media.md), loại `assistant_attachment`, không qua kiểm nội dung; ảnh tới nhà cung cấp AI thì khai ở §3.8 (OQ-27) |
| CQ-C14 | Độ dài tối đa câu hỏi; hạn 60 giây; chỉ một câu `pending` mỗi cuộc; hạn đề xuất 24 giờ | §1.2, §2.2, §3.3 | **Đã chốt 17/12/2026 (Sang):** 1.000 ký tự; 60 giây; một câu; 24 giờ |
| CQ-C15 | `note` của hoạt động có gửi cho AI không; số điều nhớ tối đa | §3.8, §2.8 | **Đã chốt 17/12/2026 (Sang):** không gửi `note`; tối đa 100 điều |
