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

/// Lần gửi mã SMS đang có của một số. Không mang mã hay khoá phiên của SDK.
class PhoneCodeTicket {
  const PhoneCodeTicket({
    required this.phoneNumber,
    required this.resendIn,
    required this.codeSent,
    required this.autoVerified,
  });

  final String phoneNumber;

  /// Còn bao lâu nữa mới được gửi lại, tính từ lúc nhận đối tượng này.
  final Duration resendIn;

  /// `false`: Firebase xác minh ngay mà không gửi SMS, người dùng không có mã để nhập.
  final bool codeSent;

  /// Xong khi máy tự xác minh được số; lúc đó gọi [IdentityClient.verifyPhoneCode] không kèm mã.
  /// Có thể không bao giờ xong.
  final Future<void> autoVerified;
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

  /// Gửi mã SMS tới số dạng `+84…`. Trong 60 giây từ lần gửi trước tới cùng số thì trả lại lần đó, không gửi thêm.
  Future<Result<PhoneCodeTicket>> sendPhoneCode(String phoneNumber);

  /// Kiểm mã của lần gửi gần nhất tới số này rồi mở phiên danh tính.
  /// Bỏ trống [smsCode] thì dùng thông tin máy đã tự xác minh.
  Future<Result<void>> verifyPhoneCode(String phoneNumber, {String? smsCode});

  /// Mở phiên bằng token dùng một lần của máy chủ.
  Future<Result<void>> signInWithCustomToken(String customToken);

  /// Xoá danh tính IdP vừa tạo khi khách bỏ đồng ý hoặc `POST /account/me` lỗi không phục hồi.
  Future<Result<void>> deleteCurrentUser();

  Future<void> signOut();
}
