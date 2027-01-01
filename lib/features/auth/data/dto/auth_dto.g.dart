// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LegalDto _$LegalDtoFromJson(Map<String, dynamic> json) => _LegalDto(
  termsVersion: json['termsVersion'] as String,
  termsUrl: json['termsUrl'] as String,
  privacyPolicyUrl: json['privacyPolicyUrl'] as String,
);

Map<String, dynamic> _$LegalDtoToJson(_LegalDto instance) => <String, dynamic>{
  'termsVersion': instance.termsVersion,
  'termsUrl': instance.termsUrl,
  'privacyPolicyUrl': instance.privacyPolicyUrl,
};

_AuthConsentDto _$AuthConsentDtoFromJson(Map<String, dynamic> json) =>
    _AuthConsentDto(
      termsVersion: json['termsVersion'] as String,
      acceptedAt: json['acceptedAt'] as String,
    );

Map<String, dynamic> _$AuthConsentDtoToJson(_AuthConsentDto instance) =>
    <String, dynamic>{
      'termsVersion': instance.termsVersion,
      'acceptedAt': instance.acceptedAt,
    };

_AccountDto _$AccountDtoFromJson(Map<String, dynamic> json) => _AccountDto(
  id: json['id'] as String,
  displayName: json['displayName'] as String?,
  email: json['email'] as String?,
  phoneNumber: json['phoneNumber'] as String?,
  signInMethods: (json['signInMethods'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  emailVerification: json['emailVerification'] as String,
  consent: AuthConsentDto.fromJson(json['consent'] as Map<String, dynamic>),
  contactEmail: json['contactEmail'] as String?,
  contactEmailVerification: json['contactEmailVerification'] as String?,
  createdAt: json['createdAt'] as String,
);

Map<String, dynamic> _$AccountDtoToJson(_AccountDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'displayName': instance.displayName,
      'email': instance.email,
      'phoneNumber': instance.phoneNumber,
      'signInMethods': instance.signInMethods,
      'emailVerification': instance.emailVerification,
      'consent': instance.consent,
      'contactEmail': instance.contactEmail,
      'contactEmailVerification': instance.contactEmailVerification,
      'createdAt': instance.createdAt,
    };

_PhoneSignInDto _$PhoneSignInDtoFromJson(Map<String, dynamic> json) =>
    _PhoneSignInDto(
      customToken: json['customToken'] as String,
      account: AccountDto.fromJson(json['account'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PhoneSignInDtoToJson(_PhoneSignInDto instance) =>
    <String, dynamic>{
      'customToken': instance.customToken,
      'account': instance.account,
    };

_ContactEmailChangeDto _$ContactEmailChangeDtoFromJson(
  Map<String, dynamic> json,
) => _ContactEmailChangeDto(
  customToken: json['customToken'] as String,
  verificationEmailSent: json['verificationEmailSent'] as bool?,
  account: AccountDto.fromJson(json['account'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ContactEmailChangeDtoToJson(
  _ContactEmailChangeDto instance,
) => <String, dynamic>{
  'customToken': instance.customToken,
  'verificationEmailSent': instance.verificationEmailSent,
  'account': instance.account,
};

_EmailVerificationSentDto _$EmailVerificationSentDtoFromJson(
  Map<String, dynamic> json,
) => _EmailVerificationSentDto(sentAt: json['sentAt'] as String);

Map<String, dynamic> _$EmailVerificationSentDtoToJson(
  _EmailVerificationSentDto instance,
) => <String, dynamic>{'sentAt': instance.sentAt};

_PasswordResetAcceptedDto _$PasswordResetAcceptedDtoFromJson(
  Map<String, dynamic> json,
) => _PasswordResetAcceptedDto(accepted: json['accepted'] as bool);

Map<String, dynamic> _$PasswordResetAcceptedDtoToJson(
  _PasswordResetAcceptedDto instance,
) => <String, dynamic>{'accepted': instance.accepted};

_SignOutDto _$SignOutDtoFromJson(Map<String, dynamic> json) =>
    _SignOutDto(signedOutAt: json['signedOutAt'] as String);

Map<String, dynamic> _$SignOutDtoToJson(_SignOutDto instance) =>
    <String, dynamic>{'signedOutAt': instance.signedOutAt};

_AccountDeletedDto _$AccountDeletedDtoFromJson(Map<String, dynamic> json) =>
    _AccountDeletedDto(deletedAt: json['deletedAt'] as String);

Map<String, dynamic> _$AccountDeletedDtoToJson(_AccountDeletedDto instance) =>
    <String, dynamic>{'deletedAt': instance.deletedAt};
