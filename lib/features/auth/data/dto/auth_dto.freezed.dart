// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LegalDto {

 String get termsVersion; String get termsUrl; String get privacyPolicyUrl;
/// Create a copy of LegalDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LegalDtoCopyWith<LegalDto> get copyWith => _$LegalDtoCopyWithImpl<LegalDto>(this as LegalDto, _$identity);

  /// Serializes this LegalDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LegalDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LegalDto&&(identical(other.termsVersion, _this.termsVersion) || other.termsVersion == _this.termsVersion)&&(identical(other.termsUrl, _this.termsUrl) || other.termsUrl == _this.termsUrl)&&(identical(other.privacyPolicyUrl, _this.privacyPolicyUrl) || other.privacyPolicyUrl == _this.privacyPolicyUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LegalDto;
  return Object.hash(runtimeType,_this.termsVersion,_this.termsUrl,_this.privacyPolicyUrl);
}

@override
String toString() {
  final _this = this as LegalDto;
  return 'LegalDto(termsVersion: ${_this.termsVersion}, termsUrl: ${_this.termsUrl}, privacyPolicyUrl: ${_this.privacyPolicyUrl})';
}


}

/// @nodoc
abstract mixin class $LegalDtoCopyWith<$Res>  {
  factory $LegalDtoCopyWith(LegalDto value, $Res Function(LegalDto) _then) = _$LegalDtoCopyWithImpl;
@useResult
$Res call({
 String termsVersion, String termsUrl, String privacyPolicyUrl
});




}
/// @nodoc
class _$LegalDtoCopyWithImpl<$Res>
    implements $LegalDtoCopyWith<$Res> {
  _$LegalDtoCopyWithImpl(this._self, this._then);

  final LegalDto _self;
  final $Res Function(LegalDto) _then;

/// Create a copy of LegalDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? termsVersion = null,Object? termsUrl = null,Object? privacyPolicyUrl = null,}) {
  return _then(LegalDto(
termsVersion: null == termsVersion ? _self.termsVersion : termsVersion // ignore: cast_nullable_to_non_nullable
as String,termsUrl: null == termsUrl ? _self.termsUrl : termsUrl // ignore: cast_nullable_to_non_nullable
as String,privacyPolicyUrl: null == privacyPolicyUrl ? _self.privacyPolicyUrl : privacyPolicyUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LegalDto].
extension LegalDtoPatterns on LegalDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LegalDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LegalDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LegalDto value)  $default,){
final _that = this;
switch (_that) {
case _LegalDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LegalDto value)?  $default,){
final _that = this;
switch (_that) {
case _LegalDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String termsVersion,  String termsUrl,  String privacyPolicyUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LegalDto() when $default != null:
return $default(_that.termsVersion,_that.termsUrl,_that.privacyPolicyUrl);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String termsVersion,  String termsUrl,  String privacyPolicyUrl)  $default,) {final _that = this;
switch (_that) {
case _LegalDto():
return $default(_that.termsVersion,_that.termsUrl,_that.privacyPolicyUrl);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String termsVersion,  String termsUrl,  String privacyPolicyUrl)?  $default,) {final _that = this;
switch (_that) {
case _LegalDto() when $default != null:
return $default(_that.termsVersion,_that.termsUrl,_that.privacyPolicyUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LegalDto implements LegalDto {
  const _LegalDto({required this.termsVersion, required this.termsUrl, required this.privacyPolicyUrl});
  factory _LegalDto.fromJson(Map<String, dynamic> json) => _$LegalDtoFromJson(json);

@override final  String termsVersion;
@override final  String termsUrl;
@override final  String privacyPolicyUrl;

/// Create a copy of LegalDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LegalDtoCopyWith<_LegalDto> get copyWith => __$LegalDtoCopyWithImpl<_LegalDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LegalDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LegalDto&&(identical(other.termsVersion, termsVersion) || other.termsVersion == termsVersion)&&(identical(other.termsUrl, termsUrl) || other.termsUrl == termsUrl)&&(identical(other.privacyPolicyUrl, privacyPolicyUrl) || other.privacyPolicyUrl == privacyPolicyUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,termsVersion,termsUrl,privacyPolicyUrl);
}

@override
String toString() {
    return 'LegalDto(termsVersion: $termsVersion, termsUrl: $termsUrl, privacyPolicyUrl: $privacyPolicyUrl)';
}


}

/// @nodoc
abstract mixin class _$LegalDtoCopyWith<$Res> implements $LegalDtoCopyWith<$Res> {
  factory _$LegalDtoCopyWith(_LegalDto value, $Res Function(_LegalDto) _then) = __$LegalDtoCopyWithImpl;
@override @useResult
$Res call({
 String termsVersion, String termsUrl, String privacyPolicyUrl
});




}
/// @nodoc
class __$LegalDtoCopyWithImpl<$Res>
    implements _$LegalDtoCopyWith<$Res> {
  __$LegalDtoCopyWithImpl(this._self, this._then);

  final _LegalDto _self;
  final $Res Function(_LegalDto) _then;

/// Create a copy of LegalDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? termsVersion = null,Object? termsUrl = null,Object? privacyPolicyUrl = null,}) {
  return _then(_LegalDto(
termsVersion: null == termsVersion ? _self.termsVersion : termsVersion // ignore: cast_nullable_to_non_nullable
as String,termsUrl: null == termsUrl ? _self.termsUrl : termsUrl // ignore: cast_nullable_to_non_nullable
as String,privacyPolicyUrl: null == privacyPolicyUrl ? _self.privacyPolicyUrl : privacyPolicyUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AuthConsentDto {

 String get termsVersion; String get acceptedAt;
/// Create a copy of AuthConsentDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthConsentDtoCopyWith<AuthConsentDto> get copyWith => _$AuthConsentDtoCopyWithImpl<AuthConsentDto>(this as AuthConsentDto, _$identity);

  /// Serializes this AuthConsentDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AuthConsentDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthConsentDto&&(identical(other.termsVersion, _this.termsVersion) || other.termsVersion == _this.termsVersion)&&(identical(other.acceptedAt, _this.acceptedAt) || other.acceptedAt == _this.acceptedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AuthConsentDto;
  return Object.hash(runtimeType,_this.termsVersion,_this.acceptedAt);
}

@override
String toString() {
  final _this = this as AuthConsentDto;
  return 'AuthConsentDto(termsVersion: ${_this.termsVersion}, acceptedAt: ${_this.acceptedAt})';
}


}

/// @nodoc
abstract mixin class $AuthConsentDtoCopyWith<$Res>  {
  factory $AuthConsentDtoCopyWith(AuthConsentDto value, $Res Function(AuthConsentDto) _then) = _$AuthConsentDtoCopyWithImpl;
@useResult
$Res call({
 String termsVersion, String acceptedAt
});




}
/// @nodoc
class _$AuthConsentDtoCopyWithImpl<$Res>
    implements $AuthConsentDtoCopyWith<$Res> {
  _$AuthConsentDtoCopyWithImpl(this._self, this._then);

  final AuthConsentDto _self;
  final $Res Function(AuthConsentDto) _then;

/// Create a copy of AuthConsentDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? termsVersion = null,Object? acceptedAt = null,}) {
  return _then(AuthConsentDto(
termsVersion: null == termsVersion ? _self.termsVersion : termsVersion // ignore: cast_nullable_to_non_nullable
as String,acceptedAt: null == acceptedAt ? _self.acceptedAt : acceptedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AuthConsentDto].
extension AuthConsentDtoPatterns on AuthConsentDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthConsentDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthConsentDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthConsentDto value)  $default,){
final _that = this;
switch (_that) {
case _AuthConsentDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthConsentDto value)?  $default,){
final _that = this;
switch (_that) {
case _AuthConsentDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String termsVersion,  String acceptedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthConsentDto() when $default != null:
return $default(_that.termsVersion,_that.acceptedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String termsVersion,  String acceptedAt)  $default,) {final _that = this;
switch (_that) {
case _AuthConsentDto():
return $default(_that.termsVersion,_that.acceptedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String termsVersion,  String acceptedAt)?  $default,) {final _that = this;
switch (_that) {
case _AuthConsentDto() when $default != null:
return $default(_that.termsVersion,_that.acceptedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AuthConsentDto implements AuthConsentDto {
  const _AuthConsentDto({required this.termsVersion, required this.acceptedAt});
  factory _AuthConsentDto.fromJson(Map<String, dynamic> json) => _$AuthConsentDtoFromJson(json);

@override final  String termsVersion;
@override final  String acceptedAt;

/// Create a copy of AuthConsentDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthConsentDtoCopyWith<_AuthConsentDto> get copyWith => __$AuthConsentDtoCopyWithImpl<_AuthConsentDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AuthConsentDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthConsentDto&&(identical(other.termsVersion, termsVersion) || other.termsVersion == termsVersion)&&(identical(other.acceptedAt, acceptedAt) || other.acceptedAt == acceptedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,termsVersion,acceptedAt);
}

@override
String toString() {
    return 'AuthConsentDto(termsVersion: $termsVersion, acceptedAt: $acceptedAt)';
}


}

/// @nodoc
abstract mixin class _$AuthConsentDtoCopyWith<$Res> implements $AuthConsentDtoCopyWith<$Res> {
  factory _$AuthConsentDtoCopyWith(_AuthConsentDto value, $Res Function(_AuthConsentDto) _then) = __$AuthConsentDtoCopyWithImpl;
@override @useResult
$Res call({
 String termsVersion, String acceptedAt
});




}
/// @nodoc
class __$AuthConsentDtoCopyWithImpl<$Res>
    implements _$AuthConsentDtoCopyWith<$Res> {
  __$AuthConsentDtoCopyWithImpl(this._self, this._then);

  final _AuthConsentDto _self;
  final $Res Function(_AuthConsentDto) _then;

/// Create a copy of AuthConsentDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? termsVersion = null,Object? acceptedAt = null,}) {
  return _then(_AuthConsentDto(
termsVersion: null == termsVersion ? _self.termsVersion : termsVersion // ignore: cast_nullable_to_non_nullable
as String,acceptedAt: null == acceptedAt ? _self.acceptedAt : acceptedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AccountDto {

 String get id; String? get displayName; String? get email; String? get phoneNumber; List<String> get signInMethods; String get emailVerification; AuthConsentDto get consent; String? get contactEmail; String? get contactEmailVerification; String get createdAt;
/// Create a copy of AccountDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountDtoCopyWith<AccountDto> get copyWith => _$AccountDtoCopyWithImpl<AccountDto>(this as AccountDto, _$identity);

  /// Serializes this AccountDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AccountDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.phoneNumber, _this.phoneNumber) || other.phoneNumber == _this.phoneNumber)&&const DeepCollectionEquality().equals(other.signInMethods, _this.signInMethods)&&(identical(other.emailVerification, _this.emailVerification) || other.emailVerification == _this.emailVerification)&&(identical(other.consent, _this.consent) || other.consent == _this.consent)&&(identical(other.contactEmail, _this.contactEmail) || other.contactEmail == _this.contactEmail)&&(identical(other.contactEmailVerification, _this.contactEmailVerification) || other.contactEmailVerification == _this.contactEmailVerification)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AccountDto;
  return Object.hash(runtimeType,_this.id,_this.displayName,_this.email,_this.phoneNumber,const DeepCollectionEquality().hash(_this.signInMethods),_this.emailVerification,_this.consent,_this.contactEmail,_this.contactEmailVerification,_this.createdAt);
}

@override
String toString() {
  final _this = this as AccountDto;
  return 'AccountDto(id: ${_this.id}, displayName: ${_this.displayName}, email: ${_this.email}, phoneNumber: ${_this.phoneNumber}, signInMethods: ${_this.signInMethods}, emailVerification: ${_this.emailVerification}, consent: ${_this.consent}, contactEmail: ${_this.contactEmail}, contactEmailVerification: ${_this.contactEmailVerification}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $AccountDtoCopyWith<$Res>  {
  factory $AccountDtoCopyWith(AccountDto value, $Res Function(AccountDto) _then) = _$AccountDtoCopyWithImpl;
@useResult
$Res call({
 String id, String? displayName, String? email, String? phoneNumber, List<String> signInMethods, String emailVerification, AuthConsentDto consent, String? contactEmail, String? contactEmailVerification, String createdAt
});


$AuthConsentDtoCopyWith<$Res> get consent;

}
/// @nodoc
class _$AccountDtoCopyWithImpl<$Res>
    implements $AccountDtoCopyWith<$Res> {
  _$AccountDtoCopyWithImpl(this._self, this._then);

  final AccountDto _self;
  final $Res Function(AccountDto) _then;

/// Create a copy of AccountDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? displayName = freezed,Object? email = freezed,Object? phoneNumber = freezed,Object? signInMethods = null,Object? emailVerification = null,Object? consent = null,Object? contactEmail = freezed,Object? contactEmailVerification = freezed,Object? createdAt = null,}) {
  return _then(AccountDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phoneNumber: freezed == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String?,signInMethods: null == signInMethods ? _self.signInMethods : signInMethods // ignore: cast_nullable_to_non_nullable
as List<String>,emailVerification: null == emailVerification ? _self.emailVerification : emailVerification // ignore: cast_nullable_to_non_nullable
as String,consent: null == consent ? _self.consent : consent // ignore: cast_nullable_to_non_nullable
as AuthConsentDto,contactEmail: freezed == contactEmail ? _self.contactEmail : contactEmail // ignore: cast_nullable_to_non_nullable
as String?,contactEmailVerification: freezed == contactEmailVerification ? _self.contactEmailVerification : contactEmailVerification // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of AccountDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthConsentDtoCopyWith<$Res> get consent {
  
  return $AuthConsentDtoCopyWith<$Res>(_self.consent, (value) {
    return _then(_self.copyWith(consent: value));
  });
}
}


/// Adds pattern-matching-related methods to [AccountDto].
extension AccountDtoPatterns on AccountDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccountDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccountDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccountDto value)  $default,){
final _that = this;
switch (_that) {
case _AccountDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccountDto value)?  $default,){
final _that = this;
switch (_that) {
case _AccountDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? displayName,  String? email,  String? phoneNumber,  List<String> signInMethods,  String emailVerification,  AuthConsentDto consent,  String? contactEmail,  String? contactEmailVerification,  String createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccountDto() when $default != null:
return $default(_that.id,_that.displayName,_that.email,_that.phoneNumber,_that.signInMethods,_that.emailVerification,_that.consent,_that.contactEmail,_that.contactEmailVerification,_that.createdAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? displayName,  String? email,  String? phoneNumber,  List<String> signInMethods,  String emailVerification,  AuthConsentDto consent,  String? contactEmail,  String? contactEmailVerification,  String createdAt)  $default,) {final _that = this;
switch (_that) {
case _AccountDto():
return $default(_that.id,_that.displayName,_that.email,_that.phoneNumber,_that.signInMethods,_that.emailVerification,_that.consent,_that.contactEmail,_that.contactEmailVerification,_that.createdAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? displayName,  String? email,  String? phoneNumber,  List<String> signInMethods,  String emailVerification,  AuthConsentDto consent,  String? contactEmail,  String? contactEmailVerification,  String createdAt)?  $default,) {final _that = this;
switch (_that) {
case _AccountDto() when $default != null:
return $default(_that.id,_that.displayName,_that.email,_that.phoneNumber,_that.signInMethods,_that.emailVerification,_that.consent,_that.contactEmail,_that.contactEmailVerification,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AccountDto implements AccountDto {
  const _AccountDto({required this.id, this.displayName, this.email, this.phoneNumber, required  List<String> signInMethods, required this.emailVerification, required this.consent, this.contactEmail, this.contactEmailVerification, required this.createdAt}): _signInMethods = signInMethods;
  factory _AccountDto.fromJson(Map<String, dynamic> json) => _$AccountDtoFromJson(json);

@override final  String id;
@override final  String? displayName;
@override final  String? email;
@override final  String? phoneNumber;
 final  List<String> _signInMethods;
@override List<String> get signInMethods {
  if (_signInMethods is EqualUnmodifiableListView) return _signInMethods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_signInMethods);
}

@override final  String emailVerification;
@override final  AuthConsentDto consent;
@override final  String? contactEmail;
@override final  String? contactEmailVerification;
@override final  String createdAt;

/// Create a copy of AccountDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccountDtoCopyWith<_AccountDto> get copyWith => __$AccountDtoCopyWithImpl<_AccountDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AccountDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccountDto&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phoneNumber, phoneNumber) || other.phoneNumber == phoneNumber)&&const DeepCollectionEquality().equals(other.signInMethods, _signInMethods)&&(identical(other.emailVerification, emailVerification) || other.emailVerification == emailVerification)&&(identical(other.consent, consent) || other.consent == consent)&&(identical(other.contactEmail, contactEmail) || other.contactEmail == contactEmail)&&(identical(other.contactEmailVerification, contactEmailVerification) || other.contactEmailVerification == contactEmailVerification)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,displayName,email,phoneNumber,const DeepCollectionEquality().hash(_signInMethods),emailVerification,consent,contactEmail,contactEmailVerification,createdAt);
}

@override
String toString() {
    return 'AccountDto(id: $id, displayName: $displayName, email: $email, phoneNumber: $phoneNumber, signInMethods: $signInMethods, emailVerification: $emailVerification, consent: $consent, contactEmail: $contactEmail, contactEmailVerification: $contactEmailVerification, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$AccountDtoCopyWith<$Res> implements $AccountDtoCopyWith<$Res> {
  factory _$AccountDtoCopyWith(_AccountDto value, $Res Function(_AccountDto) _then) = __$AccountDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String? displayName, String? email, String? phoneNumber, List<String> signInMethods, String emailVerification, AuthConsentDto consent, String? contactEmail, String? contactEmailVerification, String createdAt
});


@override $AuthConsentDtoCopyWith<$Res> get consent;

}
/// @nodoc
class __$AccountDtoCopyWithImpl<$Res>
    implements _$AccountDtoCopyWith<$Res> {
  __$AccountDtoCopyWithImpl(this._self, this._then);

  final _AccountDto _self;
  final $Res Function(_AccountDto) _then;

/// Create a copy of AccountDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? displayName = freezed,Object? email = freezed,Object? phoneNumber = freezed,Object? signInMethods = null,Object? emailVerification = null,Object? consent = null,Object? contactEmail = freezed,Object? contactEmailVerification = freezed,Object? createdAt = null,}) {
  return _then(_AccountDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phoneNumber: freezed == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String?,signInMethods: null == signInMethods ? _self._signInMethods : signInMethods // ignore: cast_nullable_to_non_nullable
as List<String>,emailVerification: null == emailVerification ? _self.emailVerification : emailVerification // ignore: cast_nullable_to_non_nullable
as String,consent: null == consent ? _self.consent : consent // ignore: cast_nullable_to_non_nullable
as AuthConsentDto,contactEmail: freezed == contactEmail ? _self.contactEmail : contactEmail // ignore: cast_nullable_to_non_nullable
as String?,contactEmailVerification: freezed == contactEmailVerification ? _self.contactEmailVerification : contactEmailVerification // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of AccountDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthConsentDtoCopyWith<$Res> get consent {
  
  return $AuthConsentDtoCopyWith<$Res>(_self.consent, (value) {
    return _then(_self.copyWith(consent: value));
  });
}
}


/// @nodoc
mixin _$PhoneSignInDto {

 String get customToken; AccountDto get account;
/// Create a copy of PhoneSignInDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhoneSignInDtoCopyWith<PhoneSignInDto> get copyWith => _$PhoneSignInDtoCopyWithImpl<PhoneSignInDto>(this as PhoneSignInDto, _$identity);

  /// Serializes this PhoneSignInDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PhoneSignInDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhoneSignInDto&&(identical(other.customToken, _this.customToken) || other.customToken == _this.customToken)&&(identical(other.account, _this.account) || other.account == _this.account));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PhoneSignInDto;
  return Object.hash(runtimeType,_this.customToken,_this.account);
}

@override
String toString() {
  final _this = this as PhoneSignInDto;
  return 'PhoneSignInDto(customToken: ${_this.customToken}, account: ${_this.account})';
}


}

/// @nodoc
abstract mixin class $PhoneSignInDtoCopyWith<$Res>  {
  factory $PhoneSignInDtoCopyWith(PhoneSignInDto value, $Res Function(PhoneSignInDto) _then) = _$PhoneSignInDtoCopyWithImpl;
@useResult
$Res call({
 String customToken, AccountDto account
});


$AccountDtoCopyWith<$Res> get account;

}
/// @nodoc
class _$PhoneSignInDtoCopyWithImpl<$Res>
    implements $PhoneSignInDtoCopyWith<$Res> {
  _$PhoneSignInDtoCopyWithImpl(this._self, this._then);

  final PhoneSignInDto _self;
  final $Res Function(PhoneSignInDto) _then;

/// Create a copy of PhoneSignInDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? customToken = null,Object? account = null,}) {
  return _then(PhoneSignInDto(
customToken: null == customToken ? _self.customToken : customToken // ignore: cast_nullable_to_non_nullable
as String,account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as AccountDto,
  ));
}
/// Create a copy of PhoneSignInDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountDtoCopyWith<$Res> get account {
  
  return $AccountDtoCopyWith<$Res>(_self.account, (value) {
    return _then(_self.copyWith(account: value));
  });
}
}


/// Adds pattern-matching-related methods to [PhoneSignInDto].
extension PhoneSignInDtoPatterns on PhoneSignInDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PhoneSignInDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PhoneSignInDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PhoneSignInDto value)  $default,){
final _that = this;
switch (_that) {
case _PhoneSignInDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PhoneSignInDto value)?  $default,){
final _that = this;
switch (_that) {
case _PhoneSignInDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String customToken,  AccountDto account)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PhoneSignInDto() when $default != null:
return $default(_that.customToken,_that.account);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String customToken,  AccountDto account)  $default,) {final _that = this;
switch (_that) {
case _PhoneSignInDto():
return $default(_that.customToken,_that.account);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String customToken,  AccountDto account)?  $default,) {final _that = this;
switch (_that) {
case _PhoneSignInDto() when $default != null:
return $default(_that.customToken,_that.account);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PhoneSignInDto implements PhoneSignInDto {
  const _PhoneSignInDto({required this.customToken, required this.account});
  factory _PhoneSignInDto.fromJson(Map<String, dynamic> json) => _$PhoneSignInDtoFromJson(json);

@override final  String customToken;
@override final  AccountDto account;

/// Create a copy of PhoneSignInDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhoneSignInDtoCopyWith<_PhoneSignInDto> get copyWith => __$PhoneSignInDtoCopyWithImpl<_PhoneSignInDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PhoneSignInDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhoneSignInDto&&(identical(other.customToken, customToken) || other.customToken == customToken)&&(identical(other.account, account) || other.account == account));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,customToken,account);
}

@override
String toString() {
    return 'PhoneSignInDto(customToken: $customToken, account: $account)';
}


}

/// @nodoc
abstract mixin class _$PhoneSignInDtoCopyWith<$Res> implements $PhoneSignInDtoCopyWith<$Res> {
  factory _$PhoneSignInDtoCopyWith(_PhoneSignInDto value, $Res Function(_PhoneSignInDto) _then) = __$PhoneSignInDtoCopyWithImpl;
@override @useResult
$Res call({
 String customToken, AccountDto account
});


@override $AccountDtoCopyWith<$Res> get account;

}
/// @nodoc
class __$PhoneSignInDtoCopyWithImpl<$Res>
    implements _$PhoneSignInDtoCopyWith<$Res> {
  __$PhoneSignInDtoCopyWithImpl(this._self, this._then);

  final _PhoneSignInDto _self;
  final $Res Function(_PhoneSignInDto) _then;

/// Create a copy of PhoneSignInDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? customToken = null,Object? account = null,}) {
  return _then(_PhoneSignInDto(
customToken: null == customToken ? _self.customToken : customToken // ignore: cast_nullable_to_non_nullable
as String,account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as AccountDto,
  ));
}

/// Create a copy of PhoneSignInDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountDtoCopyWith<$Res> get account {
  
  return $AccountDtoCopyWith<$Res>(_self.account, (value) {
    return _then(_self.copyWith(account: value));
  });
}
}


/// @nodoc
mixin _$ContactEmailChangeDto {

 String get customToken; bool? get verificationEmailSent; AccountDto get account;
/// Create a copy of ContactEmailChangeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactEmailChangeDtoCopyWith<ContactEmailChangeDto> get copyWith => _$ContactEmailChangeDtoCopyWithImpl<ContactEmailChangeDto>(this as ContactEmailChangeDto, _$identity);

  /// Serializes this ContactEmailChangeDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ContactEmailChangeDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContactEmailChangeDto&&(identical(other.customToken, _this.customToken) || other.customToken == _this.customToken)&&(identical(other.verificationEmailSent, _this.verificationEmailSent) || other.verificationEmailSent == _this.verificationEmailSent)&&(identical(other.account, _this.account) || other.account == _this.account));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ContactEmailChangeDto;
  return Object.hash(runtimeType,_this.customToken,_this.verificationEmailSent,_this.account);
}

@override
String toString() {
  final _this = this as ContactEmailChangeDto;
  return 'ContactEmailChangeDto(customToken: ${_this.customToken}, verificationEmailSent: ${_this.verificationEmailSent}, account: ${_this.account})';
}


}

/// @nodoc
abstract mixin class $ContactEmailChangeDtoCopyWith<$Res>  {
  factory $ContactEmailChangeDtoCopyWith(ContactEmailChangeDto value, $Res Function(ContactEmailChangeDto) _then) = _$ContactEmailChangeDtoCopyWithImpl;
@useResult
$Res call({
 String customToken, bool? verificationEmailSent, AccountDto account
});


$AccountDtoCopyWith<$Res> get account;

}
/// @nodoc
class _$ContactEmailChangeDtoCopyWithImpl<$Res>
    implements $ContactEmailChangeDtoCopyWith<$Res> {
  _$ContactEmailChangeDtoCopyWithImpl(this._self, this._then);

  final ContactEmailChangeDto _self;
  final $Res Function(ContactEmailChangeDto) _then;

/// Create a copy of ContactEmailChangeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? customToken = null,Object? verificationEmailSent = freezed,Object? account = null,}) {
  return _then(ContactEmailChangeDto(
customToken: null == customToken ? _self.customToken : customToken // ignore: cast_nullable_to_non_nullable
as String,verificationEmailSent: freezed == verificationEmailSent ? _self.verificationEmailSent : verificationEmailSent // ignore: cast_nullable_to_non_nullable
as bool?,account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as AccountDto,
  ));
}
/// Create a copy of ContactEmailChangeDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountDtoCopyWith<$Res> get account {
  
  return $AccountDtoCopyWith<$Res>(_self.account, (value) {
    return _then(_self.copyWith(account: value));
  });
}
}


/// Adds pattern-matching-related methods to [ContactEmailChangeDto].
extension ContactEmailChangeDtoPatterns on ContactEmailChangeDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContactEmailChangeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContactEmailChangeDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContactEmailChangeDto value)  $default,){
final _that = this;
switch (_that) {
case _ContactEmailChangeDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContactEmailChangeDto value)?  $default,){
final _that = this;
switch (_that) {
case _ContactEmailChangeDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String customToken,  bool? verificationEmailSent,  AccountDto account)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContactEmailChangeDto() when $default != null:
return $default(_that.customToken,_that.verificationEmailSent,_that.account);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String customToken,  bool? verificationEmailSent,  AccountDto account)  $default,) {final _that = this;
switch (_that) {
case _ContactEmailChangeDto():
return $default(_that.customToken,_that.verificationEmailSent,_that.account);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String customToken,  bool? verificationEmailSent,  AccountDto account)?  $default,) {final _that = this;
switch (_that) {
case _ContactEmailChangeDto() when $default != null:
return $default(_that.customToken,_that.verificationEmailSent,_that.account);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ContactEmailChangeDto implements ContactEmailChangeDto {
  const _ContactEmailChangeDto({required this.customToken, this.verificationEmailSent, required this.account});
  factory _ContactEmailChangeDto.fromJson(Map<String, dynamic> json) => _$ContactEmailChangeDtoFromJson(json);

@override final  String customToken;
@override final  bool? verificationEmailSent;
@override final  AccountDto account;

/// Create a copy of ContactEmailChangeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactEmailChangeDtoCopyWith<_ContactEmailChangeDto> get copyWith => __$ContactEmailChangeDtoCopyWithImpl<_ContactEmailChangeDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContactEmailChangeDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactEmailChangeDto&&(identical(other.customToken, customToken) || other.customToken == customToken)&&(identical(other.verificationEmailSent, verificationEmailSent) || other.verificationEmailSent == verificationEmailSent)&&(identical(other.account, account) || other.account == account));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,customToken,verificationEmailSent,account);
}

@override
String toString() {
    return 'ContactEmailChangeDto(customToken: $customToken, verificationEmailSent: $verificationEmailSent, account: $account)';
}


}

/// @nodoc
abstract mixin class _$ContactEmailChangeDtoCopyWith<$Res> implements $ContactEmailChangeDtoCopyWith<$Res> {
  factory _$ContactEmailChangeDtoCopyWith(_ContactEmailChangeDto value, $Res Function(_ContactEmailChangeDto) _then) = __$ContactEmailChangeDtoCopyWithImpl;
@override @useResult
$Res call({
 String customToken, bool? verificationEmailSent, AccountDto account
});


@override $AccountDtoCopyWith<$Res> get account;

}
/// @nodoc
class __$ContactEmailChangeDtoCopyWithImpl<$Res>
    implements _$ContactEmailChangeDtoCopyWith<$Res> {
  __$ContactEmailChangeDtoCopyWithImpl(this._self, this._then);

  final _ContactEmailChangeDto _self;
  final $Res Function(_ContactEmailChangeDto) _then;

/// Create a copy of ContactEmailChangeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? customToken = null,Object? verificationEmailSent = freezed,Object? account = null,}) {
  return _then(_ContactEmailChangeDto(
customToken: null == customToken ? _self.customToken : customToken // ignore: cast_nullable_to_non_nullable
as String,verificationEmailSent: freezed == verificationEmailSent ? _self.verificationEmailSent : verificationEmailSent // ignore: cast_nullable_to_non_nullable
as bool?,account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as AccountDto,
  ));
}

/// Create a copy of ContactEmailChangeDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountDtoCopyWith<$Res> get account {
  
  return $AccountDtoCopyWith<$Res>(_self.account, (value) {
    return _then(_self.copyWith(account: value));
  });
}
}


/// @nodoc
mixin _$EmailVerificationSentDto {

 String get sentAt;
/// Create a copy of EmailVerificationSentDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EmailVerificationSentDtoCopyWith<EmailVerificationSentDto> get copyWith => _$EmailVerificationSentDtoCopyWithImpl<EmailVerificationSentDto>(this as EmailVerificationSentDto, _$identity);

  /// Serializes this EmailVerificationSentDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EmailVerificationSentDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EmailVerificationSentDto&&(identical(other.sentAt, _this.sentAt) || other.sentAt == _this.sentAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EmailVerificationSentDto;
  return Object.hash(runtimeType,_this.sentAt);
}

@override
String toString() {
  final _this = this as EmailVerificationSentDto;
  return 'EmailVerificationSentDto(sentAt: ${_this.sentAt})';
}


}

/// @nodoc
abstract mixin class $EmailVerificationSentDtoCopyWith<$Res>  {
  factory $EmailVerificationSentDtoCopyWith(EmailVerificationSentDto value, $Res Function(EmailVerificationSentDto) _then) = _$EmailVerificationSentDtoCopyWithImpl;
@useResult
$Res call({
 String sentAt
});




}
/// @nodoc
class _$EmailVerificationSentDtoCopyWithImpl<$Res>
    implements $EmailVerificationSentDtoCopyWith<$Res> {
  _$EmailVerificationSentDtoCopyWithImpl(this._self, this._then);

  final EmailVerificationSentDto _self;
  final $Res Function(EmailVerificationSentDto) _then;

/// Create a copy of EmailVerificationSentDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sentAt = null,}) {
  return _then(EmailVerificationSentDto(
sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [EmailVerificationSentDto].
extension EmailVerificationSentDtoPatterns on EmailVerificationSentDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EmailVerificationSentDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EmailVerificationSentDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EmailVerificationSentDto value)  $default,){
final _that = this;
switch (_that) {
case _EmailVerificationSentDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EmailVerificationSentDto value)?  $default,){
final _that = this;
switch (_that) {
case _EmailVerificationSentDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sentAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EmailVerificationSentDto() when $default != null:
return $default(_that.sentAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sentAt)  $default,) {final _that = this;
switch (_that) {
case _EmailVerificationSentDto():
return $default(_that.sentAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sentAt)?  $default,) {final _that = this;
switch (_that) {
case _EmailVerificationSentDto() when $default != null:
return $default(_that.sentAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EmailVerificationSentDto implements EmailVerificationSentDto {
  const _EmailVerificationSentDto({required this.sentAt});
  factory _EmailVerificationSentDto.fromJson(Map<String, dynamic> json) => _$EmailVerificationSentDtoFromJson(json);

@override final  String sentAt;

/// Create a copy of EmailVerificationSentDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EmailVerificationSentDtoCopyWith<_EmailVerificationSentDto> get copyWith => __$EmailVerificationSentDtoCopyWithImpl<_EmailVerificationSentDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EmailVerificationSentDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EmailVerificationSentDto&&(identical(other.sentAt, sentAt) || other.sentAt == sentAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,sentAt);
}

@override
String toString() {
    return 'EmailVerificationSentDto(sentAt: $sentAt)';
}


}

/// @nodoc
abstract mixin class _$EmailVerificationSentDtoCopyWith<$Res> implements $EmailVerificationSentDtoCopyWith<$Res> {
  factory _$EmailVerificationSentDtoCopyWith(_EmailVerificationSentDto value, $Res Function(_EmailVerificationSentDto) _then) = __$EmailVerificationSentDtoCopyWithImpl;
@override @useResult
$Res call({
 String sentAt
});




}
/// @nodoc
class __$EmailVerificationSentDtoCopyWithImpl<$Res>
    implements _$EmailVerificationSentDtoCopyWith<$Res> {
  __$EmailVerificationSentDtoCopyWithImpl(this._self, this._then);

  final _EmailVerificationSentDto _self;
  final $Res Function(_EmailVerificationSentDto) _then;

/// Create a copy of EmailVerificationSentDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sentAt = null,}) {
  return _then(_EmailVerificationSentDto(
sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PasswordResetAcceptedDto {

 bool get accepted;
/// Create a copy of PasswordResetAcceptedDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PasswordResetAcceptedDtoCopyWith<PasswordResetAcceptedDto> get copyWith => _$PasswordResetAcceptedDtoCopyWithImpl<PasswordResetAcceptedDto>(this as PasswordResetAcceptedDto, _$identity);

  /// Serializes this PasswordResetAcceptedDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PasswordResetAcceptedDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PasswordResetAcceptedDto&&(identical(other.accepted, _this.accepted) || other.accepted == _this.accepted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PasswordResetAcceptedDto;
  return Object.hash(runtimeType,_this.accepted);
}

@override
String toString() {
  final _this = this as PasswordResetAcceptedDto;
  return 'PasswordResetAcceptedDto(accepted: ${_this.accepted})';
}


}

/// @nodoc
abstract mixin class $PasswordResetAcceptedDtoCopyWith<$Res>  {
  factory $PasswordResetAcceptedDtoCopyWith(PasswordResetAcceptedDto value, $Res Function(PasswordResetAcceptedDto) _then) = _$PasswordResetAcceptedDtoCopyWithImpl;
@useResult
$Res call({
 bool accepted
});




}
/// @nodoc
class _$PasswordResetAcceptedDtoCopyWithImpl<$Res>
    implements $PasswordResetAcceptedDtoCopyWith<$Res> {
  _$PasswordResetAcceptedDtoCopyWithImpl(this._self, this._then);

  final PasswordResetAcceptedDto _self;
  final $Res Function(PasswordResetAcceptedDto) _then;

/// Create a copy of PasswordResetAcceptedDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accepted = null,}) {
  return _then(PasswordResetAcceptedDto(
accepted: null == accepted ? _self.accepted : accepted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PasswordResetAcceptedDto].
extension PasswordResetAcceptedDtoPatterns on PasswordResetAcceptedDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PasswordResetAcceptedDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PasswordResetAcceptedDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PasswordResetAcceptedDto value)  $default,){
final _that = this;
switch (_that) {
case _PasswordResetAcceptedDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PasswordResetAcceptedDto value)?  $default,){
final _that = this;
switch (_that) {
case _PasswordResetAcceptedDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool accepted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PasswordResetAcceptedDto() when $default != null:
return $default(_that.accepted);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool accepted)  $default,) {final _that = this;
switch (_that) {
case _PasswordResetAcceptedDto():
return $default(_that.accepted);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool accepted)?  $default,) {final _that = this;
switch (_that) {
case _PasswordResetAcceptedDto() when $default != null:
return $default(_that.accepted);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PasswordResetAcceptedDto implements PasswordResetAcceptedDto {
  const _PasswordResetAcceptedDto({required this.accepted});
  factory _PasswordResetAcceptedDto.fromJson(Map<String, dynamic> json) => _$PasswordResetAcceptedDtoFromJson(json);

@override final  bool accepted;

/// Create a copy of PasswordResetAcceptedDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PasswordResetAcceptedDtoCopyWith<_PasswordResetAcceptedDto> get copyWith => __$PasswordResetAcceptedDtoCopyWithImpl<_PasswordResetAcceptedDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PasswordResetAcceptedDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PasswordResetAcceptedDto&&(identical(other.accepted, accepted) || other.accepted == accepted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accepted);
}

@override
String toString() {
    return 'PasswordResetAcceptedDto(accepted: $accepted)';
}


}

/// @nodoc
abstract mixin class _$PasswordResetAcceptedDtoCopyWith<$Res> implements $PasswordResetAcceptedDtoCopyWith<$Res> {
  factory _$PasswordResetAcceptedDtoCopyWith(_PasswordResetAcceptedDto value, $Res Function(_PasswordResetAcceptedDto) _then) = __$PasswordResetAcceptedDtoCopyWithImpl;
@override @useResult
$Res call({
 bool accepted
});




}
/// @nodoc
class __$PasswordResetAcceptedDtoCopyWithImpl<$Res>
    implements _$PasswordResetAcceptedDtoCopyWith<$Res> {
  __$PasswordResetAcceptedDtoCopyWithImpl(this._self, this._then);

  final _PasswordResetAcceptedDto _self;
  final $Res Function(_PasswordResetAcceptedDto) _then;

/// Create a copy of PasswordResetAcceptedDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accepted = null,}) {
  return _then(_PasswordResetAcceptedDto(
accepted: null == accepted ? _self.accepted : accepted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$SignOutDto {

 String get signedOutAt;
/// Create a copy of SignOutDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignOutDtoCopyWith<SignOutDto> get copyWith => _$SignOutDtoCopyWithImpl<SignOutDto>(this as SignOutDto, _$identity);

  /// Serializes this SignOutDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SignOutDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SignOutDto&&(identical(other.signedOutAt, _this.signedOutAt) || other.signedOutAt == _this.signedOutAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SignOutDto;
  return Object.hash(runtimeType,_this.signedOutAt);
}

@override
String toString() {
  final _this = this as SignOutDto;
  return 'SignOutDto(signedOutAt: ${_this.signedOutAt})';
}


}

/// @nodoc
abstract mixin class $SignOutDtoCopyWith<$Res>  {
  factory $SignOutDtoCopyWith(SignOutDto value, $Res Function(SignOutDto) _then) = _$SignOutDtoCopyWithImpl;
@useResult
$Res call({
 String signedOutAt
});




}
/// @nodoc
class _$SignOutDtoCopyWithImpl<$Res>
    implements $SignOutDtoCopyWith<$Res> {
  _$SignOutDtoCopyWithImpl(this._self, this._then);

  final SignOutDto _self;
  final $Res Function(SignOutDto) _then;

/// Create a copy of SignOutDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? signedOutAt = null,}) {
  return _then(SignOutDto(
signedOutAt: null == signedOutAt ? _self.signedOutAt : signedOutAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SignOutDto].
extension SignOutDtoPatterns on SignOutDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SignOutDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SignOutDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SignOutDto value)  $default,){
final _that = this;
switch (_that) {
case _SignOutDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SignOutDto value)?  $default,){
final _that = this;
switch (_that) {
case _SignOutDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String signedOutAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SignOutDto() when $default != null:
return $default(_that.signedOutAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String signedOutAt)  $default,) {final _that = this;
switch (_that) {
case _SignOutDto():
return $default(_that.signedOutAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String signedOutAt)?  $default,) {final _that = this;
switch (_that) {
case _SignOutDto() when $default != null:
return $default(_that.signedOutAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SignOutDto implements SignOutDto {
  const _SignOutDto({required this.signedOutAt});
  factory _SignOutDto.fromJson(Map<String, dynamic> json) => _$SignOutDtoFromJson(json);

@override final  String signedOutAt;

/// Create a copy of SignOutDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SignOutDtoCopyWith<_SignOutDto> get copyWith => __$SignOutDtoCopyWithImpl<_SignOutDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SignOutDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SignOutDto&&(identical(other.signedOutAt, signedOutAt) || other.signedOutAt == signedOutAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,signedOutAt);
}

@override
String toString() {
    return 'SignOutDto(signedOutAt: $signedOutAt)';
}


}

/// @nodoc
abstract mixin class _$SignOutDtoCopyWith<$Res> implements $SignOutDtoCopyWith<$Res> {
  factory _$SignOutDtoCopyWith(_SignOutDto value, $Res Function(_SignOutDto) _then) = __$SignOutDtoCopyWithImpl;
@override @useResult
$Res call({
 String signedOutAt
});




}
/// @nodoc
class __$SignOutDtoCopyWithImpl<$Res>
    implements _$SignOutDtoCopyWith<$Res> {
  __$SignOutDtoCopyWithImpl(this._self, this._then);

  final _SignOutDto _self;
  final $Res Function(_SignOutDto) _then;

/// Create a copy of SignOutDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? signedOutAt = null,}) {
  return _then(_SignOutDto(
signedOutAt: null == signedOutAt ? _self.signedOutAt : signedOutAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AccountDeletedDto {

 String get deletedAt;
/// Create a copy of AccountDeletedDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountDeletedDtoCopyWith<AccountDeletedDto> get copyWith => _$AccountDeletedDtoCopyWithImpl<AccountDeletedDto>(this as AccountDeletedDto, _$identity);

  /// Serializes this AccountDeletedDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AccountDeletedDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountDeletedDto&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AccountDeletedDto;
  return Object.hash(runtimeType,_this.deletedAt);
}

@override
String toString() {
  final _this = this as AccountDeletedDto;
  return 'AccountDeletedDto(deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $AccountDeletedDtoCopyWith<$Res>  {
  factory $AccountDeletedDtoCopyWith(AccountDeletedDto value, $Res Function(AccountDeletedDto) _then) = _$AccountDeletedDtoCopyWithImpl;
@useResult
$Res call({
 String deletedAt
});




}
/// @nodoc
class _$AccountDeletedDtoCopyWithImpl<$Res>
    implements $AccountDeletedDtoCopyWith<$Res> {
  _$AccountDeletedDtoCopyWithImpl(this._self, this._then);

  final AccountDeletedDto _self;
  final $Res Function(AccountDeletedDto) _then;

/// Create a copy of AccountDeletedDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? deletedAt = null,}) {
  return _then(AccountDeletedDto(
deletedAt: null == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AccountDeletedDto].
extension AccountDeletedDtoPatterns on AccountDeletedDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccountDeletedDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccountDeletedDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccountDeletedDto value)  $default,){
final _that = this;
switch (_that) {
case _AccountDeletedDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccountDeletedDto value)?  $default,){
final _that = this;
switch (_that) {
case _AccountDeletedDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccountDeletedDto() when $default != null:
return $default(_that.deletedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String deletedAt)  $default,) {final _that = this;
switch (_that) {
case _AccountDeletedDto():
return $default(_that.deletedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _AccountDeletedDto() when $default != null:
return $default(_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AccountDeletedDto implements AccountDeletedDto {
  const _AccountDeletedDto({required this.deletedAt});
  factory _AccountDeletedDto.fromJson(Map<String, dynamic> json) => _$AccountDeletedDtoFromJson(json);

@override final  String deletedAt;

/// Create a copy of AccountDeletedDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccountDeletedDtoCopyWith<_AccountDeletedDto> get copyWith => __$AccountDeletedDtoCopyWithImpl<_AccountDeletedDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AccountDeletedDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccountDeletedDto&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,deletedAt);
}

@override
String toString() {
    return 'AccountDeletedDto(deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$AccountDeletedDtoCopyWith<$Res> implements $AccountDeletedDtoCopyWith<$Res> {
  factory _$AccountDeletedDtoCopyWith(_AccountDeletedDto value, $Res Function(_AccountDeletedDto) _then) = __$AccountDeletedDtoCopyWithImpl;
@override @useResult
$Res call({
 String deletedAt
});




}
/// @nodoc
class __$AccountDeletedDtoCopyWithImpl<$Res>
    implements _$AccountDeletedDtoCopyWith<$Res> {
  __$AccountDeletedDtoCopyWithImpl(this._self, this._then);

  final _AccountDeletedDto _self;
  final $Res Function(_AccountDeletedDto) _then;

/// Create a copy of AccountDeletedDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? deletedAt = null,}) {
  return _then(_AccountDeletedDto(
deletedAt: null == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
