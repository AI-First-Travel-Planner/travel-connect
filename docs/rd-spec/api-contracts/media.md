---
version: v0.2-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-NN-87 · NFR-03 · R-09.7 · TECH-ARCHITECTURE v0.3 §4.8
calls_ai: no
---
# media.md — Dịch vụ ảnh dùng chung: tải ảnh lên, kiểm, cấp `mediaId` (nhóm D, phần 7)

> Contract giữa app Android và Backend cho việc **tải một ảnh lên** để dùng ở nhiều nơi: ảnh bìa chuyến, ảnh kỷ niệm, ảnh hoá đơn, ảnh gửi cho La Cà, ảnh bài check-in, ảnh đại diện, ảnh trong tin nhắn và ảnh đóng góp địa điểm (nhóm E). Mọi file khác chỉ nhận **`mediaId`**, không bao giờ nhận byte ảnh.
> Luồng: app xin tải lên → Backend cấp chữ ký → app tải thẳng lên kho ảnh → app báo xong → Backend kiểm lại và kiểm nội dung → app lấy `mediaId` đem gắn vào chuyến, khoản chi, tin nhắn. Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Contract này không gọi AI.** Nó gọi **kho ảnh bên ngoài** (Cloudinary, Sang chốt 16/12/2026) và dịch vụ kiểm nội dung ảnh của kho đó. Ảnh người dùng chụp là dữ liệu cá nhân; dữ liệu gửi ra ngoài khai ở §3.4 để phục vụ khai Data safety.
> **Phần này chạm ADR đã chốt:** app tải ảnh thẳng lên kho ảnh là một ngoại lệ mới của "không gọi thẳng dịch vụ ngoài" (rule 09, ADR-E05/E06 chỉ ghi bản đồ và đăng nhập Google). Hard rule #6 không nới được: Sang đã chốt hướng tải thẳng (17/12/2026, CQ-M01) nhưng **ADR sửa ngoại lệ vẫn phải viết và duyệt trước khi Backend và app làm**.

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-NN-87 | Xử lý ảnh tải lên | Cấp chữ ký tải lên, kiểm dung lượng và định dạng, bỏ toạ độ GPS, kiểm nội dung, cấp `mediaId`, phát URL ảnh, xoá ảnh (§2.1 → §2.4) | Chọn ảnh trong máy hoặc chụp; **bỏ toạ độ GPS và EXIF trên máy trước khi tải** (CQ-M02); hiện tiến trình tải; báo "Ảnh quá 10 MB" hoặc "Ảnh này không phù hợp quy tắc cộng đồng" |
| FR-CD-42, 44 | Ảnh bìa, ảnh kỷ niệm | `mediaId` loại `trip_cover`, `trip_memory` ([trip-manage.md](trip-manage.md) §2.4, §2.10) | Cắt ảnh, bộ lọc, khung (nếu có) |
| FR-CD-57 | Ảnh hoá đơn | `mediaId` loại `receipt` ([receipt.md](receipt.md) §2.1, [expense.md](expense.md) §2.3) | Chụp hoá đơn |
| FR-LT-37 | Ảnh gửi La Cà | `mediaId` loại `assistant_attachment` ([assistant.md](assistant.md) §2.2) | Chọn ảnh, tối đa 3 |
| FR-KP-62, 68 | Ảnh bài check-in, ảnh đại diện | Loại `checkin` ([checkin.md](checkin.md) §2.2), `avatar` ([profile.md](profile.md) §2.4) | Bộ lọc, khung ảnh |
| FR-KP-72, 73 | Ảnh trong tin nhắn | Loại `chat_image` ([chat.md](chat.md) §2.5) | Chọn ảnh, một ảnh một tin |
| FR-KP-74, 75 | Ảnh đóng góp địa điểm | Loại `contribution` ([place.md](place.md) §2.9), tối đa 3 ảnh | Chọn ảnh |

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** domain `media`, tiền tố `/api/app/v1/media/`. Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2.
- **Ai tải được:** mọi người dùng đã đăng nhập. Ảnh **thuộc về người tải lên**; người khác gọi `mediaId` của người này nhận `404 MEDIA_NOT_FOUND`, như không tồn tại.
- **Quyền gắn ảnh** (chuyến, khoản chi, tin nhắn) do endpoint nhận `mediaId` kiểm, không do file này kiểm. Vd chỉ `owner`, `editor` đổi ảnh bìa.
- **Ba bước, không bỏ bước nào:**
  1. `POST /media/uploads` (§2.1): nhận `mediaId` và chữ ký.
  2. App **tải thẳng** byte ảnh lên địa chỉ trong chữ ký (không đi qua Backend).
  3. `POST /media/uploads/{mediaId}/complete` (§2.2): Backend kiểm lại ảnh có thật, đúng cỡ, đúng định dạng, rồi cho kiểm nội dung. Chỉ khi `status = ready` thì `mediaId` mới gắn được.
- **Loại ảnh (`kind`)** quyết định thư mục, có kiểm nội dung hay không, và endpoint nào được nhận:

| `kind` | Dùng ở | Kiểm nội dung | Ai thấy ảnh |
|---|---|---|---|
| `trip_cover` | [trip-manage.md](trip-manage.md) §2.4 | Có | Thành viên chuyến; người xem theo mức chia sẻ ([share.md](share.md)) |
| `trip_memory` | [trip-manage.md](trip-manage.md) §2.10 | Có | Như trên |
| `receipt` | [receipt.md](receipt.md) §2.1 · [expense.md](expense.md) §2.3 | Không | Người tải; thành viên chuyến khi ảnh đính kèm khoản chi |
| `assistant_attachment` | [assistant.md](assistant.md) §2.2 | Không | Người tải |
| `checkin` | [checkin.md](checkin.md) §2.2 | Có | Công khai theo mức xem của bài |
| `avatar` | [profile.md](profile.md) §2.4 | Có | Công khai |
| `chat_image` | [chat.md](chat.md) §2.5 | Có | Thành viên cuộc trò chuyện; người báo cáo tin đó với quản trị ([safety.md](safety.md) §2.6) |
| `contribution` | [place.md](place.md) §2.9 | Có | Người gửi; quản trị khi duyệt; ảnh của đóng góp được nhận thì chuyển thành ảnh nơi |

  Kiểm nội dung theo AC-NN-87.3 (ảnh công khai) và NFR-03 ("kiểm nội dung trước khi công khai"). Ảnh bìa và ảnh kỷ niệm cũng kiểm vì có thể lộ ra ngoài chuyến qua trang chia sẻ. Sang chốt 17/12/2026 (CQ-M03): kiểm mọi loại trừ `receipt` và `assistant_attachment`, một luồng duy nhất cho app.
- **Giới hạn** (AC-NN-87.1, 87.2, NFR-03): tối đa **10 MB** mỗi ảnh (10.485.760 byte); định dạng JPEG, PNG, WebP, HEIC, HEIF; **toạ độ GPS và dữ liệu EXIF khác bị bỏ hai lần**: trên máy trước khi tải (việc của app, CQ-M02), và ở kho ảnh khi nhận, phòng ảnh còn sót `[chờ xác nhận — CQ-M04]`. Ảnh được thu nhỏ cạnh dài tối đa 2.048 px.
- **Hạn dùng:** chữ ký tải lên có hiệu lực 15 phút; ảnh đã tải mà **chưa gắn vào đâu** bị xoá sau 24 giờ `[chờ xác nhận — CQ-M05]`.
- **URL ảnh:** Backend sinh URL khi trả dữ liệu, ảnh chỉ phát qua URL có ký (kiểu `authenticated`). **App không lưu URL lâu dài**; cần ảnh thì lấy lại từ endpoint của đối tượng chứa ảnh. URL có hết hạn không còn chờ kiểm gói Cloudinary `[chờ xác nhận — CQ-M06]`.
- **Giữ ảnh theo đối tượng:** một ảnh có thể được nhiều đối tượng cùng giữ (vd ảnh hoá đơn giữ bởi lượt quét rồi khoản chi). Ảnh bị xoá khi **không còn đối tượng nào giữ** (§3.3).
- **Giới hạn tần suất:** `429 COMMON_RATE_LIMITED` + `Retry-After`; mức tạm 60 lượt xin tải lên mỗi giờ mỗi người `[chờ xác nhận — OQ-12]`.

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Ảnh (`MediaObject`) | Một tệp ảnh đã đăng ký với Backend, có `mediaId`, loại, trạng thái |
| Chữ ký tải lên (`upload`) | Địa chỉ và tham số Backend ký sẵn để app tải thẳng một ảnh lên kho; hết hạn sau 15 phút |
| Tham chiếu ảnh (`MediaRef`) | Dạng ảnh trả trong dữ liệu của file khác: `{ mediaId, url, thumbUrl, width, height }` |
| Kiểm nội dung | Dịch vụ của kho ảnh xét ảnh có vi phạm quy tắc cộng đồng không; kết quả đến sau vài giây |
| Giữ ảnh | Việc một đối tượng (kỷ niệm, khoản chi, tin nhắn…) đang dùng ảnh đó |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Đổi ảnh bìa | RD-11e | §2.1 → tải lên kho → §2.2 → (§2.3 nếu `processing`) → [trip-manage.md](trip-manage.md) §2.4 |
| Thêm ảnh kỷ niệm | RD-11i | Như trên, mỗi ảnh một vòng → [trip-manage.md](trip-manage.md) §2.10 |
| Chụp hoá đơn | RD-54b, 54c | §2.1 → tải lên → §2.2 (không kiểm nội dung nên `ready` ngay) → [receipt.md](receipt.md) §2.1 |
| Đính kèm ảnh hoá đơn khi hết lượt quét | RD-54h | Như trên → [expense.md](expense.md) §2.3 với `receiptMediaId` |
| Gửi ảnh cho La Cà | RD-51 | §2.1 → tải lên → §2.2 → [assistant.md](assistant.md) §2.2 với `attachments` |
| Bỏ ảnh vừa chọn trước khi gửi | Các màn trên | §2.4 |
| Ảnh bị từ chối | Các màn trên | §2.2 hoặc §2.3 trả `rejected`; app báo và cho bỏ ảnh đó |

## 2. Endpoint

### 2.0 Đối chiếu backend staging (22/12/2026)

| § | Staging | Ghi chú |
|---|---|---|
| 2.1 đến 2.4 | Có đủ | Theo `media-api.md` v0.1.1 (đã ký, spike ADR-E11). `MediaObject` staging: `mediaId, kind, status, moderation, rejectionReason, failureReason, contentType, sizeBytes, width, height, url, thumbUrl, …` |
| Gắn ảnh | Chưa có | Ảnh đại diện, check-in, bìa chuyến, kỷ niệm, hoá đơn, chat: endpoint gắn ảnh nằm ở contract của đối tượng, chưa có (`media-api.md` §1.2) |

Khi vênh, theo contract đã ký.


### 2.1 `POST /api/app/v1/media/uploads` — xin chữ ký để tải một ảnh lên

- **Mục đích:** đăng ký một ảnh sắp tải lên, nhận `mediaId` và chữ ký để tải thẳng lên kho ảnh.
- **Phủ:** AC-NN-87.1, 87.2 · NFR-03 · AC-CD-42.2, 44.2, 57.5.
- **Màn gọi và luồng:** ngay sau khi người dùng chọn hoặc chụp ảnh, ở mọi màn có ảnh (§1.4).
- **Auth:** Bearer.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `kind` | enum | ✔ | `trip_cover` · `trip_memory` · `receipt` · `assistant_attachment` · `checkin` · `avatar` · `chat_image` · `contribution` | thường | Ảnh dùng làm gì |
| body | `contentType` | string | ✔ | `image/jpeg` · `image/png` · `image/webp` · `image/heic` · `image/heif` `[chờ xác nhận — CQ-M04]` | thường | Định dạng tệp |
| body | `sizeBytes` | integer | ✔ | 1 tới 10.485.760 | thường | Dung lượng app khai; Backend kiểm lại ở §2.2 |

```json
{ "kind": "trip_cover", "contentType": "image/jpeg", "sizeBytes": 2483201 }
```

- **Response `201`:** `MediaObject` (§3.1) với `status = awaiting_upload`, kèm `upload` (§3.2).

```json
{ "success": true, "data": {
  "mediaId": "01900000-0000-7000-8000-0000000e0101", "kind": "trip_cover", "status": "awaiting_upload",
  "moderation": "pending", "rejectionReason": null, "contentType": "image/jpeg", "sizeBytes": 2483201,
  "width": null, "height": null, "url": null, "thumbUrl": null,
  "createdAt": "2027-01-10T13:00:00Z", "readyAt": null,
  "upload": {
    "url": "https://api.example-storage.test/v1_1/example-cloud/image/upload", "method": "POST", "fileField": "file",
    "fields": { "api_key": "123456789012345", "timestamp": "1799845200", "signature": "d41d8cd98f00b204e9800998ecf8427e",
                "folder": "afp/prod/01900000-0000-7000-8000-000000000a01/trip_cover", "type": "authenticated" },
    "expiresAt": "2027-01-10T13:15:00Z" } } }
```

- **Quy tắc nghiệp vụ:**
  1. Backend chỉ ký cho đúng một ảnh: thư mục theo tài khoản và `kind`, kiểu phát `authenticated`, danh sách định dạng cho phép, cỡ tối đa, giảm cỡ và bỏ GPS ngay khi nhận (TECH-ARCHITECTURE §4.8 mục 1, 2). Các tham số này **khoá cứng trong chữ ký**; app đổi một tham số là kho từ chối.
  2. **App gửi `upload.fields` nguyên văn**, không đọc, không sửa, không giả định tên tham số nào (đổi nhà cung cấp kho ảnh chỉ đổi nội dung `fields`, không đổi contract). Tải bằng `multipart/form-data`: `fields` rồi trường `fileField` chứa byte ảnh.
  3. `api_secret` của kho ảnh **không bao giờ** rời Backend.
  4. `moderation` ở bước này là `pending` với loại có kiểm, `not_required` với `receipt` và `assistant_attachment`.
  5. Ảnh ở `awaiting_upload` quá 24 giờ bị xoá (§1.2).
  6. Chữ ký hết hạn trước khi tải xong: app xin lại bằng `Idempotency-Key` mới, không dùng lại chữ ký cũ. Ảnh cũ ở `awaiting_upload` tự bị dọn.
  7. **App bỏ GPS và EXIF trên máy trước khi gọi §2.1** (CQ-M02), để toạ độ không bao giờ rời máy. Backend không kiểm được việc này; kho ảnh vẫn bỏ lần nữa (quy tắc 1). Dùng package nào để bỏ chưa chọn: xem CQ-M02.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `MEDIA_TOO_LARGE` | 422 | `sizeBytes` lớn hơn 10.485.760 | Báo "Ảnh quá 10 MB", không tải |
| `MEDIA_TYPE_UNSUPPORTED` | 422 | `contentType` ngoài danh sách | Báo định dạng chưa hỗ trợ |
| `COMMON_VALIDATION_FAILED` | 422 | `kind` không có, thiếu field. `fieldErrors` tại `kind`, `contentType`, `sizeBytes` | |
| `COMMON_RATE_LIMITED` | 429 | Xin quá nhiều lần. `Retry-After` | Chờ rồi thử lại |
| `COMMON_IDEMPOTENCY_KEY_REQUIRED`, `COMMON_IDEMPOTENCY_IN_PROGRESS` | 400, 409 | | Như [trip.md](trip.md) §2.2 |

- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng `mediaId` và **cùng chữ ký** (không cấp lần hai). `Idempotency-Key` mới ⇒ ảnh mới, chữ ký mới.
- **Dữ liệu và quyền riêng tư:** chữ ký là bí mật ngắn hạn, không ghi log. Tên tệp gốc trên máy **không** gửi và không lưu (có thể chứa tên người, địa điểm).
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có module `media`, chưa có kho ảnh (TECH-ARCHITECTURE v0.3 §4.8).
- **Câu hỏi mở:** CQ-M04, OQ-12. CQ-M01, CQ-M02 đã chốt hướng, còn việc ADR và chọn package (§7).

### 2.2 `POST /api/app/v1/media/uploads/{mediaId}/complete` — báo đã tải xong, kiểm ảnh

- **Mục đích:** báo cho Backend ảnh đã nằm ở kho; Backend kiểm lại rồi cho kiểm nội dung (nếu loại ảnh cần).
- **Phủ:** AC-NN-87.1 → 87.3 · NFR-03.
- **Màn gọi và luồng:** ngay sau khi tải thẳng lên kho thành công.
- **Auth:** Bearer; người đã xin ở §2.1.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:** thân `{}`. Backend biết ảnh nào từ `mediaId`; app không gửi lại tên tệp hay mã của kho.
- **Response `200`:** `MediaObject` (§3.1), không có `upload`.
  - Loại **không** kiểm nội dung (`receipt`, `assistant_attachment`): `status = ready` ngay, có `url`, `thumbUrl`, `width`, `height`.
  - Loại có kiểm: `status = processing`, `moderation = pending`; app hỏi §2.3 mỗi 2 giây.

```json
{ "success": true, "data": {
  "mediaId": "01900000-0000-7000-8000-0000000e0101", "kind": "trip_cover", "status": "processing",
  "moderation": "pending", "rejectionReason": null, "contentType": "image/jpeg", "sizeBytes": 2483201,
  "width": null, "height": null, "url": null, "thumbUrl": null,
  "createdAt": "2027-01-10T13:00:00Z", "readyAt": null } }
```

- **Quy tắc nghiệp vụ:**
  1. Backend kiểm bằng Admin API của kho ảnh: ảnh có thật, thuộc đúng thư mục, định dạng, dung lượng thật. **Dung lượng và định dạng thật mới là căn cứ**, không phải `sizeBytes` app khai. Ảnh vượt 10 MB hoặc sai định dạng: xoá khỏi kho, `status = rejected`, `rejectionReason = too_large` hoặc `unsupported_type`.
  2. Ảnh không đọc được (hỏng, không phải ảnh): `status = rejected`, `rejectionReason = unreadable_image`.
  3. Kiểm nội dung không đạt: `status = rejected`, `rejectionReason = moderation_failed`; ảnh bị xoá khỏi kho. App báo **"Ảnh này không phù hợp quy tắc cộng đồng"** và cho bỏ ảnh đó (AC-NN-87.3, OQ-27 đã chốt 15/12: chặn lúc đăng, báo rõ, bỏ ảnh rồi đăng).
  4. Kiểm nội dung quá 60 giây chưa có kết quả: `status = failed`, ảnh bị xoá; app cho chọn lại `[chờ xác nhận — CQ-M05]`. Không tự coi là đạt.
  5. Gọi §2.2 khi ảnh đã `ready` hoặc `rejected`: trả lại đúng `MediaObject` đó, không kiểm lại.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `MEDIA_NOT_FOUND` | 404 | Không có ảnh, ảnh của người khác, hoặc đã bị dọn | Xin tải lên lại |
| `MEDIA_UPLOAD_MISSING` | 409 | Chưa thấy tệp ở kho (tải chưa xong, hoặc chữ ký hết hạn) | Tải lại; hết hạn thì xin chữ ký mới |
| `COMMON_IDEMPOTENCY_KEY_REQUIRED`, `COMMON_IDEMPOTENCY_IN_PROGRESS` | 400, 409 | | Như [trip.md](trip.md) §2.2 |

  Ảnh bị từ chối **không** trả lỗi HTTP: đó là kết quả bình thường, trả `200` với `status = rejected`, để app hiện một trạng thái duy nhất cho mọi nguyên nhân.
- **Gọi lại và đồng thời:** gọi lại an toàn (quy tắc 5).
- **Dữ liệu và quyền riêng tư:** ảnh gửi nhà cung cấp kiểm nội dung (§3.4). Không ghi log nội dung ảnh.
- **Khác GĐ1:** **endpoint mới**.
- **Câu hỏi mở:** CQ-M05.

### 2.3 `GET /api/app/v1/media/{mediaId}` — trạng thái ảnh

- **Mục đích:** app hỏi 2 giây một lần khi `processing`; lấy `url` mới của một ảnh mình đã tải.
- **Phủ:** AC-NN-87.3 · NFR-09.
- **Màn gọi và luồng:** sau §2.2 khi `status = processing`; hiện vòng chờ ngắn "Đang kiểm tra ảnh".
- **Auth:** Bearer; người đã tải ảnh.
- **Response `200`:** `MediaObject` (§3.1), không có `upload`.

```json
{ "success": true, "data": {
  "mediaId": "01900000-0000-7000-8000-0000000e0101", "kind": "trip_cover", "status": "ready",
  "moderation": "passed", "rejectionReason": null, "contentType": "image/jpeg", "sizeBytes": 2483201,
  "width": 2048, "height": 1365,
  "url": "https://cdn.example.test/afp/trip_cover/e0101.jpg", "thumbUrl": "https://cdn.example.test/afp/trip_cover/e0101_t.jpg",
  "createdAt": "2027-01-10T13:00:00Z", "readyAt": "2027-01-10T13:00:04Z" } }
```

- **Quy tắc nghiệp vụ:** chỉ trả ảnh của chính người gọi. Ảnh của đối tượng khác (kỷ niệm của người khác trong chuyến) lấy URL ở endpoint của đối tượng đó, không ở đây. `url`, `thumbUrl` chỉ có khi `ready`.
- **Lỗi:** `MEDIA_NOT_FOUND` 404.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** URL ký, coi là bí mật vừa phải; không ghi log.
- **Khác GĐ1:** **endpoint mới**.
- **Câu hỏi mở:** CQ-M06.

### 2.4 `DELETE /api/app/v1/media/{mediaId}` — bỏ một ảnh chưa dùng

- **Mục đích:** người dùng chọn ảnh rồi đổi ý trước khi gắn vào đâu; hoặc ảnh bị từ chối cần dọn.
- **Phủ:** R-09.7 · AC-CD-44.2.
- **Màn gọi và luồng:** nút bỏ ảnh ở bước chọn ảnh của các màn §1.4. **Không** dùng để xoá ảnh đã gắn: ảnh đã gắn xoá bằng endpoint của đối tượng chứa nó (vd xoá kỷ niệm, [trip-manage.md](trip-manage.md) §2.12).
- **Auth:** Bearer; người đã tải ảnh.
- **Header:** `Authorization`.
- **Response `200`:** `{ "mediaId": "…", "deleted": true }`.
- **Quy tắc nghiệp vụ:**
  1. Chỉ xoá được ảnh **không còn đối tượng nào giữ** (§3.3). Ảnh đang được giữ trả `409 MEDIA_IN_USE`.
  2. Xoá là xoá cả bản gốc và bản biến đổi ở kho, chạy nền sau khi ghi (TECH-ARCHITECTURE §4.8 mục 5). URL đã phát ra hết dùng được `[chờ xác nhận — CQ-M06]`.
- **Lỗi:** `MEDIA_NOT_FOUND` 404 · `MEDIA_IN_USE` 409.
- **Gọi lại và đồng thời:** gọi lại ⇒ `404`; app coi là đã xoá.
- **Dữ liệu và quyền riêng tư:** xoá hẳn.
- **Khác GĐ1:** **endpoint mới**.

## 3. Mô hình dữ liệu

### 3.1 `MediaObject`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `mediaId` | UUIDv7 | — | | thường | Mã ảnh; thứ duy nhất các file khác nhận |
| `kind` | enum | — | | thường | `trip_cover` · `trip_memory` · `receipt` · `assistant_attachment` · `checkin` · `avatar` · `chat_image` · `contribution` |
| `status` | enum | — | | thường | `awaiting_upload` · `processing` · `ready` · `rejected` · `failed` |
| `moderation` | enum | — | | thường | `not_required` · `pending` · `passed` · `failed` |
| `rejectionReason` | enum | ✔ | Không bị từ chối | thường | `too_large` · `unsupported_type` · `unreadable_image` · `moderation_failed` |
| `contentType` | string | — | | thường | Như lúc xin |
| `sizeBytes` | integer | — | | thường | Khai lúc xin; sau §2.2 là dung lượng thật |
| `width`, `height` | integer | ✔ | Chưa `ready` | thường | Pixel sau khi thu nhỏ |
| `url` | string | ✔ | Chưa `ready` | PII | URL ký, `https`; **không lưu lâu** |
| `thumbUrl` | string | ✔ | Chưa `ready` | PII | Ảnh nhỏ cho danh sách |
| `createdAt` | ISO UTC | — | | thường | |
| `readyAt` | ISO UTC | ✔ | Chưa `ready` | thường | |
| `upload` | `Upload` | ✔ | Chỉ có ở §2.1 | bí mật | §3.2 |

`MediaRef` (dạng ảnh trả trong dữ liệu của file khác) là tập con `{ mediaId, url, thumbUrl, width, height }`. Các file khác có thể đặt tên field theo ngữ cảnh (`photoUrl`, `thumbUrl`, `coverImageUrl`, `imageUrl`); giá trị là cùng loại URL ký của file này.

### 3.2 `Upload`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `url` | string | — | | thường | Địa chỉ app tải thẳng lên |
| `method` | string | — | | thường | `POST` |
| `fileField` | string | — | | thường | Tên trường chứa byte ảnh trong `multipart/form-data` |
| `fields` | object (chuỗi → chuỗi) | — | | bí mật | Tham số đã ký; app gửi nguyên văn, không đọc |
| `expiresAt` | ISO UTC | — | | thường | Quá giờ này chữ ký vô hiệu (15 phút) |

### 3.3 Giữ ảnh và dọn ảnh

| Tình huống | Điều xảy ra |
|---|---|
| Ảnh `awaiting_upload` quá 24 giờ | Xoá `[chờ xác nhận — CQ-M05]` |
| Ảnh `ready` nhưng chưa gắn đối tượng nào quá 24 giờ | Xoá |
| Ảnh `rejected`, `failed` | Đã xoá khỏi kho ngay; bản ghi giữ 24 giờ cho app hỏi §2.3 rồi xoá |
| Đối tượng giữ ảnh bị xoá (kỷ niệm, bìa cũ, khoản chi, cuộc trò chuyện) | Bỏ giữ; hết đối tượng giữ thì xoá ảnh trong vòng 7 ngày `[Sang chốt 17/12/2026 — CQ-D02]` |
| Đổi ảnh bìa | Ảnh bìa cũ hết người giữ, bị xoá |
| Xoá chuyến, xoá tài khoản | Xoá hết ảnh liên quan trong vòng 7 ngày |

### Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `MediaObject.kind` | `trip_cover` ảnh bìa · `trip_memory` ảnh kỷ niệm · `receipt` ảnh hoá đơn · `assistant_attachment` ảnh gửi La Cà · `checkin` ảnh bài check-in · `avatar` ảnh đại diện · `chat_image` ảnh trong tin nhắn · `contribution` ảnh đóng góp địa điểm | §1.2 |
| `MediaObject.status` | `awaiting_upload` chờ tải lên · `processing` đang kiểm nội dung · `ready` dùng được · `rejected` bị từ chối · `failed` kiểm không xong | AC-NN-87.3 |
| `MediaObject.moderation` | `not_required` loại ảnh không kiểm · `pending` chờ kiểm · `passed` đạt · `failed` không đạt | NFR-03 |
| `MediaObject.rejectionReason` | `too_large` quá 10 MB · `unsupported_type` sai định dạng · `unreadable_image` hỏng · `moderation_failed` không phù hợp quy tắc cộng đồng | AC-NN-87.2, 87.3 |

App gặp giá trị lạ ở `kind`, `status`, `moderation`: README §1.1. Riêng `status` lạ, app coi như `processing` và hỏi tiếp tối đa 60 giây.

### Vòng đời

| Từ | Sang | Do việc gì |
|---|---|---|
| (không có) | `awaiting_upload` | §2.1 |
| `awaiting_upload` | `processing` | §2.2, loại có kiểm nội dung |
| `awaiting_upload` | `ready` | §2.2, loại không kiểm nội dung |
| `awaiting_upload` | `rejected` | §2.2, quá cỡ, sai định dạng, ảnh hỏng |
| `processing` | `ready` | Kiểm đạt |
| `processing` | `rejected` | Kiểm không đạt |
| `processing` | `failed` | Quá 60 giây chưa có kết quả |
| `ready` | (xoá) | Hết đối tượng giữ, hoặc §2.4 |

### Lỗi theo trường

Dùng khuôn `fieldErrors` của [trip.md](trip.md) §3. Trường: `kind`, `contentType`, `sizeBytes`.

### 3.4 Dữ liệu gửi dịch vụ ngoài — khai Data safety

| Gửi cho | Gửi gì | Không gửi |
|---|---|---|
| Kho ảnh (Cloudinary) | Byte ảnh người dùng chọn; thư mục có `accountId` | Email, tên hiển thị, thông tin chuyến, vị trí thiết bị, tên tệp gốc |
| Dịch vụ kiểm nội dung ảnh của kho | Ảnh loại `trip_cover`, `trip_memory`, `checkin`, `avatar`, `chat_image`, `contribution` | Như trên; không gửi `receipt`, `assistant_attachment` |

Ảnh người dùng chụp có thể chứa khuôn mặt, biển số, tên người. App bỏ toạ độ GPS trên máy trước khi tải (CQ-M02), nên ảnh tới kho ảnh thường không còn GPS; kho ảnh bỏ thêm một lần ở bước giảm cỡ, phòng ảnh còn sót. Mục "ảnh và video" thuộc dữ liệu người dùng, **chia sẻ với bên thứ ba (kho ảnh)**, cần thêm vào khai Data safety (Luật 91/2025). Vùng lưu dữ liệu của kho ảnh: chờ kiểm gói (TECH-ARCHITECTURE §4.8).

### Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Byte ảnh | PII | Kho ảnh bên ngoài | Tới khi hết đối tượng giữ (§3.3) | Xoá trong vòng 7 ngày |
| Bản ghi `media_object` (mã, loại, trạng thái, người tải) | thường | Cơ sở dữ liệu Backend | Như ảnh, cộng 24 giờ với ảnh bị từ chối | Xoá |
| Chữ ký tải lên | bí mật | Không lưu, chỉ trả một lần | 15 phút | — |
| URL ký | PII | Không lưu; sinh khi trả dữ liệu | — | — |
| Kết quả kiểm nội dung | thường | Cơ sở dữ liệu Backend | Như bản ghi `media_object` | Xoá |

## 4. Mã lỗi

Mã chung: README §1.3. Các mã `MEDIA_*` dưới đây dùng ở mọi file nhận `mediaId` ([trip-manage.md](trip-manage.md), [receipt.md](receipt.md), [expense.md](expense.md), [assistant.md](assistant.md)).

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `MEDIA_NOT_FOUND` | 404 | Không tìm thấy ảnh này. Hãy chọn lại ảnh. | Photo not found. | Cho chọn lại; endpoint nhận `mediaId` cũng trả mã này khi ảnh của người khác |
| `MEDIA_NOT_READY` | 409 | Ảnh chưa xử lý xong. Hãy đợi một chút rồi thử lại. | The photo isn't ready yet. | Chờ §2.3 tới `ready` rồi gắn lại. Chỉ trả ở endpoint gắn ảnh |
| `MEDIA_KIND_MISMATCH` | 422 | Ảnh này không dùng được ở đây. Hãy chọn lại ảnh. | This photo can't be used here. | Ảnh khác loại endpoint cần; lỗi app, chọn lại. Chỉ trả ở endpoint gắn ảnh |
| `MEDIA_REJECTED` | 422 | Ảnh này không phù hợp quy tắc cộng đồng. | This photo doesn't meet our community guidelines. | Bỏ ảnh, cho chọn ảnh khác. Trả ở endpoint gắn ảnh khi ảnh `rejected`; nếu `rejectionReason` khác `moderation_failed` thì dùng câu của lý do đó |
| `MEDIA_TOO_LARGE` | 422 | Ảnh quá 10 MB. Hãy chọn ảnh nhỏ hơn. | The photo is over 10 MB. | Không tải; cho chọn lại |
| `MEDIA_TYPE_UNSUPPORTED` | 422 | Định dạng ảnh này chưa được hỗ trợ. | This photo format isn't supported. | Cho chọn lại |
| `MEDIA_UPLOAD_MISSING` | 409 | Chưa nhận được ảnh. Hãy tải lại. | We haven't received the photo yet. | Tải lại; hết hạn chữ ký thì xin mới |
| `MEDIA_IN_USE` | 409 | Ảnh đang được dùng, không thể xoá ở đây. | This photo is in use. | Xoá ở nơi đang dùng ảnh |

## 5. Mock

Bearer `mock:user-a`, `mock:user-b` (ảnh của `user-a` gọi bằng `user-b` ⇒ `404 MEDIA_NOT_FOUND`). Mỗi kiểm nội dung mất 2 giây. Địa chỉ tải lên giả: `upload.url` là địa chỉ mock nhận mọi tệp.

| Đầu vào | Kết quả |
|---|---|
| §2.1 `kind = trip_cover`, `sizeBytes = 2483201` | `201`, `awaiting_upload`, `moderation = pending` |
| §2.1 `kind = receipt` | `201`, `moderation = not_required` |
| §2.1 `sizeBytes = 10485761` | `422 MEDIA_TOO_LARGE` |
| §2.1 `contentType = application/pdf` | `422 MEDIA_TYPE_UNSUPPORTED` |
| §2.2 ảnh `trip_cover`, tải lên đủ | `200`, `processing`; 2 giây sau §2.3 trả `ready`, `moderation = passed` |
| §2.2 ảnh `receipt` | `200`, `ready` ngay |
| §2.2 khi chưa tải tệp lên mock | `409 MEDIA_UPLOAD_MISSING` |
| §2.2 với `mediaId` kết thúc `…0f01` | `rejected`, `rejectionReason = moderation_failed` |
| §2.2 với `mediaId` kết thúc `…0f02` | `rejected`, `rejectionReason = too_large` |
| §2.2 với `mediaId` kết thúc `…0f03` | `failed` sau 3 giây |
| §2.4 ảnh chưa gắn | `200`, `deleted = true`; gọi lại `404` |
| §2.4 ảnh đang gắn | `409 MEDIA_IN_USE` |
| Gắn ảnh `rejected` vào endpoint khác | `422 MEDIA_REJECTED` |
| Gắn ảnh đang `processing` | `409 MEDIA_NOT_READY` |
| Gắn ảnh loại `receipt` làm ảnh bìa | `422 MEDIA_KIND_MISMATCH` |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.2-draft | 22/12/2026 | Đối chiếu backend staging (Sang chốt 22/12/2026): bốn endpoint đã có, khớp `media-api.md` v0.1.1; ghi các chỗ gắn ảnh chưa có. Không đổi đường dẫn | Không. Theo contract đã ký trên staging |
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm D phần 7: xin chữ ký tải ảnh, báo xong và kiểm, trạng thái, xoá ảnh chưa dùng; mã `MEDIA_*` dùng chung. Nguồn: PRD v0.8 FR-NN-87, NFR-03; TECH-ARCHITECTURE v0.3 §4.8. Chờ duyệt | Chưa. Endpoint mới; **app tải thẳng lên kho ảnh bên ngoài cần ADR** (rule 09); cần khai Data safety mục ảnh |
| v0.1-draft | 17/12/2026 | Nhóm E: thêm loại ảnh `chat_image`, `contribution`; nối `checkin`, `avatar` tới checkin.md, profile.md | Chưa. Additive |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-M01 | App tải thẳng lên kho ảnh là ngoại lệ mới của "chỉ qua Backend" (rule 09, ADR-E05/E06) | §2.1, §2.2 | **Đã chốt hướng 17/12/2026 (Sang): tải thẳng lên Cloudinary.** Còn việc: viết và duyệt ADR sửa ngoại lệ trước khi làm (hard rule #6) |
| CQ-M02 | Bỏ toạ độ GPS ở đâu | §1.2, §2.1, §3.4 | **Đã chốt 17/12/2026 (Sang): cả trên máy lẫn ở kho ảnh.** Còn việc: chọn package bỏ GPS và EXIF trên máy; theo 00-authority §C cùng lượt phải ghim version, thêm một dòng vào `02-tech-stack.md`, nêu license và tình trạng bảo trì. Chưa chọn package, chưa sửa rule 02 |
| CQ-M03 | Kiểm nội dung loại ảnh nào (mỗi ảnh tốn một lượt kiểm) | §1.2 | **Đã chốt 17/12/2026 (Sang):** mọi loại trừ `receipt`, `assistant_attachment` |
| CQ-M04 | Danh sách định dạng (có HEIC, HEIF không), cạnh dài tối đa 2.048 px, "10 MB" là 10.485.760 byte | §1.2, §2.1 | Như đã ghi |
| CQ-M05 | Chữ ký 15 phút; ảnh chưa gắn xoá sau 24 giờ; kiểm nội dung quá 60 giây là `failed` | §1.2, §2.2, §3.3 | Như đã ghi |
| CQ-M06 | URL ký có tự hết hạn không (theo tài liệu Cloudinary thường không; hạn theo URL có thể nằm ở gói trả phí, chưa thử) | §1.2, §2.3, §2.4 | Không hết hạn; ẩn hoặc xoá ảnh thì đổi sang `private` để URL cũ hết dùng (TECH-ARCHITECTURE §4.8 mục 4) |
| OQ-12 | Giới hạn tần suất xin tải lên | §1.2 | Mở, tạm 60 lượt mỗi giờ mỗi người |
