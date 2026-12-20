// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'api_envelope.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ApiErrorEnvelopeDto {

 bool get success; ApiErrorDto get error;
/// Create a copy of ApiErrorEnvelopeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApiErrorEnvelopeDtoCopyWith<ApiErrorEnvelopeDto> get copyWith => _$ApiErrorEnvelopeDtoCopyWithImpl<ApiErrorEnvelopeDto>(this as ApiErrorEnvelopeDto, _$identity);

  /// Serializes this ApiErrorEnvelopeDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ApiErrorEnvelopeDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApiErrorEnvelopeDto&&(identical(other.success, _this.success) || other.success == _this.success)&&(identical(other.error, _this.error) || other.error == _this.error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ApiErrorEnvelopeDto;
  return Object.hash(runtimeType,_this.success,_this.error);
}

@override
String toString() {
  final _this = this as ApiErrorEnvelopeDto;
  return 'ApiErrorEnvelopeDto(success: ${_this.success}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $ApiErrorEnvelopeDtoCopyWith<$Res>  {
  factory $ApiErrorEnvelopeDtoCopyWith(ApiErrorEnvelopeDto value, $Res Function(ApiErrorEnvelopeDto) _then) = _$ApiErrorEnvelopeDtoCopyWithImpl;
@useResult
$Res call({
 bool success, ApiErrorDto error
});


$ApiErrorDtoCopyWith<$Res> get error;

}
/// @nodoc
class _$ApiErrorEnvelopeDtoCopyWithImpl<$Res>
    implements $ApiErrorEnvelopeDtoCopyWith<$Res> {
  _$ApiErrorEnvelopeDtoCopyWithImpl(this._self, this._then);

  final ApiErrorEnvelopeDto _self;
  final $Res Function(ApiErrorEnvelopeDto) _then;

/// Create a copy of ApiErrorEnvelopeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? success = null,Object? error = null,}) {
  return _then(ApiErrorEnvelopeDto(
success: null == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiErrorDto,
  ));
}
/// Create a copy of ApiErrorEnvelopeDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ApiErrorDtoCopyWith<$Res> get error {
  
  return $ApiErrorDtoCopyWith<$Res>(_self.error, (value) {
    return _then(_self.copyWith(error: value));
  });
}
}


/// Adds pattern-matching-related methods to [ApiErrorEnvelopeDto].
extension ApiErrorEnvelopeDtoPatterns on ApiErrorEnvelopeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApiErrorEnvelopeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApiErrorEnvelopeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApiErrorEnvelopeDto value)  $default,){
final _that = this;
switch (_that) {
case _ApiErrorEnvelopeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApiErrorEnvelopeDto value)?  $default,){
final _that = this;
switch (_that) {
case _ApiErrorEnvelopeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool success,  ApiErrorDto error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApiErrorEnvelopeDto() when $default != null:
return $default(_that.success,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool success,  ApiErrorDto error)  $default,) {final _that = this;
switch (_that) {
case _ApiErrorEnvelopeDto():
return $default(_that.success,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool success,  ApiErrorDto error)?  $default,) {final _that = this;
switch (_that) {
case _ApiErrorEnvelopeDto() when $default != null:
return $default(_that.success,_that.error);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ApiErrorEnvelopeDto implements ApiErrorEnvelopeDto {
  const _ApiErrorEnvelopeDto({required this.success, required this.error});
  factory _ApiErrorEnvelopeDto.fromJson(Map<String, dynamic> json) => _$ApiErrorEnvelopeDtoFromJson(json);

@override final  bool success;
@override final  ApiErrorDto error;

/// Create a copy of ApiErrorEnvelopeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApiErrorEnvelopeDtoCopyWith<_ApiErrorEnvelopeDto> get copyWith => __$ApiErrorEnvelopeDtoCopyWithImpl<_ApiErrorEnvelopeDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ApiErrorEnvelopeDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApiErrorEnvelopeDto&&(identical(other.success, success) || other.success == success)&&(identical(other.error, error) || other.error == error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,success,error);
}

@override
String toString() {
    return 'ApiErrorEnvelopeDto(success: $success, error: $error)';
}


}

/// @nodoc
abstract mixin class _$ApiErrorEnvelopeDtoCopyWith<$Res> implements $ApiErrorEnvelopeDtoCopyWith<$Res> {
  factory _$ApiErrorEnvelopeDtoCopyWith(_ApiErrorEnvelopeDto value, $Res Function(_ApiErrorEnvelopeDto) _then) = __$ApiErrorEnvelopeDtoCopyWithImpl;
@override @useResult
$Res call({
 bool success, ApiErrorDto error
});


@override $ApiErrorDtoCopyWith<$Res> get error;

}
/// @nodoc
class __$ApiErrorEnvelopeDtoCopyWithImpl<$Res>
    implements _$ApiErrorEnvelopeDtoCopyWith<$Res> {
  __$ApiErrorEnvelopeDtoCopyWithImpl(this._self, this._then);

  final _ApiErrorEnvelopeDto _self;
  final $Res Function(_ApiErrorEnvelopeDto) _then;

/// Create a copy of ApiErrorEnvelopeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? success = null,Object? error = null,}) {
  return _then(_ApiErrorEnvelopeDto(
success: null == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiErrorDto,
  ));
}

/// Create a copy of ApiErrorEnvelopeDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ApiErrorDtoCopyWith<$Res> get error {
  
  return $ApiErrorDtoCopyWith<$Res>(_self.error, (value) {
    return _then(_self.copyWith(error: value));
  });
}
}


/// @nodoc
mixin _$ApiErrorDto {

 String get code;/// Contract bảo luôn có, nhưng app vẫn chịu `null` (BR-02).
 String? get messageVi; String? get messageEn; ErrorDetailsDto? get details;
/// Create a copy of ApiErrorDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApiErrorDtoCopyWith<ApiErrorDto> get copyWith => _$ApiErrorDtoCopyWithImpl<ApiErrorDto>(this as ApiErrorDto, _$identity);

  /// Serializes this ApiErrorDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ApiErrorDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApiErrorDto&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.messageVi, _this.messageVi) || other.messageVi == _this.messageVi)&&(identical(other.messageEn, _this.messageEn) || other.messageEn == _this.messageEn)&&(identical(other.details, _this.details) || other.details == _this.details));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ApiErrorDto;
  return Object.hash(runtimeType,_this.code,_this.messageVi,_this.messageEn,_this.details);
}

@override
String toString() {
  final _this = this as ApiErrorDto;
  return 'ApiErrorDto(code: ${_this.code}, messageVi: ${_this.messageVi}, messageEn: ${_this.messageEn}, details: ${_this.details})';
}


}

/// @nodoc
abstract mixin class $ApiErrorDtoCopyWith<$Res>  {
  factory $ApiErrorDtoCopyWith(ApiErrorDto value, $Res Function(ApiErrorDto) _then) = _$ApiErrorDtoCopyWithImpl;
@useResult
$Res call({
 String code, String? messageVi, String? messageEn, ErrorDetailsDto? details
});


$ErrorDetailsDtoCopyWith<$Res>? get details;

}
/// @nodoc
class _$ApiErrorDtoCopyWithImpl<$Res>
    implements $ApiErrorDtoCopyWith<$Res> {
  _$ApiErrorDtoCopyWithImpl(this._self, this._then);

  final ApiErrorDto _self;
  final $Res Function(ApiErrorDto) _then;

/// Create a copy of ApiErrorDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? messageVi = freezed,Object? messageEn = freezed,Object? details = freezed,}) {
  return _then(ApiErrorDto(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,messageVi: freezed == messageVi ? _self.messageVi : messageVi // ignore: cast_nullable_to_non_nullable
as String?,messageEn: freezed == messageEn ? _self.messageEn : messageEn // ignore: cast_nullable_to_non_nullable
as String?,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as ErrorDetailsDto?,
  ));
}
/// Create a copy of ApiErrorDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ErrorDetailsDtoCopyWith<$Res>? get details {
    if (_self.details == null) {
    return null;
  }

  return $ErrorDetailsDtoCopyWith<$Res>(_self.details!, (value) {
    return _then(_self.copyWith(details: value));
  });
}
}


/// Adds pattern-matching-related methods to [ApiErrorDto].
extension ApiErrorDtoPatterns on ApiErrorDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApiErrorDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApiErrorDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApiErrorDto value)  $default,){
final _that = this;
switch (_that) {
case _ApiErrorDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApiErrorDto value)?  $default,){
final _that = this;
switch (_that) {
case _ApiErrorDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String? messageVi,  String? messageEn,  ErrorDetailsDto? details)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApiErrorDto() when $default != null:
return $default(_that.code,_that.messageVi,_that.messageEn,_that.details);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String? messageVi,  String? messageEn,  ErrorDetailsDto? details)  $default,) {final _that = this;
switch (_that) {
case _ApiErrorDto():
return $default(_that.code,_that.messageVi,_that.messageEn,_that.details);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String? messageVi,  String? messageEn,  ErrorDetailsDto? details)?  $default,) {final _that = this;
switch (_that) {
case _ApiErrorDto() when $default != null:
return $default(_that.code,_that.messageVi,_that.messageEn,_that.details);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ApiErrorDto implements ApiErrorDto {
  const _ApiErrorDto({required this.code, this.messageVi, this.messageEn, this.details});
  factory _ApiErrorDto.fromJson(Map<String, dynamic> json) => _$ApiErrorDtoFromJson(json);

@override final  String code;
/// Contract bảo luôn có, nhưng app vẫn chịu `null` (BR-02).
@override final  String? messageVi;
@override final  String? messageEn;
@override final  ErrorDetailsDto? details;

/// Create a copy of ApiErrorDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApiErrorDtoCopyWith<_ApiErrorDto> get copyWith => __$ApiErrorDtoCopyWithImpl<_ApiErrorDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ApiErrorDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApiErrorDto&&(identical(other.code, code) || other.code == code)&&(identical(other.messageVi, messageVi) || other.messageVi == messageVi)&&(identical(other.messageEn, messageEn) || other.messageEn == messageEn)&&(identical(other.details, details) || other.details == details));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,code,messageVi,messageEn,details);
}

@override
String toString() {
    return 'ApiErrorDto(code: $code, messageVi: $messageVi, messageEn: $messageEn, details: $details)';
}


}

/// @nodoc
abstract mixin class _$ApiErrorDtoCopyWith<$Res> implements $ApiErrorDtoCopyWith<$Res> {
  factory _$ApiErrorDtoCopyWith(_ApiErrorDto value, $Res Function(_ApiErrorDto) _then) = __$ApiErrorDtoCopyWithImpl;
@override @useResult
$Res call({
 String code, String? messageVi, String? messageEn, ErrorDetailsDto? details
});


@override $ErrorDetailsDtoCopyWith<$Res>? get details;

}
/// @nodoc
class __$ApiErrorDtoCopyWithImpl<$Res>
    implements _$ApiErrorDtoCopyWith<$Res> {
  __$ApiErrorDtoCopyWithImpl(this._self, this._then);

  final _ApiErrorDto _self;
  final $Res Function(_ApiErrorDto) _then;

/// Create a copy of ApiErrorDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? messageVi = freezed,Object? messageEn = freezed,Object? details = freezed,}) {
  return _then(_ApiErrorDto(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,messageVi: freezed == messageVi ? _self.messageVi : messageVi // ignore: cast_nullable_to_non_nullable
as String?,messageEn: freezed == messageEn ? _self.messageEn : messageEn // ignore: cast_nullable_to_non_nullable
as String?,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as ErrorDetailsDto?,
  ));
}

/// Create a copy of ApiErrorDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ErrorDetailsDtoCopyWith<$Res>? get details {
    if (_self.details == null) {
    return null;
  }

  return $ErrorDetailsDtoCopyWith<$Res>(_self.details!, (value) {
    return _then(_self.copyWith(details: value));
  });
}
}


/// @nodoc
mixin _$ErrorDetailsDto {

 String? get correlationId;/// Lý do phụ cho một số mã lỗi (vd `ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE`: `not_found` | `google_only` | `email_unverified`).
 String? get reason;/// Mảng có thể vắng.
 List<FieldErrorDto>? get fieldErrors;
/// Create a copy of ErrorDetailsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ErrorDetailsDtoCopyWith<ErrorDetailsDto> get copyWith => _$ErrorDetailsDtoCopyWithImpl<ErrorDetailsDto>(this as ErrorDetailsDto, _$identity);

  /// Serializes this ErrorDetailsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ErrorDetailsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ErrorDetailsDto&&(identical(other.correlationId, _this.correlationId) || other.correlationId == _this.correlationId)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&const DeepCollectionEquality().equals(other.fieldErrors, _this.fieldErrors));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ErrorDetailsDto;
  return Object.hash(runtimeType,_this.correlationId,_this.reason,const DeepCollectionEquality().hash(_this.fieldErrors));
}

@override
String toString() {
  final _this = this as ErrorDetailsDto;
  return 'ErrorDetailsDto(correlationId: ${_this.correlationId}, reason: ${_this.reason}, fieldErrors: ${_this.fieldErrors})';
}


}

/// @nodoc
abstract mixin class $ErrorDetailsDtoCopyWith<$Res>  {
  factory $ErrorDetailsDtoCopyWith(ErrorDetailsDto value, $Res Function(ErrorDetailsDto) _then) = _$ErrorDetailsDtoCopyWithImpl;
@useResult
$Res call({
 String? correlationId, String? reason, List<FieldErrorDto>? fieldErrors
});




}
/// @nodoc
class _$ErrorDetailsDtoCopyWithImpl<$Res>
    implements $ErrorDetailsDtoCopyWith<$Res> {
  _$ErrorDetailsDtoCopyWithImpl(this._self, this._then);

  final ErrorDetailsDto _self;
  final $Res Function(ErrorDetailsDto) _then;

/// Create a copy of ErrorDetailsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? correlationId = freezed,Object? reason = freezed,Object? fieldErrors = freezed,}) {
  return _then(ErrorDetailsDto(
correlationId: freezed == correlationId ? _self.correlationId : correlationId // ignore: cast_nullable_to_non_nullable
as String?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,fieldErrors: freezed == fieldErrors ? _self.fieldErrors : fieldErrors // ignore: cast_nullable_to_non_nullable
as List<FieldErrorDto>?,
  ));
}

}


/// Adds pattern-matching-related methods to [ErrorDetailsDto].
extension ErrorDetailsDtoPatterns on ErrorDetailsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ErrorDetailsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ErrorDetailsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ErrorDetailsDto value)  $default,){
final _that = this;
switch (_that) {
case _ErrorDetailsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ErrorDetailsDto value)?  $default,){
final _that = this;
switch (_that) {
case _ErrorDetailsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? correlationId,  String? reason,  List<FieldErrorDto>? fieldErrors)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ErrorDetailsDto() when $default != null:
return $default(_that.correlationId,_that.reason,_that.fieldErrors);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? correlationId,  String? reason,  List<FieldErrorDto>? fieldErrors)  $default,) {final _that = this;
switch (_that) {
case _ErrorDetailsDto():
return $default(_that.correlationId,_that.reason,_that.fieldErrors);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? correlationId,  String? reason,  List<FieldErrorDto>? fieldErrors)?  $default,) {final _that = this;
switch (_that) {
case _ErrorDetailsDto() when $default != null:
return $default(_that.correlationId,_that.reason,_that.fieldErrors);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ErrorDetailsDto implements ErrorDetailsDto {
  const _ErrorDetailsDto({this.correlationId, this.reason,  List<FieldErrorDto>? fieldErrors}): _fieldErrors = fieldErrors;
  factory _ErrorDetailsDto.fromJson(Map<String, dynamic> json) => _$ErrorDetailsDtoFromJson(json);

@override final  String? correlationId;
/// Lý do phụ cho một số mã lỗi (vd `ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE`: `not_found` | `google_only` | `email_unverified`).
@override final  String? reason;
/// Mảng có thể vắng.
 final  List<FieldErrorDto>? _fieldErrors;
/// Mảng có thể vắng.
@override List<FieldErrorDto>? get fieldErrors {
  final value = _fieldErrors;
  if (value == null) return null;
  if (_fieldErrors is EqualUnmodifiableListView) return _fieldErrors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of ErrorDetailsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ErrorDetailsDtoCopyWith<_ErrorDetailsDto> get copyWith => __$ErrorDetailsDtoCopyWithImpl<_ErrorDetailsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ErrorDetailsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ErrorDetailsDto&&(identical(other.correlationId, correlationId) || other.correlationId == correlationId)&&(identical(other.reason, reason) || other.reason == reason)&&const DeepCollectionEquality().equals(other.fieldErrors, _fieldErrors));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,correlationId,reason,const DeepCollectionEquality().hash(_fieldErrors));
}

@override
String toString() {
    return 'ErrorDetailsDto(correlationId: $correlationId, reason: $reason, fieldErrors: $fieldErrors)';
}


}

/// @nodoc
abstract mixin class _$ErrorDetailsDtoCopyWith<$Res> implements $ErrorDetailsDtoCopyWith<$Res> {
  factory _$ErrorDetailsDtoCopyWith(_ErrorDetailsDto value, $Res Function(_ErrorDetailsDto) _then) = __$ErrorDetailsDtoCopyWithImpl;
@override @useResult
$Res call({
 String? correlationId, String? reason, List<FieldErrorDto>? fieldErrors
});




}
/// @nodoc
class __$ErrorDetailsDtoCopyWithImpl<$Res>
    implements _$ErrorDetailsDtoCopyWith<$Res> {
  __$ErrorDetailsDtoCopyWithImpl(this._self, this._then);

  final _ErrorDetailsDto _self;
  final $Res Function(_ErrorDetailsDto) _then;

/// Create a copy of ErrorDetailsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? correlationId = freezed,Object? reason = freezed,Object? fieldErrors = freezed,}) {
  return _then(_ErrorDetailsDto(
correlationId: freezed == correlationId ? _self.correlationId : correlationId // ignore: cast_nullable_to_non_nullable
as String?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,fieldErrors: freezed == fieldErrors ? _self._fieldErrors : fieldErrors // ignore: cast_nullable_to_non_nullable
as List<FieldErrorDto>?,
  ));
}


}


/// @nodoc
mixin _$FieldErrorDto {

/// Đường dẫn JSON của request, vd `email`, `interests[2]`.
 String get field; String get code; String get messageVi;
/// Create a copy of FieldErrorDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FieldErrorDtoCopyWith<FieldErrorDto> get copyWith => _$FieldErrorDtoCopyWithImpl<FieldErrorDto>(this as FieldErrorDto, _$identity);

  /// Serializes this FieldErrorDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FieldErrorDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FieldErrorDto&&(identical(other.field, _this.field) || other.field == _this.field)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.messageVi, _this.messageVi) || other.messageVi == _this.messageVi));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FieldErrorDto;
  return Object.hash(runtimeType,_this.field,_this.code,_this.messageVi);
}

@override
String toString() {
  final _this = this as FieldErrorDto;
  return 'FieldErrorDto(field: ${_this.field}, code: ${_this.code}, messageVi: ${_this.messageVi})';
}


}

/// @nodoc
abstract mixin class $FieldErrorDtoCopyWith<$Res>  {
  factory $FieldErrorDtoCopyWith(FieldErrorDto value, $Res Function(FieldErrorDto) _then) = _$FieldErrorDtoCopyWithImpl;
@useResult
$Res call({
 String field, String code, String messageVi
});




}
/// @nodoc
class _$FieldErrorDtoCopyWithImpl<$Res>
    implements $FieldErrorDtoCopyWith<$Res> {
  _$FieldErrorDtoCopyWithImpl(this._self, this._then);

  final FieldErrorDto _self;
  final $Res Function(FieldErrorDto) _then;

/// Create a copy of FieldErrorDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? field = null,Object? code = null,Object? messageVi = null,}) {
  return _then(FieldErrorDto(
field: null == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,messageVi: null == messageVi ? _self.messageVi : messageVi // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FieldErrorDto].
extension FieldErrorDtoPatterns on FieldErrorDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FieldErrorDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FieldErrorDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FieldErrorDto value)  $default,){
final _that = this;
switch (_that) {
case _FieldErrorDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FieldErrorDto value)?  $default,){
final _that = this;
switch (_that) {
case _FieldErrorDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String field,  String code,  String messageVi)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FieldErrorDto() when $default != null:
return $default(_that.field,_that.code,_that.messageVi);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String field,  String code,  String messageVi)  $default,) {final _that = this;
switch (_that) {
case _FieldErrorDto():
return $default(_that.field,_that.code,_that.messageVi);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String field,  String code,  String messageVi)?  $default,) {final _that = this;
switch (_that) {
case _FieldErrorDto() when $default != null:
return $default(_that.field,_that.code,_that.messageVi);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FieldErrorDto implements FieldErrorDto {
  const _FieldErrorDto({required this.field, required this.code, required this.messageVi});
  factory _FieldErrorDto.fromJson(Map<String, dynamic> json) => _$FieldErrorDtoFromJson(json);

/// Đường dẫn JSON của request, vd `email`, `interests[2]`.
@override final  String field;
@override final  String code;
@override final  String messageVi;

/// Create a copy of FieldErrorDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FieldErrorDtoCopyWith<_FieldErrorDto> get copyWith => __$FieldErrorDtoCopyWithImpl<_FieldErrorDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FieldErrorDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FieldErrorDto&&(identical(other.field, field) || other.field == field)&&(identical(other.code, code) || other.code == code)&&(identical(other.messageVi, messageVi) || other.messageVi == messageVi));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,field,code,messageVi);
}

@override
String toString() {
    return 'FieldErrorDto(field: $field, code: $code, messageVi: $messageVi)';
}


}

/// @nodoc
abstract mixin class _$FieldErrorDtoCopyWith<$Res> implements $FieldErrorDtoCopyWith<$Res> {
  factory _$FieldErrorDtoCopyWith(_FieldErrorDto value, $Res Function(_FieldErrorDto) _then) = __$FieldErrorDtoCopyWithImpl;
@override @useResult
$Res call({
 String field, String code, String messageVi
});




}
/// @nodoc
class __$FieldErrorDtoCopyWithImpl<$Res>
    implements _$FieldErrorDtoCopyWith<$Res> {
  __$FieldErrorDtoCopyWithImpl(this._self, this._then);

  final _FieldErrorDto _self;
  final $Res Function(_FieldErrorDto) _then;

/// Create a copy of FieldErrorDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? field = null,Object? code = null,Object? messageVi = null,}) {
  return _then(_FieldErrorDto(
field: null == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,messageVi: null == messageVi ? _self.messageVi : messageVi // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
