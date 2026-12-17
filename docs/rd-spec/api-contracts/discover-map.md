---
version: v0.1-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-KP-66 · R-12.1 · NFR-06 · ADR-E05
calls_ai: no
---
# discover-map.md — Bản đồ khám phá (nhóm E, phần 10)

> Contract giữa app Android và Backend cho **bản đồ cả thành phố** với 7 lớp: đề xuất, bạn bè, sự kiện, tham quan, ăn uống, tour và vé, lịch trình. Tìm lại ở khu vực đang xem, đổi thành phố, "gần bạn". Màn: RD-02, M05.
> Bản đồ hiển thị là Mapbox ở app (ADR-E05); Backend chỉ trả **ghim** trong khung nhìn. Bản đồ của **một chuyến**: [itinerary.md](itinerary.md) §2.18. Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Contract này không gọi AI.**

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-KP-66 | Bản đồ khám phá | Ghim trong khung nhìn theo lớp (§2.1) | Vẽ bản đồ; nút "Tìm lại ở khu vực đang xem" và thanh "Đã tìm lại trong khu vực đang xem."; ẩn tên ghim khi đè nhau (AC-KP-66.4); **"gần bạn"** (xin quyền vị trí đúng lúc bấm, đưa bản đồ về chỗ đang đứng, AC-KP-66.2); đổi thành phố (dùng [trip.md](trip.md) §2.1 tìm điểm đến) |

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** domain `discover` (`/api/app/v1/discover/…`). Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2.
- **Backend không nhận vị trí thiết bị.** "Gần bạn" xử lý **ở máy**: app xin quyền vị trí khi người dùng bấm, rồi chỉ đưa bản đồ tới đó; sau đó lấy ghim theo **khung nhìn bản đồ** (`bbox`), không phải theo toạ độ người dùng. Từ chối quyền thì bản đồ vẫn dùng được (AC-KP-66.2, NFR-06). Vì không có vị trí thiết bị, `bbox` đi trong **query** cũng không làm lộ người dùng (khung nhìn có thể do kéo tay).
- **Bảy lớp** (`layer`): `recommended` đề xuất · `friends` bạn bè · `events` sự kiện · `attractions` tham quan · `dining` ăn uống · `tours` tour và vé · `itineraries` lịch trình.
- **Một ghim = một đối tượng có toạ độ.** Đối tượng không có toạ độ (nơi không định vị được, sự kiện chưa có toạ độ) **không có ghim**, không đoán.
- **Khung nhìn:** `bbox = minLng,minLat,maxLng,maxLat` (WGS84). Khung quá rộng (hơn 1 độ mỗi chiều, khoảng 110 km) thì `422 DISCOVER_BBOX_TOO_LARGE`; app tự thu nhỏ hoặc nhắc "Phóng to để xem ghim".
- **Số lượng:** mỗi lớp tối đa **60** ghim, cả lời gọi tối đa **300**. Vượt thì Backend giữ ghim **xếp cao nhất** của lớp (§2.1 quy tắc 3) và đánh `truncated = true` cho lớp đó.
- **Chặn nhau** (R-12.1): ghim của người đã chặn nhau không có. Lớp `friends` chỉ gồm bài **người mình theo dõi** mà mình được thấy.
- **Sự kiện** (AC-KP-66.3): ghim nằm đúng nơi tổ chức; sự kiện đã kết thúc, đã ẩn không có ghim.

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Ghim (`Pin`) | Một điểm trên bản đồ, bấm mở thẻ rồi mở chi tiết |
| Lớp (`layer`) | Một loại ghim bật tắt được |
| Khung nhìn (`bbox`) | Hình chữ nhật bản đồ đang hiện |

### 1.4 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Mở bản đồ | RD-02 | §2.1 với khung nhìn mặc định của thành phố |
| Kéo bản đồ xa | RD-02 | Hiện nút tìm lại; bấm thì §2.1 với khung mới |
| Bật hoặc tắt lớp | RD-02 | Ẩn ghim lớp đó ở máy; bật lớp chưa tải thì §2.1 `layers=<lớp>` |
| Đổi thành phố | RD-02 | [trip.md](trip.md) §2.1 → app đưa bản đồ tới đó → §2.1 |
| Gần bạn | RD-02, M05 | Xin quyền vị trí (ở máy) → đưa bản đồ → §2.1 |
| Bấm ghim | RD-02 | Thẻ → chi tiết: [place.md](place.md) §2.1, [event.md](event.md) §2.2, [tour.md](tour.md) §2.2, [feed.md](feed.md) §2.2, [shared-trip.md](shared-trip.md) §2.2 |

## 2. Endpoint

### 2.1 `GET /api/app/v1/discover/map/pins` — ghim trong khung nhìn

- **Mục đích:** lấy ghim để vẽ.
- **Phủ:** AC-KP-66.1, 66.3.
- **Màn gọi và luồng:** RD-02.
- **Auth:** Bearer.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| query | `bbox` | string | ✔ | `minLng,minLat,maxLng,maxLat`; số thập phân; `min < max`; rộng ≤ 1 độ mỗi chiều | thường | Khung nhìn |
| query | `layers` | string | — | Các lớp, ngăn bằng dấu phẩy; vắng = cả bảy | thường | |

- **Response `200`:**

```json
{ "success": true, "data": {
  "pins": [
    { "id": "events:01900000-0000-7000-8000-0000000c2001", "layer": "events", "targetKind": "event", "targetId": "01900000-0000-7000-8000-0000000c2001",
      "title": "Cầu Rồng phun lửa, phun nước", "subtitle": "Tối nay · Miễn phí", "coordinates": { "lat": 16.0610, "lng": 108.2277 }, "thumb": null, "author": null },
    { "id": "friends:01900000-0000-7000-8000-0000000d1001", "layer": "friends", "targetKind": "post", "targetId": "01900000-0000-7000-8000-0000000d1001",
      "title": "Quán Bà Dưỡng", "subtitle": "Hà vừa check-in", "coordinates": { "lat": 16.0678, "lng": 108.2208 }, "thumb": null,
      "author": { "accountId": "01900000-0000-7000-8000-000000000a02", "username": "ha.tran", "displayName": "Hà", "avatar": null } } ],
  "layers": [ { "layer": "events", "count": 1, "truncated": false }, { "layer": "friends", "count": 1, "truncated": false } ] } }
```

- **Quy tắc nghiệp vụ:**
  1. **Nguồn từng lớp:** `recommended` nơi tham quan và ăn uống nổi bật (nhiều lượt lưu, đánh giá cao); `friends` bài check-in của người mình theo dõi trong 30 ngày gần đây, mỗi nơi một ghim (bài mới nhất); `events` sự kiện `ongoing` hoặc `upcoming` có toạ độ; `attractions` nơi `type = attraction`; `dining` nơi `type = dining`; `tours` tour có **điểm gặp** có toạ độ (`Tour.meetingPoint`, thêm vào [tour.md](tour.md) §3.2: `{ name, coordinates }`, tour chưa có thì không ghim; `[chờ xác nhận — CQ-E20]`); `itineraries` chuyến chia sẻ công khai có điểm dừng đầu tiên trong khung `[chờ xác nhận — CQ-E19]`.
  2. `targetKind` ∈ `place` · `event` · `post` · `tour` · `trip_post`. Chỗ ở (`lodging`) **không** có lớp riêng ở PRD; không trả.
  3. Vượt giới hạn: giữ ghim xếp cao nhất; `recommended` theo điểm nổi bật, `friends` theo mới nhất, `events` theo ngày gần nhất, nơi theo đánh giá rồi lượt lưu, `itineraries` theo lượt thích.
  4. `subtitle` do Backend ghép từ dữ liệu có sẵn, thiếu thì `null`, không hiện 0 (BR-01).
  5. Lớp `friends` có `author` để vẽ ảnh đại diện; lớp khác `author = null`.
  6. "Tìm lại ở khu vực đang xem" là app gọi lại với khung mới; báo "Đã tìm lại trong khu vực đang xem." sau khi có kết quả.
  7. Ghim giữa các lớp có thể trùng toạ độ (một nơi vừa là `recommended` vừa là `dining`); `id` gồm lớp nên không đụng; app hiện một ghim ưu tiên lớp đang bật.
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `DISCOVER_BBOX_INVALID` | 422 | `bbox` sai định dạng, `min ≥ max`, ngoài phạm vi Việt Nam mở rộng | Không gọi lại |
| `DISCOVER_BBOX_TOO_LARGE` | 422 | Khung rộng quá 1 độ | Nhắc "Phóng to để xem ghim" |
| `DISCOVER_LAYER_UNKNOWN` | 422 | `layers` có lớp lạ. `details.layer` | Bỏ lớp đó |
| `COMMON_RATE_LIMITED` | 429 | Quá 60 lần mỗi phút | Chờ rồi gọi lại |

- **Gọi lại và đồng thời:** GET tự idempotent; app huỷ lời gọi cũ khi kéo tiếp.
- **Dữ liệu và quyền riêng tư:** `bbox` không phải vị trí người dùng nhưng vẫn **không ghi log**. Ghim lớp `friends` chỉ lộ nơi trong bài người đó đã đăng cho mình xem; không lộ nơi hiện tại của ai.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): có PostGIS và truy vấn nơi theo điểm đến; chưa có truy vấn theo khung. Cần CR (PRD: "Cần CR").
- **Câu hỏi mở:** CQ-E19.

## 3. Mô hình dữ liệu

### 3.1 `Pin`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `id` | string | — | | thường | `<layer>:<targetId>` |
| `layer` | enum | — | | thường | Bảy lớp |
| `targetKind` | enum | — | | thường | `place` · `event` · `post` · `tour` · `trip_post` |
| `targetId` | UUIDv7 | — | | thường | |
| `title` | string | — | | thường | |
| `subtitle` | string | ✔ | Không có gì để ghi | thường | |
| `coordinates` | `{ lat, lng }` | — | | thường | Luôn có (ghim không toạ độ không trả) |
| `thumb` | `MediaRef` | ✔ | Chưa có ảnh | thường | |
| `author` | `AuthorRef` | ✔ | Lớp khác `friends` | PII | [profile.md](profile.md) §3.1 |

### 3.2 `LayerMeta`

`{ layer, count, truncated }`: số ghim lớp đó trong lời gọi; `truncated = true` khi còn nhiều hơn.

### 3.3 Enum và lỗi theo trường

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `layer` | `recommended` · `friends` · `events` · `attractions` · `dining` · `tours` · `itineraries` | FR-KP-66 |
| `Pin.targetKind` | Như §3.1 | |

App gặp lớp lạ: bỏ ghim đó (README §1.1). Không có trường nhập nên không có lỗi theo trường.

### 3.4 Lưu trữ và quyền riêng tư

Không lưu gì phía máy chủ cho endpoint này (không lưu khung nhìn, không lưu lớp đã bật). Lớp bật tắt là cờ không nhạy cảm, lưu ở máy.

## 4. Mã lỗi

Mã chung: README §1.3.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `DISCOVER_BBOX_INVALID` | 422 | Không xem được khu vực này. | We can't show this area. | Đưa bản đồ về thành phố đang chọn |
| `DISCOVER_BBOX_TOO_LARGE` | 422 | Phóng to thêm để xem các điểm trên bản đồ. | Zoom in to see places on the map. | Hiện gợi ý phóng to |
| `DISCOVER_LAYER_UNKNOWN` | 422 | Lớp bản đồ này chưa được hỗ trợ. | This map layer isn't supported. | Bỏ lớp |

## 5. Mock

Bearer `mock:user-a`.

| Đầu vào | Kết quả |
|---|---|
| §2.1 bbox quanh Đà Nẵng, mọi lớp | 12 ghim, đủ bảy lớp, một ghim `friends` có `author` |
| §2.1 `layers=events` | Chỉ lớp `events` |
| §2.1 bbox rộng 5 độ | `422 DISCOVER_BBOX_TOO_LARGE` |
| §2.1 `layers=abc` | `422 DISCOVER_LAYER_UNKNOWN`, `details.layer = abc` |
| §2.1 khung có 80 nơi `dining` | `count = 60`, `truncated = true` |
| §2.1 sau khi chặn người bạn | Ghim của người đó biến mất |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm E phần 10: ghim bản đồ khám phá theo khung nhìn và lớp. Nguồn: PRD v0.8 FR-KP-66. Chờ duyệt | Chưa. Endpoint mới |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-E19 | Lớp "Lịch trình" ghim ở điểm dừng đầu tiên của chuyến chia sẻ (gom ở [search.md](search.md) §7) | §2.1 | Điểm dừng đầu tiên trong khung |
| CQ-E20 | Tour chưa có toạ độ ở [tour.md](tour.md); thêm `meetingPoint` (điểm gặp) để lên bản đồ | §2.1 | Thêm `meetingPoint` additive, tour thiếu thì không ghim |
