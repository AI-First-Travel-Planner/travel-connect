---
version: v0.1-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-KP-65 · R-12.1 · AC-LT-30.2 · BR-01
calls_ai: no
---
# search.md — Tìm tổng hợp (nhóm E, phần 9)

> Contract giữa app Android và Backend cho **một ô tìm** trả người, bài check-in, lịch trình chia sẻ, địa điểm, chỗ ở, tour và sự kiện; gõ không dấu; **tìm gần đây**. Màn: RD-04.
> Tìm nơi để **thêm vào lịch** là việc khác, ở [itinerary.md](itinerary.md) §2.2. Mở một kết quả thì đi tới endpoint chi tiết của loại đó. Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Contract này không gọi AI.**

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-KP-65 | Tìm tổng hợp | Gợi ý và tìm gần đây (§2.1); kết quả (§2.2); lưu, xoá tìm gần đây (§2.3 đến §2.5) | Ô nhập, ngừng gõ 300 ms rồi mới gọi, thẻ lọc loại, mở kết quả |

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** domain `search` (`/api/app/v1/search/…`). Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2.
- **Tìm dùng `POST`** dù chỉ đọc, vì chữ gõ có thể là tên người; đưa vào thân để không rơi vào nhật ký truy cập của máy chủ. Backend **không ghi log** chữ tìm.
- **Gõ không dấu ra kết quả có dấu** (AC-KP-65.2, như AC-LT-30.2): Backend so khớp sau khi bỏ dấu tiếng Việt và không phân biệt hoa thường; `da nang` ra "Đà Nẵng", `d` và `đ` coi như nhau. Từ ngắn nhất để tìm là **2 ký tự**; dài nhất 80.
- **Bảy loại kết quả** (`type`): `person` người · `post` bài check-in · `trip_post` lịch trình chia sẻ · `place` nơi tham quan và quán ăn · `lodging` chỗ ở · `tour` tour · `event` sự kiện.
- **Chỉ trả cái người gọi được thấy:** bài và lịch trình theo mức xem ([profile.md](profile.md) §1.2); người, bài của người đã chặn nhau thì **không có** (AC-KP-65.4, R-12.1); bài đã ẩn ([safety.md](safety.md) §2.1), sự kiện đã ẩn hoặc kết thúc, tour ẩn: không có.
- **Tìm người** khớp `username` và `displayName`; kết quả chỉ là `AuthorRef`, không lộ gì thêm so với trang người ([profile.md](profile.md) §2.7). Người chưa đặt `username` vẫn tìm được theo tên hiển thị `[Sang chốt 17/12/2026 — CQ-E19]`.
- **Tìm gần đây** (AC-KP-65.3): lưu **khi người dùng mở một kết quả**, không lưu khi chỉ gõ. Tối đa 20 mục mỗi người, mới trước, bỏ trùng không phân biệt dấu và hoa thường. Lưu ở máy chủ để đồng bộ giữa máy; xoá khi xoá tài khoản `[Sang chốt 17/12/2026 — CQ-E19]`.

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Kết quả (`SearchHit`) | Một dòng kết quả, thuộc một trong bảy loại |
| Nhóm | Các kết quả cùng loại, hiện tối đa 3 dòng khi chưa lọc loại |
| Gợi ý | Vài từ khoá gợi ý lúc chưa gõ |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Mở ô tìm, chưa gõ | RD-04 | §2.1 |
| Gõ, chưa lọc loại | RD-04 | §2.2 không `type` → các nhóm |
| Chọn thẻ loại | RD-04 | §2.2 có `type`, cuộn thì tăng `offset` |
| Mở một kết quả | RD-04 | §2.3 (lưu tìm gần đây) → chi tiết: [place.md](place.md) §2.1, [event.md](event.md) §2.2, [tour.md](tour.md) §2.2, [feed.md](feed.md) §2.2, [shared-trip.md](shared-trip.md) §2.2, [profile.md](profile.md) §2.7 |
| Xoá một dòng, xoá hết | RD-04 | §2.4, §2.5 |

## 2. Endpoint

### 2.1 `GET /api/app/v1/search/home` — gợi ý và tìm gần đây

- **Mục đích:** nội dung ô tìm khi chưa gõ.
- **Phủ:** AC-KP-65.1.
- **Màn gọi và luồng:** RD-04 lúc mở.
- **Auth:** Bearer.
- **Response `200`:**

```json
{ "success": true, "data": {
  "recent": [ { "id": "01900000-0000-7000-8000-0000000f1001", "q": "Hội An", "createdAt": "2027-01-08T09:00:00Z" } ],
  "suggestions": [ { "label": "Bà Nà Hills", "type": "place" }, { "label": "Lễ hội đèn lồng", "type": "event" } ] } }
```

- **Quy tắc nghiệp vụ:** `suggestions` tối đa 8, lấy từ nơi và sự kiện nổi bật ở điểm đến của chuyến đang đi hoặc sắp đi của người gọi, không thì nổi bật chung `[Sang chốt 17/12/2026 — CQ-E19]`. `recent` tối đa 20, mới trước. Cả hai có thể rỗng.
- **Lỗi:** không có lỗi riêng.
- **Dữ liệu và quyền riêng tư:** `recent[].q` là PII; không ghi log.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chỉ có tìm nơi theo điểm đến (`place-api.md` §2.1). Cần CR.

### 2.2 `POST /api/app/v1/search/results` — kết quả tìm

- **Mục đích:** tìm theo chữ gõ.
- **Phủ:** AC-KP-65.1, 65.2, 65.4.
- **Màn gọi và luồng:** RD-04 sau khi người dùng ngừng gõ.
- **Auth:** Bearer.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `q` | string | ✔ | 2–80 ký tự sau khi bỏ khoảng trắng hai đầu | PII | |
| body | `type` | enum \| null | — | Một trong bảy loại; `null` hoặc vắng = chưa lọc | thường | |
| body | `destinationId` | UUIDv7 \| null | — | | thường | Giới hạn nơi, chỗ ở, tour, sự kiện, bài theo điểm đến |
| body | `limit` | integer | — | 1–30, mặc định 15 (khi có `type`) | thường | Không dùng khi chưa lọc loại |
| body | `offset` | integer | — | ≥ 0, chỉ khi có `type` (README §1.5) | thường | |

```json
{ "q": "da nang", "type": null }
```

- **Response `200`:**
  - Chưa lọc loại (`type = null`): `groups`, mỗi nhóm tối đa 3 dòng; nhóm không có kết quả thì không có.
  - Có `type`: `hits` và `page`.

```json
{ "success": true, "data": { "groups": [
  { "type": "place", "hits": [ { "type": "place", "id": "01900000-0000-7000-8000-0000000e0101", "title": "Quán Bà Dưỡng", "subtitle": "Đà Nẵng · Ăn uống", "image": null, "author": null } ], "hasMore": true },
  { "type": "person", "hits": [ { "type": "person", "id": "01900000-0000-7000-8000-000000000a02", "title": "Hà", "subtitle": "@ha.tran", "image": null,
      "author": { "accountId": "01900000-0000-7000-8000-000000000a02", "username": "ha.tran", "displayName": "Hà", "avatar": null } } ], "hasMore": false } ] } }
```

- **Quy tắc nghiệp vụ:**
  1. Thứ tự nhóm: `person`, `place`, `lodging`, `tour`, `event`, `trip_post`, `post`; app có thể đổi.
  2. Thứ tự trong nhóm: khớp tên gần giống nhất trước, rồi phổ biến (nhiều lượt thích hoặc đánh giá); người: người mình theo dõi trước.
  3. `hasMore = true` khi còn nhiều hơn 3 dòng; app mở thẻ loại tương ứng và gọi lại có `type`.
  4. `subtitle` do Backend ghép: nơi "<điểm đến> · <loại>", người "@username", sự kiện "<ngày hoặc Chưa rõ ngày>", tour "<điểm đến>", bài "<tên nơi>", lịch trình "<n> ngày". Thiếu thì bỏ phần đó, không hiện 0 (BR-01).
  5. Không có kết quả nào: `groups` rỗng (hoặc `hits` rỗng); app hiện "Chưa tìm thấy. Thử từ khoá khác nhé." và, với `place`, mời đóng góp nơi mới ([place.md](place.md) §2.9).
  6. Mở một kết quả **không** gọi lại endpoint này; app gọi §2.3 và chi tiết.
- **Lỗi:** `SEARCH_QUERY_INVALID` 422 (`q` ngắn quá, dài quá hoặc rỗng; `fieldErrors` tại `q`) · `COMMON_RATE_LIMITED` 429 (quá 60 lần mỗi phút).
- **Gọi lại và đồng thời:** không đổi dữ liệu; app huỷ lời gọi cũ khi gõ tiếp.
- **Dữ liệu và quyền riêng tư:** `q` là PII, không ghi log, không lưu ngoài §2.3. Không dùng vị trí thiết bị.
- **Khác GĐ1:** **endpoint mới**. Cần CR.
- **Đã chốt 17/12/2026:** CQ-E19.

### 2.3 `POST /api/app/v1/search/recent` — lưu một lời tìm gần đây

- **Phủ:** AC-KP-65.3. **Màn:** RD-04 khi mở một kết quả. **Auth:** Bearer.
- **Request:** `{ "q": "da nang" }`, cùng luật `q` như §2.2.
- **Response `200`:** `{ "recent": SearchRecent }` (mục mới ở đầu).
- **Quy tắc nghiệp vụ:** lưu **chữ người dùng đã gõ** (không phải tên kết quả). Trùng (so không dấu, không hoa thường) với mục có sẵn: đưa mục đó lên đầu, không thêm bản mới. Quá 20: xoá mục cũ nhất.
- **Lỗi:** `SEARCH_QUERY_INVALID` 422.
- **Dữ liệu và quyền riêng tư:** PII; không ghi log.

### 2.4 `DELETE /api/app/v1/search/recent/{recentId}` — xoá một dòng tìm gần đây

- **Phủ:** AC-KP-65.1. **Auth:** Bearer. **Response `204`.** Không có hoặc đã xoá: `204`.

### 2.5 `DELETE /api/app/v1/search/recent` — xoá hết tìm gần đây

- **Auth:** Bearer. **Response `204`.** Không có gì để xoá: `204`.

## 3. Mô hình dữ liệu

### 3.1 `SearchHit`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `type` | enum | — | | thường | Một trong bảy loại |
| `id` | UUIDv7 | — | | thường | Mã nơi, bài, sự kiện, tour hoặc người (`accountId`) |
| `title` | string | — | | PII | Tên nơi, tên người, tên sự kiện, tên tour, tên nơi check-in, tên chuyến |
| `subtitle` | string | ✔ | Không có gì để ghi | thường | §2.2 quy tắc 4 |
| `image` | `MediaRef` | ✔ | Chưa có ảnh | thường | Ảnh đại diện (người) hoặc ảnh đầu |
| `author` | `AuthorRef` | ✔ | Loại khác `person` | PII | [profile.md](profile.md) §3.1 |

### 3.2 `SearchRecent`

`{ id: UUIDv7, q: string, createdAt: ISO UTC }`.

### 3.3 Enum và lỗi theo trường

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `type` | `person` · `post` · `trip_post` · `place` · `lodging` · `tour` · `event` | AC-KP-65.1 |

App gặp loại lạ: bỏ nhóm đó (README §1.1). Trường lỗi: `q`.

### 3.4 Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Tìm gần đây | PII | Cơ sở dữ liệu Backend | Tối đa 20 mục, tới khi xoá | Xoá |
| Chữ tìm khi gọi §2.2 | PII | Không lưu | — | — |

## 4. Mã lỗi

Mã chung: README §1.3.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `SEARCH_QUERY_INVALID` | 422 | Bạn nhập ít nhất 2 ký tự để tìm nhé. | Enter at least 2 characters to search. | Chưa gọi tìm |

## 5. Mock

Bearer `mock:user-a`.

| Đầu vào | Kết quả |
|---|---|
| §2.1 | `recent` 2 dòng, `suggestions` 3 dòng |
| §2.2 `q = "da nang"` | Nhóm `place`, `event`, `person` |
| §2.2 `q = "da nang"`, `type = place` | 5 dòng, `hasMore = false` |
| §2.2 `q = "a"` | `422 SEARCH_QUERY_INVALID` |
| §2.2 `q = "hatran"` (người đã chặn) | Không có người đó |
| §2.2 `q = "zzzz"` | `groups` rỗng |
| §2.3 hai lần cùng `q` | Chỉ một dòng ở §2.1 |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm E phần 9: gợi ý, tìm tổng hợp bảy loại, tìm gần đây. Nguồn: PRD v0.8 FR-KP-65. Chờ duyệt | Chưa. Endpoint mới |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-E19 | Tìm gần đây lưu ở máy chủ hay ở máy; người chưa đặt tên người dùng có tìm được theo tên hiển thị; nguồn gợi ý lúc chưa gõ; lớp "Lịch trình" của bản đồ ghim ở đâu | §1.2, §2.1; [discover-map.md](discover-map.md) §1.2 | **Đã chốt 17/12/2026:** Máy chủ; có; nổi bật theo điểm đến của chuyến; điểm dừng đầu tiên |
