import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/auth_models.dart';
import '../domain/auth_repository.dart';
import 'account_service.dart';

/// Triển khai giả của [AuthRepository] bọc [LocalAccountService] để `main_dev.dart`
/// và các bản preview chạy không cần backend.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this._service, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final LocalAccountService _service;
  final DateTime Function() _clock;

  String? _currentEmail;
  String? _currentDisplayName;

  @override
  Future<Result<LegalInfo>> fetchLegal() async => const Ok(
        LegalInfo(
          termsVersion: 'mock-1',
          termsUrl: 'https://example.invalid/terms',
          privacyPolicyUrl: 'https://example.invalid/privacy',
        ),
      );

  @override
  Future<Result<AuthAccount>> registerWithEmail({
    required String displayName,
    required String email,
    required String password,
    required String termsVersion,
    String? idempotencyKey,
  }) async {
    final trimmedName = displayName.trim();
    if (trimmedName.isEmpty || trimmedName.length > 50) {
      return const Err(
        ApiFailure(
          code: 'COMMON_VALIDATION_FAILED',
          messageVi: 'Dữ liệu chưa hợp lệ.',
          fieldErrors: [
            FieldError(
              field: 'displayName',
              code: 'COMMON_VALIDATION_FAILED',
              messageVi: 'Dữ liệu chưa hợp lệ.',
            ),
          ],
        ),
      );
    }
    final normalizedEmail = email.trim().toLowerCase();
    final account = Account(normalizedEmail, password: password);
    _service.issueVerification(normalizedEmail);
    _currentEmail = normalizedEmail;
    _currentDisplayName = trimmedName;
    return Ok(_toDomain(account, displayName: trimmedName, termsVersion: termsVersion));
  }

  @override
  Future<Result<SignInOutcome>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final outcome = _service.login(normalized, password);
    return switch (outcome) {
      LoginOutcome.ok => () {
          _currentEmail = normalized;
          final account = _service.account(normalized)!;
          return Ok<SignInOutcome>(SignedInAccount(_toDomain(account, displayName: _currentDisplayName)));
        }(),
      LoginOutcome.locked => const Err(
          ApiFailure(
            code: 'AUTH_SIGN_IN_LOCKED',
            messageVi: 'Bạn nhập sai nhiều lần. Vui lòng thử lại sau 15 phút.',
          ),
        ),
      LoginOutcome.wrong || LoginOutcome.missing => const Err(
          ApiFailure(
            code: 'AUTH_INVALID_CREDENTIALS',
            messageVi: 'Email hoặc mật khẩu không đúng.',
          ),
        ),
    };
  }

  @override
  Future<Result<SignInOutcome>> signInWithGoogle() async {
    final choice = _service.googleAccounts.firstOrNull;
    if (choice == null) return const Ok(SignInCancelled());
    final existing = _service.account(choice.email);
    if (existing == null) {
      _currentEmail = choice.email;
      _currentDisplayName = choice.name;
      return Ok(NeedsConsent(email: choice.email, displayName: choice.name));
    }
    _currentEmail = existing.email;
    _currentDisplayName = choice.name;
    return Ok(SignedInAccount(_toDomain(existing, displayName: choice.name)));
  }

  @override
  Future<Result<AuthAccount>> completeGoogleSignUp({
    required String termsVersion,
    String? displayName,
    String? idempotencyKey,
  }) async {
    final email = _currentEmail;
    if (email == null) {
      return const Err(UnauthenticatedFailure(code: 'AUTH_TOKEN_MISSING', messageVi: 'Vui lòng đăng nhập.'));
    }
    final created = _service.completeGoogleSignup(email);
    _currentDisplayName = displayName?.trim() ?? _currentDisplayName;
    return Ok(_toDomain(created, displayName: _currentDisplayName, termsVersion: termsVersion));
  }

  @override
  Future<Result<AuthAccount>> fetchAccount() async {
    final email = _currentEmail;
    final account = email == null ? null : _service.account(email);
    if (account == null) {
      return const Err(
        UnauthenticatedFailure(code: 'AUTH_TOKEN_MISSING', messageVi: 'Vui lòng đăng nhập.'),
      );
    }
    return Ok(_toDomain(account, displayName: _currentDisplayName));
  }

  @override
  Future<Result<AuthAccount>> updateDisplayName(String displayName) async {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty || trimmed.length > 50) {
      return const Err(ApiFailure(code: 'COMMON_VALIDATION_FAILED', messageVi: 'Dữ liệu chưa hợp lệ.'));
    }
    _currentDisplayName = trimmed;
    return fetchAccount();
  }

  @override
  Future<Result<DateTime>> resendVerificationEmail({String? idempotencyKey}) async {
    final email = _currentEmail;
    if (email == null) {
      return const Err(UnauthenticatedFailure(code: 'AUTH_TOKEN_MISSING', messageVi: 'Vui lòng đăng nhập.'));
    }
    final outcome = await _service.sendVerification(email);
    return outcome == SendOutcome.sent
        ? Ok(_clock().toUtc())
        : const Err(ServerFailure(code: 'ACCOUNT_EMAIL_SEND_FAILED', messageVi: 'Chưa gửi được email, vui lòng thử lại.'));
  }

  @override
  Future<Result<bool>> requestPasswordReset(String email, {String? idempotencyKey}) async {
    return switch (await _service.requestPasswordReset(email.trim().toLowerCase())) {
      ResetRequest.sent => const Ok(true),
      ResetRequest.noAccount => const Err(
          ApiFailure(
            code: 'ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE',
            reason: 'not_found',
            messageVi: 'Chưa đặt lại mật khẩu được cho email này (xem lý do).',
          ),
        ),
      ResetRequest.googleAccount => const Err(
          ApiFailure(
            code: 'ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE',
            reason: 'google_only',
            messageVi: 'Chưa đặt lại mật khẩu được cho email này (xem lý do).',
          ),
        ),
      ResetRequest.unverified => const Err(
          ApiFailure(
            code: 'ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE',
            reason: 'email_unverified',
            messageVi: 'Chưa đặt lại mật khẩu được cho email này (xem lý do).',
          ),
        ),
      ResetRequest.failed => const Err(
          ServerFailure(code: 'ACCOUNT_EMAIL_SEND_FAILED', messageVi: 'Chưa gửi được email, vui lòng thử lại.'),
        ),
    };
  }

  @override
  Future<Result<DateTime?>> signOut() async {
    _currentEmail = null;
    _currentDisplayName = null;
    return Ok(_clock().toUtc());
  }

  @override
  Future<Result<DateTime>> deleteAccount() async {
    _currentEmail = null;
    _currentDisplayName = null;
    return Ok(_clock().toUtc());
  }

  AuthAccount _toDomain(Account account, {String? displayName, String termsVersion = 'mock-1'}) {
    final now = _clock().toUtc();
    return AuthAccount(
      id: '01900000-0000-7000-8000-0000000a0001',
      displayName: displayName,
      email: account.email,
      signInMethods: [account.google ? SignInMethod.google : SignInMethod.emailPassword],
      emailVerification: account.google
          ? EmailVerificationStatus.notRequired
          : account.verified
              ? EmailVerificationStatus.verified
              : EmailVerificationStatus.unverified,
      consent: AuthConsent(termsVersion: termsVersion, acceptedAt: now),
      createdAt: now,
    );
  }
}
