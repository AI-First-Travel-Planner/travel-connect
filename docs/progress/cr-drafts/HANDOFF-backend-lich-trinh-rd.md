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

**Trạng thái: chờ Sang duyệt trước khi gửi Backend.**

- **Màn cần:** RD-31f, RD-31g, thời gian giữa hai nơi liền nhau.
- **Hiện có:** `GET /routing/destination-order` (`route-api.md` v0.2 §3.2) chỉ trả tổng của hai thứ tự.
- **Cần thêm:** số phút của từng chặng liền nhau, cho cả thứ tự đang có và thứ tự đề xuất, tính theo đúng `intercityTransport` đã gửi. Tên field và cấu trúc do backend đề xuất qua CR contract.
- **Khi thiếu dữ liệu:** cho biết chặng nào thiếu (giá trị `null`) kể cả khi `status` là `insufficient_data`, để app ghi "chưa xác định" đúng chặng đó.
- **Ràng buộc:** field thêm mới, không đổi field cũ; tổng các chặng bằng tổng đang trả; số phút chưa làm tròn, app làm tròn khi hiện.
- **Trong lúc chờ:** app ẩn thời gian từng chặng (Sang chốt 24/12). Có contract mới thì mở phiếu riêng để hiện lại.

## D. Câu kể, lịch chia sẻ, huỷ lượt (TASK-084 §13)

**Trạng thái: chờ Sang duyệt trước khi gửi.**

- **Tạo chuyến từ câu kể (B-14).** Màn cần: RD-01. Đặc tả đã có ở `docs/rd-spec/api-contracts/trip.md` §2.3 `POST /trip/trips/from-narrative`; staging chưa có. Có rồi thì câu kể tạo chuyến và lượt AI ngay, bỏ bước RD-31.
- **Danh sách lịch chia sẻ cho Trang chủ.** Màn cần: RD-01, mục "Lịch trình mọi người đã đi". Backend có đọc theo hồ sơ (`/community/profiles/{id}/shared-trips`), theo nơi (`/community/places/{id}/shared-trips`) và tạo bản sao (`POST /community/shared-trips/{id}/copies`), chưa thấy danh sách công khai chung. Hỏi backend: `GET /community/feed` có dùng cho mục này được không, hay cần route riêng trả tên lịch, ảnh, số ngày, số điểm dừng, người đăng.
- **Huỷ lượt AI (B-15).** Màn cần: RD-61. Đặc tả `docs/rd-spec/api-contracts/plan.md` §2.3; contract đang ký đã gỡ route này ở v0.10. Có route thì viết phiếu riêng thêm nút Huỷ.

## G. Danh mục điểm đến còn thiếu (BUG-025)

**Trạng thái: Sang chốt đưa vào handoff 24/12, chưa gửi.**

- **Màn cần:** RD-01 (câu kể), RD-31 (chọn điểm đến), RD-62, RD-63.
- **Hiện có:** danh mục chỉ có 6 điểm đến: Đà Nẵng, Hội An, Đà Lạt, Hà Nội, Vũng Tàu, TP.HCM (`V5__trip.sql`, `travel-backend` `origin/main` 47385e4; chưa đối chiếu trực tiếp staging).
- **Cần thêm 11 nơi app đã đọc được từ câu kể:** Huế, Nha Trang, Hà Tiên, Sa Pa, Ninh Bình, Hạ Long, Quy Nhơn, Phan Thiết, Cần Thơ, Phú Quốc, Lý Sơn.
- **Dữ liệu đi kèm mỗi nơi:** địa điểm tham quan, quán ăn, chỗ ở đủ để AI lên lịch; thời gian đi lại giữa các điểm đến (`destination-order`).
- **Đề nghị trả lời:** thứ tự và thời điểm nạp từng nơi.
- **Trong lúc chờ:** nơi chưa có trong danh mục thì không tạo chuyến được; app không tự đoán `id`.

## E. Mong muốn khi lên lịch lại (TASK-085 §13)

**Trạng thái: chờ Sang duyệt trước khi gửi.**

- **Mong muốn khi lên lịch lại.** Màn cần: RD-62d. Hiện có: `POST /planner/trips/{tripId}/plan-jobs` nhận `{}`. Cần thêm hai field tuỳ chọn theo `docs/rd-spec/api-contracts/plan.md` §2.1: `adjustments` (0 đến 5 giá trị: `more_relaxed`, `less_travel`, `cheaper`, `more_food`, `more_outdoor`) và `extraNarrative`. Không gửi thì chạy như hiện nay. Có rồi thì mở phiếu dựng lại tấm chọn.
- **Chỉnh sửa đi theo phương án khi chọn** (AC-AI-20.3): đã nằm ở B-13, chỉ dẫn chiếu.

## Bổ sung từ TASK-032 (thêm địa điểm vào lịch) · chờ Sang duyệt

> Đối chiếu trên `travel-backend` `47385e4`. App đã ghi lịch bằng `PUT …/itinerary/activities` và tìm nơi bằng `GET /place/destinations/{destinationId}/places`; các phần dưới chưa có đường nào trên staging.

| # | Cần | App đang làm trong lúc chờ |
|---|---|---|
| 1 | Route thêm một nơi vào "gợi ý chưa xếp giờ" (`unscheduledSuggestions`); `PUT` bắt buộc có giờ | RD-63m ẩn hàng "Thêm thành", lựa chọn "Chưa xác định ngày giờ" |
| 2 | Field chỗ ở đang chọn của chuyến và route đổi chỗ ở, chi phí lưu trú tính lại | Xem được danh sách chỗ ở, chạm thì báo chưa đổi được |
| 3 | Nơi nhập tay hoặc ghim vị trí trong `PUT …/activities` (TASK-033 đang bị chặn) | Hai nút "Ghim vị trí", "Nhập thủ công" báo chưa hỗ trợ |
| 4 | Tour trong tìm nơi (TASK-034 đang bị chặn) | Chip Tour không gọi mạng, ghi chưa có dữ liệu |
| 5 | `Place` có ảnh (BLOCKERS B-06), địa chỉ, khoảng cách | Dòng nơi hiện ô biểu tượng, không có địa chỉ và khoảng cách |
| 6 | Bổ sung thời lượng tham quan cho quán ăn, chỗ ở và phần nơi tham quan còn thiếu | Người dùng tự chọn thời lượng trước khi thêm |
