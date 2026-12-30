// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trip_share_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TripShareDto {

 String get tripId; String? get sharedTripId; String get level; String? get linkUrl; bool get showDates; bool get showCost; String? get caption; String? get publishedAt; String? get updatedAt;
/// Create a copy of TripShareDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripShareDtoCopyWith<TripShareDto> get copyWith => _$TripShareDtoCopyWithImpl<TripShareDto>(this as TripShareDto, _$identity);

  /// Serializes this TripShareDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripShareDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripShareDto&&(identical(other.tripId, _this.tripId) || other.tripId == _this.tripId)&&(identical(other.sharedTripId, _this.sharedTripId) || other.sharedTripId == _this.sharedTripId)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.linkUrl, _this.linkUrl) || other.linkUrl == _this.linkUrl)&&(identical(other.showDates, _this.showDates) || other.showDates == _this.showDates)&&(identical(other.showCost, _this.showCost) || other.showCost == _this.showCost)&&(identical(other.caption, _this.caption) || other.caption == _this.caption)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripShareDto;
  return Object.hash(runtimeType,_this.tripId,_this.sharedTripId,_this.level,_this.linkUrl,_this.showDates,_this.showCost,_this.caption,_this.publishedAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as TripShareDto;
  return 'TripShareDto(tripId: ${_this.tripId}, sharedTripId: ${_this.sharedTripId}, level: ${_this.level}, linkUrl: ${_this.linkUrl}, showDates: ${_this.showDates}, showCost: ${_this.showCost}, caption: ${_this.caption}, publishedAt: ${_this.publishedAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $TripShareDtoCopyWith<$Res>  {
  factory $TripShareDtoCopyWith(TripShareDto value, $Res Function(TripShareDto) _then) = _$TripShareDtoCopyWithImpl;
@useResult
$Res call({
 String tripId, String? sharedTripId, String level, String? linkUrl, bool showDates, bool showCost, String? caption, String? publishedAt, String? updatedAt
});




}
/// @nodoc
class _$TripShareDtoCopyWithImpl<$Res>
    implements $TripShareDtoCopyWith<$Res> {
  _$TripShareDtoCopyWithImpl(this._self, this._then);

  final TripShareDto _self;
  final $Res Function(TripShareDto) _then;

/// Create a copy of TripShareDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tripId = null,Object? sharedTripId = freezed,Object? level = null,Object? linkUrl = freezed,Object? showDates = null,Object? showCost = null,Object? caption = freezed,Object? publishedAt = freezed,Object? updatedAt = freezed,}) {
  return _then(TripShareDto(
tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,sharedTripId: freezed == sharedTripId ? _self.sharedTripId : sharedTripId // ignore: cast_nullable_to_non_nullable
as String?,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as String,linkUrl: freezed == linkUrl ? _self.linkUrl : linkUrl // ignore: cast_nullable_to_non_nullable
as String?,showDates: null == showDates ? _self.showDates : showDates // ignore: cast_nullable_to_non_nullable
as bool,showCost: null == showCost ? _self.showCost : showCost // ignore: cast_nullable_to_non_nullable
as bool,caption: freezed == caption ? _self.caption : caption // ignore: cast_nullable_to_non_nullable
as String?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TripShareDto].
extension TripShareDtoPatterns on TripShareDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripShareDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripShareDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripShareDto value)  $default,){
final _that = this;
switch (_that) {
case _TripShareDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripShareDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripShareDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String tripId,  String? sharedTripId,  String level,  String? linkUrl,  bool showDates,  bool showCost,  String? caption,  String? publishedAt,  String? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripShareDto() when $default != null:
return $default(_that.tripId,_that.sharedTripId,_that.level,_that.linkUrl,_that.showDates,_that.showCost,_that.caption,_that.publishedAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String tripId,  String? sharedTripId,  String level,  String? linkUrl,  bool showDates,  bool showCost,  String? caption,  String? publishedAt,  String? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _TripShareDto():
return $default(_that.tripId,_that.sharedTripId,_that.level,_that.linkUrl,_that.showDates,_that.showCost,_that.caption,_that.publishedAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String tripId,  String? sharedTripId,  String level,  String? linkUrl,  bool showDates,  bool showCost,  String? caption,  String? publishedAt,  String? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _TripShareDto() when $default != null:
return $default(_that.tripId,_that.sharedTripId,_that.level,_that.linkUrl,_that.showDates,_that.showCost,_that.caption,_that.publishedAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripShareDto implements TripShareDto {
  const _TripShareDto({required this.tripId, this.sharedTripId, required this.level, this.linkUrl, required this.showDates, required this.showCost, this.caption, this.publishedAt, this.updatedAt});
  factory _TripShareDto.fromJson(Map<String, dynamic> json) => _$TripShareDtoFromJson(json);

@override final  String tripId;
@override final  String? sharedTripId;
@override final  String level;
@override final  String? linkUrl;
@override final  bool showDates;
@override final  bool showCost;
@override final  String? caption;
@override final  String? publishedAt;
@override final  String? updatedAt;

/// Create a copy of TripShareDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripShareDtoCopyWith<_TripShareDto> get copyWith => __$TripShareDtoCopyWithImpl<_TripShareDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripShareDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripShareDto&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.sharedTripId, sharedTripId) || other.sharedTripId == sharedTripId)&&(identical(other.level, level) || other.level == level)&&(identical(other.linkUrl, linkUrl) || other.linkUrl == linkUrl)&&(identical(other.showDates, showDates) || other.showDates == showDates)&&(identical(other.showCost, showCost) || other.showCost == showCost)&&(identical(other.caption, caption) || other.caption == caption)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tripId,sharedTripId,level,linkUrl,showDates,showCost,caption,publishedAt,updatedAt);
}

@override
String toString() {
    return 'TripShareDto(tripId: $tripId, sharedTripId: $sharedTripId, level: $level, linkUrl: $linkUrl, showDates: $showDates, showCost: $showCost, caption: $caption, publishedAt: $publishedAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$TripShareDtoCopyWith<$Res> implements $TripShareDtoCopyWith<$Res> {
  factory _$TripShareDtoCopyWith(_TripShareDto value, $Res Function(_TripShareDto) _then) = __$TripShareDtoCopyWithImpl;
@override @useResult
$Res call({
 String tripId, String? sharedTripId, String level, String? linkUrl, bool showDates, bool showCost, String? caption, String? publishedAt, String? updatedAt
});




}
/// @nodoc
class __$TripShareDtoCopyWithImpl<$Res>
    implements _$TripShareDtoCopyWith<$Res> {
  __$TripShareDtoCopyWithImpl(this._self, this._then);

  final _TripShareDto _self;
  final $Res Function(_TripShareDto) _then;

/// Create a copy of TripShareDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tripId = null,Object? sharedTripId = freezed,Object? level = null,Object? linkUrl = freezed,Object? showDates = null,Object? showCost = null,Object? caption = freezed,Object? publishedAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_TripShareDto(
tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,sharedTripId: freezed == sharedTripId ? _self.sharedTripId : sharedTripId // ignore: cast_nullable_to_non_nullable
as String?,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as String,linkUrl: freezed == linkUrl ? _self.linkUrl : linkUrl // ignore: cast_nullable_to_non_nullable
as String?,showDates: null == showDates ? _self.showDates : showDates // ignore: cast_nullable_to_non_nullable
as bool,showCost: null == showCost ? _self.showCost : showCost // ignore: cast_nullable_to_non_nullable
as bool,caption: freezed == caption ? _self.caption : caption // ignore: cast_nullable_to_non_nullable
as String?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$MyTripShareDto {

 String get tripId; String get sharedTripId; String get level;
/// Create a copy of MyTripShareDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyTripShareDtoCopyWith<MyTripShareDto> get copyWith => _$MyTripShareDtoCopyWithImpl<MyTripShareDto>(this as MyTripShareDto, _$identity);

  /// Serializes this MyTripShareDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MyTripShareDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyTripShareDto&&(identical(other.tripId, _this.tripId) || other.tripId == _this.tripId)&&(identical(other.sharedTripId, _this.sharedTripId) || other.sharedTripId == _this.sharedTripId)&&(identical(other.level, _this.level) || other.level == _this.level));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MyTripShareDto;
  return Object.hash(runtimeType,_this.tripId,_this.sharedTripId,_this.level);
}

@override
String toString() {
  final _this = this as MyTripShareDto;
  return 'MyTripShareDto(tripId: ${_this.tripId}, sharedTripId: ${_this.sharedTripId}, level: ${_this.level})';
}


}

/// @nodoc
abstract mixin class $MyTripShareDtoCopyWith<$Res>  {
  factory $MyTripShareDtoCopyWith(MyTripShareDto value, $Res Function(MyTripShareDto) _then) = _$MyTripShareDtoCopyWithImpl;
@useResult
$Res call({
 String tripId, String sharedTripId, String level
});




}
/// @nodoc
class _$MyTripShareDtoCopyWithImpl<$Res>
    implements $MyTripShareDtoCopyWith<$Res> {
  _$MyTripShareDtoCopyWithImpl(this._self, this._then);

  final MyTripShareDto _self;
  final $Res Function(MyTripShareDto) _then;

/// Create a copy of MyTripShareDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tripId = null,Object? sharedTripId = null,Object? level = null,}) {
  return _then(MyTripShareDto(
tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,sharedTripId: null == sharedTripId ? _self.sharedTripId : sharedTripId // ignore: cast_nullable_to_non_nullable
as String,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MyTripShareDto].
extension MyTripShareDtoPatterns on MyTripShareDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyTripShareDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyTripShareDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyTripShareDto value)  $default,){
final _that = this;
switch (_that) {
case _MyTripShareDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyTripShareDto value)?  $default,){
final _that = this;
switch (_that) {
case _MyTripShareDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String tripId,  String sharedTripId,  String level)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyTripShareDto() when $default != null:
return $default(_that.tripId,_that.sharedTripId,_that.level);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String tripId,  String sharedTripId,  String level)  $default,) {final _that = this;
switch (_that) {
case _MyTripShareDto():
return $default(_that.tripId,_that.sharedTripId,_that.level);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String tripId,  String sharedTripId,  String level)?  $default,) {final _that = this;
switch (_that) {
case _MyTripShareDto() when $default != null:
return $default(_that.tripId,_that.sharedTripId,_that.level);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MyTripShareDto implements MyTripShareDto {
  const _MyTripShareDto({required this.tripId, required this.sharedTripId, required this.level});
  factory _MyTripShareDto.fromJson(Map<String, dynamic> json) => _$MyTripShareDtoFromJson(json);

@override final  String tripId;
@override final  String sharedTripId;
@override final  String level;

/// Create a copy of MyTripShareDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyTripShareDtoCopyWith<_MyTripShareDto> get copyWith => __$MyTripShareDtoCopyWithImpl<_MyTripShareDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MyTripShareDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyTripShareDto&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.sharedTripId, sharedTripId) || other.sharedTripId == sharedTripId)&&(identical(other.level, level) || other.level == level));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tripId,sharedTripId,level);
}

@override
String toString() {
    return 'MyTripShareDto(tripId: $tripId, sharedTripId: $sharedTripId, level: $level)';
}


}

/// @nodoc
abstract mixin class _$MyTripShareDtoCopyWith<$Res> implements $MyTripShareDtoCopyWith<$Res> {
  factory _$MyTripShareDtoCopyWith(_MyTripShareDto value, $Res Function(_MyTripShareDto) _then) = __$MyTripShareDtoCopyWithImpl;
@override @useResult
$Res call({
 String tripId, String sharedTripId, String level
});




}
/// @nodoc
class __$MyTripShareDtoCopyWithImpl<$Res>
    implements _$MyTripShareDtoCopyWith<$Res> {
  __$MyTripShareDtoCopyWithImpl(this._self, this._then);

  final _MyTripShareDto _self;
  final $Res Function(_MyTripShareDto) _then;

/// Create a copy of MyTripShareDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tripId = null,Object? sharedTripId = null,Object? level = null,}) {
  return _then(_MyTripShareDto(
tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,sharedTripId: null == sharedTripId ? _self.sharedTripId : sharedTripId // ignore: cast_nullable_to_non_nullable
as String,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
