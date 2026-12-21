// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trip_manage_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TripDestinationDto {

 String get destinationId; String get name; int get order;
/// Create a copy of TripDestinationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripDestinationDtoCopyWith<TripDestinationDto> get copyWith => _$TripDestinationDtoCopyWithImpl<TripDestinationDto>(this as TripDestinationDto, _$identity);

  /// Serializes this TripDestinationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripDestinationDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripDestinationDto&&(identical(other.destinationId, _this.destinationId) || other.destinationId == _this.destinationId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.order, _this.order) || other.order == _this.order));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripDestinationDto;
  return Object.hash(runtimeType,_this.destinationId,_this.name,_this.order);
}

@override
String toString() {
  final _this = this as TripDestinationDto;
  return 'TripDestinationDto(destinationId: ${_this.destinationId}, name: ${_this.name}, order: ${_this.order})';
}


}

/// @nodoc
abstract mixin class $TripDestinationDtoCopyWith<$Res>  {
  factory $TripDestinationDtoCopyWith(TripDestinationDto value, $Res Function(TripDestinationDto) _then) = _$TripDestinationDtoCopyWithImpl;
@useResult
$Res call({
 String destinationId, String name, int order
});




}
/// @nodoc
class _$TripDestinationDtoCopyWithImpl<$Res>
    implements $TripDestinationDtoCopyWith<$Res> {
  _$TripDestinationDtoCopyWithImpl(this._self, this._then);

  final TripDestinationDto _self;
  final $Res Function(TripDestinationDto) _then;

/// Create a copy of TripDestinationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? destinationId = null,Object? name = null,Object? order = null,}) {
  return _then(TripDestinationDto(
destinationId: null == destinationId ? _self.destinationId : destinationId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TripDestinationDto].
extension TripDestinationDtoPatterns on TripDestinationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripDestinationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripDestinationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripDestinationDto value)  $default,){
final _that = this;
switch (_that) {
case _TripDestinationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripDestinationDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripDestinationDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String destinationId,  String name,  int order)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripDestinationDto() when $default != null:
return $default(_that.destinationId,_that.name,_that.order);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String destinationId,  String name,  int order)  $default,) {final _that = this;
switch (_that) {
case _TripDestinationDto():
return $default(_that.destinationId,_that.name,_that.order);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String destinationId,  String name,  int order)?  $default,) {final _that = this;
switch (_that) {
case _TripDestinationDto() when $default != null:
return $default(_that.destinationId,_that.name,_that.order);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripDestinationDto implements TripDestinationDto {
  const _TripDestinationDto({required this.destinationId, required this.name, required this.order});
  factory _TripDestinationDto.fromJson(Map<String, dynamic> json) => _$TripDestinationDtoFromJson(json);

@override final  String destinationId;
@override final  String name;
@override final  int order;

/// Create a copy of TripDestinationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripDestinationDtoCopyWith<_TripDestinationDto> get copyWith => __$TripDestinationDtoCopyWithImpl<_TripDestinationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripDestinationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripDestinationDto&&(identical(other.destinationId, destinationId) || other.destinationId == destinationId)&&(identical(other.name, name) || other.name == name)&&(identical(other.order, order) || other.order == order));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,destinationId,name,order);
}

@override
String toString() {
    return 'TripDestinationDto(destinationId: $destinationId, name: $name, order: $order)';
}


}

/// @nodoc
abstract mixin class _$TripDestinationDtoCopyWith<$Res> implements $TripDestinationDtoCopyWith<$Res> {
  factory _$TripDestinationDtoCopyWith(_TripDestinationDto value, $Res Function(_TripDestinationDto) _then) = __$TripDestinationDtoCopyWithImpl;
@override @useResult
$Res call({
 String destinationId, String name, int order
});




}
/// @nodoc
class __$TripDestinationDtoCopyWithImpl<$Res>
    implements _$TripDestinationDtoCopyWith<$Res> {
  __$TripDestinationDtoCopyWithImpl(this._self, this._then);

  final _TripDestinationDto _self;
  final $Res Function(_TripDestinationDto) _then;

/// Create a copy of TripDestinationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? destinationId = null,Object? name = null,Object? order = null,}) {
  return _then(_TripDestinationDto(
destinationId: null == destinationId ? _self.destinationId : destinationId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$TripMembershipDto {

 String get status; String? get ownerDisplayName;
/// Create a copy of TripMembershipDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripMembershipDtoCopyWith<TripMembershipDto> get copyWith => _$TripMembershipDtoCopyWithImpl<TripMembershipDto>(this as TripMembershipDto, _$identity);

  /// Serializes this TripMembershipDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripMembershipDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripMembershipDto&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.ownerDisplayName, _this.ownerDisplayName) || other.ownerDisplayName == _this.ownerDisplayName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripMembershipDto;
  return Object.hash(runtimeType,_this.status,_this.ownerDisplayName);
}

@override
String toString() {
  final _this = this as TripMembershipDto;
  return 'TripMembershipDto(status: ${_this.status}, ownerDisplayName: ${_this.ownerDisplayName})';
}


}

/// @nodoc
abstract mixin class $TripMembershipDtoCopyWith<$Res>  {
  factory $TripMembershipDtoCopyWith(TripMembershipDto value, $Res Function(TripMembershipDto) _then) = _$TripMembershipDtoCopyWithImpl;
@useResult
$Res call({
 String status, String? ownerDisplayName
});




}
/// @nodoc
class _$TripMembershipDtoCopyWithImpl<$Res>
    implements $TripMembershipDtoCopyWith<$Res> {
  _$TripMembershipDtoCopyWithImpl(this._self, this._then);

  final TripMembershipDto _self;
  final $Res Function(TripMembershipDto) _then;

/// Create a copy of TripMembershipDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? ownerDisplayName = freezed,}) {
  return _then(TripMembershipDto(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,ownerDisplayName: freezed == ownerDisplayName ? _self.ownerDisplayName : ownerDisplayName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TripMembershipDto].
extension TripMembershipDtoPatterns on TripMembershipDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripMembershipDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripMembershipDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripMembershipDto value)  $default,){
final _that = this;
switch (_that) {
case _TripMembershipDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripMembershipDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripMembershipDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String status,  String? ownerDisplayName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripMembershipDto() when $default != null:
return $default(_that.status,_that.ownerDisplayName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String status,  String? ownerDisplayName)  $default,) {final _that = this;
switch (_that) {
case _TripMembershipDto():
return $default(_that.status,_that.ownerDisplayName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String status,  String? ownerDisplayName)?  $default,) {final _that = this;
switch (_that) {
case _TripMembershipDto() when $default != null:
return $default(_that.status,_that.ownerDisplayName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripMembershipDto implements TripMembershipDto {
  const _TripMembershipDto({required this.status, this.ownerDisplayName});
  factory _TripMembershipDto.fromJson(Map<String, dynamic> json) => _$TripMembershipDtoFromJson(json);

@override final  String status;
@override final  String? ownerDisplayName;

/// Create a copy of TripMembershipDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripMembershipDtoCopyWith<_TripMembershipDto> get copyWith => __$TripMembershipDtoCopyWithImpl<_TripMembershipDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripMembershipDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripMembershipDto&&(identical(other.status, status) || other.status == status)&&(identical(other.ownerDisplayName, ownerDisplayName) || other.ownerDisplayName == ownerDisplayName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,status,ownerDisplayName);
}

@override
String toString() {
    return 'TripMembershipDto(status: $status, ownerDisplayName: $ownerDisplayName)';
}


}

/// @nodoc
abstract mixin class _$TripMembershipDtoCopyWith<$Res> implements $TripMembershipDtoCopyWith<$Res> {
  factory _$TripMembershipDtoCopyWith(_TripMembershipDto value, $Res Function(_TripMembershipDto) _then) = __$TripMembershipDtoCopyWithImpl;
@override @useResult
$Res call({
 String status, String? ownerDisplayName
});




}
/// @nodoc
class __$TripMembershipDtoCopyWithImpl<$Res>
    implements _$TripMembershipDtoCopyWith<$Res> {
  __$TripMembershipDtoCopyWithImpl(this._self, this._then);

  final _TripMembershipDto _self;
  final $Res Function(_TripMembershipDto) _then;

/// Create a copy of TripMembershipDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? ownerDisplayName = freezed,}) {
  return _then(_TripMembershipDto(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,ownerDisplayName: freezed == ownerDisplayName ? _self.ownerDisplayName : ownerDisplayName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$TripNextActivityDto {

 String? get activityId; String? get date; String? get startTime; String? get placeName;
/// Create a copy of TripNextActivityDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripNextActivityDtoCopyWith<TripNextActivityDto> get copyWith => _$TripNextActivityDtoCopyWithImpl<TripNextActivityDto>(this as TripNextActivityDto, _$identity);

  /// Serializes this TripNextActivityDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripNextActivityDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripNextActivityDto&&(identical(other.activityId, _this.activityId) || other.activityId == _this.activityId)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.placeName, _this.placeName) || other.placeName == _this.placeName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripNextActivityDto;
  return Object.hash(runtimeType,_this.activityId,_this.date,_this.startTime,_this.placeName);
}

@override
String toString() {
  final _this = this as TripNextActivityDto;
  return 'TripNextActivityDto(activityId: ${_this.activityId}, date: ${_this.date}, startTime: ${_this.startTime}, placeName: ${_this.placeName})';
}


}

/// @nodoc
abstract mixin class $TripNextActivityDtoCopyWith<$Res>  {
  factory $TripNextActivityDtoCopyWith(TripNextActivityDto value, $Res Function(TripNextActivityDto) _then) = _$TripNextActivityDtoCopyWithImpl;
@useResult
$Res call({
 String? activityId, String? date, String? startTime, String? placeName
});




}
/// @nodoc
class _$TripNextActivityDtoCopyWithImpl<$Res>
    implements $TripNextActivityDtoCopyWith<$Res> {
  _$TripNextActivityDtoCopyWithImpl(this._self, this._then);

  final TripNextActivityDto _self;
  final $Res Function(TripNextActivityDto) _then;

/// Create a copy of TripNextActivityDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? activityId = freezed,Object? date = freezed,Object? startTime = freezed,Object? placeName = freezed,}) {
  return _then(TripNextActivityDto(
activityId: freezed == activityId ? _self.activityId : activityId // ignore: cast_nullable_to_non_nullable
as String?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,placeName: freezed == placeName ? _self.placeName : placeName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TripNextActivityDto].
extension TripNextActivityDtoPatterns on TripNextActivityDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripNextActivityDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripNextActivityDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripNextActivityDto value)  $default,){
final _that = this;
switch (_that) {
case _TripNextActivityDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripNextActivityDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripNextActivityDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? activityId,  String? date,  String? startTime,  String? placeName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripNextActivityDto() when $default != null:
return $default(_that.activityId,_that.date,_that.startTime,_that.placeName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? activityId,  String? date,  String? startTime,  String? placeName)  $default,) {final _that = this;
switch (_that) {
case _TripNextActivityDto():
return $default(_that.activityId,_that.date,_that.startTime,_that.placeName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? activityId,  String? date,  String? startTime,  String? placeName)?  $default,) {final _that = this;
switch (_that) {
case _TripNextActivityDto() when $default != null:
return $default(_that.activityId,_that.date,_that.startTime,_that.placeName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripNextActivityDto implements TripNextActivityDto {
  const _TripNextActivityDto({this.activityId, this.date, this.startTime, this.placeName});
  factory _TripNextActivityDto.fromJson(Map<String, dynamic> json) => _$TripNextActivityDtoFromJson(json);

@override final  String? activityId;
@override final  String? date;
@override final  String? startTime;
@override final  String? placeName;

/// Create a copy of TripNextActivityDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripNextActivityDtoCopyWith<_TripNextActivityDto> get copyWith => __$TripNextActivityDtoCopyWithImpl<_TripNextActivityDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripNextActivityDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripNextActivityDto&&(identical(other.activityId, activityId) || other.activityId == activityId)&&(identical(other.date, date) || other.date == date)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.placeName, placeName) || other.placeName == placeName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,activityId,date,startTime,placeName);
}

@override
String toString() {
    return 'TripNextActivityDto(activityId: $activityId, date: $date, startTime: $startTime, placeName: $placeName)';
}


}

/// @nodoc
abstract mixin class _$TripNextActivityDtoCopyWith<$Res> implements $TripNextActivityDtoCopyWith<$Res> {
  factory _$TripNextActivityDtoCopyWith(_TripNextActivityDto value, $Res Function(_TripNextActivityDto) _then) = __$TripNextActivityDtoCopyWithImpl;
@override @useResult
$Res call({
 String? activityId, String? date, String? startTime, String? placeName
});




}
/// @nodoc
class __$TripNextActivityDtoCopyWithImpl<$Res>
    implements _$TripNextActivityDtoCopyWith<$Res> {
  __$TripNextActivityDtoCopyWithImpl(this._self, this._then);

  final _TripNextActivityDto _self;
  final $Res Function(_TripNextActivityDto) _then;

/// Create a copy of TripNextActivityDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? activityId = freezed,Object? date = freezed,Object? startTime = freezed,Object? placeName = freezed,}) {
  return _then(_TripNextActivityDto(
activityId: freezed == activityId ? _self.activityId : activityId // ignore: cast_nullable_to_non_nullable
as String?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,placeName: freezed == placeName ? _self.placeName : placeName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$TripSummaryDto {

 String get id; String? get title; List<TripDestinationDto>? get destinations; String? get startDate; String? get endDate; int? get calendarDays; String? get phase; String? get scheduleStatus; bool? get itineraryMismatch; String? get coverImageUrl; int? get memberCount; String? get myRole; TripMembershipDto get membership; TripNextActivityDto? get nextActivity; String? get updatedAt;
/// Create a copy of TripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripSummaryDtoCopyWith<TripSummaryDto> get copyWith => _$TripSummaryDtoCopyWithImpl<TripSummaryDto>(this as TripSummaryDto, _$identity);

  /// Serializes this TripSummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripSummaryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripSummaryDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&const DeepCollectionEquality().equals(other.destinations, _this.destinations)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.calendarDays, _this.calendarDays) || other.calendarDays == _this.calendarDays)&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.scheduleStatus, _this.scheduleStatus) || other.scheduleStatus == _this.scheduleStatus)&&(identical(other.itineraryMismatch, _this.itineraryMismatch) || other.itineraryMismatch == _this.itineraryMismatch)&&(identical(other.coverImageUrl, _this.coverImageUrl) || other.coverImageUrl == _this.coverImageUrl)&&(identical(other.memberCount, _this.memberCount) || other.memberCount == _this.memberCount)&&(identical(other.myRole, _this.myRole) || other.myRole == _this.myRole)&&(identical(other.membership, _this.membership) || other.membership == _this.membership)&&(identical(other.nextActivity, _this.nextActivity) || other.nextActivity == _this.nextActivity)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripSummaryDto;
  return Object.hash(runtimeType,_this.id,_this.title,const DeepCollectionEquality().hash(_this.destinations),_this.startDate,_this.endDate,_this.calendarDays,_this.phase,_this.scheduleStatus,_this.itineraryMismatch,_this.coverImageUrl,_this.memberCount,_this.myRole,_this.membership,_this.nextActivity,_this.updatedAt);
}

@override
String toString() {
  final _this = this as TripSummaryDto;
  return 'TripSummaryDto(id: ${_this.id}, title: ${_this.title}, destinations: ${_this.destinations}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, calendarDays: ${_this.calendarDays}, phase: ${_this.phase}, scheduleStatus: ${_this.scheduleStatus}, itineraryMismatch: ${_this.itineraryMismatch}, coverImageUrl: ${_this.coverImageUrl}, memberCount: ${_this.memberCount}, myRole: ${_this.myRole}, membership: ${_this.membership}, nextActivity: ${_this.nextActivity}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $TripSummaryDtoCopyWith<$Res>  {
  factory $TripSummaryDtoCopyWith(TripSummaryDto value, $Res Function(TripSummaryDto) _then) = _$TripSummaryDtoCopyWithImpl;
@useResult
$Res call({
 String id, String? title, List<TripDestinationDto>? destinations, String? startDate, String? endDate, int? calendarDays, String? phase, String? scheduleStatus, bool? itineraryMismatch, String? coverImageUrl, int? memberCount, String? myRole, TripMembershipDto membership, TripNextActivityDto? nextActivity, String? updatedAt
});


$TripMembershipDtoCopyWith<$Res> get membership;$TripNextActivityDtoCopyWith<$Res>? get nextActivity;

}
/// @nodoc
class _$TripSummaryDtoCopyWithImpl<$Res>
    implements $TripSummaryDtoCopyWith<$Res> {
  _$TripSummaryDtoCopyWithImpl(this._self, this._then);

  final TripSummaryDto _self;
  final $Res Function(TripSummaryDto) _then;

/// Create a copy of TripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = freezed,Object? destinations = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? calendarDays = freezed,Object? phase = freezed,Object? scheduleStatus = freezed,Object? itineraryMismatch = freezed,Object? coverImageUrl = freezed,Object? memberCount = freezed,Object? myRole = freezed,Object? membership = null,Object? nextActivity = freezed,Object? updatedAt = freezed,}) {
  return _then(TripSummaryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,destinations: freezed == destinations ? _self.destinations : destinations // ignore: cast_nullable_to_non_nullable
as List<TripDestinationDto>?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String?,calendarDays: freezed == calendarDays ? _self.calendarDays : calendarDays // ignore: cast_nullable_to_non_nullable
as int?,phase: freezed == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as String?,scheduleStatus: freezed == scheduleStatus ? _self.scheduleStatus : scheduleStatus // ignore: cast_nullable_to_non_nullable
as String?,itineraryMismatch: freezed == itineraryMismatch ? _self.itineraryMismatch : itineraryMismatch // ignore: cast_nullable_to_non_nullable
as bool?,coverImageUrl: freezed == coverImageUrl ? _self.coverImageUrl : coverImageUrl // ignore: cast_nullable_to_non_nullable
as String?,memberCount: freezed == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int?,myRole: freezed == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as String?,membership: null == membership ? _self.membership : membership // ignore: cast_nullable_to_non_nullable
as TripMembershipDto,nextActivity: freezed == nextActivity ? _self.nextActivity : nextActivity // ignore: cast_nullable_to_non_nullable
as TripNextActivityDto?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of TripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripMembershipDtoCopyWith<$Res> get membership {

  return $TripMembershipDtoCopyWith<$Res>(_self.membership, (value) {
    return _then(_self.copyWith(membership: value));
  });
}/// Create a copy of TripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripNextActivityDtoCopyWith<$Res>? get nextActivity {
    if (_self.nextActivity == null) {
    return null;
  }

  return $TripNextActivityDtoCopyWith<$Res>(_self.nextActivity!, (value) {
    return _then(_self.copyWith(nextActivity: value));
  });
}
}


/// Adds pattern-matching-related methods to [TripSummaryDto].
extension TripSummaryDtoPatterns on TripSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _TripSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? title,  List<TripDestinationDto>? destinations,  String? startDate,  String? endDate,  int? calendarDays,  String? phase,  String? scheduleStatus,  bool? itineraryMismatch,  String? coverImageUrl,  int? memberCount,  String? myRole,  TripMembershipDto membership,  TripNextActivityDto? nextActivity,  String? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripSummaryDto() when $default != null:
return $default(_that.id,_that.title,_that.destinations,_that.startDate,_that.endDate,_that.calendarDays,_that.phase,_that.scheduleStatus,_that.itineraryMismatch,_that.coverImageUrl,_that.memberCount,_that.myRole,_that.membership,_that.nextActivity,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? title,  List<TripDestinationDto>? destinations,  String? startDate,  String? endDate,  int? calendarDays,  String? phase,  String? scheduleStatus,  bool? itineraryMismatch,  String? coverImageUrl,  int? memberCount,  String? myRole,  TripMembershipDto membership,  TripNextActivityDto? nextActivity,  String? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _TripSummaryDto():
return $default(_that.id,_that.title,_that.destinations,_that.startDate,_that.endDate,_that.calendarDays,_that.phase,_that.scheduleStatus,_that.itineraryMismatch,_that.coverImageUrl,_that.memberCount,_that.myRole,_that.membership,_that.nextActivity,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? title,  List<TripDestinationDto>? destinations,  String? startDate,  String? endDate,  int? calendarDays,  String? phase,  String? scheduleStatus,  bool? itineraryMismatch,  String? coverImageUrl,  int? memberCount,  String? myRole,  TripMembershipDto membership,  TripNextActivityDto? nextActivity,  String? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _TripSummaryDto() when $default != null:
return $default(_that.id,_that.title,_that.destinations,_that.startDate,_that.endDate,_that.calendarDays,_that.phase,_that.scheduleStatus,_that.itineraryMismatch,_that.coverImageUrl,_that.memberCount,_that.myRole,_that.membership,_that.nextActivity,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripSummaryDto implements TripSummaryDto {
  const _TripSummaryDto({required this.id, this.title,  List<TripDestinationDto>? destinations, this.startDate, this.endDate, this.calendarDays, this.phase, this.scheduleStatus, this.itineraryMismatch, this.coverImageUrl, this.memberCount, this.myRole, required this.membership, this.nextActivity, this.updatedAt}): _destinations = destinations;
  factory _TripSummaryDto.fromJson(Map<String, dynamic> json) => _$TripSummaryDtoFromJson(json);

@override final  String id;
@override final  String? title;
 final  List<TripDestinationDto>? _destinations;
@override List<TripDestinationDto>? get destinations {
  final value = _destinations;
  if (value == null) return null;
  if (_destinations is EqualUnmodifiableListView) return _destinations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? startDate;
@override final  String? endDate;
@override final  int? calendarDays;
@override final  String? phase;
@override final  String? scheduleStatus;
@override final  bool? itineraryMismatch;
@override final  String? coverImageUrl;
@override final  int? memberCount;
@override final  String? myRole;
@override final  TripMembershipDto membership;
@override final  TripNextActivityDto? nextActivity;
@override final  String? updatedAt;

/// Create a copy of TripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripSummaryDtoCopyWith<_TripSummaryDto> get copyWith => __$TripSummaryDtoCopyWithImpl<_TripSummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripSummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripSummaryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&const DeepCollectionEquality().equals(other.destinations, _destinations)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.calendarDays, calendarDays) || other.calendarDays == calendarDays)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.scheduleStatus, scheduleStatus) || other.scheduleStatus == scheduleStatus)&&(identical(other.itineraryMismatch, itineraryMismatch) || other.itineraryMismatch == itineraryMismatch)&&(identical(other.coverImageUrl, coverImageUrl) || other.coverImageUrl == coverImageUrl)&&(identical(other.memberCount, memberCount) || other.memberCount == memberCount)&&(identical(other.myRole, myRole) || other.myRole == myRole)&&(identical(other.membership, membership) || other.membership == membership)&&(identical(other.nextActivity, nextActivity) || other.nextActivity == nextActivity)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,const DeepCollectionEquality().hash(_destinations),startDate,endDate,calendarDays,phase,scheduleStatus,itineraryMismatch,coverImageUrl,memberCount,myRole,membership,nextActivity,updatedAt);
}

@override
String toString() {
    return 'TripSummaryDto(id: $id, title: $title, destinations: $destinations, startDate: $startDate, endDate: $endDate, calendarDays: $calendarDays, phase: $phase, scheduleStatus: $scheduleStatus, itineraryMismatch: $itineraryMismatch, coverImageUrl: $coverImageUrl, memberCount: $memberCount, myRole: $myRole, membership: $membership, nextActivity: $nextActivity, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$TripSummaryDtoCopyWith<$Res> implements $TripSummaryDtoCopyWith<$Res> {
  factory _$TripSummaryDtoCopyWith(_TripSummaryDto value, $Res Function(_TripSummaryDto) _then) = __$TripSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String? title, List<TripDestinationDto>? destinations, String? startDate, String? endDate, int? calendarDays, String? phase, String? scheduleStatus, bool? itineraryMismatch, String? coverImageUrl, int? memberCount, String? myRole, TripMembershipDto membership, TripNextActivityDto? nextActivity, String? updatedAt
});


@override $TripMembershipDtoCopyWith<$Res> get membership;@override $TripNextActivityDtoCopyWith<$Res>? get nextActivity;

}
/// @nodoc
class __$TripSummaryDtoCopyWithImpl<$Res>
    implements _$TripSummaryDtoCopyWith<$Res> {
  __$TripSummaryDtoCopyWithImpl(this._self, this._then);

  final _TripSummaryDto _self;
  final $Res Function(_TripSummaryDto) _then;

/// Create a copy of TripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = freezed,Object? destinations = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? calendarDays = freezed,Object? phase = freezed,Object? scheduleStatus = freezed,Object? itineraryMismatch = freezed,Object? coverImageUrl = freezed,Object? memberCount = freezed,Object? myRole = freezed,Object? membership = null,Object? nextActivity = freezed,Object? updatedAt = freezed,}) {
  return _then(_TripSummaryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,destinations: freezed == destinations ? _self._destinations : destinations // ignore: cast_nullable_to_non_nullable
as List<TripDestinationDto>?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String?,calendarDays: freezed == calendarDays ? _self.calendarDays : calendarDays // ignore: cast_nullable_to_non_nullable
as int?,phase: freezed == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as String?,scheduleStatus: freezed == scheduleStatus ? _self.scheduleStatus : scheduleStatus // ignore: cast_nullable_to_non_nullable
as String?,itineraryMismatch: freezed == itineraryMismatch ? _self.itineraryMismatch : itineraryMismatch // ignore: cast_nullable_to_non_nullable
as bool?,coverImageUrl: freezed == coverImageUrl ? _self.coverImageUrl : coverImageUrl // ignore: cast_nullable_to_non_nullable
as String?,memberCount: freezed == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int?,myRole: freezed == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as String?,membership: null == membership ? _self.membership : membership // ignore: cast_nullable_to_non_nullable
as TripMembershipDto,nextActivity: freezed == nextActivity ? _self.nextActivity : nextActivity // ignore: cast_nullable_to_non_nullable
as TripNextActivityDto?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of TripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripMembershipDtoCopyWith<$Res> get membership {

  return $TripMembershipDtoCopyWith<$Res>(_self.membership, (value) {
    return _then(_self.copyWith(membership: value));
  });
}/// Create a copy of TripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripNextActivityDtoCopyWith<$Res>? get nextActivity {
    if (_self.nextActivity == null) {
    return null;
  }

  return $TripNextActivityDtoCopyWith<$Res>(_self.nextActivity!, (value) {
    return _then(_self.copyWith(nextActivity: value));
  });
}
}


/// @nodoc
mixin _$TripWillDeleteDto {

 bool get itinerary; int get activityCount; int get expenseCount; int get memoryCount; int get noteCount; int get pollCount;
/// Create a copy of TripWillDeleteDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripWillDeleteDtoCopyWith<TripWillDeleteDto> get copyWith => _$TripWillDeleteDtoCopyWithImpl<TripWillDeleteDto>(this as TripWillDeleteDto, _$identity);

  /// Serializes this TripWillDeleteDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripWillDeleteDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripWillDeleteDto&&(identical(other.itinerary, _this.itinerary) || other.itinerary == _this.itinerary)&&(identical(other.activityCount, _this.activityCount) || other.activityCount == _this.activityCount)&&(identical(other.expenseCount, _this.expenseCount) || other.expenseCount == _this.expenseCount)&&(identical(other.memoryCount, _this.memoryCount) || other.memoryCount == _this.memoryCount)&&(identical(other.noteCount, _this.noteCount) || other.noteCount == _this.noteCount)&&(identical(other.pollCount, _this.pollCount) || other.pollCount == _this.pollCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripWillDeleteDto;
  return Object.hash(runtimeType,_this.itinerary,_this.activityCount,_this.expenseCount,_this.memoryCount,_this.noteCount,_this.pollCount);
}

@override
String toString() {
  final _this = this as TripWillDeleteDto;
  return 'TripWillDeleteDto(itinerary: ${_this.itinerary}, activityCount: ${_this.activityCount}, expenseCount: ${_this.expenseCount}, memoryCount: ${_this.memoryCount}, noteCount: ${_this.noteCount}, pollCount: ${_this.pollCount})';
}


}

/// @nodoc
abstract mixin class $TripWillDeleteDtoCopyWith<$Res>  {
  factory $TripWillDeleteDtoCopyWith(TripWillDeleteDto value, $Res Function(TripWillDeleteDto) _then) = _$TripWillDeleteDtoCopyWithImpl;
@useResult
$Res call({
 bool itinerary, int activityCount, int expenseCount, int memoryCount, int noteCount, int pollCount
});




}
/// @nodoc
class _$TripWillDeleteDtoCopyWithImpl<$Res>
    implements $TripWillDeleteDtoCopyWith<$Res> {
  _$TripWillDeleteDtoCopyWithImpl(this._self, this._then);

  final TripWillDeleteDto _self;
  final $Res Function(TripWillDeleteDto) _then;

/// Create a copy of TripWillDeleteDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itinerary = null,Object? activityCount = null,Object? expenseCount = null,Object? memoryCount = null,Object? noteCount = null,Object? pollCount = null,}) {
  return _then(TripWillDeleteDto(
itinerary: null == itinerary ? _self.itinerary : itinerary // ignore: cast_nullable_to_non_nullable
as bool,activityCount: null == activityCount ? _self.activityCount : activityCount // ignore: cast_nullable_to_non_nullable
as int,expenseCount: null == expenseCount ? _self.expenseCount : expenseCount // ignore: cast_nullable_to_non_nullable
as int,memoryCount: null == memoryCount ? _self.memoryCount : memoryCount // ignore: cast_nullable_to_non_nullable
as int,noteCount: null == noteCount ? _self.noteCount : noteCount // ignore: cast_nullable_to_non_nullable
as int,pollCount: null == pollCount ? _self.pollCount : pollCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TripWillDeleteDto].
extension TripWillDeleteDtoPatterns on TripWillDeleteDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripWillDeleteDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripWillDeleteDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripWillDeleteDto value)  $default,){
final _that = this;
switch (_that) {
case _TripWillDeleteDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripWillDeleteDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripWillDeleteDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool itinerary,  int activityCount,  int expenseCount,  int memoryCount,  int noteCount,  int pollCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripWillDeleteDto() when $default != null:
return $default(_that.itinerary,_that.activityCount,_that.expenseCount,_that.memoryCount,_that.noteCount,_that.pollCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool itinerary,  int activityCount,  int expenseCount,  int memoryCount,  int noteCount,  int pollCount)  $default,) {final _that = this;
switch (_that) {
case _TripWillDeleteDto():
return $default(_that.itinerary,_that.activityCount,_that.expenseCount,_that.memoryCount,_that.noteCount,_that.pollCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool itinerary,  int activityCount,  int expenseCount,  int memoryCount,  int noteCount,  int pollCount)?  $default,) {final _that = this;
switch (_that) {
case _TripWillDeleteDto() when $default != null:
return $default(_that.itinerary,_that.activityCount,_that.expenseCount,_that.memoryCount,_that.noteCount,_that.pollCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripWillDeleteDto implements TripWillDeleteDto {
  const _TripWillDeleteDto({required this.itinerary, required this.activityCount, required this.expenseCount, required this.memoryCount, required this.noteCount, required this.pollCount});
  factory _TripWillDeleteDto.fromJson(Map<String, dynamic> json) => _$TripWillDeleteDtoFromJson(json);

@override final  bool itinerary;
@override final  int activityCount;
@override final  int expenseCount;
@override final  int memoryCount;
@override final  int noteCount;
@override final  int pollCount;

/// Create a copy of TripWillDeleteDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripWillDeleteDtoCopyWith<_TripWillDeleteDto> get copyWith => __$TripWillDeleteDtoCopyWithImpl<_TripWillDeleteDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripWillDeleteDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripWillDeleteDto&&(identical(other.itinerary, itinerary) || other.itinerary == itinerary)&&(identical(other.activityCount, activityCount) || other.activityCount == activityCount)&&(identical(other.expenseCount, expenseCount) || other.expenseCount == expenseCount)&&(identical(other.memoryCount, memoryCount) || other.memoryCount == memoryCount)&&(identical(other.noteCount, noteCount) || other.noteCount == noteCount)&&(identical(other.pollCount, pollCount) || other.pollCount == pollCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,itinerary,activityCount,expenseCount,memoryCount,noteCount,pollCount);
}

@override
String toString() {
    return 'TripWillDeleteDto(itinerary: $itinerary, activityCount: $activityCount, expenseCount: $expenseCount, memoryCount: $memoryCount, noteCount: $noteCount, pollCount: $pollCount)';
}


}

/// @nodoc
abstract mixin class _$TripWillDeleteDtoCopyWith<$Res> implements $TripWillDeleteDtoCopyWith<$Res> {
  factory _$TripWillDeleteDtoCopyWith(_TripWillDeleteDto value, $Res Function(_TripWillDeleteDto) _then) = __$TripWillDeleteDtoCopyWithImpl;
@override @useResult
$Res call({
 bool itinerary, int activityCount, int expenseCount, int memoryCount, int noteCount, int pollCount
});




}
/// @nodoc
class __$TripWillDeleteDtoCopyWithImpl<$Res>
    implements _$TripWillDeleteDtoCopyWith<$Res> {
  __$TripWillDeleteDtoCopyWithImpl(this._self, this._then);

  final _TripWillDeleteDto _self;
  final $Res Function(_TripWillDeleteDto) _then;

/// Create a copy of TripWillDeleteDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itinerary = null,Object? activityCount = null,Object? expenseCount = null,Object? memoryCount = null,Object? noteCount = null,Object? pollCount = null,}) {
  return _then(_TripWillDeleteDto(
itinerary: null == itinerary ? _self.itinerary : itinerary // ignore: cast_nullable_to_non_nullable
as bool,activityCount: null == activityCount ? _self.activityCount : activityCount // ignore: cast_nullable_to_non_nullable
as int,expenseCount: null == expenseCount ? _self.expenseCount : expenseCount // ignore: cast_nullable_to_non_nullable
as int,memoryCount: null == memoryCount ? _self.memoryCount : memoryCount // ignore: cast_nullable_to_non_nullable
as int,noteCount: null == noteCount ? _self.noteCount : noteCount // ignore: cast_nullable_to_non_nullable
as int,pollCount: null == pollCount ? _self.pollCount : pollCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$TripDeletionPreviewDto {

 String get tripId; TripWillDeleteDto get willDelete; int get otherMemberCount; bool get planningInProgress;
/// Create a copy of TripDeletionPreviewDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripDeletionPreviewDtoCopyWith<TripDeletionPreviewDto> get copyWith => _$TripDeletionPreviewDtoCopyWithImpl<TripDeletionPreviewDto>(this as TripDeletionPreviewDto, _$identity);

  /// Serializes this TripDeletionPreviewDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripDeletionPreviewDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripDeletionPreviewDto&&(identical(other.tripId, _this.tripId) || other.tripId == _this.tripId)&&(identical(other.willDelete, _this.willDelete) || other.willDelete == _this.willDelete)&&(identical(other.otherMemberCount, _this.otherMemberCount) || other.otherMemberCount == _this.otherMemberCount)&&(identical(other.planningInProgress, _this.planningInProgress) || other.planningInProgress == _this.planningInProgress));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripDeletionPreviewDto;
  return Object.hash(runtimeType,_this.tripId,_this.willDelete,_this.otherMemberCount,_this.planningInProgress);
}

@override
String toString() {
  final _this = this as TripDeletionPreviewDto;
  return 'TripDeletionPreviewDto(tripId: ${_this.tripId}, willDelete: ${_this.willDelete}, otherMemberCount: ${_this.otherMemberCount}, planningInProgress: ${_this.planningInProgress})';
}


}

/// @nodoc
abstract mixin class $TripDeletionPreviewDtoCopyWith<$Res>  {
  factory $TripDeletionPreviewDtoCopyWith(TripDeletionPreviewDto value, $Res Function(TripDeletionPreviewDto) _then) = _$TripDeletionPreviewDtoCopyWithImpl;
@useResult
$Res call({
 String tripId, TripWillDeleteDto willDelete, int otherMemberCount, bool planningInProgress
});


$TripWillDeleteDtoCopyWith<$Res> get willDelete;

}
/// @nodoc
class _$TripDeletionPreviewDtoCopyWithImpl<$Res>
    implements $TripDeletionPreviewDtoCopyWith<$Res> {
  _$TripDeletionPreviewDtoCopyWithImpl(this._self, this._then);

  final TripDeletionPreviewDto _self;
  final $Res Function(TripDeletionPreviewDto) _then;

/// Create a copy of TripDeletionPreviewDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tripId = null,Object? willDelete = null,Object? otherMemberCount = null,Object? planningInProgress = null,}) {
  return _then(TripDeletionPreviewDto(
tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,willDelete: null == willDelete ? _self.willDelete : willDelete // ignore: cast_nullable_to_non_nullable
as TripWillDeleteDto,otherMemberCount: null == otherMemberCount ? _self.otherMemberCount : otherMemberCount // ignore: cast_nullable_to_non_nullable
as int,planningInProgress: null == planningInProgress ? _self.planningInProgress : planningInProgress // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of TripDeletionPreviewDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripWillDeleteDtoCopyWith<$Res> get willDelete {

  return $TripWillDeleteDtoCopyWith<$Res>(_self.willDelete, (value) {
    return _then(_self.copyWith(willDelete: value));
  });
}
}


/// Adds pattern-matching-related methods to [TripDeletionPreviewDto].
extension TripDeletionPreviewDtoPatterns on TripDeletionPreviewDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripDeletionPreviewDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripDeletionPreviewDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripDeletionPreviewDto value)  $default,){
final _that = this;
switch (_that) {
case _TripDeletionPreviewDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripDeletionPreviewDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripDeletionPreviewDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String tripId,  TripWillDeleteDto willDelete,  int otherMemberCount,  bool planningInProgress)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripDeletionPreviewDto() when $default != null:
return $default(_that.tripId,_that.willDelete,_that.otherMemberCount,_that.planningInProgress);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String tripId,  TripWillDeleteDto willDelete,  int otherMemberCount,  bool planningInProgress)  $default,) {final _that = this;
switch (_that) {
case _TripDeletionPreviewDto():
return $default(_that.tripId,_that.willDelete,_that.otherMemberCount,_that.planningInProgress);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String tripId,  TripWillDeleteDto willDelete,  int otherMemberCount,  bool planningInProgress)?  $default,) {final _that = this;
switch (_that) {
case _TripDeletionPreviewDto() when $default != null:
return $default(_that.tripId,_that.willDelete,_that.otherMemberCount,_that.planningInProgress);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripDeletionPreviewDto implements TripDeletionPreviewDto {
  const _TripDeletionPreviewDto({required this.tripId, required this.willDelete, required this.otherMemberCount, required this.planningInProgress});
  factory _TripDeletionPreviewDto.fromJson(Map<String, dynamic> json) => _$TripDeletionPreviewDtoFromJson(json);

@override final  String tripId;
@override final  TripWillDeleteDto willDelete;
@override final  int otherMemberCount;
@override final  bool planningInProgress;

/// Create a copy of TripDeletionPreviewDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripDeletionPreviewDtoCopyWith<_TripDeletionPreviewDto> get copyWith => __$TripDeletionPreviewDtoCopyWithImpl<_TripDeletionPreviewDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripDeletionPreviewDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripDeletionPreviewDto&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.willDelete, willDelete) || other.willDelete == willDelete)&&(identical(other.otherMemberCount, otherMemberCount) || other.otherMemberCount == otherMemberCount)&&(identical(other.planningInProgress, planningInProgress) || other.planningInProgress == planningInProgress));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tripId,willDelete,otherMemberCount,planningInProgress);
}

@override
String toString() {
    return 'TripDeletionPreviewDto(tripId: $tripId, willDelete: $willDelete, otherMemberCount: $otherMemberCount, planningInProgress: $planningInProgress)';
}


}

/// @nodoc
abstract mixin class _$TripDeletionPreviewDtoCopyWith<$Res> implements $TripDeletionPreviewDtoCopyWith<$Res> {
  factory _$TripDeletionPreviewDtoCopyWith(_TripDeletionPreviewDto value, $Res Function(_TripDeletionPreviewDto) _then) = __$TripDeletionPreviewDtoCopyWithImpl;
@override @useResult
$Res call({
 String tripId, TripWillDeleteDto willDelete, int otherMemberCount, bool planningInProgress
});


@override $TripWillDeleteDtoCopyWith<$Res> get willDelete;

}
/// @nodoc
class __$TripDeletionPreviewDtoCopyWithImpl<$Res>
    implements _$TripDeletionPreviewDtoCopyWith<$Res> {
  __$TripDeletionPreviewDtoCopyWithImpl(this._self, this._then);

  final _TripDeletionPreviewDto _self;
  final $Res Function(_TripDeletionPreviewDto) _then;

/// Create a copy of TripDeletionPreviewDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tripId = null,Object? willDelete = null,Object? otherMemberCount = null,Object? planningInProgress = null,}) {
  return _then(_TripDeletionPreviewDto(
tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,willDelete: null == willDelete ? _self.willDelete : willDelete // ignore: cast_nullable_to_non_nullable
as TripWillDeleteDto,otherMemberCount: null == otherMemberCount ? _self.otherMemberCount : otherMemberCount // ignore: cast_nullable_to_non_nullable
as int,planningInProgress: null == planningInProgress ? _self.planningInProgress : planningInProgress // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of TripDeletionPreviewDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripWillDeleteDtoCopyWith<$Res> get willDelete {

  return $TripWillDeleteDtoCopyWith<$Res>(_self.willDelete, (value) {
    return _then(_self.copyWith(willDelete: value));
  });
}
}


/// @nodoc
mixin _$TripDeletedDto {

 String get id; String get deletedAt;
/// Create a copy of TripDeletedDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripDeletedDtoCopyWith<TripDeletedDto> get copyWith => _$TripDeletedDtoCopyWithImpl<TripDeletedDto>(this as TripDeletedDto, _$identity);

  /// Serializes this TripDeletedDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripDeletedDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripDeletedDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripDeletedDto;
  return Object.hash(runtimeType,_this.id,_this.deletedAt);
}

@override
String toString() {
  final _this = this as TripDeletedDto;
  return 'TripDeletedDto(id: ${_this.id}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $TripDeletedDtoCopyWith<$Res>  {
  factory $TripDeletedDtoCopyWith(TripDeletedDto value, $Res Function(TripDeletedDto) _then) = _$TripDeletedDtoCopyWithImpl;
@useResult
$Res call({
 String id, String deletedAt
});




}
/// @nodoc
class _$TripDeletedDtoCopyWithImpl<$Res>
    implements $TripDeletedDtoCopyWith<$Res> {
  _$TripDeletedDtoCopyWithImpl(this._self, this._then);

  final TripDeletedDto _self;
  final $Res Function(TripDeletedDto) _then;

/// Create a copy of TripDeletedDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? deletedAt = null,}) {
  return _then(TripDeletedDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,deletedAt: null == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TripDeletedDto].
extension TripDeletedDtoPatterns on TripDeletedDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripDeletedDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripDeletedDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripDeletedDto value)  $default,){
final _that = this;
switch (_that) {
case _TripDeletedDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripDeletedDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripDeletedDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripDeletedDto() when $default != null:
return $default(_that.id,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String deletedAt)  $default,) {final _that = this;
switch (_that) {
case _TripDeletedDto():
return $default(_that.id,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _TripDeletedDto() when $default != null:
return $default(_that.id,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripDeletedDto implements TripDeletedDto {
  const _TripDeletedDto({required this.id, required this.deletedAt});
  factory _TripDeletedDto.fromJson(Map<String, dynamic> json) => _$TripDeletedDtoFromJson(json);

@override final  String id;
@override final  String deletedAt;

/// Create a copy of TripDeletedDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripDeletedDtoCopyWith<_TripDeletedDto> get copyWith => __$TripDeletedDtoCopyWithImpl<_TripDeletedDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripDeletedDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripDeletedDto&&(identical(other.id, id) || other.id == id)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,deletedAt);
}

@override
String toString() {
    return 'TripDeletedDto(id: $id, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$TripDeletedDtoCopyWith<$Res> implements $TripDeletedDtoCopyWith<$Res> {
  factory _$TripDeletedDtoCopyWith(_TripDeletedDto value, $Res Function(_TripDeletedDto) _then) = __$TripDeletedDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String deletedAt
});




}
/// @nodoc
class __$TripDeletedDtoCopyWithImpl<$Res>
    implements _$TripDeletedDtoCopyWith<$Res> {
  __$TripDeletedDtoCopyWithImpl(this._self, this._then);

  final _TripDeletedDto _self;
  final $Res Function(_TripDeletedDto) _then;

/// Create a copy of TripDeletedDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? deletedAt = null,}) {
  return _then(_TripDeletedDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,deletedAt: null == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TripPaginationDto {

 int get limit; int get offset; int get total;
/// Create a copy of TripPaginationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripPaginationDtoCopyWith<TripPaginationDto> get copyWith => _$TripPaginationDtoCopyWithImpl<TripPaginationDto>(this as TripPaginationDto, _$identity);

  /// Serializes this TripPaginationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripPaginationDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripPaginationDto&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.offset, _this.offset) || other.offset == _this.offset)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripPaginationDto;
  return Object.hash(runtimeType,_this.limit,_this.offset,_this.total);
}

@override
String toString() {
  final _this = this as TripPaginationDto;
  return 'TripPaginationDto(limit: ${_this.limit}, offset: ${_this.offset}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $TripPaginationDtoCopyWith<$Res>  {
  factory $TripPaginationDtoCopyWith(TripPaginationDto value, $Res Function(TripPaginationDto) _then) = _$TripPaginationDtoCopyWithImpl;
@useResult
$Res call({
 int limit, int offset, int total
});




}
/// @nodoc
class _$TripPaginationDtoCopyWithImpl<$Res>
    implements $TripPaginationDtoCopyWith<$Res> {
  _$TripPaginationDtoCopyWithImpl(this._self, this._then);

  final TripPaginationDto _self;
  final $Res Function(TripPaginationDto) _then;

/// Create a copy of TripPaginationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? limit = null,Object? offset = null,Object? total = null,}) {
  return _then(TripPaginationDto(
limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TripPaginationDto].
extension TripPaginationDtoPatterns on TripPaginationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripPaginationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripPaginationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripPaginationDto value)  $default,){
final _that = this;
switch (_that) {
case _TripPaginationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripPaginationDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripPaginationDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int limit,  int offset,  int total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripPaginationDto() when $default != null:
return $default(_that.limit,_that.offset,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int limit,  int offset,  int total)  $default,) {final _that = this;
switch (_that) {
case _TripPaginationDto():
return $default(_that.limit,_that.offset,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int limit,  int offset,  int total)?  $default,) {final _that = this;
switch (_that) {
case _TripPaginationDto() when $default != null:
return $default(_that.limit,_that.offset,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripPaginationDto implements TripPaginationDto {
  const _TripPaginationDto({required this.limit, required this.offset, required this.total});
  factory _TripPaginationDto.fromJson(Map<String, dynamic> json) => _$TripPaginationDtoFromJson(json);

@override final  int limit;
@override final  int offset;
@override final  int total;

/// Create a copy of TripPaginationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripPaginationDtoCopyWith<_TripPaginationDto> get copyWith => __$TripPaginationDtoCopyWithImpl<_TripPaginationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripPaginationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripPaginationDto&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.offset, offset) || other.offset == offset)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,limit,offset,total);
}

@override
String toString() {
    return 'TripPaginationDto(limit: $limit, offset: $offset, total: $total)';
}


}

/// @nodoc
abstract mixin class _$TripPaginationDtoCopyWith<$Res> implements $TripPaginationDtoCopyWith<$Res> {
  factory _$TripPaginationDtoCopyWith(_TripPaginationDto value, $Res Function(_TripPaginationDto) _then) = __$TripPaginationDtoCopyWithImpl;
@override @useResult
$Res call({
 int limit, int offset, int total
});




}
/// @nodoc
class __$TripPaginationDtoCopyWithImpl<$Res>
    implements _$TripPaginationDtoCopyWith<$Res> {
  __$TripPaginationDtoCopyWithImpl(this._self, this._then);

  final _TripPaginationDto _self;
  final $Res Function(_TripPaginationDto) _then;

/// Create a copy of TripPaginationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? limit = null,Object? offset = null,Object? total = null,}) {
  return _then(_TripPaginationDto(
limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$TripCountsDto {

 int get ongoing; int get upcoming; int get past;
/// Create a copy of TripCountsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripCountsDtoCopyWith<TripCountsDto> get copyWith => _$TripCountsDtoCopyWithImpl<TripCountsDto>(this as TripCountsDto, _$identity);

  /// Serializes this TripCountsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripCountsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripCountsDto&&(identical(other.ongoing, _this.ongoing) || other.ongoing == _this.ongoing)&&(identical(other.upcoming, _this.upcoming) || other.upcoming == _this.upcoming)&&(identical(other.past, _this.past) || other.past == _this.past));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripCountsDto;
  return Object.hash(runtimeType,_this.ongoing,_this.upcoming,_this.past);
}

@override
String toString() {
  final _this = this as TripCountsDto;
  return 'TripCountsDto(ongoing: ${_this.ongoing}, upcoming: ${_this.upcoming}, past: ${_this.past})';
}


}

/// @nodoc
abstract mixin class $TripCountsDtoCopyWith<$Res>  {
  factory $TripCountsDtoCopyWith(TripCountsDto value, $Res Function(TripCountsDto) _then) = _$TripCountsDtoCopyWithImpl;
@useResult
$Res call({
 int ongoing, int upcoming, int past
});




}
/// @nodoc
class _$TripCountsDtoCopyWithImpl<$Res>
    implements $TripCountsDtoCopyWith<$Res> {
  _$TripCountsDtoCopyWithImpl(this._self, this._then);

  final TripCountsDto _self;
  final $Res Function(TripCountsDto) _then;

/// Create a copy of TripCountsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ongoing = null,Object? upcoming = null,Object? past = null,}) {
  return _then(TripCountsDto(
ongoing: null == ongoing ? _self.ongoing : ongoing // ignore: cast_nullable_to_non_nullable
as int,upcoming: null == upcoming ? _self.upcoming : upcoming // ignore: cast_nullable_to_non_nullable
as int,past: null == past ? _self.past : past // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TripCountsDto].
extension TripCountsDtoPatterns on TripCountsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripCountsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripCountsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripCountsDto value)  $default,){
final _that = this;
switch (_that) {
case _TripCountsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripCountsDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripCountsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int ongoing,  int upcoming,  int past)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripCountsDto() when $default != null:
return $default(_that.ongoing,_that.upcoming,_that.past);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int ongoing,  int upcoming,  int past)  $default,) {final _that = this;
switch (_that) {
case _TripCountsDto():
return $default(_that.ongoing,_that.upcoming,_that.past);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int ongoing,  int upcoming,  int past)?  $default,) {final _that = this;
switch (_that) {
case _TripCountsDto() when $default != null:
return $default(_that.ongoing,_that.upcoming,_that.past);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripCountsDto implements TripCountsDto {
  const _TripCountsDto({required this.ongoing, required this.upcoming, required this.past});
  factory _TripCountsDto.fromJson(Map<String, dynamic> json) => _$TripCountsDtoFromJson(json);

@override final  int ongoing;
@override final  int upcoming;
@override final  int past;

/// Create a copy of TripCountsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripCountsDtoCopyWith<_TripCountsDto> get copyWith => __$TripCountsDtoCopyWithImpl<_TripCountsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripCountsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripCountsDto&&(identical(other.ongoing, ongoing) || other.ongoing == ongoing)&&(identical(other.upcoming, upcoming) || other.upcoming == upcoming)&&(identical(other.past, past) || other.past == past));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ongoing,upcoming,past);
}

@override
String toString() {
    return 'TripCountsDto(ongoing: $ongoing, upcoming: $upcoming, past: $past)';
}


}

/// @nodoc
abstract mixin class _$TripCountsDtoCopyWith<$Res> implements $TripCountsDtoCopyWith<$Res> {
  factory _$TripCountsDtoCopyWith(_TripCountsDto value, $Res Function(_TripCountsDto) _then) = __$TripCountsDtoCopyWithImpl;
@override @useResult
$Res call({
 int ongoing, int upcoming, int past
});




}
/// @nodoc
class __$TripCountsDtoCopyWithImpl<$Res>
    implements _$TripCountsDtoCopyWith<$Res> {
  __$TripCountsDtoCopyWithImpl(this._self, this._then);

  final _TripCountsDto _self;
  final $Res Function(_TripCountsDto) _then;

/// Create a copy of TripCountsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ongoing = null,Object? upcoming = null,Object? past = null,}) {
  return _then(_TripCountsDto(
ongoing: null == ongoing ? _self.ongoing : ongoing // ignore: cast_nullable_to_non_nullable
as int,upcoming: null == upcoming ? _self.upcoming : upcoming // ignore: cast_nullable_to_non_nullable
as int,past: null == past ? _self.past : past // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$TripListEnvelopeDto {

 bool get success; List<TripSummaryDto> get data; TripPaginationDto get pagination; TripCountsDto get counts;
/// Create a copy of TripListEnvelopeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripListEnvelopeDtoCopyWith<TripListEnvelopeDto> get copyWith => _$TripListEnvelopeDtoCopyWithImpl<TripListEnvelopeDto>(this as TripListEnvelopeDto, _$identity);

  /// Serializes this TripListEnvelopeDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripListEnvelopeDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripListEnvelopeDto&&(identical(other.success, _this.success) || other.success == _this.success)&&const DeepCollectionEquality().equals(other.data, _this.data)&&(identical(other.pagination, _this.pagination) || other.pagination == _this.pagination)&&(identical(other.counts, _this.counts) || other.counts == _this.counts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripListEnvelopeDto;
  return Object.hash(runtimeType,_this.success,const DeepCollectionEquality().hash(_this.data),_this.pagination,_this.counts);
}

@override
String toString() {
  final _this = this as TripListEnvelopeDto;
  return 'TripListEnvelopeDto(success: ${_this.success}, data: ${_this.data}, pagination: ${_this.pagination}, counts: ${_this.counts})';
}


}

/// @nodoc
abstract mixin class $TripListEnvelopeDtoCopyWith<$Res>  {
  factory $TripListEnvelopeDtoCopyWith(TripListEnvelopeDto value, $Res Function(TripListEnvelopeDto) _then) = _$TripListEnvelopeDtoCopyWithImpl;
@useResult
$Res call({
 bool success, List<TripSummaryDto> data, TripPaginationDto pagination, TripCountsDto counts
});


$TripPaginationDtoCopyWith<$Res> get pagination;$TripCountsDtoCopyWith<$Res> get counts;

}
/// @nodoc
class _$TripListEnvelopeDtoCopyWithImpl<$Res>
    implements $TripListEnvelopeDtoCopyWith<$Res> {
  _$TripListEnvelopeDtoCopyWithImpl(this._self, this._then);

  final TripListEnvelopeDto _self;
  final $Res Function(TripListEnvelopeDto) _then;

/// Create a copy of TripListEnvelopeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? success = null,Object? data = null,Object? pagination = null,Object? counts = null,}) {
  return _then(TripListEnvelopeDto(
success: null == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<TripSummaryDto>,pagination: null == pagination ? _self.pagination : pagination // ignore: cast_nullable_to_non_nullable
as TripPaginationDto,counts: null == counts ? _self.counts : counts // ignore: cast_nullable_to_non_nullable
as TripCountsDto,
  ));
}
/// Create a copy of TripListEnvelopeDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripPaginationDtoCopyWith<$Res> get pagination {

  return $TripPaginationDtoCopyWith<$Res>(_self.pagination, (value) {
    return _then(_self.copyWith(pagination: value));
  });
}/// Create a copy of TripListEnvelopeDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripCountsDtoCopyWith<$Res> get counts {

  return $TripCountsDtoCopyWith<$Res>(_self.counts, (value) {
    return _then(_self.copyWith(counts: value));
  });
}
}


/// Adds pattern-matching-related methods to [TripListEnvelopeDto].
extension TripListEnvelopeDtoPatterns on TripListEnvelopeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripListEnvelopeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripListEnvelopeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripListEnvelopeDto value)  $default,){
final _that = this;
switch (_that) {
case _TripListEnvelopeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripListEnvelopeDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripListEnvelopeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool success,  List<TripSummaryDto> data,  TripPaginationDto pagination,  TripCountsDto counts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripListEnvelopeDto() when $default != null:
return $default(_that.success,_that.data,_that.pagination,_that.counts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool success,  List<TripSummaryDto> data,  TripPaginationDto pagination,  TripCountsDto counts)  $default,) {final _that = this;
switch (_that) {
case _TripListEnvelopeDto():
return $default(_that.success,_that.data,_that.pagination,_that.counts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool success,  List<TripSummaryDto> data,  TripPaginationDto pagination,  TripCountsDto counts)?  $default,) {final _that = this;
switch (_that) {
case _TripListEnvelopeDto() when $default != null:
return $default(_that.success,_that.data,_that.pagination,_that.counts);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripListEnvelopeDto implements TripListEnvelopeDto {
  const _TripListEnvelopeDto({required this.success, required  List<TripSummaryDto> data, required this.pagination, required this.counts}): _data = data;
  factory _TripListEnvelopeDto.fromJson(Map<String, dynamic> json) => _$TripListEnvelopeDtoFromJson(json);

@override final  bool success;
 final  List<TripSummaryDto> _data;
@override List<TripSummaryDto> get data {
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_data);
}

@override final  TripPaginationDto pagination;
@override final  TripCountsDto counts;

/// Create a copy of TripListEnvelopeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripListEnvelopeDtoCopyWith<_TripListEnvelopeDto> get copyWith => __$TripListEnvelopeDtoCopyWithImpl<_TripListEnvelopeDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripListEnvelopeDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripListEnvelopeDto&&(identical(other.success, success) || other.success == success)&&const DeepCollectionEquality().equals(other.data, _data)&&(identical(other.pagination, pagination) || other.pagination == pagination)&&(identical(other.counts, counts) || other.counts == counts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,success,const DeepCollectionEquality().hash(_data),pagination,counts);
}

@override
String toString() {
    return 'TripListEnvelopeDto(success: $success, data: $data, pagination: $pagination, counts: $counts)';
}


}

/// @nodoc
abstract mixin class _$TripListEnvelopeDtoCopyWith<$Res> implements $TripListEnvelopeDtoCopyWith<$Res> {
  factory _$TripListEnvelopeDtoCopyWith(_TripListEnvelopeDto value, $Res Function(_TripListEnvelopeDto) _then) = __$TripListEnvelopeDtoCopyWithImpl;
@override @useResult
$Res call({
 bool success, List<TripSummaryDto> data, TripPaginationDto pagination, TripCountsDto counts
});


@override $TripPaginationDtoCopyWith<$Res> get pagination;@override $TripCountsDtoCopyWith<$Res> get counts;

}
/// @nodoc
class __$TripListEnvelopeDtoCopyWithImpl<$Res>
    implements _$TripListEnvelopeDtoCopyWith<$Res> {
  __$TripListEnvelopeDtoCopyWithImpl(this._self, this._then);

  final _TripListEnvelopeDto _self;
  final $Res Function(_TripListEnvelopeDto) _then;

/// Create a copy of TripListEnvelopeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? success = null,Object? data = null,Object? pagination = null,Object? counts = null,}) {
  return _then(_TripListEnvelopeDto(
success: null == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool,data: null == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<TripSummaryDto>,pagination: null == pagination ? _self.pagination : pagination // ignore: cast_nullable_to_non_nullable
as TripPaginationDto,counts: null == counts ? _self.counts : counts // ignore: cast_nullable_to_non_nullable
as TripCountsDto,
  ));
}

/// Create a copy of TripListEnvelopeDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripPaginationDtoCopyWith<$Res> get pagination {

  return $TripPaginationDtoCopyWith<$Res>(_self.pagination, (value) {
    return _then(_self.copyWith(pagination: value));
  });
}/// Create a copy of TripListEnvelopeDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripCountsDtoCopyWith<$Res> get counts {

  return $TripCountsDtoCopyWith<$Res>(_self.counts, (value) {
    return _then(_self.copyWith(counts: value));
  });
}
}

// dart format on
