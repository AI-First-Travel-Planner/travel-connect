import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../features/auth/domain/auth_models.dart';
import '../../features/auth/domain/identity_client.dart';
import '../result/failure.dart';
import '../result/result.dart';

/// Triển khai [IdentityClient] bằng Firebase Auth và Google Sign-In.
///
/// Seam duy nhất import `firebase_auth` và `google_sign_in` (rule 03 luật 4). Token chỉ nằm trong kho của
/// Firebase SDK. Không log email, token hay nội dung lỗi (rule 04); lỗi trả về dạng [Failure], không ném.
class FirebaseIdentityClient implements IdentityClient {
  FirebaseIdentityClient({FirebaseAuth? auth, GoogleSignIn? google, this._now = DateTime.now})
      : _auth = auth ?? FirebaseAuth.instance,
        _google = google ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _google;
  final DateTime Function() _now;

  /// Lần gửi mã gần nhất của từng số. Chỉ nằm trong bộ nhớ.
  final _phoneSends = <String, _PhoneSend>{};
  final _sending = <String, Future<Result<PhoneCodeTicket>>>{};

  static const _resendGap = Duration(seconds: 60);

  Future<void>? _googleReady;

  static const _googleSignOutWait = Duration(seconds: 3);

  static const _googleFailed = ApiFailure(
    code: 'AUTH_IDENTITY_GOOGLE_FAILED',
    messageVi: 'Không đăng nhập được bằng Google. Vui lòng thử lại.',
  );

  static const _unknown = ApiFailure(
    code: 'AUTH_IDENTITY_UNKNOWN',
    messageVi: 'Không đăng nhập được. Vui lòng thử lại sau.',
  );

  /// Token của máy chủ sai hoặc hết hạn: mở lại bằng chính nó cũng không được. Câu báo như [_unknown] vì Đăng nhập bằng
  /// số cũng dùng; nơi khác phân biệt bằng mã.
  static const _customTokenRejected = ApiFailure(
    code: 'AUTH_IDENTITY_CUSTOM_TOKEN_REJECTED',
    messageVi: 'Không đăng nhập được. Vui lòng thử lại sau.',
  );

  static const _phoneTooMany = ApiFailure(
    code: 'AUTH_PHONE_TOO_MANY_REQUESTS',
    messageVi: 'Bạn đã yêu cầu quá nhiều mã. Vui lòng thử lại sau.',
  );

  static const _phoneSendFailed = ApiFailure(
    code: 'AUTH_PHONE_SEND_FAILED',
    messageVi: 'Chưa gửi được mã. Vui lòng thử lại sau.',
  );

  static const _phoneVerifyFailed = ApiFailure(
    code: 'AUTH_PHONE_VERIFY_FAILED',
    messageVi: 'Chưa kiểm được mã. Vui lòng thử lại.',
  );

  @override
  Future<String?> idToken({bool forceRefresh = false}) async {
    try {
      return await _auth.currentUser?.getIdToken(forceRefresh);
    } on FirebaseAuthException {
      return null;
    }
  }

  @override
  Future<Result<IdentitySession>> signUpWithEmail(String email, String password) {
    return _email(() => _auth.createUserWithEmailAndPassword(email: email, password: password));
  }

  @override
  Future<Result<IdentitySession>> signInWithEmail(String email, String password) {
    return _email(() => _auth.signInWithEmailAndPassword(email: email, password: password));
  }

  @override
  Future<Result<IdentitySession?>> signInWithGoogle() async {
    try {
      await _ensureGoogleReady();
      final account = await _google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) return const Err(_googleFailed);
      final credential = await _auth.signInWithCredential(GoogleAuthProvider.credential(idToken: idToken));
      return _session(credential.user, SignInMethod.google);
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return const Ok(null);
      return const Err(_googleFailed);
    } on FirebaseAuthException catch (error) {
      return Err(_failureFor(error));
    } catch (_) {
      return const Err(_googleFailed);
    }
  }

  /// Lần gửi tới cùng số đang chờ Firebase trả lời thì dùng chung kết quả, không gửi thêm SMS.
  @override
  Future<Result<PhoneCodeTicket>> sendPhoneCode(String phoneNumber) =>
      _sending[phoneNumber] ??= _sendPhoneCode(phoneNumber).whenComplete(() {
        _sending.remove(phoneNumber);
      });

  Future<Result<PhoneCodeTicket>> _sendPhoneCode(String phoneNumber) async {
    final last = _phoneSends[phoneNumber];
    if (last != null) {
      final wait = _resendGap - _now().difference(last.sentAt);
      if (wait > Duration.zero) return last.used ? Err(_phoneWait(wait)) : Ok(_ticket(phoneNumber, last));
    }

    final result = Completer<Result<PhoneCodeTicket>>();
    _PhoneSend? send;
    // Chỉ khi Firebase đã gửi hoặc đã xác minh mới tính là một lần gửi; lỗi thì lần trước vẫn còn hiệu lực.
    _PhoneSend sent() => send ??= _phoneSends[phoneNumber] = _PhoneSend(_now());
    void finish(Result<PhoneCodeTicket> value) {
      if (!result.isCompleted) result.complete(value);
    }

    try {
      await _auth.setLanguageCode('vi');
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: _resendGap,
        forceResendingToken: last?.resendToken,
        codeSent: (verificationId, resendToken) {
          final current = sent()
            ..verificationId = verificationId
            ..resendToken = resendToken;
          finish(Ok(_ticket(phoneNumber, current)));
        },
        verificationCompleted: (credential) {
          final current = sent()..autoCredential = credential;
          if (!current.autoVerified.isCompleted) current.autoVerified.complete();
          finish(Ok(_ticket(phoneNumber, current)));
        },
        verificationFailed: (error) => finish(Err(_phoneSendFailure(error))),
        // Hết giờ chờ tự đọc mã mà chưa báo gì: không để màn chờ mãi.
        codeAutoRetrievalTimeout: (_) => finish(const Err(_phoneSendFailed)),
      );
    } on FirebaseAuthException catch (error) {
      finish(Err(_phoneSendFailure(error)));
    } catch (_) {
      finish(const Err(_phoneSendFailed));
    }
    return result.future;
  }

  @override
  Future<Result<void>> verifyPhoneCode(String phoneNumber, {String? smsCode}) async {
    final send = _phoneSends[phoneNumber];
    final verificationId = send?.verificationId;
    final credential = smsCode == null
        ? send?.autoCredential
        : verificationId == null
            ? null
            : PhoneAuthProvider.credential(verificationId: verificationId, smsCode: smsCode);
    if (send == null || credential == null) return const Err(_phoneVerifyFailed);
    Failure failure;
    try {
      await _auth.signInWithCredential(credential);
      send.used = true;
      return const Ok(null);
    } on FirebaseAuthException catch (error) {
      failure = _phoneVerifyFailure(error);
    } catch (_) {
      failure = _phoneVerifyFailed;
    }
    // Mất mạng thì giữ để "Thử lại"; lỗi khác thì thông tin tự xác minh này không dùng được nữa.
    if (smsCode == null && failure is! OfflineFailure) send.dropAutoCredential();
    return Err(failure);
  }

  @override
  Future<Result<void>> signInWithCustomToken(String customToken) async {
    try {
      await _auth.signInWithCustomToken(customToken);
      return const Ok(null);
    } on FirebaseAuthException catch (error) {
      return Err(switch (error.code) {
        'invalid-custom-token' || 'custom-token-mismatch' => _customTokenRejected,
        _ => _failureFor(error),
      });
    } catch (_) {
      return const Err(_unknown);
    }
  }

  PhoneCodeTicket _ticket(String phoneNumber, _PhoneSend send) => PhoneCodeTicket(
        phoneNumber: phoneNumber,
        resendIn: _resendGap - _now().difference(send.sentAt),
        codeSent: send.verificationId != null,
        autoVerified: send.autoVerified.future,
      );

  ApiFailure _phoneWait(Duration wait) => ApiFailure(
        code: 'AUTH_PHONE_CODE_WAIT',
        messageVi: 'Đợi ${(wait.inMilliseconds / 1000).ceil()} giây rồi lấy mã mới.',
      );

  Failure _phoneSendFailure(FirebaseAuthException error) => switch (error.code) {
        'network-request-failed' => const OfflineFailure(),
        'invalid-phone-number' => const ApiFailure(
            code: 'AUTH_PHONE_INVALID_NUMBER',
            messageVi: 'Số điện thoại không đúng định dạng.',
          ),
        'too-many-requests' || 'quota-exceeded' => _phoneTooMany,
        _ => _phoneSendFailed,
      };

  Failure _phoneVerifyFailure(FirebaseAuthException error) => switch (error.code) {
        'network-request-failed' => const OfflineFailure(),
        'invalid-verification-code' => const ApiFailure(
            code: 'AUTH_PHONE_CODE_INVALID',
            messageVi: 'Mã chưa đúng. Kiểm tra lại tin nhắn.',
          ),
        'session-expired' => const ApiFailure(
            code: 'AUTH_PHONE_CODE_EXPIRED',
            messageVi: 'Mã đã hết hạn. Hãy gửi lại mã.',
          ),
        'user-disabled' => const ApiFailure(
            code: 'AUTH_IDENTITY_USER_DISABLED',
            messageVi: 'Tài khoản này đã bị khoá.',
          ),
        'too-many-requests' || 'quota-exceeded' => _phoneTooMany,
        _ => _phoneVerifyFailed,
      };

  @override
  Future<Result<void>> deleteCurrentUser() async {
    try {
      await _auth.currentUser?.delete();
      return const Ok(null);
    } on FirebaseAuthException catch (error) {
      return Err(_failureFor(error));
    } catch (_) {
      return const Err(_unknown);
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    try {
      await _signOutGoogle().timeout(_googleSignOutWait);
    } catch (_) {
      // Đăng xuất Google chỉ là dọn phụ: phiên Firebase đã đóng, lỗi hay treo thì bỏ qua.
    }
  }

  Future<void> _signOutGoogle() async {
    await _ensureGoogleReady();
    await _google.signOut();
  }

  Future<Result<IdentitySession>> _email(Future<UserCredential> Function() action) async {
    try {
      final credential = await action();
      return _session(credential.user, SignInMethod.emailPassword);
    } on FirebaseAuthException catch (error) {
      return Err(_failureFor(error));
    } catch (_) {
      return const Err(_unknown);
    }
  }

  Result<IdentitySession> _session(User? user, SignInMethod method) {
    if (user == null) return const Err(_unknown);
    return Ok(IdentitySession(
      email: user.email,
      displayName: user.displayName,
      emailVerified: user.emailVerified,
      signInMethod: method,
    ));
  }

  /// `initialize` chỉ được gọi một lần (google_sign_in 7). Android lấy `serverClientId` từ
  /// `default_web_client_id` do plugin google-services sinh ra, nên không truyền ở đây.
  Future<void> _ensureGoogleReady() async {
    final pending = _googleReady ??= _google.initialize();
    try {
      await pending;
    } catch (_) {
      _googleReady = null;
      rethrow;
    }
  }

  Failure _failureFor(FirebaseAuthException error) {
    return switch (error.code) {
      'network-request-failed' => const OfflineFailure(),
      'email-already-in-use' => const ApiFailure(
          code: 'AUTH_IDENTITY_EMAIL_IN_USE',
          messageVi: 'Email này đã có tài khoản.',
        ),
      'weak-password' => const ApiFailure(
          code: 'AUTH_IDENTITY_WEAK_PASSWORD',
          messageVi: 'Mật khẩu quá yếu. Vui lòng chọn mật khẩu mạnh hơn.',
        ),
      'invalid-email' => const ApiFailure(
          code: 'AUTH_IDENTITY_INVALID_EMAIL',
          messageVi: 'Email chưa đúng định dạng.',
        ),
      // Gộp ba mã để không lộ email nào đã đăng ký.
      'wrong-password' || 'invalid-credential' || 'user-not-found' => const ApiFailure(
          code: 'AUTH_IDENTITY_INVALID_CREDENTIAL',
          messageVi: 'Email hoặc mật khẩu chưa đúng.',
        ),
      'too-many-requests' => const ApiFailure(
          code: 'AUTH_IDENTITY_TOO_MANY_REQUESTS',
          messageVi: 'Bạn thử quá nhiều lần. Vui lòng đợi một lúc rồi thử lại.',
        ),
      'user-disabled' => const ApiFailure(
          code: 'AUTH_IDENTITY_USER_DISABLED',
          messageVi: 'Tài khoản này đã bị khoá.',
        ),
      _ => _unknown,
    };
  }
}

/// Một lần Firebase đã gửi mã, hoặc đã xác minh ngay, cho một số.
class _PhoneSend {
  _PhoneSend(this.sentAt);

  final DateTime sentAt;
  String? verificationId;
  int? resendToken;
  PhoneAuthCredential? autoCredential;
  var autoVerified = Completer<void>();

  /// Mã đã mở được phiên: Firebase không nhận lại lần hai.
  bool used = false;

  void dropAutoCredential() {
    autoCredential = null;
    autoVerified = Completer<void>();
  }
}
