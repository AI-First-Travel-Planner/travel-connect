/// Phương thức đăng nhập theo `account-api.md` v1.2 §3.3.
enum SignInMethod { emailPassword, google, phonePassword, unknown }

/// Trạng thái xác minh email theo `account-api.md` v1.2 §3.1.
enum EmailVerificationStatus { verified, unverified, notRequired, unknown }

/// Bản ghi đồng ý 18+ và điều khoản sử dụng.
class AuthConsent {
  const AuthConsent({required this.termsVersion, required this.acceptedAt});

  final String termsVersion;
  final DateTime acceptedAt;
}

/// Tài khoản trả về từ `travel-backend` (`/api/app/v1/account/me`).
class AuthAccount {
  const AuthAccount({
    required this.id,
    this.displayName,
    this.email,
    this.phoneNumber,
    required this.signInMethods,
    required this.emailVerification,
    required this.consent,
    this.contactEmail,
    this.contactEmailVerification,
    required this.createdAt,
  });

  final String id;
  final String? displayName;
  final String? email;
  final String? phoneNumber;
  final List<SignInMethod> signInMethods;
  final EmailVerificationStatus emailVerification;
  final AuthConsent consent;
  final String? contactEmail;
  final EmailVerificationStatus? contactEmailVerification;
  final DateTime createdAt;

  bool get isGoogleOnly =>
      signInMethods.contains(SignInMethod.google) &&
      !signInMethods.contains(SignInMethod.emailPassword);

  bool get needsEmailVerification =>
      emailVerification == EmailVerificationStatus.unverified;

  /// Tài khoản số điện thoại: loại duy nhất có email liên hệ (`account-api.md` §2.14).
  bool get isPhone => signInMethods.contains(SignInMethod.phonePassword);

  /// Email liên hệ còn chờ người dùng bấm liên kết trong thư.
  bool get contactEmailUnverified =>
      contactEmail != null && contactEmailVerification == EmailVerificationStatus.unverified;

  /// Máy chủ vừa báo email liên hệ đã xác minh.
  AuthAccount withContactEmailVerified() => AuthAccount(
        id: id,
        displayName: displayName,
        email: email,
        phoneNumber: phoneNumber,
        signInMethods: signInMethods,
        emailVerification: emailVerification,
        consent: consent,
        contactEmail: contactEmail,
        contactEmailVerification: contactEmail == null ? null : EmailVerificationStatus.verified,
        createdAt: createdAt,
      );
}

/// Kết quả lưu hoặc gỡ email liên hệ (`account-api.md` §2.14). Token mở lại phiên không nằm ở đây: tầng data giữ,
/// xem `AuthRepository.openContactEmailSession`.
class ContactEmailChange {
  const ContactEmailChange({required this.account, required this.verificationEmailSent});

  final AuthAccount account;

  /// `null`: lần gọi này không cần gửi thư. `false`: email đã lưu, chưa xác nhận gửi được thư.
  final bool? verificationEmailSent;
}

/// Phiên bản điều khoản và đường dẫn công khai từ `GET /api/app/v1/account/legal`.
class LegalInfo {
  const LegalInfo({
    required this.termsVersion,
    required this.termsUrl,
    required this.privacyPolicyUrl,
  });

  final String termsVersion;
  final String termsUrl;
  final String privacyPolicyUrl;
}

/// Kết quả đăng nhập sau khi qua IdP và đối chiếu `GET /api/app/v1/account/me`.
sealed class SignInOutcome {
  const SignInOutcome();
}

final class SignedInAccount extends SignInOutcome {
  const SignedInAccount(this.account);

  final AuthAccount account;
}

/// Đã đăng nhập IdP nhưng backend báo `403 ACCOUNT_NOT_REGISTERED` (chưa đồng ý 18+).
final class NeedsConsent extends SignInOutcome {
  const NeedsConsent({this.email, this.displayName});

  final String? email;
  final String? displayName;
}

/// Người dùng đóng bảng chọn tài khoản Google — không báo lỗi.
final class SignInCancelled extends SignInOutcome {
  const SignInCancelled();
}
