# 2026-12-20 · app/feat/ui-nen-mock · Kết nối lớp backend Auth theo `travel-backend` (`1f362a7`)

## Quyết định

- Sau khi rà lại `travel-backend` (bản staging mới nhất `1f362a7`, migration tới `V33`, đã có `displayName` qua TASK-067 và gộp Google qua TASK-066), người dùng chốt: **"giữ và thêm backend"**.
- Giữ nguyên cơ chế `Idempotency-Key` bắt buộc cho `POST` tạo dữ liệu / gửi email (`POST /account/me`, `POST /account/me/email-verification`, `POST /account/password-reset-requests`), bổ sung opt-out tường minh `postWithoutIdempotency` cho `POST` không cần key (`POST /account/sign-out`).
- Giữ nguyên luồng `main_dev.dart` (`FakeAuthRepository` bọc `LocalAccountService`) và toàn bộ test hiện có.
- Không tự thêm package ngoài `pubspec.yaml` (`firebase_core` chưa có trong `02-tech-stack.md`, chưa có `android/app/google-services.json` của `ai-planner-g14`); bọc IdP sau seam `IdentityClient` với bản dự phòng `UnconfiguredIdentityClient` để kiểm thử và chạy an toàn.

## Việc đã làm

- `lib/core/network/api_interceptors.dart`, `api_client.dart`: giữ nguyên `assert` cho `POST` thiếu key, thêm `postWithoutIdempotency` dùng cờ `skipIdempotencyKeyExtra`.
- `lib/core/network/api_envelope.dart`, `lib/core/result/failure.dart`, `api_client.dart`: bổ sung `reason` vào `ErrorDetailsDto` và `ApiFailure` để giữ `details.reason` của `409 ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE`.
- `lib/features/auth/domain/`: thêm `auth_models.dart`, `identity_client.dart`, `auth_repository.dart` khớp `account-api.md` v1.2 và `travel-backend`.
- `lib/features/auth/data/`: thêm `dto/auth_dto.dart` (`freezed` + `json_serializable`), `auth_api.dart`, `remote_auth_repository.dart`, `fake_auth_repository.dart`, `unconfigured_identity_client.dart`.
- `lib/core/di/data_overrides.dart`: thêm `identityClientProvider`, `authRepositoryProvider` (nối `FakeAuthRepository` cho `fakeOverrides`, `RemoteAuthRepository` + `IdentityAccessTokenSource` cho `remoteOverrides`).
- `test/features/auth/remote_auth_repository_test.dart`: kiểm thử ánh xạ DTO, `displayName`, `Idempotency-Key`, `403 ACCOUNT_NOT_REGISTERED`, huỷ chọn Google, refresh token 1 lần khi `401 AUTH_TOKEN_EXPIRED`, `details.reason` khi `409`, `sign-out` không gửi key và coi `401` là đã đăng xuất, enum lạ, và `FakeAuthRepository`.

## Việc còn lại để chạy thật với staging

1. Duyệt và ghim `firebase_core` (bổ sung dòng vào `02-tech-stack.md` kèm license, tình trạng bảo trì), `firebase_auth`, `google_sign_in`, rồi thay `UnconfiguredIdentityClient` bằng `FirebaseIdentityClient` ở đúng một file seam trong `core`.
2. Thêm `android/app/google-services.json` (project `ai-planner-g14`), chạy kèm `--dart-define=API_BASE_URL=https://travel-backend-staging-50a365ac.up.railway.app`, kiểm lại biến `FIREBASE_WEB_API_KEY` trên Railway để gửi thư xác minh/đặt lại mật khẩu thật.
3. Nối các màn `AuthScreen`, `ForgotPasswordScreen`, `VerifyEmailScreen` sang `authRepositoryProvider` (hiện vẫn giữ callback qua `LocalAccountService` để không đổi hành vi UI cũ ngoài phạm vi lượt này).
