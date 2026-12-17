---
version: v0.1-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-KP-61, 63, 78 · R-12.1, R-12.4 · FR-NN-87
calls_ai: no
---
# feed.md — Bảng tin Khám phá, bình luận, thích, dịch bài (nhóm E, phần 1)

> Contract giữa app Android và Backend cho **bảng tin Khám phá** (ba tab), **bài viết** (bài check-in và bài chuyến chia sẻ), **bình luận**, **lượt thích**, **đưa nơi trong bài vào chuyến**, và **dịch bài sang tiếng Việt**. Màn: RD-60, 60b (bảng tin), RD-09 (bài đầy đủ), tấm bình luận, M04 (gửi bài), RD-39 (công tắc dịch).
> Tạo, sửa, xoá bài check-in: [checkin.md](checkin.md). Xem, chép, nhờ AI chỉnh chuyến chia sẻ: [shared-trip.md](shared-trip.md). Gửi bài cho bạn bè hoặc nhóm: [chat.md](chat.md). Ẩn, chặn, báo cáo: [safety.md](safety.md). Tác giả bài (`AuthorRef`): [profile.md](profile.md) §3.1. Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Contract này không gọi AI.** Dịch bài gọi **dịch vụ dịch máy riêng** (E-11, Sang chốt OQ-25 ngày 15/12) qua Backend; không tính vào ba loại hạn mức AI (AC-KP-78.3). Nội dung bài gửi cho dịch vụ đó khai ở §3.5 để phục vụ khai Data safety.

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-KP-61 | Bảng tin Khám phá | Danh sách bài theo tab: nơi đang ở, Dành cho bạn, Bạn bè (§2.1); loại bài của người đã chặn hoặc đã ẩn (R-12.1) | Ba tab vuốt ngang; hỏi quyền vị trí và gửi vị trí **khi bấm**; hiện "Đã ẩn bài này" (gọi [safety.md](safety.md)); hiện nhãn bản dịch |
| FR-KP-63 | Bình luận, thích, gửi bài | Xem, viết, xoá bình luận (§2.3 → §2.5); thích bài, thích bình luận (§2.6, §2.7); đưa nơi trong bài vào chuyến (§2.8); đếm | Tấm trượt bình luận; chọn nơi nhận khi gửi bài (M04, gọi [chat.md](chat.md)) |
| FR-KP-78 | Tự dịch bài | Dịch một bài sang tiếng Việt (§2.9); tự đính bản dịch khi công tắc bật (§1.2) | Công tắc "Tự động dịch bài viết" ở RD-39 (lưu ở Cài đặt, [account.md](account.md) §2.10); nút "Dịch sang tiếng Việt" từng bài; "Xem bản gốc" |

**Ngoài file này:** bài check-in tạo thế nào ([checkin.md](checkin.md)); bài chuyến ([share.md](share.md) §2.3 đăng, [shared-trip.md](shared-trip.md) xem); lưu bài ([saved.md](saved.md)).

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** domain `feed`, tiền tố `/api/app/v1/feed/`. Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2.
- **Hai loại bài (`kind`):** `checkin` (bài check-in, [checkin.md](checkin.md)) và `trip` (chuyến đã đăng lên Khám phá, [share.md](share.md) §2.3). Cùng mô hình `Post` (§3.1); field riêng của từng loại là `null` ở loại kia.
- **Phân trang theo con trỏ** (khác README §1.5): bảng tin cuộn vô tận, bài mới đến liên tục nên số trang (`offset`) bị lệch. Danh sách ở file này nhận `limit` (1–50, mặc định 20) và `cursor` (chuỗi trong suốt, lấy từ `page.nextCursor`), trả `page { nextCursor, hasMore }` **thay cho** `pagination`. Việc này đổi quy ước chung, nên phải sửa `_conventions.md` trước khi chính thức `[Sang chốt 17/12/2026 — CQ-E01]`.
- **Ai thấy bài** (R-12.1, R-12.4): bài chỉ hiện với người gọi khi cả bốn điều kiện đúng: (1) mức xem của bài cho phép (§3.1 `visibility`); (2) hai người **chưa chặn nhau**; (3) người gọi **chưa ẩn** bài đó hay ẩn mọi bài của tác giả; (4) bài chưa bị quản trị ẩn (`status = visible`). Không đủ một trong bốn thì bài **không có trong danh sách** và `GET` trả `404 FEED_POST_NOT_FOUND`, như không tồn tại. Backend **không bao giờ** nói là do chặn.
- **Vị trí người gọi nằm trong thân, không nằm trong URL** (nhạy cảm, không lưu, không ghi log): bảng tin tab "nơi đang ở" dùng `POST` đọc (§2.1) như [ontrip.md](ontrip.md) §2.1.
- **Tab "nơi đang ở"** (AC-KP-61.1): bài trong **15 km** quanh vị trí, gần trước. Chưa cho vị trí thì theo thành phố của chuyến đang đi, nếu không có thì theo thành phố người dùng đã chọn (`destinationId`). Không có cả ba: trả danh sách rỗng và `meta.basis = none`, app mời chọn thành phố.
- **Tab "Dành cho bạn":** bài công khai, xếp theo độ hợp (điểm đến và sở thích trong hồ sơ du lịch) rồi mới trước `[Sang chốt 17/12/2026 — CQ-E02]`. **Tab "Bạn bè":** bài của người mình **theo dõi**, mới trước (AC-KP-61.2); gồm cả bài mức "chỉ người theo dõi".
- **Bình luận** (AC-KP-63.1, 63.2): hai tầng. Trả lời một bình luận gốc thì nằm ngay dưới nó. Trả lời một **câu trả lời** thì vẫn xếp dưới bình luận gốc đó, kèm `replyToAccount` để app hiện "trả lời Lan". Xoá bình luận gốc thì mọi câu trả lời của nó cũng mất. Tối đa 1.000 ký tự mỗi bình luận `[Sang chốt 17/12/2026 — CQ-E03]`.
- **Ai xoá được bình luận:** người viết, và tác giả của bài (xoá bình luận dưới bài của mình).
- **Công tắc dịch** (AC-KP-78.1, 78.2): chỉ dịch **sang tiếng Việt** (app chỉ có tiếng Việt, journal mục 36). Khi `autoTranslatePosts = true` ở Cài đặt, Backend đính sẵn `translation` vào bài có `language` khác `vi`; khi tắt, `translation = null` và người dùng bấm nút để gọi §2.9. Công tắc là field mới của Cài đặt ([account.md](account.md) §3.3, mặc định `false`).
- **Idempotency:** `POST` tạo bình luận cần `Idempotency-Key`. `PUT`/`DELETE` thích là đặt trạng thái nên không cần.

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Bài (`Post`) | Một mục trên bảng tin: bài check-in hoặc bài chuyến |
| Bài check-in | Ảnh, nơi, lời kể, điểm bốn mặt do người dùng đăng |
| Bài chuyến | Chuyến Công khai được Chủ chuyến đăng lên Khám phá |
| Bình luận gốc / câu trả lời | Bình luận trực tiếp dưới bài / bình luận trả lời một bình luận gốc |
| Bản dịch | Chữ của bài đã dịch sang tiếng Việt, kèm tiếng gốc |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Mở bảng tin | RD-60 | §2.1 với `tab` đang chọn (vuốt tab thì gọi lại với tab khác) |
| Cuộn tiếp | RD-60 | §2.1 với `cursor` |
| Mở bài đầy đủ | RD-09 | §2.2, rồi §2.3 |
| Bình luận, trả lời | Tấm bình luận | §2.3 → §2.4; xoá §2.5 |
| Thích | RD-60, RD-09 | §2.6, §2.7 |
| Đưa nơi vào chuyến | RD-09 | [trip-manage.md](trip-manage.md) §2.1 lấy chuyến chưa đi xong → §2.8 |
| Gửi bài | M04 | [chat.md](chat.md) §2.6 |
| Dịch | RD-60, RD-09 | §2.9 |

## 2. Endpoint

### 2.1 `POST /api/app/v1/feed/timeline` — bảng tin theo tab

- **Mục đích:** lấy một trang bài của một tab. Dùng `POST` để vị trí nằm trong thân.
- **Phủ:** AC-KP-61.1 → 61.4 · R-12.1 · FR-KP-78.
- **Màn gọi và luồng:** RD-60 khi mở và khi đổi tab; RD-60b khi cuộn.
- **Auth:** Bearer.
- **Header:** `Authorization`. Đọc, không cần `Idempotency-Key`.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `tab` | enum | ✔ | `nearby` · `for_you` · `following` | thường | Tab đang xem |
| body | `limit` | integer | — | 1–50, mặc định 20 | thường | |
| body | `cursor` | string \| null | — | Lấy từ trang trước; vắng = trang đầu | thường | |
| body | `location` | `{lat,lng}` \| null | — | Chỉ có nghĩa với `nearby`; người dùng đã cho phép vị trí | **nhạy cảm** | Vị trí hiện tại, **không lưu, không log** |
| body | `destinationId` | UUIDv7 \| null | — | Chỉ có nghĩa với `nearby` khi không có `location` | thường | Thành phố người dùng đã chọn |

```json
{ "tab": "nearby", "limit": 20, "cursor": null, "location": { "lat": 16.0678, "lng": 108.2208 } }
```

- **Response `200`:** danh sách `Post` (§3.1), `page`, và `meta`.

```json
{ "success": true, "data": [
  { "id": "01900000-0000-7000-8000-0000000d1001", "kind": "checkin", "status": "visible",
    "author": { "accountId": "01900000-0000-7000-8000-000000000a02", "username": "ha.tran", "displayName": "Hà", "avatar": null },
    "place": { "placeId": "01900000-0000-7000-8000-0000000e0101", "name": "Quán Bà Dưỡng", "type": "dining", "destinationName": "Đà Nẵng" },
    "photos": [ { "mediaId": "01900000-0000-7000-8000-0000000e0301", "url": "https://cdn.example.test/afp/checkin/e0301.jpg",
                  "thumbUrl": "https://cdn.example.test/afp/checkin/e0301_t.jpg", "width": 1536, "height": 2048 } ],
    "story": "Mì Quảng **rất đậm vị**, đi sớm đỡ đông.", "caption": null,
    "ratings": { "food": 5, "price": 4, "space": 3, "service": 4 }, "costVnd": 60000,
    "visibility": "public", "verified": true, "language": "vi", "translation": null,
    "likeCount": 12, "commentCount": 3, "likedByMe": false, "savedByMe": false,
    "distanceMeters": 420, "sharedTrip": null, "attachedTrip": null,
    "createdAt": "2027-01-10T04:20:00Z", "updatedAt": "2027-01-10T04:20:00Z", "version": 1 }
], "page": { "nextCursor": "eyJkIjo0MjB9", "hasMore": true },
  "meta": { "basis": "location", "destinationId": null } }
```

- **Quy tắc nghiệp vụ:**
  1. `meta.basis` cho app biết bảng tin đang theo gì: `location` · `trip_city` · `chosen_city` · `none`. Với `none`, `data = []` và app mời chọn thành phố hoặc cho vị trí.
  2. `distanceMeters` chỉ có ở tab `nearby` khi `basis = location`, làm tròn tới 10 m; ngoài ra `null`. Backend **không** trả toạ độ chính xác của người đăng.
  3. Bài do người gọi đăng vẫn hiện ở tab của họ như mọi người (trừ mức `private`, chỉ thấy ở trang cá nhân).
  4. Khi `autoTranslatePosts = true`, bài có `language` khác `vi` đi kèm `translation` (AC-KP-61.4, 78.1); app ghi "Đã dịch từ <tiếng>".
  5. Loại bài theo §1.2 (chặn, ẩn, bị quản trị ẩn). Số lượng trả về có thể ít hơn `limit` dù `hasMore = true`; app gọi tiếp.
  6. Người đang bị khoá nhận `403 ACCOUNT_SUSPENDED` ở mọi endpoint (README §1.3).
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `COMMON_VALIDATION_FAILED` | 422 | `tab` lạ, `limit` ngoài khoảng, `cursor` hỏng | Tải lại từ trang đầu |
| `FEED_DESTINATION_NOT_FOUND` | 404 | `destinationId` không có | Mời chọn lại thành phố |

- **Gọi lại và đồng thời:** đọc, tự idempotent. `cursor` hết hiệu lực (sau 1 giờ `[Sang chốt 17/12/2026 — CQ-E01]`) thì app tải lại từ trang đầu.
- **Dữ liệu và quyền riêng tư:** `location` là vị trí chính xác, dữ liệu nhạy cảm; Backend chỉ dùng để tính khoảng cách trong lời gọi này, **không lưu, không ghi log** (như [ontrip.md](ontrip.md) §2.1). Bài là dữ liệu của người đăng, mức xem quyết ai thấy.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có `post`, `follow`, `block`, chỉ mục khoảng cách (TECH-ARCHITECTURE v0.3 §4.5).
- **Đã chốt 17/12/2026:** CQ-E01, CQ-E02.

### 2.2 `GET /api/app/v1/feed/posts/{postId}` — một bài đầy đủ

- **Mục đích:** mở bài ở RD-09, hoặc mở từ thông báo, kết quả tìm, tin nhắn.
- **Phủ:** AC-KP-61.4 · R-12.1.
- **Màn gọi và luồng:** RD-09.
- **Auth:** Bearer.
- **Response `200`:** `Post` (§3.1) đầy đủ, `photos` đủ tối đa 6 ảnh.
- **Quy tắc nghiệp vụ:** theo §1.2 "Ai thấy bài". Bài `status = hidden` (bị quản trị ẩn) **chỉ tác giả** gọi được, thấy `status = hidden` để app báo "Bài này đã bị ẩn vì vi phạm quy tắc cộng đồng"; người khác nhận `404`.
- **Lỗi:** `FEED_POST_NOT_FOUND` 404.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** như §2.1.
- **Khác GĐ1:** **endpoint mới**.

### 2.3 `GET /api/app/v1/feed/posts/{postId}/comments` — bình luận của một bài

- **Mục đích:** hiện tấm bình luận.
- **Phủ:** AC-KP-63.1, 63.2 · R-12.1.
- **Màn gọi và luồng:** tấm bình luận khi mở; kéo tiếp thì gửi `cursor`.
- **Auth:** Bearer; ai thấy được bài (§1.2) đọc được bình luận.
- **Request:** query `limit` (1–50, mặc định 20), `cursor`.
- **Response `200`:** danh sách `Comment` (§3.3) là **bình luận gốc**, cũ trước (đọc theo thứ tự cuộc trò chuyện), mỗi bình luận kèm `replies` (tối đa 3 câu trả lời đầu) và `replyCount`; `page`.

```json
{ "success": true, "data": [
  { "id": "01900000-0000-7000-8000-0000000d2001", "postId": "01900000-0000-7000-8000-0000000d1001",
    "author": { "accountId": "01900000-0000-7000-8000-000000000a01", "username": "lan.nguyen", "displayName": "Lan", "avatar": null },
    "text": "Quán này đi sáng hay tối thì hợp?", "parentId": null, "replyToAccount": null,
    "likeCount": 1, "likedByMe": false, "replyCount": 1,
    "replies": [ { "id": "01900000-0000-7000-8000-0000000d2002", "postId": "01900000-0000-7000-8000-0000000d1001",
      "author": { "accountId": "01900000-0000-7000-8000-000000000a02", "username": "ha.tran", "displayName": "Hà", "avatar": null },
      "text": "Sáng sớm nhé, đỡ đông.", "parentId": "01900000-0000-7000-8000-0000000d2001",
      "replyToAccount": { "accountId": "01900000-0000-7000-8000-000000000a01", "displayName": "Lan" },
      "likeCount": 0, "likedByMe": false, "replyCount": 0, "replies": [], "createdAt": "2027-01-10T05:00:00Z" } ],
    "createdAt": "2027-01-10T04:40:00Z" }
], "page": { "nextCursor": null, "hasMore": false } }
```

- **Quy tắc nghiệp vụ:** bình luận của người đã chặn nhau với người gọi **không hiện** (kể cả câu trả lời). Bình luận của tài khoản đã xoá hiện tên "Người dùng đã xoá" `[Sang chốt 17/12/2026 — CQ-E03]`. Muốn xem hết câu trả lời của một bình luận gốc: `GET /api/app/v1/feed/comments/{commentId}/replies`, cùng khuôn `limit`, `cursor`, `page`, trả `Comment` là câu trả lời, cũ trước.
- **Lỗi:** `FEED_POST_NOT_FOUND` 404 · `FEED_COMMENT_NOT_FOUND` 404 (cho `…/replies`).
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** bình luận là PII (có thể nhắc tên, nơi); không ghi log nội dung.
- **Khác GĐ1:** **endpoint mới**.

### 2.4 `POST /api/app/v1/feed/posts/{postId}/comments` — viết bình luận hoặc trả lời

- **Mục đích:** gửi một bình luận gốc, hoặc trả lời một bình luận.
- **Phủ:** AC-KP-63.1.
- **Màn gọi và luồng:** tấm bình luận khi bấm gửi.
- **Auth:** Bearer; ai thấy được bài.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `text` | string | ✔ | 1–1.000 ký tự sau khi bỏ khoảng trắng hai đầu `[Sang chốt 17/12/2026 — CQ-E03]` | PII | Nội dung |
| body | `replyToCommentId` | UUIDv7 \| null | — | Một bình luận của bài này; `null` = bình luận gốc | thường | Trả lời câu nào |

```json
{ "text": "Sáng sớm nhé, đỡ đông.", "replyToCommentId": "01900000-0000-7000-8000-0000000d2001" }
```

- **Response `201`:** `Comment` (§3.3). Nếu `replyToCommentId` là một câu trả lời, `parentId` trả về là bình luận gốc của nó và `replyToAccount` là tác giả câu được trả lời (§1.2).
- **Quy tắc nghiệp vụ:** không bình luận được khi hai bên đã chặn nhau hoặc bài không còn hiện: `404 FEED_POST_NOT_FOUND`. Tác giả bài và người được trả lời nhận thông báo `feed.comment.received` (loại cộng đồng, [notification.md](notification.md) §1.4), trừ khi tự bình luận bài của mình.
- **Lỗi:** `FEED_POST_NOT_FOUND` 404 · `FEED_COMMENT_NOT_FOUND` 404 (`replyToCommentId` không thuộc bài) · `FEED_COMMENT_INVALID` 422 (fieldError tại `text`) · `COMMON_RATE_LIMITED` 429 · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng bình luận, không trùng.
- **Dữ liệu và quyền riêng tư:** như §2.3.
- **Khác GĐ1:** **endpoint mới**.

### 2.5 `DELETE /api/app/v1/feed/comments/{commentId}` — xoá bình luận

- **Mục đích:** xoá một bình luận.
- **Phủ:** AC-KP-63.2.
- **Màn gọi và luồng:** tấm bình luận, báo "Đã xoá bình luận".
- **Auth:** Bearer; người viết, hoặc tác giả của bài.
- **Response `200`:** `{ "commentId": "…", "deleted": true, "deletedReplyCount": 2 }`.
- **Quy tắc nghiệp vụ:** xoá bình luận gốc thì mọi câu trả lời cũng không hiện, và lượt thích của chúng bị xoá. Xoá một câu trả lời chỉ xoá câu đó. `commentCount` của bài giảm theo.
- **Lỗi:** `FEED_COMMENT_NOT_FOUND` 404 (không có, hoặc không đủ quyền: như không tồn tại).
- **Gọi lại và đồng thời:** gọi lại ⇒ `404`; app coi là đã xoá.
- **Dữ liệu và quyền riêng tư:** xoá hẳn.
- **Khác GĐ1:** **endpoint mới**.

### 2.6 `PUT` và `DELETE /api/app/v1/feed/posts/{postId}/like` — thích, bỏ thích bài

- **Mục đích:** đặt trạng thái thích của người gọi với một bài.
- **Phủ:** FR-KP-63 (thích).
- **Màn gọi và luồng:** nút tim ở RD-60, RD-09.
- **Auth:** Bearer; ai thấy được bài.
- **Response `200`:** `{ "postId": "…", "likedByMe": true, "likeCount": 13 }` (`PUT`); `likedByMe = false` (`DELETE`).
- **Quy tắc nghiệp vụ:** mỗi người một lượt thích mỗi bài. `PUT` khi đã thích, `DELETE` khi chưa thích: đều `200`, không đổi. Thích bài của người khác gửi thông báo `feed.like.received` một lần cho tác giả (không lặp khi bấm bỏ rồi thích lại trong 24 giờ `[Sang chốt 17/12/2026 — CQ-E03]`).
- **Lỗi:** `FEED_POST_NOT_FOUND` 404.
- **Gọi lại và đồng thời:** `PUT`, `DELETE` đặt trạng thái nên tự idempotent.
- **Dữ liệu và quyền riêng tư:** ai thích gì: chỉ tác giả thấy số, không có danh sách người thích `[Sang chốt 17/12/2026 — CQ-E03]`.
- **Khác GĐ1:** **endpoint mới**.

### 2.7 `PUT` và `DELETE /api/app/v1/feed/comments/{commentId}/like` — thích, bỏ thích bình luận

- **Mục đích:** như §2.6, cho một bình luận.
- **Phủ:** FR-KP-63 ("trả lời, thích, xoá" bình luận).
- **Màn gọi và luồng:** tấm bình luận.
- **Auth:** Bearer; ai thấy được bài chứa bình luận.
- **Response `200`:** `{ "commentId": "…", "likedByMe": true, "likeCount": 2 }`.
- **Quy tắc nghiệp vụ, Gọi lại và đồng thời, Dữ liệu và quyền riêng tư:** như §2.6.
- **Lỗi:** `FEED_COMMENT_NOT_FOUND` 404.
- **Khác GĐ1:** **endpoint mới**.

### 2.8 `POST /api/app/v1/itinerary/trips/{tripId}/itinerary/unscheduled-suggestions` — đưa nơi trong bài vào "gợi ý chưa xếp giờ"

- **Mục đích:** thêm nơi của một bài check-in vào phần "gợi ý chưa xếp giờ" của một chuyến chưa đi xong. Endpoint thuộc domain `itinerary` ([itinerary.md](itinerary.md) §2.7 xếp gợi ý đó vào ngày), nằm ở file này vì chỉ bài viết gọi nó.
- **Phủ:** AC-KP-63.3.
- **Màn gọi và luồng:** RD-09, nút "Thêm nơi này vào chuyến" → chọn chuyến (danh sách chuyến chưa đi xong: [trip-manage.md](trip-manage.md) §2.1 với `phase` = `ongoing`, `upcoming`) → báo "Đã thêm vào chuyến <tên>, phần Chưa xếp giờ".
- **Auth:** Bearer; `owner`, `editor` của chuyến.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| path | `tripId` | UUIDv7 | ✔ | Chuyến của người gọi, chưa đi xong | thường | |
| body | `placeId` | UUIDv7 | ✔ | Nơi có trong dữ liệu địa điểm | thường | Nơi cần thêm |
| body | `source` | enum | ✔ | `post` · `place_detail` · `event` | thường | Thêm từ đâu (để Backend ghi nhật ký) |
| body | `sourcePostId` | UUIDv7 \| null | — | Bắt buộc khi `source = post` | thường | Bài chứa nơi đó |

```json
{ "placeId": "01900000-0000-7000-8000-0000000e0101", "source": "post", "sourcePostId": "01900000-0000-7000-8000-0000000d1001" }
```

- **Response `201`:** `UnscheduledSuggestion` ([itinerary.md](itinerary.md) §3) vừa tạo, kèm `tripName` để app ghi lời báo.
- **Quy tắc nghiệp vụ:**
  1. Chuyến đã đi xong trả `409 ITINERARY_TRIP_ENDED`; chuyến chưa có lịch trình trả `409 ITINERARY_NOT_FOUND` (app hướng người dùng lên lịch trước).
  2. Nơi đã có trong lịch trình hoặc đã là gợi ý: trả `200` với gợi ý có sẵn, không tạo bản trùng.
  3. Nơi chưa có dữ liệu ("chưa hỗ trợ", R-11.1) vẫn thêm được; nơi không có toạ độ thì không lên bản đồ.
  4. Ghi một dòng nhật ký thay đổi của chuyến ([collab.md](collab.md) §2.17).
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `TRIP_NOT_EDITOR` 403 · `ITINERARY_TRIP_ENDED` 409 · `ITINERARY_NOT_FOUND` 409 · `PLACE_NOT_FOUND` 404 · `FEED_POST_NOT_FOUND` 404 · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng gợi ý.
- **Dữ liệu và quyền riêng tư:** không có dữ liệu mới.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): "gợi ý chưa xếp giờ" chỉ do AI sinh, chưa có đường thêm tay.

### 2.9 `POST /api/app/v1/feed/posts/{postId}/translation` — dịch một bài sang tiếng Việt

- **Mục đích:** dịch chữ của một bài sang tiếng Việt khi người dùng bấm nút.
- **Phủ:** AC-KP-78.1 → 78.3 · E-11.
- **Màn gọi và luồng:** RD-60, RD-09 nút "Dịch sang tiếng Việt"; bấm lại "Xem bản gốc" là việc của app, không gọi API.
- **Auth:** Bearer; ai thấy được bài.
- **Header:** `Authorization`. Kết quả cùng bài không đổi nên không cần `Idempotency-Key`.
- **Request:** thân `{}`.
- **Response `200`:** `Translation` (§3.4).

```json
{ "success": true, "data": { "postId": "01900000-0000-7000-8000-0000000d1001", "sourceLanguage": "en", "targetLanguage": "vi",
  "text": "Mì Quảng rất đậm vị, đi sớm đỡ đông.", "translatedAt": "2027-01-10T05:10:00Z" } }
```

- **Quy tắc nghiệp vụ:**
  1. Dịch **chữ của bài** (`story` của bài check-in, `caption` của bài chuyến), không dịch tên nơi, bình luận hay ảnh.
  2. Bài đã là tiếng Việt (`language = vi`): `422 FEED_TRANSLATION_NOT_NEEDED`. Bài chưa nhận ra ngôn ngữ (`language = null`): dịch bằng nhận dạng tự động của dịch vụ dịch.
  3. Bản dịch được lưu theo bài (một bản mỗi ngôn ngữ đích) và dùng lại cho mọi người, để không gọi dịch vụ ngoài hai lần cho cùng bài. Sửa chữ của bài thì xoá bản dịch.
  4. **Không trừ hạn mức AI** (AC-KP-78.3). Có giới hạn tần suất chống lạm dụng `[Sang chốt 17/12/2026 — CQ-E04]`.
- **Lỗi:** `FEED_POST_NOT_FOUND` 404 · `FEED_TRANSLATION_NOT_NEEDED` 422 · `FEED_TRANSLATION_UNAVAILABLE` 503 (dịch vụ dịch lỗi; app báo "Chưa dịch được lúc này", thử lại sau) · `COMMON_RATE_LIMITED` 429.
- **Gọi lại và đồng thời:** gọi lại trả bản đã lưu.
- **Dữ liệu và quyền riêng tư:** chữ của bài được gửi cho dịch vụ dịch máy (§3.5). Không gửi tên tác giả, mã bài, ảnh.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có tích hợp dịch (TECH-ARCHITECTURE v0.3 §4.6).
- **Đã chốt 17/12/2026:** CQ-E04.

## 3. Mô hình dữ liệu

### 3.1 `Post`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | |
| `kind` | enum | — | | thường | `checkin` · `trip` |
| `status` | enum | — | | thường | `visible` · `hidden` (bị quản trị ẩn, chỉ tác giả thấy) |
| `author` | `AuthorRef` | — | | PII | [profile.md](profile.md) §3.1 |
| `place` | `PlaceRef` | ✔ | Bài chuyến | thường | Nơi check-in (§3.6) |
| `photos` | `MediaRef[]` | — | | PII | Bài check-in 1–6 ảnh; bài chuyến: một ảnh bìa; trong danh sách bảng tin có thể chỉ trả ảnh đầu |
| `story` | string | ✔ | Chưa viết, hoặc bài chuyến | PII | Bài check-in: chữ định dạng giới hạn (§3.7) |
| `caption` | string | ✔ | Chưa viết, hoặc bài check-in | PII | Bài chuyến: lời giới thiệu ([share.md](share.md) §3.2) |
| `ratings` | `FourRatings` | ✔ | Không chấm, hoặc bài chuyến | thường | §3.2; mặt nào không chấm là `null` |
| `costVnd` | integer | ✔ | Không nhập | thường | VND số nguyên |
| `visibility` | enum | — | | thường | `public` · `followers` · `private` `[Sang chốt 17/12/2026 — CQ-E05]`; bài chuyến luôn `public` |
| `verified` | boolean | — | | thường | Đã xác thực: đăng trong 1 km và trong ngày (R-09.6); bài chuyến luôn `false` |
| `language` | string | ✔ | Chưa nhận ra | thường | ISO 639-1, Backend nhận dạng khi đăng |
| `translation` | `Translation` | ✔ | Không cần dịch, hoặc công tắc tắt | PII | §3.4 |
| `likeCount`, `commentCount` | integer | — | | thường | |
| `likedByMe`, `savedByMe` | boolean | — | | thường | |
| `distanceMeters` | integer | ✔ | Không phải tab `nearby` theo vị trí | thường | Làm tròn 10 m |
| `sharedTrip` | `SharedTripSummary` | ✔ | Bài check-in | thường | [shared-trip.md](shared-trip.md) §3.1 |
| `attachedTrip` | `{ tripId, title }` | ✔ | Chưa gắn chuyến, hoặc người gọi không phải tác giả | thường | Chỉ tác giả thấy chuyến đã gắn |
| `createdAt`, `updatedAt` | ISO UTC | — | | thường | |
| `version` | integer | — | | thường | Tăng mỗi lần tác giả sửa; dùng ở [checkin.md](checkin.md) §2.3 |

### 3.2 `FourRatings`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `food` | integer 1–5 | ✔ | Không chấm, hoặc nơi không bán đồ ăn | thường | Đồ ăn |
| `price` | integer 1–5 | ✔ | Không chấm | thường | Giá cả |
| `space` | integer 1–5 | ✔ | Không chấm | thường | Không gian |
| `service` | integer 1–5 | ✔ | Không chấm | thường | Dịch vụ |

### 3.3 `Comment`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | |
| `postId` | UUIDv7 | — | | thường | |
| `author` | `AuthorRef` | — | | PII | Tài khoản đã xoá: `displayName = "Người dùng đã xoá"` |
| `text` | string | — | | PII | ≤ 1.000 ký tự |
| `parentId` | UUIDv7 | ✔ | Bình luận gốc | thường | Bình luận gốc của câu trả lời |
| `replyToAccount` | `{ accountId, displayName }` | ✔ | Bình luận gốc | PII | Người được trả lời |
| `likeCount` | integer | — | | thường | |
| `likedByMe` | boolean | — | | thường | |
| `replyCount` | integer | — | | thường | Chỉ bình luận gốc có giá trị khác 0 |
| `replies` | `Comment[]` | — | | PII | Tối đa 3 câu đầu; rỗng ở câu trả lời |
| `createdAt` | ISO UTC | — | | thường | |

### 3.4 `Translation`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `postId` | UUIDv7 | — | | thường | Chỉ có ở response §2.9 |
| `sourceLanguage` | string | — | | thường | Tiếng gốc, ISO 639-1; app ghi "Đã dịch từ <tiếng>" |
| `targetLanguage` | string | — | | thường | Luôn `vi` |
| `text` | string | — | | PII | Bản dịch |
| `translatedAt` | ISO UTC | — | | thường | |

### 3.5 Dữ liệu gửi dịch vụ ngoài — khai Data safety

| Gửi | Không gửi |
|---|---|
| Chữ của bài (lời kể hoặc lời giới thiệu), dạng văn bản | Tên, tên người dùng, mã tài khoản, ảnh, vị trí, mã bài, bình luận |

Mục này **mới so với GĐ1**: dữ liệu người dùng tạo (lời kể) gửi cho bên thứ ba (dịch vụ dịch). Nhà cung cấp dịch chốt ở ADR phía Backend (OQ-25); chưa biết có giữ nội dung gửi tới không `[chờ xác nhận — OQ-25]`.

### 3.6 `PlaceRef`

`{ placeId, name, type, destinationName }`: tóm tắt nơi để hiện trên thẻ bài, không có giờ mở cửa, giá. Chi tiết nơi: [place.md](place.md) §2.1.

### 3.7 Chữ định dạng của `story`

Chỉ giữ **in đậm** (`**…**`), *in nghiêng* (`*…*`), danh sách (`- …` mỗi dòng) và xuống dòng (AC-KP-62.6). Mọi định dạng khác bị Backend bỏ, giữ chữ. App dựng hiển thị từ chuỗi này; không có HTML.

### Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `Post.kind` | `checkin` bài check-in · `trip` bài chuyến | FR-KP-62, FR-CD-48 |
| `Post.status` | `visible` hiện · `hidden` bị ẩn | FR-QT-80 |
| `Post.visibility` | `public` công khai · `followers` chỉ người theo dõi · `private` chỉ mình tôi | AC-KP-62 "ai xem được" `[Sang chốt 17/12/2026 — CQ-E05]` |
| `tab` | `nearby` nơi đang ở · `for_you` Dành cho bạn · `following` Bạn bè | AC-KP-61 |
| `meta.basis` | `location` · `trip_city` · `chosen_city` · `none` | AC-KP-61.1 |

App gặp giá trị lạ: README §1.1. Riêng `kind` lạ, app **bỏ bài đó** (không hiển thị được), không báo lỗi.

### Vòng đời

| Từ | Sang | Do việc gì |
|---|---|---|
| (không có) | `visible` | Đăng bài ([checkin.md](checkin.md) §2.2, [share.md](share.md) §2.3) |
| `visible` | `hidden` | Quản trị ẩn (nhóm F) |
| `hidden` | `visible` | Quản trị mở lại |
| `visible`, `hidden` | (xoá) | Tác giả xoá, hoặc gỡ bài chuyến ([share.md](share.md) §2.4), hoặc xoá tài khoản |

### Lỗi theo trường

Dùng khuôn `fieldErrors` của [trip.md](trip.md) §3. Trường: `text`, `replyToCommentId`, `tab`, `limit`.

### Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Bài, ảnh | PII | Cơ sở dữ liệu Backend; ảnh ở kho ảnh ([media.md](media.md)) | Tới khi tác giả xoá | Xoá |
| Bình luận | PII | Cơ sở dữ liệu Backend | Tới khi xoá bình luận hoặc bài | Xoá bình luận của người đó; câu trả lời của người khác dưới nó cũng mất `[Sang chốt 17/12/2026 — CQ-E03]` |
| Lượt thích | thường | Cơ sở dữ liệu Backend | Tới khi bỏ thích hoặc xoá bài | Xoá |
| Bản dịch | PII | Cơ sở dữ liệu Backend | Tới khi bài sửa chữ hoặc bị xoá | Xoá cùng bài |
| Vị trí ở §2.1 | nhạy cảm | Không lưu | Chỉ trong lời gọi | — |

## 4. Mã lỗi

Mã chung: README §1.3. Mã `MEDIA_*`: [media.md](media.md) §4. `TRIP_NOT_FOUND`: [trip.md](trip.md) §4. `TRIP_NOT_EDITOR`: [itinerary.md](itinerary.md) §4.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `FEED_POST_NOT_FOUND` | 404 | Không tìm thấy bài viết này. | Post not found. | Về bảng tin; bài đã xoá, ẩn hoặc không còn xem được |
| `FEED_COMMENT_NOT_FOUND` | 404 | Không tìm thấy bình luận này. | Comment not found. | Tải lại bình luận |
| `FEED_COMMENT_INVALID` | 422 | Bình luận chưa gửi được. Hãy kiểm tra lại nội dung. | Your comment couldn't be sent. | Hiện dưới ô, theo `fieldErrors` |
| `FEED_DESTINATION_NOT_FOUND` | 404 | Không tìm thấy thành phố này. | City not found. | Mời chọn lại |
| `FEED_TRANSLATION_NOT_NEEDED` | 422 | Bài này đã bằng tiếng Việt. | This post is already in Vietnamese. | Ẩn nút dịch |
| `FEED_TRANSLATION_UNAVAILABLE` | 503 | Chưa dịch được lúc này. Bạn thử lại sau nhé. | Translation is unavailable right now. | Cho thử lại |
| `ITINERARY_TRIP_ENDED` | 409 | Chuyến này đã đi xong, không thêm nơi được nữa. | This trip has ended. | Mời chọn chuyến khác |

## 5. Mock

Bearer `mock:user-a`, `mock:user-b` (đã chặn nhau với `user-a`), `mock:viewer`. Bảng tin mock có 25 bài, `limit = 20` cho trang hai.

| Đầu vào | Kết quả |
|---|---|
| §2.1 `tab = nearby` kèm `location` | 20 bài, `distanceMeters` tăng dần, `meta.basis = location` |
| §2.1 `tab = nearby` không `location`, không `destinationId` | `data = []`, `meta.basis = none` |
| §2.1 `tab = following` | Bài của người mock đã theo dõi, mới trước |
| §2.1 với tài khoản `mock:user-b` | Không có bài của `user-a` |
| §2.2 id kết thúc `…d1fff` | `404 FEED_POST_NOT_FOUND` |
| §2.2 id kết thúc `…d1ee1` (bài bị ẩn) | `200` `status = hidden` với tác giả; `404` với người khác |
| §2.4 `text` 1.001 ký tự | `422 FEED_COMMENT_INVALID` |
| §2.5 xoá bình luận gốc có 2 câu trả lời | `200` `deletedReplyCount = 2` |
| §2.8 chuyến đã đi xong | `409 ITINERARY_TRIP_ENDED` |
| §2.9 bài `language = en` | `200` bản dịch cố định |
| §2.9 bài `language = vi` | `422 FEED_TRANSLATION_NOT_NEEDED` |
| §2.9 bài id kết thúc `…d1dd1` | `503 FEED_TRANSLATION_UNAVAILABLE` |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm E phần 1: bảng tin ba tab, bài, bình luận, thích, đưa nơi vào chuyến, dịch bài. Nguồn: PRD v0.8 FR-KP-61, 63, 78. Chờ duyệt | Chưa. Endpoint mới; **cần sửa `_conventions.md` cho phân trang theo con trỏ**; Settings thêm `autoTranslatePosts`; cần khai Data safety mục dịch |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-E01 | Phân trang theo con trỏ cho danh sách cuộn vô tận (đổi `_conventions.md`); `cursor` hết hạn sau bao lâu | §1.2, §2.1 | **Đã chốt 17/12/2026:** Con trỏ, `page {nextCursor, hasMore}`; hết hạn 1 giờ |
| CQ-E02 | Cách xếp tab "Dành cho bạn" | §2.1 | **Đã chốt 17/12/2026:** Hợp điểm đến và sở thích, rồi mới trước; chưa có thuật toán |
| CQ-E03 | Bình luận tối đa 1.000 ký tự; hai tầng; không có danh sách người thích; bình luận của tài khoản đã xoá thế nào | §1.2, §2.4, §2.6 | **Đã chốt 17/12/2026:** Như đã ghi; xoá tài khoản thì xoá bình luận và câu trả lời dưới nó |
| CQ-E04 | Giới hạn tần suất dịch bài | §2.9 | **Đã chốt 17/12/2026:** Mở, theo OQ-12 |
| CQ-E05 | Bộ mức "ai xem được" của bài check-in | §3.1 | **Đã chốt 17/12/2026:** `public`, `followers`, `private` |
| OQ-25 | Nhà cung cấp dịch máy; có giữ nội dung gửi tới không | §3.5 | Mở, chốt ở ADR phía Backend |
