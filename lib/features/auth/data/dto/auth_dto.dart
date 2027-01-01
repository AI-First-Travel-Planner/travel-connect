import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/auth_models.dart';

part 'auth_dto.freezed.dart';
part 'auth_dto.g.dart';

// DTO khớp nguyên trạng `travel-backend` (`account-api.md` v1.2, commit `1f362a7`).
// Field lạ bị `json_serializable` bỏ qua an toàn; enum lạ về `unknown`.

@freezed
abstract class LegalDto with _$LegalDto {
  const factory LegalDto({
    required String termsVersion,
    required String termsUrl,
    required String privacyPolicyUrl,
  }) = _LegalDto;

  factory LegalDto.fromJson(Map<String, dynamic> json) => _$LegalDtoFromJson(json);
}

@freezed
abstract class AuthConsentDto with _$AuthConsentDto {
  const factory AuthConsentDto({
    required String termsVersion,
    required String acceptedAt,
  }) = _AuthConsentDto;

  factory AuthConsentDto.fromJson(Map<String, dynamic> json) => _$AuthConsentDtoFromJson(json);
}

@freezed
abstract class AccountDto with _$AccountDto {
  const factory AccountDto({
    required String id,
    String? displayName,
    String? email,
    String? phoneNumber,
    required List<String> signInMethods,
    required String emailVerification,
    required AuthConsentDto consent,
    String? contactEmail,
    String? contactEmailVerification,
    required String createdAt,
  }) = _AccountDto;

  factory AccountDto.fromJson(Map<String, dynamic> json) => _$AccountDtoFromJson(json);
}

/// Contract gọi là `SignedInAccount` (§2.11, §2.12); app đã có lớp domain khác mang tên đó.
@freezed
abstract class PhoneSignInDto with _$PhoneSignInDto {
  const factory PhoneSignInDto({
    required String customToken,
    required AccountDto account,
  }) = _PhoneSignInDto;

  factory PhoneSignInDto.fromJson(Map<String, dynamic> json) => _$PhoneSignInDtoFromJson(json);
}

/// Phản hồi của `PUT`, `DELETE /account/me/contact-email` (§2.14, từ v1.3).
@freezed
abstract class ContactEmailChangeDto with _$ContactEmailChangeDto {
  const factory ContactEmailChangeDto({
    required String customToken,
    bool? verificationEmailSent,
    required AccountDto account,
  }) = _ContactEmailChangeDto;

  factory ContactEmailChangeDto.fromJson(Map<String, dynamic> json) => _$ContactEmailChangeDtoFromJson(json);
}

@freezed
abstract class EmailVerificationSentDto with _$EmailVerificationSentDto {
  const factory EmailVerificationSentDto({required String sentAt}) = _EmailVerificationSentDto;

  factory EmailVerificationSentDto.fromJson(Map<String, dynamic> json) =>
      _$EmailVerificationSentDtoFromJson(json);
}

@freezed
abstract class PasswordResetAcceptedDto with _$PasswordResetAcceptedDto {
  const factory PasswordResetAcceptedDto({required bool accepted}) = _PasswordResetAcceptedDto;

  factory PasswordResetAcceptedDto.fromJson(Map<String, dynamic> json) =>
      _$PasswordResetAcceptedDtoFromJson(json);
}

@freezed
abstract class SignOutDto with _$SignOutDto {
  const factory SignOutDto({required String signedOutAt}) = _SignOutDto;

  factory SignOutDto.fromJson(Map<String, dynamic> json) => _$SignOutDtoFromJson(json);
}

@freezed
abstract class AccountDeletedDto with _$AccountDeletedDto {
  const factory AccountDeletedDto({required String deletedAt}) = _AccountDeletedDto;

  factory AccountDeletedDto.fromJson(Map<String, dynamic> json) => _$AccountDeletedDtoFromJson(json);
}

extension LegalMapping on LegalDto {
  LegalInfo toDomain() => LegalInfo(
        termsVersion: termsVersion,
        termsUrl: termsUrl,
        privacyPolicyUrl: privacyPolicyUrl,
      );
}

extension AccountMapping on AccountDto {
  AuthAccount toDomain() => AuthAccount(
        id: id,
        displayName: displayName,
        email: email,
        phoneNumber: phoneNumber,
        signInMethods: [for (final raw in signInMethods) _parseSignInMethod(raw)],
        emailVerification: _parseVerification(emailVerification),
        consent: AuthConsent(
          termsVersion: consent.termsVersion,
          acceptedAt: DateTime.parse(consent.acceptedAt).toUtc(),
        ),
        contactEmail: contactEmail,
        contactEmailVerification:
            contactEmailVerification == null ? null : _parseVerification(contactEmailVerification!),
        createdAt: DateTime.parse(createdAt).toUtc(),
      );
}

SignInMethod _parseSignInMethod(String raw) => switch (raw) {
      'email_password' => SignInMethod.emailPassword,
      'google' => SignInMethod.google,
      'phone_password' => SignInMethod.phonePassword,
      _ => SignInMethod.unknown,
    };

EmailVerificationStatus _parseVerification(String raw) => switch (raw) {
      'verified' => EmailVerificationStatus.verified,
      'unverified' => EmailVerificationStatus.unverified,
      'not_required' => EmailVerificationStatus.notRequired,
      _ => EmailVerificationStatus.unknown,
    };
