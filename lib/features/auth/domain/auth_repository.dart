import '../../../core/result/result.dart';
import 'auth_models.dart';
import 'identity_client.dart' show PhoneCodeTicket;

/// Giao diện repository cho tài khoản và xác thực khớp `travel-backend` (`account-api.md` v1.2).
/// Đổi giữa dữ liệu giả và backend thật qua `data_overrides.dart`.
abstract interface class AuthRepository {
  Future<Result<LegalInfo>> fetchLegal();

  /// Tạo danh tính email ở IdP rồi gọi `POST /api/app/v1/account/me` kèm đồng ý 18+ và `displayName`.
  /// Truyền lại [idempotencyKey] khi thử lại cùng thao tác.
  Future<Result<AuthAccount>> registerWithEmail({
    required String displayName,
    required String email,
    required String password,
    required String termsVersion,
    String? idempotencyKey,
  });

  /// Đăng nhập email ở IdP rồi đối chiếu `GET /api/app/v1/account/me`.
  Future<Result<SignInOutcome>> signInWithEmail({
    required String email,
    required String password,
  });

  /// Đăng nhập Google ở IdP rồi đối chiếu `GET /api/app/v1/account/me`.
  Future<Result<SignInOutcome>> signInWithGoogle();

  /// Ghi đồng ý 18+ cho tài khoản Google lần đầu (`POST /api/app/v1/account/me`).
  Future<Result<AuthAccount>> completeGoogleSignUp({
    required String termsVersion,
    String? displayName,
    String? idempotencyKey,
  });

  /// Gửi mã SMS, xem [PhoneCodeTicket].
  Future<Result<PhoneCodeTicket>> sendPhoneCode(String phoneNumber);

  /// Kiểm mã SMS; đúng thì có phiên danh tính tạm, chỉ đủ để gọi
  /// [registerWithPhone] hoặc [resetPasswordWithPhone].
  /// Bỏ trống [smsCode] thì dùng thông tin máy đã tự xác minh.
  Future<Result<void>> verifyPhoneCode(String phoneNumber, {String? smsCode});

  /// Tạo tài khoản cho số vừa xác minh (`POST /api/app/v1/account/phone-registrations`) rồi mở phiên.
  /// Tạo xong mà không mở được phiên thì trả `Err(ApiFailure)` mã [phoneSessionNotOpened].
  Future<Result<AuthAccount>> registerWithPhone({
    required String displayName,
    required String password,
    required String termsVersion,
    required String idempotencyKey,
  });

  /// Đăng nhập bằng số `+84…` và mật khẩu (`POST /api/app/v1/account/sessions`) rồi mở phiên. Không gửi SMS.
  Future<Result<AuthAccount>> signInWithPhone({required String phoneNumber, required String password});

  /// Đặt mật khẩu mới cho số vừa xác minh (`POST /api/app/v1/account/phone-password-resets`) rồi mở phiên.
  /// Máy chủ thu hồi mọi phiên cũ. Đã đổi mà không mở được phiên thì trả `Err(ApiFailure)` mã [phoneSessionNotOpened].
  Future<Result<AuthAccount>> resetPasswordWithPhone({required String newPassword, required String idempotencyKey});

  /// Mã nội bộ của app, không phải mã lỗi của contract.
  static const phoneSessionNotOpened = 'AUTH_PHONE_SESSION_NOT_OPENED';

  /// Mã nội bộ của app, không phải mã lỗi của contract.
  static const contactSessionTokenMissing = 'AUTH_CONTACT_SESSION_TOKEN_MISSING';

  /// Đọc tài khoản (`GET /api/app/v1/account/me`). [forceRefresh] làm mới ID token trước,
  /// vì claim `email_verified` chỉ đổi sau khi làm mới (`account-api.md` §2.10).
  Future<Result<AuthAccount>> fetchAccount({bool forceRefresh = false});

  Future<Result<AuthAccount>> updateDisplayName(String displayName);

  Future<Result<DateTime>> resendVerificationEmail({String? idempotencyKey});

  /// Lưu email liên hệ của tài khoản số (`PUT /api/app/v1/account/me/contact-email`, §2.14). `Ok` nghĩa là phiên cũ đã
  /// bị huỷ: phải gọi [openContactEmailSession] trước khi làm mới ID token.
  /// Lỗi mạng, `5xx` là chưa rõ: máy chủ có thể đã đổi email và huỷ phiên.
  Future<Result<ContactEmailChange>> saveContactEmail(String email);

  /// Gỡ email liên hệ (`DELETE`, §2.14). Quy tắc như [saveContactEmail].
  Future<Result<ContactEmailChange>> removeContactEmail();

  /// Mở lại phiên bằng token của lần [saveContactEmail] hoặc [removeContactEmail] gần nhất. Token không ra khỏi tầng data.
  /// `Err(UnauthenticatedFailure)`: token bị từ chối, phải đăng nhập lại. Lỗi khác là tạm thời, gọi lại được.
  /// Không còn token thì trả mã [contactSessionTokenMissing]. Không có giới hạn chờ: nơi gọi tự đặt.
  Future<Result<void>> openContactEmailSession();

  /// Gửi lại thư xác minh email liên hệ (`POST …/contact-email/verification`, §2.15). Phải gọi bằng phiên mới.
  Future<Result<DateTime>> resendContactEmailVerification({required String idempotencyKey});

  /// Gửi yêu cầu đặt lại mật khẩu (`POST /api/app/v1/account/password-reset-requests`).
  /// Khi không đủ điều kiện, `Err(ApiFailure)` mang mã `ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE`.
  Future<Result<bool>> requestPasswordReset(String email, {String? idempotencyKey});

  /// Thu hồi token trên máy chủ (`POST /api/app/v1/account/sign-out`) và đăng xuất IdP.
  /// `Ok(thời điểm)`: máy chủ đã thu hồi. `Ok(null)`: đã đăng xuất trên máy, máy chủ trả `401` hoặc chưa xác nhận.
  /// `Err` chỉ khi chưa đóng được phiên trên máy, người dùng vẫn còn đăng nhập.
  Future<Result<DateTime?>> signOut();

  /// Chỉ đóng phiên trên máy, không gọi mạng: dùng khi máy chủ đã từ chối phiên. `Err` khi SDK lỗi.
  Future<Result<void>> closeLocalSession();

  /// Xoá tài khoản (`DELETE /api/app/v1/account/me`, §2.9) rồi đăng xuất danh tính trên máy.
  /// Trả `Ok(deletedAt)` khi máy chủ trả `200`; `Ok(null)` khi gọi lại sau một lần chưa rõ kết quả mà nhận `401`
  /// (danh tính đã xoá ở lần gọi trước, coi như đã xoá). Lỗi khác, kể cả `401` ở lần đầu và
  /// `401 AUTH_SESSION_REVOKED` ở mọi lần, trả `Err`: chưa xoá.
  Future<Result<DateTime?>> deleteAccount();
}
