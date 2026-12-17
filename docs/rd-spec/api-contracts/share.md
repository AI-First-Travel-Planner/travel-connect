---
version: v0.1-draft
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
| FR-CD-48 | Chia sẻ chuyến | Đọc và đổi mức chia sẻ, phần cho xem, link (§2.1, §2.2); đăng, sửa, gỡ bài trên Khám phá (§2.3, §2.4); trang web chờ của link (§2.5) | Chép link, mở bảng chia sẻ của điện thoại, nhắc ngày đi khi đăng chuyến chưa kết thúc (AC-CD-48.4) |
| FR-CD-49 | Xuất bảng lịch trình PDF | Không có API | Dựng A4 trên máy, lưu vào Tải xuống, mở bảng chia sẻ |
| FR-CD-50 | Mẫu lịch trình xin visa | Không có API | Dựng trên máy; hộ chiếu chỉ ở trong máy |
| FR-CD-51 | Nhìn lại chuyến | Không có API | Phim trên bản đồ, xuất video trên máy |

**Ngoài file này:** gửi bảng lịch trình vào trò chuyện của chuyến (AC-CD-49.2) là gửi tệp trong FR-KP-72, nhóm E. Bảng tin Khám phá, bình luận, thích, chép chuyến: nhóm E.

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** domain `trip`, tiền tố `/api/app/v1/trip/`. Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2. Trang web chờ ở §2.5 nằm **ngoài** `/api`.
- **Ai đổi được:** mức chia sẻ, phần cho xem, đăng và gỡ bài: chỉ Chủ chuyến (`owner`). Người sửa, người xem đọc §2.1 để biết mức hiện tại nhưng không đổi (AC-CD-48, R-07.4).
- **Chuyến mới luôn Riêng tư** (R-08.1, AC-CD-48.1).
- **Chuyến chưa có lịch trình không chia sẻ được** (AC-CD-48.5): chọn `link_only` hoặc `public` trả `422 SHARE_ITINERARY_REQUIRED`.
- **Link bắt buộc cài app** (R-08.4, AC-CD-48.6): link là **App Links** (https, tên miền Backend, tệp `/.well-known/assetlinks.json`). Đã cài app: hệ điều hành mở app thẳng, app lấy `token` từ đường dẫn. Chưa cài: mở **trang web chờ của Backend** chỉ có hai nút "Mở app" và "Tải từ Google Play", **không hiện nội dung chuyến**. Không có trang web xem chuyến, không có đường đọc công khai. **Sang chốt 17/12/2026 (CQ-D13): dùng App Links**, đảo quyết định OQ-23 ngày 15/12/2026 ("không App Links") và `02-tech-stack.md` ("GĐ1 không dùng App Links"); cần ADR và sửa rule 02 trước khi dựng. Muốn xem nội dung phải ở trong app và đã đăng nhập.
- **Về Riêng tư thì mọi link đã gửi hết hiệu lực; bật lại là link mới** (R-08.3, AC-CD-48.2).
- **Bài trên Khám phá luôn khớp chuyến** (R-08.2, AC-CD-48.4): Backend dựng bài từ chuyến mỗi lần đọc, theo lịch trình và phần cho xem hiện tại; không có bản sao riêng.
- **Người xem chỉ thấy phần được cho xem** (R-08.7, AC-CD-48.3).

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Mức chia sẻ (`level`) | `private` Riêng tư · `link_only` Chỉ link · `public` Công khai |
| Phần cho xem (`visibleParts`) | Những phần người xem ngoài nhóm thấy: lịch trình, chi phí, bản đồ, kỷ niệm |
| Link chia sẻ (`shareUrl`) | Địa chỉ mở trang web chờ, chứa token khó đoán; đổi khi bật lại từ Riêng tư |
| Bài Khám phá (`post`) | Bài của chuyến trên bảng tin; chỉ có khi mức là `public` |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Mở Chia sẻ | RD-14 | §2.1 |
| Đổi mức, chọn phần cho xem | RD-14b, 14c | §2.2 |
| Chép link, gửi link | RD-14b | Dùng `shareUrl` từ §2.1 hoặc §2.2; app mở bảng chia sẻ của điện thoại |
| Đăng, sửa, gỡ bài | RD-14d, 14e, 14f | §2.3, §2.4 |
| Chuyến chưa có lịch | RD-14g | §2.1 trả `canShare = false` |
| Người nhận mở link | Trình duyệt | §2.5, rồi app dùng endpoint xem chuyến của nhóm E |

## 2. Endpoint

### 2.1 `GET /api/app/v1/trip/trips/{tripId}/share` — trạng thái chia sẻ

- **Mục đích:** hiện mức chia sẻ, phần cho xem, link và bài Khám phá hiện tại.
- **Phủ:** AC-CD-48.1 → 48.5.
- **Màn gọi và luồng:** RD-14 khi mở.
- **Auth:** Bearer; `owner`, `editor`, `viewer`.
- **Response `200`:** `ShareState` (§3.1).

```json
{ "success": true, "data": {
  "tripId": "01900000-0000-7000-8000-0000000b0001",
  "level": "link_only",
  "shareUrl": "https://api.example.test/s/Vf3kQ9rT2x8LmN4pYw",
  "visibleParts": ["itinerary", "cost", "map"],
  "canShare": true, "cannotShareReason": null,
  "post": null,
  "tripEnded": false,
  "updatedAt": "2027-01-06T04:00:00Z"
} }
```

- **Quy tắc nghiệp vụ:**
  1. `level = private` ⇒ `shareUrl = null`, `post = null` (AC-CD-48.1, 48.2).
  2. `canShare = false`, `cannotShareReason = "no_itinerary"` khi chuyến chưa có lịch trình; app hiện RD-14g (AC-CD-48.5).
  3. `tripEnded` cho app biết có phải nhắc ngày đi khi đăng công khai (AC-CD-48.4). Là `true` khi hôm nay quá ngày về theo `Asia/Ho_Chi_Minh`.
  4. `editor`, `viewer` nhận `shareUrl` chỉ khi `level` khác `private` `[Sang chốt 17/12/2026 — CQ-D11]`.
- **Lỗi:** `TRIP_NOT_FOUND` 404.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** `shareUrl` là khoá xem chuyến; không ghi log, không trả cho người ngoài chuyến.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có `trip_share`.

### 2.2 `PUT /api/app/v1/trip/trips/{tripId}/share` — đổi mức chia sẻ và phần cho xem

- **Mục đích:** đặt mức chia sẻ và phần cho xem; tạo link hoặc thu hồi link.
- **Phủ:** AC-CD-48.1 → 48.3, 48.5 · R-08.1, R-08.3, R-08.7.
- **Màn gọi và luồng:** RD-14b khi chọn mức; RD-14c khi chọn phần cho xem; thanh báo "Đã chép link" là việc của app.
- **Auth:** Bearer; chỉ `owner`.
- **Header:** `Authorization`. `PUT` đặt trạng thái nên không cần `Idempotency-Key`.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `level` | enum | ✔ | `private` · `link_only` · `public` | thường | Mức mới |
| body | `visibleParts` | enum[] | ✔ nếu `level` khác `private` | Tập con của `itinerary`, `cost`, `map`, `memories`; phải có `itinerary` `[Sang chốt 17/12/2026 — CQ-D12]` | thường | Phần cho xem |
| body | `version` | integer | — | `updatedAt` dạng số hoặc `version` của `ShareState` `[Sang chốt 17/12/2026 — CQ-D12]` | thường | Chống ghi đè từ hai máy |

```json
{ "level": "link_only", "visibleParts": ["itinerary", "cost", "map"] }
```

- **Response `200`:** `ShareState`, kèm `warnings[]`: `trip_not_ended` khi `level = public` và chuyến chưa kết thúc (để app hiện nhắc "người lạ biết bạn đang ở đâu", AC-CD-48.4).
- **Quy tắc nghiệp vụ:**
  1. `private` → `link_only` hoặc `public`: Backend tạo token mới, trả `shareUrl` mới.
  2. `link_only` ↔ `public`: giữ nguyên `shareUrl` hiện có.
  3. Bất kỳ → `private`: **mọi link đã gửi hết hiệu lực ngay**; bài Khám phá bị gỡ; trang §2.5 của link cũ báo "Link cũ không mở được nữa" (AC-CD-48.2). Bật lại sau đó là link mới.
  4. Chuyến chưa có lịch trình mà chọn `link_only`, `public`: `422 SHARE_ITINERARY_REQUIRED`.
  5. Đổi `visibleParts`: người xem chỉ thấy đúng các phần đó từ lần đọc kế tiếp (AC-CD-48.3). Khoản chi từng người và ghi chú **không bao giờ** chia sẻ `[Sang chốt 17/12/2026 — CQ-D12]`.
  6. `cost` hiện số đã chi nếu có, chưa thì số ước tính kèm `isEstimate = true` (AC-CD-48.3, BR-01).
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `TRIP_NOT_OWNER` 403 · `SHARE_ITINERARY_REQUIRED` 422 · `SHARE_VALIDATION_FAILED` 422 (fieldError tại `level`, `visibleParts`) · `SHARE_VERSION_CONFLICT` 409.
- **Gọi lại và đồng thời:** `PUT` cùng nội dung hai lần ⇒ cùng kết quả, không đổi `shareUrl`.
- **Dữ liệu và quyền riêng tư:** mức `public` làm lịch trình, tên nơi, ngày đi thấy được trong app với người lạ; app nhắc trước khi bật (AC-CD-48.4).
- **Khác GĐ1:** **endpoint mới**.
- **Đã chốt 17/12/2026:** CQ-D12.

### 2.3 `PUT /api/app/v1/trip/trips/{tripId}/share/post` — đăng hoặc sửa bài trên Khám phá

- **Mục đích:** đăng chuyến lên bảng tin Khám phá, hoặc sửa chữ kèm bài.
- **Phủ:** AC-CD-48.4 · R-08.2.
- **Màn gọi và luồng:** RD-14d khi bấm "Đăng"; RD-14e khi sửa.
- **Auth:** Bearer; chỉ `owner`.
- **Header:** `Authorization`. `PUT` đặt trạng thái nên không cần `Idempotency-Key`.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `caption` | string \| null | — | ≤ 500 ký tự | PII | Lời giới thiệu chuyến |

```json
{ "caption": "3 ngày Đà Nẵng · Hội An, ăn là chính." }
```

- **Response `200`:** `SharePost` (§3.2) và `ShareState` mới.
- **Quy tắc nghiệp vụ:**
  1. Chỉ đăng được khi `level = public`; ngược lại `409 SHARE_LEVEL_NOT_PUBLIC`, app hướng dẫn chuyển Công khai.
  2. Bài không có bản sao nội dung: ảnh bìa, tên chuyến, lịch trình hiện ra theo chuyến và `visibleParts` **tại lúc đọc** (R-08.2). Sửa chuyến thì bài đổi theo.
  3. Chuyến chưa kết thúc: bài kèm cờ `tripEnded = false` để nhóm E hiện nhắc ngày đi cho người lạ (AC-CD-48.4).
  4. Đã có bài thì `PUT` là sửa; không tạo bài thứ hai.
  5. Bài có thể bị ẩn hoặc gỡ bởi quản trị (nhóm F); khi đó `post.status = hidden` và app báo `[phụ thuộc nhóm F]`.
- **Lỗi:** `TRIP_NOT_OWNER` 403 · `SHARE_LEVEL_NOT_PUBLIC` 409 · `SHARE_ITINERARY_REQUIRED` 422 · `SHARE_VALIDATION_FAILED` 422 · `TRIP_NOT_FOUND` 404.
- **Gọi lại và đồng thời:** `PUT` cùng nội dung ⇒ cùng kết quả.
- **Dữ liệu và quyền riêng tư:** bài công khai với mọi người dùng app; ảnh bìa và ảnh kỷ niệm trong phần cho xem qua kiểm nội dung trước khi lộ (NFR-03) `[phụ thuộc FR-NN-87]`.
- **Khác GĐ1:** **endpoint mới**. Bảng tin và bình luận: nhóm E.

### 2.4 `DELETE /api/app/v1/trip/trips/{tripId}/share/post` — gỡ bài khỏi Khám phá

- **Mục đích:** gỡ bài nhưng giữ chuyến ở mức Công khai.
- **Phủ:** AC-CD-48.4 (gỡ bài).
- **Màn gọi và luồng:** RD-14f.
- **Auth:** Bearer; chỉ `owner`.
- **Response `200`:** `ShareState` với `post = null`.
- **Quy tắc nghiệp vụ:** bình luận và lượt thích của bài bị xoá cùng bài. Link vẫn dùng được vì mức vẫn là `public` hoặc `link_only` `[Sang chốt 17/12/2026 — CQ-D12]`.
- **Lỗi:** `TRIP_NOT_OWNER` 403 · `SHARE_POST_NOT_FOUND` 404.
- **Gọi lại và đồng thời:** gọi lại ⇒ `404 SHARE_POST_NOT_FOUND`; app coi là đã gỡ.
- **Dữ liệu và quyền riêng tư:** xoá hẳn nội dung bài.
- **Khác GĐ1:** **endpoint mới**.

### 2.5 `GET /s/{token}` — trang web chờ của link chia sẻ (ngoài `/api`)

- **Mục đích:** trang người nhận mở khi bấm link; chỉ dẫn họ vào app.
- **Phủ:** AC-CD-48.6 · R-08.4 · E-08.
- **Màn gọi và luồng:** trình duyệt điện thoại hoặc máy tính. App **không gọi** endpoint này.
- **Auth:** không cần.
- **Response `200`:** trang HTML tĩnh gồm tên sản phẩm, nút "Mở app", nút "Tải từ Google Play". **Không** có tên chuyến, ảnh, ngày, điểm đến, tên người đăng.
- **Quy tắc nghiệp vụ:**
  1. Token không có hoặc đã bị thu hồi (về Riêng tư): vẫn `200` cùng trang, **không** phân biệt hai trường hợp, để không lộ token nào từng tồn tại. Phân biệt hiện ở trong app: app gọi endpoint xem chuyến của nhóm E và nhận `404 SHARE_LINK_REVOKED` ("Link cũ không mở được nữa").
  2. Nút "Mở app" mở cùng đường dẫn `https` (App Links) nên app nhận `token` từ đường dẫn, không dùng đường riêng của app. Link chỉ mang `token` chia sẻ, không mang token đăng nhập; app xác thực bằng phiên đăng nhập của chính người dùng. Chưa cài app: người dùng cài từ Google Play rồi bấm lại link ([Sang chốt 17/12/2026 — CQ-D13]).
  3. Trang không đặt cookie, không gọi bên thứ ba.
- **Lỗi:** không có lỗi nghiệp vụ; quá nhiều lần gọi từ một địa chỉ: `429` `[chờ xác nhận — OQ-12]`.
- **Gọi lại và đồng thời:** GET tự idempotent, nội dung tĩnh.
- **Dữ liệu và quyền riêng tư:** trang không chứa dữ liệu chuyến; không ghi log token cùng địa chỉ người gọi.
- **Khác GĐ1:** **endpoint mới**, cùng trang web chờ với link mời `/j/{code}` ([collab.md](collab.md) §2.3).
- **Đã chốt 17/12/2026:** CQ-D13.

## 3. Mô hình dữ liệu

### 3.1 `ShareState`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `tripId` | UUIDv7 | — | | thường | |
| `level` | enum | — | | thường | `private` · `link_only` · `public` |
| `shareUrl` | string | ✔ | `level = private` | nhạy cảm | https; khoá xem chuyến |
| `visibleParts` | enum[] | — | | thường | Mảng rỗng khi `private` |
| `canShare` | boolean | — | | thường | `false` khi chưa có lịch trình |
| `cannotShareReason` | enum \| null | ✔ | `canShare = true` | thường | `no_itinerary` |
| `post` | `SharePost` | ✔ | Chưa đăng | thường | §3.2 |
| `tripEnded` | boolean | — | | thường | Chuyến đã kết thúc |
| `warnings` | string[] | — | | thường | Chỉ có ở response của §2.2; `trip_not_ended` |
| `updatedAt` | ISO UTC | — | | thường | |

### 3.2 `SharePost`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | Mã bài ở nhóm E |
| `caption` | string | ✔ | Chưa viết | PII | ≤ 500 ký tự |
| `status` | enum | — | | thường | `visible` · `hidden` (bị quản trị ẩn) |
| `publishedAt` | ISO UTC | — | | thường | |

### Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `level` | `private` Riêng tư · `link_only` Chỉ link · `public` Công khai | FR-CD-48 |
| `visibleParts[]` | `itinerary` lịch trình · `cost` chi phí · `map` bản đồ · `memories` kỷ niệm | AC-CD-48.3 `[Sang chốt 17/12/2026 — CQ-D12]` |
| `cannotShareReason` | `no_itinerary` chưa có lịch trình | AC-CD-48.5 |
| `SharePost.status` | `visible` · `hidden` | FR-QT-80 |

App gặp giá trị lạ: README §1.1.

### Vòng đời

| Từ | Sang | Do việc gì |
|---|---|---|
| `private` | `link_only`, `public` | §2.2, tạo link mới |
| `link_only` | `public`, `private` | §2.2; về `private` thu hồi link và gỡ bài |
| `public` | `link_only`, `private` | §2.2; về `link_only` gỡ bài, giữ link |
| Chưa có bài | Có bài | §2.3 |
| Có bài | Chưa có bài | §2.4, hoặc đổi mức khỏi `public` |

### Lỗi theo trường

Dùng khuôn `fieldErrors` của [trip.md](trip.md) §3.

### Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Mức chia sẻ, token | Nhạy cảm | Cơ sở dữ liệu Backend | Tới khi về Riêng tư hoặc xoá chuyến | Xoá cùng chuyến nếu là Chủ chuyến |
| Bài Khám phá | PII | Cơ sở dữ liệu Backend | Tới khi gỡ hoặc xoá chuyến | Xoá cùng chuyến |

## 4. Mã lỗi

Mã chung: README §1.3. `TRIP_NOT_FOUND`, `TRIP_NOT_OWNER`: [trip.md](trip.md) §4.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `SHARE_ITINERARY_REQUIRED` | 422 | Chuyến chưa có lịch trình nên chưa chia sẻ được. | This trip has no itinerary yet, so it can't be shared. | Hiện RD-14g |
| `SHARE_LEVEL_NOT_PUBLIC` | 409 | Cần chuyển chuyến sang Công khai trước khi đăng. | Set the trip to Public before posting. | Hướng dẫn đổi mức |
| `SHARE_POST_NOT_FOUND` | 404 | Chuyến này chưa có bài trên Khám phá. | This trip has no post on Explore. | Tải lại |
| `SHARE_LINK_REVOKED` | 404 | Link cũ không mở được nữa. | This link no longer works. | Báo (AC-CD-48.2), ở nhóm E |
| `SHARE_VALIDATION_FAILED` | 422 (fieldError) | Thông tin chia sẻ chưa hợp lệ. | Invalid sharing settings. | Hiện dưới ô |
| `SHARE_VERSION_CONFLICT` | 409 | Cài đặt chia sẻ vừa đổi ở thiết bị khác. | Sharing settings changed on another device. | Tải lại §2.1 |

## 5. Mock

Bearer `mock:user-a` (Chủ chuyến), `mock:viewer` (Người xem). Chuyến `…0b0001` có lịch; chuyến `…0b0002` chưa có lịch.

| Đầu vào | Kết quả |
|---|---|
| `GET …/share` chuyến mới | `level = private`, `shareUrl = null`, `canShare = true` |
| `GET …/share` chuyến `…0b0002` | `canShare = false`, `cannotShareReason = no_itinerary` |
| `PUT …/share` `link_only` trên `…0b0002` | `422 SHARE_ITINERARY_REQUIRED` |
| `PUT …/share` `public` trên chuyến chưa kết thúc | `200`, `warnings = ["trip_not_ended"]` |
| `PUT …/share` `private` rồi `link_only` | `shareUrl` hai lần khác nhau |
| `PUT …/share/post` khi `level = link_only` | `409 SHARE_LEVEL_NOT_PUBLIC` |
| `PUT …/share` với `mock:viewer` | `403 TRIP_NOT_OWNER` |
| `GET /s/{token bất kỳ}` | `200`, cùng một trang |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm D phần 3: ba mức chia sẻ, link, phần cho xem, đăng và gỡ bài Khám phá, trang web chờ. Nguồn: PRD v0.8 FR-CD-48; ghi rõ FR-CD-49, 50, 51 không có API. Chờ duyệt | Chưa. Endpoint mới; trang web chờ là việc ngoài `/api` của Backend |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-D11 | Người sửa, người xem có thấy `shareUrl` không | §2.1 | **Đã chốt 17/12/2026 như bản nháp:** Có khi `level` khác `private` (để họ chia sẻ tiếp), nhưng không đổi mức |
| CQ-D12 | Danh sách phần cho xem (RD-14c vẽ gì); `itinerary` bắt buộc; ghi chú, khoản chi từng người không bao giờ chia sẻ; chống ghi đè bằng `version`; gỡ bài có đổi mức không | §2.2, §2.4 | **Đã chốt 17/12/2026 như bản nháp:** Bốn phần `itinerary`, `cost`, `map`, `memories`; `itinerary` bắt buộc; chống ghi đè bằng `updatedAt`; gỡ bài giữ mức |
| CQ-D13 | "Mở app" từ link chia sẻ truyền token cho app bằng cách nào | §2.5, [collab.md](collab.md) §2.3 | **Đã chốt 17/12/2026: dùng App Links** (https, `assetlinks.json`); đảo OQ-23 (15/12/2026) và rule 02, cần ADR và sửa rule 02 trước khi dựng. Khác đề xuất đường riêng của app |
