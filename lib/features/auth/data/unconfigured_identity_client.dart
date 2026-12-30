import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/identity_client.dart';

/// Seam dự phòng khi chưa gắn Firebase Auth (`firebase_core`, `firebase_auth`, `google_sign_in`)
/// và `android/app/google-services.json` cho dự án `ai-planner-g14`.
class UnconfiguredIdentityClient implements IdentityClient {
  const UnconfiguredIdentityClient();

  static const _notConfigured = Err<Never>(
    ApiFailure(
      code: 'AUTH_IDENTITY_NOT_CONFIGURED',
      messageVi: 'Chưa cấu hình đăng nhập Firebase cho bản build này.',
    ),
  );

  @override
  Future<String?> idToken({bool forceRefresh = false}) async => null;

  @override
  Future<Result<IdentitySession>> signUpWithEmail(String email, String password) async => _notConfigured;

  @override
  Future<Result<IdentitySession>> signInWithEmail(String email, String password) async => _notConfigured;

  @override
  Future<Result<IdentitySession?>> signInWithGoogle() async => _notConfigured;

  @override
  Future<Result<PhoneCodeTicket>> sendPhoneCode(String phoneNumber) async => _notConfigured;

  @override
  Future<Result<void>> verifyPhoneCode(String phoneNumber, {String? smsCode}) async => _notConfigured;

  @override
  Future<Result<void>> signInWithCustomToken(String customToken) async => _notConfigured;

  @override
  Future<Result<void>> deleteCurrentUser() async => _notConfigured;

  @override
  Future<void> signOut() async {}
}
