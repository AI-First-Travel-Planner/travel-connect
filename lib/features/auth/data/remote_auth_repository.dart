import 'dart:async';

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

/// Triển khai [AuthRepository] nối thật `travel-backend` (`account-api.md` v1.3.1) và seam [IdentityClient].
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

  /// Mã của seam danh tính khi token của máy chủ không dùng được nữa (TASK-175 §6 mục 5).
  static const _rejectedTokenCodes = {'AUTH_IDENTITY_CUSTOM_TOKEN_REJECTED', 'AUTH_IDENTITY_USER_DISABLED'};

  /// Phiên này đã có lần xoá tài khoản chưa rõ kết quả: máy chủ có thể đã xoá (BUG-043).
  bool _deletionUnclear = false;

  /// Token của lần đổi email liên hệ gần nhất. Chỉ nằm trong bộ nhớ (TASK-175).
  String? _contactToken;

  /// Token đã mở được phiên đang dùng.
  String? _openedToken;

  /// Số thứ tự lời gọi §2.14: phản hồi của lời gọi cũ không đè token của lời gọi mới.
  int _contactCalls = 0;

  /// Tăng mỗi lần đóng phiên trên máy: kết quả của phiên trước về muộn thì bỏ.
  int _closedSessions = 0;

  /// Lần đóng phiên đang chạy.
  Future<void>? _closing;

  /// Các lần mở phiên bằng [_contactToken] chưa xong. Đăng nhập mới phải chờ hết: phiên cũ về muộn còn bị đóng ở đây.
  final _openings = <Future<void>>{};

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
    await _openingsDone();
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
    await _openingsDone();
    final signedIn = await _identity.signInWithEmail(email.trim(), password);
    return switch (signedIn) {
      Err(failure: final failure) => Err(failure),
      Ok(value: final session) => _resolveAccount(session),
    };
  }

  @override
  Future<Result<SignInOutcome>> signInWithGoogle() async {
    await _openingsDone();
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
  Future<Result<void>> verifyPhoneCode(String phoneNumber, {String? smsCode}) async {
    await _openingsDone();
    return _identity.verifyPhoneCode(phoneNumber, smsCode: smsCode);
  }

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
    await _openingsDone();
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
  Future<Result<ContactEmailChange>> saveContactEmail(String email) =>
      _changeContactEmail(() => _api.putContactEmail(email.trim()));

  @override
  Future<Result<ContactEmailChange>> removeContactEmail() => _changeContactEmail(_api.deleteContactEmail);

  Future<Result<ContactEmailChange>> _changeContactEmail(Future<Result<ContactEmailChangeDto>> Function() send) async {
    // Lời gọi mới có thể làm token đang giữ mất tác dụng.
    _contactToken = null;
    final call = ++_contactCalls;
    final session = _closedSessions;
    switch (await send()) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final dto):
        // Đã đăng xuất, hoặc đã có lời gọi mới hơn: không giữ token này.
        if (session == _closedSessions && call == _contactCalls) _contactToken = dto.customToken;
        return Ok(ContactEmailChange(account: dto.account.toDomain(), verificationEmailSent: dto.verificationEmailSent));
    }
  }

  @override
  Future<Result<void>> openContactEmailSession() async {
    final token = _contactToken;
    if (token == null) return const Err(ApiFailure(code: AuthRepository.contactSessionTokenMissing));
    final session = _closedSessions;
    final settled = Completer<void>();
    _openings.add(settled.future);
    try {
      final result = await _identity.signInWithCustomToken(token);
      if (_closing case final closing?) await closing;
      if (session != _closedSessions) {
        // Người dùng đã đăng xuất: không để phiên này mở lại.
        if (result is Ok) await _signOutIdentity();
        return const Err(NetworkFailure());
      }
      if (result is Ok) _openedToken = token;
      return switch (result) {
        Err(failure: ApiFailure(:final code, :final messageVi)) when _rejectedTokenCodes.contains(code) =>
          Err(UnauthenticatedFailure(code: code, messageVi: messageVi)),
        _ => result,
      };
    } finally {
      _openings.remove(settled.future);
      // Còn lần mở khác đang chạy thì giữ token: lần đó xong muộn có thể thay mất phiên mới, phải mở lại bằng token này.
      if (_openings.isEmpty && _openedToken == _contactToken) _contactToken = _openedToken = null;
      settled.complete();
    }
  }

  Future<void> _openingsDone() async {
    while (_openings.isNotEmpty) {
      await Future.wait(_openings.toList());
    }
  }

  Future<bool> _signOutIdentity() async {
    try {
      await _identity.signOut();
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<Result<DateTime>> resendContactEmailVerification({required String idempotencyKey}) async {
    return switch (await _api.resendContactEmailVerification(idempotencyKey: idempotencyKey)) {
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
    final done = Completer<void>();
    _closing = done.future;
    final closed = await _signOutIdentity();
    // Đóng lỗi thì người dùng còn ở lại: giữ token để mở lại phiên được.
    if (closed) {
      _closedSessions++;
      _contactToken = _openedToken = null;
    }
    _closing = null;
    done.complete();
    return closed ? const Ok(null) : const Err(ServerFailure());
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
