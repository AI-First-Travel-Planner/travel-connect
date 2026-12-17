---
version: v0.1-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-LT-36
calls_ai: no
---
# tour.md — Tour quanh điểm đến (nhóm C, phần 3)

> Contract giữa app Android và Backend cho danh sách tour và chi tiết một tour (RD-19, 19b → 19e). Tour là nội dung do quản trị nhập (AD-06); app **không bán, không đặt chỗ, không thanh toán**, chỉ cho xem, thêm vào lịch và mở trang nhà cung cấp.
> Thêm tour vào lịch là `source = tour` ở [itinerary.md](itinerary.md) §2.3. Tìm tour trong tấm "Thêm vào lịch" là [itinerary.md](itinerary.md) §2.2. Quản trị nhập, ẩn tour (AD-06) thuộc nhóm F. Quy ước chung: [trip.md](trip.md) §1.2.
> **Đây là tính năng mới của bộ RD, GĐ1 không có contract tương ứng** (GĐ1 SOW §8 không có đặt chỗ, liên kết affiliate).

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-LT-36 | Tour | Danh sách tour theo điểm đến, chi tiết một tour, báo tour đã có trong lịch (§2.1, §2.2) | Mở trang nhà cung cấp bằng trình duyệt ngoài và báo "Đang mở trang nhà cung cấp"; chọn ngày giờ (M01) trước khi thêm vào lịch (AC-LT-36.2, 36.3) |

### 1.2 Quy ước áp dụng

- **Đường dẫn:** domain `tour`, tiền tố `/api/app/v1/`. Header, envelope: [trip.md](trip.md) §1.2.
- **Tour đã bị quản trị ẩn:** không còn trong danh sách và `GET` chi tiết trả `404`; người đã thêm vào lịch vẫn giữ hoạt động (AC-LT-36.4).
- **Không ghi lượt bấm liên kết, không gắn tham số** vào liên kết nhà cung cấp (như `Place.providerUrl` ở GĐ1, AC-F25).
- **Dữ liệu thiếu hiện "chưa xác định"**, không hiện 0 (AC-LT-36.1, BR-01).

### 1.3 Thuật ngữ

| Từ | Nghĩa |
|---|---|
| Tour (`Tour`) | Chuyến tham quan do nhà cung cấp tổ chức, quản trị đưa vào danh mục |
| Nhà cung cấp | Đơn vị bán tour; app chỉ dẫn người dùng tới trang của họ |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Xem danh sách | RD-19 | §2.1 |
| Xem chi tiết | RD-19b | §2.2 (kèm `tripId` để biết đã có trong lịch) |
| Thêm vào lịch | RD-19e → M01 | [itinerary.md](itinerary.md) §2.3 `source = tour` |

## 2. Endpoint

### 2.1 `GET /api/app/v1/tour/tours` — danh sách tour

- **Mục đích:** liệt kê tour quanh một điểm đến.
- **Phủ:** AC-LT-36.1, 36.4, 36.5.
- **Màn gọi và luồng:** RD-19 khi mở; RD-18d khi chọn loại tour ở tấm "Thêm vào lịch" (tìm chung qua [itinerary.md](itinerary.md) §2.2).
- **Auth:** Bearer.
- **Header:** `Authorization`.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| query | `destinationId` | UUIDv7 | ✔ | Có trong danh mục điểm đến ([trip.md](trip.md) §2.1) | thường | |
| query | `q` | string | — | 1–100 ký tự | thường | Tìm theo tên, không phân biệt hoa thường và dấu |
| query | `limit`, `offset` | integer | — | 1–50 (mặc định 20), ≥ 0 | thường | |

- **Response `200`:** danh sách `TourSummary` (§3.1) + `pagination`.

```json
{ "success": true, "data": [
  { "id": "01900000-0000-7000-8000-0000000d0001", "destinationId": "01900000-0000-7000-8000-000000000004",
    "name": "Săn mây Đà Lạt", "providerName": "Đơn vị A",
    "coverImage": { "url": "https://…/tour-1.jpg" },
    "price": { "amountVnd": 450000, "status": "known", "unit": "per_person", "isEstimate": true },
    "duration": { "minutes": 240, "status": "known" },
    "rating": null, "ratingCount": null }
], "pagination": { "limit": 20, "offset": 0, "total": 1 } }
```

- **Quy tắc nghiệp vụ:**
  1. Chỉ trả tour đang hiện (AC-LT-36.4).
  2. Tour thiếu giá hoặc thời lượng: `price.status = unknown`, `duration.status = unknown`, giá trị `null`; app ghi "chưa xác định" (AC-LT-36.1).
  3. Điểm đánh giá do người dùng app chấm; chưa có lượt chấm thì `rating = null`, `ratingCount = null` và app ghi "Đánh giá: chưa xác định" (AC-LT-36.5). Cách chấm chưa có màn, cần CR (OQ-21 Sang chốt 15/12); **endpoint chấm tour không có trong contract này**.
  4. Thứ tự: `[chờ xác nhận — CQ-C12]`, tạm theo thứ tự quản trị đặt.
- **Lỗi:** `TOUR_QUERY_INVALID` 422 (fieldError tại `destinationId`, `q`, `limit`, `offset`) · `TRIP_DESTINATION_NOT_FOUND` 404 · `AUTH_*`, `ACCOUNT_NOT_REGISTERED` như [trip.md](trip.md) §2.1.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** không có dữ liệu cá nhân.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có tour; cần module và nhập từ AD-06 (nhóm F).

### 2.2 `GET /api/app/v1/tour/tours/{tourId}` — chi tiết tour

- **Mục đích:** hiện giá, phần gồm và chưa gồm, thời lượng, điểm đánh giá, liên kết nhà cung cấp.
- **Phủ:** AC-LT-36.1 → 36.3, 36.5.
- **Màn gọi và luồng:** RD-19b → 19e. Truyền `tripId` khi mở từ một chuyến để RD-19e ghi "đã có trong lịch".
- **Auth:** Bearer.
- **Header:** `Authorization`.
- **Request:** query `tripId` (UUIDv7, tuỳ chọn; chuyến của người gọi hoặc chuyến mình là thành viên).
- **Response `200`:** `Tour` (§3.2).

```json
{ "success": true, "data": {
  "id": "01900000-0000-7000-8000-0000000d0001", "destinationId": "01900000-0000-7000-8000-000000000004",
  "name": "Săn mây Đà Lạt", "providerName": "Đơn vị A", "providerUrl": "https://example.com/tour",
  "images": [ { "url": "https://…/tour-1.jpg" } ],
  "price": { "amountVnd": 450000, "status": "known", "unit": "per_person", "isEstimate": true },
  "duration": { "minutes": 240, "status": "known" },
  "includes": ["Xe đưa đón", "Hướng dẫn viên"], "excludes": ["Bữa ăn"],
  "rating": null, "ratingCount": null,
  "isInItinerary": false
} }
```

- **Quy tắc nghiệp vụ:**
  1. `providerUrl` là liên kết `https`; `null` thì app không hiện nút (AC-LT-36.2). App mở trình duyệt ngoài, không gắn tham số, không ghi lượt bấm.
  2. `includes`, `excludes` có thể rỗng: app ghi "chưa xác định" (BR-01), không ghi "không gồm gì".
  3. `isInItinerary` là `true` khi lịch của `tripId` đã có hoạt động `tourId` này; vắng `tripId` thì `null`.
- **Lỗi:** `TOUR_NOT_FOUND` 404 (không có hoặc đã ẩn) · `TRIP_NOT_FOUND` 404 (khi `tripId` không phải chuyến của người gọi) · `AUTH_*`.
- **Gọi lại và đồng thời:** GET tự idempotent.
- **Dữ liệu và quyền riêng tư:** không có dữ liệu cá nhân. `tripId` chỉ để kiểm "đã có trong lịch", không ghi log.
- **Khác GĐ1:** **endpoint mới**.
- **Câu hỏi mở:** CQ-C11.

## 3. Mô hình dữ liệu

### 3.1 `TourSummary`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | UUIDv7 | — | | thường | |
| `destinationId` | UUIDv7 | — | | thường | |
| `name` | string | — | | thường | |
| `providerName` | string | ✔ | Chưa rõ nhà cung cấp | thường | |
| `coverImage` | `{ url }` | ✔ | Chưa có ảnh (AD-06 bắt buộc ≥ 1 ảnh nên hiếm) | thường | Ảnh do `media` phục vụ; hợp đồng ảnh chưa có (TECH-ARCHITECTURE v0.3 §1.3) |
| `price` | `PlacePrice` | — | | thường | Như GĐ1 `place-api.md` §3.4, `unit = per_person` |
| `duration` | `{ minutes, status }` | — | | thường | `minutes = null` + `status = unknown` khi thiếu |
| `rating`, `ratingCount` | number, integer | ✔ | Chưa có lượt chấm | thường | Thang 0–5 `[chờ xác nhận — OQ-21 và CQ-C12]` |

### 3.2 `Tour`

`TourSummary` bỏ `coverImage`, thêm:

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `images` | `{ url }[]` | — | | thường | ≥ 1 phần tử khi có ảnh |
| `providerUrl` | string (URL https) | ✔ | Không có liên kết | thường | |
| `includes`, `excludes` | string[] | — | Rỗng = chưa xác định | thường | Theo từng dòng quản trị nhập |
| `isInItinerary` | boolean | ✔ | Không gửi `tripId` | thường | |
| `meetingPoint` | `{ name, coordinates }` | ✔ | Chưa có điểm gặp; tour không có ghim ở bản đồ khám phá | thường | **Thêm ở nhóm E** (additive). Nơi tập trung đón khách; quản trị nhập ở AD-06 `[chờ xác nhận — CQ-E20]` |

### Enum

Không có enum mới. `price.unit` = `per_person` (GĐ1 `place-api.md` §3.4).

### Vòng đời

Tour do quản trị tạo, ẩn và hiện lại (AD-06, nhóm F). Ở app chỉ có hai trạng thái nhìn thấy: đang hiện (có trong §2.1, §2.2) và đã ẩn (404). Tour đã thêm vào lịch giữ nguyên hoạt động khi bị ẩn (AC-LT-36.4).

### Lỗi theo trường

Dùng khuôn `fieldErrors` của [trip.md](trip.md) §3.

### Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Tour | thường (nội dung công khai) | Cơ sở dữ liệu Backend | Do quản trị | Không liên quan tài khoản |

Không gửi dữ liệu người dùng cho nhà cung cấp tour; app mở trang của họ ngoài ứng dụng.

## 4. Mã lỗi

Mã chung: README §1.3. `TRIP_NOT_FOUND`: [trip.md](trip.md) §4.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `TOUR_NOT_FOUND` | 404 | Tour này không còn. | This tour is no longer available. | Về danh sách; nếu mở từ lịch thì dùng bản chụp trong hoạt động |
| `TOUR_QUERY_INVALID` | 422 (fieldError) | Từ khoá tìm chưa hợp lệ. | Invalid search query. | |
| `TRIP_DESTINATION_NOT_FOUND` | 404 | Không tìm thấy điểm đến. | Destination not found. | |

## 5. Mock

| Đầu vào | Kết quả |
|---|---|
| `GET /tour/tours?destinationId=<Đà Lạt>` | 3 tour: một đủ thông tin; một thiếu giá (`price.status = unknown`); một thiếu thời lượng |
| `GET /tour/tours?destinationId=<Hội An>` | `data = []`, `total = 0` |
| `GET /tour/tours/{id}` tour có `providerUrl` | `200`, `providerUrl` có giá trị |
| `GET /tour/tours/{id}` tour không có liên kết | `200`, `providerUrl = null` |
| `GET /tour/tours/{id}?tripId=…0b0001` khi lịch đã có tour | `isInItinerary = true` |
| `GET /tour/tours/{id}` tour đã ẩn | `404 TOUR_NOT_FOUND` |
| `rating` | Luôn `null` ở mock |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm C phần 3: danh sách và chi tiết tour. Nguồn: PRD v0.8 FR-LT-36. Chờ duyệt | Chưa. Endpoint mới, Backend chưa có |
| v0.1-draft | 17/12/2026 | Nhóm E: thêm `Tour.meetingPoint` (điểm gặp) để lớp Tour của bản đồ khám phá ghim được ([discover-map.md](discover-map.md) §1.2, CQ-E20) | Chưa. Additive |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-C11 | Tour đã thêm vào lịch rồi bị ẩn: hoạt động giữ bản chụp (tên, giá, thời lượng, liên kết) hay đọc lại tour (sẽ 404)? | §2.2, [itinerary.md](itinerary.md) §2.3 | Giữ bản chụp lúc thêm |
| CQ-C12 | Thứ tự danh sách tour và thang điểm đánh giá (OQ-21: cách chấm chờ vẽ màn mới) | §2.1, §3.1 | Thứ tự quản trị đặt; `rating = null` |
