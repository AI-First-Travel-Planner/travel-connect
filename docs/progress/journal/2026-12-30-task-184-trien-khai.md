# TASK-184 — chấm sao, viết và xoá đánh giá ở RD-06

- Quy trình cỡ L, phiếu PASS `/task-review`, spec ghim `01c47a0`. Gọi backend thật, không thêm route, package.
- Làm: điểm đầu trang lấy từ `review-summary` thay `Place.rating`; khối "Tổng quan đánh giá", "Xếp hạng và đánh giá" / "Đánh giá của bạn"; màn viết RD-06k (gửi, sửa, xoá, Hoàn tác).
- Quyết định: lệnh gửi, xoá, Hoàn tác nằm ở `placeReviewActionsProvider`, không tự huỷ, nên chạy tới cùng khi đã đóng màn viết hoặc rời RD-06 (§6 luật 5, 11). Trang đang mở tự đăng ký để nhận kết quả.
- Thêm so với phiếu: hai lệnh của cùng một nơi chạy lần lượt, để đóng màn viết lúc đang gửi rồi gửi lại thì máy chủ giữ bản gửi sau.
- `rate_place_screen.dart` có đoạn tìm `Scaffold` trên cùng giống `_visibleMessenger` của `community_widgets.dart`: hàm đó là private và file đó ngoài danh sách của phiếu.
- `build_runner` sinh lại cả DTO khác (chỉ khác trình bày): trả về bản cũ, chỉ giữ `place_review_dto.*`.
- Kiểm (đã gộp `main` `331bba72`): `flutter analyze` sạch; `flutter test test/features/place test/core/di` và 7 file test của màn mở RD-06 (`test/app`, `explore_map`, `itinerary`, `trip_create`): 348 ca đạt; `flutter build apk --flavor dev --debug` đạt.
- Chưa làm: TC-T184-25 với token staging, SP-47 trên máy thật, coverage.
- Review lần 1 (`a9cac86a`, `ac04b657`): REQUEST CHANGES, hai điểm bắt buộc.
  - Màn viết mở từ bản cũ lúc lệnh sửa còn chạy, xoá rồi Hoàn tác thì ghi đè bản mới. Sửa: khoá sao và nút sửa trên RD-06 tới khi lệnh xong; test đỏ `ac4e06bb`.
  - Nhật ký gỡ lỗi dev, staging chưa che `content`, `displayName`: `BUG-045`, test đỏ `98715b23`. Ghi nhận: Sang chốt "review xong thì sửa các điểm bắt buộc rồi mở PR" → sửa trong nhánh này, treo danh sách file §12 cho `debug_log_redactor.dart` và test của nó.
- Kiểm lại trên `167fa655` (đã gộp `main` có TASK-136, 195): `flutter analyze` sạch; `flutter test test/core/debug_log test/features/place test/core/di` và 7 file test của màn mở RD-06: 480 ca đạt.
- Review: APPROVE (lần 2, `167fa655`). Ghi chú để TASK-185, 186: làm mờ năm sao lúc bị khoá.
- Để lại, không chặn: màn ngang có bàn phím ở RD-06k có thể tràn (thử lúc làm SP-47); đoạn tìm `Scaffold` trên cùng còn lặp với `community_widgets.dart`.
