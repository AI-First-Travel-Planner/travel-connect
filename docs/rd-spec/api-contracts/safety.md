---
version: v0.1-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-KP-71 · R-12.1, R-12.2 · AC-QT-80.4, 80.5
calls_ai: no
---
# safety.md — Ẩn, chặn, báo cáo (nhóm E, phần 6)

> Contract giữa app Android và Backend cho **an toàn cộng đồng**: ẩn một bài, ẩn mọi bài của một người, chặn và bỏ chặn, danh sách người đã chặn (ở Quyền riêng tư), báo cáo người, bài, bình luận, tin nhắn. Màn: RD-08g, 08i đến 08l, RD-60g, RD-47e, 47f, M03.
> Việc **xử lý** báo cáo (hàng chờ AD-02, khoá tài khoản) là của web quản trị, ngoài app. Người dùng chỉ **gửi** và **nhận kết quả** qua thông báo ([notification.md](notification.md) §1.4). Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Contract này không gọi AI.**

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-KP-71 | Ẩn, chặn, báo cáo | Ẩn bài, bỏ ẩn (§2.1); ẩn người, bỏ ẩn (§2.2); chặn (§2.3); bỏ chặn (§2.4); danh sách chặn (§2.5); báo cáo (§2.6) | Thanh "Đã ẩn bài này" kèm Hoàn tác; bảng chọn lý do (M03); thanh báo kết quả |

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** domain `safety` (`/api/app/v1/safety/…`). Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2.
- **Ẩn** là quyền riêng của người ẩn: chỉ **mình** không thấy nữa; người kia không biết. **Chặn** là hai chiều (R-12.1).
- **Chặn nhau (R-12.1, AC-KP-71.1)**: hai người không thấy bài, trang, bình luận, tin nhắn, kết quả tìm kiếm của nhau; không theo dõi, không nhắn, không mời vào chuyến. Mọi endpoint của nhóm E coi người kia là **không tồn tại**: `404 *_NOT_FOUND`; Backend **không bao giờ** nói là do chặn. Người bị chặn **không được báo**.
- **Chặn gỡ theo dõi hai chiều** (AC-KP-69.2); bỏ chặn **không** tự theo dõi lại.
- **Chặn không đổi thành viên chuyến.** Hai người đã cùng một chuyến vẫn cùng chuyến (Backend không tự đuổi ai); trong nhóm chuyến, tin của người đã chặn bị ẩn nội dung ở phía người chặn ([chat.md](chat.md) §3). Chuyến mới: không mời được nhau ([collab.md](collab.md) §2.2 trả `TRIP_INVITEE_NOT_FOUND`) `[Sang chốt 17/12/2026 — CQ-E16]`.
- **Báo cáo là ẩn danh với người bị báo** (R-12.2, AC-QT-80.4 ở web quản trị): người bị báo không biết ai báo. Quản trị thấy **người báo** để gửi kết quả nhưng người bị báo thì không.
- **Báo cáo tin nhắn chỉ lộ đúng tin đó** (AC-KP-71.3, R-12.2): Backend chụp lại **một tin** khi nhận báo cáo; quản trị không đọc được phần còn lại của cuộc trò chuyện.
- **Kết quả báo cáo:** khi quản trị xử lý xong, **mọi người báo** nhận một thông báo kết quả (AC-KP-71.4); người đăng bị ẩn nhận "vi phạm quy tắc cộng đồng", không ghi lý do cụ thể (AC-QT-80.5). Cả hai qua [notification.md](notification.md) §1.4.

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Ẩn bài | Bài đó không hiện cho mình nữa |
| Ẩn người | Mọi bài của người đó không hiện cho mình nữa; vẫn xem được trang, vẫn nhắn được |
| Chặn | Hai chiều, như §1.2 |
| Báo cáo | Gửi lên quản trị một nội dung hoặc người, kèm lý do |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Ẩn bài | Bảng tin, bài | §2.1; Hoàn tác = bỏ ẩn |
| Ẩn người | Bài, trang người | §2.2 |
| Chặn | RD-08g | Hỏi xác nhận → §2.3 |
| Bỏ chặn | RD-47e, 47f | §2.5 → §2.4 |
| Báo cáo | RD-08i đến 08l, 60g, M03 | Chọn lý do → §2.6 |

## 2. Endpoint

### 2.1 `PUT`, `DELETE /api/app/v1/safety/hidden-posts/{postId}` — ẩn, bỏ ẩn một bài

- **Mục đích:** ẩn một bài khỏi bảng tin và trang của người khác với riêng mình; bỏ ẩn để hoàn tác.
- **Phủ:** FR-KP-71 (ẩn bài) · R-12.1.
- **Màn gọi và luồng:** thẻ bài ở Khám phá; app hiện thanh "Đã ẩn bài này" kèm Hoàn tác.
- **Auth:** Bearer.
- **Response `200`:** `{ "postId": "…", "hidden": true }` (bỏ ẩn: `false`).
- **Quy tắc nghiệp vụ:** PUT hai lần, DELETE hai lần đều `200` (idempotent). Ẩn bài của chính mình: `422 SAFETY_SELF_TARGET`. Bài không còn hiện hoặc của người đã chặn nhau: `404 FEED_POST_NOT_FOUND`. Ẩn không đổi gì với người khác, không báo cho tác giả. Bài ẩn không hiện ở bảng tin, trang tác giả, tìm kiếm, bản đồ khám phá của mình; vẫn mở được nếu có đường dẫn trực tiếp hợp lệ `[Sang chốt 17/12/2026 — CQ-E16]`.
- **Lỗi:** `FEED_POST_NOT_FOUND` 404 · `SAFETY_SELF_TARGET` 422.
- **Dữ liệu và quyền riêng tư:** cặp (người ẩn, bài) là dữ liệu riêng; không lộ cho tác giả.
- **Khác GĐ1:** **endpoint mới**.

### 2.2 `PUT`, `DELETE /api/app/v1/safety/hidden-authors/{accountId}` — ẩn, bỏ ẩn mọi bài của một người

- **Phủ:** FR-KP-71 (ẩn mọi bài của một người). **Màn:** RD-08, thẻ bài.
- **Auth:** Bearer.
- **Response `200`:** `{ "accountId": "…", "hidden": true }`.
- **Quy tắc nghiệp vụ:** chỉ ẩn **bài** (check-in, chuyến chia sẻ) của người đó khỏi mọi danh sách của mình; vẫn xem trang, vẫn theo dõi, nhắn, mời. Idempotent. Chính mình: `422 SAFETY_SELF_TARGET`. Người đã chặn nhau hoặc không có: `404 PROFILE_NOT_FOUND`.
- **Lỗi:** `PROFILE_NOT_FOUND` 404 · `SAFETY_SELF_TARGET` 422.
- **Khác GĐ1:** **endpoint mới**.

### 2.3 `PUT /api/app/v1/safety/blocks/{accountId}` — chặn

- **Phủ:** AC-KP-71.1, AC-KP-69.2 · R-12.1.
- **Màn gọi và luồng:** RD-08g, sau bước hỏi xác nhận; app báo "Đã chặn <tên>".
- **Auth:** Bearer.
- **Response `200`:** `{ "block": BlockedPerson }` (§3.1).
- **Quy tắc nghiệp vụ:**
  1. Hiệu lực ngay, hai chiều (§1.2). Cùng giao dịch: bỏ theo dõi **cả hai chiều**; huỷ lời mời và yêu cầu vào chuyến đang chờ giữa hai người; hết lời mời nhắn tin đang mở.
  2. Chặn lại người đã chặn: `200`, không đổi (idempotent).
  3. Chặn chính mình: `422 SAFETY_SELF_TARGET`.
  4. Chặn không **xoá** bài hay bình luận đã đăng của ai; chúng chỉ ẩn với nhau.
  5. Thành viên chuyến chung: xem §1.2.
  6. Người bị chặn **không** nhận thông báo, không biết.
- **Lỗi:** `PROFILE_NOT_FOUND` 404 (tài khoản không có) · `SAFETY_SELF_TARGET` 422 · `SAFETY_BLOCK_LIMIT_REACHED` 422 (quá 500 người `[Sang chốt 17/12/2026 — CQ-E16]`).
- **Gọi lại và đồng thời:** idempotent theo cặp.
- **Dữ liệu và quyền riêng tư:** danh sách chặn là dữ liệu riêng; không lộ ra người bị chặn dù gián tiếp (không có field "bị ai chặn").
- **Khác GĐ1:** **endpoint mới**.

### 2.4 `DELETE /api/app/v1/safety/blocks/{accountId}` — bỏ chặn

- **Phủ:** AC-KP-71.2, AC-KP-69.2. **Màn:** RD-47e, 47f; app báo "Đã bỏ chặn <tên>". **Auth:** Bearer.
- **Response `200`:** `{ "accountId": "…", "blocked": false }`.
- **Quy tắc nghiệp vụ:** chỉ gỡ chặn **của mình**; nếu người kia **cũng** chặn mình thì hai người vẫn không thấy nhau (hai khối chặn độc lập). **Không** tự theo dõi lại. Chưa chặn: `200`.
- **Lỗi:** `PROFILE_NOT_FOUND` 404 chỉ khi tài khoản đã xoá (khi đó dòng biến khỏi danh sách).

### 2.5 `GET /api/app/v1/safety/blocks` — danh sách người đã chặn

- **Phủ:** AC-KP-71.2. **Màn:** RD-47e (Quyền riêng tư). **Auth:** Bearer.
- **Request:** query `limit` (1–50, mặc định 30), `cursor`.
- **Response `200`:** `BlockedPerson[]` (§3.1), mới chặn trước, `page`.

```json
{ "success": true, "data": [
  { "author": { "accountId": "01900000-0000-7000-8000-000000000a09", "username": "review.sieu.re", "displayName": "Review siêu rẻ", "avatar": null }, "blockedAt": "2027-01-08T09:00:00Z" } ],
  "page": { "nextCursor": null, "hasMore": false } }
```

- **Quy tắc nghiệp vụ:** người đã xoá tài khoản biến khỏi danh sách. Chỉ danh sách **mình đã chặn**, không có "ai chặn mình".
- **Khác GĐ1:** **endpoint mới**.

### 2.6 `POST /api/app/v1/safety/reports` — báo cáo

- **Mục đích:** báo cáo một người, bài, bình luận hoặc tin nhắn lên quản trị.
- **Phủ:** AC-KP-71.3, 71.4 · R-12.2.
- **Màn gọi và luồng:** RD-08i đến 08l (người, bài, bình luận, tin nhắn), RD-60g; M03 chọn lý do; app báo "Đã gửi báo cáo".
- **Auth:** Bearer. **Header:** `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `targetKind` | enum | ✔ | `account` · `post` · `comment` · `message` | thường | |
| body | `targetId` | UUIDv7 | ✔ | Mã đối tượng; với `message`, mã tin ([chat.md](chat.md) §3) | thường | |
| body | `reason` | enum | ✔ | `impersonation` · `offensive` · `spam` · `wrong_place_info` · `other` | thường | Lý do ở M03 |
| body | `note` | string \| null | — | ≤ 300 ký tự | PII | Bắt buộc khi `reason = other` `[Sang chốt 17/12/2026 — CQ-E16]` |

```json
{ "targetKind": "post", "targetId": "01900000-0000-7000-8000-0000000d1001", "reason": "spam", "note": null }
```

- **Response `201`:** `{ "reportId": "…", "createdAt": "…" }`. Nếu người này **đã báo đúng đối tượng** và báo cáo còn mở: `200` với `reportId` cũ (không tạo thêm; app vẫn báo "Đã gửi báo cáo").
- **Quy tắc nghiệp vụ:**
  1. Nhiều người báo cùng một nội dung được **gộp một dòng** ở hàng chờ quản trị (AC-QT-80.1); mỗi người vẫn có báo cáo riêng để nhận kết quả.
  2. `message`: Backend lưu **bản chụp một tin** (chữ, ảnh, người gửi, giờ) tại thời điểm báo; người gửi thu hồi sau đó không xoá bản chụp (R-12.2). Người báo phải đang là thành viên của cuộc trò chuyện chứa tin; không thì `404 CHAT_MESSAGE_NOT_FOUND`.
  3. Báo cáo bài, bình luận của người đã chặn nhau: `404` (như không tồn tại). Báo chính mình: `422 SAFETY_SELF_TARGET`.
  4. Báo xong **không tự ẩn** nội dung; muốn thì người dùng ẩn hoặc chặn riêng (§2.1, §2.3). App có thể đề nghị ngay sau khi báo.
  5. Hạn mức: tối đa 20 báo cáo mỗi ngày mỗi tài khoản `[Sang chốt 17/12/2026 — CQ-E16]`.
  6. Người bị báo **không** nhận gì cho tới khi quản trị ẩn nội dung hoặc khoá (§1.2); khi đó thông báo không nêu người báo.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `SAFETY_TARGET_NOT_FOUND` | 404 | Đối tượng không còn hoặc không thấy được | Báo "Nội dung này không còn" |
| `FEED_POST_NOT_FOUND`, `FEED_COMMENT_NOT_FOUND`, `PROFILE_NOT_FOUND`, `CHAT_MESSAGE_NOT_FOUND` | 404 | Theo `targetKind` | Như trên |
| `SAFETY_SELF_TARGET` | 422 | Báo chính mình | Ẩn nút |
| `SAFETY_REPORT_INVALID` | 422 | `reason` sai, thiếu `note` khi `other`. `fieldErrors` | Hiện tại ô |
| `SAFETY_REPORT_LIMIT_EXCEEDED` | 429 | Quá hạn mức ngày. `details.resetsAt` | Báo giờ gửi lại |
| `COMMON_IDEMPOTENCY_*` | | | |

- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng báo cáo; báo trùng đối tượng ⇒ `200` như trên.
- **Dữ liệu và quyền riêng tư:** `note` và bản chụp tin là PII; không ghi log. Quản trị chỉ thấy bản chụp đúng tin và `note`. Danh tính người báo không trả cho người bị báo ở bất kỳ endpoint nào.
- **Khác GĐ1:** **endpoint mới**; liên quan hàng AD-02 (web quản trị, ngoài file này). Cần CR.
- **Đã chốt 17/12/2026:** CQ-E16.

## 3. Mô hình dữ liệu

### 3.1 `BlockedPerson`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `author` | `AuthorRef` | — | | PII | [profile.md](profile.md) §3.1 |
| `blockedAt` | ISO UTC | — | | thường | |

### 3.2 Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `Report.targetKind` | `account` người · `post` bài · `comment` bình luận · `message` tin nhắn | AC-KP-71.3 |
| `Report.reason` | `impersonation` giả làm người khác · `offensive` nội dung xúc phạm hoặc phản cảm · `spam` quảng cáo, làm phiền · `wrong_place_info` thông tin sai về địa điểm · `other` khác | M03, `man-08.js` |

Lý do `wrong_place_info` chỉ dùng cho `post`, `comment`; `impersonation` chỉ cho `account`; chọn sai loại thì `422 SAFETY_REPORT_INVALID`. App gặp giá trị lạ: README §1.1.

### 3.3 Lỗi theo trường

Khuôn `fieldErrors` của [trip.md](trip.md) §3. Trường §2.6: `targetKind`, `targetId`, `reason`, `note`.

### 3.4 Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Ẩn bài, ẩn người | thường | Cơ sở dữ liệu Backend | Tới khi bỏ ẩn | Xoá |
| Chặn | thường | Cơ sở dữ liệu Backend | Tới khi bỏ chặn | Xoá cả hai chiều (người kia hết bị chặn bởi tài khoản đã xoá) |
| Báo cáo và bản chụp tin | PII | Cơ sở dữ liệu Backend (chỉ quản trị đọc) | 12 tháng sau khi xử lý `[Sang chốt 17/12/2026 — CQ-E16]` | Giữ tới hết hạn vì lý do an toàn; mất liên kết với người báo |

## 4. Mã lỗi

Mã chung: README §1.3. `FEED_*`: [feed.md](feed.md) §4. `PROFILE_NOT_FOUND`: [profile.md](profile.md) §4. `CHAT_MESSAGE_NOT_FOUND`: [chat.md](chat.md) §4.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `SAFETY_TARGET_NOT_FOUND` | 404 | Nội dung này không còn nữa. | This content is no longer available. | Đóng bảng báo cáo |
| `SAFETY_SELF_TARGET` | 422 | Bạn không thể làm điều này với chính mình. | You can't do this to yourself. | Ẩn nút |
| `SAFETY_REPORT_INVALID` | 422 | Báo cáo chưa hợp lệ. Bạn chọn lại lý do nhé. | The report isn't valid. | Hiện tại ô |
| `SAFETY_REPORT_LIMIT_EXCEEDED` | 429 | Hôm nay bạn đã gửi nhiều báo cáo. Mai gửi tiếp nhé. | Daily report limit reached. | Báo giờ gửi lại |
| `SAFETY_BLOCK_LIMIT_REACHED` | 422 | Danh sách chặn đã đầy. Bạn bỏ chặn bớt rồi thử lại. | Your block list is full. | Mở danh sách chặn |

## 5. Mock

Bearer `mock:user-a`. Người dùng mock: `mock:user-b` (`ha.tran`), `mock:user-c`.

| Đầu vào | Kết quả |
|---|---|
| §2.1 PUT bài của user-b, rồi bảng tin | Bài biến khỏi bảng tin; DELETE → hiện lại |
| §2.3 chặn user-b | `200`; user-b hết trong theo dõi hai chiều; §2.5 có user-b |
| Sau §2.3: profile.md §2.7 user-b | `404 PROFILE_NOT_FOUND` |
| §2.3 lần hai | `200` |
| §2.3 chính mình | `422 SAFETY_SELF_TARGET` |
| §2.4 | `200`, user-b hết trong §2.5, không tự theo dõi lại |
| §2.6 `spam` bài user-b | `201`; lần hai cùng bài: `200` cùng `reportId` |
| §2.6 `message` không thuộc cuộc trò chuyện của mình | `404 CHAT_MESSAGE_NOT_FOUND` |
| §2.6 `reason = other`, `note = null` | `422 SAFETY_REPORT_INVALID` |
| Mock quản trị xử lý (5 giây sau §2.6) | Thông báo `safety.report.resolved` đến người báo |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm E phần 6: ẩn bài, ẩn người, chặn, bỏ chặn, danh sách chặn, báo cáo. Nguồn: PRD v0.8 FR-KP-71. Chờ duyệt | Chưa. Endpoint mới; cần CR (hàng AD-02, khoá tài khoản ở web quản trị) |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-E16 | Chặn trong chuyến chung (không đuổi, ẩn tin trong nhóm); bài ẩn mở được bằng đường dẫn; tối đa 500 người chặn, 20 báo cáo mỗi ngày; `note` bắt buộc khi `other`; giữ báo cáo 12 tháng | §1.2, §2.1, §2.3, §2.6 | **Đã chốt 17/12/2026:** Như ghi |
