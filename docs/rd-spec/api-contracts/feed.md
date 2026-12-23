---
version: v0.2-draft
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

- **Đường dẫn:** theo staging, domain `community` (`/api/app/v1/community/feed`, `/api/app/v1/community/posts/{postId}/…`), khớp `community-api.md` v0.1.3 §2.7, §2.8 đã ký. Phần `[chưa có trên staging]` đặt cùng khuôn `/community/posts/…`. Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2.
- **Loại bài (`kind`):** staging có `shared_trip` (chuyến ở mức `public`, [share.md](share.md) §2.3), mã bài là `sharedTripId`. `check_in` (bài check-in, [checkin.md](checkin.md)) là `[chưa có trên staging]`; khi có dùng cùng các endpoint `/community/posts/{postId}/…` (`community-api.md` §1.2, v0.2).
- **Phân trang:** `limit` (1–50, mặc định 20), `offset`, trả `pagination` như staging (README §1.5). Đề xuất con trỏ (CQ-E01) bỏ để khớp staging.
- **Ai thấy bài** (R-12.1, R-12.4): bài chỉ hiện với người gọi khi cả bốn điều kiện đúng: (1) mức xem của bài cho phép (§3.1 `visibility`); (2) hai người **chưa chặn nhau**; (3) người gọi **chưa ẩn** bài đó hay ẩn mọi bài của tác giả; (4) bài chưa bị quản trị ẩn (`status = visible`). Không đủ một trong bốn thì bài **không có trong danh sách** và mọi endpoint theo bài trả `404 COMMUNITY_POST_NOT_FOUND`, như không tồn tại. Backend **không bao giờ** nói là do chặn.
- **Tab "nơi đang ở"** `[chưa có trên staging]`. **Vị trí người gọi nằm trong thân, không nằm trong URL** (nhạy cảm, không lưu, không ghi log): bảng tin tab "nơi đang ở" dùng `POST` đọc (§2.1) như [ontrip.md](ontrip.md) §2.1.
- **Tab "nơi đang ở"** (AC-KP-61.1): bài trong **15 km** quanh vị trí, gần trước. Chưa cho vị trí thì theo thành phố của chuyến đang đi, nếu không có thì theo thành phố người dùng đã chọn (`destinationId`). Không có cả ba: trả danh sách rỗng và `meta.basis = none`, app mời chọn thành phố.
- **Tab "Dành cho bạn":** staging trả chuyến `public` của mọi người, mới đăng hoặc mới cập nhật trước, chưa cá nhân hoá (`community-api.md` CQ-CM-02). Xếp theo độ hợp (CQ-E02): `[chưa có trên staging]`. **Tab "Bạn bè":** bài của người mình **theo dõi**, mới trước (AC-KP-61.2); gồm cả bài mức "chỉ người theo dõi".
- **Bình luận** (AC-KP-63.1, 63.2): hai tầng. Trả lời một bình luận gốc thì nằm ngay dưới nó. Trả lời một **câu trả lời** thì vẫn xếp dưới bình luận gốc đó, kèm `replyToAccount` để app hiện "trả lời Lan". Xoá bình luận gốc thì mọi câu trả lời của nó cũng mất. Staging nhận 1–300 ký tự mỗi bình luận (bản trước đề xuất 1.000, CQ-E03; lệch, README §1.7). `replyToAccount` ("trả lời Lan"): `[chưa có trên staging]`, app tự lấy tên từ câu được trả lời.
- **Ai xoá được bình luận:** người viết, và tác giả của bài (xoá bình luận dưới bài của mình).
- **Công tắc dịch** `[chưa có trên staging]` (AC-KP-78.1, 78.2): chỉ dịch **sang tiếng Việt** (app chỉ có tiếng Việt, journal mục 36). Khi `autoTranslatePosts = true` ở Cài đặt, Backend đính sẵn `translation` vào bài có `language` khác `vi`; khi tắt, `translation = null` và người dùng bấm nút để gọi §2.9. Công tắc là field mới của Cài đặt ([account.md](account.md) §3.3, mặc định `false`).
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
| Cuộn tiếp | RD-60 | §2.1 với `offset` tăng dần |
| Mở bài đầy đủ | RD-09 | §2.2, rồi §2.3 |
| Bình luận, trả lời | Tấm bình luận | §2.3 → §2.4; xoá §2.5 |
| Thích | RD-60, RD-09 | §2.6, §2.7 |
| Đưa nơi vào chuyến | RD-09 | [trip-manage.md](trip-manage.md) §2.1 lấy chuyến chưa đi xong → §2.8 |
| Gửi bài | M04 | [chat.md](chat.md) §2.6 |
| Dịch | RD-60, RD-09 | §2.9 |

## 2. Endpoint

### 2.1 `GET /api/app/v1/community/feed` — bảng tin theo tab

- **Mục đích:** lấy một trang bài của một tab.
- **Phủ:** AC-KP-61.2, 61.3 · R-12.1.
- **Màn gọi và luồng:** RD-60 khi mở và khi đổi tab; RD-60b khi cuộn; RD-01 mục "Lịch trình mọi người đã đi".
- **Auth:** Bearer.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| query | `tab` | enum | ✔ | `for_you` · `following`; `nearby` là `[chưa có trên staging]` | thường | Tab đang xem |
| query | `destinationId` | UUIDv7 | — | | thường | Lọc theo điểm đến |
| query | `limit` | integer | — | 1–50, mặc định 20 | thường | |
| query | `offset` | integer | — | ≥ 0 | thường | |

- **Response `200`:** `FeedItem[]` (§3.1) kèm `pagination`. Mẫu: [shared-trip.md](shared-trip.md) §2.1.
- **Quy tắc nghiệp vụ:**
  1. `for_you`: chuyến `public` của mọi người, mới đăng hoặc mới cập nhật trước. `following`: chuyến `public` của người mình theo dõi, mới trước (AC-KP-61.2); bỏ chuyến của chính mình.
  2. Lọc bỏ bài đã ẩn, người đã ẩn, chặn hai chiều (§1.2, AC-KP-61.3).
  3. Người đang bị khoá nhận `403 ACCOUNT_SUSPENDED` (README §1.3) `[chưa có trên staging]`.
  4. Tab `nearby` theo vị trí (AC-KP-61.1), `distanceMeters`, `meta.basis`, bản dịch đính sẵn (AC-KP-61.4): `[chưa có trên staging]`. Khi Backend làm, vị trí đi trong thân của một `POST` đọc, không lưu, không ghi log (như [ontrip.md](ontrip.md) §2.1).
- **Lỗi:** `COMMON_VALIDATION_FAILED` 422 (`tab` lạ, `limit`, `offset` ngoài khoảng).
- **Staging:** có. `community-api.md` §2.7.

### 2.2 `GET /api/app/v1/community/posts/{postId}` — một bài đầy đủ `[chưa có trên staging]`

- **Mục đích:** mở bài ở RD-09, hoặc mở từ thông báo, kết quả tìm, tin nhắn.
- **Phủ:** AC-KP-61.4 · R-12.1.
- **Cách làm theo staging hiện có:** bài là chuyến chia sẻ ⇒ mở bằng [shared-trip.md](shared-trip.md) §2.2 (`GET /community/shared-trips/{sharedTripId}`). Endpoint chung cho mọi loại bài chỉ cần khi có bài check-in.
- **Quy tắc nghiệp vụ (đề xuất):** theo §1.2 "Ai thấy bài". Bài bị quản trị ẩn chỉ tác giả gọi được, thấy `status = hidden`; người khác nhận `404 COMMUNITY_POST_NOT_FOUND`.

### 2.3 `GET /api/app/v1/community/posts/{postId}/comments` — bình luận của một bài

- **Mục đích:** hiện tấm bình luận.
- **Phủ:** AC-KP-63.1, 63.2 · R-12.1.
- **Màn gọi và luồng:** tấm bình luận khi mở; kéo tiếp thì tăng `offset`.
- **Auth:** Bearer; theo "Quyền trên chuyến được chia sẻ" (`community-api.md` §2).
- **Request:** query `limit` (1–50, mặc định 20), `offset`.
- **Response `200`:** `Comment[]` (§3.3) là **bình luận gốc**, cũ trước; mỗi bình luận có `replies` (cũ trước, tối đa 50); `pagination` tính trên bình luận gốc.

```json
{ "success": true, "data": [
  { "id": "01900000-0000-7000-8000-0000000d2001", "postId": "01900000-0000-7000-8000-0000000c0001", "parentCommentId": null,
    "author": { "accountId": "01900000-0000-7000-8000-000000000a01", "displayName": "Lan", "username": "lan.nguyen", "isFollowing": false },
    "content": "Quán này đi sáng hay tối thì hợp?", "likeCount": 1, "isLiked": false, "canDelete": false,
    "replies": [ { "id": "01900000-0000-7000-8000-0000000d2002", "postId": "01900000-0000-7000-8000-0000000c0001", "parentCommentId": "01900000-0000-7000-8000-0000000d2001",
      "author": { "accountId": "01900000-0000-7000-8000-000000000a02", "displayName": "Hà", "username": "ha.tran", "isFollowing": true },
      "content": "Sáng sớm nhé, đỡ đông.", "likeCount": 0, "isLiked": false, "canDelete": true, "replies": null, "createdAt": "2027-01-10T05:00:00Z" } ],
    "createdAt": "2027-01-10T04:40:00Z" } ],
  "pagination": { "limit": 20, "offset": 0, "total": 1 } }
```

- **Quy tắc nghiệp vụ:** bình luận của người đã chặn nhau với người gọi không hiện. Bình luận mình đã báo cáo không còn hiện với mình (RD-09h). Xem thêm câu trả lời (`GET /comments/{id}/replies` của bản trước): bỏ, vì staging trả tối đa 50 câu trả lời trong `replies`. Tên "Người dùng đã xoá" cho tài khoản đã xoá (CQ-E03): staging xoá luôn bình luận khi xoá tài khoản (`community-api.md` §3.13).
- **Lỗi:** `COMMUNITY_POST_NOT_FOUND` 404.
- **Dữ liệu và quyền riêng tư:** bình luận là PII; không ghi log nội dung.
- **Staging:** có. `community-api.md` §2.8.

### 2.4 `POST /api/app/v1/community/posts/{postId}/comments` — viết bình luận hoặc trả lời

- **Mục đích:** gửi một bình luận gốc, hoặc trả lời một bình luận.
- **Phủ:** AC-KP-63.1.
- **Màn gọi và luồng:** tấm bình luận khi bấm gửi.
- **Auth:** Bearer. **Header:** `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `content` | string | ✔ | 1–300 ký tự sau khi cắt khoảng trắng | PII | Nội dung |
| body | `replyToCommentId` | UUIDv7 \| null | — | Một bình luận của bài này; `null` = bình luận gốc | thường | Trả lời câu nào |

```json
{ "content": "Sáng sớm nhé, đỡ đông.", "replyToCommentId": "01900000-0000-7000-8000-0000000d2001" }
```

- **Response `201`:** `Comment` (§3.3). Trả lời một câu trả lời ⇒ Backend gắn vào bình luận gốc của nó, chỉ thụt một tầng (AC-KP-63.1).
- **Quy tắc nghiệp vụ:** không có quyền với bài ⇒ `404 COMMUNITY_POST_NOT_FOUND`. Thông báo `feed.comment.received` cho tác giả bài và người được trả lời: theo [notification.md](notification.md).
- **Lỗi:** `COMMUNITY_POST_NOT_FOUND` 404 · `COMMUNITY_COMMENT_PARENT_INVALID` 422 · `COMMON_VALIDATION_FAILED` 422 (fieldError `content`) · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng bình luận, không trùng.
- **Staging:** có. `community-api.md` §2.8.

### 2.5 `DELETE /api/app/v1/community/posts/{postId}/comments/{commentId}` — xoá bình luận

- **Mục đích:** xoá một bình luận.
- **Phủ:** AC-KP-63.2.
- **Màn gọi và luồng:** tấm bình luận, báo "Đã xoá bình luận". Nút xoá hiện khi `canDelete = true`.
- **Auth:** Bearer; người viết, hoặc chủ bài.
- **Response `200`:** `{ "deletedAt": "…" }`.
- **Quy tắc nghiệp vụ:** xoá bình luận gốc thì câu trả lời của nó cũng không hiện (AC-KP-63.2). `commentCount` của bài giảm theo. `deletedReplyCount` của bản trước: bỏ.
- **Lỗi:** `COMMUNITY_COMMENT_NOT_FOUND` 404 (không có, hoặc không đủ quyền).
- **Staging:** có. `community-api.md` §2.8.

### 2.6 `PUT` và `DELETE /api/app/v1/community/posts/{postId}/like` — thích, bỏ thích bài

- **Mục đích:** đặt trạng thái thích của người gọi với một bài.
- **Phủ:** FR-KP-63 (thích).
- **Màn gọi và luồng:** nút tim ở RD-60, RD-09, RD-10.
- **Auth:** Bearer.
- **Response `200`:** PUT `{ "isLiked": true, "likeCount": 31 }` · DELETE `{ "isLiked": false, "likeCount": 30 }`.
- **Quy tắc nghiệp vụ:** mỗi người một lượt thích mỗi bài; lặp lại không tăng số. Thông báo `feed.like.received` không lặp trong 24 giờ (CQ-E03): theo [notification.md](notification.md).
- **Lỗi:** `COMMUNITY_POST_NOT_FOUND` 404.
- **Staging:** có. `community-api.md` §2.8.

### 2.7 `PUT` và `DELETE /api/app/v1/community/posts/{postId}/comments/{commentId}/like` — thích, bỏ thích bình luận

- **Mục đích:** như §2.6, cho một bình luận.
- **Phủ:** FR-KP-63 ("trả lời, thích, xoá" bình luận).
- **Auth:** Bearer.
- **Response `200`:** PUT `{ "isLiked": true, "likeCount": 3 }` · DELETE `{ "isLiked": false, "likeCount": 2 }`.
- **Lỗi:** `COMMUNITY_COMMENT_NOT_FOUND` 404.
- **Staging:** có. `community-api.md` §2.8.

### 2.8 `POST /api/app/v1/itinerary/trips/{tripId}/itinerary/unscheduled-suggestions` — đưa nơi trong bài vào "gợi ý chưa xếp giờ" `[chưa có trên staging]`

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
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `TRIP_NOT_EDITOR` 403 · `ITINERARY_TRIP_ENDED` 409 · `ITINERARY_NOT_FOUND` 409 · `PLACE_NOT_FOUND` 404 · `COMMUNITY_POST_NOT_FOUND` 404 · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng gợi ý.
- **Dữ liệu và quyền riêng tư:** không có dữ liệu mới.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): "gợi ý chưa xếp giờ" chỉ do AI sinh, chưa có đường thêm tay.

### 2.9 `POST /api/app/v1/community/posts/{postId}/translation` — dịch một bài sang tiếng Việt `[chưa có trên staging]`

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
- **Lỗi:** `COMMUNITY_POST_NOT_FOUND` 404 · `FEED_TRANSLATION_NOT_NEEDED` 422 · `FEED_TRANSLATION_UNAVAILABLE` 503 (dịch vụ dịch lỗi; app báo "Chưa dịch được lúc này", thử lại sau) · `COMMON_RATE_LIMITED` 429.
- **Gọi lại và đồng thời:** gọi lại trả bản đã lưu.
- **Dữ liệu và quyền riêng tư:** chữ của bài được gửi cho dịch vụ dịch máy (§3.5). Không gửi tên tác giả, mã bài, ảnh.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có tích hợp dịch (TECH-ARCHITECTURE v0.3 §4.6).
- **Đã chốt 17/12/2026:** CQ-E04.

## 3. Mô hình dữ liệu

### 3.1 `FeedItem` (staging) và `Post` (`[chưa có trên staging]`)

Staging: `FeedItem = { kind, sharedTrip: SharedTripSummary }` (`community-api.md` §3.8), `kind` chỉ có `shared_trip`; `SharedTripSummary`: [shared-trip.md](shared-trip.md) §3.1.

Bảng dưới là `Post` của bản trước, cho bài check-in; giữ làm đề xuất khi Backend làm `check_in` (sẽ là `FeedItem.checkIn`, additive):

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

Theo staging (`community-api.md` §3.6):

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | |
| `postId` | UUIDv7 | — | | thường | |
| `parentCommentId` | UUIDv7 | ✔ | Bình luận gốc | thường | |
| `author` | `ProfileSummary` | — | | PII | [profile.md](profile.md) §3 |
| `content` | string | — | | PII | 1–300 ký tự |
| `likeCount` | integer | — | | thường | |
| `isLiked`, `canDelete` | boolean | — | | thường | `canDelete`: của mình hoặc trên bài của mình |
| `replies` | `Comment[]` | ✔ | Câu trả lời | PII | Chỉ ở bình luận gốc, tối đa 50 |
| `createdAt` | ISO UTC | — | | thường | |

Field `text`, `parentId`, `replyToAccount`, `likedByMe`, `replyCount` của bản trước bỏ để khớp staging.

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
| `FeedItem.kind` | `shared_trip` bài chuyến; `check_in` bài check-in `[chưa có trên staging]` | FR-KP-62, FR-CD-48 |
| `Post.status` | `visible` hiện · `hidden` bị ẩn | FR-QT-80 |
| `Post.visibility` | `public` công khai · `followers` chỉ người theo dõi · `private` chỉ mình tôi | AC-KP-62 "ai xem được" `[Sang chốt 17/12/2026 — CQ-E05]` |
| `tab` | `for_you` Dành cho bạn · `following` Bạn bè; `nearby` nơi đang ở `[chưa có trên staging]` | AC-KP-61 |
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

Dùng khuôn `fieldErrors` của [trip.md](trip.md) §3. Trường: `content`, `replyToCommentId`, `tab`, `limit`, `offset`.

### Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Bài, ảnh | PII | Cơ sở dữ liệu Backend; ảnh ở kho ảnh ([media.md](media.md)) | Tới khi tác giả xoá | Xoá |
| Bình luận | PII | Cơ sở dữ liệu Backend | Tới khi xoá bình luận hoặc bài | Xoá bình luận của người đó; câu trả lời của người khác dưới nó cũng mất `[Sang chốt 17/12/2026 — CQ-E03]` |
| Lượt thích | thường | Cơ sở dữ liệu Backend | Tới khi bỏ thích hoặc xoá bài | Xoá |
| Bản dịch | PII | Cơ sở dữ liệu Backend | Tới khi bài sửa chữ hoặc bị xoá | Xoá cùng bài |
| Vị trí ở §2.1 | nhạy cảm | Không lưu | Chỉ trong lời gọi | — |

## 4. Mã lỗi

Mã chung: README §1.3. Theo staging (`community-api.md` §4):

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `COMMUNITY_POST_NOT_FOUND` | 404 | Không tìm thấy bài đăng. | Post not found. | Về bảng tin; bài đã xoá, ẩn hoặc không còn xem được |
| `COMMUNITY_COMMENT_NOT_FOUND` | 404 | Không tìm thấy bình luận. | Comment not found. | Tải lại bình luận |
| `COMMUNITY_COMMENT_PARENT_INVALID` | 422 | Không trả lời được bình luận này. | Cannot reply to this comment. | Gửi thành bình luận gốc |

`[chưa có trên staging]`, giữ làm đề xuất: `FEED_TRANSLATION_NOT_NEEDED` 422, `FEED_TRANSLATION_UNAVAILABLE` 503 (§2.9), `ITINERARY_TRIP_ENDED` 409 (§2.8). Các mã `FEED_POST_NOT_FOUND`, `FEED_COMMENT_NOT_FOUND`, `FEED_COMMENT_INVALID`, `FEED_DESTINATION_NOT_FOUND` của bản trước bỏ, thay bằng mã staging và `COMMON_VALIDATION_FAILED`.

## 5. Mock

Bearer `mock:user-a` (`community-api.md` §5). Staging thật dùng ID token Firebase (README §1.2).

| Đầu vào | Kết quả |
|---|---|
| §2.1 `tab = for_you` | Có chuyến `…c0001`, mới trước |
| §2.1 `tab = following` với `mock:user-b` | Chuyến `public` của `mock:user-a` |
| §2.1 `tab = nearby` | `422 COMMON_VALIDATION_FAILED` (staging chưa có tab này) |
| §2.3 chuyến `…c0001` | 2 bình luận gốc, 1 câu trả lời |
| §2.4 `content` 301 ký tự | `422 COMMON_VALIDATION_FAILED` |
| §2.5 bình luận của người khác trên bài người khác | `404 COMMUNITY_COMMENT_NOT_FOUND` |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.2-draft | 22/12/2026 | Khớp backend staging (Sang chốt 22/12/2026): `POST /feed/timeline` → `GET /community/feed` (2 tab); bình luận, thích dưới `/community/posts/{postId}/…`; `Comment` theo staging (`content` ≤ 300, `parentCommentId`, `isLiked`, `canDelete`, `replies` ≤ 50); bỏ `…/replies` và `deletedReplyCount`; `FeedItem` theo staging; phân trang offset; mã lỗi `COMMUNITY_*`. Tab nơi đang ở, bài check-in (`Post`), một bài đầy đủ §2.2, đưa nơi vào chuyến §2.8, dịch §2.9 ghi `[chưa có trên staging]` | Không. Theo `community-api.md` v0.1.3 đã ký |
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm E phần 1: bảng tin ba tab, bài, bình luận, thích, đưa nơi vào chuyến, dịch bài. Nguồn: PRD v0.8 FR-KP-61, 63, 78. Chờ duyệt | Chưa. Endpoint mới; **cần sửa `_conventions.md` cho phân trang theo con trỏ**; Settings thêm `autoTranslatePosts`; cần khai Data safety mục dịch |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-E01 | Phân trang theo con trỏ cho danh sách cuộn vô tận (đổi `_conventions.md`); `cursor` hết hạn sau bao lâu | §1.2, §2.1 | **22/12/2026: bỏ để khớp staging** (offset, README §1.5). Bản 17/12: con trỏ, `page {nextCursor, hasMore}`; hết hạn 1 giờ |
| CQ-E02 | Cách xếp tab "Dành cho bạn" | §2.1 | **Đã chốt 17/12/2026:** Hợp điểm đến và sở thích, rồi mới trước; chưa có thuật toán |
| CQ-E03 | Bình luận tối đa 1.000 ký tự; hai tầng; không có danh sách người thích; bình luận của tài khoản đã xoá thế nào | §1.2, §2.4, §2.6 | **22/12/2026: lệch staging, chờ Sang chốt** (README §1.7): bình luận tối đa 300 ký tự. Các ý còn lại như bản chốt 17/12: hai tầng, không có danh sách người thích; xoá tài khoản thì xoá bình luận và câu trả lời dưới nó. Bản 17/12: 1.000 ký tự |
| CQ-E04 | Giới hạn tần suất dịch bài | §2.9 | **Đã chốt 17/12/2026:** Mở, theo OQ-12 |
| CQ-E05 | Bộ mức "ai xem được" của bài check-in | §3.1 | **Đã chốt 17/12/2026:** `public`, `followers`, `private` |
| OQ-25 | Nhà cung cấp dịch máy; có giữ nội dung gửi tới không | §3.5 | Mở, chốt ở ADR phía Backend |
