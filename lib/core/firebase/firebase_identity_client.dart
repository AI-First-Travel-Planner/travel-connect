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
  FirebaseIdentityClient({FirebaseAuth? auth, GoogleSignIn? google})
      : _auth = auth ?? FirebaseAuth.instance,
        _google = google ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _google;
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
