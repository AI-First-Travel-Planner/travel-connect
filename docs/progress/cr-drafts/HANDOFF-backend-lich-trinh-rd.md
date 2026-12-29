# Handoff cho Backend · Lịch trình theo bộ RD: field của hoạt động và route sửa từng thao tác

> Gửi: Backend TL (`travel-backend`). Người yêu cầu: Sang, chốt 23/12/2026. Ghi vết: `docs/progress/journal/2026-12-23-plan-noi-backend-luong-chuyen.md`.
> Đặc tả đã có, không cần viết lại: `travel-connect` `docs/rd-spec/api-contracts/itinerary.md` v0.1-draft (gọi tắt **RD**). Bản backend đang chạy khớp `itinerary-api.md` v0.11 (gọi tắt **GĐ1**).
> Đối chiếu trên `travel-backend` `origin/main` `47385e4` (21/12): `ItineraryController.java`, `ItineraryResponse.java`.

## Vì sao cần

App đã có màn RD-57 (chi tiết hoạt động) và RD-63 (lịch từng ngày) gồm ghi chú, ngân sách riêng, nơi dự phòng, xoá, đổi thứ tự, hoàn tác (TASK-028, 029). Các màn này đang chạy trên dữ liệu giả vì backend chưa có field và route tương ứng. TASK-051 sẽ cho app đọc lịch trình thật qua `GET`. Khi backend chưa có các phần dưới đây, app phải ẩn hoặc báo "chưa hỗ trợ".

## Cần thêm

### A. Field trong `GET …/itinerary` (RD §2.1, §3.3): additive, không phá client GĐ1

| Field (`Activity`) | Kiểu | Null | RD | Màn dùng |
|---|---|---|---|---|
| `version` | integer ≥ 1 | — | §3.3 | RD-57, mọi thao tác sửa (409 theo hoạt động) |
| `position` | integer từ 1 | — | §3.3, §2.1 quy tắc 2 | RD-63 thứ tự, độc lập với giờ (CQ-C01) |
| `kind` | `attraction` · `dining` · `lodging` · `tour` | — | §3.3 | RD-63, RD-57 |
| `durationMinutes` | integer | ✔ | §3.3 | RD-57 đổi giờ |
| `backup` | `{ place: Place }` | ✔ | §3.3 | RD-57f nơi dự phòng |
| `note` | string ≤ 500 (PII, không log) | ✔ | §3.3 | RD-57c ghi chú |
| `budgetVnd` | integer > 0 | ✔ | §3.3 | RD-57h ngân sách riêng, chi phí |
| `warnings[].suggestedStartTime` | `HH:mm` | ✔ | §3.3 | RD-57 gợi ý giờ |
| `Place.origin` | `catalog` · `user_manual` · `user_pinned` | — | §3.3 | RD-57 |
| `unscheduledSuggestions[].id` | UUIDv7 | — | §3.2 | RD-63 gợi ý chưa xếp giờ |

Ngày không có hoạt động vẫn nằm trong `days` với `activities = []` (RD §2.1 quy tắc 1).

### B. Route sửa theo thao tác (RD §2.4 → §2.8, §2.19), trả `ItineraryResult` (§3.1)

Xếp theo thứ tự app cần:

| # | Route | RD | App gọi ở |
|---|---|---|---|
| 1 | `PATCH …/itinerary/activities/{activityId}` merge patch: `version`, `date`, `startTime`, `durationMinutes`, `isPinned`, `note`, `budgetVnd`, `backupPlaceId` | §2.4 | RD-57 đổi giờ, chuyển ngày, cố định, ghi chú, ngân sách, dự phòng |
| 2 | `DELETE …/itinerary/activities/{activityId}?version=` | §2.5 | RD-57 xoá |
| 3 | `POST …/itinerary/undo` (`undoToken`, `Idempotency-Key`) | §2.19 | Thanh báo Hoàn tác 5 giây |
| 4 | `PUT …/itinerary/days/{date}/order` (`items[{activityId, version}]`) | §2.6 | RD-63i kéo đổi thứ tự |
| 5 | `POST …/itinerary/activities/{activityId}/backup-swap` (`version`) | §2.8 | RD-57f đổi sang dự phòng |
| 6 | `GET /place/trips/{tripId}/places` | §2.2 | Chọn nơi dự phòng, thêm nơi |

Mã lỗi theo RD §4: `ITINERARY_ACTIVITY_VERSION_CONFLICT` 409 kèm `details.currentActivity`, `ITINERARY_NO_BACKUP`, `ITINERARY_UNDO_EXPIRED` 410, `ITINERARY_UNDO_CONFLICT` 409, `ITINERARY_NOTE_TOO_LONG`, `ITINERARY_BUDGET_NOT_POSITIVE`, `ITINERARY_BACKUP_NOT_ALLOWED`.

`PUT …/activities` (cả danh sách) và `PATCH` chỉ `isPinned` của GĐ1 giữ được hay bỏ là việc Backend chọn. RD §2.4 ghi rõ đây là thay đổi breaking với client GĐ1. App chưa gọi hai route này.

## Cần Backend trả lời

1. Nhận A, B không, và đợt nào. A tách làm trước được không? A là additive, app đọc được ngay.
2. Có đổi gì so với RD thì sửa RD trước (Backend là provider), app làm theo bản đã sửa.
3. Khi lên staging, báo sha để app chạy `test/staging` đối chiếu.

## Phía app trong lúc chờ

- TASK-051 đọc `GET` theo GĐ1. Các field ở mục A đọc là tuỳ chọn; vắng thì ẩn phần tương ứng, không dùng dữ liệu giả.
- Nút sửa trên RD-57, RD-63 báo "chưa hỗ trợ" cho tới khi có route ở mục B (phiếu 1.2).

## C. Thời gian từng chặng ở `destination-order` (TASK-083 §13)

**Trạng thái: Sang duyệt, đã gửi 24/12/2026 · [travel-backend #115](https://github.com/AI-First-Travel-Planner/travel-backend/issues/115).**

- **Màn cần:** RD-31f, RD-31g, thời gian giữa hai nơi liền nhau.
- **Hiện có:** `GET /routing/destination-order` (`route-api.md` v0.2 §3.2) chỉ trả tổng của hai thứ tự.
- **Cần thêm:** số phút của từng chặng liền nhau, cho cả thứ tự đang có và thứ tự đề xuất, tính theo đúng `intercityTransport` đã gửi. Tên field và cấu trúc do backend đề xuất qua CR contract.
- **Khi thiếu dữ liệu:** cho biết chặng nào thiếu (giá trị `null`) kể cả khi `status` là `insufficient_data`, để app ghi "chưa xác định" đúng chặng đó.
- **Ràng buộc:** field thêm mới, không đổi field cũ; tổng các chặng bằng tổng đang trả; số phút chưa làm tròn, app làm tròn khi hiện.
- **Trong lúc chờ:** app ẩn thời gian từng chặng (Sang chốt 24/12). Có contract mới thì mở phiếu riêng để hiện lại.

## D. Câu kể, lịch chia sẻ, huỷ lượt (TASK-084 §13)

**Trạng thái: Sang duyệt, đã gửi 24/12/2026 · [travel-backend #116](https://github.com/AI-First-Travel-Planner/travel-backend/issues/116).** Riêng danh sách lịch chia sẻ không gửi: `GET /community/feed?tab=for_you` trên staging đã trả mọi chuyến công khai.

- **Tạo chuyến từ câu kể (B-14).** Màn cần: RD-01. Đặc tả đã có ở `docs/rd-spec/api-contracts/trip.md` §2.3 `POST /trip/trips/from-narrative`; staging chưa có. Có rồi thì câu kể tạo chuyến và lượt AI ngay, bỏ bước RD-31.
- **Danh sách lịch chia sẻ cho Trang chủ.** Màn cần: RD-01, mục "Lịch trình mọi người đã đi". Backend có đọc theo hồ sơ (`/community/profiles/{id}/shared-trips`), theo nơi (`/community/places/{id}/shared-trips`) và tạo bản sao (`POST /community/shared-trips/{id}/copies`), chưa thấy danh sách công khai chung. Hỏi backend: `GET /community/feed` có dùng cho mục này được không, hay cần route riêng trả tên lịch, ảnh, số ngày, số điểm dừng, người đăng.
- **Huỷ lượt AI (B-15): không làm.** Sang chốt 24/12/2026 giữ quyết định DX-03 (contract gỡ route ở v0.10). RD-61 không có nút Huỷ.

## Bổ sung từ TASK-032 (thêm địa điểm vào lịch)

**Trạng thái: Sang duyệt, đã gửi 24/12/2026 · [travel-backend #117](https://github.com/AI-First-Travel-Planner/travel-backend/issues/117).** Mục 2 (đổi chỗ ở): travel-backend PR #113 đã thêm `lodgingOptions` vào `PUT …/activities`, đang chờ Backend xác nhận cách dùng.

> Đối chiếu trên `travel-backend` `47385e4`. App đã ghi lịch bằng `PUT …/itinerary/activities` và tìm nơi bằng `GET /place/destinations/{destinationId}/places`; các phần dưới chưa có đường nào trên staging.

| # | Cần | App đang làm trong lúc chờ |
|---|---|---|
| 1 | Route thêm một nơi vào "gợi ý chưa xếp giờ" (`unscheduledSuggestions`); `PUT` bắt buộc có giờ | RD-63m ẩn hàng "Thêm thành", lựa chọn "Chưa xác định ngày giờ" |
| 2 | Field chỗ ở đang chọn của chuyến và route đổi chỗ ở, chi phí lưu trú tính lại | Xem được danh sách chỗ ở, chạm thì báo chưa đổi được |
| 3 | Nơi nhập tay hoặc ghim vị trí trong `PUT …/activities` (TASK-033 đang bị chặn) | Hai nút "Ghim vị trí", "Nhập thủ công" báo chưa hỗ trợ |
| 4 | Tour trong tìm nơi (TASK-034 đang bị chặn) | Chip Tour không gọi mạng, ghi chưa có dữ liệu |
| 5 | `Place` có ảnh (BLOCKERS B-06), địa chỉ, khoảng cách | Dòng nơi hiện ô biểu tượng, không có địa chỉ và khoảng cách |
| 6 | Bổ sung thời lượng tham quan cho quán ăn, chỗ ở và phần nơi tham quan còn thiếu | Người dùng tự chọn thời lượng trước khi thêm |

## Bổ sung từ TASK-033, TASK-107 (nơi tự nhập, ghim vị trí)

**Trạng thái: Sang duyệt, gửi 26/12/2026 vào [travel-backend #117](https://github.com/AI-First-Travel-Planner/travel-backend/issues/117) mục 2.** Làm rõ dòng 3 của bảng TASK-032 ở trên.

> Kiểm `/v3/api-docs` staging 26/12: `…/itinerary/activities` chỉ có `PUT`; `Activity` bắt buộc `placeId`, `startTime`, `endTime`; không có `source`, `custom`. Đặc tả: RD `itinerary.md` §2.3, §3.1, §3.3, §4.

| # | Cần | Vì sao | App đang làm trong lúc chờ |
|---|---|---|---|
| H1 | `POST …/itinerary/activities` nhận `source = manual` và `pinned` với `custom { name, kind, coordinates }`, trả `201 ItineraryResult`; có `Idempotency-Key`, gửi lại cùng key thì trả kết quả cũ, không thêm lần hai | Đường lưu nơi người dùng tự đặt tên | Hai nút "Nhập thủ công", "Ghim vị trí" báo chưa hỗ trợ |
| H2 | `PUT …/itinerary/activities` nhận `placeId` của nơi tự nhập đang nằm trong chính lịch đó | App lưu lịch bằng cả danh sách. Không có H2 thì sau khi thêm một nơi tự nhập, mọi lần thêm nơi có sẵn đều bị `ITINERARY_PLACE_NOT_ALLOWED` | — |
| H3 | `Place` của nơi tự nhập: `id` ổn định qua các lần đọc, `name` trả đúng như đã gửi, `destinationId` là điểm đến của ngày, `origin` = `user_manual` hoặc `user_pinned`, giờ mở cửa và giá `unknown` | App nhận ra lần lưu trước đã vào lịch hay chưa bằng `origin`, tên, ngày, giờ | — |
| H4 | Xác nhận `custom.coordinates` là `{ "lat", "lng" }` như schema `Coordinates` | §2.3 không ghi kiểu con | — |
| H5 | Toạ độ trung tâm của điểm đến trong `GET /trip/destinations` (field mới, có thể `null`) | Mở bản đồ ghim đúng nơi. App đang tra theo tên trong danh sách cố định, thiếu nơi mới | Nơi không tra được thì mở khung nhìn cả nước |

**Cần Backend trả lời:** làm theo `POST` của RD hay mở rộng `PUT` hiện có. Chọn cách khác thì sửa RD trước, app làm theo bản đã sửa. Tên nơi, địa chỉ, toạ độ là PII, không ghi log.

## Bổ sung từ TASK-120 (sửa hoạt động trên lịch thật)

**Trạng thái: chờ Sang duyệt.** App đã gọi `PUT …/itinerary/activities` (đổi giờ, thời lượng, ngày, xoá, hoàn tác) và `PATCH …/activities/{activityId}` (`isPinned`). Vì vậy dòng 1 đến 3 của mục B không còn chặn các thao tác này. Ghi chú, ngân sách, dự phòng vẫn chờ mục A, B.

| # | Cần | Vì sao | App đang làm trong lúc chờ |
|---|---|---|---|
| G1 | Trả lời CQ-IT-03: thứ tự hoạt động trong ngày suy từ `startTime` (tạm, `itinerary-api.md` §2.8) hay là thứ tự riêng. Chọn thứ tự riêng thì cần route đổi thứ tự (mục B dòng 4) | AC-LT-25.3: đổi thứ tự mà giữ nguyên giờ | Ẩn "Đưa lên trước", "Đưa xuống sau" ở RD-57g |
| G2 | Xác nhận `PUT` có nhận lại `placeId` của nơi tự nhập (`user_manual`, `user_pinned`) vừa bị xoá khỏi lịch không, với `id = null` | Hoàn tác sau khi xoá nơi tự nhập (gần với H2) | Xoá nơi tự nhập thì không có nút Hoàn tác. Sang chốt 27/12: app không khôi phục loại này, giữ ẩn Hoàn tác |

## E. Tối ưu lịch trình RD-65 (TASK-123)

**Trạng thái: chờ Sang duyệt.** Sang chốt 27/12/2026: app chỉ dựng mục tiêu "Sắp lại điểm dừng", phần dưới đây ẩn tới khi staging có (journal `2026-12-27-task-123-toi-uu-lich-trinh.md`, BLOCKERS B-25).

> Kiểm `/v3/api-docs` staging 27/12: `POST …/itinerary/optimizations` (`previewOptimization`) có `OptimizationRequest.goal` pattern `less_travel_time`, chạy đồng bộ, trả `200`. Khớp `itinerary-api.md` v0.13 §2.10, §3.12 (CR-010 phương án A). Đặc tả cho phần còn thiếu: `travel-connect` `docs/rd-spec/api-contracts/optimize.md` v0.2-draft, PRD FR-LT-34.

| # | Cần | Vì sao | App đang làm trong lúc chờ |
|---|---|---|---|
| E1 | Mục tiêu "Gần hơn": sắp lại thứ tự **và** đổi quán trong `diningOptions` của ngày cho bớt đi đường. Kết quả ghi quán bị thay ("Thay {quán cũ}") | Page RD-65 câu phụ "Đổi thứ tự và quán để bớt đi đường". CR-010 để phần đổi quán cho CR sau | Không hiện dòng "Gần hơn" |
| E2 | Mục tiêu "Rẻ hơn" (RD-65d): đổi quán, chỗ ở, cách đi, giữ ngày đi và nơi tham quan. Mỗi thay đổi có tên cũ, tên mới, số tiền bớt. Có chi phí ước tính trước, sau, và trong hay vượt ngân sách | AC-LT-34.2, AC-LT-33.5 ("Tìm cách rẻ hơn" ở RD-64) | Không hiện dòng "Rẻ hơn". "Nhờ AI tiết kiệm hơn" ở RD-64 vẫn ẩn (TASK-095 §11 A2) |
| E3 | Chi phí chặng nội thành (`Leg.cost` hiện luôn `unknown`, §3.6) và tab "Ít tiền đi lại" ở RD-65f | AC-LT-34.2 đòi so tiền đi lại trước và sau | Khối so sánh ghi "Tiền đi lại: chưa xác định". Không hiện tab |
| E4 | Xác nhận `403` khi Người xem gọi §2.10 (R-07.4). §2.10 v0.13 chưa ghi mã này | App chưa ẩn nút theo vai trò (B-11) | Lỗi máy chủ đi dòng lỗi chung |

**Cần Backend trả lời:** làm E1 → E3 theo `optimize.md` (job `202`, ba mục tiêu) hay mở rộng §2.10 đồng bộ hiện có. Chọn cách khác thì sửa `optimize.md` trước, app làm theo bản đã sửa.

## F. Sửa chặng di chuyển RD-58 (TASK-030)

**Trạng thái: chờ Sang duyệt.** Sang chốt 28/12/2026: app chỉ làm phần xem chặng từ `Day.legs[]`, phần sửa ẩn tới khi staging có route (BLOCKERS B-31).

> Kiểm staging 30/12: `/v3/api-docs` không có route nào về chặng. Đặc tả cho phần thiếu: `travel-connect` `docs/rd-spec/api-contracts/itinerary.md` §2.14 → §2.16, §2.19; PRD FR-LT-31, FR-LT-32.

| # | Cần | Vì sao | App đang làm trong lúc chờ |
|---|---|---|---|
| F1 | Đổi phương tiện của một chặng trong tám loại, trả lại thời gian, quãng đường, chi phí của chặng đó, không đổi giờ hoạt động | AC-LT-31.2 | Tấm "Di chuyển" chỉ ghi phương tiện hiện tại |
| F2 | Thêm, sửa, xoá chặng tự nhập (bay, xe khách, tàu) có giờ đi, giờ tới, ngày tới; hoàn tác sau khi xoá | FR-LT-32, AC-LT-31.4 | Không có "Đặt giờ đi", "Thêm di chuyển" |
| F3 | Ghi chú của chặng tự nhập (tối đa 200 ký tự) | Page RD-58 có ô "Ghi chú: số xe, số ghế…"; contract nháp chưa có field | Không có ô ghi chú |

Chi phí chặng nội thành (`Leg.cost` luôn `unknown`) đã nêu ở E3: ô "Chi phí" của tấm ghi "chưa xác định".
