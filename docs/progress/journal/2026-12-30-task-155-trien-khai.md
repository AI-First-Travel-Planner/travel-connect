# 30/12/2026 · TASK-155 triển khai: quyền thông báo ở Cài đặt

- Nhánh `app/feat/task-155` từ `main` (`b5b02ea3`, spec `b3bde0d`), cỡ L vì chạm quyền máy. Phiếu PASS 28/12 (`2026-12-28-noi-day-va-tai-anh.md`, mục "Phiếu J25"). `e6e2d789` test đỏ, rồi `feat(`.
- Sang giao mục số 7 của `checklist-noi-api-staging.html` ("Thông báo đẩy ra điện thoại"): còn TASK-155 và TASK-152. TASK-152 (dải báo khi app đang mở) chưa làm được vì CR-017 chưa ký.
- Làm: dòng "Thông báo" ở RD-39 ghi "Đang tắt" khi máy chưa cho phép; màn con có khối "Thông báo đang tắt" kèm nút bật; bật công tắc khi app chưa từng xin thì hỏi quyền một lần.
- Luồng xin quyền đã ở `push_registration_controller.dart` (phiếu §11 Q2) nên gọi lại, chỉ mở tên khoá `push.permissionAsked`. Không sửa `notifications_screen.dart`.
- Lưu lỗi mà hộp quyền đóng sau thì hiện lại câu lỗi có "Thử lại": hộp mở lâu có thể làm câu đầu tự tắt. Rời màn khi đang đọc quyền thì không mở hộp quyền nữa.

## Kiểm

- `flutter test` cho `test/core/shared/push_device`, `test/features/{profile,notifications}`, `test/app/sign_out_test.dart` và các bộ cũ ở TC-T155-13: 531 đạt, không sửa giá trị mong đợi.
- `flutter analyze` sạch. Build APK `dev` debug và `check-android.sh devDebug` đạt.
- Chưa làm: TC-T155-14 (máy thật Android 13+). Coverage chưa đo.
