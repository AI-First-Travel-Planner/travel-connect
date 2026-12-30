# 30/12/2026 · TASK-152 triển khai: thông báo đẩy hiện cả khi app đang mở

- Ghi nhận: Sang chốt 30/12/2026 "Bình duyệt rồi, Sang quyết cao nhất" (CR-017, quyền `VIBRATE`) và "PASS thì mở PR, merge rồi code TASK-152 luôn". Travel-spec #252 đã merge, `specs/` ghim `1589e78`, `notification-api.md` v0.1.2.
- Cỡ L. Phiếu PASS `/task-review` lần 2. Lần 1 bắt được một lỗi của phiếu: ghi provider trong `initState`, `dispose` thì Riverpod ném lỗi. Đổi sang đối tượng thường `PlanningPresence`.
- Làm: đẩy tới lúc app đang mở thì hiện thông báo của hệ điều hành và hỏi lại số chưa đọc; bấm vào mở RD-05 qua `PushOpenController` của TASK-154. Chưa đăng nhập, đang đóng phiên thì bỏ. Màn chờ AI ở trên cùng thì bỏ `plan.job.completed`.
- Khác chữ của phiếu, FR-T152-3: kênh để mức quan trọng cao, không phải mặc định. Mức mặc định không trượt xuống đầu màn hình, trái CR-017 mục 1. FCM dùng chung kênh nên thông báo lúc app ở nền cũng trượt xuống. Sửa phiếu ở nhánh spec `app/spec/task-152-muc-thong-bao`.
- Thêm `flutter_local_notifications` 22.3.3, desugaring ở Gradle, quyền `VIBRATE`. Biểu tượng thông báo dựng lại từ lớp một màu của biểu tượng app.
