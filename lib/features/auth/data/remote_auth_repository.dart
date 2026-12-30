import '../../../core/network/api_interceptors.dart';
import '../../../core/network/uuid_v7.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/auth_models.dart';
import '../domain/auth_repository.dart';
import '../domain/identity_client.dart';
import 'auth_api.dart';
import 'dto/auth_dto.dart';

/// Nối [IdentityClient] vào `ApiClient` để tự gắn `Authorization: Bearer <ID token>`.
class IdentityAccessTokenSource implements AccessTokenSource {
  const IdentityAccessTokenSource(this._identity);

  final IdentityClient _identity;

  @override
  Future<String?> token() => _identity.idToken();
}

/// Triển khai [AuthRepository] nối thật `travel-backend` (`account-api.md` v1.2) và seam [IdentityClient].
class RemoteAuthRepository implements AuthRepository {
  RemoteAuthRepository({
    required this._api,
    required this._identity,
    String Function()? keyGenerator,
  }) : _newKey = keyGenerator ?? generateUuidV7;

  final AuthApi _api;
  final IdentityClient _identity;
  final String Function() _newKey;

  static const _accountNotRegistered = 'ACCOUNT_NOT_REGISTERED';
  static const _tokenExpired = 'AUTH_TOKEN_EXPIRED';
  static const _sessionRevoked = 'AUTH_SESSION_REVOKED';

  /// Chờ máy chủ thu hồi phiên tối đa chừng này rồi đi tiếp (TASK-015 §11 A1).
  static const _signOutWait = Duration(seconds: 5);

  /// Phiên này đã có lần xoá tài khoản chưa rõ kết quả: máy chủ có thể đã xoá (BUG-043).
  bool _deletionUnclear = false;

  @override
  Future<Result<LegalInfo>> fetchLegal() async {
    return switch (await _api.getLegal()) {
      Ok(value: final dto) => Ok(dto.toDomain()),
      Err(failure: final failure) => Err(failure),
    };
  }

  @override
  Future<Result<AuthAccount>> registerWithEmail({
    required String displayName,
    required String email,
    required String password,
    required String termsVersion,
    String? idempotencyKey,
  }) async {
    final normalizedEmail = email.trim();
    final normalizedName = displayName.trim();
    final signUp = await _identity.signUpWithEmail(normalizedEmail, password);
    if (signUp case Err(failure: final failure)) {
      return Err(failure);
    }

    final created = await _api.createAccount(
      consentAccepted: true,
      termsVersion: termsVersion,
      displayName: normalizedName,
      idempotencyKey: idempotencyKey ?? _newKey(),
    );
    return switch (created) {
      Ok(value: final dto) => Ok(dto.toDomain()),
      Err(failure: final failure) => Err(failure),
    };
  }

  @override
  Future<Result<SignInOutcome>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final signedIn = await _identity.signInWithEmail(email.trim(), password);
    return switch (signedIn) {
      Err(failure: final failure) => Err(failure),
      Ok(value: final session) => _resolveAccount(session),
    };
  }

  @override
  Future<Result<SignInOutcome>> signInWithGoogle() async {
    final signedIn = await _identity.signInWithGoogle();
    return switch (signedIn) {
      Err(failure: final failure) => Err(failure),
      Ok(value: null) => const Ok(SignInCancelled()),
      Ok(value: final session?) => _resolveAccount(session),
    };
  }

  @override
  Future<Result<AuthAccount>> completeGoogleSignUp({
    required String termsVersion,
    String? displayName,
    String? idempotencyKey,
  }) async {
    final trimmed = displayName?.trim();
    final created = await _api.createAccount(
      consentAccepted: true,
      termsVersion: termsVersion,
      displayName: trimmed == null || trimmed.isEmpty ? null : trimmed,
      idempotencyKey: idempotencyKey ?? _newKey(),
    );
    return switch (created) {
      Ok(value: final dto) => Ok(dto.toDomain()),
      Err(failure: final failure) => Err(failure),
    };
  }

  @override
  Future<Result<PhoneCodeTicket>> sendPhoneCode(String phoneNumber) => _identity.sendPhoneCode(phoneNumber);

  @override
  Future<Result<void>> verifyPhoneCode(String phoneNumber, {String? smsCode}) =>
      _identity.verifyPhoneCode(phoneNumber, smsCode: smsCode);

  @override
  Future<Result<AuthAccount>> registerWithPhone({
    required String displayName,
    required String password,
    required String termsVersion,
    required String idempotencyKey,
  }) async {
    final created = await _api.registerWithPhone(
      password: password,
      displayName: displayName.trim(),
      termsVersion: termsVersion,
      idempotencyKey: idempotencyKey,
    );
    switch (created) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final dto):
        // Tài khoản đã có trên máy chủ: lỗi ở đây, kể cả mất mạng, không được hiểu là chưa tạo.
        if (await _identity.signInWithCustomToken(dto.customToken) is Err) {
          return const Err(ApiFailure(
            code: AuthRepository.phoneSessionNotOpened,
            messageVi: 'Đã tạo tài khoản. Hãy đăng nhập.',
          ));
        }
        return Ok(dto.account.toDomain());
    }
  }

  @override
  Future<Result<AuthAccount>> signInWithPhone({required String phoneNumber, required String password}) async {
    switch (await _api.signInWithPhone(phoneNumber: phoneNumber, password: password)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final dto):
        final opened = await _identity.signInWithCustomToken(dto.customToken);
        if (opened case Err(:final failure)) return Err(failure);
        return Ok(dto.account.toDomain());
    }
  }

  @override
  Future<Result<AuthAccount>> resetPasswordWithPhone({
    required String newPassword,
    required String idempotencyKey,
  }) async {
    switch (await _api.resetPasswordWithPhone(newPassword: newPassword, idempotencyKey: idempotencyKey)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final dto):
        // Mật khẩu đã đổi trên máy chủ: lỗi ở đây, kể cả mất mạng, không được hiểu là chưa đổi.
        if (await _identity.signInWithCustomToken(dto.customToken) is Err) {
          return const Err(ApiFailure(
            code: AuthRepository.phoneSessionNotOpened,
            messageVi: 'Đã đặt mật khẩu mới. Hãy đăng nhập.',
          ));
        }
        return Ok(dto.account.toDomain());
    }
  }

  @override
  Future<Result<AuthAccount>> fetchAccount({bool forceRefresh = false}) async {
    // Làm mới trả null (chưa đăng nhập, mất mạng, hết hạn) vẫn gọi GET /me: máy chủ quyết (TASK-018 FR-T018-2).
    if (forceRefresh) await _identity.idToken(forceRefresh: true);
    var result = await _api.getMe();
    // Làm mới ID token tối đa 1 lần khi hết hạn (rule 04, account-api.md §2.3).
    if (result case Err(failure: UnauthenticatedFailure(code: _tokenExpired))) {
      await _identity.idToken(forceRefresh: true);
      result = await _api.getMe();
    }
    // Đọc được tài khoản thì lần xoá trước chưa thành (BUG-043).
    if (result is Ok) _deletionUnclear = false;
    return switch (result) {
      Ok(value: final dto) => Ok(dto.toDomain()),
      Err(failure: final failure) => Err(failure),
    };
  }

  @override
  Future<Result<AuthAccount>> updateDisplayName(String displayName) async {
    return switch (await _api.updateDisplayName(displayName.trim())) {
      Ok(value: final dto) => Ok(dto.toDomain()),
      Err(failure: final failure) => Err(failure),
    };
  }

  @override
  Future<Result<DateTime>> resendVerificationEmail({String? idempotencyKey}) async {
    return switch (await _api.resendEmailVerification(idempotencyKey: idempotencyKey ?? _newKey())) {
      Ok(value: final dto) => Ok(DateTime.parse(dto.sentAt).toUtc()),
      Err(failure: final failure) => Err(failure),
    };
  }

  @override
  Future<Result<bool>> requestPasswordReset(String email, {String? idempotencyKey}) async {
    return switch (await _api.requestPasswordReset(
      email: email.trim(),
      idempotencyKey: idempotencyKey ?? _newKey(),
    )) {
      Ok(value: final dto) => Ok(dto.accepted),
      Err(failure: final failure) => Err(failure),
    };
  }

  @override
  Future<Result<DateTime?>> signOut() async {
    // Máy chủ không xác nhận được thì vẫn đăng xuất trên máy; ID token cũ tự hết hạn.
    final revoked = await _api.signOut().timeout(_signOutWait, onTimeout: () => const Err(NetworkFailure()));
    if (await closeLocalSession() case Err(:final failure)) return Err(failure);
    return Ok(switch (revoked) {
      Ok(value: final dto) => DateTime.tryParse(dto.signedOutAt)?.toUtc(),
      Err() => null,
    });
  }

  @override
  Future<Result<void>> closeLocalSession() async {
    _deletionUnclear = false;
    try {
      await _identity.signOut();
      return const Ok(null);
    } catch (_) {
      return const Err(ServerFailure());
    }
  }

  @override
  Future<Result<DateTime?>> deleteAccount() async {
    final result = await _api.deleteMe();
    switch (result) {
      case Ok(value: final dto):
        // Tài khoản đã xoá: SDK lỗi cũng không đổi kết quả.
        await closeLocalSession();
        return Ok(DateTime.tryParse(dto.deletedAt)?.toUtc());
      // contract §2.9: mất kết nối rồi gọi lại nhận 401 vì danh tính đã xoá ⇒ coi là đã xoá, đăng xuất trên máy.
      // Lần gọi đầu nhận 401 chỉ là phiên không còn hiệu lực, tài khoản vẫn còn. Mã thu hồi phiên cũng vậy ở mọi lần:
      // danh tính đã xoá thì Backend vẫn cho gọi lại DELETE (BUG-044).
      case Err(failure: UnauthenticatedFailure(:final code)) when _deletionUnclear && code != _sessionRevoked:
        await closeLocalSession();
        return const Ok(null);
      case Err(failure: final failure):
        if (failure is OfflineFailure || failure is NetworkFailure || failure is ServerFailure) _deletionUnclear = true;
        return Err(failure);
    }
  }

  Future<Result<SignInOutcome>> _resolveAccount(IdentitySession session) async {
    return switch (await fetchAccount()) {
      Ok(value: final account) => Ok(SignedInAccount(account)),
      Err(failure: ApiFailure(code: _accountNotRegistered)) => Ok(
          NeedsConsent(email: session.email, displayName: session.displayName),
        ),
      Err(failure: final failure) => Err(failure),
    };
  }
}
