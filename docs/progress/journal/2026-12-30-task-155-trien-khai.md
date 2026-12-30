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

## Review lần 1: APPROVE

- Phạm vi `b5b02ea3..c5239775`, đủ 8 AC, 5 điểm mức thấp, đã sửa hết.
- Hai điểm hành vi có ca test đỏ trước: câu lỗi cũ trồi lên khi đổi công tắc khác đúng lúc nó đang hiện lại; đọc cờ lỗi một lần thì cả lượt mở Cài đặt không hỏi quyền nữa.
- Thêm test hai biên ở phiếu §6 (trở lại app thì khối đổi theo; Firebase chưa sẵn mà bấm bật).
- `task-collision.sh "Hoàn thiện" TASK-155`: phiếu chưa có mã còn đụng là 152, 174 (`strings.dart`), 174 (`settings_screen.dart`).
- Để ý khi thử máy thật: TASK-153 có thể gửi hai `PUT` giống nhau khi hộp quyền vừa đóng (suy luận, chưa đo).
- Gỡ J41 trên dashboard (TASK-176 đã vào `main`).
- Sau khi sửa: các bộ test ở trên, trừ tầng data và state của `profile`, 436 đạt; dashboard `--check` mã 0.

## Review lần 2: APPROVE

- Phạm vi `c5239775..9c8b2553`, không có lỗi mã mới. Sau đó chỉ sửa sổ: trang checklist chuyển "Thông báo đẩy ra điện thoại" sang "Chờ quyết định" (còn TASK-152 chờ CR-017), ghi TASK-173 đã vào `main`.

## Trước khi mở PR

- Gộp `main` (`9d2126d7`, có TASK-087), không xung đột. Kiểm trên `b724b472`: `flutter analyze` sạch; 436 ca đạt (cùng bộ ở "Review lần 1"); build APK `dev` debug và `check-android.sh devDebug` đạt; dashboard `--check` mã 0.
