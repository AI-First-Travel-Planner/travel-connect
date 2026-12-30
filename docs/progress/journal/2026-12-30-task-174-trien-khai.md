# 30/12/2026 · TASK-174 quên mật khẩu bằng số điện thoại, số ở Cài đặt

- Ghi nhận: Sang chốt "mở PR xong thì code TASK-174 luôn đi" → làm tiếp trong cùng phiên với TASK-173, treo hard rule #4. Nhánh tách từ đỉnh TASK-173 (PR #254).
- Quên mật khẩu nhận cả số: gửi mã, nhập mã ở RD-71j, đặt mật khẩu ở RD-72j (`NewPasswordScreen`), vào thẳng Trang chủ. Rời RD-72j mà chưa có phiên thật thì đóng xong phiên tạm rồi mới đóng màn.
- Không rõ máy chủ đã đổi mật khẩu chưa (mất mạng, quá giờ, 5xx rồi `401`, hoặc mở phiên lỗi): về Đăng nhập, điền sẵn số, mời dùng mật khẩu mới. Số đó chỉ ở bộ nhớ, vào app thì bỏ.
- Cài đặt hiện số dạng che `090•••4567`. Mở lại app mà chưa đọc được tài khoản thì hiện "chưa xác định", ẩn cách đăng nhập và nhãn "Đã xác minh".
- Ngoài §12: `widgets/auth_field.dart` nhận nút mắt chuyển từ `auth_screen.dart` (`PasswordEyeButton`) để RD-72j dùng chung.
- Sửa sau review: rời Quên mật khẩu thì ẩn câu mất mạng kèm "Thử lại" (trước đó theo ra tới Trang chủ); chạm quay lại hai lần trong một khung hình chỉ đóng RD-72j; thêm ca kiểm số dạng che từ lúc đăng nhập tới Cài đặt.
- Review: APPROVE ở lần sửa cuối `e3c34ac5` (lượt trước REQUEST CHANGES, không có mục chặn).
- Kiểm trên `72636d6e` (đã gộp `main`): 803 ca của phần đổi xanh; `test/staging/auth_staging_test.dart` 4 ca xanh; `flutter analyze` sạch; build dev debug và `check-android.sh devDebug` đạt trên `11963d17`, từ đó `android/` và `pubspec` không đổi; route và field `newPassword` có trong `/v3/api-docs` của staging.
- Chưa kiểm: đặt lại mật khẩu bằng SMS thật và việc máy khác bị đăng xuất (SP-39, chờ B-38).
