# 31/12/2026 · TASK-164 Bản đồ khám phá: Bạn bè, Lịch trình, Sự kiện, Tour & vé

- Ghi nhận: Sang chốt "khong can test len luon" → mở PR ngay, không viết ca TC-T164, không chạy test, chưa review độc lập; treo hard rule #2, bước `reviewer` của rule 11 và phần kiểm trên máy của rule 05, DoD rule 04. Chỉ chạy `dart analyze`. Sang thử trên staging.
- Còn nợ: TC-T164-2 đến 16 chưa có ca tự động.
- Khác phiếu §12: không tạo `explore_trips_controller.dart`. `FeedController` của RD-60 đã có lọc theo thành phố, tải trang tiếp, bỏ bài ẩn, chặn, nên dời sang `lib/core/shared/community/state/` để hai màn dùng chung (rule 03 luật 3).
- Khác phiếu §6: bảng tin nay trả cả bài check-in (`community-api` v0.3 trở đi), `total` không còn là số chuyến. Hai lớp chỉ hiện chuyến; dòng "{n} lịch trình" ở lớp Bạn bè chỉ hiện khi đã tải hết. Check-in của bạn bè trên bản đồ (RD-02c) chưa có phiếu.
- Tour mẫu xếp theo thành phố thật của điểm tham quan (Đà Nẵng 2, Hội An 1, Vũng Tàu 2), không xếp cả vào Hội An như prototype. `tour-api` đã có trên staging, nối thật ở việc J59.
- "Tìm bạn bè" mở màn Tìm RD-04 theo TC-T164-5; RD-04 ở prod còn là màn chờ. Chạm sự kiện, tour mở màn chờ RD-25, RD-19.
