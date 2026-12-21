# 2026-12-21 — Quên mật khẩu gọi backend ở bản thật

Ghi nhận: Sang chốt "Thay sử dụng kết nối backend hết không mock" → màn Quên mật khẩu bản thật gọi `AuthRepository`, treo hard rule #2 (thứ tự commit test/feat) nếu cần.

## Lỗi
Nhập email đã xác minh ở Quên mật khẩu vẫn báo "email chưa xác minh". Nguyên nhân: màn hỏi `LocalAccountService` (kho giả trong máy), cờ `verified` không lấy từ IdP/backend; so khớp email còn phân biệt hoa/thường.

## AC (EARS)
- Khi có `AuthRepository` (bản thật), màn gửi `email.trim().toLowerCase()` tới `requestPasswordReset`.
- Khi backend trả `Ok`, màn hiện "đã gửi liên kết".
- Khi backend trả `ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE`, `reason` `not_found` / `google_only` / `email_unverified` hiện đúng thông báo; lỗi khác hiện "gửi thất bại".
- Khi không có repository (bản dev), giữ hành vi `LocalAccountService`.

## Thay đổi
- `lib/features/auth/presentation/forgot_password_screen.dart`: thêm `repository` tuỳ chọn, ánh xạ kết quả; bỏ nút mở token giả khi dùng backend.
- `lib/app/app.dart`: truyền `widget.authRepository`.
- Test mới: `test/features/auth/forgot_password_live_test.dart` (đỏ do thiếu tham số, rồi xanh). Test cũ `rd72_auth_test.dart` không sửa.

## Quyết định tiếp (21/12)
Ghi nhận: Sang chốt "lưu lại không sử dụng local account nữa nối backend thật để chạy" → bản thật không dùng `LocalAccountService`; bản dev (`main_dev.dart`) giữ dữ liệu giả.

- `VerifyEmailScreen`: thêm `repository`; gửi lại qua `resendVerificationEmail`. Test: `test/features/auth/verify_email_live_test.dart` (đỏ rồi xanh).
- `app.dart`: bản thật không truyền kho local cho `AuthScreen`; `_rememberAccount` đọc `fetchAccount()` để lấy `google` và `verified` từ backend.
- `EmailLinkScreen`, `UnverifiedEmailScreen`: không được nối vào luồng app (chỉ test dùng), để nguyên.

## Chưa làm
- `_rememberAccount` bản thật chưa có test riêng.
- Chưa chạy với backend staging thật.
- `test/auth_screen_test.dart:206` đỏ (độ trong suốt màu khung lỗi), file này sửa dở từ trước, không do thay đổi trên.

## Kiểm tra trực tiếp trên staging

Ghi nhận: Sang chốt “tôi muốn kết nối backend thật chứ không mock nữa” → dùng bản Android staging với `lib/main.dart`, Firebase và `RemoteAuthRepository`. Dùng nhánh TASK-012 đã triển khai để giữ các thay đổi đang làm dở ở checkout hiện tại.

- Khi khởi chạy bản staging, app dùng Firebase và `API_BASE_URL` của `travel-backend` staging.
- Khi gửi yêu cầu quên mật khẩu, app gọi endpoint staging theo `account-api.md` §2.5.
- Khi có tài khoản và hộp thư staging, kiểm tra đăng ký, xác minh và đặt lại mật khẩu qua liên kết email thực tế.

Đã build APK `stagingDebug` từ `10f6278` với URL staging và xác nhận Firebase khởi tạo trên Android emulator. `GET /account/legal` trả HTTP 200. `POST /account/password-reset-requests` với địa chỉ thử không tồn tại trả HTTP 409 `ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE`. Cùng ca thử từ app hiển thị màn xác nhận theo TASK-012. Còn chờ tài khoản và hộp thư thử để kiểm tra nhận và mở thư.
