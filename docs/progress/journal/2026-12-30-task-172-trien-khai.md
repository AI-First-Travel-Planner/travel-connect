# 30/12/2026 · TASK-172 triển khai: Trang cá nhân đọc chuyến đi thật

- Nhánh `app/feat/task-172` từ `main` (`f2858f97`, spec `1417273`), cỡ L: `d1777a1f` test đỏ, rồi `feat(`. Lời chốt của Sang và phần viết phiếu: `2026-12-30-phieu-task-172.md`.
- Làm: thẻ Chuyến đi, Tất cả và bản đồ đọc `tripListControllerProvider`; mức ai xem được đọc `GET /community/me/shares`; nút mức mở tấm RD-14; thẻ Check-in ghi "Sắp có". Gỡ `PrivacySheet`, `TripPrivacy`, `Trip.see`, `AppState.setTripPrivacy`.
- Trong lúc đọc lại mức xem (sau khi đóng tấm, quay về từ chuyến) thì ẩn mức và nút, không hiện mức cũ có thể đã sai. Đầu thẻ giữ chiều cao nên bố cục không nhảy.
- Quay về từ một chuyến thì đọc lại cả mức xem, vì tấm RD-14 cũng mở được từ lịch trình.
- Test cũ: đổi 3 ca, xoá 2 ca ở `test/me_screen_test.dart` theo phiếu §10.1. `bug_036_saved_open_explore_test.dart` có trong §12 nhưng đã gắn sẵn nguồn chuyến giả nên không sửa.
- Còn lại: số chuyến ở màn Xoá tài khoản vẫn đọc danh sách trong bộ nhớ, cần việc riêng (phiếu §11 A6). `meEmptyCheckinBody`, `meCheckin` trong `strings.dart` tạm không ai dùng, giữ cho F-62.
