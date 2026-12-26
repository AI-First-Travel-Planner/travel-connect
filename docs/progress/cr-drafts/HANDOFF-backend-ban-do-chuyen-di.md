# HANDOFF backend · Bản đồ chuyến đi (RD-56)

> Trạng thái: **chờ Sang duyệt**. Từ TASK-086 §11 "Handoff cho backend". App đọc `GET …/routing/trips/{tripId}/itinerary/map` và `GET …/itinerary/trips/{tripId}/itinerary` ở backend `47385e4`; các mục dưới là chỗ staging chưa có, app đang ẩn hoặc báo thiếu.

## Staging chưa có

| # | Cần gì | Nguồn | App hiện khi thiếu |
|---|---|---|---|
| 1 | Địa chỉ và ảnh của nơi: `Place` không có hai field này | RD-56 "Dữ liệu hiển thị" | Dòng địa chỉ ghi tên điểm đến, không có ảnh |
| 2 | Endpoint bản đồ cho phương án chưa chọn | RD-63 phương án đang xem | Nút bản đồ giữ câu báo cũ |
| 3 | Đường vẽ cho chặng đi bộ (ADR-E05 S10) | FR-LT-35 | Không vẽ tuyến đi bộ |
| 4 | Chặng liên tỉnh trong dữ liệu bản đồ | `route-api.md` §2.1 | Không vẽ chặng liên tỉnh |
| 5 | OpenAPI staging trùng tên schema `Day`; app không sinh mã từ OpenAPI | `/v3/api-docs` | App tự viết DTO theo contract |

## Việc phía app khi có API
- Mục 1: đọc `address`, ảnh khi contract thêm; dòng địa chỉ và ảnh ở thẻ đã có chỗ.
- Mục 2: thêm lối vào cho `saved = false` ở `day_plan_view.dart` (`_openMap`).
