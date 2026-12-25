# 2026-12-25 · TASK-095 — RD-64 Chi phí ước tính

- Việc: đọc `costEstimate` của lịch đã lưu; dựng RD-64, mở từ menu RD-63. Thân màn ở `core/shared/trip_cost` để TASK-097 dùng lại.
- Type B (Sang duyệt 25/12): dòng RD-64 của TASK-052 TC-13 nay mở màn thật; RD-14, RD-13 giữ nguyên.
- Tự chọn: quay lại từ RD-31 khi "Thử lại" còn đang đọc thì đọc thêm một lần, vì lần đọc đó có trước khi sửa. Số tiền dài hoặc chữ 130% thì xuống dòng dưới tên nhóm.
- Còn thiếu: từng khoản và số khoản thiếu của nhóm (B-18). SP-16 trong TEST_PLAN thuộc repo spec, chưa thêm.
- Review lần 1: CHANGES REQUESTED. Đã sửa kèm test: RD-63 đọc lại lỗi thì RD-64 vẫn giữ số cũ; rời màn rồi mở lại vẫn báo "có thể đã cũ"; lịch không còn ngày; thanh chia màu.
- Chưa sửa: RD-64 có thể dùng chung lần đọc do tấm Thêm địa điểm mở trước khi sửa RD-31 (cần mạng rất chậm); nằm ở `saved_itinerary_controller.dart`, ngoài §12.
- Cũng để lại: mở lại RD-64 khi lần đọc lại còn treo rồi lỗi thì banner chưa hiện ngay. Sửa cùng chỗ trên: đưa dấu "đã cũ" và trạng thái đang đọc vào controller.
- Review lần 2: APPROVE.
- Kiểm: `flutter analyze` sạch; `flutter test --coverage` 1399 đạt, 29 bỏ qua; coverage 93,2%; build dev debug và `check-android.sh devDebug` đạt. Chưa chạy trên máy Android và staging.
- Gộp main 4d0af3e (RD-31 mới, cộng đồng): xung đột chỉ ở `BLOCKERS.md` và tệp ngôn ngữ, giữ cả hai phần. Kiểm lại: `flutter analyze` sạch; test 1586 đạt, 29 bỏ qua; coverage 93,9%; build dev debug và `check-android.sh devDebug` đạt.
- Gộp tiếp main 91f3315 (chỉ tài liệu và ghim spec 32f4b62, không chạm mã nên không chạy lại test). Giữ lại B-16, B-17 trong `BLOCKERS.md`: hai dòng rơi mất khi gộp ở 54d35fe (PR #81), việc vẫn còn mở.
