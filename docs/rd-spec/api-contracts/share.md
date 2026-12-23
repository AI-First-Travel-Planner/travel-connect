---
version: v0.2-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-CD-48 (và nhắc tới FR-CD-49, 50, 51 là phần dựng trên máy)
calls_ai: no
---
# share.md — Chia sẻ chuyến: ba mức, link, phần cho xem, đăng lên Khám phá (nhóm D, phần 3)

> Contract giữa app Android và Backend cho việc chia sẻ chuyến ra ngoài nhóm: mức Riêng tư, Chỉ link, Công khai (RD-14, 14b), chọn phần người xem thấy (RD-14c), đăng lên Khám phá, sửa và gỡ bài (RD-14d, 14e, 14f), chuyến chưa có lịch trình thì không chia sẻ được (RD-14g).
> Xem chuyến được chia sẻ, chép về, nhờ AI chỉnh (FR-KP-64) và bảng tin Khám phá (FR-KP-61) là nhóm E. Thành viên trong nhóm ở [collab.md](collab.md). Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Contract này không gọi AI.** Xuất PDF, mẫu xin visa, nhìn lại chuyến dựng trên máy, **không có API** (FR-CD-49, 50, 51; R-10.2, R-10.3, NFR-04): app đọc lịch bằng [itinerary.md](itinerary.md) §2.1, §2.17, §2.18; thông tin hộ chiếu không bao giờ rời máy.

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-CD-48 | Chia sẻ chuyến | Đọc và đổi mức chia sẻ, phần cho xem, link (§2.1, §2.2); đăng, gỡ khỏi Khám phá bằng mức `public` (§2.3, §2.4); trang web chờ của link (§2.5); đổi link (§2.6); danh sách chuyến đang chia sẻ (§2.7) | Chép link, mở bảng chia sẻ của điện thoại, nhắc ngày đi khi đăng chuyến chưa kết thúc (AC-CD-48.4) |
| FR-CD-49 | Xuất bảng lịch trình PDF | Không có API | Dựng A4 trên máy, lưu vào Tải xuống, mở bảng chia sẻ |
| FR-CD-50 | Mẫu lịch trình xin visa | Không có API | Dựng trên máy; hộ chiếu chỉ ở trong máy |
| FR-CD-51 | Nhìn lại chuyến | Không có API | Phim trên bản đồ, xuất video trên máy |

**Ngoài file này:** gửi bảng lịch trình vào trò chuyện của chuyến (AC-CD-49.2) là gửi tệp trong FR-KP-72, nhóm E. Bảng tin Khám phá, bình luận, thích, chép chuyến: nhóm E.

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** theo staging, domain `community`: `/api/app/v1/community/trips/{tripId}/share`, khớp `community-api.md` v0.1.3 §2.5 đã ký. Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2. Trang web chờ ở §2.5 nằm **ngoài** `/api`.
- **Ai đổi được:** chỉ chủ chuyến; chuyến không thuộc người gọi ⇒ `404 TRIP_NOT_FOUND`. Người sửa, người xem của chuyến chung đọc mức hiện tại: `[chưa có trên staging]` (staging chưa có thành viên chuyến, [collab.md](collab.md)).
- **Chuyến mới luôn Riêng tư** (R-08.1, AC-CD-48.1).
- **Chuyến chưa có lịch trình không chia sẻ được** (AC-CD-48.5): chọn `link` hoặc `public` trả `409 COMMUNITY_TRIP_NOT_SHAREABLE`.
- **Đăng lên Khám phá là mức `public`** (staging): không có bài riêng; `public` = có link + hiện trên bảng tin. Lời kể đi kèm là `caption` của §2.2.
- **Link chia sẻ** (R-08.4, AC-CD-48.6): `linkUrl = {WEB_BASE_URL}/s/{linkToken}` (`community-api.md` §3.12). Trang web chỉ có nút "Mở app" và "Tải ứng dụng", không hiện nội dung chuyến. App lấy `linkToken` từ link rồi gọi [shared-trip.md](shared-trip.md) §2.2 bản `by-link`. Staging và contract đã ký **không** dùng App Links, khớp rule 02; quyết định CQ-D13 (dùng App Links, 17/12) lệch staging, ghi ở README §1.7.
- **Về Riêng tư thì mọi link đã gửi hết hiệu lực; bật lại là link mới** (R-08.3, AC-CD-48.2).
- **Bài trên Khám phá luôn khớp chuyến** (R-08.2, AC-CD-48.4): Backend dựng từ lịch trình hiện tại mỗi lần đọc; không có bản sao riêng.
- **Người xem chỉ thấy phần được cho xem** (R-08.7, AC-CD-48.3): staging có hai công tắc `showDates`, `showCost`.

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Mức chia sẻ (`level`) | `private` Riêng tư · `link` Chỉ link · `public` Công khai |
| Phần cho xem | Staging: `showDates` (ngày đi), `showCost` (chi phí). Lịch trình luôn hiện. Bản đồ, kỷ niệm `[chưa có trên staging]` |
| Link chia sẻ (`linkUrl`, `linkToken`) | Địa chỉ mở trang web chờ, chứa token khó đoán; đổi khi bật lại từ Riêng tư hoặc khi đổi link (§2.6) |
| Bài Khám phá | Chuyến ở mức `public`; mã bài là `sharedTripId` |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Mở Chia sẻ | RD-14 | §2.1 |
| Đổi mức, chọn phần cho xem | RD-14b, 14c | §2.2 |
| Chép link, gửi link | RD-14b | Dùng `linkUrl` từ §2.1 hoặc §2.2; app mở bảng chia sẻ của điện thoại |
| Đổi link | RD-14b | §2.6 |
| Nhãn mức xem ở trang cá nhân, nhắc khi sửa lịch chuyến đang chia sẻ | RD-36, RD-63 | §2.7 |
| Đăng, sửa lời kể, gỡ bài | RD-14d, 14e, 14f | §2.3, §2.4 (đều là §2.2) |
| Chuyến chưa có lịch | RD-14g | §2.2 trả `409 COMMUNITY_TRIP_NOT_SHAREABLE`; app biết trước qua `Trip.hasItinerary` |
| Người nhận mở link | Trình duyệt | §2.5, rồi app gọi [shared-trip.md](shared-trip.md) §2.2 `by-link` |

## 2. Endpoint

### 2.1 `GET /api/app/v1/community/trips/{tripId}/share` — trạng thái chia sẻ

- **Mục đích:** hiện mức chia sẻ, phần cho xem, link hiện tại.
- **Phủ:** AC-CD-48.1 → 48.3.
- **Màn gọi và luồng:** RD-14 khi mở.
- **Auth:** Bearer; chỉ chủ chuyến (staging).
- **Response `200`:** `TripShare` (§3.1).

```json
{ "success": true, "data": {
  "tripId": "01900000-0000-7000-8000-0000000b0001",
  "sharedTripId": "01900000-0000-7000-8000-0000000c0001",
  "level": "link",
  "linkToken": "Vf3kQ9rT2x8LmN4pYw",
  "linkUrl": "https://web.example.test/s/Vf3kQ9rT2x8LmN4pYw",
  "showDates": false, "showCost": true,
  "caption": null, "publishedAt": null,
  "updatedAt": "2027-01-06T04:00:00Z"
} }
```

- **Quy tắc nghiệp vụ:**
  1. Chưa từng chia sẻ ⇒ `level = private`, `sharedTripId = null` (R-08.1).
  2. `level = private` ⇒ `linkToken`, `linkUrl` là `null`.
  3. `canShare`, `tripEnded` của bản trước: `[chưa có trên staging]`; app đọc `Trip.hasItinerary` và ngày về của chuyến ([trip.md](trip.md) §3) để hiện RD-14g và nhắc ngày đi (AC-CD-48.4, 48.5).
- **Lỗi:** `TRIP_NOT_FOUND` 404.
- **Dữ liệu và quyền riêng tư:** `linkToken` là khoá xem chuyến; không ghi log.
- **Staging:** có. `community-api.md` §2.5.

### 2.2 `PUT /api/app/v1/community/trips/{tripId}/share` — đổi mức chia sẻ, phần cho xem, lời kể

- **Mục đích:** đặt mức chia sẻ và phần cho xem; tạo link, thu hồi link; đăng lên Khám phá.
- **Phủ:** AC-CD-48.1 → 48.5 · R-08.1 → 08.3, R-08.7.
- **Màn gọi và luồng:** RD-14b khi chọn mức; RD-14c khi chọn phần cho xem; RD-14d, 14e khi đăng và sửa lời kể.
- **Auth:** Bearer; chỉ chủ chuyến. PUT tự idempotent, không cần `Idempotency-Key`.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `level` | enum | ✔ | `private` · `link` · `public` | thường | Mức mới |
| body | `showDates` | boolean | — | Vắng ⇒ giữ; lần đầu `false` | thường | Cho xem ngày đi |
| body | `showCost` | boolean | — | Vắng ⇒ giữ; lần đầu `false` | thường | Cho xem chi phí |
| body | `caption` | string \| null | — | ≤ 300 ký tự; `null` ⇒ xoá | PII | Lời kể khi đăng lên Khám phá |

```json
{ "level": "public", "showDates": false, "showCost": true, "caption": "3 ngày Đà Nẵng · Hội An, ăn là chính." }
```

- **Response `200`:** `TripShare`.
- **Quy tắc nghiệp vụ:**
  1. `private` → `link` hoặc `public`: link **mới**.
  2. `link` ↔ `public`: giữ link.
  3. Bất kỳ → `private`: mọi link đã gửi hết hiệu lực ngay, bài rời Khám phá, người khác nhận `404` (AC-CD-48.2).
  4. Chuyến chưa có lịch trình mà chọn `link`, `public`: `409 COMMUNITY_TRIP_NOT_SHAREABLE` (AC-CD-48.5).
  5. `showDates = false` ⇒ người xem thấy mọi ngày là `null`; `showCost = false` ⇒ không có chi phí (AC-CD-48.3). Ghi chú chuyến, việc cần làm, tên thành viên, khoản chi **không bao giờ** trả cho người khác (R-08.7).
  6. Cảnh báo `trip_not_ended` khi bật `public` cho chuyến chưa kết thúc: `[chưa có trên staging]`; app tự so ngày về để nhắc (AC-CD-48.4).
  7. Chọn phần cho xem `map`, `memories`, chống ghi đè bằng `version` (CQ-D12): `[chưa có trên staging]`.
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `COMMUNITY_TRIP_NOT_SHAREABLE` 409 · `COMMON_VALIDATION_FAILED` 422 (fieldError `level`, `caption`).
- **Dữ liệu và quyền riêng tư:** mức `public` làm lịch trình, tên nơi thấy được với mọi người dùng app; app nhắc trước khi bật (AC-CD-48.4).
- **Staging:** có. `community-api.md` §2.5. Điều kiện app mở mức `public`, `link` cho người dùng: `community-api.md` §1.3.

### 2.3 Đăng hoặc sửa bài trên Khám phá — dùng §2.2 với `level = public`

- **Mục đích:** đăng chuyến lên bảng tin Khám phá, hoặc sửa lời kể.
- **Phủ:** AC-CD-48.4 · R-08.2.
- **Màn gọi và luồng:** RD-14d "Đăng", RD-14e sửa.
- **Cách gọi theo staging:** `PUT …/share` (§2.2) với `level = public` và `caption`. Mã bài trên Khám phá là `sharedTripId`; thích, bình luận, ẩn, báo cáo dùng mã này ([feed.md](feed.md), [safety.md](safety.md)).
- **Quy tắc nghiệp vụ:** bài không có bản sao nội dung, hiện theo lịch trình và phần cho xem tại lúc đọc (R-08.2). Sửa lời kể = PUT lại với `caption` mới. Bài bị quản trị ẩn (`SharePost.status = hidden`): `[chưa có trên staging]`.
- **Staging:** không có endpoint `PUT …/share/post` riêng; bản trước bỏ để khớp staging.

### 2.4 Gỡ bài khỏi Khám phá — dùng §2.2 với `level = link`

- **Mục đích:** gỡ bài nhưng vẫn giữ link cho người đã nhận.
- **Phủ:** AC-CD-48.4 (gỡ bài). **Màn:** RD-14f.
- **Cách gọi theo staging:** `PUT …/share` (§2.2) với `level = link`; link giữ nguyên `[Sang chốt 17/12/2026 — CQ-D12]`. Muốn thu hồi cả link: `level = private`.
- **Quy tắc nghiệp vụ:** chuyển `public` → `link` ⇒ ai chưa mở bằng link hiện tại mất quyền xem; bình luận, lượt thích của họ giữ trong dữ liệu nhưng không hiện với họ (`community-api.md` §2). Bản trước "xoá bình luận và lượt thích cùng bài" lệch staging.
- **Staging:** không có `DELETE …/share/post` riêng; bản trước bỏ để khớp staging.

### 2.5 `GET {WEB_BASE_URL}/s/{linkToken}` — trang web chờ của link chia sẻ (ngoài `/api`) `[chưa có trên staging]`

- **Mục đích:** trang người nhận mở khi bấm link; chỉ dẫn họ vào app.
- **Phủ:** AC-CD-48.6 · R-08.4.
- **Màn gọi và luồng:** trình duyệt. App **không gọi** endpoint này.
- **Auth:** không cần.
- **Response `200`:** trang HTML tĩnh gồm tên sản phẩm, nút "Mở app", nút "Tải ứng dụng" (dẫn tới bản APK trên Firebase App Distribution, chưa phải Google Play, CR-001). **Không** có tên chuyến, ảnh, ngày, điểm đến, tên người đăng.
- **Quy tắc nghiệp vụ:** token không có hoặc đã thu hồi: vẫn cùng trang, không phân biệt. Phân biệt hiện trong app: [shared-trip.md](shared-trip.md) §2.2 `by-link` trả `404 COMMUNITY_SHARED_TRIP_NOT_FOUND`, app báo "Link cũ không mở được nữa" (AC-CD-48.2). Trang không đặt cookie, không gọi bên thứ ba.
- **Staging:** chưa có; contract trang web viết riêng (`community-api.md` CQ-CM-04). Là điều kiện app mở mức `link` (`community-api.md` §1.3).

### 2.6 `POST /api/app/v1/community/trips/{tripId}/share/link-rotation` — đổi link khác

- **Mục đích:** thu hồi link đã gửi mà vẫn giữ mức chia sẻ.
- **Phủ:** R-08.3. **Màn:** RD-14b "Đổi link".
- **Auth:** Bearer; chỉ chủ chuyến. **Header:** `Idempotency-Key` bắt buộc.
- **Response `200`:** `TripShare` với `linkToken` mới; link cũ hết hiệu lực.
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `COMMUNITY_SHARE_PRIVATE` 409 (đang `private`).
- **Staging:** có. `community-api.md` §2.5.

### 2.7 `GET /api/app/v1/community/me/shares` — chuyến của mình đang chia sẻ

- **Mục đích:** nhãn mức xem cho từng chuyến ở RD-36 thẻ Chuyến đi; nhắc "Chuyến này đang chia sẻ, người xem sẽ thấy thay đổi" khi sửa lịch chuyến `link` hoặc `public`.
- **Auth:** Bearer. **Request:** `limit`, `offset`.
- **Response `200`:** `{ tripId, sharedTripId, level }[]` cho mọi chuyến có `level` khác `private`, kèm `pagination`.
- **Staging:** có. `community-api.md` §2.5.

## 3. Mô hình dữ liệu

### 3.1 `TripShare`

Theo staging (`community-api.md` §3.3):

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `tripId` | UUIDv7 | — | | thường | |
| `sharedTripId` | UUIDv7 | ✔ | Chưa từng chia sẻ | thường | Mã bài trên Khám phá |
| `level` | enum | — | | thường | `private` · `link` · `public` |
| `linkToken` | string | ✔ | `level = private` | nhạy cảm | Ngẫu nhiên ≥ 128 bit, base64url |
| `linkUrl` | string | ✔ | `level = private` | nhạy cảm | `{WEB_BASE_URL}/s/{linkToken}` |
| `showDates`, `showCost` | boolean | — | | thường | |
| `caption` | string | ✔ | Chưa viết | PII | ≤ 300 ký tự |
| `publishedAt` | ISO UTC | ✔ | Chưa từng `public` | thường | Lần đầu lên `public` |
| `updatedAt` | ISO UTC | — | | thường | |

Kiểu `ShareState`, `SharePost` của bản trước (`shareUrl`, `visibleParts`, `canShare`, `cannotShareReason`, `post`, `tripEnded`, `warnings`) bỏ để khớp staging.

### Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `level` | `private` Riêng tư · `link` Chỉ link · `public` Công khai | FR-CD-48 |

App gặp giá trị lạ: README §1.1.

### Vòng đời

| Từ | Sang | Do việc gì |
|---|---|---|
| `private` | `link`, `public` | §2.2, tạo link mới |
| `link` | `public`, `private` | §2.2; về `private` thu hồi link |
| `public` | `link`, `private` | §2.2; về `link` rời Khám phá, giữ link |
| Có link | Link mới | §2.6 |

### Lỗi theo trường

Dùng khuôn `fieldErrors` của [trip.md](trip.md) §3.

### Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Mức chia sẻ, token | Nhạy cảm | Cơ sở dữ liệu Backend | Tới khi về Riêng tư hoặc xoá chuyến | Xoá cùng chuyến nếu là Chủ chuyến |
| Bài Khám phá | PII | Cơ sở dữ liệu Backend | Tới khi gỡ hoặc xoá chuyến | Xoá cùng chuyến |

## 4. Mã lỗi

Mã chung: README §1.3. `TRIP_NOT_FOUND`: [trip.md](trip.md) §4. Theo staging (`community-api.md` §4):

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `COMMUNITY_TRIP_NOT_SHAREABLE` | 409 | Chọn xong lịch trình rồi mới chia sẻ được. | Choose an itinerary before sharing this trip. | Hiện RD-14g |
| `COMMUNITY_SHARE_PRIVATE` | 409 | Chuyến đang ở chế độ riêng tư. | This trip is private. | Tải lại §2.1 |
| `COMMUNITY_SHARED_TRIP_NOT_FOUND` | 404 | Không tìm thấy chuyến đi được chia sẻ. | Shared trip not found. | Người nhận mở link cũ: báo "Link cũ không mở được nữa" (AC-CD-48.2) |

Các mã `SHARE_*` và `TRIP_NOT_OWNER` của bản trước bỏ để khớp staging.

## 5. Mock

Bearer `mock:user-a` (`community-api.md` §5). Staging thật dùng ID token Firebase (README §1.2).

| Đầu vào | Kết quả |
|---|---|
| §2.1 chuyến chưa từng chia sẻ | `level = private`, `linkToken = null` |
| §2.2 `link` trên chuyến chưa có lịch | `409 COMMUNITY_TRIP_NOT_SHAREABLE` |
| §2.2 `private` rồi `link` | `linkToken` hai lần khác nhau |
| §2.6 khi `private` | `409 COMMUNITY_SHARE_PRIVATE` |
| §2.2 với chuyến của người khác | `404 TRIP_NOT_FOUND` |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.2-draft | 22/12/2026 | Khớp backend staging (Sang chốt 22/12/2026): `/trip/trips/{id}/share` → `/community/trips/{id}/share`; `level` `link_only` → `link`; `visibleParts` → `showDates`, `showCost`; `TripShare` theo staging; đăng, gỡ Khám phá là đổi mức (§2.3, §2.4, bỏ `share/post`); thêm §2.6 đổi link, §2.7 `me/shares`; trang web chờ theo `community-api.md` §3.12 (không App Links); mã lỗi `COMMUNITY_*`. Phần cho xem bản đồ, kỷ niệm, `version`, `canShare`, `tripEnded`, quyền người sửa, người xem ghi `[chưa có trên staging]` | Không. Theo `community-api.md` v0.1.3 đã ký |
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm D phần 3: ba mức chia sẻ, link, phần cho xem, đăng và gỡ bài Khám phá, trang web chờ. Nguồn: PRD v0.8 FR-CD-48; ghi rõ FR-CD-49, 50, 51 không có API. Chờ duyệt | Chưa. Endpoint mới; trang web chờ là việc ngoài `/api` của Backend |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-D11 | Người sửa, người xem có thấy `shareUrl` không | §2.1 | **Đã chốt 17/12/2026 như bản nháp:** Có khi `level` khác `private` (để họ chia sẻ tiếp), nhưng không đổi mức |
| CQ-D12 | Danh sách phần cho xem (RD-14c vẽ gì); `itinerary` bắt buộc; ghi chú, khoản chi từng người không bao giờ chia sẻ; chống ghi đè bằng `version`; gỡ bài có đổi mức không | §2.2, §2.4 | **Sang chốt 23/12/2026: theo staging** (README §1.7): staging có hai công tắc `showDates`, `showCost`, lịch trình luôn có; `map`, `memories`, chống ghi đè `[chưa có trên staging]` (§2.2 mục 7); gỡ bài giữ mức. Bản 17/12: bốn phần `itinerary`, `cost`, `map`, `memories`; `itinerary` bắt buộc; chống ghi đè bằng `updatedAt` |
| CQ-D13 | "Mở app" từ link chia sẻ truyền token cho app bằng cách nào | §2.5, [collab.md](collab.md) §2.3 | **Sang chốt 23/12/2026: theo staging, không dùng App Links** (`community-api.md` §3.12, rule 02, README §1.7); thay quyết định 17/12 dưới đây. Bản 17/12: dùng App Links (https, `assetlinks.json`); đảo OQ-23 (15/12/2026) và rule 02, cần ADR và sửa rule 02 trước khi dựng. Khác đề xuất đường riêng của app |
