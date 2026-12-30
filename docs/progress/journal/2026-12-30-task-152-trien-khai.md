# 30/12/2026 · TASK-152 triển khai: thông báo đẩy hiện cả khi app đang mở

- Ghi nhận: Sang chốt 30/12/2026 "Bình duyệt rồi, Sang quyết cao nhất" (CR-017, quyền `VIBRATE`) và "PASS thì mở PR, merge rồi code TASK-152 luôn". Travel-spec #252 đã merge, `notification-api.md` v0.1.2; `specs/` ghim bản `main` có #252.
- Cỡ L. Phiếu PASS `/task-review` lần 2. Lần 1 bắt được một lỗi của phiếu: ghi provider trong `initState`, `dispose` thì Riverpod ném lỗi. Đổi sang đối tượng thường `PlanningPresence`.
- Làm: đẩy tới lúc app đang mở thì hiện thông báo của hệ điều hành và hỏi lại số chưa đọc; bấm vào mở RD-05 qua `PushOpenController` của TASK-154. Chưa đăng nhập, đang đóng phiên thì bỏ. Màn chờ AI ở trên cùng thì bỏ `plan.job.completed`.
- Khác chữ của phiếu, FR-T152-3: kênh để mức quan trọng cao, không phải mặc định. Mức mặc định không trượt xuống đầu màn hình, trái CR-017 mục 1. FCM dùng chung kênh nên thông báo lúc app ở nền cũng trượt xuống. Sửa phiếu ở nhánh spec `app/spec/task-152-muc-thong-bao`.
- Thêm `flutter_local_notifications` 22.3.3, desugaring ở Gradle, quyền `VIBRATE`. Biểu tượng thông báo dựng lại từ lớp một màu của biểu tượng app.
- Review lần 1: REQUEST CHANGES. Lỗi nặng: mọi thông báo chung mã `0` (đúng chữ phiếu) nên bấm dòng cũ lại đánh dấu đã đọc dòng mới. Sửa phiếu rồi sửa mã: mỗi thông báo một mã, gỡ dòng FCM cùng `tag` trước khi hiện. Kèm: màn chờ đã hết giờ hoặc lỗi thì vẫn hiện thông báo; đọc lần mở app lỗi thì vẫn tạo kênh; thêm test chặn method channel của package.
- Ghi nhận: Sang chốt 30/12/2026 "Chấp nhận": máy chủ gửi lặp cùng thông báo, lần đầu lúc app đang mở, lần sau lúc app ở nền, có thể ra hai dòng (phiếu §11 Q5, lệch contract §3.6 "máy thay dòng cũ").
- Review lần 2, 3: APPROVE mã, PASS phần phiếu sửa (travel-spec #255 đã merge). Bọc riêng bước gỡ dòng FCM để lỗi ở đó không làm mất thông báo; bỏ một tệp phiên Kotlin lọt vào commit.
- Chưa làm: TC-T152-9 trên máy thật Android 13+, nên thử bằng bản release với ít nhất hai đẩy; hình biểu tượng chờ Nhi xem.
- Kiểm trên `17c33759`: `flutter analyze` sạch; `flutter test --coverage` 4385 đạt, 86 bỏ qua, coverage toàn hệ 94,6%, tạo chuyến đi 96,6%, hồ sơ và xoá tài khoản 96,1%; APK `dev` debug, AAB `prod` release và `check-android.sh` cho cả hai đạt; dashboard `--check` mã 0.
