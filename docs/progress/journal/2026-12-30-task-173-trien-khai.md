# 30/12/2026 · TASK-173 đăng ký, đăng nhập bằng số điện thoại

- Ô "Email hoặc số điện thoại" tự nhận ra số; đăng ký bằng số qua RD-71j (`PhoneCodeScreen`), đăng nhập bằng số và mật khẩu, không gửi SMS. Số chỉ ở bộ nhớ (`_phone` trong `app.dart`), không vào `LaunchStore`.
- Seam Firebase giữ lần gửi mã riêng từng số, không gửi lại trong 60 giây; tự xác minh chỉ báo cho màn, màn đang mở mới ra lệnh kiểm.
- Ngoài §12: thêm `widgets/auth_form_page.dart`, chuyển nguyên khung form và nút chính từ `auth_screen.dart` ra để RD-71j dùng chung, không chép lại.
- `onAccount` dùng chung cho email và số `+84…`; app tự phân biệt bằng `readAccountInput`.
- Sau commit test đỏ có sửa cách dựng của hai file test (đồng hồ giả, chờ màn trượt), không đổi giá trị kỳ vọng.
- Sửa sau review: hai lần gửi chồng nhau tới cùng số dùng chung một SMS; khoá ô đồng ý khi đang gửi; "Thử lại" của đường số kiểm lại form hiện tại; nút bị khoá hiện màu vô hiệu; sửa hai ca test không bắt được lỗi, thêm ca cho các nhánh chưa có test; ẩn "Thử lại" cũ trước khi mở RD-71j.
- Kiểm: 472 ca của phần đổi xanh; `test/staging/auth_staging_test.dart` 4 ca xanh với staging thật; `flutter analyze` sạch; build dev debug và `check-android.sh devDebug` đạt.
- Chưa kiểm: gửi SMS và tạo tài khoản thật (SP-38, chờ B-38), kể cả ca Firebase không trả lời gì sau trang reCAPTCHA. Không đưa lên production khi chưa có TASK-174.
