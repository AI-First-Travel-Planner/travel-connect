# HANDOFF backend · Bảng tin "nơi đang ở" theo vị trí (RD-60)

> Trạng thái: **Sang chốt nội dung 28/12/2026** · CR-018 nháp ở travel-spec PR #188, chờ Bình xem phần contract. Đối chiếu travel-backend `origin/main` ngày 28/12/2026 (`community/domain/FeedTab.java` chỉ có `FOR_YOU`, `FOLLOWING`) và contract `community-api.md` v0.1.3 §2.7 ở spec `f04ec6b`.
> Nguồn: F-61 (Should) · AC-KP-61.1 "tab nơi đang ở: bài trong 15 km, gần trước" · `rd-60-kham-pha.md` dòng 26, 63 · NFR-06. App đi kèm: `ADR-AP-04-vi-tri-thiet-bi.md`. BLOCKERS B-29.
> Contract cần sửa: `community-api.md` (thêm giá trị enum, thêm query, thêm 1 field nullable) và `place-api.md` (thêm 1 route). Chỉ thêm (additive), không đổi field cũ.

## Tóm tắt
App sẽ gửi toạ độ đã làm tròn khi người dùng cho quyền vị trí. Backend cần trả bài trong 15 km, gần trước, kèm khoảng cách, và trả tên nơi người dùng đang ở để ghi lên tab. Hiện tab ghi cố định "Đà Nẵng" và không có bài.

## Staging đã có, dùng lại
- `GET /community/feed?tab=for_you&destinationId=…`: app dùng khi người dùng không cho vị trí (lọc theo thành phố của chuyến đang đi). Không cần sửa.
- `Place.coordinates` (`place-api.md` §3), cách tính 15 km theo đường chim bay của `GET /place/places/{placeId}/nearby` (§2.3): nên dùng chung cách tính.

## Cần thêm

### 1. `GET /api/app/v1/community/feed?tab=nearby&lat=…&lng=…`
- `FeedTab` thêm `nearby`. Với `nearby`, `lat` và `lng` bắt buộc; `limit`, `offset` như cũ; `destinationId` bị bỏ qua.
- App gửi toạ độ làm tròn 2 chữ số thập phân (vd `lat=16.05&lng=108.22`).
- Bán kính cố định 15 km theo đường chim bay. Gần trước; bằng khoảng cách thì mới đăng trước, rồi theo `id`.
- Lọc bỏ giống `for_you`: chỉ `public`, bỏ bài đã ẩn, người đã ẩn, chặn hai chiều.
- Bài được tính và cách tính khoảng cách (Sang chốt 28/12: lấy cả chuyến chia sẻ):
  - `shared_trip`: chuyến có ít nhất một nơi trong lịch có toạ độ nằm trong 15 km; khoảng cách là khoảng cách tới nơi gần nhất.
  - `check_in` (khi v0.2 có): khoảng cách tới nơi check-in.
- `FeedItem` (§3.8) thêm `distanceKm: number | null`, làm tròn 1 chữ số. Chỉ có giá trị ở tab `nearby`; tab khác trả `null`.
- Lỗi:

| Mã | HTTP | Khi nào |
|---|---|---|
| `COMMON_VALIDATION_FAILED` | 422 | `tab=nearby` mà thiếu `lat` hoặc `lng`; `lat` ngoài −90…90, `lng` ngoài −180…180 |

Không có bài nào trong 15 km thì trả `200`, danh sách rỗng. App hiện "Chưa có bài nào quanh {tên nơi}".

### 2. `GET /api/app/v1/place/areas/nearest?lat=…&lng=…`: tên nơi đang ở
- Envelope danh sách chỉ có `data` và `pagination` (`_conventions.md` dòng 42), nên tên nơi tách thành route riêng thay vì nhét vào bảng tin.
- Response `200`: `{ "destinationId": "…", "name": "Đà Nẵng" }`: điểm đến gần nhất theo toạ độ của điểm đến (hoặc vùng chứa điểm đó, Backend chọn cách).
- Không có điểm đến nào trong 50 km: `200` với `data = null`. App ghi "Gần bạn".
- Lỗi: `COMMON_VALIDATION_FAILED` 422 như mục 1.
- Bản đồ khám phá RD-02 ("gần bạn", AC-KP-66.2) có thể dùng lại route này.

### 3. Mock
- Trong `community-api.md` §5 và `place-api.md` §5, thêm một toạ độ mẫu ở Đà Nẵng có ≥2 chuyến trong 15 km và một toạ độ ngoài biển không có bài, để app test được cả danh sách và trạng thái rỗng.

### 4. Quyền riêng tư (bắt buộc, `00-authority` §D)
- **Không lưu** toạ độ của người dùng vào CSDL, không gắn với tài khoản, chỉ dùng để tính trong lượt gọi.
- **Không log** `lat`, `lng`: query string thường lọt vào access log, log của gateway và bản ghi trace. Cần che hai tham số này ở mọi lớp log.
- Có hai cam kết này thì app khai Data safety là "xử lý tạm thời". Không làm được thì báo ở issue để app khai lại.

## Đã chốt (Sang, 28/12/2026)
1. Tab "nơi đang ở" gồm cả **chuyến chia sẻ** (tính theo nơi gần nhất trong lịch), không chỉ bài check-in. Staging chưa có bài check-in (`HANDOFF-backend-cong-dong.md`), nên trước mắt tab chỉ có chuyến chia sẻ.

## Còn mở
1. Bán kính tìm tên nơi là 50 km (mục 2): số đề xuất, chưa đo. Backend thấy không hợp thì đề xuất số khác ở issue.

Backend thấy điểm nào không làm được thì báo ở issue trước khi ký contract.

## Backend xong khi
- [ ] `GET /community/feed?tab=nearby&lat=16.05&lng=108.22` trả bài trong 15 km, gần trước, mỗi bài có `distanceKm`.
- [ ] Bằng khoảng cách: mới đăng trước.
- [ ] Thiếu `lat` hoặc sai khoảng giá trị: `422 COMMON_VALIDATION_FAILED`.
- [ ] Bài ẩn, người ẩn, người chặn không có trong tab.
- [ ] `GET /place/areas/nearest` trả tên ở Đà Nẵng; toạ độ ngoài biển trả `data = null`.
- [ ] Access log và trace không chứa `lat`, `lng`.
- [ ] Contract đã ký; OpenAPI staging có `nearby`, `distanceKm` và route mới.

## Việc phía app khi có API
- Phiếu cỡ L theo ADR-AP-04: seam vị trí, xin quyền lúc mở tab, gọi hai route trên, dự phòng theo chuyến đang đi.
- `remote_feed_repository.dart`: `FeedTab.nearby` thôi trả `UnsupportedFailure`, gửi `lat`, `lng`.
- Bỏ chuỗi cố định `exploreNearbyCity`; tên tab lấy từ mục 2.
- Hiện `distanceKm` trên thẻ bài theo thiết kế; `null` thì không hiện, không ghi "0 km".
