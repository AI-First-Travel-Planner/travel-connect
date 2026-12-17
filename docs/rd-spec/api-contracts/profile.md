---
version: v0.1-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-KP-68, 69, 70 · R-12.1, R-12.4 · NFR-03
calls_ai: no
---
# profile.md — Trang cá nhân, theo dõi, trang người khác (nhóm E, phần 5)

> Contract giữa app Android và Backend cho **hồ sơ công khai của người dùng**: tên, tên người dùng duy nhất, ảnh đại diện, giới thiệu, liên kết mạng xã hội, thành phố đã tới, bài và chuyến kèm mức xem; **theo dõi** và **xem trang người khác**. Màn: RD-36 đến 36l, RD-08 đến 08h, RD-04d.
> `AuthorRef` ở §3.1 là mô hình mà [feed.md](feed.md), [place.md](place.md), [chat.md](chat.md) dùng để hiện một người. Hồ sơ du lịch (sở thích, nhịp độ): [account.md](account.md) §2.11, **khác** với trang cá nhân. Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Contract này không gọi AI.**

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-KP-68 | Trang cá nhân | Xem, sửa hồ sơ (§2.1, §2.2); kiểm tên người dùng (§2.3); ảnh đại diện (§2.4, §2.5); thành phố đã tới (§2.6) | Ô nhập, chọn ảnh ([media.md](media.md)), bản đồ thành phố (Mapbox) |
| FR-KP-69 | Theo dõi | Theo dõi, bỏ theo dõi (§2.10, §2.11); danh sách đang theo dõi, người theo dõi (§2.12) | Giữ dòng vừa bỏ theo dõi trong danh sách để bấm lại (AC-KP-69.1) |
| FR-KP-70 | Trang người khác | Trang người khác (§2.7); bài và chuyến (§2.8); chuyến đã đi cùng (§2.9) | Chọn chuyến để mời (M02) rồi gọi [collab.md](collab.md) §2.2; mở nhắn tin ([chat.md](chat.md)) |

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** domain `profile` (`/api/app/v1/profile/…`). Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2.
- **Một tài khoản, một trang.** `accountId` là khoá. Tên người dùng (`username`) là cái người khác gõ để mời vào chuyến ([collab.md](collab.md) §2.2).
- **Tên người dùng duy nhất** (AC-KP-68.1, R-12.4): không phân biệt hoa thường; lưu chữ thường. Quy tắc: 3 đến 30 ký tự; chỉ `a` đến `z`, `0` đến `9`, dấu chấm và gạch dưới; không bắt đầu hoặc kết thúc bằng dấu chấm hoặc gạch dưới; không hai dấu liền nhau; không trùng danh sách giữ chỗ (`admin`, `support`, `lacasupport`, …) `[Sang chốt 17/12/2026 — CQ-E14]`. Tài khoản mới **chưa có** `username` (`null`) cho tới khi người dùng đặt; người chưa đặt không được mời bằng tên, vẫn mời bằng mã ([collab.md](collab.md) §2.3, §2.4).
- **Hồ sơ mới mặc định riêng tư** (AC-KP-68.4, R-12.4): `profileVisibility = private`. Riêng tư nghĩa là người khác chỉ thấy **tên hiển thị, tên người dùng, ảnh đại diện** và các bài, chuyến mà **mức xem của chính bài đó** cho thấy; **không** thấy giới thiệu, liên kết mạng xã hội, thành phố đã tới, số liệu. `public` thì thấy đủ. Theo dõi luôn có hiệu lực ngay, không cần chấp nhận `[Sang chốt 17/12/2026 — CQ-E15]`.
- **Mức xem của bài** (`Post.visibility`, [feed.md](feed.md) §3.1): `public` ai cũng thấy; `followers` người đang theo dõi tác giả và tác giả thấy; `private` chỉ tác giả. Trang người khác chỉ trả bài và chuyến người gọi **được thấy** (AC-KP-70.1).
- **Chặn nhau** (R-12.1): hai người đã chặn nhau thì trang của nhau là `404 PROFILE_NOT_FOUND`, không hiện trong danh sách theo dõi, không theo dõi được. Không bao giờ nói là do chặn.
- **Liên kết mạng xã hội** (AC-KP-68.2): người dùng dán cả đường link, Backend **chỉ giữ tên tài khoản** (handle) cùng nền tảng; hiển thị ghép lại từ nền tảng và tên. Tối đa 4 liên kết, mỗi nền tảng một.
- **Thành phố đã tới** (AC-KP-68.3): lấy từ chuyến đang đi, chuyến đã đi và bài check-in; nơi người dùng tự đặt tên không có vị trí thì không tính. Chỉ trả **thành phố**, không trả từng điểm, để không lộ lịch sử di chuyển `[Sang chốt 17/12/2026 — CQ-E15]`.
- **Xoá tài khoản:** trang biến mất; bài còn hiện nhưng `AuthorRef.displayName = "Người dùng đã xoá"` ([feed.md](feed.md) §3.2).

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Trang cá nhân (`Profile`) | Phần công khai của một tài khoản, khác hồ sơ du lịch |
| Tên người dùng (`username`) | Định danh duy nhất để tìm và mời |
| Theo dõi | Mình nhận bài `followers` và bài mới của người đó ở tab Bạn bè |
| Đi cùng nhau | Hai người cùng là thành viên của một chuyến |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Xem trang mình | RD-36 | §2.1, §2.6, §2.8 |
| Sửa hồ sơ | RD-36e đến 36h | §2.3 (khi gõ tên người dùng) → §2.2 |
| Đổi ảnh đại diện | RD-36k, 36l | [media.md](media.md) §2.1, §2.2 → §2.4 |
| Danh sách theo dõi | RD-36i | §2.12 |
| Trang người khác | RD-08 | §2.7, §2.8, §2.9 |
| Theo dõi | RD-08, RD-04d | §2.10, bỏ §2.11 |
| Mời vào chuyến | RD-08g | M02 chọn chuyến → [collab.md](collab.md) §2.2 |

## 2. Endpoint

### 2.1 `GET /api/app/v1/profile/me` — trang của tôi

- **Mục đích:** lấy trang cá nhân của chính mình để hiện và để sửa.
- **Phủ:** AC-KP-68.1 đến 68.5.
- **Màn gọi và luồng:** RD-36, 36e.
- **Auth:** Bearer.
- **Response `200`:** `Profile` (§3.2) đầy đủ, `relationship = null`.

```json
{ "success": true, "data": {
  "author": { "accountId": "01900000-0000-7000-8000-000000000a01", "username": "an.nguyen", "displayName": "Nguyễn An", "avatar": null },
  "bio": "Thích đi chậm, ăn nhiều.", "socialLinks": [ { "platform": "instagram", "handle": "an.nguyen" } ],
  "profileVisibility": "private", "visitedCities": [ { "destinationId": "01900000-0000-7000-8000-0000000a0001", "name": "Đà Nẵng", "visitCount": 2 } ],
  "stats": { "postCount": 12, "sharedTripCount": 2, "followerCount": 8, "followingCount": 15 },
  "relationship": null, "tripsTogetherCount": null, "version": 3 } }
```

- **Quy tắc nghiệp vụ:** của mình luôn đủ mọi phần, bất kể `profileVisibility`. `displayName` có thể `null` với tài khoản Google không có tên ([account.md](account.md) OQ-29); app hiện "Chưa đặt tên".
- **Lỗi:** `AUTH_*` chung.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** `bio`, `displayName`, `username` là PII; không ghi log.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có `username`, avatar, bio.

### 2.2 `PATCH /api/app/v1/profile/me` — sửa hồ sơ

- **Mục đích:** đổi tên hiển thị, tên người dùng, giới thiệu, liên kết mạng xã hội, mức riêng tư.
- **Phủ:** AC-KP-68.1, 68.2, 68.4, 68.5.
- **Màn gọi và luồng:** RD-36e đến 36h; app báo "Đã lưu hồ sơ".
- **Auth:** Bearer. **Header:** `Idempotency-Key` bắt buộc.
- **Request:** chỉ gửi field đổi; `version` bắt buộc.

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `version` | integer | ✔ | Số của `Profile.version` | thường | |
| body | `displayName` | string | — | 1–50 ký tự sau khi bỏ khoảng trắng hai đầu (cùng luật [account.md](account.md) §2.2) | PII | |
| body | `username` | string | — | Luật §1.2 | PII | Đặt hoặc đổi |
| body | `bio` | string \| null | — | ≤ 160 ký tự; `null` xoá | PII | |
| body | `socialLinks` | `SocialLink[]` | — | ≤ 4; thay cả danh sách; mỗi phần tử `{ platform, value }` với `value` là link hoặc tên | thường | Backend chỉ lưu handle |
| body | `profileVisibility` | enum | — | `public` · `private` | thường | |

- **Response `200`:** `Profile` mới (§3.2).
- **Quy tắc nghiệp vụ:**
  1. Tên người dùng đã có người dùng: `409 PROFILE_USERNAME_TAKEN`; app báo "Tên người dùng này đã có người dùng" và gợi ý đổi (AC-KP-68.1).
  2. Đổi `username` tối đa **một lần mỗi 30 ngày**, vì người khác dựa vào tên để mời `[Sang chốt 17/12/2026 — CQ-E14]`; đặt lần đầu không bị tính. Vi phạm: `422 PROFILE_USERNAME_RECENTLY_CHANGED`, `details.nextChangeAt`.
  3. `socialLinks[].value` dán cả link: Backend tách handle; link không nhận ra nền tảng hoặc không có handle thì `422 PROFILE_INVALID`, `fieldErrors` tại `socialLinks[n]`. Nền tảng: `instagram` · `facebook` · `tiktok` · `youtube` · `threads` `[Sang chốt 17/12/2026 — CQ-E14]`.
  4. Đổi `displayName` đổi luôn ở bài, bình luận, tin nhắn cũ (là tham chiếu, không sao chép).
  5. Đổi sang `public` không đổi mức xem của bài.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `PROFILE_USERNAME_TAKEN` | 409 | Trùng | Báo tại ô |
| `PROFILE_USERNAME_RECENTLY_CHANGED` | 422 | Đổi quá sớm. `details.nextChangeAt` | Báo ngày được đổi |
| `PROFILE_VERSION_CONFLICT` | 409 | `version` cũ. `details.currentProfile` | Tải lại, không ghi đè |
| `PROFILE_INVALID` | 422 | Sai ràng buộc. `fieldErrors` (§3.5) | Hiện tại ô |
| `ACCOUNT_DISPLAY_NAME_REQUIRED`, `ACCOUNT_DISPLAY_NAME_TOO_LONG` | 422 | Như [account.md](account.md) §4 | Báo tại ô |
| `COMMON_IDEMPOTENCY_*` | | | |

- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng kết quả. Hai máy cùng sửa: máy sau nhận `PROFILE_VERSION_CONFLICT`. Hai người cùng giành một tên: một người thắng, người kia `PROFILE_USERNAME_TAKEN`.
- **Dữ liệu và quyền riêng tư:** không ghi log `bio`, `username`, `displayName`, `handle`.
- **Khác GĐ1:** **endpoint mới** (thay cho đổi `displayName` mà [account.md](account.md) §3.1 chờ nhóm E). Cần CR.
- **Đã chốt 17/12/2026:** CQ-E14, CQ-E15.

### 2.3 `POST /api/app/v1/profile/username-checks` — kiểm tên người dùng

- **Mục đích:** báo ngay khi gõ tên người dùng là còn trống hay không, chưa lưu.
- **Phủ:** AC-KP-68.1.
- **Màn gọi và luồng:** RD-36f, gọi sau khi người dùng ngừng gõ 500 ms.
- **Auth:** Bearer.
- **Request:** `{ "username": "ha.tran" }` (vị trí thân, không nằm trong URL vì là PII).
- **Response `200`:** `{ "username": "ha.tran", "status": "available" }`. `status` ∈ `available` còn trống · `taken` đã có · `invalid` sai luật §1.2 · `reserved` giữ chỗ · `yours` đang là của chính mình.
- **Quy tắc nghiệp vụ:** chỉ là gợi ý, lưu thật ở §2.2 vẫn kiểm lại. Giới hạn 30 lần mỗi phút mỗi tài khoản, để người khác không dò tên: `429 COMMON_RATE_LIMITED`.
- **Dữ liệu và quyền riêng tư:** không ghi log tên đã kiểm.
- **Khác GĐ1:** **endpoint mới**.

### 2.4 `PUT /api/app/v1/profile/me/avatar` — đổi ảnh đại diện

- **Phủ:** AC-KP-68.5. **Màn:** RD-36k, 36l; app báo "Đã đổi ảnh đại diện". **Auth:** Bearer.
- **Request:** `{ "mediaId": "…" }`, ảnh loại `avatar` đã `ready` ([media.md](media.md)).
- **Response `200`:** `{ "avatar": MediaRef }`.
- **Quy tắc nghiệp vụ:** ảnh cũ được gỡ theo [media.md](media.md) (xoá khi không còn gắn). Ảnh mới hiện ở **mọi chỗ có hình của mình** vì mọi nơi dùng `AuthorRef` (AC-KP-68.5). Ảnh `avatar` có kiểm nội dung ([media.md](media.md) §1.2).
- **Lỗi:** `MEDIA_*` ([media.md](media.md) §4).
- **Khác GĐ1:** **endpoint mới**.

### 2.5 `DELETE /api/app/v1/profile/me/avatar` — bỏ ảnh đại diện

- **Phủ:** AC-KP-68.5. **Auth:** Bearer. **Response `204`.** Về hình mặc định (chữ cái đầu của tên). Gọi lần hai: `204`.

### 2.6 `GET /api/app/v1/profile/me/visited-cities` — thành phố đã tới của tôi

- **Phủ:** AC-KP-68.3. **Màn:** RD-36. **Auth:** Bearer.
- **Response `200`:** `VisitedCity[]` (§3.4), nhiều lượt trước. Cùng dữ liệu `Profile.visitedCities`; endpoint riêng để làm mới bản đồ mà không tải cả trang.
- **Quy tắc nghiệp vụ:** tính từ chuyến `ongoing`, `ended` và bài check-in; chuyến chưa đi không tính. Chuyến xoá thì thành phố có thể rời danh sách nếu không còn nguồn nào khác.
- **Khác GĐ1:** **endpoint mới**.

### 2.7 `GET /api/app/v1/profile/{accountId}` — trang người khác

- **Mục đích:** xem trang của một người.
- **Phủ:** AC-KP-70.1 · R-12.1, R-12.4.
- **Màn gọi và luồng:** RD-08 đến 08h; mở từ bài, bình luận, tìm kiếm, tin nhắn.
- **Auth:** Bearer.
- **Response `200`:** `Profile` (§3.2). Với tài khoản `private`: `bio`, `socialLinks`, `visitedCities`, `stats` đều `null` (§1.2). `relationship` và `tripsTogetherCount` có.

```json
{ "success": true, "data": {
  "author": { "accountId": "01900000-0000-7000-8000-000000000a02", "username": "ha.tran", "displayName": "Hà", "avatar": null },
  "bio": null, "socialLinks": null, "profileVisibility": "private", "visitedCities": null, "stats": null,
  "relationship": { "followedByMe": false, "followsMe": true }, "tripsTogetherCount": 2, "version": 1 } }
```

- **Quy tắc nghiệp vụ:** `accountId` của chính mình thì trả như §2.1. Đã chặn nhau hoặc tài khoản đã xoá: `404 PROFILE_NOT_FOUND`. Tài khoản bị quản trị khoá: `404` như đã xoá (người khác không biết lý do).
- **Lỗi:** `PROFILE_NOT_FOUND` 404.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** không trả email, ngày sinh, hồ sơ du lịch, vị trí; không ghi log.
- **Khác GĐ1:** **endpoint mới**.

### 2.8 `GET /api/app/v1/profile/{accountId}/posts` — bài và chuyến chia sẻ của một người

- **Phủ:** AC-KP-70.1, AC-KP-68. **Màn:** RD-36 (bài của tôi), RD-08b (của người khác). **Auth:** Bearer.
- **Request:** query `kind` (`checkin` · `trip`, tuỳ chọn; vắng = cả hai), `limit` (1–30, mặc định 12), `cursor`.
- **Response `200`:** `Post[]` ([feed.md](feed.md) §3.1), mới trước, `page`. Của người khác: chỉ bài người gọi được thấy theo mức xem (§1.2); của mình: mọi bài kể cả `private`, `hidden` (kèm `status`).
- **Quy tắc nghiệp vụ:** hồ sơ `private` vẫn trả bài mà mức xem cho thấy (§1.2). Bài người gọi đã ẩn ([safety.md](safety.md)) không có.
- **Lỗi:** `PROFILE_NOT_FOUND` 404.
- **Khác GĐ1:** **endpoint mới**.

### 2.9 `GET /api/app/v1/profile/{accountId}/trips-together` — chuyến đã đi cùng nhau

- **Phủ:** AC-KP-70.1. **Màn:** RD-08e. **Auth:** Bearer.
- **Request:** query `limit` (1–30, mặc định 10), `cursor`.
- **Response `200`:** danh sách `{ tripId, title, startDate, endDate, status, coverImage }`, gần đây trước, `page`.
- **Quy tắc nghiệp vụ:** chuyến mà **cả hai** là thành viên (mọi vai trò trừ `named_only`); chỉ chuyến đã `ended` hoặc `ongoing` `[Sang chốt 17/12/2026 — CQ-E15]`. Hiện cho cả hai người, không lộ chuyến khác của người kia. Chính mình: trả rỗng.
- **Lỗi:** `PROFILE_NOT_FOUND` 404.
- **Khác GĐ1:** **endpoint mới**.

### 2.10 `PUT /api/app/v1/profile/{accountId}/follow` — theo dõi

- **Phủ:** FR-KP-69. **Màn:** RD-08, 04d. **Auth:** Bearer.
- **Response `200`:** `{ "followedByMe": true, "followerCount": 9 }` (`followerCount` là `null` nếu hồ sơ `private`).
- **Quy tắc nghiệp vụ:** theo dõi có hiệu lực ngay. Đã theo dõi thì vẫn `200` (idempotent). Người được theo dõi nhận thông báo `profile.follower.new` (loại cộng đồng, [notification.md](notification.md) §1.4), một lần cho mỗi cặp; bỏ rồi theo dõi lại không thông báo lại.
- **Lỗi:** `PROFILE_NOT_FOUND` 404 · `PROFILE_SELF_FOLLOW` 422.
- **Khác GĐ1:** **endpoint mới**.

### 2.11 `DELETE /api/app/v1/profile/{accountId}/follow` — bỏ theo dõi

- **Phủ:** AC-KP-69.1. **Auth:** Bearer.
- **Response `200`:** `{ "followedByMe": false }`. Không theo dõi sẵn: vẫn `200`.
- **Quy tắc nghiệp vụ:** app **giữ dòng đó** trong danh sách đang mở để bấm lại được (AC-KP-69.1); việc giữ là của app. Chặn một người là bỏ theo dõi hai chiều ([safety.md](safety.md) §2.3), bỏ chặn không tự theo dõi lại (AC-KP-69.2).

### 2.12 `GET /api/app/v1/profile/me/following`, `GET /api/app/v1/profile/me/followers` — danh sách theo dõi

- **Phủ:** FR-KP-69. **Màn:** RD-36i. **Auth:** Bearer.
- **Request:** query `limit` (1–50, mặc định 20), `cursor`.
- **Response `200`:** `ProfileCard[]` (§3.3), thứ tự theo dõi mới trước, `page`.
- **Quy tắc nghiệp vụ:** bỏ người đã chặn nhau và tài khoản đã xoá.
- **Khác GĐ1:** **endpoint mới**.

## 3. Mô hình dữ liệu

### 3.1 `AuthorRef`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `accountId` | UUIDv7 | — | | thường | |
| `username` | string | ✔ | Chưa đặt, hoặc tài khoản đã xoá | PII | |
| `displayName` | string | ✔ | Tài khoản Google không có tên | PII | Tài khoản đã xoá: `"Người dùng đã xoá"` |
| `avatar` | `MediaRef` | ✔ | Chưa có ảnh | PII | |

Mọi nơi hiện một người dùng `AuthorRef`, không sao chép tên hay ảnh, nên đổi hồ sơ là đổi ở mọi chỗ (AC-KP-68.5).

### 3.2 `Profile`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `author` | `AuthorRef` | — | | PII | |
| `bio` | string | ✔ | Chưa viết, hoặc hồ sơ `private` nhìn từ người khác | PII | ≤ 160 ký tự |
| `socialLinks` | `SocialLink[]` | ✔ | Như `bio` | thường | `{ platform, handle }` |
| `profileVisibility` | enum | — | | thường | `public` · `private`; mặc định `private` |
| `visitedCities` | `VisitedCity[]` | ✔ | Hồ sơ `private` nhìn từ người khác | thường | §3.4 |
| `stats` | object | ✔ | Như `bio` | thường | `{ postCount, sharedTripCount, followerCount, followingCount }` |
| `relationship` | `{ followedByMe, followsMe }` | ✔ | Trang của mình | thường | |
| `tripsTogetherCount` | integer | ✔ | Trang của mình | thường | |
| `version` | integer | — | | thường | Tăng mỗi lần sửa |

### 3.3 `ProfileCard`

`{ author: AuthorRef, followedByMe: boolean, followsMe: boolean }`.

### 3.4 `VisitedCity`

`{ destinationId, name, visitCount }`. `visitCount` là số chuyến và bài check-in tại thành phố đó. Không có toạ độ từng điểm.

### 3.5 Enum và lỗi theo trường

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `profileVisibility` | `public` · `private` | R-12.4 |
| `SocialLink.platform` | `instagram` · `facebook` · `tiktok` · `youtube` · `threads` | AC-KP-68.2 |
| `username-checks.status` | `available` · `taken` · `invalid` · `reserved` · `yours` | AC-KP-68.1 |

App gặp giá trị lạ: README §1.1; `platform` lạ thì ẩn liên kết đó.

Lỗi theo trường (§2.2): `displayName`, `username`, `bio`, `socialLinks[n]`, `profileVisibility`; khuôn của [trip.md](trip.md) §3.

### 3.6 Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| `username`, `bio`, `displayName`, liên kết | PII | Cơ sở dữ liệu Backend | Tới khi xoá | Xoá; `username` được trả về kho tên sau 30 ngày `[Sang chốt 17/12/2026 — CQ-E14]` |
| Quan hệ theo dõi | thường | Cơ sở dữ liệu Backend | Tới khi bỏ theo dõi | Xoá cả hai chiều |
| Thành phố đã tới | thường | Tính từ chuyến và bài, không lưu riêng | | Theo nguồn |

## 4. Mã lỗi

Mã chung: README §1.3. `ACCOUNT_DISPLAY_NAME_*`: [account.md](account.md) §4. `MEDIA_*`: [media.md](media.md) §4.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `PROFILE_NOT_FOUND` | 404 | Không tìm thấy trang này. | This profile isn't available. | Quay lại |
| `PROFILE_USERNAME_TAKEN` | 409 | Tên người dùng này đã có người dùng. | That username is taken. | Báo tại ô |
| `PROFILE_USERNAME_RECENTLY_CHANGED` | 422 | Bạn vừa đổi tên người dùng. Đổi lại được sau ngày {nextChangeAt}. | You changed your username recently. | Báo ngày |
| `PROFILE_VERSION_CONFLICT` | 409 | Hồ sơ vừa được cập nhật ở máy khác. Bạn tải lại nhé. | Your profile changed elsewhere. Please reload. | Tải lại |
| `PROFILE_INVALID` | 422 | Hồ sơ chưa hợp lệ. Bạn xem lại các ô báo lỗi. | Please check the highlighted fields. | Hiện tại ô |
| `PROFILE_SELF_FOLLOW` | 422 | Bạn không thể theo dõi chính mình. | You can't follow yourself. | Ẩn nút |

## 5. Mock

Bearer `mock:user-a` (đã đặt `username = an.nguyen`), `mock:user-b` (`ha.tran`, hồ sơ `private`), `mock:user-c` (`public`, đầy đủ), `mock:blocked` (đã chặn user-a).

| Đầu vào | Kết quả |
|---|---|
| §2.1 user-a | Trang đủ, `profileVisibility = private` |
| §2.2 `username = ha.tran` (user-a) | `409 PROFILE_USERNAME_TAKEN` |
| §2.2 `username = "A b"` | `422 PROFILE_INVALID`, fieldError `username` |
| §2.2 `socialLinks` có `https://instagram.com/an.nguyen/` | Lưu `{ instagram, an.nguyen }` |
| §2.3 `ha.tran` | `taken`; `an.nguyen` → `yours`; `moi.123` → `available` |
| §2.7 user-b | `bio`, `socialLinks`, `visitedCities`, `stats` đều `null` |
| §2.7 user-c | Đủ |
| §2.7 `mock:blocked` | `404 PROFILE_NOT_FOUND` |
| §2.10 user-b rồi §2.10 lần hai | `200` cả hai; thông báo một lần |
| §2.10 chính mình | `422 PROFILE_SELF_FOLLOW` |
| §2.9 user-b | 2 chuyến |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm E phần 5: trang cá nhân, tên người dùng, ảnh đại diện, thành phố đã tới, theo dõi, trang người khác, `AuthorRef`. Nguồn: PRD v0.8 FR-KP-68 đến 70. Chờ duyệt | Chưa. Endpoint mới; thêm `username`, `avatar` vào `Account` ([account.md](account.md) §3.1, additive) |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-E14 | Luật tên người dùng (3–30 ký tự, danh sách giữ chỗ), đổi tối đa 1 lần mỗi 30 ngày, nền tảng liên kết nhận được, trả lại tên sau 30 ngày | §1.2, §2.2 | **Đã chốt 17/12/2026:** Như ghi |
| CQ-E15 | Hồ sơ `private` ẩn những gì; theo dõi có cần chấp nhận; chuyến đi cùng chỉ `ended`/`ongoing`; chỉ trả thành phố đã tới, không trả điểm | §1.2, §2.7, §2.9 | **Đã chốt 17/12/2026:** Ẩn giới thiệu, liên kết, thành phố, số liệu; không cần chấp nhận; có; chỉ thành phố |
