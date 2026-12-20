---
version: v0.1-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-CD-45, 46, 47
calls_ai: no
---
# collab.md — Đi cùng nhau: thành viên, lời mời, vai trò, bình chọn, nhật ký thay đổi (nhóm D, phần 2)

> Contract giữa app Android và Backend cho chuyến có nhiều người: thêm người bằng tên người dùng, mã hoặc link, người chỉ có tên (RD-13, 13b–13d, 13k, 13l), đổi vai trò (RD-13n, 13o), rời chuyến, bình chọn nơi và bữa ăn (RD-13e–13h), nhật ký thay đổi và xung đột khi hai người cùng sửa (RD-13i, 13m).
> Danh sách chuyến, ghi chú, kỷ niệm ở [trip-manage.md](trip-manage.md). Chia sẻ ra ngoài chuyến ở [share.md](share.md). Chi tiêu và chia tiền ở [expense.md](expense.md). Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Contract này không gọi AI.** Đây là phần Backend chưa có gì: hiện chuyến chỉ thuộc một tài khoản (`trip.account_id`). Mọi endpoint ở đây là mới và phụ thuộc bảng `trip_member` (TECH-ARCHITECTURE v0.3 §4.5).

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-CD-45 | Đi cùng nhau | Danh sách thành viên, mời bằng tên người dùng, mã tham gia, xin vào, duyệt, thêm người chỉ có tên, đổi vai trò, rời hoặc bỏ khỏi chuyến, nhận hoặc từ chối lời mời (§2.1 → §2.12) | Sao chép mã, mở bảng chia sẻ của điện thoại (AC-CD-45.3) |
| FR-CD-46 | Bình chọn | Tạo, bầu, đóng bình chọn, đưa nơi thắng vào lịch (§2.13 → §2.16) | Hiện kết quả, chọn nơi khi hoà |
| FR-CD-47 | Nhật ký thay đổi, hai người cùng sửa | Danh sách nhật ký (§2.17). Xung đột cùng một hoạt động do endpoint sửa của [itinerary.md](itinerary.md) §2.4 báo | Hiện báo xung đột trên lịch, chọn bản giữ (RD-13m), hàng đợi thao tác lúc mất mạng (R-00.4) |

**Ngoài file này:**
- Thông báo đẩy và hộp thông báo cho lời mời, thay đổi trong chuyến: [notification.md](notification.md) (FR-KP-76, 77, FR-NN-90). Contract này chỉ nói sự kiện nào Backend phát ra (§1.4).
- Đẩy thay đổi tức thì tới người đang mở chuyến qua WebSocket: nhóm G (FR-NN-89). Khi chưa có, app lấy lại §2.17 và [itinerary.md](itinerary.md) §2.1 khi mở màn.
- Trò chuyện nhóm của chuyến: [chat.md](chat.md) (FR-KP-72). Sự kiện `trip.poll.*` thành tin hệ thống trong nhóm ([chat.md](chat.md) §3.2).
- Tên người dùng (`username`) là field của nhóm E (F-68): [profile.md](profile.md) §1.2, §2.2. Tài khoản chưa đặt `username` thì không mời được bằng tên, chỉ bằng mã (§2.3, §2.4).

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** domain `trip`, tiền tố `/api/app/v1/trip/`. Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2.
- **Quyền theo vai trò** (R-07.4, R-07.1):

| Việc | `owner` | `editor` | `viewer` | `named_only` |
|---|---|---|---|---|
| Xem chuyến | ✔ | ✔ | ✔ | Không có tài khoản, không thấy gì |
| Sửa lịch, ghi chi tiêu, ghi chú, kỷ niệm | ✔ | ✔ | — | — |
| Tạo bình chọn | ✔ | ✔ | — | — |
| Bầu | ✔ | ✔ | ✔ | — |
| Mời người (không cần duyệt) | ✔ | — | — | — |
| Mời người (Chủ chuyến phải duyệt) | — | ✔ | — | — |
| Duyệt người xin vào và lời mời, đổi vai trò, đóng bình chọn, xoá chuyến, đổi mức chia sẻ | ✔ | — | — | — |
| Rời chuyến | Sau khi chuyển quyền (§2.18); còn một mình thì xoá chuyến | ✔ | ✔ | — |

- **Lời mời hết hạn sau 7 ngày** (R-07.2). Hết hạn thì trạng thái thành `expired`, không tự xoá ngay.
- **Một người, một vai trò, một chuyến.** Mời lại người đã là thành viên trả `409 TRIP_MEMBER_ALREADY_EXISTS`.
- **Số thành viên tối đa mỗi chuyến: 10**, tính cả người có tài khoản và người chỉ có tên, kể cả Chủ chuyến (Sang chốt 17/12/2026, CQ-D05; đổi từ đề xuất 20). `travelerCount` của chuyến vẫn 1–20 ([trip.md](trip.md) §4): số người đi có thể lớn hơn số thành viên trong app.
- **Sửa theo thao tác, không ghi đè** (R-07.6, NFR-13): mỗi hoạt động có `version` riêng; sửa khác hoạt động thì cả hai cùng lưu; sửa cùng một hoạt động lệch `version` thì `409 ITINERARY_ACTIVITY_VERSION_CONFLICT` kèm bản hiện tại ([itinerary.md](itinerary.md) §2.4). Mọi thao tác thành công ghi vào nhật ký (§2.17).

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Chủ chuyến (`owner`) | Người tạo chuyến; chỉ một người mỗi chuyến |
| Người sửa (`editor`), Người xem (`viewer`) | Hai vai trò của thành viên có tài khoản |
| Người chỉ có tên (`named_only`) | Một cái tên thêm vào để chia tiền, không có tài khoản, không thấy chuyến (R-07.1) |
| Lời mời (`Invitation`) | Mời một người có tài khoản bằng tên người dùng. Người được mời nhận ở Thông báo rồi chấp nhận hoặc từ chối |
| Mã tham gia | Mã ngắn gắn với chuyến; người có mã gửi yêu cầu xin vào, Chủ chuyến duyệt (R-07.3) |
| Yêu cầu xin vào (`JoinRequest`) | Người có mã xin vào chuyến, chờ Chủ chuyến |
| Bình chọn (`Poll`) | Cả nhóm chọn một trong 2 đến 5 nơi, hoặc chọn nơi cho một bữa ăn của một ngày |
| Nhật ký (`ChangeLogEntry`) | Một dòng ghi ai làm gì với đối tượng nào lúc nào, kèm trước và sau (NFR-14) |

### 1.4 Sự kiện Backend phát ra cho thông báo (để nhóm E, G dùng)

| Sự kiện | Gửi cho | Khi nào |
|---|---|---|
| `trip.invitation.received` | Người được mời | §2.2 thành công và không cần duyệt, hoặc Chủ chuyến duyệt lời mời của Người sửa (§2.9) |
| `trip.invitation.needs_approval` | Chủ chuyến | Người sửa mời (§2.2) |
| `trip.join_request.received` | Chủ chuyến | §2.4 |
| `trip.join_request.decided` | Người xin | §2.8 |
| `trip.member.role_changed`, `trip.member.removed` | Người bị đổi, bị bỏ | §2.10, §2.12 |
| `trip.poll.created`, `trip.poll.closed` | Thành viên có tài khoản | §2.14, §2.16 |
| `trip.changed` | Thành viên có tài khoản trừ người làm | Mọi thao tác ghi nhật ký, nếu họ bật loại thông báo thay đổi trong chuyến (FR-TK-12) |

### 1.5 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Mở Đi cùng nhau | RD-13 | §2.1 |
| Mời bằng tên người dùng | RD-13b | §2.2 |
| Mời bằng mã hoặc link | RD-13c | §2.3 (lấy, đổi mã) |
| Người có mã xin vào | RD-13k, 13l | §2.4, rồi §2.1 ở dòng chuyến chờ duyệt ([trip-manage.md](trip-manage.md) §2.1) |
| Thêm người chỉ có tên | RD-13d | §2.5 |
| Nhận hoặc từ chối lời mời | Thông báo | §2.6 → §2.7 |
| Chủ chuyến duyệt | RD-13 | §2.8, §2.9 |
| Đổi vai trò | RD-13n, 13o | §2.10 |
| Rời hoặc bỏ khỏi chuyến | RD-13 | §2.11, §2.12 |
| Bình chọn | RD-13e–13h | §2.13 → §2.16 |
| Tab Hoạt động | RD-13i | §2.17 |

## 2. Endpoint

### 2.1 `GET /api/app/v1/trip/trips/{tripId}/members` — thành viên và yêu cầu đang chờ

- **Mục đích:** hiện màn Đi cùng nhau: thành viên, người chỉ có tên, lời mời đang chờ, người xin vào.
- **Phủ:** AC-CD-45.2, 45.4 → 45.7.
- **Màn gọi và luồng:** RD-13 khi mở.
- **Auth:** Bearer; `owner`, `editor`, `viewer`.
- **Response `200`:** `TripMembers` (§3.1).

```json
{ "success": true, "data": {
  "members": [
    { "id": "01900000-0000-7000-8000-0000000c0001", "accountId": "01900000-0000-7000-8000-000000000a01", "displayName": "Lan", "role": "owner", "joinedAt": "2027-01-05T02:00:00Z" },
    { "id": "01900000-0000-7000-8000-0000000c0002", "accountId": "01900000-0000-7000-8000-000000000a02", "displayName": "Minh", "role": "editor", "joinedAt": "2027-01-06T04:00:00Z" },
    { "id": "01900000-0000-7000-8000-0000000c0003", "accountId": null, "displayName": "Bà ngoại", "role": "named_only", "joinedAt": "2027-01-06T04:30:00Z" }
  ],
  "invitations": [ { "id": "01900000-0000-7000-8000-0000000c1001", "invitee": { "displayName": "Hà" }, "role": "editor", "status": "pending", "expiresAt": "2027-01-13T04:00:00Z" } ],
  "joinRequests": [ { "id": "01900000-0000-7000-8000-0000000c2001", "applicant": { "displayName": "Tuấn" }, "requestedAt": "2027-01-07T01:00:00Z" } ]
} }
```

- **Quy tắc nghiệp vụ:**
  1. `joinRequests` và lời mời `awaiting_owner_approval` chỉ trả cho `owner`; với `editor`, `viewer` là mảng rỗng (AC-CD-45.2).
  2. Thành viên đã rời hoặc bị bỏ không còn trong `members`; tên họ vẫn hiện ở khoản chi cũ ([expense.md](expense.md)) (AC-CD-45.7).
  3. Người chỉ có tên (`named_only`) hiện cho mọi thành viên có tài khoản thấy để chọn khi chia tiền; bản thân họ không thấy gì (R-07.1).
- **Lỗi:** `TRIP_NOT_FOUND` 404 (không phải thành viên).
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** `displayName` là PII, không ghi log; không trả email, `username` của người khác ngoài những gì RD-13 hiện.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có `trip_member`.

### 2.2 `POST /api/app/v1/trip/trips/{tripId}/invitations` — mời bằng tên người dùng

- **Mục đích:** mời một người có tài khoản vào chuyến.
- **Phủ:** AC-CD-45.1, 45.2 · R-07.2.
- **Màn gọi và luồng:** RD-13b khi bấm mời.
- **Auth:** Bearer; `owner` (mời ngay), `editor` (chờ Chủ chuyến duyệt).
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `username` | string | ✔ | Tên người dùng đã có, không phân biệt hoa thường ([profile.md](profile.md) §1.2) | PII | Người được mời |
| body | `role` | enum | — | `editor` (mặc định) · `viewer` | thường | Vai trò khi vào |

```json
{ "username": "ha.tran", "role": "editor" }
```

- **Response `201`:** `Invitation` (§3.2). `status = pending` nếu `owner` mời; `status = awaiting_owner_approval` nếu `editor` mời.
- **Quy tắc nghiệp vụ:**
  1. Người được mời có tài khoản mặc định là Người sửa (AC-CD-45.2).
  2. Lời mời hết hạn sau 7 ngày kể từ lúc gửi; với lời mời chờ duyệt, hạn tính từ lúc Chủ chuyến duyệt.
  3. Không tìm thấy `username` trả `404 TRIP_INVITEE_NOT_FOUND`; app hiện "Không tìm thấy người này" và "Kiểm tra lại tên người dùng, hoặc mời bằng mã." (AC-CD-45.1). Backend **không** nói người đó tồn tại hay không với tài khoản đã chặn người mời hoặc bị người mời chặn: cả hai đều `404 TRIP_INVITEE_NOT_FOUND` ([safety.md](safety.md) §1.2).
  4. Mời người đã là thành viên: `409 TRIP_MEMBER_ALREADY_EXISTS`. Mời người đã có lời mời `pending`: trả lời mời cũ, `200`, không tạo lời mời thứ hai.
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `TRIP_INVITEE_NOT_FOUND` 404 · `TRIP_MEMBER_ALREADY_EXISTS` 409 · `TRIP_MEMBER_LIMIT_REACHED` 422 · `TRIP_NOT_EDITOR` 403 (Người xem không mời được) · `COMMON_VALIDATION_FAILED` 422 · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng lời mời.
- **Dữ liệu và quyền riêng tư:** `username` là PII; không ghi log.
- **Khác GĐ1:** **endpoint mới**.
- **Đã chốt 17/12/2026:** CQ-D05.

### 2.3 `GET /api/app/v1/trip/trips/{tripId}/join-code` và `POST …/join-code/rotate` — mã tham gia

- **Mục đích:** lấy mã và link để mời người khác, hoặc đổi mã khi muốn vô hiệu mã cũ.
- **Phủ:** AC-CD-45.3 · E-08.
- **Màn gọi và luồng:** RD-13c: bấm "Chép mã" hoặc "Gửi link"; bấm "Đổi mã" thì gọi `rotate`.
- **Auth:** Bearer; `owner`, `editor`.
- **Header:** `Authorization`; `rotate` cần `Idempotency-Key`.
- **Response `200`:**

```json
{ "success": true, "data": { "code": "K7M2-9QXA", "joinUrl": "https://api.example.test/j/K7M2-9QXA", "createdAt": "2027-01-05T02:00:00Z", "expiresAt": "2027-01-12T02:00:00Z" } }
```

- **Quy tắc nghiệp vụ:**
  1. Mỗi chuyến chỉ có **một** mã đang dùng. `GET` tạo mã nếu chưa có.
  2. `rotate` tạo mã mới; mã cũ dùng ở §2.4 trả `410 TRIP_JOIN_CODE_REVOKED` để app báo "Mã cũ không dùng được nữa" (AC-CD-45.3).
  3. `joinUrl` là **App Links** (https, tên miền Backend): đã cài app thì mở app thẳng và app lấy mã từ đường dẫn; chưa cài thì mở **trang web của Backend** chỉ có hai nút "Mở app" và "Tải từ Google Play", không hiện nội dung chuyến (Sang chốt 17/12/2026, CQ-D13: đảo OQ-23 ngày 15/12/2026, rule 02; R-08.4).
  4. **Mã hết hạn sau 7 ngày kể từ `createdAt` và tự đổi** (Sang chốt 17/12/2026, CQ-D06; đổi từ đề xuất không hết hạn). Hết hạn: Backend tạo mã mới ngay lúc đọc (`GET` trả mã mới); mã cũ dùng ở §2.4 trả `410 TRIP_JOIN_CODE_REVOKED`. Yêu cầu xin vào đã gửi trước đó vẫn giữ, Chủ chuyến vẫn duyệt được. App hiển thị "Mã còn hiệu lực tới <ngày>" từ `expiresAt`.
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `TRIP_NOT_EDITOR` 403 · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** `GET` tự idempotent. `rotate` cùng `Idempotency-Key` ⇒ cùng mã mới.
- **Dữ liệu và quyền riêng tư:** mã là khoá vào chuyến; không ghi log, không trả cho `viewer` hay người ngoài chuyến.
- **Khác GĐ1:** **endpoint mới**. Trang web chờ `/j/{code}` là việc của Backend, ngoài `/api/app/v1`.
- **Đã chốt 17/12/2026:** CQ-D06.

### 2.4 `POST /api/app/v1/trip/join-requests` — xin vào bằng mã

- **Mục đích:** người có mã xin vào chuyến.
- **Phủ:** AC-CD-45.4 · R-07.3.
- **Màn gọi và luồng:** RD-13k khi nhập mã; sau đó RD-13l "Đã gửi yêu cầu tới <tên>".
- **Auth:** Bearer; người chưa là thành viên.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:** body `{ "code": "K7M2-9QXA" }` (`code` ✔, 4–32 ký tự, không phân biệt hoa thường).
- **Response `201`:** `{ "id": "…", "tripId": "…", "ownerDisplayName": "Lan", "status": "pending", "requestedAt": ISO UTC }`.
- **Quy tắc nghiệp vụ:**
  1. Cho tới khi Chủ chuyến đồng ý, người xin chỉ biết **tên người tạo chuyến**; không thấy tên chuyến, lịch, thành viên (R-07.3, AC-CD-45.4).
  2. Đã gửi yêu cầu cho cùng chuyến và còn `pending`: trả yêu cầu cũ, `200`.
  3. Đã là thành viên: `409 TRIP_MEMBER_ALREADY_EXISTS`.
- **Lỗi:** `TRIP_JOIN_CODE_INVALID` 404 (mã không tồn tại, app báo "Mã chưa đúng") · `TRIP_JOIN_CODE_REVOKED` 410 ("Mã cũ không dùng được nữa") · `TRIP_MEMBER_ALREADY_EXISTS` 409 · `TRIP_MEMBER_LIMIT_REACHED` 422 · `COMMON_RATE_LIMITED` 429 (đoán mã, `Retry-After`, chờ OQ-12) · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng yêu cầu.
- **Dữ liệu và quyền riêng tư:** mã là khoá; giới hạn tần suất để chống đoán mã `[chờ xác nhận — OQ-12]`.
- **Khác GĐ1:** **endpoint mới**.

### 2.5 `POST /api/app/v1/trip/trips/{tripId}/members/named` — thêm người chỉ có tên

- **Mục đích:** thêm một cái tên để chia tiền, người này không có tài khoản.
- **Phủ:** AC-CD-45.5 · R-07.1.
- **Màn gọi và luồng:** RD-13d.
- **Auth:** Bearer; `owner`, `editor`.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:** body `{ "displayName": "Bà ngoại" }` (`displayName` ✔, 1–50 ký tự `[chờ xác nhận — OQ-28]`, PII).
- **Response `201`:** `Member` (§3.1) với `role = named_only`, `accountId = null`.
- **Quy tắc nghiệp vụ:** tên trùng (không phân biệt hoa thường, bỏ khoảng trắng hai đầu) với tên đã có trong chuyến: `409 TRIP_MEMBER_NAME_DUPLICATE`, app báo "Đã có người tên này" (AC-CD-45.5). Người chỉ có tên không thể được mời lên thành tài khoản; muốn vậy thì mời bằng §2.2 và gộp khoản chi là việc ngoài phạm vi `[Sang chốt 17/12/2026 — CQ-D07]`.
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `TRIP_NOT_EDITOR` 403 · `TRIP_MEMBER_NAME_DUPLICATE` 409 · `TRIP_MEMBER_LIMIT_REACHED` 422 · `COMMON_VALIDATION_FAILED` 422 · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng người.
- **Dữ liệu và quyền riêng tư:** tên là PII của một người có thể không biết mình được ghi; chỉ thành viên chuyến thấy.
- **Khác GĐ1:** **endpoint mới**.
- **Đã chốt 17/12/2026:** CQ-D07.

### 2.6 `GET /api/app/v1/trip/invitations` — lời mời gửi cho tôi

- **Mục đích:** hiện lời mời đang chờ ở Thông báo.
- **Phủ:** AC-CD-45.8.
- **Màn gọi và luồng:** Thông báo (RD-05h) khi mở.
- **Auth:** Bearer.
- **Request:** query `limit` (1–50, mặc định 20), `offset`.
- **Response `200`:** danh sách `MyInvitation` (§3.3) mới nhất trước, chỉ trạng thái `pending`, kèm `pagination`.

```json
{ "success": true, "data": [
  { "id": "01900000-0000-7000-8000-0000000c1001", "tripTitle": "Đà Nẵng · Hội An", "inviterDisplayName": "Lan", "role": "editor", "expiresAt": "2027-01-13T04:00:00Z" }
], "pagination": { "limit": 20, "offset": 0, "total": 1 } }
```

- **Lỗi:** `AUTH_*`.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** chỉ thấy tên chuyến và tên người mời, không thấy nội dung chuyến trước khi chấp nhận.
- **Khác GĐ1:** **endpoint mới**.

### 2.7 `POST /api/app/v1/trip/invitations/{invitationId}/accept` và `…/decline` — nhận hoặc từ chối lời mời

- **Mục đích:** người được mời quyết định.
- **Phủ:** AC-CD-45.8.
- **Màn gọi và luồng:** Thông báo; báo "Bạn đã vào chuyến <tên>" hoặc "Đã từ chối lời mời của <tên>".
- **Auth:** Bearer; đúng người được mời.
- **Header:** `Authorization`; `accept` cần `Idempotency-Key`.
- **Request:** không có thân.
- **Response `200`:** `accept` ⇒ `{ "tripId": "…", "role": "editor" }` (chuyến vào danh sách của người đó). `decline` ⇒ `{ "id": "…", "status": "declined" }`.
- **Quy tắc nghiệp vụ:** lời mời đã hết hạn: `410 TRIP_INVITATION_EXPIRED`. Lời mời đã xử lý: `409 TRIP_INVITATION_NOT_PENDING`.
- **Lỗi:** `TRIP_INVITATION_NOT_FOUND` 404 · `TRIP_INVITATION_EXPIRED` 410 · `TRIP_INVITATION_NOT_PENDING` 409 · `TRIP_MEMBER_LIMIT_REACHED` 422 · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** `accept` gọi lại với cùng key ⇒ cùng kết quả; `decline` gọi lại ⇒ `200` cùng dữ liệu.
- **Dữ liệu và quyền riêng tư:** không có.
- **Khác GĐ1:** **endpoint mới**.

### 2.8 `POST /api/app/v1/trip/trips/{tripId}/join-requests/{requestId}/decision` — duyệt người xin vào

- **Mục đích:** Chủ chuyến đồng ý hoặc từ chối người có mã xin vào.
- **Phủ:** AC-CD-45.4 · R-07.3.
- **Màn gọi và luồng:** RD-13 ở mục "Chờ duyệt".
- **Auth:** Bearer; chỉ `owner`.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:** body `{ "decision": "approve" | "reject", "role": "editor" | "viewer" }` (`role` chỉ khi `approve`, mặc định `editor`).
- **Response `200`:** `approve` ⇒ `Member`; `reject` ⇒ `{ "id": "…", "status": "rejected" }`.
- **Quy tắc nghiệp vụ:** từ chối không báo lý do cho người xin. Người xin nhận sự kiện `trip.join_request.decided`.
- **Lỗi:** `TRIP_JOIN_REQUEST_NOT_FOUND` 404 · `TRIP_JOIN_REQUEST_NOT_PENDING` 409 · `TRIP_NOT_OWNER` 403 · `TRIP_MEMBER_LIMIT_REACHED` 422 · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng key ⇒ cùng kết quả.
- **Dữ liệu và quyền riêng tư:** như §2.1.
- **Khác GĐ1:** **endpoint mới**.

### 2.9 `POST /api/app/v1/trip/trips/{tripId}/invitations/{invitationId}/decision` — duyệt lời mời của Người sửa

- **Mục đích:** Chủ chuyến duyệt lời mời do Người sửa gửi (R-07.2).
- **Phủ:** AC-CD-45.2.
- **Màn gọi và luồng:** RD-13 ở mục "Chờ duyệt".
- **Auth:** Bearer; chỉ `owner`.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:** body `{ "decision": "approve" | "reject" }`.
- **Response `200`:** `Invitation` với `status = pending` (đã duyệt, lời mời tới người được mời, hạn 7 ngày từ lúc duyệt) hoặc `status = rejected`.
- **Lỗi:** `TRIP_INVITATION_NOT_FOUND` 404 · `TRIP_INVITATION_NOT_PENDING` 409 · `TRIP_NOT_OWNER` 403 · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng key ⇒ cùng kết quả.
- **Dữ liệu và quyền riêng tư:** không có.
- **Khác GĐ1:** **endpoint mới**.

### 2.10 `PATCH /api/app/v1/trip/trips/{tripId}/members/{memberId}` — đổi vai trò

- **Mục đích:** Chủ chuyến đổi Người sửa thành Người xem hoặc ngược lại.
- **Phủ:** AC-CD-45.6 · R-07.4.
- **Màn gọi và luồng:** RD-13n, 13o.
- **Auth:** Bearer; chỉ `owner`.
- **Header:** `Authorization`. `Content-Type: application/merge-patch+json`.
- **Request:** body `{ "role": "editor" | "viewer" }`. Không đổi được vai trò của chính `owner` và không đổi được `named_only`.
- **Response `200`:** `Member` với vai trò mới; quyền mới có hiệu lực ngay (AC-CD-45.6).
- **Quy tắc nghiệp vụ:** hạ xuống `viewer` thì các thao tác ghi đang chờ trong hàng đợi của người đó bị từ chối `403 TRIP_NOT_EDITOR` khi gửi; app báo và bỏ khỏi hàng đợi. Nhật ký ghi thao tác đổi vai trò.
- **Lỗi:** `TRIP_MEMBER_NOT_FOUND` 404 · `TRIP_NOT_OWNER` 403 · `TRIP_MEMBER_ROLE_INVALID` 422 (đổi `owner` hoặc `named_only`) · `COMMON_VALIDATION_FAILED` 422.
- **Gọi lại và đồng thời:** cùng thân hai lần ⇒ `200` cùng kết quả.
- **Dữ liệu và quyền riêng tư:** không có.
- **Khác GĐ1:** **endpoint mới**.

### 2.11 `DELETE /api/app/v1/trip/trips/{tripId}/members/me` — rời chuyến

- **Mục đích:** thành viên tự rời chuyến.
- **Phủ:** AC-CD-41.3, 45.7 · R-07.7.
- **Màn gọi và luồng:** RD-13 (mục "Rời chuyến"), sau khi xác nhận.
- **Auth:** Bearer; `editor`, `viewer`. `owner` không rời được bằng endpoint này: phải chuyển quyền trước (§2.18), hoặc xoá chuyến nếu chỉ còn một mình (CQ-D08).
- **Response `200`:** `{ "tripId": "…", "leftAt": ISO UTC }`.
- **Quy tắc nghiệp vụ:** người rời mất quyền vào chuyến ngay. Khoản chi đã ghi giữ lại cho nhóm; tên người rời còn trong khoản chi để sổ chi không lệch (AC-CD-45.7). Bình chọn đang mở: phiếu đã bầu vẫn tính. Người rời có thể xin vào lại bằng mã.
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `TRIP_OWNER_CANNOT_LEAVE` 422 (Chủ chuyến gọi endpoint này. Còn thành viên có tài khoản khác: app dẫn tới chuyển quyền §2.18. Không còn ai: app dẫn tới xoá chuyến, [trip-manage.md](trip-manage.md) §2.3. Người chỉ có tên không tính là thành viên). Sang chốt 17/12/2026 (CQ-D08).
- **Gọi lại và đồng thời:** gọi lại ⇒ `404 TRIP_NOT_FOUND`; app coi là đã rời.
- **Dữ liệu và quyền riêng tư:** không có.
- **Khác GĐ1:** **endpoint mới**.
- **Đã chốt 17/12/2026:** CQ-D08.

### 2.12 `DELETE /api/app/v1/trip/trips/{tripId}/members/{memberId}` — bỏ một người khỏi chuyến

- **Mục đích:** Chủ chuyến bỏ một thành viên, hoặc xoá một người chỉ có tên.
- **Phủ:** AC-CD-45.7.
- **Màn gọi và luồng:** RD-13, nhấn giữ một thành viên rồi xác nhận.
- **Auth:** Bearer; chỉ `owner`.
- **Response `200`:** `{ "id": "<memberId>", "removedAt": ISO UTC }`.
- **Quy tắc nghiệp vụ:** như §2.11. Người chỉ có tên đã có khoản chi hoặc phần chia: tên giữ trong khoản chi cũ, nhưng không chọn được cho khoản mới. Người bị bỏ nhận sự kiện `trip.member.removed`.
- **Lỗi:** `TRIP_MEMBER_NOT_FOUND` 404 · `TRIP_NOT_OWNER` 403 · `TRIP_MEMBER_ROLE_INVALID` 422 (bỏ chính `owner`).
- **Gọi lại và đồng thời:** gọi lại ⇒ `404 TRIP_MEMBER_NOT_FOUND`; app coi là đã bỏ.
- **Dữ liệu và quyền riêng tư:** không có.
- **Khác GĐ1:** **endpoint mới**.

### 2.13 `GET /api/app/v1/trip/trips/{tripId}/polls` — danh sách bình chọn

- **Mục đích:** hiện bình chọn đang mở và đã đóng của chuyến.
- **Phủ:** AC-CD-46.1 → 46.4.
- **Màn gọi và luồng:** RD-13e.
- **Auth:** Bearer; `owner`, `editor`, `viewer`.
- **Request:** query `status` (`open` · `closed`, tuỳ chọn), `limit`, `offset`.
- **Response `200`:** danh sách `Poll` (§3.4) kèm `pagination`.

```json
{ "success": true, "data": [
  { "id": "01900000-0000-7000-8000-0000000d3001", "kind": "meal", "date": "2027-01-11", "mealSlot": "dinner", "status": "open",
    "options": [
      { "id": "01900000-0000-7000-8000-0000000d3101", "place": { "placeId": "01900000-0000-7000-8000-0000000a2001", "name": "Quán A", "origin": "catalog" }, "voteCount": 2 },
      { "id": "01900000-0000-7000-8000-0000000d3102", "place": { "placeId": "01900000-0000-7000-8000-0000000a2002", "name": "Quán B", "origin": "catalog" }, "voteCount": 1 } ],
    "myVoteOptionId": "01900000-0000-7000-8000-0000000d3101", "winnerOptionId": null, "needsOwnerTieBreak": false,
    "createdBy": { "accountId": "01900000-0000-7000-8000-000000000a02", "displayName": "Minh" }, "createdAt": "2027-01-07T03:00:00Z", "closedAt": null }
], "pagination": { "limit": 20, "offset": 0, "total": 1 } }
```

- **Quy tắc nghiệp vụ:** `voteCount` hiện cho mọi thành viên; **ai bầu gì** chỉ Chủ chuyến thấy (Sang chốt 17/12/2026, CQ-D09). Bình chọn đã đóng có `winnerOptionId`.
- **Lỗi:** `TRIP_NOT_FOUND` 404.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** phiếu bầu theo người là PII nhẹ, không ghi log.
- **Khác GĐ1:** **endpoint mới**.

### 2.14 `POST /api/app/v1/trip/trips/{tripId}/polls` — tạo bình chọn

- **Mục đích:** đưa 2 đến 5 nơi lên để cả nhóm chọn.
- **Phủ:** AC-CD-46.1 · R-07.5.
- **Màn gọi và luồng:** RD-13f; nơi chọn từ [itinerary.md](itinerary.md) §2.2.
- **Auth:** Bearer; `owner`, `editor`.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `kind` | enum | ✔ | `place` · `meal` | thường | Chọn nơi chung, hoặc chọn nơi cho một bữa |
| body | `date` | `YYYY-MM-DD` | ✔ nếu `meal` | Trong ngày của chuyến | thường | Ngày của bữa |
| body | `mealSlot` | enum | ✔ nếu `meal` | `breakfast` · `lunch` · `dinner` | thường | Bữa nào |
| body | `placeIds` | UUIDv7[] | ✔ | 2–5 nơi, không trùng | thường | Các lựa chọn |

```json
{ "kind": "meal", "date": "2027-01-11", "mealSlot": "dinner",
  "placeIds": [ "01900000-0000-7000-8000-0000000a2001", "01900000-0000-7000-8000-0000000a2002" ] }
```

- **Response `201`:** `Poll`, `status = open`.
- **Quy tắc nghiệp vụ:**
  1. Quá 5 nơi: `422 TRIP_POLL_TOO_MANY_OPTIONS`, app báo "Chọn nhiều nhất 5 nơi". Nơi đã có trong bình chọn: `422 TRIP_POLL_OPTION_DUPLICATED`, app báo "Nơi này đã có trong bình chọn" (AC-CD-46.1).
  2. `kind = meal` mà ngày đó chưa có hoạt động bữa tương ứng: vẫn tạo được; khi đóng, nơi thắng được thêm vào đúng bữa đó (§2.16).
  3. Mỗi chuyến tối đa 10 bình chọn đang mở `[Sang chốt 17/12/2026 — CQ-D09]`.
- **Lỗi:** `TRIP_POLL_TOO_MANY_OPTIONS` 422 · `TRIP_POLL_OPTION_DUPLICATED` 422 · `TRIP_POLL_INVALID` 422 (fieldError tại `kind`, `date`, `mealSlot`, `placeIds`) · `TRIP_NOT_EDITOR` 403 · `PLACE_NOT_FOUND` 404 · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng bình chọn.
- **Dữ liệu và quyền riêng tư:** không có dữ liệu cá nhân ngoài người tạo.
- **Khác GĐ1:** **endpoint mới**.
- **Đã chốt 17/12/2026:** CQ-D09.

### 2.15 `PUT /api/app/v1/trip/trips/{tripId}/polls/{pollId}/vote` — bầu hoặc đổi phiếu

- **Mục đích:** mỗi người một phiếu, đổi được tới khi Chủ chuyến đóng.
- **Phủ:** AC-CD-46.2 · R-07.5.
- **Màn gọi và luồng:** RD-13g.
- **Auth:** Bearer; `owner`, `editor`, `viewer`.
- **Header:** `Authorization`. `PUT` đặt trạng thái nên không cần `Idempotency-Key`.
- **Request:** body `{ "optionId": "…" }` (✔).
- **Response `200`:** `Poll` sau khi bầu.
- **Quy tắc nghiệp vụ:** bầu lại là thay phiếu cũ; không có thao tác "bỏ phiếu" `[Sang chốt 17/12/2026 — CQ-D09]`. Bình chọn đã đóng: `409 TRIP_POLL_CLOSED`.
- **Lỗi:** `TRIP_POLL_NOT_FOUND` 404 · `TRIP_POLL_OPTION_NOT_FOUND` 404 · `TRIP_POLL_CLOSED` 409.
- **Gọi lại và đồng thời:** `PUT` cùng nội dung hai lần ⇒ cùng kết quả.
- **Dữ liệu và quyền riêng tư:** như §2.13.
- **Khác GĐ1:** **endpoint mới**.

### 2.16 `POST /api/app/v1/trip/trips/{tripId}/polls/{pollId}/close` — đóng bình chọn, đưa nơi thắng vào lịch

- **Mục đích:** Chủ chuyến đóng bình chọn; nơi thắng vào lịch.
- **Phủ:** AC-CD-46.3, 46.4 · R-07.5.
- **Màn gọi và luồng:** RD-13g, 13h; thanh báo "Bữa tối ngày N: <tên>" với `kind = meal`.
- **Auth:** Bearer; chỉ `owner`.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:** body `{ "winnerOptionId": "…" }`, **bắt buộc khi hoà** và bị bỏ qua khi có nơi nhiều phiếu nhất.
- **Response `200`:** `{ "poll": Poll, "result": ItineraryResult | null }`. `result` có khi nơi thắng đã được áp dụng vào lịch (cùng shape [itinerary.md](itinerary.md) §3.1).
- **Quy tắc nghiệp vụ:**
  1. Hoà mà không gửi `winnerOptionId`: `409 TRIP_POLL_TIE` kèm `details.tiedOptionIds`; app cho Chủ chuyến chọn (AC-CD-46.3, RD-13f).
  2. `kind = meal`: nơi thắng thay đúng bữa đó của ngày đó (R-07.5, AC-CD-46.4); chưa có hoạt động bữa đó thì thêm mới theo giờ bữa mặc định. Lịch tăng `version`.
  3. `kind = place`: nơi thắng vào mục "gợi ý chưa xếp giờ" của lịch, để người dùng xếp giờ sau, không tự đổi lịch (BR-01; [itinerary.md](itinerary.md) §2.7; Sang chốt 17/12/2026, CQ-D09).
  4. Chuyến chưa có lịch trình: `kind = place` chỉ đóng và ghi `winnerOptionId`, `result = null`.
  5. Mọi thay đổi vào lịch ghi nhật ký (§2.17).
- **Lỗi:** `TRIP_POLL_NOT_FOUND` 404 · `TRIP_POLL_CLOSED` 409 · `TRIP_POLL_TIE` 409 · `TRIP_NOT_OWNER` 403 · `ITINERARY_VERSION_CONFLICT` 409 · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng key ⇒ cùng kết quả. Hai thiết bị cùng đóng: một bên thắng, bên kia `409 TRIP_POLL_CLOSED`.
- **Dữ liệu và quyền riêng tư:** không có.
- **Khác GĐ1:** **endpoint mới**.

### 2.17 `GET /api/app/v1/trip/trips/{tripId}/activity-log` — nhật ký thay đổi

- **Mục đích:** hiện tab Hoạt động: việc người khác thêm hoặc sửa trong chuyến.
- **Phủ:** AC-CD-47.1 → 47.4 · R-07.6 · NFR-14.
- **Màn gọi và luồng:** RD-13i khi mở tab Hoạt động; rỗng thì hiện "Chưa có hoạt động" và "Những gì người khác thêm hoặc sửa trong chuyến sẽ hiện ở đây."
- **Auth:** Bearer; `owner`, `editor`, `viewer`.
- **Request:** query `limit` (1–50, mặc định 30), `before` (UUIDv7 của dòng, để lấy dòng cũ hơn), `actor` (`others` · `all`, mặc định `others`).
- **Response `200`:** danh sách `ChangeLogEntry` (§3.5) mới nhất trước, kèm `hasMore`.

```json
{ "success": true, "data": [
  { "id": "01900000-0000-7000-8000-0000000d4001", "at": "2027-01-10T05:12:00Z",
    "actor": { "accountId": "01900000-0000-7000-8000-000000000a02", "displayName": "Minh" },
    "action": "activity.updated", "targetType": "activity", "targetId": "01900000-0000-7000-8000-0000000a1004",
    "summary": "Minh dời Quán Bà Dưỡng sang 12:30",
    "before": { "startTime": "12:00" }, "after": { "startTime": "12:30" } }
], "hasMore": false }
```

- **Quy tắc nghiệp vụ:**
  1. `actor = others` bỏ dòng do chính người gọi làm, đúng nghĩa "việc người khác thêm hoặc sửa" (AC-CD-47.1).
  2. `summary` là câu tiếng Việt do Backend dựng theo ngôn ngữ `Accept-Language`; `before`, `after` chỉ có các field thật sự đổi (rút gọn, không chứa PII ngoài tên nơi).
  3. Xung đột (AC-CD-47.2) **không** nằm ở endpoint này: endpoint sửa trả `409 ITINERARY_ACTIVITY_VERSION_CONFLICT` kèm `currentActivity`, app báo trên lịch và cho chọn bản giữ ([itinerary.md](itinerary.md) §2.4). Người chọn giữ bản của mình thì gọi lại endpoint sửa với `version` mới; thao tác đó vào nhật ký như một thao tác thường.
  4. Sửa lúc mất mạng rồi có mạng: app gửi lại từng thao tác theo hàng đợi, giữ `version` lúc sửa và `Idempotency-Key`; xung đột xử lý như mục 3 (AC-CD-47.4, R-00.4).
  5. Nhật ký giữ tối thiểu 90 ngày `[Sang chốt 17/12/2026 — CQ-D10]`.
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `COMMON_VALIDATION_FAILED` 422.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** nhật ký gắn tên người làm; thành viên đã rời vẫn hiện tên trong dòng cũ; tài khoản đã xoá hiện "Người dùng đã xoá" (BR-04).
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có `trip_change_log` (TECH-ARCHITECTURE v0.3 §4.5).
- **Đã chốt 17/12/2026:** CQ-D10.

### 2.18 `POST /api/app/v1/trip/trips/{tripId}/ownership-transfer` — chuyển quyền Chủ chuyến

- **Mục đích:** Chủ chuyến giao quyền cho một thành viên khác, để rồi rời chuyến được (CQ-D08). Cũng dùng khi Chủ chuyến muốn nhường quyền mà vẫn ở lại.
- **Phủ:** R-07.7 (Chủ chuyến rời chuyến). PRD v0.8 chưa có yêu cầu chuyển quyền; endpoint này sinh ra từ quyết định CQ-D08 của Sang 17/12/2026, cần thêm vào PRD và vẽ màn.
- **Màn gọi và luồng:** **RD chưa có màn** chọn Chủ chuyến mới (rule 08: không dựng màn chưa có design page). Mở từ RD-13 mục "Rời chuyến" khi gặp `TRIP_OWNER_CANNOT_LEAVE`.
- **Auth:** Bearer; chỉ `owner`.
- **Header:** `Authorization`, `Idempotency-Key`. `Content-Type: application/json`.
- **Request:** body `{ "memberId": "<UUIDv7>" }`, bắt buộc. Phải là thành viên có tài khoản (`editor` hoặc `viewer`); không phải chính mình; không phải `named_only`.
- **Response `200`:** `{ "tripId": "…", "newOwner": Member, "previousOwner": Member }`. `previousOwner.role = "editor"`.
- **Quy tắc nghiệp vụ:**
  1. Đổi vai trò và đổi `Trip.ownerId` trong một giao dịch; `Trip.version` + 1. Quyền mới có hiệu lực ngay cho cả hai người.
  2. Người cũ thành Người sửa. Sau đó người cũ rời chuyến được bằng §2.11.
  3. Mã tham gia, lời mời đang chờ, bình chọn đang mở giữ nguyên; khoản chi đã ghi giữ nguyên người trả và người nợ.
  4. Nhật ký (§2.17) ghi "chuyển quyền Chủ chuyến" với tên hai người. Kênh thời gian thực phát `trip.changed` ([realtime.md](realtime.md)). Chưa có thông báo đẩy riêng cho người mới `[chờ xác nhận — CQ-D25]`.
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `TRIP_NOT_OWNER` 403 · `TRIP_MEMBER_NOT_FOUND` 404 · `TRIP_MEMBER_ROLE_INVALID` 422 (chính mình hoặc `named_only`) · `COMMON_VALIDATION_FAILED` 422.
- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng kết quả; hai Chủ chuyến chuyển quyền cùng lúc không thể xảy ra vì chỉ một `owner`; người gọi đã không còn là `owner` ⇒ `403 TRIP_NOT_OWNER`.
- **Dữ liệu và quyền riêng tư:** không có dữ liệu mới.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có thành viên, vai trò.
- **Câu hỏi mở:** CQ-D25.

## 3. Mô hình dữ liệu

### 3.1 `TripMembers` và `Member`

`TripMembers`: `{ members: Member[], invitations: Invitation[], joinRequests: JoinRequest[] }`.

| Field của `Member` | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | Mã thành viên trong chuyến, không phải mã tài khoản |
| `accountId` | UUIDv7 | ✔ | `named_only`, hoặc tài khoản đã xoá | thường | |
| `displayName` | string | — | | PII | Tài khoản đã xoá hiện "Người dùng đã xoá" |
| `role` | enum | — | | thường | `owner` · `editor` · `viewer` · `named_only` |
| `joinedAt` | ISO UTC | — | | thường | |

### 3.2 `Invitation`, `JoinRequest`

| Field | Kiểu | Null | Mô tả |
|---|---|---|---|
| `id` | UUIDv7 | — | |
| `invitee` (`Invitation`) | `{ displayName }` | — | Người được mời |
| `applicant` (`JoinRequest`) | `{ displayName }` | — | Người xin vào |
| `role` | enum | — | `editor` · `viewer` |
| `status` | enum | — | `Invitation`: `awaiting_owner_approval` · `pending` · `accepted` · `declined` · `rejected` · `expired`. `JoinRequest`: `pending` · `approved` · `rejected` |
| `expiresAt` | ISO UTC | ✔ | `Invitation` đang chờ duyệt chưa có hạn |
| `requestedAt` | ISO UTC | — | Chỉ có ở `JoinRequest` |

### 3.3 `MyInvitation`

`id`, `tripTitle` (string, PII), `inviterDisplayName` (string, PII), `role`, `expiresAt`. Không có field nào khác về chuyến.

### 3.4 `Poll`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | |
| `kind` | enum | — | | thường | `place` · `meal` |
| `date`, `mealSlot` | string | ✔ | `kind = place` | thường | |
| `status` | enum | — | | thường | `open` · `closed` |
| `options[]` | object[] | — | | thường | Mỗi lựa chọn: `id`, `place` (`placeId`, `name`, `origin`), `voteCount` |
| `myVoteOptionId` | UUIDv7 | ✔ | Chưa bầu | thường | |
| `winnerOptionId` | UUIDv7 | ✔ | Chưa đóng | thường | |
| `needsOwnerTieBreak` | boolean | — | | thường | Đang hoà, Chủ chuyến phải chọn |
| `createdBy` | `{accountId, displayName}` | — | | PII | |
| `createdAt`, `closedAt` | ISO UTC | ✔ (`closedAt`) | Chưa đóng | thường | |

### 3.5 `ChangeLogEntry`

| Field | Kiểu | Null | Phân loại | Mô tả |
|---|---|---|---|---|
| `id` | UUIDv7 | — | thường | |
| `at` | ISO UTC | — | thường | |
| `actor` | `{accountId, displayName}` | — | PII | |
| `action` | string | — | thường | Dạng `<đối tượng>.<việc>`, ví dụ `activity.updated`, `activity.added`, `day.removed`, `member.role_changed`, `poll.closed`. Giá trị lạ: app hiện `summary`, bỏ qua `action` |
| `targetType`, `targetId` | string, UUIDv7 | ✔ (`targetId`) | thường | Đối tượng; `null` nếu đã xoá |
| `summary` | string | — | PII | Một câu tiếng Việt |
| `before`, `after` | object | ✔ | PII | Chỉ field đổi |

### Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `Member.role` | `owner` Chủ chuyến · `editor` Người sửa · `viewer` Người xem · `named_only` người chỉ có tên | R-07.1, R-07.4 |
| `Invitation.status` | `awaiting_owner_approval` chờ Chủ chuyến duyệt · `pending` đã tới người được mời · `accepted` · `declined` · `rejected` Chủ chuyến từ chối · `expired` hết 7 ngày | R-07.2 |
| `Poll.kind` | `place` chọn nơi · `meal` chọn nơi cho một bữa | R-07.5 |
| `Poll.mealSlot` | `breakfast` · `lunch` · `dinner` | AC-CD-46.4 |

App gặp giá trị lạ: README §1.1.

### Vòng đời

| Từ | Sang | Do việc gì |
|---|---|---|
| Lời mời `awaiting_owner_approval` | `pending` · `rejected` | §2.9 |
| Lời mời `pending` | `accepted` · `declined` · `expired` | §2.7 · hết 7 ngày |
| Yêu cầu `pending` | `approved` · `rejected` | §2.8 |
| Bình chọn `open` | `closed` | §2.16 |
| Thành viên | Đã rời, đã bị bỏ | §2.11, §2.12 |

### Lỗi theo trường

Dùng khuôn `fieldErrors` của [trip.md](trip.md) §3.

### Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Thành viên, lời mời, yêu cầu | PII | Cơ sở dữ liệu Backend | Tới khi rời chuyến hoặc xoá chuyến; lời mời hết hạn dọn sau 30 ngày | Bị xoá khỏi chuyến; tên giữ ở khoản chi và nhật ký là "Người dùng đã xoá" (BR-04) |
| Mã tham gia | Nhạy cảm (khoá vào chuyến) | Cơ sở dữ liệu Backend | Tới khi đổi mã hoặc xoá chuyến | — |
| Phiếu bầu | PII nhẹ | Cơ sở dữ liệu Backend | Tới khi xoá chuyến | Phiếu giữ, người bầu thành "Người dùng đã xoá" |
| Nhật ký | PII | Cơ sở dữ liệu Backend | 90 ngày hoặc tới khi xoá chuyến `[Sang chốt 17/12/2026 — CQ-D10]` | Như trên |

## 4. Mã lỗi

Mã chung: README §1.3. `TRIP_NOT_FOUND`, `TRIP_NOT_OWNER`: [trip.md](trip.md) §4. `TRIP_NOT_EDITOR`, `ITINERARY_*`: [itinerary.md](itinerary.md) §4.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `TRIP_INVITEE_NOT_FOUND` | 404 | Không tìm thấy người này. Kiểm tra lại tên người dùng, hoặc mời bằng mã. | We couldn't find this person. | Hiện dưới ô (AC-CD-45.1) |
| `TRIP_MEMBER_ALREADY_EXISTS` | 409 | Người này đã trong chuyến. | This person is already in the trip. | Báo |
| `TRIP_MEMBER_NAME_DUPLICATE` | 409 | Đã có người tên này. | Someone with this name is already added. | Hiện dưới ô (AC-CD-45.5) |
| `TRIP_MEMBER_LIMIT_REACHED` | 422 | Chuyến này đã đủ người. | This trip is full. | Báo |
| `TRIP_MEMBER_NOT_FOUND` | 404 | Không tìm thấy thành viên này. | Member not found. | Tải lại §2.1 |
| `TRIP_MEMBER_ROLE_INVALID` | 422 | Không đổi được vai trò này. | This role can't be changed. | Báo |
| `TRIP_OWNER_CANNOT_LEAVE` | 422 | Chủ chuyến cần chuyển quyền cho người khác trước khi rời. Nếu không còn ai, hãy xoá chuyến. | The owner must transfer ownership before leaving. If nobody else is left, delete the trip. | Còn thành viên có tài khoản thì mở màn chọn Chủ chuyến mới (§2.18); không thì dẫn tới xoá chuyến |
| `TRIP_JOIN_CODE_INVALID` | 404 | Mã chưa đúng. | This code isn't valid. | Hiện dưới ô |
| `TRIP_JOIN_CODE_REVOKED` | 410 | Mã cũ không dùng được nữa. | This code no longer works. | Báo (AC-CD-45.3) |
| `TRIP_JOIN_REQUEST_NOT_FOUND` | 404 | Không tìm thấy yêu cầu. | Request not found. | Tải lại |
| `TRIP_JOIN_REQUEST_NOT_PENDING` | 409 | Yêu cầu này đã được xử lý. | This request was already handled. | Tải lại |
| `TRIP_INVITATION_NOT_FOUND` | 404 | Không tìm thấy lời mời. | Invitation not found. | Tải lại |
| `TRIP_INVITATION_NOT_PENDING` | 409 | Lời mời này đã được xử lý. | This invitation was already handled. | Tải lại |
| `TRIP_INVITATION_EXPIRED` | 410 | Lời mời đã hết hạn. | This invitation has expired. | Bỏ khỏi danh sách |
| `TRIP_POLL_NOT_FOUND` | 404 | Không tìm thấy bình chọn. | Poll not found. | Tải lại |
| `TRIP_POLL_OPTION_NOT_FOUND` | 404 | Không tìm thấy lựa chọn này. | Option not found. | Tải lại |
| `TRIP_POLL_TOO_MANY_OPTIONS` | 422 | Chọn nhiều nhất 5 nơi. | Choose at most 5 places. | Báo (AC-CD-46.1) |
| `TRIP_POLL_OPTION_DUPLICATED` | 422 | Nơi này đã có trong bình chọn. | This place is already in the poll. | Báo (AC-CD-46.1) |
| `TRIP_POLL_INVALID` | 422 (fieldError) | Bình chọn chưa hợp lệ. | Invalid poll. | Hiện dưới ô |
| `TRIP_POLL_CLOSED` | 409 | Bình chọn đã đóng. | This poll is closed. | Tải lại |
| `TRIP_POLL_TIE` | 409 | Đang hoà, bạn chọn một nơi nhé. | It's a tie. Pick one place. | Mở bước chọn khi hoà (RD-13f) |

## 5. Mock

Bearer `mock:user-a` (Chủ chuyến), `mock:editor` (Người sửa), `mock:viewer` (Người xem), `mock:pending` (người xin vào). Chuyến mẫu `…0b0001`: 1 Chủ chuyến, 1 Người sửa, 1 Người xem, 1 người chỉ có tên "Bà ngoại"; mã `K7M2-9QXA`.

| Đầu vào | Kết quả |
|---|---|
| `POST …/invitations` với `mock:user-a`, `username = ha.tran` | `201`, `status = pending` |
| Như trên với `mock:editor` | `201`, `status = awaiting_owner_approval` |
| `username = khong.co` | `404 TRIP_INVITEE_NOT_FOUND` |
| `POST /trip/join-requests` mã `K7M2-9QXA` | `201`, `ownerDisplayName = "Lan"` |
| Mã `OLD0-0000` | `410 TRIP_JOIN_CODE_REVOKED` |
| Mã `ZZZZ-ZZZZ` | `404 TRIP_JOIN_CODE_INVALID` |
| `POST …/members/named` tên "Bà ngoại" lần hai | `409 TRIP_MEMBER_NAME_DUPLICATE` |
| `PATCH …/members/{editorId}` `role = viewer` với `mock:user-a` | `200` |
| `PATCH` như trên với `mock:editor` | `403 TRIP_NOT_OWNER` |
| `DELETE …/members/me` với `mock:user-a` | `422 TRIP_OWNER_CANNOT_LEAVE` |
| `POST …/ownership-transfer` `memberId` = Người sửa, với `mock:user-a` | `200`, người đó thành `owner`, `mock:user-a` thành `editor` |
| `POST …/ownership-transfer` `memberId` là người chỉ có tên | `422 TRIP_MEMBER_ROLE_INVALID` |
| `POST …/ownership-transfer` với `mock:editor` | `403 TRIP_NOT_OWNER` |
| `POST …/polls` 6 nơi | `422 TRIP_POLL_TOO_MANY_OPTIONS` |
| `POST …/polls/{id}/close` khi hoà, không `winnerOptionId` | `409 TRIP_POLL_TIE` |
| `GET …/activity-log` khi chưa có thay đổi | `data = []`, `hasMore = false` |
| `GET …/members` với `mock:viewer` | `joinRequests = []` |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm D phần 2: thành viên, lời mời, mã tham gia, xin vào, người chỉ có tên, đổi vai trò, rời và bỏ khỏi chuyến, bình chọn, nhật ký thay đổi. Nguồn: PRD v0.8 FR-CD-45 đến 47. Chờ duyệt | Chưa. Toàn bộ endpoint mới, cần bảng `trip_member` và đổi cách kiểm quyền của mọi contract hiện có (itinerary, route, place) |
| v0.1-draft | 17/12/2026 | Sang chốt CQ-D08: Chủ chuyến phải chuyển quyền trước khi rời; thêm §2.18 `POST …/ownership-transfer`; sửa `TRIP_OWNER_CANNOT_LEAVE` | Chưa. Endpoint mới; chưa có màn RD |
| v0.1-draft | 17/12/2026 | Nhóm E: bỏ dấu `[phụ thuộc nhóm E]` ở §2.2, nối `username` tới profile.md, chặn tới safety.md, thông báo tới notification.md, chat tới chat.md | Chưa. Không đổi hành vi |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-D05 | Số thành viên tối đa mỗi chuyến | §1.2, §2.2 | **Đã chốt 17/12/2026: 10** (khác đề xuất 20) |
| CQ-D06 | Mã tham gia có hết hạn không | §2.3 | **Đã chốt 17/12/2026: hết hạn sau 7 ngày, tự đổi** (khác đề xuất không hết hạn) |
| CQ-D07 | Người chỉ có tên về sau có tài khoản thì gộp thế nào | §2.5 | **Đã chốt 17/12/2026 như bản nháp:** Chưa làm, không gộp |
| CQ-D08 | Chủ chuyến muốn rời khi còn thành viên khác | §2.11, §2.18 | **Đã chốt 17/12/2026: phải chuyển quyền trước (§2.18); chỉ còn một mình thì xoá chuyến.** Khác bản nháp đầu (chỉ cho xoá chuyến). RD chưa có màn chọn Chủ chuyến mới |
| CQ-D09 | Ai thấy phiếu bầu theo người; giới hạn số bình chọn mở; bỏ phiếu được không; nơi thắng của bình chọn nơi chung đi vào đâu | §2.13 → §2.16 | **Đã chốt 17/12/2026 (Sang):** chỉ Chủ chuyến thấy ai bầu gì; nơi thắng vào "gợi ý chưa xếp giờ". **Còn tạm:** tối đa 10 bình chọn mở; không bỏ phiếu, chỉ đổi |
| CQ-D10 | Nhật ký giữ bao lâu | §2.17 | **Đã chốt 17/12/2026 như bản nháp:** 90 ngày |
| OQ-12 | Giới hạn tần suất đoán mã | §2.4 | Mở, tạm theo mức chung |
| CQ-D25 | Có thông báo đẩy cho người mới nhận quyền Chủ chuyến không | §2.18 | Không; chỉ nhật ký và `trip.changed` |
