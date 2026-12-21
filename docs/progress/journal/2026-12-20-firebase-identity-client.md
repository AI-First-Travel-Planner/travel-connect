# 2026-12-20 — FirebaseIdentityClient (task A)

Ghi nhận: Sang chốt "Client + nối UI, làm cả Google" → làm A (`FirebaseIdentityClient`) rồi B (nối UI sang `AuthRepository`), treo hard rule #1 (AC viết thay phiếu) theo `00-authority` §A. ADR-E06 còn `Proposed`: làm trước, đổi sau nếu ADR đổi.

Câu chốt nguyên văn: "mục tiêu bên App cài Firebase Auth xong chạy lệnh flutter run --dart-define=API_BASE_URL=https://travel-backend-staging-50a365ac.up.railway.app nha làm lên plan làm đi".

## AC (EARS)

1. Khi người dùng đăng ký hoặc đăng nhập bằng email và Firebase chấp nhận, hệ thống trả `Ok(IdentitySession)` mang email, tên hiển thị, trạng thái xác minh và `SignInMethod` tương ứng.
2. Khi Firebase từ chối (email đã dùng, mật khẩu yếu, email sai dạng, sai mật khẩu, không có tài khoản, quá nhiều lần thử, tài khoản bị khoá) hoặc mất mạng, hệ thống trả `Err(Failure)` với mã `AUTH_IDENTITY_*` và `messageVi` tiếng Việt; không ném lỗi, không ghi email, token hay nội dung lỗi vào log.
3. Khi người dùng đăng nhập Google và chọn tài khoản, hệ thống đổi sang thông tin xác thực Firebase và trả `Ok(IdentitySession)`; khi người dùng huỷ chọn tài khoản, trả `Ok(null)`.
4. Khi chưa có người dùng Firebase, `idToken()` trả `null`; khi có, `idToken(forceRefresh: true)` yêu cầu Firebase làm mới token.
5. Khi `initFirebase()` thất bại, bản thật dùng `UnconfiguredIdentityClient` như hiện tại; khi thành công, dùng `FirebaseIdentityClient`.

## Kết quả

- Bước 0: sửa `remote_auth_repository.dart` (`Ok(value: final session?)`), build hết vỡ.
- `lib/core/firebase/firebase_identity_client.dart` + `test/core/firebase/firebase_identity_client_test.dart` (23 test, đỏ trước xanh sau); `remoteOverridesWith(IdentityClient)` trong `lib/core/di/data_overrides.dart` + `test/core/di/remote_overrides_identity_test.dart`; `lib/main.dart` chọn `FirebaseIdentityClient` khi `initFirebase()` thành công, ngược lại `UnconfiguredIdentityClient`.
- Toàn bộ `test/core`, `test/features/auth`, `test/bootstrap_test.dart` xanh (185); `flutter analyze` chỉ còn 2 `info` cũ ở `remote_auth_repository.dart`.
- `flutter build apk --flavor dev --debug` thành công (plugin google-services đọc được `google-services.json`).
- Swagger staging (`/v3/api-docs`) có đủ các endpoint account mà `AuthApi` gọi (`me`, `sign-out`, `email-verification`, `password-reset-requests`, `legal`); `POST /account/sessions` là đăng nhập số điện thoại, ngoài phạm vi email/Google.

## Quyền Android (Sang chốt: "Gỡ bằng tools:node=remove")

- `check-android.sh devDebug` từng thoát mã 1: merged manifest có thêm 3 quyền ngoài danh sách cho phép (`USE_BIOMETRIC`, `USE_FINGERPRINT`, `com.google.android.providers.gsf.permission.READ_GSERVICES`) do thư viện Firebase/Google kéo vào.
- Đã thêm 3 dòng `tools:node="remove"` vào `android/app/src/main/AndroidManifest.xml`; build lại, cổng đạt (`devDebug: quyền và phụ thuộc đạt`). Data safety không đổi. Chưa kiểm cổng cho `stagingRelease`/`prodRelease`.

## Task B: nối mỏng AuthScreen (Sang chốt: "Nối mỏng AuthScreen")

- `AuthScreen` nhận `AuthRepository? repository`: đăng ký → `fetchLegal` rồi `registerWithEmail` (backend tự gửi thư xác minh, account-api §2.3); đăng nhập → `signInWithEmail`; nút Google → hộp chọn của hệ điều hành qua `signInWithGoogle` (`NeedsConsent` mở trang đồng ý 18+ rồi `completeGoogleSignUp`). Để trống `repository` thì luồng giả cũ giữ nguyên (test cũ không đổi).
- `liveAuthEnabledProvider` (bật ở `remoteOverridesWith`, tắt ở `fakeOverrides`) + `appRoot` đưa `AuthRepository` vào `TravelConnectApp(authRepository:)`; `main_dev.dart` vẫn là luồng giả.
- Test: `test/features/auth/auth_screen_live_test.dart` (10 test, đỏ trước xanh sau) và 1 test cờ ở `test/core/di/remote_overrides_identity_test.dart`.
- Toàn bộ 404 test xanh, `flutter analyze` chỉ còn 2 `info` cũ, coverage toàn hệ 90,0% (ngưỡng 70%), build APK dev và cổng manifest đạt.

## Còn lại (chưa làm, ngoài phạm vi "nối mỏng")

- Quên mật khẩu, xác minh email, liên kết trong thư (`forgot_password_screen`, `verify_email_screen`, `unverified_email_screen`, `email_link_screen`) vẫn dùng token giả của `LocalAccountService`.
- `app.dart` `_rememberAccount(email)` đọc `LocalAccountService`, nên bản thật chưa hiện đúng "đã xác minh"/"Google" ở Cài đặt; đăng xuất và xoá tài khoản ở Cài đặt chưa gọi `signOut`/`deleteAccount`, nên phiên Firebase còn nguyên sau khi đăng xuất trong app.
- Nút đăng nhập/đăng ký chỉ chặn bấm lặp, chưa hiện vòng chờ; đếm lần sai và khoá tạm vẫn là của luồng giả (bản thật dựa vào `too-many-requests` của Firebase).
- Sang xác nhận đã thử thành công luồng đăng nhập trên Android staging. Commit nền của TASK-012 là `cd6f94f644853456ea441529410b071f8d3ff0fb`.

Phạm vi: `lib/core/firebase/firebase_identity_client.dart` là seam duy nhất import `firebase_auth` và `google_sign_in` (rule 03 luật 4). Token chỉ nằm trong kho của Firebase SDK.
