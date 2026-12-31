import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import 'dto/auth_dto.dart';

/// Đường dẫn API tài khoản gom một chỗ, khớp `ApiPaths.java` của `travel-backend`.
abstract final class AuthApiPaths {
  static const _base = '/api/app/v1/account';
  static const legal = '$_base/legal';
  static const me = '$_base/me';
  static const emailVerification = '$me/email-verification';
  static const contactEmail = '$me/contact-email';
  static const contactEmailVerification = '$contactEmail/verification';
  static const passwordResetRequests = '$_base/password-reset-requests';
  static const signOut = '$_base/sign-out';
  static const phoneRegistrations = '$_base/phone-registrations';
  static const sessions = '$_base/sessions';
  static const phonePasswordResets = '$_base/phone-password-resets';
}

/// Client HTTP typed cho nhóm endpoint `/api/app/v1/account/*`.
/// Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class AuthApi {
  const AuthApi(this._client);

  final ApiClient _client;

  Future<Result<LegalDto>> getLegal() =>
      _client.get(AuthApiPaths.legal, parse: (data) => LegalDto.fromJson(data! as Map<String, dynamic>));

  Future<Result<AccountDto>> createAccount({
    required bool consentAccepted,
    required String termsVersion,
    String? displayName,
    required String idempotencyKey,
  }) =>
      _client.post(
        AuthApiPaths.me,
        idempotencyKey: idempotencyKey,
        body: {
          'consent': {'accepted': consentAccepted, 'termsVersion': termsVersion},
          'displayName': ?displayName,
        },
        parse: (data) => AccountDto.fromJson(data! as Map<String, dynamic>),
      );

  /// §2.11. Số điện thoại nằm trong ID token, không gửi trong body.
  Future<Result<PhoneSignInDto>> registerWithPhone({
    required String password,
    required String displayName,
    required String termsVersion,
    required String idempotencyKey,
  }) =>
      _client.post(
        AuthApiPaths.phoneRegistrations,
        idempotencyKey: idempotencyKey,
        body: {
          'password': password,
          'displayName': displayName,
          'consent': {'accepted': true, 'termsVersion': termsVersion},
        },
        parse: (data) => PhoneSignInDto.fromJson(data! as Map<String, dynamic>),
      );

  /// §2.12, contract không nhận `Idempotency-Key`.
  Future<Result<PhoneSignInDto>> signInWithPhone({required String phoneNumber, required String password}) =>
      _client.postWithoutIdempotency(
        AuthApiPaths.sessions,
        body: {'phoneNumber': phoneNumber, 'password': password},
        parse: (data) => PhoneSignInDto.fromJson(data! as Map<String, dynamic>),
      );

  /// §2.13. Số điện thoại nằm trong ID token, không gửi trong body.
  Future<Result<PhoneSignInDto>> resetPasswordWithPhone({
    required String newPassword,
    required String idempotencyKey,
  }) =>
      _client.post(
        AuthApiPaths.phonePasswordResets,
        idempotencyKey: idempotencyKey,
        body: {'newPassword': newPassword},
        parse: (data) => PhoneSignInDto.fromJson(data! as Map<String, dynamic>),
      );

  Future<Result<AccountDto>> getMe() =>
      _client.get(AuthApiPaths.me, parse: (data) => AccountDto.fromJson(data! as Map<String, dynamic>));

  Future<Result<AccountDto>> updateDisplayName(String displayName) => _client.patch(
        AuthApiPaths.me,
        body: {'displayName': displayName},
        parse: (data) => AccountDto.fromJson(data! as Map<String, dynamic>),
      );

  Future<Result<EmailVerificationSentDto>> resendEmailVerification({required String idempotencyKey}) =>
      _client.post(
        AuthApiPaths.emailVerification,
        idempotencyKey: idempotencyKey,
        body: const <String, Object?>{},
        parse: (data) => EmailVerificationSentDto.fromJson(data! as Map<String, dynamic>),
      );

  /// §2.14, contract không nhận `Idempotency-Key`: gửi lại cho cùng kết quả.
  Future<Result<ContactEmailChangeDto>> putContactEmail(String email) => _client.put(
        AuthApiPaths.contactEmail,
        body: {'email': email},
        parse: (data) => ContactEmailChangeDto.fromJson(data! as Map<String, dynamic>),
      );

  Future<Result<ContactEmailChangeDto>> deleteContactEmail() => _client.delete(
        AuthApiPaths.contactEmail,
        parse: (data) => ContactEmailChangeDto.fromJson(data! as Map<String, dynamic>),
      );

  Future<Result<EmailVerificationSentDto>> resendContactEmailVerification({required String idempotencyKey}) =>
      _client.post(
        AuthApiPaths.contactEmailVerification,
        idempotencyKey: idempotencyKey,
        body: const <String, Object?>{},
        parse: (data) => EmailVerificationSentDto.fromJson(data! as Map<String, dynamic>),
      );

  Future<Result<PasswordResetAcceptedDto>> requestPasswordReset({
    required String email,
    required String idempotencyKey,
  }) =>
      _client.post(
        AuthApiPaths.passwordResetRequests,
        idempotencyKey: idempotencyKey,
        body: {'email': email},
        parse: (data) => PasswordResetAcceptedDto.fromJson(data! as Map<String, dynamic>),
      );

  Future<Result<SignOutDto>> signOut() => _client.postWithoutIdempotency(
        AuthApiPaths.signOut,
        parse: (data) => SignOutDto.fromJson(data! as Map<String, dynamic>),
      );

  Future<Result<AccountDeletedDto>> deleteMe() => _client.delete(
        AuthApiPaths.me,
        parse: (data) => AccountDeletedDto.fromJson(data! as Map<String, dynamic>),
      );
}
