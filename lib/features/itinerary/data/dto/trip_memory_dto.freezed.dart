// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trip_memory_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TripMemoryDto {

 String get id; String get source; DateTime get visitedOn; ProfileSummaryDto get createdBy; MediaRefDto? get photo; String? get checkInId; String? get placeName;
/// Create a copy of TripMemoryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripMemoryDtoCopyWith<TripMemoryDto> get copyWith => _$TripMemoryDtoCopyWithImpl<TripMemoryDto>(this as TripMemoryDto, _$identity);

  /// Serializes this TripMemoryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripMemoryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripMemoryDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.visitedOn, _this.visitedOn) || other.visitedOn == _this.visitedOn)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.photo, _this.photo) || other.photo == _this.photo)&&(identical(other.checkInId, _this.checkInId) || other.checkInId == _this.checkInId)&&(identical(other.placeName, _this.placeName) || other.placeName == _this.placeName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripMemoryDto;
  return Object.hash(runtimeType,_this.id,_this.source,_this.visitedOn,_this.createdBy,_this.photo,_this.checkInId,_this.placeName);
}

@override
String toString() {
  final _this = this as TripMemoryDto;
  return 'TripMemoryDto(id: ${_this.id}, source: ${_this.source}, visitedOn: ${_this.visitedOn}, createdBy: ${_this.createdBy}, photo: ${_this.photo}, checkInId: ${_this.checkInId}, placeName: ${_this.placeName})';
}


}

/// @nodoc
abstract mixin class $TripMemoryDtoCopyWith<$Res>  {
  factory $TripMemoryDtoCopyWith(TripMemoryDto value, $Res Function(TripMemoryDto) _then) = _$TripMemoryDtoCopyWithImpl;
@useResult
$Res call({
 String id, String source, DateTime visitedOn, ProfileSummaryDto createdBy, MediaRefDto? photo, String? checkInId, String? placeName
});


$ProfileSummaryDtoCopyWith<$Res> get createdBy;$MediaRefDtoCopyWith<$Res>? get photo;

}
/// @nodoc
class _$TripMemoryDtoCopyWithImpl<$Res>
    implements $TripMemoryDtoCopyWith<$Res> {
  _$TripMemoryDtoCopyWithImpl(this._self, this._then);

  final TripMemoryDto _self;
  final $Res Function(TripMemoryDto) _then;

/// Create a copy of TripMemoryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? source = null,Object? visitedOn = null,Object? createdBy = null,Object? photo = freezed,Object? checkInId = freezed,Object? placeName = freezed,}) {
  return _then(TripMemoryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,visitedOn: null == visitedOn ? _self.visitedOn : visitedOn // ignore: cast_nullable_to_non_nullable
as DateTime,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as ProfileSummaryDto,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as MediaRefDto?,checkInId: freezed == checkInId ? _self.checkInId : checkInId // ignore: cast_nullable_to_non_nullable
as String?,placeName: freezed == placeName ? _self.placeName : placeName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of TripMemoryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSummaryDtoCopyWith<$Res> get createdBy {
  
  return $ProfileSummaryDtoCopyWith<$Res>(_self.createdBy, (value) {
    return _then(_self.copyWith(createdBy: value));
  });
}/// Create a copy of TripMemoryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaRefDtoCopyWith<$Res>? get photo {
    if (_self.photo == null) {
    return null;
  }

  return $MediaRefDtoCopyWith<$Res>(_self.photo!, (value) {
    return _then(_self.copyWith(photo: value));
  });
}
}


/// Adds pattern-matching-related methods to [TripMemoryDto].
extension TripMemoryDtoPatterns on TripMemoryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripMemoryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripMemoryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripMemoryDto value)  $default,){
final _that = this;
switch (_that) {
case _TripMemoryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripMemoryDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripMemoryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String source,  DateTime visitedOn,  ProfileSummaryDto createdBy,  MediaRefDto? photo,  String? checkInId,  String? placeName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripMemoryDto() when $default != null:
return $default(_that.id,_that.source,_that.visitedOn,_that.createdBy,_that.photo,_that.checkInId,_that.placeName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String source,  DateTime visitedOn,  ProfileSummaryDto createdBy,  MediaRefDto? photo,  String? checkInId,  String? placeName)  $default,) {final _that = this;
switch (_that) {
case _TripMemoryDto():
return $default(_that.id,_that.source,_that.visitedOn,_that.createdBy,_that.photo,_that.checkInId,_that.placeName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String source,  DateTime visitedOn,  ProfileSummaryDto createdBy,  MediaRefDto? photo,  String? checkInId,  String? placeName)?  $default,) {final _that = this;
switch (_that) {
case _TripMemoryDto() when $default != null:
return $default(_that.id,_that.source,_that.visitedOn,_that.createdBy,_that.photo,_that.checkInId,_that.placeName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripMemoryDto implements TripMemoryDto {
  const _TripMemoryDto({required this.id, required this.source, required this.visitedOn, required this.createdBy, this.photo, this.checkInId, this.placeName});
  factory _TripMemoryDto.fromJson(Map<String, dynamic> json) => _$TripMemoryDtoFromJson(json);

@override final  String id;
@override final  String source;
@override final  DateTime visitedOn;
@override final  ProfileSummaryDto createdBy;
@override final  MediaRefDto? photo;
@override final  String? checkInId;
@override final  String? placeName;

/// Create a copy of TripMemoryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripMemoryDtoCopyWith<_TripMemoryDto> get copyWith => __$TripMemoryDtoCopyWithImpl<_TripMemoryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripMemoryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripMemoryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.source, source) || other.source == source)&&(identical(other.visitedOn, visitedOn) || other.visitedOn == visitedOn)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.photo, photo) || other.photo == photo)&&(identical(other.checkInId, checkInId) || other.checkInId == checkInId)&&(identical(other.placeName, placeName) || other.placeName == placeName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,source,visitedOn,createdBy,photo,checkInId,placeName);
}

@override
String toString() {
    return 'TripMemoryDto(id: $id, source: $source, visitedOn: $visitedOn, createdBy: $createdBy, photo: $photo, checkInId: $checkInId, placeName: $placeName)';
}


}

/// @nodoc
abstract mixin class _$TripMemoryDtoCopyWith<$Res> implements $TripMemoryDtoCopyWith<$Res> {
  factory _$TripMemoryDtoCopyWith(_TripMemoryDto value, $Res Function(_TripMemoryDto) _then) = __$TripMemoryDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String source, DateTime visitedOn, ProfileSummaryDto createdBy, MediaRefDto? photo, String? checkInId, String? placeName
});


@override $ProfileSummaryDtoCopyWith<$Res> get createdBy;@override $MediaRefDtoCopyWith<$Res>? get photo;

}
/// @nodoc
class __$TripMemoryDtoCopyWithImpl<$Res>
    implements _$TripMemoryDtoCopyWith<$Res> {
  __$TripMemoryDtoCopyWithImpl(this._self, this._then);

  final _TripMemoryDto _self;
  final $Res Function(_TripMemoryDto) _then;

/// Create a copy of TripMemoryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? source = null,Object? visitedOn = null,Object? createdBy = null,Object? photo = freezed,Object? checkInId = freezed,Object? placeName = freezed,}) {
  return _then(_TripMemoryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,visitedOn: null == visitedOn ? _self.visitedOn : visitedOn // ignore: cast_nullable_to_non_nullable
as DateTime,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as ProfileSummaryDto,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as MediaRefDto?,checkInId: freezed == checkInId ? _self.checkInId : checkInId // ignore: cast_nullable_to_non_nullable
as String?,placeName: freezed == placeName ? _self.placeName : placeName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of TripMemoryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSummaryDtoCopyWith<$Res> get createdBy {
  
  return $ProfileSummaryDtoCopyWith<$Res>(_self.createdBy, (value) {
    return _then(_self.copyWith(createdBy: value));
  });
}/// Create a copy of TripMemoryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaRefDtoCopyWith<$Res>? get photo {
    if (_self.photo == null) {
    return null;
  }

  return $MediaRefDtoCopyWith<$Res>(_self.photo!, (value) {
    return _then(_self.copyWith(photo: value));
  });
}
}

// dart format on
