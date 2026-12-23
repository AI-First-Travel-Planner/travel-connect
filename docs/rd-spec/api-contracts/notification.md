---
version: v0.2-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-KP-76, 77 · FR-NN-90 · R-09.3, R-13.1 · AC-TK-12 · NFR-06
calls_ai: no
---
# notification.md — Hộp thông báo và thông báo đẩy (nhóm E, phần 13)

> Contract giữa app Android và Backend cho **hộp thông báo** (ba tab: Tất cả, Lời mời, Yêu cầu; đọc hết) và **thông báo đẩy** (FCM): nhắc lịch, lời mời, phương án AI đã xong, hai người cùng sửa, bài mới, kết quả báo cáo. Màn: RD-05 đến 05g.
> Máy nhận đẩy (mã FCM, trạng thái quyền): §2.5 file này. Công tắc từng loại: `GET` · `PATCH /notification/settings` (§2.0). Đồng bộ khi app đang mở: [realtime.md](realtime.md). Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Contract này không gọi AI.** Thông báo đẩy đi qua **Firebase Cloud Messaging** (E-03); khai Data safety ở §3.5.

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-KP-76 | Hộp thông báo | Danh sách theo tab (§2.1); đọc một (§2.2); đọc hết (§2.3); số chưa đọc (§2.4) | Ba tab, chấm chưa đọc, mở đúng màn khi chạm |
| FR-KP-77 | Thông báo đẩy | Báo trạng thái quyền của máy (§2.5); gửi đẩy theo công tắc (§2.6, §1.4) | Xin quyền thông báo **khi người dùng bấm bật** (RD-05e, 05f), hiện thông báo |
| FR-NN-90 | Bộ lập lịch nhắc và đẩy | Đặt nhắc 30 phút, huỷ và đặt lại khi lịch đổi, gửi đẩy các loại khác ([ontrip.md](ontrip.md) §1.4, §3.3) | Mở màn đích |

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** domain `notification` (`/api/app/v1/notification/…`). Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2.
- **Hộp thông báo là bản ghi của Backend**, không phải của máy: đọc ở máy này thì máy khác cũng thành đã đọc. Giữ 90 ngày và tối đa 200 thông báo gần nhất `[Sang chốt 17/12/2026 — CQ-E23]`.
- **Ba tab** (`tab`, `[chưa có trên staging]`; staging một danh sách, lọc `unreadOnly`): `all` Tất cả (mọi loại hộp thông báo); `invites` Lời mời (§1.4 loại `invite`); `requests` Yêu cầu (loại `request`). Tab `Yêu cầu` trống: app hiện "Chưa có yêu cầu" (AC-KP-76.2).
- **Loại tắt thì không gửi** (AC-KP-77.2): thông báo thuộc loại mà công tắc `notifications.*` tương ứng đang **tắt** thì Backend **không tạo** thông báo đẩy; hộp thông báo vẫn ghi để người dùng xem nếu muốn (trừ loại `community` tắt thì không ghi cả hộp) `[Sang chốt 17/12/2026 — CQ-E23]`.
- **Xin quyền đúng lúc** (R-13.1, AC-KP-77.1, NFR-06): chưa có chuyến nào thì app **chưa từng xin** quyền thông báo; chỉ xin khi người dùng bấm bật ở RD-05e hoặc 05f. Từ chối thì app dùng được, hộp thông báo vẫn hiện, chỉ không có đẩy. App báo cho Backend trạng thái quyền ở §2.5; Backend **không đẩy** tới máy chưa cấp quyền.
- **Nội dung đẩy tối thiểu:** để hạn chế dữ liệu cá nhân đi qua Google, đẩy chỉ mang chữ cần thiết (§2.6): không mang nội dung tin nhắn, không mang bình luận. Riêng nhắc lịch mang tên nơi và giờ đúng như [ontrip.md](ontrip.md) §3.3 (Sang chốt 17/12/2026, CQ-D21).
- **Một thông báo, nhiều máy:** đẩy tới mọi máy đã đăng ký và cấp quyền; chạm ở máy nào cũng đánh dấu đã đọc cho tất cả.
- **Chặn nhau:** thông báo từ người đã chặn nhau không tạo; thông báo đã tạo trước đó của người sau đó bị chặn thì **ẩn khỏi hộp**.
- **Chat không vào hộp thông báo** `[Sang chốt 17/12/2026 — CQ-E23]`: tin nhắn có danh sách riêng ([chat.md](chat.md) §2.1); chỉ đẩy (loại `messages`).

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Thông báo (`Notification`) | Một dòng trong hộp thông báo |
| Loại (`type`) | Mã ngắn gọn dạng `trip.invitation.received`, §1.4 |
| Đẩy (`push`) | Thông báo FCM hiện trên màn khoá |
| Đích (`target`) | Màn app mở khi chạm |

### 1.4 Loại thông báo

Cột **Hộp** là tab (`invite`, `request`, `all`, hoặc "không" khi chỉ đẩy). Cột **Công tắc** là khoá ở [account.md](account.md) §3.3 theo bản nháp 17/12; staging chỉ có `{tripChanges, community}` ở `/notification/settings` (§2.0, `notification-api.md` §1.4). Tab ở cột **Hộp**: `[chưa có trên staging]`.

| `type` | Gửi cho | Khi nào (nguồn) | Hộp | Đẩy | Công tắc | Đích (`target.kind`) |
|---|---|---|---|---|---|---|
| `trip.invitation.received` | Người được mời | [collab.md](collab.md) §2.2, §2.9 | `invite` | có | `invitesAndRequests` | `trip_invitation` |
| `trip.invitation.needs_approval` | Chủ chuyến | [collab.md](collab.md) §2.2 | `request` | có | `invitesAndRequests` | `trip_requests` |
| `trip.join_request.received` | Chủ chuyến | [collab.md](collab.md) §2.4 | `request` | có | `invitesAndRequests` | `trip_requests` |
| `trip.join_request.decided` | Người xin vào | [collab.md](collab.md) §2.8 | `all` | có | `invitesAndRequests` | `trip` hoặc không có đích khi bị từ chối |
| `trip.member.role_changed`, `trip.member.removed` | Người bị đổi, bị bỏ | [collab.md](collab.md) §2.10, §2.12 | `all` | có | `tripChanges` | `trip` (bị bỏ: không đích) |
| `trip.poll.created`, `trip.poll.closed` | Thành viên có tài khoản | [collab.md](collab.md) §2.14, §2.16 | `all` | có | `tripChanges` | `poll` |
| `trip.changed` | Thành viên có tài khoản trừ người làm | [collab.md](collab.md) §1.4 | `all` | có, gộp | `tripChanges` | `trip` |
| `plan.job.completed` | Người tạo lượt AI | [plan.md](plan.md) §2.2: `status = completed` khi người dùng không còn ở màn chờ (AC-AI-19.5, 19.8) | `all` | có | `tripChanges` `[Sang chốt 17/12/2026 — CQ-E23]` | `plan_options` (mở RD-62, R-03.7) |
| `activity_reminder` | Thành viên có tài khoản | 30 phút trước hoạt động ([ontrip.md](ontrip.md) §1.4) | `all` | có | `activityReminder` | `activity_today` |
| `chat.message.new` | Thành viên cuộc | [chat.md](chat.md) §2.5 | không | có, gộp | `messages` | `conversation` |
| `chat.mention` | Người được gọi @ | [chat.md](chat.md) §2.5 | `all` | có | `messages` | `conversation` |
| `feed.comment.received` | Tác giả bài, người được trả lời | [feed.md](feed.md) §2.4 | `all` | có | `community` | `post` |
| `feed.like.received` | Tác giả bài | [feed.md](feed.md) §2.6 | `all` | có, gộp | `community` | `post` |
| `feed.post.created` | Người theo dõi tác giả | [checkin.md](checkin.md) §2.2 | `all` | có, gộp | `community` | `post` |
| `profile.follower.new` | Người được theo dõi | [profile.md](profile.md) §2.10 | `all` | có | `community` | `profile` |
| `event.changed` | Người đã tham gia sự kiện | [event.md](event.md) §1.2 | `all` | có | `tripChanges` `[Sang chốt 17/12/2026 — CQ-E23]` | `event` |
| `safety.report.resolved` | Mọi người đã báo cáo | [safety.md](safety.md) §1.2, AC-KP-71.4 | `all` | có | **không tắt được** | không có |
| `safety.content.removed` | Người đăng bị ẩn | [safety.md](safety.md) §1.2, AC-QT-80.5 | `all` | có | **không tắt được** | không có |

- **Gộp** nghĩa là nhiều sự kiện cùng loại gần nhau (trong 5 phút, cùng đối tượng) gộp thành một thông báo, vd "Hà và 2 người khác đã thích bài của bạn".
- **Nội dung chữ do Backend dựng** bằng tiếng Việt (app chỉ có tiếng Việt, NFR-GD1-09); `messageEn` không dùng cho thông báo.
- **Loại không tắt được** (`safety.*`) không có công tắc vì liên quan an toàn; người dùng chỉ tắt được thông báo đẩy bằng cách từ chối quyền ở hệ điều hành.
- **Loại `delayAndWeather`**: PRD có công tắc này nhưng cảnh báo trễ giờ và thời tiết được tính **trên màn "Hôm nay"** từ dữ liệu của máy ([ontrip.md](ontrip.md) §2.1); Backend không đẩy loại này ở bản nháp `[Sang chốt 17/12/2026 — CQ-E23]`.

### 1.5 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Chuông, huy hiệu | Thanh trên | §2.4 khi vào foreground và khi có khung `notification.created` ([realtime.md](realtime.md)) |
| Mở hộp | RD-05 | §2.1 (`tab` theo tab đang chọn khi Backend có; `[chưa có trên staging]`) |
| Chạm một thông báo | RD-05 | §2.2 → mở `target` |
| Đọc hết | RD-05 | §2.3; app báo "Đã đọc hết" |
| Bật thông báo đẩy | RD-05e, 05f | Hệ điều hành xin quyền → §2.5 `granted` |
| Từ chối quyền | RD-05e | §2.5 `denied` |

## 2. Endpoint

### 2.0 Đối chiếu backend staging (22/12/2026)

| § | Staging | Ghi chú |
|---|---|---|
| 2.1 | `GET /notification/notifications?unreadOnly&limit&offset` | Offset thay cursor; một danh sách, lọc `unreadOnly`. Ba tab (lời mời, yêu cầu): chưa có (`notification-api.md` §1.2) |
| 2.2, 2.3, 2.4 | Có | Đọc một thông báo trả `{notification, unreadCount}`; đọc hết trả `{markedCount, unreadCount}` |
| 2.5 | `PUT` · `DELETE /notification/devices/{deviceId}` | Một lời gọi `{fcmToken, permission, platform, appVersion}`; thay cho đăng ký máy riêng ở bản nháp trước (account.md §2.15, §2.16 nay chỉ trỏ về đây) |
| Công tắc | `GET` · `PATCH /notification/settings` | `{tripChanges, community}`; chỉ điều khiển đẩy, hộp luôn ghi (CQ-NT-01). Thay công tắc trong `account/me/settings` |
| 2.6 | Đẩy chỉ mang `type`, `notificationId` | App lấy đích ở §2.2 |
| Loại thông báo | Theo `notification-api.md` §1.1, §3.5 | Nhóm đi cùng nhau, chi tiêu, chat, nhắc giờ: chưa có |

Chi tiết và chỗ khác bản nháp: `notification-api.md` v0.1 §1.4 (đã ký). Khi vênh, theo contract đã ký.


### 2.1 `GET /api/app/v1/notification/notifications` — hộp thông báo

- **Phủ:** AC-KP-76.2.
- **Màn gọi và luồng:** RD-05 đến 05d.
- **Auth:** Bearer.
- **Request:** query `unreadOnly` (boolean, mặc định `false`), `limit` (1–50, mặc định 20), `offset`. Lọc `tab` (`all` · `invites` · `requests`): `[chưa có trên staging]`.
- **Response `200`:** `Notification[]` (§3.1), mới trước, `pagination {limit, offset, total}` (README §1.5). Field `tab` của từng thông báo và `meta.unreadByTab`: `[chưa có trên staging]`, không có trong ví dụ.

```json
{ "success": true, "data": [
  { "id": "01900000-0000-7000-8000-0000000e8001", "type": "trip.invitation.received", "title": "Lời mời vào chuyến",
    "body": "Hà mời bạn vào chuyến Đà Nẵng 3 ngày.", "actor": { "accountId": "01900000-0000-7000-8000-000000000a02", "username": "ha.tran", "displayName": "Hà", "avatar": null },
    "target": { "kind": "trip_invitation", "tripId": "01900000-0000-7000-8000-0000000b0001", "invitationId": "01900000-0000-7000-8000-0000000a7001" },
    "readAt": null, "createdAt": "2027-01-08T09:00:00Z", "groupedCount": 1 } ],
  "pagination": { "limit": 20, "offset": 0, "total": 1 } }
```

- **Quy tắc nghiệp vụ:** khi có `tab` (`[chưa có trên staging]`): `invites` chỉ loại `invite`, `requests` chỉ `request`, `all` mọi loại có hộp. Thông báo có đích đã không còn (chuyến xoá, bài gỡ): vẫn hiện, `target.available = false`, chạm thì app báo "Nội dung này không còn". Thông báo của người đã chặn nhau bị ẩn (§1.2).
- **Lỗi:** `COMMON_VALIDATION_FAILED` 422.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** `body` có tên người và tên chuyến (PII); không ghi log.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có hộp thông báo, FCM, bộ lập lịch.

### 2.2 `POST /api/app/v1/notification/notifications/{notificationId}/read` — đánh dấu đã đọc

- **Phủ:** FR-KP-76. **Màn:** RD-05 khi chạm. **Auth:** Bearer.
- **Response `200`:** `{ "notification": Notification, "unreadCount": 2 }` (`notification-api.md` §2.2). App mở `notification.target`; đây cũng là lời gọi khi chạm thông báo trên màn khoá.
- **Quy tắc nghiệp vụ:** đánh dấu cả nhóm gộp. Đã đọc thì giữ `readAt` cũ, `200`. Không có: `404 NOTIFICATION_NOT_FOUND`.
- **Lỗi:** `NOTIFICATION_NOT_FOUND` 404.

### 2.3 `POST /api/app/v1/notification/notifications/read-all` — đọc hết

- **Phủ:** AC-KP-76.1. **Màn:** RD-05; app báo "Đã đọc hết". **Auth:** Bearer.
- **Request:** không có thân (`notification-api.md` §2.3). Đọc hết theo từng tab: `[chưa có trên staging]`.
- **Response `200`:** `{ "markedCount": 3, "unreadCount": 0 }`.
- **Quy tắc nghiệp vụ:** đánh dấu mọi thông báo tạo tới lúc gọi (AC-KP-76.1). Thông báo tới sau đó vẫn chưa đọc, nên `unreadCount` có thể khác 0. Không có gì chưa đọc: `200`, `markedCount = 0`.
- **Gọi lại và đồng thời:** idempotent.

### 2.4 `GET /api/app/v1/notification/unread-count` — số chưa đọc

- **Phủ:** FR-KP-76. **Màn:** chuông ở thanh trên. **Auth:** Bearer.
- **Response `200`:** `{ "unreadCount": 3 }` (`notification-api.md` §2.4). Số theo tab `unreadByTab`: `[chưa có trên staging]`.
- **Quy tắc nghiệp vụ:** nhẹ, gọi thường xuyên; app giữ số này và chỉ gọi lại khi vào foreground hoặc nhận khung `notification.created`. Huy hiệu tối đa hiện "99+".

### 2.5 `PUT` · `DELETE /api/app/v1/notification/devices/{deviceId}` — máy nhận đẩy (gồm trạng thái quyền)

- **Mục đích:** để Backend biết máy này nhận đẩy qua token nào và có được phép hiện thông báo đẩy không.
- **Phủ:** AC-KP-77.1 · R-13.1.
- **Màn gọi và luồng:** sau đăng nhập; khi FCM cấp token mới; RD-05e, 05f sau khi hệ điều hành trả lời quyền; mỗi lần vào foreground nếu trạng thái quyền đổi. Đăng xuất: gọi `DELETE` trước khi đăng xuất.
- **Auth:** Bearer. PUT tự idempotent.
- **Request:** `deviceId` (path) là UUIDv7 app sinh một lần khi cài, lưu trong kho bảo mật. Thân `PUT`:

| Field | Kiểu | Bắt buộc | Ràng buộc |
|---|---|---|---|
| `fcmToken` | string | ✔ | 1–4096 ký tự; nhạy cảm, không ghi log |
| `permission` | enum | ✔ | `granted` · `denied` · `unknown` (chưa hỏi); chỉ máy `granted` nhận đẩy |
| `platform` | string | ✔ | Chỉ `android` |
| `appVersion` | string | ✔ | Dạng `X.Y.Z` |

```json
{ "fcmToken": "mau-token-fcm", "permission": "granted", "platform": "android", "appVersion": "1.0.0" }
```

- **Response:** `PUT 200` `{ "deviceId": "…", "permission": "granted", "updatedAt": "…" }`, không trả lại `fcmToken`. `DELETE 200` `{ "deviceId": "…", "deleted": true }`.
- **Quy tắc nghiệp vụ:** một máy thuộc một tài khoản; `deviceId` hoặc `fcmToken` đang gắn tài khoản khác ⇒ chuyển sang người gọi, đẩy đang chờ của tài khoản cũ tới máy này bị bỏ. **Chỉ máy `granted` mới nhận đẩy** (§2.6). Người dùng bấm bật ở RD-05e rồi hệ điều hành từ chối: `permission = denied`. Khi đăng xuất, app xoá token FCM trên máy dù `DELETE` lỗi.
- **Lỗi:** PUT `COMMON_VALIDATION_FAILED` 422 (`fieldErrors`) · DELETE `NOTIFICATION_DEVICE_NOT_FOUND` 404 (không có hoặc của người khác; app coi như đã gỡ).
- **Dữ liệu và quyền riêng tư:** `fcmToken` nhạy cảm, không ghi log.
- **Khác GĐ1:** **endpoint mới**; thay cho đăng ký máy riêng ở bản nháp trước (`account.md` §2.15, §2.16 cũ). Theo `notification-api.md` v0.1 §2.5 (đã ký).

### 2.6 Thông điệp đẩy FCM (không phải endpoint)

Backend gửi qua FCM cho máy `granted` của người nhận khi thông báo thuộc loại có đẩy và công tắc tương ứng đang bật (§1.2, §1.4). Dạng **thông báo kèm dữ liệu**:

| Field | Kiểu | Null | Mô tả |
|---|---|---|---|
| `type` | string | — | Một giá trị ở §1.4 |
| `notificationId` | UUIDv7 | ✔ | Có khi thông báo ghi vào hộp; `null` với `chat.message.new` |
| `target` | object | ✔ | Như `Notification.target` (§3.1) |
| `title`, `body` | string | — | Chữ hiện trên màn khoá |

- **Nội dung chữ:** theo loại, ngắn, **không mang nội dung riêng tư**: `chat.message.new` → "Tin nhắn mới" (không tên người, không nội dung) `[Sang chốt 17/12/2026 — CQ-E23]`; `feed.comment.received` → "Có bình luận mới trên bài của bạn"; `trip.invitation.received` → "Bạn có lời mời vào chuyến"; `activity_reminder` → tên nơi, giờ, thời gian đi như [ontrip.md](ontrip.md) §3.3; `safety.*` → "Có cập nhật về báo cáo của bạn", "Bài của bạn đã bị ẩn vì vi phạm quy tắc cộng đồng".
- **Không có vị trí người dùng, không có email** trong mọi đẩy.
- **Nhắc lịch** (AC-NN-90.1, 90.2): đặt đúng 30 phút trước giờ bắt đầu hoạt động có giờ trong chuyến đang đi, chỉ khi `activityReminder = true` ([ontrip.md](ontrip.md) §1.4); hoạt động đổi giờ hoặc bị xoá thì nhắc cũ bị huỷ và đặt lại; nhắc đã qua giờ không gửi bù.
- **Token FCM chết** (FCM báo không hợp lệ): Backend gỡ máy khỏi danh sách đẩy, giữ bản ghi để app gọi lại §2.5 `PUT`.
- **Hạn mức:** không quá 60 đẩy mỗi giờ mỗi người (gộp loại gộp được) `[Sang chốt 17/12/2026 — CQ-E23]`.

## 3. Mô hình dữ liệu

### 3.1 `Notification`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | |
| `type` | string | — | | thường | §1.4 |
| `tab` | enum | — | | thường | `invite` · `request` · `all` `[chưa có trên staging]` |
| `title`, `body` | string | — | | PII | Chữ tiếng Việt |
| `actor` | `AuthorRef` | ✔ | Do hệ thống (`activity_reminder`, `plan.job.completed`, `safety.*`) | PII | [profile.md](profile.md) §3.1 |
| `target` | `NotificationTarget` | ✔ | Không có đích | thường | §3.2 |
| `readAt` | ISO UTC | ✔ | Chưa đọc | thường | |
| `createdAt` | ISO UTC | — | | thường | Của thông báo mới nhất trong nhóm gộp |
| `groupedCount` | integer | — | | thường | 1 nếu không gộp |

### 3.2 `NotificationTarget`

`{ kind, available, … }` với `kind` ∈ `trip_invitation` (`tripId`, `invitationId`) · `trip_requests` (`tripId`) · `trip` (`tripId`) · `poll` (`tripId`, `pollId`) · `plan_options` (`tripId`, `jobId`) · `activity_today` (`tripId`, `activityId`) · `conversation` (`conversationId`, `messageId`) · `post` (`postId`) · `profile` (`accountId`) · `event` (`eventId`). `available` là `false` khi đích không còn. `kind` lạ: app mở hộp, không mở đích.

### 3.3 Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `tab` (yêu cầu) `[chưa có trên staging]` | `all` · `invites` · `requests` | FR-KP-76 |
| `Notification.tab` `[chưa có trên staging]` | `invite` · `request` · `all` | §1.2 |
| `permission` (§2.5) | `granted` · `denied` · `unknown` (chưa hỏi) | R-13.1 · `notification-api.md` §3.5 |

App gặp `type` lạ: hiện `title`, `body` nguyên chữ và không mở đích.

### 3.4 Lỗi theo trường

Khuôn `fieldErrors` của [trip.md](trip.md) §3. Trường §2.1: `unreadOnly`, `limit`, `offset`; §2.5: `fcmToken`, `permission`, `platform`, `appVersion`.

### 3.5 Dữ liệu qua FCM — khai Data safety

| Gửi tới Google (FCM) | Không gửi |
|---|---|
| Mã thông báo, loại, đích (mã trong app), chữ ngắn theo §2.6, mã FCM của máy | Nội dung tin nhắn, bình luận, tên người nhận, email, vị trí |

Nhắc lịch gửi tên nơi và giờ ([ontrip.md](ontrip.md) §3.3). Khai: "Mã thiết bị hoặc mã khác" và "Thông báo đẩy" ở Data safety, chia sẻ với Google (FCM) cho mục đích hiển thị thông báo.

### 3.6 Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Hộp thông báo | PII | Cơ sở dữ liệu Backend | 90 ngày, tối đa 200 | Xoá |
| Trạng thái quyền của máy | thường | Cơ sở dữ liệu Backend | Tới khi gỡ máy | Xoá |

## 4. Mã lỗi

Mã chung: README §1.3.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `NOTIFICATION_NOT_FOUND` | 404 | Thông báo này không còn. | This notification is gone. | Làm mới hộp |
| `NOTIFICATION_DEVICE_NOT_FOUND` | 404 | Máy này chưa được đăng ký nhận thông báo. | This device isn't registered for notifications. | Với `DELETE`: coi như đã gỡ. Không trả cho `PUT` (PUT tạo mới nếu chưa có) |

## 5. Mock

Bearer `mock:user-a`.

| Đầu vào | Kết quả |
|---|---|
| §2.1 | 5 thông báo, 3 chưa đọc, một có `groupedCount = 3` |
| §2.1 `unreadOnly=true`, không có gì chưa đọc | Rỗng, `pagination.total = 0` |
| §2.1 thông báo có đích đã xoá | `target.available = false` |
| §2.2 hai lần | `200` cả hai, `readAt` giữ lần đầu |
| §2.3 | `markedCount = 3`, `unreadCount = 0` |
| §2.4 | `unreadCount = 3` |
| §2.5 `PUT` `permission = granted` | `200`; mock sau đó đẩy mẫu |
| §2.5 `PUT` với `fcmToken = mock-unregistered`, `granted`, rồi có sự kiện | Bản giả báo token chết, máy bị gỡ; hộp vẫn có thông báo |
| §2.5 `DELETE` hai lần | `200`, rồi `404 NOTIFICATION_DEVICE_NOT_FOUND` |
| Mock khung `notification.created` ([realtime.md](realtime.md)) | `unreadCount` tăng 1 |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.3-draft | 23/12/2026 | Sửa theo review PR 56: thân §2.5 theo bảng §2.0 (PUT `{fcmToken, permission, platform, appVersion}`, DELETE; bỏ thân `{state}`, bỏ trỏ sang account.md §2.15); §2.1 ví dụ dùng `pagination {limit, offset, total}`; sửa §3.3, §3.4, §4, mock theo đó | Không. Theo `notification-api.md` v0.1 §2.5 đã ký |
| v0.2-draft | 22/12/2026 | Khớp backend staging (Sang chốt 22/12/2026): offset thay cursor; máy nhận đẩy gộp một `PUT`/`DELETE /notification/devices/{deviceId}`; công tắc ở `/notification/settings`; đẩy chỉ mang `type`, `notificationId`; thêm bảng đối chiếu theo `notification-api.md` v0.1 §1.4. Loại thông báo chưa có ghi `[chưa có trên staging]` | Không. Theo contract đã ký trên staging |
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm E phần 13: hộp thông báo ba tab, đọc, đọc hết, số chưa đọc, quyền của máy, bảng loại thông báo, thông điệp đẩy. Nguồn: PRD v0.8 FR-KP-76, 77, FR-NN-90. Chờ duyệt | Chưa. Endpoint mới; thêm trạng thái quyền vào bản ghi máy ([account.md](account.md) §3.7) |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-E23 | Giữ hộp 90 ngày, 200 thông báo; loại tắt vẫn ghi hộp trừ `community`; chat không vào hộp; `plan.job.completed` và `event.changed` theo công tắc `tripChanges`; Backend không đẩy `delayAndWeather`; chat đẩy chỉ "Tin nhắn mới"; 60 đẩy mỗi giờ | §1.2, §1.4, §2.6 | **Đã chốt 17/12/2026:** Như ghi |
