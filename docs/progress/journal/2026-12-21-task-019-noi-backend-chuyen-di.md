# TASK-019 · Danh sách và xoá chuyến đi đọc từ backend staging

Người chịu trách nhiệm: Sang

## Ghi nhận
- Sang chốt "vào TASK-019 ngay" → làm TASK-019 trước TASK-018, treo thứ tự "TASK-018 trước" (`00-authority` §C).
- Q3: `main_dev.dart` cũng gọi staging; A3 cho phép sửa hai test `data_overrides_test.dart`, `remote_overrides_identity_test.dart` (Type B, `00-authority` §A). Thực tế chỉ `data_overrides_test.dart` có kỳ vọng "dev đọc fixture" nên chỉ tệp đó đổi; `remote_overrides_identity_test.dart` giữ nguyên.

## Việc làm
- DTO staging (`StagingTripSummaryDto`…), mapper `TripSummary` (tên chuyến ghép từ điểm đến, phase theo giờ VN, trạng thái lịch từ `planning`/`hasItinerary`/`itineraryMismatch`).
- `TripManageApi` (`GET /trips`, `GET /trips/{id}`, `DELETE /trips/{id}`) và `RemoteTripManageRepository`; xem trước xoá suy từ `GET /trips/{id}`.
- `loadTrips` gộp mọi trang, tính counts từ toàn bộ; `sortTripsForList` dùng chung bản giả và bản thật.
- `data_overrides.dart`: dev và remote cùng dùng repository thật; bỏ fixture ở dev.
- Thẻ Đang đi ẩn dòng việc kế tiếp khi chưa biết (`nextActivityKnown`, A4).
- Test cũ phụ thuộc chuyến cục bộ/fixture: chỉ đổi phần dựng bằng `test/support/legacy_trip_overrides.dart`, không đổi kỳ vọng.

- Tệp ngoài §12, cần để giữ test cũ chạy: `test/support/legacy_trip_overrides.dart` (mới), `test/itinerary_flow_test.dart`, `test/trips_screen_today_test.dart` (chỉ phần dựng).
- Review: APPROVE, năm điểm nhẹ không chặn (các tệp ngoài §12 ở trên, câu A3 đã sửa, test màn hình remote dùng giờ VN thật với biên vài ngày).

## Kiểm tra
- `flutter analyze`: sạch. `flutter test`: +453, 5 bỏ qua (ca staging). Build `dev --debug` và `check-android.sh devDebug` đạt.

## Chưa làm / ghi chú
- A5: thêm SP vào `TEST_PLAN.md` (việc riêng). Bump gitlink `specs/` qua PR.
- Chưa đo ngưỡng 2 giây trên máy thật.
- Chuyến tạo ở app chưa lên máy chủ không hiện ở RD-11 tới TASK-020 (A2).
- `trip_manage_dto.freezed.dart` đã tái sinh bằng build_runner.
