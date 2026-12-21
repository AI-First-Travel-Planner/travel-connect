import '../../../core/result/result.dart';
import 'auth_models.dart';

/// Phiên danh tính phía IdP (Firebase Auth). Không giữ hay log token.
class IdentitySession {
  const IdentitySession({
    this.email,
    this.displayName,
    this.emailVerified = false,
    required this.signInMethod,
  });

  final String? email;
  final String? displayName;
  final bool emailVerified;
  final SignInMethod signInMethod;
}

/// Seam bọc IdP (Firebase Auth / Google Sign-In) để toàn bộ feature `auth`
/// không import thẳng SDK ngoài (rule 03 luật 4).
abstract interface class IdentityClient {
  /// ID token hiện tại để gắn `Authorization: Bearer`; trả `null` khi chưa đăng nhập.
  Future<String?> idToken({bool forceRefresh = false});

  Future<Result<IdentitySession>> signUpWithEmail(String email, String password);

  Future<Result<IdentitySession>> signInWithEmail(String email, String password);

  /// `Ok(null)` khi người dùng huỷ chọn tài khoản Google.
  Future<Result<IdentitySession?>> signInWithGoogle();

  /// Xoá danh tính IdP vừa tạo khi khách bỏ đồng ý hoặc `POST /account/me` lỗi không phục hồi.
  Future<Result<void>> deleteCurrentUser();

  Future<void> signOut();
}
