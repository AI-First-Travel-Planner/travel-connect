---
version: v0.1-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-KP-72, 73 · R-12.1, R-12.3, R-12.5 · AC-NN-89.2
calls_ai: yes
---
# chat.md — Trò chuyện nhóm chuyến và nhắn riêng (nhóm E, phần 11)

> Contract giữa app Android và Backend cho **tin nhắn**: nhóm chat của chuyến (mỗi chuyến có người đi cùng có một nhóm), nhắn riêng giữa hai người, gọi **@La Cà** trong nhóm, gửi ảnh, nơi, bài, trả lời, thả tim, thu hồi, tắt thông báo. Màn: RD-03 đến 03n, M04.
> Tin mới và thay đổi đến **tức thì** qua kết nối thời gian thực ([realtime.md](realtime.md)); file này là phần **gọi thường** để gửi, tải lịch sử và bù tin khi rớt kết nối. Trợ lý riêng một mình: [assistant.md](assistant.md). Nhắc, hộp thông báo: [notification.md](notification.md). Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Contract này có gọi nhà cung cấp AI** ở §2.5 khi một tin gọi @La Cà. Dữ liệu gửi đi khai ở §3.6 để phục vụ khai Data safety. Mọi endpoint khác không gọi AI.

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-KP-72 | Nhóm chuyến | Danh sách cuộc (§2.1); mở nhóm (§2.3); lịch sử và bù tin (§2.4); gửi (§2.5); thu hồi (§2.7); thả tim (§2.8); đã đọc (§2.9); tắt thông báo (§2.10); trả lời @La Cà (§2.5) | Gõ @ để chọn người, câu hỏi mẫu cho La Cà, nối WebSocket, đưa tin lên màn |
| FR-KP-73 | Nhắn riêng | Mở cuộc riêng (§2.2); gửi nơi đã lưu, bài (§2.5, §2.6) | Chọn người nhận (M04) |

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** domain `chat` (`/api/app/v1/chat/…`). Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2.
- **Hai loại cuộc** (`kind`): `trip_group` nhóm của một chuyến; `direct` nhắn riêng hai người. Không có nhóm tự lập ngoài chuyến.
- **Nhóm chuyến:** thành viên = thành viên chuyến có tài khoản (vai trò `owner`, `editor`, `viewer`; `named_only` không có tài khoản nên không vào). Người được thêm hoặc rời chuyến thì vào hoặc ra nhóm ngay. Người mới **chỉ thấy tin từ lúc vào** `[Sang chốt 17/12/2026 — CQ-E21]`. Chuyến chỉ một người (đi một mình): nhóm **không hiện** cho tới khi người đó mở chat lần đầu bằng §2.3 (AC-KP-72.5).
- **Nhắn riêng:** giữa hai tài khoản không chặn nhau (R-12.1, AC-KP-73.2). Mở cuộc với người đã chặn nhau hoặc không tồn tại: `404 PROFILE_NOT_FOUND`. Chặn nhau **sau** khi đã có cuộc: cuộc biến khỏi danh sách của cả hai, gửi tin trả `404 CHAT_CONVERSATION_NOT_FOUND`; bỏ chặn thì cuộc và lịch sử hiện lại.
- **Chặn trong nhóm chuyến** ([safety.md](safety.md) §1.2): tin của người đã chặn nhau vẫn thuộc nhóm nhưng **phía người chặn** trả `hiddenByBlock = true`, `text` và `image` là `null` (§3.2). Người bị chặn không biết.
- **Gửi tin:**
  - `text` ≤ **2.000** ký tự; một tin gồm đúng một loại nội dung chính (`text`, `image`, `place`, `post`) kèm lời nhắn tuỳ chọn.
  - Ảnh: loại `chat_image` (thêm vào [media.md](media.md) §1.2: bỏ GPS, tối đa 10 MB, **có kiểm nội dung**), một ảnh một tin.
  - **Nơi** (AC-KP-73.1): nhắn riêng chỉ gửi được nơi **mình đã lưu** ([saved.md](saved.md)); nhóm chỉ gửi được nơi **trong lịch của chuyến** (`activityId`). Gửi nơi khác: `422 CHAT_SHARE_NOT_ALLOWED`.
  - **Bài** (M04): bài người gửi thấy được; người nhận **không** thấy được bài thì tin hiện thẻ "Bài này không còn hoặc bạn chưa xem được" (`post = null`, `postUnavailable = true`) và không lộ nội dung.
  - Trả lời một tin: `replyToMessageId` cùng cuộc.
- **Thu hồi:** chỉ tin **của mình**, bất kỳ lúc nào `[Sang chốt 17/12/2026 — CQ-E21]`. Tin bị thu hồi còn lại là một dòng "Tin nhắn đã thu hồi" (`recalled = true`, nội dung `null`), không biến mất để thứ tự và trả lời không vỡ. App báo "Đã thu hồi tin nhắn" (AC-KP-72.3). Báo cáo tin đã thu hồi vẫn xử lý được ([safety.md](safety.md) §2.6 giữ bản chụp).
- **Gọi @La Cà** (R-12.3, AC-KP-72.1, 72.2): chỉ ở **nhóm chuyến**. Tin có `mentions` loại `assistant` thì Backend sau khi lưu tin sẽ chạy AI và thêm **một tin trả lời** của La Cà vào nhóm.
  - **Dùng lượt trợ lý của người gọi** (`assistant`, [assistant.md](assistant.md) §2.11); hết lượt: `429 ASSISTANT_QUOTA_EXCEEDED` và **không** lưu tin.
  - La Cà **chỉ đọc** dữ liệu của chuyến (lịch, ngày, nơi, thời tiết trong chuyến, ghi chú chung); điều không có thì nói là "chưa xác định" (AC-LT-37, AC-KP-72.2). **Không đề xuất sửa lịch, không sửa gì** (không có `change_proposal`), không đọc tin nhắn khác trong nhóm trừ tin gọi nó. Người xem (`viewer`) vẫn gọi được vì chỉ đọc.
  - Một câu La Cà chạy mỗi lần mỗi nhóm; gọi khi câu trước chưa xong: `409 CHAT_ASSISTANT_BUSY`.
  - Câu trả lời là tin `kind = assistant`, `status` ∈ `pending` · `completed` · `failed` · `unsupported`; hai trạng thái sau **trả lượt** như [assistant.md](assistant.md).
- **Thứ tự và bù tin** (R-12.5, AC-NN-89.2): mỗi tin có `seq` tăng dần trong cuộc (thứ tự hiển thị) và `syncSeq` (tăng mỗi lần tin **đổi** như thu hồi, thả tim, La Cà trả lời xong). Rớt kết nối thì app gọi §2.4 với `since = syncSeq` lớn nhất đã có để lấy mọi tin **mới hoặc đổi**; **không mất, không trùng** vì app ghép theo `id`.
- **Idempotent:** `clientMessageId` (UUIDv7 do app sinh) cùng `Idempotency-Key` bảo đảm gửi lại không tạo tin trùng.
- **Chuyến bị xoá** thì nhóm và tin của chuyến xoá cùng ([trip-manage.md](trip-manage.md)); xoá tài khoản: tin của người đó còn ở nhóm với `sender.displayName = "Người dùng đã xoá"`, nhắn riêng xoá hẳn phía người đó.

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Cuộc (`Conversation`) | Một nhóm chuyến hoặc một cuộc nhắn riêng |
| Tin (`ChatMessage`) | Một tin trong cuộc |
| `seq` | Số thứ tự tin trong cuộc |
| `syncSeq` | Số tăng mỗi lần một tin đổi, để bù tin |
| La Cà | Trợ lý AI của app ([assistant.md](assistant.md)), gọi bằng @ trong nhóm |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Danh sách cuộc | RD-03 | §2.1 |
| Mở nhóm chuyến | RD-03, trang chuyến | §2.3 (hoặc lấy từ §2.1) → §2.4; nối [realtime.md](realtime.md) |
| Nhắn riêng với một người | RD-08, RD-03g | §2.2 → §2.4 |
| Gửi tin | RD-03c | §2.5; tin hiện ngay ở máy (đang gửi), thay bằng bản Backend khi có |
| Cuộn lên xem cũ | RD-03c | §2.4 với `before` |
| Rớt kết nối rồi nối lại | | §2.4 với `since` |
| Gọi La Cà | RD-03d, 03e | Gõ @ chọn La Cà → §2.5 với `mentions` → nhận tin trả lời qua realtime hoặc §2.4 |
| Gửi bài, nơi cho nhiều nơi | M04 | §2.6 |
| Thu hồi, thả tim | RD-03h đến 03k | §2.7, §2.8 |
| Đã đọc, tắt thông báo | RD-03, 03m, 03n | §2.9, §2.10 |

## 2. Endpoint

### 2.1 `GET /api/app/v1/chat/conversations` — danh sách cuộc

- **Phủ:** FR-KP-72, 73. **Màn:** RD-03. **Auth:** Bearer.
- **Request:** query `kind` (`trip_group` · `direct`, tuỳ chọn), `limit` (1–50, mặc định 30), `offset` (README §1.5; danh sách tin nhắn theo thời điểm `before`, `since` đặt khi Backend làm chat).
- **Response `200`:** `Conversation[]` (§3.1), cuộc có tin mới nhất trước, `pagination {limit, offset, total}` (README §1.5).

```json
{ "success": true, "data": [
  { "id": "01900000-0000-7000-8000-0000000d5001", "kind": "trip_group", "title": "Đà Nẵng 3 ngày", "tripId": "01900000-0000-7000-8000-0000000b0001",
    "participants": [ { "accountId": "01900000-0000-7000-8000-000000000a01", "username": "an.nguyen", "displayName": "Nguyễn An", "avatar": null } ],
    "lastMessage": { "id": "01900000-0000-7000-8000-0000000d6010", "kind": "text", "preview": "Mai mấy giờ xuất phát?", "senderName": "Hà", "createdAt": "2027-01-08T10:00:00Z", "recalled": false },
    "unreadCount": 2, "muted": false, "latestSyncSeq": 42, "memberCount": 4 } ],
  "pagination": { "limit": 30, "offset": 0, "total": 1 } }
```

- **Quy tắc nghiệp vụ:** chỉ cuộc mình là thành viên; nhóm chuyến một người chưa mở thì **không có** (§1.2). `lastMessage.preview` do Backend cắt (≤ 80 ký tự; ảnh "[Ảnh]", nơi "[Địa điểm]", bài "[Bài viết]"); tin thu hồi hiện "Tin nhắn đã thu hồi"; tin bị ẩn do chặn không dùng làm tin cuối. `unreadCount` tối đa 99 (99 nghĩa là từ 99 trở lên).
- **Lỗi:** không có lỗi riêng.
- **Dữ liệu và quyền riêng tư:** `preview` là PII; không ghi log.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có chat. Cần CR (PRD: "Cần CR").

### 2.2 `POST /api/app/v1/chat/direct` — mở nhắn riêng

- **Phủ:** FR-KP-73, AC-KP-73.2. **Màn:** RD-08 (nút nhắn tin), RD-03g. **Auth:** Bearer. **Header:** `Idempotency-Key` không bắt buộc (mở cuộc idempotent theo cặp).
- **Request:** `{ "accountId": "…" }`.
- **Response `201`** (mới) hoặc **`200`** (đã có): `Conversation`.
- **Quy tắc nghiệp vụ:** cuộc không tạo tin nào; chưa có tin thì **không** hiện ở §2.1 cho **người kia** cho tới khi có tin đầu. Mở với chính mình: `422 CHAT_SELF_TARGET`. Đã chặn nhau hoặc không có tài khoản: `404 PROFILE_NOT_FOUND`.
- **Lỗi:** `PROFILE_NOT_FOUND` 404 · `CHAT_SELF_TARGET` 422.
- **Khác GĐ1:** **endpoint mới**.

### 2.3 `POST /api/app/v1/chat/trips/{tripId}/group` — mở nhóm chuyến

- **Phủ:** AC-KP-72.5. **Màn:** nút Chat ở trang chuyến. **Auth:** Bearer.
- **Response `201`** (tạo mới, chuyến một người) hoặc **`200`**: `Conversation`.
- **Quy tắc nghiệp vụ:** chuyến có từ hai thành viên có tài khoản: nhóm có sẵn, gọi trả `200`. Chuyến một người: tạo nhóm lúc này, chỉ có mình người gọi; **La Cà vẫn gọi được** trong nhóm một người `[Sang chốt 17/12/2026 — CQ-E21]`. Người gọi phải là thành viên có tài khoản của chuyến.
- **Lỗi:** `TRIP_NOT_FOUND` 404 (không có hoặc không phải thành viên).
- **Khác GĐ1:** **endpoint mới**.

### 2.4 `GET /api/app/v1/chat/conversations/{conversationId}/messages` — lịch sử và bù tin

- **Phủ:** AC-KP-72.4, AC-NN-89.2 · R-12.5.
- **Màn gọi và luồng:** RD-03c lúc mở, khi cuộn, khi nối lại.
- **Auth:** Bearer.
- **Request:** đúng **một** trong ba cách:

| Query | Ý nghĩa |
|---|---|
| (không có gì) | Mới nhất, `limit` tin gần nhất |
| `before=<seq>` | Cũ hơn `seq` đó, `limit` tin; để cuộn lên |
| `since=<syncSeq>` | Mọi tin **mới hoặc đổi** sau `syncSeq` đó, đến tối đa 200; để bù tin |

  `limit` (1–50, mặc định 30) áp cho hai cách đầu.
- **Response `200`:** `{ "messages": ChatMessage[], "latestSyncSeq": 45, "hasMore": false }` sắp theo `seq` tăng dần.

```json
{ "success": true, "data": { "messages": [
  { "id": "01900000-0000-7000-8000-0000000d6010", "conversationId": "01900000-0000-7000-8000-0000000d5001", "seq": 41, "syncSeq": 41, "kind": "text",
    "sender": { "accountId": "01900000-0000-7000-8000-000000000a02", "username": "ha.tran", "displayName": "Hà", "avatar": null }, "assistant": false,
    "text": "Mai mấy giờ xuất phát?", "image": null, "place": null, "post": null, "postUnavailable": false, "system": null, "replyTo": null, "mentions": [],
    "heartCount": 1, "heartedByMe": false, "recalled": false, "hiddenByBlock": false, "status": "completed", "createdAt": "2027-01-08T10:00:00Z" } ],
  "latestSyncSeq": 42, "hasMore": false } }
```

- **Quy tắc nghiệp vụ:**
  1. `since` quá cũ (hơn 30 ngày hoặc hơn 200 tin): `409 CHAT_SYNC_TOO_OLD`; app bỏ bộ nhớ cuộc đó và tải lại như lần đầu.
  2. Cùng một tin có thể xuất hiện lại ở `since` vì đã đổi (thu hồi, thả tim); app **ghép theo `id`**, thay bản cũ.
  3. Người vào nhóm sau chỉ thấy tin từ lúc vào (§1.2).
  4. Gọi §2.4 **không** đánh dấu đã đọc (§2.9).
- **Lỗi:** `CHAT_CONVERSATION_NOT_FOUND` 404 · `CHAT_SYNC_TOO_OLD` 409 · `COMMON_VALIDATION_FAILED` 422 (nhiều hơn một cách, `limit` sai).
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** nội dung tin là PII; không ghi log. Chỉ thành viên đọc được.
- **Khác GĐ1:** **endpoint mới**.

### 2.5 `POST /api/app/v1/chat/conversations/{conversationId}/messages` — gửi tin

- **Phủ:** AC-KP-72.1, 72.2, 73.1, 73.2.
- **Màn gọi và luồng:** RD-03c; chọn @ ở RD-03d.
- **Auth:** Bearer. **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `clientMessageId` | UUIDv7 | ✔ | | thường | App sinh; gửi lại giữ nguyên |
| body | `text` | string \| null | có điều kiện | ≤ 2.000 ký tự; bắt buộc khi không có `mediaId`, `placeId`, `activityId`, `postId` | PII | |
| body | `mediaId` | UUIDv7 \| null | — | Loại `chat_image`, `ready`, của người gửi | PII | |
| body | `placeId` | UUIDv7 \| null | — | Nhắn riêng: nơi mình đã lưu | thường | |
| body | `activityId` | UUIDv7 \| null | — | Nhóm: hoạt động trong lịch của chính chuyến | thường | |
| body | `postId` | UUIDv7 \| null | — | Bài người gửi xem được | thường | |
| body | `replyToMessageId` | UUIDv7 \| null | — | Cùng cuộc | thường | |
| body | `mentions` | `Mention[]` | — | ≤ 10; `{ kind: "member" \| "assistant", accountId, start, length }` | PII | `accountId` là thành viên nhóm; `assistant` chỉ ở `trip_group`, tối đa 1 |

  Chỉ **một** trong `mediaId`, `placeId`, `activityId`, `postId` mỗi tin.

```json
{ "clientMessageId": "01900000-0000-7000-8000-0000000d7001", "text": "@La Cà ngày 2 mình ăn gì gần khách sạn?", "mentions": [ { "kind": "assistant", "accountId": null, "start": 0, "length": 6 } ] }
```

- **Response `201`:** `{ "message": ChatMessage, "assistantReply": { "id": "…", "status": "pending" } | null }`.
- **Quy tắc nghiệp vụ:**
  1. Có `mentions` loại `assistant`: kiểm hạn mức **trước khi lưu** (hết lượt thì không lưu, `429 ASSISTANT_QUOTA_EXCEEDED`), rồi lưu tin của người gửi, trừ **một lượt `assistant` của người gửi**, chạy AI nền. Trả lời đến qua [realtime.md](realtime.md) hoặc §2.4 (`since`).
  2. La Cà nhận câu hỏi trong tin và ngữ cảnh chuyến (§3.6); câu trả lời là tin mới `kind = assistant`, `replyTo` trỏ tin gọi.
  3. `mentions` loại `member` tạo thông báo `chat.mention` cho người đó ([notification.md](notification.md) §1.4), kể cả khi đã tắt thông báo cuộc, trừ khi tắt cả loại "tin nhắn" ở Cài đặt.
  4. Thông báo tin mới cho người khác trong cuộc: loại `messages` ([account.md](account.md) §3.3), gộp, không gửi cho cuộc đã tắt thông báo (§2.10).
  5. Hạn mức tốc độ: tối đa 30 tin mỗi phút mỗi người `[Sang chốt 17/12/2026 — CQ-E21]`.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `CHAT_CONVERSATION_NOT_FOUND` | 404 | Không phải thành viên, đã chặn nhau, cuộc không có | Quay về danh sách |
| `CHAT_MESSAGE_INVALID` | 422 | Thiếu nội dung, quá dài, nhiều loại nội dung cùng lúc, `mentions` sai. `fieldErrors` | Hiện tại ô |
| `CHAT_SHARE_NOT_ALLOWED` | 422 | Nơi không thuộc đã lưu (riêng) hoặc không thuộc lịch chuyến (nhóm) | Báo "Chỉ gửi được nơi đã lưu" hoặc "…nơi trong lịch" |
| `CHAT_REPLY_NOT_FOUND` | 404 | `replyToMessageId` không cùng cuộc | Bỏ phần trả lời |
| `CHAT_ASSISTANT_NOT_ALLOWED` | 422 | Gọi @La Cà ở nhắn riêng | Ẩn La Cà ở nhắn riêng |
| `CHAT_ASSISTANT_BUSY` | 409 | La Cà đang trả lời một câu khác trong nhóm | Chờ |
| `ASSISTANT_QUOTA_EXCEEDED` | 429 | Hết lượt trợ lý hôm nay. `details.resetsAt` | Báo giờ dùng lại; vẫn gửi được tin không gọi La Cà |
| `CHAT_RATE_LIMITED` | 429 | Quá 30 tin mỗi phút | Chờ |
| `MEDIA_*` | | [media.md](media.md) §4 | |
| `COMMON_IDEMPOTENCY_*` | | | |

- **Gọi lại và đồng thời:** cùng `Idempotency-Key` hoặc `clientMessageId` ⇒ cùng tin, không trừ lượt hai lần, không gọi AI hai lần.
- **Dữ liệu và quyền riêng tư:** `text` và ảnh là PII, không ghi log. Gửi AI gì: §3.6.
- **Khác GĐ1:** **endpoint mới**.
- **Đã chốt 17/12/2026:** CQ-E21.

### 2.6 `POST /api/app/v1/chat/shares` — gửi một nơi hoặc một bài cho nhiều người

- **Mục đích:** bảng chọn người nhận (M04): gửi cùng một thứ cho nhiều cuộc, mở cuộc riêng nếu chưa có.
- **Phủ:** FR-KP-63 (gửi bài), AC-KP-73.1.
- **Màn gọi và luồng:** M04 từ thẻ bài ([feed.md](feed.md)), trang nơi ([place.md](place.md)), Đã lưu ([saved.md](saved.md)).
- **Auth:** Bearer. **Header:** `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `item` | object | ✔ | `{ kind: "post" \| "place", id }`; `place` phải đã lưu ([saved.md](saved.md)) | thường | |
| body | `targets` | `Target[]` | ✔ | 1–10; mỗi phần tử `{ conversationId }` hoặc `{ accountId }` | thường | `accountId` mở nhắn riêng nếu chưa có |
| body | `text` | string \| null | — | ≤ 500 ký tự | PII | Lời nhắn kèm |

- **Response `200`:** `{ "results": [ { "target": …, "status": "sent" \| "failed", "message": ChatMessage \| null, "error": { "code": … } \| null } ] }`; mỗi đích độc lập.
- **Quy tắc nghiệp vụ:** một đích lỗi (đã chặn, không thành viên, nơi không được gửi vào nhóm) không làm hỏng đích khác; app báo "Đã gửi" cho đích `sent` và nêu đích lỗi. Gửi `place` vào **nhóm** chỉ được khi nơi có trong lịch chuyến đó (`CHAT_SHARE_NOT_ALLOWED` cho đích đó). Gửi bài là thẻ tham chiếu, không sao chép nội dung.
- **Lỗi:** `CHAT_SHARE_ITEM_NOT_FOUND` 404 (bài không còn, nơi chưa lưu) · `CHAT_SHARE_INVALID` 422 · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ không gửi lại đích đã `sent`.
- **Khác GĐ1:** **endpoint mới**.

### 2.7 `DELETE /api/app/v1/chat/conversations/{conversationId}/messages/{messageId}` — thu hồi

- **Phủ:** AC-KP-72.3. **Màn:** RD-03h, 03i; app báo "Đã thu hồi tin nhắn". **Auth:** Bearer.
- **Response `200`:** `{ "message": ChatMessage }` (đã `recalled = true`, nội dung `null`).
- **Quy tắc nghiệp vụ:** chỉ tin của mình; tin của người khác: `403 CHAT_NOT_MESSAGE_AUTHOR`. Thu hồi hai lần: `200`. Tin La Cà không thu hồi được (`403`). Thu hồi xoá ảnh khỏi kho khi không còn gắn nơi nào ([media.md](media.md)). Bản chụp báo cáo giữ nguyên ([safety.md](safety.md) §2.6). Người khác nhận qua realtime và `since`.
- **Lỗi:** `CHAT_MESSAGE_NOT_FOUND` 404 · `CHAT_NOT_MESSAGE_AUTHOR` 403.

### 2.8 `PUT`, `DELETE /api/app/v1/chat/conversations/{conversationId}/messages/{messageId}/heart` — thả tim, bỏ tim

- **Phủ:** FR-KP-72. **Màn:** RD-03j, 03k. **Auth:** Bearer.
- **Response `200`:** `{ "heartCount": 2, "heartedByMe": true }`.
- **Quy tắc nghiệp vụ:** một người một tim mỗi tin; PUT hai lần, DELETE hai lần đều `200`. Tin thu hồi: `409 CHAT_MESSAGE_RECALLED`. Thả tim **không** gửi thông báo đẩy. Tim làm `syncSeq` của tin tăng.
- **Lỗi:** `CHAT_MESSAGE_NOT_FOUND` 404 · `CHAT_MESSAGE_RECALLED` 409.

### 2.9 `POST /api/app/v1/chat/conversations/{conversationId}/read` — đánh dấu đã đọc

- **Phủ:** FR-KP-72. **Màn:** RD-03c khi tin vào màn. **Auth:** Bearer.
- **Request:** `{ "upToSeq": 42 }`.
- **Response `200`:** `{ "unreadCount": 0 }`.
- **Quy tắc nghiệp vụ:** chỉ tăng, không lùi (`upToSeq` nhỏ hơn đã đọc thì giữ). Người khác **không** thấy mình đã đọc (không có "đã xem") `[Sang chốt 17/12/2026 — CQ-E21]`. Số chưa đọc trên thẻ thông báo cập nhật cho mọi máy.
- **Lỗi:** `CHAT_CONVERSATION_NOT_FOUND` 404.

### 2.10 `PUT /api/app/v1/chat/conversations/{conversationId}/mute` — tắt, bật thông báo của một cuộc

- **Phủ:** FR-KP-72. **Màn:** RD-03m, 03n. **Auth:** Bearer.
- **Request:** `{ "muted": true }`.
- **Response `200`:** `{ "muted": true }`.
- **Quy tắc nghiệp vụ:** chỉ tắt **thông báo đẩy** của cuộc đó cho riêng mình; tin vẫn đến, `unreadCount` vẫn tăng. Tin gọi @ mình vẫn báo (§2.5 quy tắc 3). Không ảnh hưởng thành viên khác.
- **Lỗi:** `CHAT_CONVERSATION_NOT_FOUND` 404.

## 3. Mô hình dữ liệu

### 3.1 `Conversation`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | |
| `kind` | enum | — | | thường | `trip_group` · `direct` |
| `title` | string | — | | PII | Nhóm: tên chuyến; riêng: tên người kia |
| `tripId` | UUIDv7 | ✔ | Cuộc riêng | thường | |
| `participants` | `AuthorRef[]` | — | | PII | Thành viên có tài khoản (tối đa 20 người đầu) |
| `memberCount` | integer | — | | thường | |
| `lastMessage` | `{ id, kind, preview, senderName, createdAt, recalled }` | ✔ | Chưa có tin | PII | |
| `unreadCount` | integer | — | | thường | |
| `muted` | boolean | — | | thường | |
| `latestSyncSeq` | integer | — | | thường | |

### 3.2 `ChatMessage`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | |
| `conversationId` | UUIDv7 | — | | thường | |
| `seq`, `syncSeq` | integer | — | | thường | §1.2 |
| `kind` | enum | — | | thường | `text` · `image` · `place` · `post` · `assistant` · `system` |
| `sender` | `AuthorRef` | ✔ | `kind` là `assistant` hoặc `system` | PII | |
| `assistant` | boolean | — | | thường | `true` khi do La Cà |
| `text` | string | ✔ | Không có chữ, thu hồi, ẩn do chặn | PII | |
| `image` | `MediaRef` | ✔ | Không phải ảnh, thu hồi, ẩn do chặn | PII | |
| `place` | `{ placeId, activityId, name, type, coordinates }` | ✔ | Không phải nơi | thường | `placeId` hoặc `activityId` có thể `null` (hoạt động nhập tay trong lịch chuyến) |
| `post` | `Post` rút gọn (`id`, `kind`, ảnh đầu, tên nơi hoặc tên chuyến, `author`) | ✔ | Không phải bài | PII | |
| `postUnavailable` | boolean | — | | thường | Người nhận không xem được bài |
| `system` | `{ type, … }` | ✔ | Không phải tin hệ thống | thường | `type` ∈ `member_joined` · `member_left` · `poll_created` · `poll_closed`; `poll_*` kèm `pollId`, `title` ([collab.md](collab.md) §3) |
| `replyTo` | `{ messageId, preview, senderName }` | ✔ | Không trả lời | PII | |
| `mentions` | `Mention[]` | — | | PII | |
| `heartCount`, `heartedByMe` | integer, boolean | — | | thường | |
| `recalled` | boolean | — | | thường | |
| `hiddenByBlock` | boolean | — | | thường | §1.2 |
| `status` | enum | — | | thường | `completed` (mọi tin người), `pending` · `completed` · `failed` · `unsupported` (tin La Cà) |
| `blocks` | `Block[]` | ✔ | Không phải tin La Cà | PII | Chỉ khối `text` ([assistant.md](assistant.md) §3.3) |
| `createdAt` | ISO UTC | — | | thường | |

### 3.3 `Mention`

`{ kind: "member" | "assistant", accountId, start, length }`; `start`, `length` là vị trí trong `text` theo ký tự (code point). `accountId = null` với `assistant`.

### 3.4 Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `Conversation.kind` | Như §3.1 | FR-KP-72, 73 |
| `ChatMessage.kind` | Như §3.2 | |
| `ChatMessage.status` | Như §3.2 | R-12.3 |
| `system.type` | Như §3.2 | FR-KP-72 |

App gặp giá trị lạ: README §1.1; `kind` lạ hiện "Tin nhắn không hiển thị được ở phiên bản này".

### 3.5 Lỗi theo trường

Khuôn `fieldErrors` của [trip.md](trip.md) §3. Trường §2.5: `text`, `mediaId`, `placeId`, `activityId`, `postId`, `mentions[n]`. Trường §2.6: `item`, `targets[n]`, `text`.

### 3.6 Dữ liệu gửi nhà cung cấp AI — khai Data safety

Chỉ khi gọi @La Cà (§2.5).

| Gửi | Không gửi |
|---|---|
| Câu hỏi trong tin gọi (đã bỏ phần `@La Cà`); lịch của chuyến theo quyền người gọi (tên nơi, ngày, giờ, thứ tự); tên chuyến, ngày đi | Tin nhắn khác trong nhóm, ảnh trong nhóm, tên và ảnh thành viên, ghi chú riêng, chi tiêu, vị trí thiết bị |

Chuyến nào La Cà đọc: lịch chung như [assistant.md](assistant.md) §3.8; quyền đọc theo vai trò người gọi. Nhà cung cấp AI có giữ nội dung hay không: `[chờ xác nhận — OQ-27]`.

### 3.7 Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Tin nhóm chuyến | PII | Cơ sở dữ liệu Backend | Tới khi xoá chuyến | Giữ, đổi tên người gửi thành "Người dùng đã xoá" |
| Tin nhắn riêng | PII | Cơ sở dữ liệu Backend | Tới khi một bên xoá tài khoản | Xoá phía người xoá; phía kia còn `Người dùng đã xoá` `[Sang chốt 17/12/2026 — CQ-E21]` |
| Ảnh chat | PII | Kho ảnh ([media.md](media.md)) | Như tin | Như tin |
| Đã đọc, tắt thông báo | thường | Cơ sở dữ liệu Backend | Tới khi rời cuộc | Xoá |

## 4. Mã lỗi

Mã chung: README §1.3. `ASSISTANT_QUOTA_EXCEEDED`: [assistant.md](assistant.md) §4. `PROFILE_NOT_FOUND`: [profile.md](profile.md) §4. `TRIP_NOT_FOUND`: [trip.md](trip.md) §4. `MEDIA_*`: [media.md](media.md) §4.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `CHAT_CONVERSATION_NOT_FOUND` | 404 | Không tìm thấy cuộc trò chuyện này. | Conversation not found. | Quay về danh sách |
| `CHAT_MESSAGE_NOT_FOUND` | 404 | Tin nhắn này không còn. | This message is gone. | Làm mới |
| `CHAT_MESSAGE_INVALID` | 422 | Tin nhắn chưa hợp lệ. Bạn xem lại nhé. | The message isn't valid. | Hiện tại ô |
| `CHAT_SHARE_NOT_ALLOWED` | 422 | Bạn chỉ gửi được nơi đã lưu hoặc nơi trong lịch của chuyến. | You can only share saved places or places in the trip's plan. | Báo |
| `CHAT_SHARE_ITEM_NOT_FOUND` | 404 | Nội dung bạn muốn gửi không còn. | The item you want to share is gone. | Đóng bảng |
| `CHAT_SHARE_INVALID` | 422 | Chưa chọn được người nhận. | Pick at least one recipient. | Hiện tại ô |
| `CHAT_REPLY_NOT_FOUND` | 404 | Tin bạn trả lời không còn. | The message you reply to is gone. | Bỏ phần trả lời |
| `CHAT_SELF_TARGET` | 422 | Bạn không thể nhắn cho chính mình. | You can't message yourself. | Ẩn nút |
| `CHAT_ASSISTANT_NOT_ALLOWED` | 422 | La Cà chỉ trả lời trong nhóm của chuyến. | La Cà only replies in trip groups. | Ẩn La Cà |
| `CHAT_ASSISTANT_BUSY` | 409 | La Cà đang trả lời một câu khác. Bạn đợi một chút nhé. | La Cà is still replying. | Chờ |
| `CHAT_NOT_MESSAGE_AUTHOR` | 403 | Bạn chỉ thu hồi được tin của mình. | You can only recall your own messages. | Ẩn nút |
| `CHAT_MESSAGE_RECALLED` | 409 | Tin nhắn này đã được thu hồi. | This message was recalled. | Làm mới |
| `CHAT_SYNC_TOO_OLD` | 409 | Cần tải lại cuộc trò chuyện. | Reload the conversation. | Tải lại từ đầu |
| `CHAT_RATE_LIMITED` | 429 | Bạn gửi hơi nhanh. Đợi một chút nhé. | You're sending too fast. | Chờ |

## 5. Mock

Bearer `mock:user-a`, `mock:quota-empty` (hết lượt trợ lý). Nhóm mock: `…d5001` (4 người), cuộc riêng `…d5002` với `ha.tran`.

| Đầu vào | Kết quả |
|---|---|
| §2.1 | 2 cuộc; nhóm có `unreadCount = 2` |
| §2.4 không query | 30 tin cuối, `latestSyncSeq = 42` |
| §2.4 `since = 40` | Tin 41, 42 và tin 38 vừa bị thu hồi (`recalled = true`) |
| §2.4 `since = 1` mock cũ | `409 CHAT_SYNC_TOO_OLD` |
| §2.5 `text` | `201`; cùng `clientMessageId` lần hai: cùng tin |
| §2.5 `mentions` có `assistant` | `201` kèm `assistantReply.status = pending`; 3 giây sau có tin `assistant` |
| §2.5 `mock:quota-empty` có `assistant` | `429 ASSISTANT_QUOTA_EXCEEDED`, không có tin |
| §2.5 `@La Cà` ở cuộc riêng | `422 CHAT_ASSISTANT_NOT_ALLOWED` |
| §2.5 `placeId` chưa lưu ở cuộc riêng | `422 CHAT_SHARE_NOT_ALLOWED` |
| §2.6 bài cho 2 đích, một đích đã chặn | Một `sent`, một `failed` |
| §2.7 tin của mình rồi tin người khác | `200` rồi `403 CHAT_NOT_MESSAGE_AUTHOR` |
| §2.8 hai lần | `200` cả hai, `heartCount` không tăng đôi |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm E phần 11: nhóm chuyến, nhắn riêng, gửi, bù tin, @La Cà, gửi nơi và bài, thu hồi, thả tim, đã đọc, tắt thông báo. Nguồn: PRD v0.8 FR-KP-72, 73. Chờ duyệt | Chưa. Endpoint mới, gọi AI; thêm `chat_image` vào [media.md](media.md) (additive) |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-E21 | Người mới vào nhóm chỉ thấy tin từ lúc vào; thu hồi bất kỳ lúc nào; nhóm một người vẫn gọi La Cà; 30 tin mỗi phút; không có "đã xem"; nhắn riêng phía người còn lại giữ sau khi xoá tài khoản | §1.2, §2.3, §2.5, §2.7, §2.9 | **Đã chốt 17/12/2026:** Như ghi |
| OQ-27 | Nhà cung cấp AI có giữ nội dung gửi không | §3.6 | Mở, chờ ADR-E03 |
