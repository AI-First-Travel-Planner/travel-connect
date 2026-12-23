# 2026-12-23 · TASK-051 RD-63, RD-57 đọc lịch trình đã lưu từ máy chủ

Ghi nhận: Sang chốt "Chốt Type B tại chỗ" cho 5 test cũ ngoài §12 → sửa kỳ vọng theo AC-09, AC-10, FR-T051-2, treo hard rule #3 cho đúng 5 ca: `test/core/di/data_overrides_test.dart` TC-15 (2 ca), `test/itinerary_flow_test.dart` dòng 137 (dev, remote) và 276. Cần PR travel-spec thêm hai file này vào §12 TASK-051.

- Làm: `RemoteItineraryRepository` + `ItineraryApi` (GET §2.7, hàm sửa trả `UnsupportedFailure`); DTO đọc field RD là tuỳ chọn, mapper suy `kind`/`position`/`version`/thời lượng; RD-63 nhánh server `ItineraryScreen.server`/`.summary`; RD-11 và RD-62 mở nhánh server; RD-57 ẩn Ghi chú, Ngân sách, Dự phòng khi null; `data_overrides` gắn bản thật, `app.dart` bỏ scope con.
- Quyết định: `UnsupportedFailure` là lớp con `ApiFailure` mã `APP_UNSUPPORTED` (§11 A2) để không vỡ `switch` đầy đủ ở `plan_job_controller.dart`. Snackbar dùng câu đề xuất §11 Q1. Số người hiện 1 vì `TripSummary` chưa đọc `travelerCount`. Thao tác sửa tại chỗ ở RD-63 (thêm, xoá, chuyển ngày, thêm nơi, đổi quán) cũng báo "chưa hỗ trợ". Tab Chi tiêu, Kỷ niệm, Ghi chú ẩn ở nhánh server (cần `Trip` cục bộ).
- Ngoài phạm vi, chưa sửa: hàng ngày/số người ở bìa RD-63 (`day_plan_view.dart` `_Cover`) tràn 99px ở bề rộng 392dp, có từ trước; test dùng 800dp như các test cũ.
- Kiểm: `flutter analyze` sạch · `flutter build apk --flavor dev --debug` đạt · `check-android.sh devDebug` đạt · staging không token đạt, TC-11 có token bỏ qua (chờ `STAGING_TRIP_ID`, §11 Q2).
