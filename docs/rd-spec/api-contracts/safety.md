---
version: v0.2-draft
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

- **Đường dẫn:** theo staging, nằm ở domain `community` (`/api/app/v1/community/…`), khớp `community-api.md` v0.1.3 §2.3, §2.4 đã ký. Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2. Danh sách: `limit`, `offset`, `pagination` (README §1.5).
- **Mã lỗi:** theo staging, dùng `COMMUNITY_*` (§4). Mã `SAFETY_*` của bản trước chỉ còn cho phần `[chưa có trên staging]`.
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

### 2.1 `PUT`, `DELETE /api/app/v1/community/hidden-posts/{postId}` — ẩn, bỏ ẩn một bài

- **Mục đích:** ẩn một bài khỏi bảng tin và trang của người khác với riêng mình; bỏ ẩn để hoàn tác.
- **Phủ:** FR-KP-71 (ẩn bài) · R-12.1 · AC-KP-61.3.
- **Màn gọi và luồng:** thẻ bài ở Khám phá; app hiện thanh "Đã ẩn bài này" kèm Hoàn tác.
- **Auth:** Bearer.
- **Response `200`:** PUT `{ "isHidden": true }` · DELETE `{ "isHidden": false }`.
- **Quy tắc nghiệp vụ:** PUT hai lần, DELETE hai lần đều `200` (idempotent). `{postId}` là `sharedTripId` (staging chỉ có bài là chuyến chia sẻ; bài check-in khi có dùng cùng endpoint). Ẩn không đổi gì với người khác, không báo cho tác giả. Bài ẩn không hiện ở bảng tin, trang tác giả, tìm kiếm, bản đồ khám phá của mình; vẫn mở được nếu có đường dẫn trực tiếp hợp lệ `[Sang chốt 17/12/2026 — CQ-E16]`. Ẩn bài của chính mình: `[chưa có trên staging]` (bản trước đề xuất `422 SAFETY_SELF_TARGET`).
- **Lỗi:** `COMMUNITY_POST_NOT_FOUND` 404.
- **Dữ liệu và quyền riêng tư:** cặp (người ẩn, bài) là dữ liệu riêng; không lộ cho tác giả.
- **Staging:** có. `community-api.md` §2.3.

### 2.2 `PUT`, `DELETE /api/app/v1/community/hidden-authors/{accountId}` — ẩn, bỏ ẩn mọi bài của một người

- **Phủ:** FR-KP-71 (ẩn mọi bài của một người). **Màn:** RD-08, thẻ bài.
- **Auth:** Bearer.
- **Response `200`:** PUT `{ "isHidden": true }` · DELETE `{ "isHidden": false }`. Trạng thái hiện ở `Profile.isAuthorHidden` ([profile.md](profile.md) §3).
- **Quy tắc nghiệp vụ:** chỉ ẩn **bài** của người đó khỏi mọi danh sách của mình; vẫn xem trang, vẫn theo dõi, nhắn, mời. Idempotent.
- **Lỗi:** `COMMUNITY_PROFILE_NOT_FOUND` 404.
- **Staging:** có. `community-api.md` §2.3.

### 2.3 `PUT /api/app/v1/community/blocks/{accountId}` — chặn

- **Phủ:** AC-KP-71.1, AC-KP-69.2 · R-12.1.
- **Màn gọi và luồng:** RD-08g, sau bước hỏi xác nhận; app báo "Đã chặn <tên>".
- **Auth:** Bearer.
- **Response `200`:** `{ "isBlocked": true }`.
- **Quy tắc nghiệp vụ:**
  1. Hiệu lực ngay, hai chiều (§1.2). Bỏ theo dõi **cả hai chiều**. Huỷ lời mời, yêu cầu vào chuyến, lời mời nhắn tin đang chờ giữa hai người: `[chưa có trên staging]` (staging chưa có chuyến chung, chat).
  2. Chặn lại người đã chặn: `200`, không đổi (idempotent).
  3. Chặn chính mình: `422 COMMUNITY_BLOCK_SELF`.
  4. Chặn không **xoá** bài hay bình luận đã đăng của ai; chúng chỉ ẩn với nhau.
  5. Thành viên chuyến chung: xem §1.2.
  6. Người bị chặn **không** nhận thông báo, không biết.
  7. Giới hạn 500 người chặn `[Sang chốt 17/12/2026 — CQ-E16]`: `[chưa có trên staging]`.
- **Lỗi:** `COMMUNITY_PROFILE_NOT_FOUND` 404 · `COMMUNITY_BLOCK_SELF` 422.
- **Dữ liệu và quyền riêng tư:** danh sách chặn là dữ liệu riêng; không có field "bị ai chặn".
- **Staging:** có. `community-api.md` §2.3.

### 2.4 `DELETE /api/app/v1/community/blocks/{accountId}` — bỏ chặn

- **Phủ:** AC-KP-71.2, AC-KP-69.2. **Màn:** RD-47e, 47f; app báo "Đã bỏ chặn <tên>". **Auth:** Bearer.
- **Response `200`:** `{ "isBlocked": false }`.
- **Quy tắc nghiệp vụ:** chỉ gỡ chặn **của mình**; nếu người kia **cũng** chặn mình thì hai người vẫn không thấy nhau. **Không** tự theo dõi lại. Chưa chặn: `200`.
- **Lỗi:** `COMMUNITY_PROFILE_NOT_FOUND` 404.
- **Staging:** có. `community-api.md` §2.3.

### 2.5 `GET /api/app/v1/community/me/blocks` — danh sách người đã chặn

- **Phủ:** AC-KP-71.2. **Màn:** RD-47e (Quyền riêng tư). **Auth:** Bearer.
- **Request:** query `limit` (1–50, mặc định 20), `offset`.
- **Response `200`:** `ProfileSummary[]` (§3.1), chặn gần nhất trước, kèm `pagination`.

```json
{ "success": true, "data": [
  { "accountId": "01900000-0000-7000-8000-000000000a09", "displayName": "Review siêu rẻ", "username": "review.sieu.re", "isFollowing": false } ],
  "pagination": { "limit": 20, "offset": 0, "total": 1 } }
```

- **Quy tắc nghiệp vụ:** người đã xoá tài khoản biến khỏi danh sách. Chỉ danh sách **mình đã chặn**. Ảnh đại diện, thời điểm chặn: `[chưa có trên staging]`.
- **Staging:** có. `community-api.md` §2.3.

### 2.6 `POST /api/app/v1/community/reports` — báo cáo

- **Mục đích:** báo cáo một người, bài, bình luận (staging) hoặc tin nhắn (`[chưa có trên staging]`) lên quản trị.
- **Phủ:** AC-KP-71.3, 71.4 · R-12.2.
- **Màn gọi và luồng:** RD-08i đến 08l, RD-60g; M03 chọn lý do; app báo "Đã gửi báo cáo".
- **Auth:** Bearer. **Header:** `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `targetType` | enum | ✔ | `account` · `post` · `comment`; `message` là `[chưa có trên staging]` | thường | |
| body | `targetId` | UUIDv7 | ✔ | Mã đối tượng | thường | |
| body | `reason` | enum | ✔ | `impersonation` · `offensive` · `spam` · `wrong_place_info`; `other` là `[chưa có trên staging]` | thường | Lý do ở M03 |
| body | `note` | string \| null | — | ≤ 300 ký tự, bắt buộc khi `reason = other` `[chưa có trên staging]` | PII | |

```json
{ "targetType": "post", "targetId": "01900000-0000-7000-8000-0000000d1001", "reason": "spam" }
```

- **Response `201`:** `{ "reportId": "…", "createdAt": "…" }`. Người này **đã báo đúng đối tượng**: `200` với báo cáo cũ (không tạo thêm; app vẫn báo "Đã gửi báo cáo").
- **Quy tắc nghiệp vụ:**
  1. Người bị báo không biết ai báo. Bình luận mình đã báo cáo không còn hiện với mình (RD-09h).
  2. Nhiều người báo cùng nội dung gộp một dòng ở hàng chờ quản trị (AC-QT-80.1); mỗi người vẫn có báo cáo riêng để nhận kết quả.
  3. Báo tin nhắn, lưu bản chụp một tin (R-12.2): `[chưa có trên staging]`.
  4. Báo xong **không tự ẩn** nội dung; app có thể đề nghị ẩn hoặc chặn ngay sau đó (§2.1, §2.3).
  5. Hạn mức 20 báo cáo mỗi ngày `[Sang chốt 17/12/2026 — CQ-E16]`: `[chưa có trên staging]`; khi có dùng `429 COMMON_RATE_LIMITED`.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `COMMUNITY_REPORT_TARGET_NOT_FOUND` | 404 | Đối tượng không còn hoặc không thấy được | Báo "Nội dung này không còn" |
| `COMMUNITY_REPORT_SELF` | 422 | Báo chính mình | Ẩn nút |
| `COMMON_VALIDATION_FAILED` | 422 | `targetType`, `reason` sai. `fieldErrors` | Hiện tại ô |
| `COMMON_IDEMPOTENCY_*` | | | |

- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng báo cáo; báo trùng đối tượng ⇒ `200`.
- **Dữ liệu và quyền riêng tư:** danh tính người báo không trả cho người bị báo ở bất kỳ endpoint nào.
- **Staging:** có. `community-api.md` §2.4.

## 3. Mô hình dữ liệu

### 3.1 `ProfileSummary`

Theo staging: `{ accountId, displayName, username, isFollowing }` (`community-api.md` §3.2). Kiểu `BlockedPerson` của bản trước (`author`, `blockedAt`) bỏ để khớp staging.

### 3.2 Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `Report.targetType` | `account` người · `post` bài · `comment` bình luận · `message` tin nhắn `[chưa có trên staging]` | AC-KP-71.3 |
| `Report.reason` | `impersonation` giả làm người khác · `offensive` nội dung xúc phạm hoặc phản cảm · `spam` quảng cáo, làm phiền · `wrong_place_info` thông tin sai về địa điểm · `other` khác `[chưa có trên staging]` | M03, `man-08.js` |

Lý do `wrong_place_info` chỉ dùng cho `post`, `comment`; `impersonation` chỉ cho `account`; chọn sai loại thì `422 COMMON_VALIDATION_FAILED`. App gặp giá trị lạ: README §1.1.

### 3.3 Lỗi theo trường

Khuôn `fieldErrors` của [trip.md](trip.md) §3. Trường §2.6: `targetType`, `targetId`, `reason`.

### 3.4 Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Ẩn bài, ẩn người | thường | Cơ sở dữ liệu Backend | Tới khi bỏ ẩn | Xoá |
| Chặn | thường | Cơ sở dữ liệu Backend | Tới khi bỏ chặn | Xoá cả hai chiều (người kia hết bị chặn bởi tài khoản đã xoá) |
| Báo cáo và bản chụp tin | PII | Cơ sở dữ liệu Backend (chỉ quản trị đọc) | 12 tháng sau khi xử lý `[Sang chốt 17/12/2026 — CQ-E16]` | Giữ tới hết hạn vì lý do an toàn; mất liên kết với người báo |

## 4. Mã lỗi

Mã chung: README §1.3. Theo staging (`community-api.md` §4):

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `COMMUNITY_PROFILE_NOT_FOUND` | 404 | Không tìm thấy người dùng. | User not found. | Đóng trang người |
| `COMMUNITY_POST_NOT_FOUND` | 404 | Không tìm thấy bài đăng. | Post not found. | Bỏ thẻ bài |
| `COMMUNITY_BLOCK_SELF` | 422 | Bạn không thể tự chặn mình. | You cannot block yourself. | Ẩn nút |
| `COMMUNITY_REPORT_TARGET_NOT_FOUND` | 404 | Không tìm thấy nội dung cần báo cáo. | Reported content not found. | Đóng bảng báo cáo |
| `COMMUNITY_REPORT_SELF` | 422 | Bạn không thể báo cáo chính mình. | You cannot report yourself. | Ẩn nút |

`[chưa có trên staging]`, giữ làm đề xuất: `SAFETY_BLOCK_LIMIT_REACHED` 422 (quá 500 người chặn), `CHAT_MESSAGE_NOT_FOUND` 404 (báo tin nhắn). Các mã `SAFETY_TARGET_NOT_FOUND`, `SAFETY_SELF_TARGET`, `SAFETY_REPORT_INVALID`, `SAFETY_REPORT_LIMIT_EXCEEDED` của bản trước bỏ, thay bằng mã staging ở trên và `COMMON_VALIDATION_FAILED`, `COMMON_RATE_LIMITED`.

## 5. Mock

Bearer `mock:user-a`. Người dùng mock: `mock:user-b` (`mock_user_2`, theo `community-api.md` §5). Staging thật dùng ID token Firebase (README §1.2).

| Đầu vào | Kết quả |
|---|---|
| §2.1 PUT bài của user-b, rồi bảng tin | Bài biến khỏi bảng tin; DELETE → hiện lại |
| §2.3 chặn user-b | `200`; user-b hết trong theo dõi hai chiều; §2.5 có user-b |
| Sau §2.3: profile.md §2.7 user-b | `404 PROFILE_NOT_FOUND` |
| §2.3 lần hai | `200` |
| §2.3 chính mình | `422 COMMUNITY_BLOCK_SELF` |
| §2.4 | `200`, user-b hết trong §2.5, không tự theo dõi lại |
| §2.6 `spam` bài user-b | `201`; lần hai cùng bài: `200` cùng `reportId` |
| §2.6 báo chính mình | `422 COMMUNITY_REPORT_SELF` |
| Mock quản trị xử lý (5 giây sau §2.6) | Thông báo `safety.report.resolved` đến người báo |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.2-draft | 22/12/2026 | Khớp backend staging (Sang chốt 22/12/2026): đường dẫn `/safety/*` → `/community/*`; response `{isHidden}`, `{isBlocked}`; danh sách chặn trả `ProfileSummary` + `pagination` offset; báo cáo dùng `targetType`; mã lỗi `COMMUNITY_*`. Báo tin nhắn, `reason = other` + `note`, hạn mức chặn và báo cáo ghi `[chưa có trên staging]` | Không. Theo `community-api.md` v0.1.3 đã ký |
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm E phần 6: ẩn bài, ẩn người, chặn, bỏ chặn, danh sách chặn, báo cáo. Nguồn: PRD v0.8 FR-KP-71. Chờ duyệt | Chưa. Endpoint mới; cần CR (hàng AD-02, khoá tài khoản ở web quản trị) |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-E16 | Chặn trong chuyến chung (không đuổi, ẩn tin trong nhóm); bài ẩn mở được bằng đường dẫn; tối đa 500 người chặn, 20 báo cáo mỗi ngày; `note` bắt buộc khi `other`; giữ báo cáo 12 tháng | §1.2, §2.1, §2.3, §2.6 | **Đã chốt 17/12/2026:** Như ghi |
