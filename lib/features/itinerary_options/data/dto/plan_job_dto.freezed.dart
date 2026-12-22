// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'plan_job_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PlanJobFailureDto {

 String get code; String? get messageVi; String? get messageEn;
/// Create a copy of PlanJobFailureDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanJobFailureDtoCopyWith<PlanJobFailureDto> get copyWith => _$PlanJobFailureDtoCopyWithImpl<PlanJobFailureDto>(this as PlanJobFailureDto, _$identity);

  /// Serializes this PlanJobFailureDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlanJobFailureDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanJobFailureDto&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.messageVi, _this.messageVi) || other.messageVi == _this.messageVi)&&(identical(other.messageEn, _this.messageEn) || other.messageEn == _this.messageEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlanJobFailureDto;
  return Object.hash(runtimeType,_this.code,_this.messageVi,_this.messageEn);
}

@override
String toString() {
  final _this = this as PlanJobFailureDto;
  return 'PlanJobFailureDto(code: ${_this.code}, messageVi: ${_this.messageVi}, messageEn: ${_this.messageEn})';
}


}

/// @nodoc
abstract mixin class $PlanJobFailureDtoCopyWith<$Res>  {
  factory $PlanJobFailureDtoCopyWith(PlanJobFailureDto value, $Res Function(PlanJobFailureDto) _then) = _$PlanJobFailureDtoCopyWithImpl;
@useResult
$Res call({
 String code, String? messageVi, String? messageEn
});




}
/// @nodoc
class _$PlanJobFailureDtoCopyWithImpl<$Res>
    implements $PlanJobFailureDtoCopyWith<$Res> {
  _$PlanJobFailureDtoCopyWithImpl(this._self, this._then);

  final PlanJobFailureDto _self;
  final $Res Function(PlanJobFailureDto) _then;

/// Create a copy of PlanJobFailureDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? messageVi = freezed,Object? messageEn = freezed,}) {
  return _then(PlanJobFailureDto(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,messageVi: freezed == messageVi ? _self.messageVi : messageVi // ignore: cast_nullable_to_non_nullable
as String?,messageEn: freezed == messageEn ? _self.messageEn : messageEn // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlanJobFailureDto].
extension PlanJobFailureDtoPatterns on PlanJobFailureDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanJobFailureDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanJobFailureDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanJobFailureDto value)  $default,){
final _that = this;
switch (_that) {
case _PlanJobFailureDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanJobFailureDto value)?  $default,){
final _that = this;
switch (_that) {
case _PlanJobFailureDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String? messageVi,  String? messageEn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanJobFailureDto() when $default != null:
return $default(_that.code,_that.messageVi,_that.messageEn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String? messageVi,  String? messageEn)  $default,) {final _that = this;
switch (_that) {
case _PlanJobFailureDto():
return $default(_that.code,_that.messageVi,_that.messageEn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String? messageVi,  String? messageEn)?  $default,) {final _that = this;
switch (_that) {
case _PlanJobFailureDto() when $default != null:
return $default(_that.code,_that.messageVi,_that.messageEn);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlanJobFailureDto implements PlanJobFailureDto {
  const _PlanJobFailureDto({required this.code, this.messageVi, this.messageEn});
  factory _PlanJobFailureDto.fromJson(Map<String, dynamic> json) => _$PlanJobFailureDtoFromJson(json);

@override final  String code;
@override final  String? messageVi;
@override final  String? messageEn;

/// Create a copy of PlanJobFailureDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanJobFailureDtoCopyWith<_PlanJobFailureDto> get copyWith => __$PlanJobFailureDtoCopyWithImpl<_PlanJobFailureDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanJobFailureDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanJobFailureDto&&(identical(other.code, code) || other.code == code)&&(identical(other.messageVi, messageVi) || other.messageVi == messageVi)&&(identical(other.messageEn, messageEn) || other.messageEn == messageEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,code,messageVi,messageEn);
}

@override
String toString() {
    return 'PlanJobFailureDto(code: $code, messageVi: $messageVi, messageEn: $messageEn)';
}


}

/// @nodoc
abstract mixin class _$PlanJobFailureDtoCopyWith<$Res> implements $PlanJobFailureDtoCopyWith<$Res> {
  factory _$PlanJobFailureDtoCopyWith(_PlanJobFailureDto value, $Res Function(_PlanJobFailureDto) _then) = __$PlanJobFailureDtoCopyWithImpl;
@override @useResult
$Res call({
 String code, String? messageVi, String? messageEn
});




}
/// @nodoc
class __$PlanJobFailureDtoCopyWithImpl<$Res>
    implements _$PlanJobFailureDtoCopyWith<$Res> {
  __$PlanJobFailureDtoCopyWithImpl(this._self, this._then);

  final _PlanJobFailureDto _self;
  final $Res Function(_PlanJobFailureDto) _then;

/// Create a copy of PlanJobFailureDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? messageVi = freezed,Object? messageEn = freezed,}) {
  return _then(_PlanJobFailureDto(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,messageVi: freezed == messageVi ? _self.messageVi : messageVi // ignore: cast_nullable_to_non_nullable
as String?,messageEn: freezed == messageEn ? _self.messageEn : messageEn // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PlanJobDto {

 String get id; String get tripId; String get kind; String get status; String? get stage; int? get optionCount; PlanJobFailureDto? get failure; String? get cancelReason;
/// Create a copy of PlanJobDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanJobDtoCopyWith<PlanJobDto> get copyWith => _$PlanJobDtoCopyWithImpl<PlanJobDto>(this as PlanJobDto, _$identity);

  /// Serializes this PlanJobDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlanJobDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanJobDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.tripId, _this.tripId) || other.tripId == _this.tripId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.stage, _this.stage) || other.stage == _this.stage)&&(identical(other.optionCount, _this.optionCount) || other.optionCount == _this.optionCount)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.cancelReason, _this.cancelReason) || other.cancelReason == _this.cancelReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlanJobDto;
  return Object.hash(runtimeType,_this.id,_this.tripId,_this.kind,_this.status,_this.stage,_this.optionCount,_this.failure,_this.cancelReason);
}

@override
String toString() {
  final _this = this as PlanJobDto;
  return 'PlanJobDto(id: ${_this.id}, tripId: ${_this.tripId}, kind: ${_this.kind}, status: ${_this.status}, stage: ${_this.stage}, optionCount: ${_this.optionCount}, failure: ${_this.failure}, cancelReason: ${_this.cancelReason})';
}


}

/// @nodoc
abstract mixin class $PlanJobDtoCopyWith<$Res>  {
  factory $PlanJobDtoCopyWith(PlanJobDto value, $Res Function(PlanJobDto) _then) = _$PlanJobDtoCopyWithImpl;
@useResult
$Res call({
 String id, String tripId, String kind, String status, String? stage, int? optionCount, PlanJobFailureDto? failure, String? cancelReason
});


$PlanJobFailureDtoCopyWith<$Res>? get failure;

}
/// @nodoc
class _$PlanJobDtoCopyWithImpl<$Res>
    implements $PlanJobDtoCopyWith<$Res> {
  _$PlanJobDtoCopyWithImpl(this._self, this._then);

  final PlanJobDto _self;
  final $Res Function(PlanJobDto) _then;

/// Create a copy of PlanJobDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tripId = null,Object? kind = null,Object? status = null,Object? stage = freezed,Object? optionCount = freezed,Object? failure = freezed,Object? cancelReason = freezed,}) {
  return _then(PlanJobDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,stage: freezed == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as String?,optionCount: freezed == optionCount ? _self.optionCount : optionCount // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as PlanJobFailureDto?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of PlanJobDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlanJobFailureDtoCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $PlanJobFailureDtoCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlanJobDto].
extension PlanJobDtoPatterns on PlanJobDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanJobDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanJobDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanJobDto value)  $default,){
final _that = this;
switch (_that) {
case _PlanJobDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanJobDto value)?  $default,){
final _that = this;
switch (_that) {
case _PlanJobDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String tripId,  String kind,  String status,  String? stage,  int? optionCount,  PlanJobFailureDto? failure,  String? cancelReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanJobDto() when $default != null:
return $default(_that.id,_that.tripId,_that.kind,_that.status,_that.stage,_that.optionCount,_that.failure,_that.cancelReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String tripId,  String kind,  String status,  String? stage,  int? optionCount,  PlanJobFailureDto? failure,  String? cancelReason)  $default,) {final _that = this;
switch (_that) {
case _PlanJobDto():
return $default(_that.id,_that.tripId,_that.kind,_that.status,_that.stage,_that.optionCount,_that.failure,_that.cancelReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String tripId,  String kind,  String status,  String? stage,  int? optionCount,  PlanJobFailureDto? failure,  String? cancelReason)?  $default,) {final _that = this;
switch (_that) {
case _PlanJobDto() when $default != null:
return $default(_that.id,_that.tripId,_that.kind,_that.status,_that.stage,_that.optionCount,_that.failure,_that.cancelReason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlanJobDto implements PlanJobDto {
  const _PlanJobDto({required this.id, required this.tripId, required this.kind, required this.status, this.stage, this.optionCount, this.failure, this.cancelReason});
  factory _PlanJobDto.fromJson(Map<String, dynamic> json) => _$PlanJobDtoFromJson(json);

@override final  String id;
@override final  String tripId;
@override final  String kind;
@override final  String status;
@override final  String? stage;
@override final  int? optionCount;
@override final  PlanJobFailureDto? failure;
@override final  String? cancelReason;

/// Create a copy of PlanJobDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanJobDtoCopyWith<_PlanJobDto> get copyWith => __$PlanJobDtoCopyWithImpl<_PlanJobDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanJobDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanJobDto&&(identical(other.id, id) || other.id == id)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.status, status) || other.status == status)&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.optionCount, optionCount) || other.optionCount == optionCount)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,tripId,kind,status,stage,optionCount,failure,cancelReason);
}

@override
String toString() {
    return 'PlanJobDto(id: $id, tripId: $tripId, kind: $kind, status: $status, stage: $stage, optionCount: $optionCount, failure: $failure, cancelReason: $cancelReason)';
}


}

/// @nodoc
abstract mixin class _$PlanJobDtoCopyWith<$Res> implements $PlanJobDtoCopyWith<$Res> {
  factory _$PlanJobDtoCopyWith(_PlanJobDto value, $Res Function(_PlanJobDto) _then) = __$PlanJobDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String tripId, String kind, String status, String? stage, int? optionCount, PlanJobFailureDto? failure, String? cancelReason
});


@override $PlanJobFailureDtoCopyWith<$Res>? get failure;

}
/// @nodoc
class __$PlanJobDtoCopyWithImpl<$Res>
    implements _$PlanJobDtoCopyWith<$Res> {
  __$PlanJobDtoCopyWithImpl(this._self, this._then);

  final _PlanJobDto _self;
  final $Res Function(_PlanJobDto) _then;

/// Create a copy of PlanJobDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tripId = null,Object? kind = null,Object? status = null,Object? stage = freezed,Object? optionCount = freezed,Object? failure = freezed,Object? cancelReason = freezed,}) {
  return _then(_PlanJobDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,stage: freezed == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as String?,optionCount: freezed == optionCount ? _self.optionCount : optionCount // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as PlanJobFailureDto?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of PlanJobDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlanJobFailureDtoCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $PlanJobFailureDtoCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

// dart format on
