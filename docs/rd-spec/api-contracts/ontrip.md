---
version: v0.1-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-CD-52, 53 · R-09.1, R-09.2, R-09.3
calls_ai: no
---
# ontrip.md — Hôm nay trên đường: nơi kế tiếp, trễ giờ, thời tiết, nơi gần; nhắc 30 phút (nhóm D, phần 6)

> Contract giữa app Android và Backend cho lúc đang đi chuyến (RD-66 đến 66g): nơi kế tiếp và giờ nên đi, cảnh báo trễ từ 15 phút, thời tiết theo giờ, cách đổi khi mưa từ 60%, nơi gần xếp theo số phút đi; và nhắc 30 phút trước mỗi hoạt động (RD-05g).
> **Đổi lịch chỉ khi người dùng chọn, và hoàn tác được** (R-09.2). Mọi thao tác đổi lịch đi qua cơ chế sửa của [itinerary.md](itinerary.md) (phiên bản hoạt động, hoàn tác §2.19). Công tắc thông báo ở [notification.md](notification.md) (`/notification/settings`), đăng ký thiết bị ở [notification.md](notification.md) §2.5. Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Contract này không gọi AI** nhưng có gọi **dịch vụ ngoài**: dự báo thời tiết (E-09, chưa chốt nhà cung cấp, OQ-15) và dịch vụ tính thời gian đi. Dữ liệu gửi đi khai ở §3.4. **Vị trí thiết bị là dữ liệu nhạy cảm**: không lưu, không ghi log, chỉ dùng trong lúc xử lý (R-09.1, NFR-02).

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-CD-52 | Hôm nay trên đường | Dựng màn "Hôm nay": nơi kế tiếp, giờ nên đi, trễ giờ, thời tiết, gợi ý khi mưa, nơi gần (§2.1); áp dụng cách đổi lịch người dùng chọn (§2.2) | Xin quyền vị trí chỉ khi người dùng bấm bật, đọc vị trí, hiện báo "đã xong ngày" (AC-CD-52.1, 52.6) |
| FR-CD-53 | Nhắc 30 phút trước hoạt động | Đặt nhắc, huỷ và đặt lại khi giờ đổi, gửi thông báo đẩy (§1.4, §3.3) | Xin quyền gửi thông báo khi người dùng bấm bật (AC-CD-53.4); hiện trên màn khoá |

**Ngoài file này:**
- Công tắc loại thông báo "Nhắc lịch" (`notifications.activityReminder`) và "Trễ giờ và thời tiết" (`notifications.delayAndWeather`): `[chưa có trên staging]`; staging chỉ có `{tripChanges, community}` ở `/notification/settings` ([notification.md](notification.md) §2.0). Đăng ký thiết bị nhận đẩy (mã FCM): [notification.md](notification.md) §2.5.
- Bộ lập lịch nhắc và hạ tầng đẩy: nhóm G (FR-NN-90). File này chỉ định nghĩa **khi nào** nhắc và **nội dung** thông điệp.
- Tìm nơi để thêm vào lịch theo tên: [itinerary.md](itinerary.md) §2.2.

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** domain `trip`, tiền tố `/api/app/v1/trip/`. Header, envelope, kiểu dữ liệu: [trip.md](trip.md) §1.2.
- **Chỉ dùng khi chuyến đang đi** (`phase = ongoing`, [trip-manage.md](trip-manage.md) §1.2) và chuyến đã có lịch trình. Ngược lại trả `409 TRIP_NOT_ONGOING`.
- **Ai dùng được:** `owner`, `editor`, `viewer` xem được §2.1; đổi lịch ở §2.2 chỉ `owner`, `editor` (R-07.4; Người xem chỉ xem `[derived]`).
- **Vị trí không nằm trong URL.** §2.1 dùng `POST` với vị trí trong thân, **dù chỉ đọc dữ liệu**, vì URL thường bị ghi vào nhật ký truy cập của máy chủ và cổng. Đây là ngoại lệ có chủ ý của quy ước "đọc bằng GET" (`_conventions.md` §3); §2.1 không đổi dữ liệu, không cần `Idempotency-Key`.
- **Không có vị trí vẫn chạy đủ** (AC-CD-52.1, R-09.1): thời gian đi lấy theo chặng trong lịch; app không gửi `position`; Backend không đoán vị trí.
- **Thời gian hiện tại là giờ máy chủ** theo `Asia/Ho_Chi_Minh`, không tin giờ máy điện thoại, để mọi thiết bị cùng kết quả `[Sang chốt 17/12/2026 — CQ-D24]`.
- **Ngày xem:** hôm nay hoặc ngày mai (AC-CD-52.3). Ngày khác: `422 ONTRIP_DATE_OUT_OF_RANGE`.
- **Số liệu không biết thì `null`, không phải 0** (BR-01): chưa có dự báo thì không hiện 0% (AC-CD-52.4).

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Nơi kế tiếp (`next`) | Hoạt động có giờ kế tiếp chưa qua của ngày xem |
| Giờ nên đi (`leaveBy`) | Giờ bắt đầu hoạt động trừ thời gian đi |
| Trễ giờ (`delay`) | Dự kiến tới nơi kế tiếp sau giờ bắt đầu; cảnh báo từ 15 phút (AC-CD-52.2) |
| Nơi ngoài trời, nơi trong nhà | Phân loại của nơi (`isIndoor`); `null` là chưa biết |
| Nơi gần (`nearby`) | Nơi gợi ý quanh vị trí hoặc quanh nơi đang ở, xếp theo số phút đi, không theo bán kính (AC-CD-52.5) |
| Nhắc lịch (`activity_reminder`) | Thông báo đẩy 30 phút trước giờ bắt đầu hoạt động |

### 1.4 Quy tắc nhắc 30 phút (FR-CD-53, nhóm G thực thi)

1. Với mỗi hoạt động có giờ bắt đầu trong chuyến `ongoing`, Backend đặt một nhắc vào lúc `giờ bắt đầu − 30 phút` (AC-CD-53.1, R-09.3), giờ địa phương của chuyến.
2. Chỉ gửi cho thành viên có tài khoản (`owner`, `editor`, `viewer`) mà `notifications.activityReminder = true` và có ít nhất một thiết bị đã đăng ký (AC-CD-53.4).
3. Thông báo kèm **thời gian đi theo chặng trong lịch** tới hoạt động đó, **không** đo từ chỗ người dùng đang đứng (AC-CD-53.2, journal mục 35). Hoạt động đầu ngày không có chặng tới thì không kèm thời gian đi (`travelMinutes = null`).
4. Giờ hoạt động đổi, hoạt động bị xoá hoặc chuyển sang "gợi ý chưa xếp giờ": nhắc cũ huỷ, nhắc mới đặt theo giờ mới (AC-CD-53.3, AC-NN-90.2). Hoạt động mới thêm cũng được đặt nhắc.
5. Nhắc đã qua giờ gửi thì không gửi bù.
6. Thông điệp theo §3.3. **Backend đặt nhắc và đẩy qua FCM**, đúng PRD FR-NN-90 (Sang chốt 17/12/2026, CQ-D21); app không đặt thông báo cục bộ. TECH-ARCHITECTURE v0.3 §4.9 ghi app đặt cục bộ, cần sửa theo quyết định này.

### 1.5 Luồng gọi

| Chức năng | Màn | Thứ tự gọi |
|---|---|---|
| Mở "Hôm nay" | RD-66, 66b | §2.1 không `position` |
| Bấm bật vị trí | RD-66c | App xin quyền hệ điều hành, rồi gọi lại §2.1 kèm `position` |
| Cảnh báo sắp trễ | RD-66d | §2.1; chọn cách xử lý thì §2.2 |
| Mưa từ 60% | RD-66e | §2.1; chọn thì §2.2 |
| Nơi gần | RD-66f | §2.1 (`nearby`) |
| Xong ngày | RD-66g | §2.1 trả `status = day_done` |
| Hoàn tác | Thanh báo | [itinerary.md](itinerary.md) §2.19 |

## 2. Endpoint

### 2.1 `POST /api/app/v1/trip/trips/{tripId}/today` — màn "Hôm nay"

- **Mục đích:** trả toàn bộ dữ liệu của màn Hôm nay trong một lần gọi.
- **Phủ:** AC-CD-52.1 → 52.6 · R-09.1, R-09.2 · BR-01.
- **Màn gọi và luồng:** RD-66 khi mở; gọi lại khi người dùng bật vị trí, khi kéo làm mới, và mỗi 5 phút khi màn đang mở `[Sang chốt 17/12/2026 — CQ-D24]`.
- **Auth:** Bearer; `owner`, `editor`, `viewer`.
- **Header:** `Authorization`. Không cần `Idempotency-Key` (chỉ đọc, xem §1.2).
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `date` | `YYYY-MM-DD` | — | Hôm nay hoặc ngày mai; mặc định hôm nay | thường | Ngày xem |
| body | `position` | `{lat, lng}` \| null | — | `lat` −90..90, `lng` −180..180 | **nhạy cảm** | Vị trí thiết bị, chỉ khi người dùng đã bật. Không lưu |
| body | `nearbyKind` | enum \| null | — | `food` · `cafe` · `attraction` · `any` (mặc định) | thường | Loại nơi gần |
| body | `nearbyLimit` | integer | — | 1–20, mặc định 10 | thường | |

```json
{ "date": "2027-01-10", "position": { "lat": 16.0678, "lng": 108.2208 }, "nearbyKind": "food" }
```

- **Response `200`:** `TodayView` (§3.1).

```json
{ "success": true, "data": {
  "tripId": "01900000-0000-7000-8000-0000000b0001", "date": "2027-01-10", "dayIndex": 1, "serverTime": "2027-01-10T04:40:00Z",
  "status": "in_progress",
  "next": { "activity": { "activityId": "01900000-0000-7000-8000-0000000a1004", "placeName": "Quán Bà Dưỡng", "startTime": "12:00", "isIndoor": true },
            "travelMinutes": 18, "travelMode": "motorbike", "travelSource": "position", "leaveBy": "11:42" },
  "delay": { "expectedLateMinutes": 20, "warn": true, "options": ["shift_later", "skip_to_next"] },
  "weather": { "available": true, "hours": [ { "time": "12:00", "tempC": 27, "rainProbabilityPercent": 70 }, { "time": "13:00", "tempC": 27, "rainProbabilityPercent": 40 } ] },
  "rainAlerts": [ { "activityId": "01900000-0000-7000-8000-0000000a1006", "placeName": "Bán đảo Sơn Trà", "startTime": "15:00", "rainProbabilityPercent": 65,
                    "options": [ { "type": "swap_with_indoor", "withActivityId": "01900000-0000-7000-8000-0000000a1008", "withPlaceName": "Bảo tàng Chăm" },
                                 { "type": "replace_with_indoor", "placeId": "01900000-0000-7000-8000-0000000a2009", "placeName": "Bảo tàng Điêu khắc Chăm" } ] } ],
  "nearby": [ { "place": { "placeId": "01900000-0000-7000-8000-0000000a2010", "name": "Mì Quảng 1A", "origin": "catalog" }, "travelMinutes": 4, "travelMode": "motorbike" } ]
} }
```

- **Quy tắc nghiệp vụ:**
  1. `status`: `in_progress` (còn hoạt động chưa qua), `day_done` (hôm nay đi xong, không còn nơi kế tiếp, AC-CD-52.6), `not_started` (ngày mai hoặc chưa tới hoạt động đầu), `no_plan` (ngày đó trống).
  2. **Thời gian đi `travelMinutes`:** có `position` thì tính từ vị trí tới nơi kế tiếp theo phương tiện của chặng tới đó (`travelSource = position`; cách tính ở CQ-D23). Không có `position` thì lấy thời gian của **chặng trong lịch** (`travelSource = leg`). Không có cả hai: `null`, app ghi "chưa xác định" (BR-01).
  3. **Trễ giờ:** `expectedLateMinutes = max(0, (giờ hiện tại + travelMinutes) − startTime)`. `warn = true` khi từ 15 phút (AC-CD-52.2). Không tính được: `expectedLateMinutes = null`, `warn = false`. Chọn điều chỉnh ở §2.2: `shift_later` lùi giờ nơi này, `skip_to_next` bỏ qua để đi thẳng nơi sau (R-09.2).
  4. **Thời tiết:** `weather.available = false`, `hours = []` khi chưa có dự báo; app báo "Vẫn chưa có dự báo. Thử lại sau nhé" và **không hiện 0%** (AC-CD-52.4). Nguồn dự báo: OQ-15.
  5. **Mưa:** `rainAlerts` chỉ chứa nơi **ngoài trời** (`isIndoor = false`) có `rainProbabilityPercent ≥ 60` ở giờ của hoạt động, hôm nay hoặc ngày mai (AC-CD-52.3). Nơi chưa biết trong nhà hay ngoài trời (`isIndoor = null`) không vào danh sách. `options` chỉ gồm nơi trong nhà: `swap_with_indoor` đổi giờ với một hoạt động trong nhà cùng ngày; `replace_with_indoor` thay bằng nơi trong nhà khác gần đó. Không có nơi nào hợp lý thì `options = []`.
  6. **Nơi gần:** xếp theo `travelMinutes` tăng dần bằng phương tiện đang dùng (phương tiện của chặng kế tiếp, mặc định đi bộ), **không** theo bán kính (AC-CD-52.5). Có `position` thì tính từ vị trí; không thì tính quanh nơi đang ở theo lịch (hoạt động gần giờ hiện tại nhất).
  7. Backend **không lưu, không ghi log** `position`; chỉ giữ trong bộ nhớ lúc xử lý (R-09.1, NFR-02).
- **Lỗi:**

| Mã | HTTP | Khi nào xảy ra | App làm gì |
|---|---|---|---|
| `TRIP_NOT_FOUND` | 404 | Chuyến không có hoặc không phải thành viên | |
| `TRIP_NOT_ONGOING` | 409 | Chuyến không đang đi, hoặc chưa có lịch trình | Về màn chuyến |
| `ONTRIP_DATE_OUT_OF_RANGE` | 422 (fieldError) | `date` không phải hôm nay hoặc ngày mai | |
| `ONTRIP_POSITION_INVALID` | 422 (fieldError) | `lat`, `lng` ngoài khoảng | Bỏ `position`, gọi lại |
| `ONTRIP_WEATHER_UNAVAILABLE` | — | **Không phải lỗi**: trả `200` với `weather.available = false` | Hiện "Vẫn chưa có dự báo" |

- **Gọi lại và đồng thời:** kết quả đổi theo thời gian; gọi lại tuỳ ý. Nên giới hạn tần suất `[chờ xác nhận — OQ-12]`.
- **Dữ liệu và quyền riêng tư:** khai ở §3.4. `position` là nhạy cảm, không ghi log (`04-conventions`: không log vị trí).
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): có `route-api` tính thời gian đi, chưa có thời tiết, chưa có `isIndoor`.
- **Đã chốt 17/12/2026:** CQ-D22, CQ-D23, CQ-D24.

### 2.2 `POST /api/app/v1/trip/trips/{tripId}/today/adjustments` — áp dụng cách đổi người dùng đã chọn

- **Mục đích:** đổi lịch theo đúng lựa chọn người dùng bấm ở màn Hôm nay.
- **Phủ:** AC-CD-52.2, 52.3 · R-09.2.
- **Màn gọi và luồng:** RD-66d khi chọn "Lùi giờ" hoặc "Bỏ qua, đi thẳng"; RD-66e khi chọn đổi giờ hoặc thay nơi. Thanh báo "Đã đổi lịch trình" kèm Hoàn tác ([itinerary.md](itinerary.md) §2.19).
- **Auth:** Bearer; `owner`, `editor`.
- **Header:** `Authorization`; `Idempotency-Key` bắt buộc.
- **Request:**

| Vị trí | Field | Kiểu | Bắt buộc | Ràng buộc | Phân loại | Mô tả |
|---|---|---|---|---|---|---|
| body | `type` | enum | ✔ | `shift_later` · `skip_to_next` · `swap_with_indoor` · `replace_with_indoor` | thường | Cách đổi |
| body | `activityId` | UUIDv7 | ✔ | Hoạt động của ngày xem | thường | Hoạt động bị đổi |
| body | `activityVersion` | integer | ✔ | `version` hiện tại của hoạt động | thường | Chống ghi đè |
| body | `shiftMinutes` | integer | ✔ nếu `shift_later` | 5–240, bội số của 5 | thường | Lùi bao nhiêu phút |
| body | `withActivityId` | UUIDv7 | ✔ nếu `swap_with_indoor` | Hoạt động trong nhà cùng ngày | thường | Đổi giờ với hoạt động này |
| body | `placeId` | UUIDv7 | ✔ nếu `replace_with_indoor` | Nơi trong nhà, thuộc điểm đến của chuyến | thường | Nơi thay thế |

```json
{ "type": "shift_later", "activityId": "01900000-0000-7000-8000-0000000a1004", "activityVersion": 2, "shiftMinutes": 20 }
```

- **Response `200`:** `ItineraryResult` ([itinerary.md](itinerary.md) §3.1) gồm lịch mới, `changedActivityIds` và `undo` (30 giây).
- **Quy tắc nghiệp vụ:**
  1. `shift_later`: lùi giờ bắt đầu của **hoạt động này**; hoạt động sau **chỉ lùi khi bị đè giờ** (R-09.2, AC-CD-52.2). Lùi qua nửa đêm: `422 ITINERARY_VALIDATION_FAILED`.
  2. `skip_to_next`: chuyển hoạt động sang mục "gợi ý chưa xếp giờ" của lịch (không xoá, dễ hoàn tác), và tính lại chặng tới hoạt động sau `[Sang chốt 17/12/2026 — CQ-D20]`.
  3. `swap_with_indoor`: đổi giờ bắt đầu giữa hai hoạt động cùng ngày; chặng tính lại.
  4. `replace_with_indoor`: thay nơi của hoạt động bằng `placeId`, giữ giờ, tính lại chặng; dùng đúng quy tắc [itinerary.md](itinerary.md) §2.10.
  5. Mọi cách đổi được ghi vào nhật ký chuyến ([collab.md](collab.md) §2.17) và đặt lại nhắc 30 phút (§1.4).
  6. Backend **không tự gọi** endpoint này; chỉ khi người dùng bấm (R-09.2).
- **Lỗi:** `TRIP_NOT_FOUND` 404 · `TRIP_NOT_EDITOR` 403 · `TRIP_NOT_ONGOING` 409 · `ONTRIP_ADJUSTMENT_INVALID` 422 (fieldError tại `type`, `shiftMinutes`, `withActivityId`, `placeId`) · `ITINERARY_ACTIVITY_VERSION_CONFLICT` 409 (hoạt động đã đổi từ khi mở màn; app tải lại §2.1) · `ITINERARY_ACTIVITY_NOT_FOUND` 404 · `ITINERARY_PLACE_NOT_ALLOWED` 422 · `ITINERARY_VALIDATION_FAILED` 422 · `COMMON_IDEMPOTENCY_*`.
- **Gọi lại và đồng thời:** cùng `Idempotency-Key` ⇒ cùng kết quả, không áp dụng hai lần.
- **Dữ liệu và quyền riêng tư:** không nhận vị trí; chỉ đổi dữ liệu lịch.
- **Khác GĐ1:** **endpoint mới**.
- **Đã chốt 17/12/2026:** CQ-D20.

## 3. Mô hình dữ liệu

### 3.1 `TodayView`

| Field | Kiểu | Null | Nghĩa của null | Phân loại | Mô tả |
|---|---|---|---|---|---|
| `tripId` | UUIDv7 | — | | thường | |
| `date` | `YYYY-MM-DD` | — | | thường | |
| `dayIndex` | integer | — | | thường | Ngày thứ mấy của chuyến, từ 1 |
| `serverTime` | ISO UTC | — | | thường | Giờ máy chủ lúc tính |
| `status` | enum | — | | thường | `in_progress` · `day_done` · `not_started` · `no_plan` |
| `next` | object | ✔ | `day_done`, `no_plan` | PII (tên nơi) | `activity` (`activityId`, `placeName`, `startTime`, `isIndoor`), `travelMinutes` (null nếu không tính được), `travelMode`, `travelSource` (`position` · `leg` · null), `leaveBy` (`HH:mm`, null nếu chưa biết `travelMinutes`) |
| `delay` | object | ✔ | Không có nơi kế tiếp | thường | `expectedLateMinutes` (null nếu không tính được), `warn`, `options[]` (`shift_later`, `skip_to_next`; rỗng khi `warn = false`) |
| `weather` | object | — | | thường | `available`; `hours[]`: `time`, `tempC`, `rainProbabilityPercent` |
| `rainAlerts` | object[] | — | | PII (tên nơi) | Mỗi mục: `activityId`, `placeName`, `startTime`, `rainProbabilityPercent`, `options[]` |
| `nearby` | object[] | — | | PII (tên nơi) | Mỗi mục: `place` (`Place`, [itinerary.md](itinerary.md) §3), `travelMinutes`, `travelMode` |

### 3.2 `Place.isIndoor`

Field mới của `Place` (itinerary.md §3): boolean, `null` là chưa biết. Cần Backend bổ sung vào dữ liệu địa điểm (GĐ1 [place-api.md](../../../specs/afp-ecosystem/api-contracts/place-api.md) chưa có) `[Sang chốt 17/12/2026 — CQ-D22]`.

### 3.3 Thông điệp đẩy nhắc lịch (`activity_reminder`)

Gửi qua FCM dạng thông báo kèm dữ liệu (nhóm G). Nội dung chữ do Backend dựng theo `Accept-Language` của thiết bị.

| Field | Kiểu | Null | Mô tả |
|---|---|---|---|
| `type` | string | — | `activity_reminder` |
| `tripId`, `activityId` | UUIDv7 | — | Để app mở đúng màn |
| `startsAt` | ISO UTC | — | Giờ bắt đầu hoạt động |
| `placeName` | string | — | Tên nơi |
| `travelMinutes` | integer | ✔ | Thời gian đi theo chặng trong lịch; `null` nếu không có chặng tới |
| `title`, `body` | string | — | Chữ hiện trên màn khoá, ví dụ "Sắp tới Quán Bà Dưỡng" và "12:00 · đi mất khoảng 18 phút" |

Nội dung chữ **không** chứa vị trí người dùng.

### 3.4 Dữ liệu gửi dịch vụ ngoài — khai Data safety

| Gửi | Tới | Không gửi |
|---|---|---|
| Toạ độ của nơi cần dự báo và giờ (§2.1 `weather`) | Nhà cung cấp dự báo thời tiết (E-09, OQ-15) | Mã tài khoản, tên, tên chuyến, vị trí người dùng |
| Toạ độ xuất phát (vị trí thiết bị khi có `position`, hoặc nơi trong lịch) và toạ độ đích | Dịch vụ tính thời gian đi (như `route-api`) (Sang chốt 17/12/2026, CQ-D23) | Mã tài khoản, tên, tên chuyến |

Toạ độ của **nơi du lịch** là dữ liệu công khai. **Vị trí thiết bị** được gửi sang dịch vụ tuyến đường **chỉ khi người dùng đã bật vị trí** và chỉ để tính thời gian đi (Sang chốt 17/12/2026, CQ-D23). Hệ quả: Data safety phải khai "vị trí chính xác, chia sẻ với bên cung cấp dịch vụ tuyến đường" khi dịch vụ đó là bên thứ ba; Backend gửi toạ độ thuần, không kèm mã tài khoản, và không lưu lại ở phía mình. Người dùng không bật vị trí thì không có vị trí nào đi ra ngoài (dùng chặng trong lịch).

### Enum

| Enum | Giá trị → nghĩa | Nguồn |
|---|---|---|
| `TodayView.status` | `in_progress` còn hoạt động · `day_done` đi xong ngày · `not_started` chưa tới hoạt động đầu · `no_plan` ngày trống | AC-CD-52.6 |
| `delay.options[]` | `shift_later` lùi giờ nơi này · `skip_to_next` bỏ qua đi thẳng nơi sau | AC-CD-52.2 |
| `rainAlerts[].options[].type` | `swap_with_indoor` đổi giờ với nơi trong nhà · `replace_with_indoor` thay bằng nơi trong nhà khác | AC-CD-52.3 |
| `travelSource` | `position` từ vị trí thiết bị · `leg` từ chặng trong lịch | AC-CD-52.1 |
| `nearbyKind` | `food` · `cafe` · `attraction` · `any` | AC-CD-52.5 `[Sang chốt 17/12/2026 — CQ-D22]` |

App gặp giá trị lạ: README §1.1.

### Vòng đời

| Từ | Sang | Do việc gì |
|---|---|---|
| `not_started` | `in_progress` | Tới giờ hoạt động đầu của ngày |
| `in_progress` | `day_done` | Hoạt động cuối đã qua |
| Nhắc 30 phút | Đặt, huỷ, đặt lại | §1.4 |

### Lỗi theo trường

Dùng khuôn `fieldErrors` của [trip.md](trip.md) §3.

### Lưu trữ và quyền riêng tư

| Dữ liệu | Phân loại | Nằm ở | Giữ bao lâu | Khi xoá tài khoản |
|---|---|---|---|---|
| Vị trí thiết bị (`position`) | **Nhạy cảm** | Chỉ trong bộ nhớ lúc xử lý | Không lưu, không log | Không có |
| Dự báo thời tiết | thường | Bộ nhớ đệm Backend | Tối đa 30 phút `[Sang chốt 17/12/2026 — CQ-D24]` | Không liên quan tài khoản |
| Lịch nhắc | thường | Cơ sở dữ liệu Backend | Tới giờ nhắc hoặc khi huỷ | Xoá |
| Mã thiết bị nhận đẩy | thường | [notification.md](notification.md) §2.5 | Tới khi đăng xuất, xoá thiết bị | Xoá |

## 4. Mã lỗi

Mã chung: README §1.3. `TRIP_NOT_FOUND`: [trip.md](trip.md) §4. `TRIP_NOT_EDITOR`, `ITINERARY_*`: [itinerary.md](itinerary.md) §4.

| Code | HTTP | messageVi | messageEn | App làm gì |
|---|---|---|---|---|
| `TRIP_NOT_ONGOING` | 409 | Chuyến này chưa hoặc không còn đang đi. | This trip isn't in progress. | Về màn chuyến |
| `ONTRIP_DATE_OUT_OF_RANGE` | 422 (fieldError) | Chỉ xem được hôm nay và ngày mai. | You can only view today and tomorrow. | |
| `ONTRIP_POSITION_INVALID` | 422 (fieldError) | Vị trí chưa hợp lệ. | Invalid position. | Bỏ vị trí, gọi lại |
| `ONTRIP_ADJUSTMENT_INVALID` | 422 (fieldError) | Cách đổi lịch này chưa hợp lệ. | This change isn't valid. | Tải lại §2.1 |

## 5. Mock

Bearer `mock:user-a`, `mock:viewer`. Chuyến `…0b0001` đang đi, hôm nay là ngày 1, giờ máy chủ mock là 11:40.

| Đầu vào | Kết quả |
|---|---|
| `POST …/today` không `position` | `travelSource = leg`, `travelMinutes = 15`, `warn = false` |
| `POST …/today` có `position` xa, ước tính trễ 20 phút | `warn = true`, `options = ["shift_later","skip_to_next"]` |
| Ngày mai trời mưa 70% ở nơi ngoài trời | `rainAlerts` có 1 mục, 2 `options` |
| Bearer `mock:weather-down` | `weather.available = false`, `hours = []` |
| Hoạt động cuối đã qua | `status = day_done`, `next = null` |
| `date` cách 3 ngày | `422 ONTRIP_DATE_OUT_OF_RANGE` |
| Chuyến không đang đi | `409 TRIP_NOT_ONGOING` |
| `POST …/today/adjustments` `shift_later` 20 phút | `200`, `undo` có |
| Như trên với `mock:viewer` | `403 TRIP_NOT_EDITOR` |
| `activityVersion` cũ | `409 ITINERARY_ACTIVITY_VERSION_CONFLICT` |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm D phần 6: màn Hôm nay (nơi kế tiếp, trễ giờ, thời tiết, mưa, nơi gần), áp dụng cách đổi, quy tắc và nội dung nhắc 30 phút. Nguồn: PRD v0.8 FR-CD-52, 53. Chờ duyệt | Chưa. Endpoint mới; gọi dịch vụ ngoài (thời tiết, tuyến đường); cần field `isIndoor` ở dữ liệu địa điểm |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-D20 | "Bỏ qua, đi thẳng nơi sau" xử lý hoạt động bị bỏ thế nào: xoá, đánh dấu bỏ qua, hay chuyển sang "gợi ý chưa xếp giờ" | §2.2 | **Đã chốt 17/12/2026 như bản nháp:** Chuyển sang "gợi ý chưa xếp giờ" |
| CQ-D21 | Nhắc 30 phút do Backend đẩy qua FCM (PRD FR-NN-90) hay app đặt thông báo cục bộ (TECH-ARCHITECTURE v0.3 §4.9) | §1.4 | **Đã chốt 17/12/2026 (Sang):** Backend đẩy qua FCM |
| CQ-D22 | Dữ liệu địa điểm có `isIndoor` không; danh sách `nearbyKind` | §2.1, §3.2 | **Đã chốt 17/12/2026 như bản nháp:** Cần bổ sung `isIndoor`; chưa có thì `rainAlerts` rỗng |
| CQ-D23 | Tính thời gian đi từ vị trí thiết bị: gửi vị trí cho dịch vụ tuyến đường bên thứ ba, hay ước tính đường chim bay để không gửi vị trí | §2.1, §3.4 | **Đã chốt 17/12/2026 (Sang):** gửi vị trí cho dịch vụ tuyến đường khi người dùng đã bật vị trí; khai Data safety |
| CQ-D24 | Giờ hiện tại theo máy chủ; tần suất làm mới 5 phút; bộ nhớ đệm dự báo 30 phút | §1.2, §2.1 | **Đã chốt 17/12/2026 như bản nháp:** Như vừa nêu |
| OQ-15 | Nguồn dự báo thời tiết theo giờ | §2.1 | Mở |
