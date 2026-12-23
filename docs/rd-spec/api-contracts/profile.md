---
version: v0.2-draft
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

- **Đường dẫn:** theo staging, domain `community` (`/api/app/v1/community/me/profile`, `/api/app/v1/community/profiles/{accountId}`, …), khớp `community-api.md` v0.1.3 §2.1, §2.2, §2.6 đã ký. Phần `[chưa có trên staging]` đặt cùng khuôn `/community/…`. Header, envelope: [trip.md](trip.md) §1.2. Danh sách: `limit`, `offset`, `pagination` (README §1.5).
- **Một tài khoản, một trang.** `accountId` là khoá. Tên người dùng (`username`) là cái người khác gõ để mời vào chuyến ([collab.md](collab.md) §2.2).
- **Tên người dùng duy nhất** (AC-KP-68.1, R-12.4): không phân biệt hoa thường; lưu chữ thường. Quy tắc staging: 3 đến 30 ký tự `a`–`z`, `0`–`9`, `_`; Backend đổi chữ hoa thành thường (`community-api.md` §2.1). Bản 17/12 (CQ-E14) cho thêm dấu chấm, cấm đầu cuối là dấu, có danh sách giữ chỗ: lệch staging, README §1.7. Tài khoản mới **chưa có** `username` (`null`) cho tới khi người dùng đặt; người chưa đặt không được mời bằng tên, vẫn mời bằng mã ([collab.md](collab.md) §2.3, §2.4).
- **Hồ sơ mới mặc định riêng tư** (AC-KP-68.4, R-12.4): `profileVisibility = private`. Riêng tư nghĩa là người khác chỉ thấy `ProfileSummary` (tên hiển thị, tên người dùng) và chuyến mà mức xem của chính chuyến đó cho thấy; `bio`, `followerCount`, `followingCount`, `likeCount` là `null`; danh sách theo dõi và danh sách chuyến trên trang trả `403 COMMUNITY_PROFILE_PRIVATE` (`community-api.md` §2). `public` thì thấy đủ. Theo dõi luôn có hiệu lực ngay, không cần chấp nhận `[Sang chốt 17/12/2026 — CQ-E15]`.
- **Mức xem của bài:** staging chỉ có chuyến chia sẻ `link`, `public` ([share.md](share.md)). Mức `followers` cho bài check-in (CQ-E05): `[chưa có trên staging]`. Trang người khác chỉ trả bài và chuyến người gọi **được thấy** (AC-KP-70.1).
- **Chặn nhau** (R-12.1): hai người đã chặn nhau thì trang của nhau là `404 COMMUNITY_PROFILE_NOT_FOUND` (riêng người chặn mở hồ sơ người bị chặn: nhận hồ sơ rút gọn `isBlocked = true` để bỏ chặn, RD-08k), không hiện trong danh sách theo dõi, không theo dõi được. Không bao giờ nói là do chặn.
- **Liên kết mạng xã hội** `[chưa có trên staging]` (AC-KP-68.2, cần CR theo `community-api.md` §1.2): người dùng dán cả đường link, Backend **chỉ giữ tên tài khoản** (handle) cùng nền tảng; hiển thị ghép lại từ nền tảng và tên. Tối đa 4 liên kết, mỗi nền tảng một.
- **Thành phố đã tới** `[chưa có trên staging]` (AC-KP-68.3): lấy từ chuyến đang đi, chuyến đã đi và bài check-in; nơi người dùng tự đặt tên không có vị trí thì không tính. Chỉ trả **thành phố**, không trả từng điểm, để không lộ lịch sử di chuyển `[Sang chốt 17/12/2026 — CQ-E15]`.
- **Xoá tài khoản:** staging xoá ngay hồ sơ cộng đồng, chia sẻ, bình luận, lượt thích, theo dõi, chặn (`community-api.md` §3.13). Bản trước "bài còn hiện với tên Người dùng đã xoá" lệch staging.
- **Tên hiển thị** là tên của tài khoản: đổi ở §2.2 hay ở `PATCH /account/me` ([account.md](account.md)) là cùng một tên (`community-api.md` v0.1.3).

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
| Xem trang mình | RD-36 | §2.1, §2.8 |
| Sửa hồ sơ | RD-36e đến 36h | §2.3 (khi gõ tên người dùng) → §2.2 (gửi cả hồ sơ) |
| Đổi ảnh đại diện | RD-36k, 36l | [media.md](media.md) §2.1, §2.2 → §2.4 |
| Danh sách theo dõi | RD-36i | §2.12 |
| Trang người khác | RD-08 | §2.7, §2.8, §2.9 |
| Theo dõi | RD-08, RD-04d | §2.10, bỏ §2.11 |
| Mời vào chuyến | RD-08g | M02 chọn chuyến → [collab.md](collab.md) §2.2 |

## 2. Endpoint

### 2.1 `GET /api/app/v1/community/me/profile` — trang của tôi

- **Mục đích:** lấy trang cá nhân của chính mình để hiện và để sửa.
- **Phủ:** AC-KP-68.1, 68.4.
- **Màn gọi và luồng:** RD-36, 36e.
- **Auth:** Bearer.
- **Response `200`:** `Profile` (§3.2).

```json
{ "success": true, "data": {
  "accountId": "01900000-0000-7000-8000-000000000a01", "displayName": "Nguyễn An", "username": "an_nguyen",
  "bio": "Thích đi chậm, ăn nhiều.", "profileVisibility": "private",
  "followerCount": 8, "followingCount": 15, "likeCount": 31,
  "isMe": true, "isFollowing": false, "isFollowedBy": false, "isBlocked": false, "isAuthorHidden": false } }
```

- **Quy tắc nghiệp vụ:** chưa từng lưu ⇒ `username`, `bio` là `null`; `displayName` là tên của tài khoản, `null` khi chưa đặt (app hiện "Người dùng").
- **Lỗi:** `AUTH_*` chung · `403 ACCOUNT_NOT_REGISTERED`.
- **Dữ liệu và quyền riêng tư:** `bio`, `displayName`, `username` là PII; không ghi log.
- **Staging:** có. `community-api.md` §2.1. Liên kết mạng xã hội, thành phố đã tới, ảnh đại diện, `postCount`, `version`: `[chưa có trên staging]`.

### 2.2 `PUT /api/app/v1/community/me/profile` — sửa hồ sơ

- **Mục đích:** đổi tên hiển thị, tên người dùng, giới thiệu, mức riêng tư.
- **Phủ:** AC-KP-68.1, 68.4.
- **Màn gọi và luồng:** RD-36e đến 36h; app báo "Đã lưu hồ sơ".
- **Auth:** Bearer. PUT tự idempotent, không cần `Idempotency-Key`.
- **Request** (thay cả hồ sơ, theo staging; bản trước là `PATCH` gửi phần đổi kèm `version`):

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `displayName` | string | ✔ | 1–50 ký tự sau khi cắt khoảng trắng; ghi vào tên của tài khoản | PII | |
| body | `username` | string | ✔ | Luật §1.2; duy nhất | PII | |
| body | `bio` | string \| null | — | ≤ 280 ký tự; vắng hoặc `null` ⇒ xoá | PII | |
| body | `profileVisibility` | enum | — | `private` · `public`; vắng ⇒ giữ | thường | |

```json
{ "displayName": "Nguyễn An", "username": "an_nguyen", "bio": "Thích đi chậm, ăn nhiều.", "profileVisibility": "private" }
```

- **Response `200`:** `Profile`.
- **Quy tắc nghiệp vụ:**
  1. Tên người dùng đã có người dùng: `409 COMMUNITY_USERNAME_TAKEN`; app báo "Tên này đã có người dùng" (AC-KP-68.1).
  2. Đổi `username` tối đa một lần mỗi 30 ngày (CQ-E14): `[chưa có trên staging]`.
  3. Liên kết mạng xã hội (`socialLinks`): `[chưa có trên staging]`.
  4. Đổi `displayName` đổi ở mọi nơi hiện người đó (tham chiếu, không sao chép).
  5. Đổi sang `public` không đổi mức xem của chuyến chia sẻ.
  6. Chống ghi đè từ hai máy bằng `version`: `[chưa có trên staging]`.
- **Lỗi:** `COMMUNITY_USERNAME_TAKEN` 409 · `COMMON_VALIDATION_FAILED` 422 (fieldError `displayName`, `username`, `bio`).
- **Dữ liệu và quyền riêng tư:** không ghi log `bio`, `username`, `displayName`.
- **Staging:** có. `community-api.md` §2.1.

### 2.3 `GET /api/app/v1/community/usernames/{username}/availability` — kiểm tên người dùng

- **Mục đích:** báo "Tên này đã có người dùng" ngay khi gõ, chưa lưu.
- **Phủ:** AC-KP-68.1. **Màn:** RD-36f, gọi sau khi ngừng gõ 500 ms. **Auth:** Bearer.
- **Response `200`:** `{ "username": "ha_tran", "isAvailable": false }`. Tên đang là của chính mình ⇒ `true`.
- **Quy tắc nghiệp vụ:** chỉ là gợi ý; §2.2 vẫn kiểm lại. Sai định dạng ⇒ `422 COMMON_VALIDATION_FAILED`. Phân biệt `reserved`, `yours` (bản trước): `[chưa có trên staging]`. Giới hạn 30 lần mỗi phút chống dò tên: `[chưa có trên staging]`.
- **Dữ liệu và quyền riêng tư:** tên nằm trong URL theo staging (bản trước đề xuất đưa vào thân vì là PII); Backend không ghi log đường dẫn này.
- **Staging:** có. `community-api.md` §2.1.

### 2.4 `PUT /api/app/v1/community/me/profile/avatar` — đổi ảnh đại diện `[chưa có trên staging]`

- **Phủ:** AC-KP-68.5. **Màn:** RD-36k, 36l. **Auth:** Bearer.
- **Request (đề xuất):** `{ "mediaId": "…" }`, ảnh loại `avatar` đã `ready` ([media.md](media.md); staging đã có dịch vụ ảnh).
- **Response (đề xuất) `200`:** `Profile` có thêm `avatar`. Ảnh hiện ở mọi chỗ có `ProfileSummary` (thêm field `avatar`, additive).
- **Staging:** chưa có (`community-api.md` §1.2: ảnh đại diện ở v0.2).

### 2.5 `DELETE /api/app/v1/community/me/profile/avatar` — bỏ ảnh đại diện `[chưa có trên staging]`

- **Phủ:** AC-KP-68.5. **Auth:** Bearer. **Response (đề xuất) `200`:** `Profile`. Về hình mặc định (chữ cái đầu của tên).

### 2.6 `GET /api/app/v1/community/me/visited-cities` — thành phố đã tới của tôi `[chưa có trên staging]`

- **Phủ:** AC-KP-68.3. **Màn:** RD-36. **Auth:** Bearer.
- **Response (đề xuất) `200`:** `VisitedCity[]` (§3.4), nhiều lượt trước.
- **Quy tắc nghiệp vụ:** tính từ chuyến đang đi, đã đi và bài check-in; chỉ trả thành phố `[Sang chốt 17/12/2026 — CQ-E15]`.
- **Staging:** chưa có (`community-api.md` §1.2: cần check-in).

### 2.7 `GET /api/app/v1/community/profiles/{accountId}` · `GET /api/app/v1/community/profiles/by-username/{username}` — trang người khác

- **Mục đích:** xem trang của một người; tra theo tên người dùng (mời, tìm).
- **Phủ:** AC-KP-70.1 · R-12.1, R-12.4.
- **Màn gọi và luồng:** RD-08 đến 08h; mở từ bài, bình luận, tìm kiếm.
- **Auth:** Bearer.
- **Response `200`:** `Profile` (§3.2). Hồ sơ `private` và người gọi không phải chủ ⇒ `bio`, `followerCount`, `followingCount`, `likeCount` là `null`; app hiện "Tài khoản riêng tư". Người gọi đã chặn người này ⇒ hồ sơ rút gọn: `accountId`, `displayName`, `username`, `isBlocked = true`, số đếm `null`.

```json
{ "success": true, "data": {
  "accountId": "01900000-0000-7000-8000-000000000a02", "displayName": "Hà", "username": "ha_tran",
  "bio": null, "profileVisibility": "private", "followerCount": null, "followingCount": null, "likeCount": null,
  "isMe": false, "isFollowing": false, "isFollowedBy": true, "isBlocked": false, "isAuthorHidden": false } }
```

- **Quy tắc nghiệp vụ:** không có, đã xoá, hoặc người này chặn người gọi: `404 COMMUNITY_PROFILE_NOT_FOUND`. `tripsTogetherCount`: `[chưa có trên staging]`.
- **Lỗi:** `COMMUNITY_PROFILE_NOT_FOUND` 404.
- **Dữ liệu và quyền riêng tư:** không trả email, ngày sinh, hồ sơ du lịch, vị trí.
- **Staging:** có. `community-api.md` §2.1.

### 2.8 `GET /api/app/v1/community/profiles/{accountId}/shared-trips` — chuyến chia sẻ của một người

- **Phủ:** AC-KP-70.1. **Màn:** RD-36 (của tôi), RD-08b (của người khác). **Auth:** Bearer.
- **Request:** query `limit` (1–50, mặc định 20), `offset`.
- **Response `200`:** `SharedTripSummary[]` ([shared-trip.md](shared-trip.md) §3.1) `public` của người đó, mới cập nhật trước, kèm `pagination`. Của mình ⇒ có cả `link`.
- **Quy tắc nghiệp vụ:** bài check-in của một người (`kind = checkin`): `[chưa có trên staging]`, khi có đặt ở `/community/profiles/{accountId}/posts`.
- **Lỗi:** `COMMUNITY_PROFILE_NOT_FOUND` 404 · `COMMUNITY_PROFILE_PRIVATE` 403.
- **Staging:** có. `community-api.md` §2.6.

### 2.9 `GET /api/app/v1/community/profiles/{accountId}/trips-together` — chuyến đã đi cùng nhau `[chưa có trên staging]`

- **Phủ:** AC-KP-70.1. **Màn:** RD-08e. **Auth:** Bearer.
- **Request (đề xuất):** `limit`, `offset`.
- **Response (đề xuất) `200`:** `{ tripId, title, startDate, endDate, status, coverImage }[]`, gần đây trước, `pagination`.
- **Quy tắc nghiệp vụ:** chuyến mà cả hai là thành viên; chỉ chuyến đã đi hoặc đang đi `[Sang chốt 17/12/2026 — CQ-E15]`.
- **Staging:** chưa có (cần chuyến chung, [collab.md](collab.md)).

### 2.10 `PUT /api/app/v1/community/profiles/{accountId}/follow` — theo dõi

- **Phủ:** FR-KP-69. **Màn:** RD-08, 04d. **Auth:** Bearer.
- **Response `200`:** `{ "isFollowing": true, "followerCount": 12 }` (`followerCount` là `null` nếu hồ sơ `private`).
- **Quy tắc nghiệp vụ:** một chiều, có hiệu lực ngay, không cần chấp nhận. Lặp lại không tăng số. Thông báo `profile.follower.new`: theo [notification.md](notification.md).
- **Lỗi:** `COMMUNITY_PROFILE_NOT_FOUND` 404 · `COMMUNITY_FOLLOW_SELF` 422 · `COMMUNITY_BLOCKED` 409 (đang chặn người này, bỏ chặn trước).
- **Staging:** có. `community-api.md` §2.2.

### 2.11 `DELETE /api/app/v1/community/profiles/{accountId}/follow` — bỏ theo dõi

- **Phủ:** AC-KP-69.1. **Auth:** Bearer.
- **Response `200`:** `{ "isFollowing": false, "followerCount": 11 }`. Không theo dõi sẵn: vẫn `200`.
- **Quy tắc nghiệp vụ:** app **giữ dòng đó** trong danh sách đang mở để bấm lại được (AC-KP-69.1). Chặn một người là bỏ theo dõi hai chiều ([safety.md](safety.md) §2.3), bỏ chặn không tự theo dõi lại (AC-KP-69.2).
- **Lỗi:** `COMMUNITY_PROFILE_NOT_FOUND` 404.
- **Staging:** có. `community-api.md` §2.2.

### 2.12 `GET /api/app/v1/community/profiles/{accountId}/following`, `…/followers` — danh sách theo dõi

- **Phủ:** FR-KP-69. **Màn:** RD-36i (của tôi: dùng `accountId` của mình), RD-08. **Auth:** Bearer.
- **Request:** query `limit` (1–50, mặc định 20), `offset`.
- **Response `200`:** `ProfileSummary[]` (§3.3), mới theo dõi trước, kèm `pagination`.
- **Quy tắc nghiệp vụ:** bỏ người đã chặn nhau và tài khoản đã xoá. Hồ sơ `private` của người khác ⇒ `403`.
- **Lỗi:** `COMMUNITY_PROFILE_NOT_FOUND` 404 · `COMMUNITY_PROFILE_PRIVATE` 403.
- **Staging:** có. `community-api.md` §2.2. Bản trước `/profile/me/following` bỏ để khớp staging.

## 3. Mô hình dữ liệu

### 3.1 `AuthorRef` → dùng `ProfileSummary`

Theo staging, mọi nơi hiện một người dùng `ProfileSummary` (§3.3). Kiểu `AuthorRef` của bản trước (`accountId`, `username`, `displayName`, `avatar`) bỏ; `avatar` là `[chưa có trên staging]`, khi có thêm vào `ProfileSummary` (additive). Các file khác còn ghi `AuthorRef` hiểu là `ProfileSummary`.

### 3.2 `Profile`

Theo staging (`community-api.md` §3.1):

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `accountId` | UUIDv7 | — | | thường | |
| `displayName` | string | ✔ | Tài khoản chưa đặt tên; app hiện "Người dùng" | PII | Tên của tài khoản |
| `username` | string | ✔ | Chưa đặt | PII | Không có `@` |
| `bio` | string | ✔ | Chưa viết, hoặc hồ sơ `private` nhìn từ người khác | PII | ≤ 280 ký tự |
| `profileVisibility` | enum | — | | thường | `private` · `public`; mặc định `private` |
| `followerCount`, `followingCount` | integer | ✔ | Đã chặn, hoặc `private` nhìn từ người khác | thường | |
| `likeCount` | integer | ✔ | Như trên | thường | Tổng lượt thích trên chuyến `public` |
| `isMe`, `isFollowing`, `isFollowedBy`, `isBlocked`, `isAuthorHidden` | boolean | — | | thường | |

`[chưa có trên staging]`, giữ làm đề xuất additive: `avatar`, `socialLinks`, `visitedCities`, `postCount`, `sharedTripCount`, `tripsTogetherCount`, `version`. Field `author`, `stats`, `relationship` của bản trước bỏ để khớp staging.

### 3.3 `ProfileSummary`

`{ accountId, displayName, username, isFollowing }` (`community-api.md` §3.2). Kiểu `ProfileCard` của bản trước bỏ.

### 3.4 `VisitedCity`

`{ destinationId, name, visitCount }`. `visitCount` là số chuyến và bài check-in tại thành phố đó. Không có toạ độ từng điểm.

### 3.5 Enum và lỗi theo trường

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `profileVisibility` | `public` · `private` | R-12.4 |
| `SocialLink.platform` | `instagram` · `facebook` · `tiktok` · `youtube` · `threads` | AC-KP-68.2 |
| `SocialLink.platform` ở trên | `[chưa có trên staging]` | |

App gặp giá trị lạ: README §1.1; `platform` lạ thì ẩn liên kết đó.

Lỗi theo trường (§2.2): `displayName`, `username`, `bio`; khuôn của [trip.md](trip.md) §3.

### 3.6 Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| `username`, `bio`, `displayName`, liên kết | PII | Cơ sở dữ liệu Backend | Tới khi xoá | Xoá; `username` được trả về kho tên sau 30 ngày `[Sang chốt 17/12/2026 — CQ-E14]` |
| Quan hệ theo dõi | thường | Cơ sở dữ liệu Backend | Tới khi bỏ theo dõi | Xoá cả hai chiều |
| Thành phố đã tới | thường | Tính từ chuyến và bài, không lưu riêng | | Theo nguồn |

## 4. Mã lỗi

Mã chung: README §1.3. Theo staging (`community-api.md` §4):

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `COMMUNITY_PROFILE_NOT_FOUND` | 404 | Không tìm thấy người dùng. | User not found. | Quay lại |
| `COMMUNITY_PROFILE_PRIVATE` | 403 | Tài khoản này đang riêng tư. | This account is private. | Hiện "Tài khoản riêng tư" |
| `COMMUNITY_USERNAME_TAKEN` | 409 | Tên này đã có người dùng. | This username is taken. | Báo tại ô |
| `COMMUNITY_FOLLOW_SELF` | 422 | Bạn không thể tự theo dõi mình. | You cannot follow yourself. | Ẩn nút |
| `COMMUNITY_BLOCKED` | 409 | Bạn đã chặn người này. Bỏ chặn để tiếp tục. | You have blocked this user. Unblock to continue. | Mời bỏ chặn |

`[chưa có trên staging]`, giữ làm đề xuất: `PROFILE_USERNAME_RECENTLY_CHANGED` 422, `PROFILE_VERSION_CONFLICT` 409. Các mã `PROFILE_NOT_FOUND`, `PROFILE_USERNAME_TAKEN`, `PROFILE_INVALID`, `PROFILE_SELF_FOLLOW` của bản trước bỏ, thay bằng mã staging và `COMMON_VALIDATION_FAILED`.

## 5. Mock

Bearer `mock:user-a` (hồ sơ `private`), `mock:user-b` (`username = mock_user_2`, `public`, theo dõi `mock:user-a`), theo `community-api.md` §5. Staging thật dùng ID token Firebase (README §1.2).

| Đầu vào | Kết quả |
|---|---|
| §2.1 `mock:user-a` | `profileVisibility = private` |
| §2.2 `username = mock_user_2` (user-a) | `409 COMMUNITY_USERNAME_TAKEN` |
| §2.2 `username = "A b"` | `422 COMMON_VALIDATION_FAILED`, fieldError `username` |
| §2.3 `mock_user_2` | `isAvailable = false` |
| §2.7 user-a nhìn từ user-b | `bio`, số đếm là `null` |
| §2.10 chính mình | `422 COMMUNITY_FOLLOW_SELF` |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.2-draft | 22/12/2026 | Khớp backend staging (Sang chốt 22/12/2026): `/profile/*` → `/community/me/profile`, `/community/profiles/{id}`, `by-username`, `…/follow`, `…/followers`, `…/following`, `…/shared-trips`; sửa hồ sơ là `PUT` thay cả hồ sơ; kiểm tên `GET /community/usernames/{u}/availability`; `Profile`, `ProfileSummary` theo staging (bỏ `AuthorRef`, `ProfileCard`); luật tên người dùng theo staging; phân trang offset; mã lỗi `COMMUNITY_*`. Ảnh đại diện, thành phố đã tới, liên kết mạng xã hội, chuyến đi cùng, giới hạn đổi tên 30 ngày, `version` ghi `[chưa có trên staging]` | Không. Theo `community-api.md` v0.1.3 đã ký |
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm E phần 5: trang cá nhân, tên người dùng, ảnh đại diện, thành phố đã tới, theo dõi, trang người khác, `AuthorRef`. Nguồn: PRD v0.8 FR-KP-68 đến 70. Chờ duyệt | Chưa. Endpoint mới; thêm `username`, `avatar` vào `Account` ([account.md](account.md) §3.1, additive) |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-E14 | Luật tên người dùng (3–30 ký tự, danh sách giữ chỗ), đổi tối đa 1 lần mỗi 30 ngày, nền tảng liên kết nhận được, trả lại tên sau 30 ngày | §1.2, §2.2 | **22/12/2026: lệch staging, chờ Sang chốt** (README §1.7): staging cho `a–z 0–9 _`, không giới hạn số lần đổi. Bản 17/12: như ghi |
| CQ-E15 | Hồ sơ `private` ẩn những gì; theo dõi có cần chấp nhận; chuyến đi cùng chỉ `ended`/`ongoing`; chỉ trả thành phố đã tới, không trả điểm | §1.2, §2.7, §2.9 | **Đã chốt 17/12/2026:** Ẩn giới thiệu, liên kết, thành phố, số liệu; không cần chấp nhận; có; chỉ thành phố |
