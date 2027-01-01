# Trang chủ RD-01: mở mục "Lịch trình mọi người đã đi"

- Người yêu cầu: Sang, 31/12: "ở trang chủ mở section lịch trình tham khảo".
- Ghi nhận: Sang chốt (31/12) thẻ "Ghép từ dữ liệu có" và "Chốt tại chỗ, code luôn" → mở mục theo dữ liệu staging đang trả, không viết phiếu; treo rule 11 (cỡ M cần phiếu + `/task-review`) theo `00-authority` §A.
- Thay chốt 24/12 (ẩn mục vì chưa có danh sách) và AC-7 của TASK-084: staging có `GET /community/feed?tab=for_you` trả mọi chuyến công khai.

## AC

1. WHEN Trang chủ hiện, THE SYSTEM SHALL đọc `GET /community/feed?tab=for_you` (10 bài) và hiện mục sau "Thử một ý tưởng", bỏ chuyến của mình, bài và người đã ẩn, chặn.
2. Mỗi thẻ: ảnh theo điểm đến đầu (chưa có ảnh riêng thì ảnh chung), tên ghép từ điểm đến, "{n} ngày · {k} điểm dừng", người đăng, nút "Dùng lịch này".
3. WHEN chạm thẻ, THE SYSTEM SHALL mở RD-10; WHEN bấm "Dùng lịch này", mở RD-10 kèm tấm dùng lịch.
4. IF không còn chuyến nào của người khác, THE SYSTEM SHALL ẩn cả mục; đang tải, lỗi, mất mạng báo ngay ở mục, có "Thử lại".

## Khác design RD-01

Staging chưa trả tên lịch và ảnh bìa (`SharedTripSummary`), nên tên và ảnh ghép từ điểm đến.

## Test đổi kỳ vọng (theo câu chốt trên)

Hai ca đang đòi mục này phải ẩn: `test/trip_create_widget_test.dart` và `test/features/trip_create/home_compose_to_trip_test.dart`.

## Chốt đường đi của "Dùng lịch này"

- Ghi nhận: Sang chốt (31/12) "đồng ý, giữ tấm chọn" → nút ở Trang chủ mở RD-10 kèm tấm chọn chép nguyên hoặc nhờ AI chỉnh, thay câu cũ ở PRD AC-KP-64.5 (đi thẳng nhờ AI chỉnh; staging chưa có route). PRD và `shared-trip.md` đã sửa theo. Treo #1 theo `00-authority` §A.

## Sửa theo review (31/12)

- Bảng tin trộn bài check-in (TASK-188) và chuyến của mình: đọc 50 bài mỗi trang, tối đa 3 trang, tới khi đủ 10 thẻ.
- Chuyến không còn lịch trình, hoặc đã bấm quay lại lúc đang tải: không bật tấm dùng lịch.
- Hoàn tác ẩn bài, ẩn người, chặn: đọc lại để thẻ trở về.
- Hết phiên lúc đang ở Trang chủ: không gọi thêm bảng tin (BUG-041).

## Còn lại

- Page spec `rd-01-trang-chu.md` (dòng 9, 84, 102) vẫn ghi ẩn mục; `specs/` chỉ đọc, cần PR riêng ở travel-spec.
- Mất mạng thì "Chuyến của bạn" và mục này cùng báo lỗi, mỗi mục một nút "Thử lại" (page spec: lỗi báo ở từng mục).

## Merge PR #338

- Ghi nhận: Sang chốt (31/12) "merge luon" → merge khi review lần 2 còn các điểm dưới đây, chưa sửa. Treo rule 11 (chỉ đóng khi review PASS) theo `00-authority` §A.
- `home_shared_trips_controller.dart`: ẩn hoặc bỏ chặn khi Trang chủ đang bị màn khác che thì lượt đọc lại bị treo; quay về đọc hai lần, đăng xuất ngay sau đó có thể gọi bảng tin thêm một lần không kèm token. Hướng sửa: bỏ qua khi `ref.isPaused`.
- Cùng file: đọc nhiều trang chưa dừng khi lượt đọc đã bị thay, chưa bỏ thẻ trùng giữa hai trang.
- `home_shared_trips_test.dart`: ca hết phiên và ca hoàn tác vẫn xanh nếu gỡ phần sửa tương ứng; chưa có ca cho giới hạn 10 thẻ, 3 trang, trang sau lỗi.

## Sửa các điểm review lần 2 (sau PR #338)

Ghi nhận: Sang chốt (31/12) "sửa luôn rồi mở PR" → cỡ S (một file mã, một file test), không phiếu theo rule 11.

1. WHILE Trang chủ bị màn khác che, WHEN ẩn hoặc bỏ chặn, THE SYSTEM SHALL không đánh dấu đọc lại; quay về Trang chủ thì đọc đúng một lần.
2. WHEN hết phiên, kể cả ngay sau khi vừa bỏ chặn ở màn khác, THE SYSTEM SHALL không gọi bảng tin thêm lần nào.
3. WHEN lượt đọc đã bị thay hoặc bỏ, THE SYSTEM SHALL không đọc trang tiếp theo.
4. IF một chuyến nằm ở hai trang liền nhau, THE SYSTEM SHALL chỉ hiện một thẻ.

Kết quả:

- Test viết trước: 4 ca đỏ đúng 4 lỗi (đọc lại hai lần, gọi thêm sau khi hết phiên, đọc tiếp trang sau khi đã bỏ, thẻ trùng), sửa xong thì xanh.
- `flutter test` cho `home_shared_trips_test.dart`: 23 ca đạt; `home_trips_remote`, `home_compose_to_trip`, `trip_create_widget`, `bug_041_session_end_trip_reads`: 94 ca đạt.
- Gỡ tạm từng phần sửa (cổng đọc theo phiên, điều kiện tăng, đọc lại khi hoàn tác, lọc trên máy): ca tương ứng đều đỏ, nên hai ca review lần 2 chê chưa đủ chặt nay đã chặt.
- `dart analyze` trên 16 file Dart đã đổi ở PR #338 và lần này: không có cảnh báo.
