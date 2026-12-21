# 2026-12-21 — Bỏ tài khoản giả, mọi bản đăng nhập qua backend staging

Ghi nhận: Sang chốt "Tôi muốn không mock data nữa mà kết nối staging backend" → bỏ `LocalAccountService` và `FakeAuthRepository` khỏi app, cả `main.dart` và `main_dev.dart` đăng nhập qua Firebase + `travel-backend` staging. Treo hard rule #1 (mô tả miệng thay spec, AC dưới đây) và #2 (thứ tự commit test/feat, `00-authority` §B).

Đảo lại quyết định "bản dev giữ dữ liệu giả" trong `2026-12-21-forgot-password-backend.md`.

Trả lời hai câu hỏi trước đó:
1. Xoá hẳn tài khoản giả khỏi UI → có. Test chỉ phủ bản giả xoá cùng.
2. Dời file test → làm, chỉ đổi đường dẫn và import, không đổi expected value.

## AC (EARS)
- Màn đăng nhập, quên mật khẩu, xác minh email luôn nhận `AuthRepository`; không còn tham số `service`.
- Khi khởi chạy bất kỳ bản nào, đăng ký, đăng nhập, Google, quên mật khẩu, gửi lại thư đều gọi backend qua `RemoteAuthRepository`.
- Khi Firebase khoá tạm do sai nhiều lần, màn hiện thông báo lỗi của Firebase ở dòng thông báo (không còn đồng hồ đếm ngược của kho giả, vì Firebase không trả thời gian còn lại).
- Khi đăng nhập xong, `google` và `verified` của phiên lấy từ `fetchAccount()`.
- Địa chỉ staging đặt ở `config/staging.json`, chạy bằng `--dart-define-from-file`.

## Phạm vi giữ nguyên
- Chuyến đi (`FakeTripManageRepository`) và lập lịch (`mock_planner`) vẫn giả: backend chưa có endpoint, không thuộc lần chốt này.
- `EmailLinkScreen`, `UnverifiedEmailScreen`, `DeepLinkService`: chỉ chạy trên token giả, không nối vào app (liên kết email mở trang web của backend, PRD OQ-23) → xoá cùng kho giả.

## Thay đổi
- `lib/core/di/data_overrides.dart`: một khối `_authOverrides` dùng chung; `fakeOverrides` thay bằng `devOverridesWith(identity)` (chuyến đi đọc fixture, repo giả giữ token `mock:user-a` riêng để chọn fixture); bỏ `liveAuthEnabledProvider`.
- `lib/main_dev.dart`: khởi tạo Firebase như `main.dart`.
- `AuthScreen`, `ForgotPasswordScreen`, `VerifyEmailScreen`, `TravelConnectApp`: `repository` / `authRepository` bắt buộc. Bỏ đồng hồ khoá 5 lần và bảng chọn tài khoản Google giả. Bỏ nút mở token đặt lại mật khẩu giả.
- Xoá: `account_service.dart`, `fake_auth_repository.dart`, `deep_link_service.dart`, `email_link_screen.dart`, `unverified_email_screen.dart`, `auth_preview.dart`.
- `config/staging.json`: `API_BASE_URL` staging. Lệnh chạy cập nhật ở `05-commands.md`.

## Test
- Dời: `test/features/auth/data/remote_auth_repository_test.dart`; `presentation/auth_screen_test.dart` (từ `auth_screen_live_test`), `auth_screen_form_test.dart` (từ `test/auth_screen_test.dart`), `forgot_password_screen_test.dart`, `verify_email_screen_test.dart` (bỏ hậu tố `_live`). Mock chung: `test/support/auth_mocks.dart`.
- Xoá theo tính năng đã gỡ (không sửa expected để xanh): `test/rd72_auth_test.dart` phần liên kết email, đặt mật khẩu mới, nhắc xác minh, deep link; nhóm khoá 5 lần và chọn Google giả ở `auth_screen_form_test`; nhóm `FakeAuthRepository` ở `remote_auth_repository_test`; `TC-07` "bản giả có token mock:user-a" thay bằng "bản dev chưa có Firebase thì token null"; test `liveAuthEnabledProvider` thay bằng "bản dev dùng cùng danh tính và `RemoteAuthRepository`". Test cấp màn còn giá trị (định dạng email, nút Google, mở hộp thư) gộp vào file màn tương ứng, giữ expected.
- Thêm: 3 test `_rememberAccount` ở `test/app_flow_test.dart` (Google + `notRequired` → `google`, `verified` true; email chưa xác minh → false; `fetchAccount` lỗi → giữ email, không đoán).
- Thêm: `test/staging/auth_staging_test.dart` gọi staging thật (`/account/legal`, quên mật khẩu email chưa có, `/account/me` không token). Chạy 21/12: 3/3 đạt.
- Không vào commit này: 4 dòng kiểm màu khung lỗi ở `auth_screen_form_test` "đăng nhập thiếu trường…" (sửa dở có từ trước, chờ alpha 0.08, màn dùng `AppColors.error` đặc). Ghi nhận: Sang chốt "Sửa màn, khôi phục test" → test giữ nguyên expected, sửa màn theo `BUG-002` (`fix(BUG-002)`), không đụng hard rule #3.
- Toàn bộ suite 21/12: 390 đạt, 3 bỏ qua (staging), 1 đỏ là dòng trên.

## Chưa làm
- Ca staging cần tài khoản thử và hộp thư (đăng ký, xác minh, đặt lại mật khẩu).
- Chưa build lại APK sau thay đổi này.
