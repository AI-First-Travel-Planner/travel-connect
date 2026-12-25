// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'blocked_person_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BlockedPersonDto {

 String get accountId; String? get displayName; String? get username;
/// Create a copy of BlockedPersonDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlockedPersonDtoCopyWith<BlockedPersonDto> get copyWith => _$BlockedPersonDtoCopyWithImpl<BlockedPersonDto>(this as BlockedPersonDto, _$identity);

  /// Serializes this BlockedPersonDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BlockedPersonDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockedPersonDto&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.username, _this.username) || other.username == _this.username));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BlockedPersonDto;
  return Object.hash(runtimeType,_this.accountId,_this.displayName,_this.username);
}

@override
String toString() {
  final _this = this as BlockedPersonDto;
  return 'BlockedPersonDto(accountId: ${_this.accountId}, displayName: ${_this.displayName}, username: ${_this.username})';
}


}

/// @nodoc
abstract mixin class $BlockedPersonDtoCopyWith<$Res>  {
  factory $BlockedPersonDtoCopyWith(BlockedPersonDto value, $Res Function(BlockedPersonDto) _then) = _$BlockedPersonDtoCopyWithImpl;
@useResult
$Res call({
 String accountId, String? displayName, String? username
});




}
/// @nodoc
class _$BlockedPersonDtoCopyWithImpl<$Res>
    implements $BlockedPersonDtoCopyWith<$Res> {
  _$BlockedPersonDtoCopyWithImpl(this._self, this._then);

  final BlockedPersonDto _self;
  final $Res Function(BlockedPersonDto) _then;

/// Create a copy of BlockedPersonDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accountId = null,Object? displayName = freezed,Object? username = freezed,}) {
  return _then(BlockedPersonDto(
accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BlockedPersonDto].
extension BlockedPersonDtoPatterns on BlockedPersonDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BlockedPersonDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BlockedPersonDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BlockedPersonDto value)  $default,){
final _that = this;
switch (_that) {
case _BlockedPersonDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BlockedPersonDto value)?  $default,){
final _that = this;
switch (_that) {
case _BlockedPersonDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String accountId,  String? displayName,  String? username)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BlockedPersonDto() when $default != null:
return $default(_that.accountId,_that.displayName,_that.username);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String accountId,  String? displayName,  String? username)  $default,) {final _that = this;
switch (_that) {
case _BlockedPersonDto():
return $default(_that.accountId,_that.displayName,_that.username);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String accountId,  String? displayName,  String? username)?  $default,) {final _that = this;
switch (_that) {
case _BlockedPersonDto() when $default != null:
return $default(_that.accountId,_that.displayName,_that.username);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BlockedPersonDto implements BlockedPersonDto {
  const _BlockedPersonDto({required this.accountId, this.displayName, this.username});
  factory _BlockedPersonDto.fromJson(Map<String, dynamic> json) => _$BlockedPersonDtoFromJson(json);

@override final  String accountId;
@override final  String? displayName;
@override final  String? username;

/// Create a copy of BlockedPersonDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BlockedPersonDtoCopyWith<_BlockedPersonDto> get copyWith => __$BlockedPersonDtoCopyWithImpl<_BlockedPersonDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BlockedPersonDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BlockedPersonDto&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.username, username) || other.username == username));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accountId,displayName,username);
}

@override
String toString() {
    return 'BlockedPersonDto(accountId: $accountId, displayName: $displayName, username: $username)';
}


}

/// @nodoc
abstract mixin class _$BlockedPersonDtoCopyWith<$Res> implements $BlockedPersonDtoCopyWith<$Res> {
  factory _$BlockedPersonDtoCopyWith(_BlockedPersonDto value, $Res Function(_BlockedPersonDto) _then) = __$BlockedPersonDtoCopyWithImpl;
@override @useResult
$Res call({
 String accountId, String? displayName, String? username
});




}
/// @nodoc
class __$BlockedPersonDtoCopyWithImpl<$Res>
    implements _$BlockedPersonDtoCopyWith<$Res> {
  __$BlockedPersonDtoCopyWithImpl(this._self, this._then);

  final _BlockedPersonDto _self;
  final $Res Function(_BlockedPersonDto) _then;

/// Create a copy of BlockedPersonDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accountId = null,Object? displayName = freezed,Object? username = freezed,}) {
  return _then(_BlockedPersonDto(
accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
