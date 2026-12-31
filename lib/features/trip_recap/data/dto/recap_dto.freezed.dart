// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recap_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RecapMapDto {

 int get itineraryVersion; String? get polylineEncoding; List<RecapMapDayDto> get days;
/// Create a copy of RecapMapDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecapMapDtoCopyWith<RecapMapDto> get copyWith => _$RecapMapDtoCopyWithImpl<RecapMapDto>(this as RecapMapDto, _$identity);

  /// Serializes this RecapMapDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecapMapDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecapMapDto&&(identical(other.itineraryVersion, _this.itineraryVersion) || other.itineraryVersion == _this.itineraryVersion)&&(identical(other.polylineEncoding, _this.polylineEncoding) || other.polylineEncoding == _this.polylineEncoding)&&const DeepCollectionEquality().equals(other.days, _this.days));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecapMapDto;
  return Object.hash(runtimeType,_this.itineraryVersion,_this.polylineEncoding,const DeepCollectionEquality().hash(_this.days));
}

@override
String toString() {
  final _this = this as RecapMapDto;
  return 'RecapMapDto(itineraryVersion: ${_this.itineraryVersion}, polylineEncoding: ${_this.polylineEncoding}, days: ${_this.days})';
}


}

/// @nodoc
abstract mixin class $RecapMapDtoCopyWith<$Res>  {
  factory $RecapMapDtoCopyWith(RecapMapDto value, $Res Function(RecapMapDto) _then) = _$RecapMapDtoCopyWithImpl;
@useResult
$Res call({
 int itineraryVersion, String? polylineEncoding, List<RecapMapDayDto> days
});




}
/// @nodoc
class _$RecapMapDtoCopyWithImpl<$Res>
    implements $RecapMapDtoCopyWith<$Res> {
  _$RecapMapDtoCopyWithImpl(this._self, this._then);

  final RecapMapDto _self;
  final $Res Function(RecapMapDto) _then;

/// Create a copy of RecapMapDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itineraryVersion = null,Object? polylineEncoding = freezed,Object? days = null,}) {
  return _then(RecapMapDto(
itineraryVersion: null == itineraryVersion ? _self.itineraryVersion : itineraryVersion // ignore: cast_nullable_to_non_nullable
as int,polylineEncoding: freezed == polylineEncoding ? _self.polylineEncoding : polylineEncoding // ignore: cast_nullable_to_non_nullable
as String?,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<RecapMapDayDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [RecapMapDto].
extension RecapMapDtoPatterns on RecapMapDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecapMapDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecapMapDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecapMapDto value)  $default,){
final _that = this;
switch (_that) {
case _RecapMapDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecapMapDto value)?  $default,){
final _that = this;
switch (_that) {
case _RecapMapDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int itineraryVersion,  String? polylineEncoding,  List<RecapMapDayDto> days)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecapMapDto() when $default != null:
return $default(_that.itineraryVersion,_that.polylineEncoding,_that.days);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int itineraryVersion,  String? polylineEncoding,  List<RecapMapDayDto> days)  $default,) {final _that = this;
switch (_that) {
case _RecapMapDto():
return $default(_that.itineraryVersion,_that.polylineEncoding,_that.days);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int itineraryVersion,  String? polylineEncoding,  List<RecapMapDayDto> days)?  $default,) {final _that = this;
switch (_that) {
case _RecapMapDto() when $default != null:
return $default(_that.itineraryVersion,_that.polylineEncoding,_that.days);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecapMapDto implements RecapMapDto {
  const _RecapMapDto({required this.itineraryVersion, this.polylineEncoding,  List<RecapMapDayDto> days = const <RecapMapDayDto>[]}): _days = days;
  factory _RecapMapDto.fromJson(Map<String, dynamic> json) => _$RecapMapDtoFromJson(json);

@override final  int itineraryVersion;
@override final  String? polylineEncoding;
 final  List<RecapMapDayDto> _days;
@override@JsonKey() List<RecapMapDayDto> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}


/// Create a copy of RecapMapDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecapMapDtoCopyWith<_RecapMapDto> get copyWith => __$RecapMapDtoCopyWithImpl<_RecapMapDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecapMapDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecapMapDto&&(identical(other.itineraryVersion, itineraryVersion) || other.itineraryVersion == itineraryVersion)&&(identical(other.polylineEncoding, polylineEncoding) || other.polylineEncoding == polylineEncoding)&&const DeepCollectionEquality().equals(other.days, _days));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,itineraryVersion,polylineEncoding,const DeepCollectionEquality().hash(_days));
}

@override
String toString() {
    return 'RecapMapDto(itineraryVersion: $itineraryVersion, polylineEncoding: $polylineEncoding, days: $days)';
}


}

/// @nodoc
abstract mixin class _$RecapMapDtoCopyWith<$Res> implements $RecapMapDtoCopyWith<$Res> {
  factory _$RecapMapDtoCopyWith(_RecapMapDto value, $Res Function(_RecapMapDto) _then) = __$RecapMapDtoCopyWithImpl;
@override @useResult
$Res call({
 int itineraryVersion, String? polylineEncoding, List<RecapMapDayDto> days
});




}
/// @nodoc
class __$RecapMapDtoCopyWithImpl<$Res>
    implements _$RecapMapDtoCopyWith<$Res> {
  __$RecapMapDtoCopyWithImpl(this._self, this._then);

  final _RecapMapDto _self;
  final $Res Function(_RecapMapDto) _then;

/// Create a copy of RecapMapDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itineraryVersion = null,Object? polylineEncoding = freezed,Object? days = null,}) {
  return _then(_RecapMapDto(
itineraryVersion: null == itineraryVersion ? _self.itineraryVersion : itineraryVersion // ignore: cast_nullable_to_non_nullable
as int,polylineEncoding: freezed == polylineEncoding ? _self.polylineEncoding : polylineEncoding // ignore: cast_nullable_to_non_nullable
as String?,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<RecapMapDayDto>,
  ));
}


}


/// @nodoc
mixin _$RecapMapDayDto {

 String get date; List<RecapPointDto> get points; List<RecapSegmentDto> get segments;
/// Create a copy of RecapMapDayDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecapMapDayDtoCopyWith<RecapMapDayDto> get copyWith => _$RecapMapDayDtoCopyWithImpl<RecapMapDayDto>(this as RecapMapDayDto, _$identity);

  /// Serializes this RecapMapDayDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecapMapDayDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecapMapDayDto&&(identical(other.date, _this.date) || other.date == _this.date)&&const DeepCollectionEquality().equals(other.points, _this.points)&&const DeepCollectionEquality().equals(other.segments, _this.segments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecapMapDayDto;
  return Object.hash(runtimeType,_this.date,const DeepCollectionEquality().hash(_this.points),const DeepCollectionEquality().hash(_this.segments));
}

@override
String toString() {
  final _this = this as RecapMapDayDto;
  return 'RecapMapDayDto(date: ${_this.date}, points: ${_this.points}, segments: ${_this.segments})';
}


}

/// @nodoc
abstract mixin class $RecapMapDayDtoCopyWith<$Res>  {
  factory $RecapMapDayDtoCopyWith(RecapMapDayDto value, $Res Function(RecapMapDayDto) _then) = _$RecapMapDayDtoCopyWithImpl;
@useResult
$Res call({
 String date, List<RecapPointDto> points, List<RecapSegmentDto> segments
});




}
/// @nodoc
class _$RecapMapDayDtoCopyWithImpl<$Res>
    implements $RecapMapDayDtoCopyWith<$Res> {
  _$RecapMapDayDtoCopyWithImpl(this._self, this._then);

  final RecapMapDayDto _self;
  final $Res Function(RecapMapDayDto) _then;

/// Create a copy of RecapMapDayDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? points = null,Object? segments = null,}) {
  return _then(RecapMapDayDto(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as List<RecapPointDto>,segments: null == segments ? _self.segments : segments // ignore: cast_nullable_to_non_nullable
as List<RecapSegmentDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [RecapMapDayDto].
extension RecapMapDayDtoPatterns on RecapMapDayDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecapMapDayDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecapMapDayDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecapMapDayDto value)  $default,){
final _that = this;
switch (_that) {
case _RecapMapDayDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecapMapDayDto value)?  $default,){
final _that = this;
switch (_that) {
case _RecapMapDayDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date,  List<RecapPointDto> points,  List<RecapSegmentDto> segments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecapMapDayDto() when $default != null:
return $default(_that.date,_that.points,_that.segments);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date,  List<RecapPointDto> points,  List<RecapSegmentDto> segments)  $default,) {final _that = this;
switch (_that) {
case _RecapMapDayDto():
return $default(_that.date,_that.points,_that.segments);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date,  List<RecapPointDto> points,  List<RecapSegmentDto> segments)?  $default,) {final _that = this;
switch (_that) {
case _RecapMapDayDto() when $default != null:
return $default(_that.date,_that.points,_that.segments);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecapMapDayDto implements RecapMapDayDto {
  const _RecapMapDayDto({required this.date,  List<RecapPointDto> points = const <RecapPointDto>[],  List<RecapSegmentDto> segments = const <RecapSegmentDto>[]}): _points = points,_segments = segments;
  factory _RecapMapDayDto.fromJson(Map<String, dynamic> json) => _$RecapMapDayDtoFromJson(json);

@override final  String date;
 final  List<RecapPointDto> _points;
@override@JsonKey() List<RecapPointDto> get points {
  if (_points is EqualUnmodifiableListView) return _points;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_points);
}

 final  List<RecapSegmentDto> _segments;
@override@JsonKey() List<RecapSegmentDto> get segments {
  if (_segments is EqualUnmodifiableListView) return _segments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_segments);
}


/// Create a copy of RecapMapDayDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecapMapDayDtoCopyWith<_RecapMapDayDto> get copyWith => __$RecapMapDayDtoCopyWithImpl<_RecapMapDayDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecapMapDayDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecapMapDayDto&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other.points, _points)&&const DeepCollectionEquality().equals(other.segments, _segments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,const DeepCollectionEquality().hash(_points),const DeepCollectionEquality().hash(_segments));
}

@override
String toString() {
    return 'RecapMapDayDto(date: $date, points: $points, segments: $segments)';
}


}

/// @nodoc
abstract mixin class _$RecapMapDayDtoCopyWith<$Res> implements $RecapMapDayDtoCopyWith<$Res> {
  factory _$RecapMapDayDtoCopyWith(_RecapMapDayDto value, $Res Function(_RecapMapDayDto) _then) = __$RecapMapDayDtoCopyWithImpl;
@override @useResult
$Res call({
 String date, List<RecapPointDto> points, List<RecapSegmentDto> segments
});




}
/// @nodoc
class __$RecapMapDayDtoCopyWithImpl<$Res>
    implements _$RecapMapDayDtoCopyWith<$Res> {
  __$RecapMapDayDtoCopyWithImpl(this._self, this._then);

  final _RecapMapDayDto _self;
  final $Res Function(_RecapMapDayDto) _then;

/// Create a copy of RecapMapDayDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? points = null,Object? segments = null,}) {
  return _then(_RecapMapDayDto(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self._points : points // ignore: cast_nullable_to_non_nullable
as List<RecapPointDto>,segments: null == segments ? _self._segments : segments // ignore: cast_nullable_to_non_nullable
as List<RecapSegmentDto>,
  ));
}


}


/// @nodoc
mixin _$RecapPointDto {

 int get order; String get activityId; String get name; RecapCoordinatesDto? get coordinates;
/// Create a copy of RecapPointDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecapPointDtoCopyWith<RecapPointDto> get copyWith => _$RecapPointDtoCopyWithImpl<RecapPointDto>(this as RecapPointDto, _$identity);

  /// Serializes this RecapPointDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecapPointDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecapPointDto&&(identical(other.order, _this.order) || other.order == _this.order)&&(identical(other.activityId, _this.activityId) || other.activityId == _this.activityId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.coordinates, _this.coordinates) || other.coordinates == _this.coordinates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecapPointDto;
  return Object.hash(runtimeType,_this.order,_this.activityId,_this.name,_this.coordinates);
}

@override
String toString() {
  final _this = this as RecapPointDto;
  return 'RecapPointDto(order: ${_this.order}, activityId: ${_this.activityId}, name: ${_this.name}, coordinates: ${_this.coordinates})';
}


}

/// @nodoc
abstract mixin class $RecapPointDtoCopyWith<$Res>  {
  factory $RecapPointDtoCopyWith(RecapPointDto value, $Res Function(RecapPointDto) _then) = _$RecapPointDtoCopyWithImpl;
@useResult
$Res call({
 int order, String activityId, String name, RecapCoordinatesDto? coordinates
});


$RecapCoordinatesDtoCopyWith<$Res>? get coordinates;

}
/// @nodoc
class _$RecapPointDtoCopyWithImpl<$Res>
    implements $RecapPointDtoCopyWith<$Res> {
  _$RecapPointDtoCopyWithImpl(this._self, this._then);

  final RecapPointDto _self;
  final $Res Function(RecapPointDto) _then;

/// Create a copy of RecapPointDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? order = null,Object? activityId = null,Object? name = null,Object? coordinates = freezed,}) {
  return _then(RecapPointDto(
order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,activityId: null == activityId ? _self.activityId : activityId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as RecapCoordinatesDto?,
  ));
}
/// Create a copy of RecapPointDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecapCoordinatesDtoCopyWith<$Res>? get coordinates {
    if (_self.coordinates == null) {
    return null;
  }

  return $RecapCoordinatesDtoCopyWith<$Res>(_self.coordinates!, (value) {
    return _then(_self.copyWith(coordinates: value));
  });
}
}


/// Adds pattern-matching-related methods to [RecapPointDto].
extension RecapPointDtoPatterns on RecapPointDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecapPointDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecapPointDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecapPointDto value)  $default,){
final _that = this;
switch (_that) {
case _RecapPointDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecapPointDto value)?  $default,){
final _that = this;
switch (_that) {
case _RecapPointDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int order,  String activityId,  String name,  RecapCoordinatesDto? coordinates)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecapPointDto() when $default != null:
return $default(_that.order,_that.activityId,_that.name,_that.coordinates);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int order,  String activityId,  String name,  RecapCoordinatesDto? coordinates)  $default,) {final _that = this;
switch (_that) {
case _RecapPointDto():
return $default(_that.order,_that.activityId,_that.name,_that.coordinates);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int order,  String activityId,  String name,  RecapCoordinatesDto? coordinates)?  $default,) {final _that = this;
switch (_that) {
case _RecapPointDto() when $default != null:
return $default(_that.order,_that.activityId,_that.name,_that.coordinates);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecapPointDto implements RecapPointDto {
  const _RecapPointDto({required this.order, required this.activityId, required this.name, this.coordinates});
  factory _RecapPointDto.fromJson(Map<String, dynamic> json) => _$RecapPointDtoFromJson(json);

@override final  int order;
@override final  String activityId;
@override final  String name;
@override final  RecapCoordinatesDto? coordinates;

/// Create a copy of RecapPointDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecapPointDtoCopyWith<_RecapPointDto> get copyWith => __$RecapPointDtoCopyWithImpl<_RecapPointDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecapPointDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecapPointDto&&(identical(other.order, order) || other.order == order)&&(identical(other.activityId, activityId) || other.activityId == activityId)&&(identical(other.name, name) || other.name == name)&&(identical(other.coordinates, coordinates) || other.coordinates == coordinates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,order,activityId,name,coordinates);
}

@override
String toString() {
    return 'RecapPointDto(order: $order, activityId: $activityId, name: $name, coordinates: $coordinates)';
}


}

/// @nodoc
abstract mixin class _$RecapPointDtoCopyWith<$Res> implements $RecapPointDtoCopyWith<$Res> {
  factory _$RecapPointDtoCopyWith(_RecapPointDto value, $Res Function(_RecapPointDto) _then) = __$RecapPointDtoCopyWithImpl;
@override @useResult
$Res call({
 int order, String activityId, String name, RecapCoordinatesDto? coordinates
});


@override $RecapCoordinatesDtoCopyWith<$Res>? get coordinates;

}
/// @nodoc
class __$RecapPointDtoCopyWithImpl<$Res>
    implements _$RecapPointDtoCopyWith<$Res> {
  __$RecapPointDtoCopyWithImpl(this._self, this._then);

  final _RecapPointDto _self;
  final $Res Function(_RecapPointDto) _then;

/// Create a copy of RecapPointDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? order = null,Object? activityId = null,Object? name = null,Object? coordinates = freezed,}) {
  return _then(_RecapPointDto(
order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,activityId: null == activityId ? _self.activityId : activityId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as RecapCoordinatesDto?,
  ));
}

/// Create a copy of RecapPointDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecapCoordinatesDtoCopyWith<$Res>? get coordinates {
    if (_self.coordinates == null) {
    return null;
  }

  return $RecapCoordinatesDtoCopyWith<$Res>(_self.coordinates!, (value) {
    return _then(_self.copyWith(coordinates: value));
  });
}
}


/// @nodoc
mixin _$RecapCoordinatesDto {

 double get lat; double get lng;
/// Create a copy of RecapCoordinatesDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecapCoordinatesDtoCopyWith<RecapCoordinatesDto> get copyWith => _$RecapCoordinatesDtoCopyWithImpl<RecapCoordinatesDto>(this as RecapCoordinatesDto, _$identity);

  /// Serializes this RecapCoordinatesDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecapCoordinatesDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecapCoordinatesDto&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecapCoordinatesDto;
  return Object.hash(runtimeType,_this.lat,_this.lng);
}

@override
String toString() {
  final _this = this as RecapCoordinatesDto;
  return 'RecapCoordinatesDto(lat: ${_this.lat}, lng: ${_this.lng})';
}


}

/// @nodoc
abstract mixin class $RecapCoordinatesDtoCopyWith<$Res>  {
  factory $RecapCoordinatesDtoCopyWith(RecapCoordinatesDto value, $Res Function(RecapCoordinatesDto) _then) = _$RecapCoordinatesDtoCopyWithImpl;
@useResult
$Res call({
 double lat, double lng
});




}
/// @nodoc
class _$RecapCoordinatesDtoCopyWithImpl<$Res>
    implements $RecapCoordinatesDtoCopyWith<$Res> {
  _$RecapCoordinatesDtoCopyWithImpl(this._self, this._then);

  final RecapCoordinatesDto _self;
  final $Res Function(RecapCoordinatesDto) _then;

/// Create a copy of RecapCoordinatesDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lat = null,Object? lng = null,}) {
  return _then(RecapCoordinatesDto(
lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [RecapCoordinatesDto].
extension RecapCoordinatesDtoPatterns on RecapCoordinatesDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecapCoordinatesDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecapCoordinatesDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecapCoordinatesDto value)  $default,){
final _that = this;
switch (_that) {
case _RecapCoordinatesDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecapCoordinatesDto value)?  $default,){
final _that = this;
switch (_that) {
case _RecapCoordinatesDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double lat,  double lng)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecapCoordinatesDto() when $default != null:
return $default(_that.lat,_that.lng);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double lat,  double lng)  $default,) {final _that = this;
switch (_that) {
case _RecapCoordinatesDto():
return $default(_that.lat,_that.lng);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double lat,  double lng)?  $default,) {final _that = this;
switch (_that) {
case _RecapCoordinatesDto() when $default != null:
return $default(_that.lat,_that.lng);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecapCoordinatesDto implements RecapCoordinatesDto {
  const _RecapCoordinatesDto({required this.lat, required this.lng});
  factory _RecapCoordinatesDto.fromJson(Map<String, dynamic> json) => _$RecapCoordinatesDtoFromJson(json);

@override final  double lat;
@override final  double lng;

/// Create a copy of RecapCoordinatesDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecapCoordinatesDtoCopyWith<_RecapCoordinatesDto> get copyWith => __$RecapCoordinatesDtoCopyWithImpl<_RecapCoordinatesDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecapCoordinatesDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecapCoordinatesDto&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lat,lng);
}

@override
String toString() {
    return 'RecapCoordinatesDto(lat: $lat, lng: $lng)';
}


}

/// @nodoc
abstract mixin class _$RecapCoordinatesDtoCopyWith<$Res> implements $RecapCoordinatesDtoCopyWith<$Res> {
  factory _$RecapCoordinatesDtoCopyWith(_RecapCoordinatesDto value, $Res Function(_RecapCoordinatesDto) _then) = __$RecapCoordinatesDtoCopyWithImpl;
@override @useResult
$Res call({
 double lat, double lng
});




}
/// @nodoc
class __$RecapCoordinatesDtoCopyWithImpl<$Res>
    implements _$RecapCoordinatesDtoCopyWith<$Res> {
  __$RecapCoordinatesDtoCopyWithImpl(this._self, this._then);

  final _RecapCoordinatesDto _self;
  final $Res Function(_RecapCoordinatesDto) _then;

/// Create a copy of RecapCoordinatesDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lat = null,Object? lng = null,}) {
  return _then(_RecapCoordinatesDto(
lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$RecapSegmentDto {

 String? get fromActivityId; String? get toActivityId; String? get status; String? get encodedPolyline;
/// Create a copy of RecapSegmentDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecapSegmentDtoCopyWith<RecapSegmentDto> get copyWith => _$RecapSegmentDtoCopyWithImpl<RecapSegmentDto>(this as RecapSegmentDto, _$identity);

  /// Serializes this RecapSegmentDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecapSegmentDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecapSegmentDto&&(identical(other.fromActivityId, _this.fromActivityId) || other.fromActivityId == _this.fromActivityId)&&(identical(other.toActivityId, _this.toActivityId) || other.toActivityId == _this.toActivityId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.encodedPolyline, _this.encodedPolyline) || other.encodedPolyline == _this.encodedPolyline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecapSegmentDto;
  return Object.hash(runtimeType,_this.fromActivityId,_this.toActivityId,_this.status,_this.encodedPolyline);
}

@override
String toString() {
  final _this = this as RecapSegmentDto;
  return 'RecapSegmentDto(fromActivityId: ${_this.fromActivityId}, toActivityId: ${_this.toActivityId}, status: ${_this.status}, encodedPolyline: ${_this.encodedPolyline})';
}


}

/// @nodoc
abstract mixin class $RecapSegmentDtoCopyWith<$Res>  {
  factory $RecapSegmentDtoCopyWith(RecapSegmentDto value, $Res Function(RecapSegmentDto) _then) = _$RecapSegmentDtoCopyWithImpl;
@useResult
$Res call({
 String? fromActivityId, String? toActivityId, String? status, String? encodedPolyline
});




}
/// @nodoc
class _$RecapSegmentDtoCopyWithImpl<$Res>
    implements $RecapSegmentDtoCopyWith<$Res> {
  _$RecapSegmentDtoCopyWithImpl(this._self, this._then);

  final RecapSegmentDto _self;
  final $Res Function(RecapSegmentDto) _then;

/// Create a copy of RecapSegmentDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fromActivityId = freezed,Object? toActivityId = freezed,Object? status = freezed,Object? encodedPolyline = freezed,}) {
  return _then(RecapSegmentDto(
fromActivityId: freezed == fromActivityId ? _self.fromActivityId : fromActivityId // ignore: cast_nullable_to_non_nullable
as String?,toActivityId: freezed == toActivityId ? _self.toActivityId : toActivityId // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,encodedPolyline: freezed == encodedPolyline ? _self.encodedPolyline : encodedPolyline // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RecapSegmentDto].
extension RecapSegmentDtoPatterns on RecapSegmentDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecapSegmentDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecapSegmentDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecapSegmentDto value)  $default,){
final _that = this;
switch (_that) {
case _RecapSegmentDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecapSegmentDto value)?  $default,){
final _that = this;
switch (_that) {
case _RecapSegmentDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? fromActivityId,  String? toActivityId,  String? status,  String? encodedPolyline)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecapSegmentDto() when $default != null:
return $default(_that.fromActivityId,_that.toActivityId,_that.status,_that.encodedPolyline);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? fromActivityId,  String? toActivityId,  String? status,  String? encodedPolyline)  $default,) {final _that = this;
switch (_that) {
case _RecapSegmentDto():
return $default(_that.fromActivityId,_that.toActivityId,_that.status,_that.encodedPolyline);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? fromActivityId,  String? toActivityId,  String? status,  String? encodedPolyline)?  $default,) {final _that = this;
switch (_that) {
case _RecapSegmentDto() when $default != null:
return $default(_that.fromActivityId,_that.toActivityId,_that.status,_that.encodedPolyline);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecapSegmentDto implements RecapSegmentDto {
  const _RecapSegmentDto({this.fromActivityId, this.toActivityId, this.status, this.encodedPolyline});
  factory _RecapSegmentDto.fromJson(Map<String, dynamic> json) => _$RecapSegmentDtoFromJson(json);

@override final  String? fromActivityId;
@override final  String? toActivityId;
@override final  String? status;
@override final  String? encodedPolyline;

/// Create a copy of RecapSegmentDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecapSegmentDtoCopyWith<_RecapSegmentDto> get copyWith => __$RecapSegmentDtoCopyWithImpl<_RecapSegmentDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecapSegmentDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecapSegmentDto&&(identical(other.fromActivityId, fromActivityId) || other.fromActivityId == fromActivityId)&&(identical(other.toActivityId, toActivityId) || other.toActivityId == toActivityId)&&(identical(other.status, status) || other.status == status)&&(identical(other.encodedPolyline, encodedPolyline) || other.encodedPolyline == encodedPolyline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,fromActivityId,toActivityId,status,encodedPolyline);
}

@override
String toString() {
    return 'RecapSegmentDto(fromActivityId: $fromActivityId, toActivityId: $toActivityId, status: $status, encodedPolyline: $encodedPolyline)';
}


}

/// @nodoc
abstract mixin class _$RecapSegmentDtoCopyWith<$Res> implements $RecapSegmentDtoCopyWith<$Res> {
  factory _$RecapSegmentDtoCopyWith(_RecapSegmentDto value, $Res Function(_RecapSegmentDto) _then) = __$RecapSegmentDtoCopyWithImpl;
@override @useResult
$Res call({
 String? fromActivityId, String? toActivityId, String? status, String? encodedPolyline
});




}
/// @nodoc
class __$RecapSegmentDtoCopyWithImpl<$Res>
    implements _$RecapSegmentDtoCopyWith<$Res> {
  __$RecapSegmentDtoCopyWithImpl(this._self, this._then);

  final _RecapSegmentDto _self;
  final $Res Function(_RecapSegmentDto) _then;

/// Create a copy of RecapSegmentDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fromActivityId = freezed,Object? toActivityId = freezed,Object? status = freezed,Object? encodedPolyline = freezed,}) {
  return _then(_RecapSegmentDto(
fromActivityId: freezed == fromActivityId ? _self.fromActivityId : fromActivityId // ignore: cast_nullable_to_non_nullable
as String?,toActivityId: freezed == toActivityId ? _self.toActivityId : toActivityId // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,encodedPolyline: freezed == encodedPolyline ? _self.encodedPolyline : encodedPolyline // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$RecapItineraryDto {

 int get version; List<RecapItineraryDayDto> get days;
/// Create a copy of RecapItineraryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecapItineraryDtoCopyWith<RecapItineraryDto> get copyWith => _$RecapItineraryDtoCopyWithImpl<RecapItineraryDto>(this as RecapItineraryDto, _$identity);

  /// Serializes this RecapItineraryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecapItineraryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecapItineraryDto&&(identical(other.version, _this.version) || other.version == _this.version)&&const DeepCollectionEquality().equals(other.days, _this.days));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecapItineraryDto;
  return Object.hash(runtimeType,_this.version,const DeepCollectionEquality().hash(_this.days));
}

@override
String toString() {
  final _this = this as RecapItineraryDto;
  return 'RecapItineraryDto(version: ${_this.version}, days: ${_this.days})';
}


}

/// @nodoc
abstract mixin class $RecapItineraryDtoCopyWith<$Res>  {
  factory $RecapItineraryDtoCopyWith(RecapItineraryDto value, $Res Function(RecapItineraryDto) _then) = _$RecapItineraryDtoCopyWithImpl;
@useResult
$Res call({
 int version, List<RecapItineraryDayDto> days
});




}
/// @nodoc
class _$RecapItineraryDtoCopyWithImpl<$Res>
    implements $RecapItineraryDtoCopyWith<$Res> {
  _$RecapItineraryDtoCopyWithImpl(this._self, this._then);

  final RecapItineraryDto _self;
  final $Res Function(RecapItineraryDto) _then;

/// Create a copy of RecapItineraryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? days = null,}) {
  return _then(RecapItineraryDto(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<RecapItineraryDayDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [RecapItineraryDto].
extension RecapItineraryDtoPatterns on RecapItineraryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecapItineraryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecapItineraryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecapItineraryDto value)  $default,){
final _that = this;
switch (_that) {
case _RecapItineraryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecapItineraryDto value)?  $default,){
final _that = this;
switch (_that) {
case _RecapItineraryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int version,  List<RecapItineraryDayDto> days)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecapItineraryDto() when $default != null:
return $default(_that.version,_that.days);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int version,  List<RecapItineraryDayDto> days)  $default,) {final _that = this;
switch (_that) {
case _RecapItineraryDto():
return $default(_that.version,_that.days);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int version,  List<RecapItineraryDayDto> days)?  $default,) {final _that = this;
switch (_that) {
case _RecapItineraryDto() when $default != null:
return $default(_that.version,_that.days);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecapItineraryDto implements RecapItineraryDto {
  const _RecapItineraryDto({required this.version,  List<RecapItineraryDayDto> days = const <RecapItineraryDayDto>[]}): _days = days;
  factory _RecapItineraryDto.fromJson(Map<String, dynamic> json) => _$RecapItineraryDtoFromJson(json);

@override final  int version;
 final  List<RecapItineraryDayDto> _days;
@override@JsonKey() List<RecapItineraryDayDto> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}


/// Create a copy of RecapItineraryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecapItineraryDtoCopyWith<_RecapItineraryDto> get copyWith => __$RecapItineraryDtoCopyWithImpl<_RecapItineraryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecapItineraryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecapItineraryDto&&(identical(other.version, version) || other.version == version)&&const DeepCollectionEquality().equals(other.days, _days));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,version,const DeepCollectionEquality().hash(_days));
}

@override
String toString() {
    return 'RecapItineraryDto(version: $version, days: $days)';
}


}

/// @nodoc
abstract mixin class _$RecapItineraryDtoCopyWith<$Res> implements $RecapItineraryDtoCopyWith<$Res> {
  factory _$RecapItineraryDtoCopyWith(_RecapItineraryDto value, $Res Function(_RecapItineraryDto) _then) = __$RecapItineraryDtoCopyWithImpl;
@override @useResult
$Res call({
 int version, List<RecapItineraryDayDto> days
});




}
/// @nodoc
class __$RecapItineraryDtoCopyWithImpl<$Res>
    implements _$RecapItineraryDtoCopyWith<$Res> {
  __$RecapItineraryDtoCopyWithImpl(this._self, this._then);

  final _RecapItineraryDto _self;
  final $Res Function(_RecapItineraryDto) _then;

/// Create a copy of RecapItineraryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? days = null,}) {
  return _then(_RecapItineraryDto(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<RecapItineraryDayDto>,
  ));
}


}


/// @nodoc
mixin _$RecapItineraryDayDto {

 String get date; int? get dayIndex; String? get destinationId; List<RecapActivityDto> get activities; List<RecapLegDto> get legs;
/// Create a copy of RecapItineraryDayDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecapItineraryDayDtoCopyWith<RecapItineraryDayDto> get copyWith => _$RecapItineraryDayDtoCopyWithImpl<RecapItineraryDayDto>(this as RecapItineraryDayDto, _$identity);

  /// Serializes this RecapItineraryDayDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecapItineraryDayDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecapItineraryDayDto&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.dayIndex, _this.dayIndex) || other.dayIndex == _this.dayIndex)&&(identical(other.destinationId, _this.destinationId) || other.destinationId == _this.destinationId)&&const DeepCollectionEquality().equals(other.activities, _this.activities)&&const DeepCollectionEquality().equals(other.legs, _this.legs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecapItineraryDayDto;
  return Object.hash(runtimeType,_this.date,_this.dayIndex,_this.destinationId,const DeepCollectionEquality().hash(_this.activities),const DeepCollectionEquality().hash(_this.legs));
}

@override
String toString() {
  final _this = this as RecapItineraryDayDto;
  return 'RecapItineraryDayDto(date: ${_this.date}, dayIndex: ${_this.dayIndex}, destinationId: ${_this.destinationId}, activities: ${_this.activities}, legs: ${_this.legs})';
}


}

/// @nodoc
abstract mixin class $RecapItineraryDayDtoCopyWith<$Res>  {
  factory $RecapItineraryDayDtoCopyWith(RecapItineraryDayDto value, $Res Function(RecapItineraryDayDto) _then) = _$RecapItineraryDayDtoCopyWithImpl;
@useResult
$Res call({
 String date, int? dayIndex, String? destinationId, List<RecapActivityDto> activities, List<RecapLegDto> legs
});




}
/// @nodoc
class _$RecapItineraryDayDtoCopyWithImpl<$Res>
    implements $RecapItineraryDayDtoCopyWith<$Res> {
  _$RecapItineraryDayDtoCopyWithImpl(this._self, this._then);

  final RecapItineraryDayDto _self;
  final $Res Function(RecapItineraryDayDto) _then;

/// Create a copy of RecapItineraryDayDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? dayIndex = freezed,Object? destinationId = freezed,Object? activities = null,Object? legs = null,}) {
  return _then(RecapItineraryDayDto(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,dayIndex: freezed == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int?,destinationId: freezed == destinationId ? _self.destinationId : destinationId // ignore: cast_nullable_to_non_nullable
as String?,activities: null == activities ? _self.activities : activities // ignore: cast_nullable_to_non_nullable
as List<RecapActivityDto>,legs: null == legs ? _self.legs : legs // ignore: cast_nullable_to_non_nullable
as List<RecapLegDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [RecapItineraryDayDto].
extension RecapItineraryDayDtoPatterns on RecapItineraryDayDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecapItineraryDayDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecapItineraryDayDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecapItineraryDayDto value)  $default,){
final _that = this;
switch (_that) {
case _RecapItineraryDayDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecapItineraryDayDto value)?  $default,){
final _that = this;
switch (_that) {
case _RecapItineraryDayDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date,  int? dayIndex,  String? destinationId,  List<RecapActivityDto> activities,  List<RecapLegDto> legs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecapItineraryDayDto() when $default != null:
return $default(_that.date,_that.dayIndex,_that.destinationId,_that.activities,_that.legs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date,  int? dayIndex,  String? destinationId,  List<RecapActivityDto> activities,  List<RecapLegDto> legs)  $default,) {final _that = this;
switch (_that) {
case _RecapItineraryDayDto():
return $default(_that.date,_that.dayIndex,_that.destinationId,_that.activities,_that.legs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date,  int? dayIndex,  String? destinationId,  List<RecapActivityDto> activities,  List<RecapLegDto> legs)?  $default,) {final _that = this;
switch (_that) {
case _RecapItineraryDayDto() when $default != null:
return $default(_that.date,_that.dayIndex,_that.destinationId,_that.activities,_that.legs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecapItineraryDayDto implements RecapItineraryDayDto {
  const _RecapItineraryDayDto({required this.date, this.dayIndex, this.destinationId,  List<RecapActivityDto> activities = const <RecapActivityDto>[],  List<RecapLegDto> legs = const <RecapLegDto>[]}): _activities = activities,_legs = legs;
  factory _RecapItineraryDayDto.fromJson(Map<String, dynamic> json) => _$RecapItineraryDayDtoFromJson(json);

@override final  String date;
@override final  int? dayIndex;
@override final  String? destinationId;
 final  List<RecapActivityDto> _activities;
@override@JsonKey() List<RecapActivityDto> get activities {
  if (_activities is EqualUnmodifiableListView) return _activities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_activities);
}

 final  List<RecapLegDto> _legs;
@override@JsonKey() List<RecapLegDto> get legs {
  if (_legs is EqualUnmodifiableListView) return _legs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_legs);
}


/// Create a copy of RecapItineraryDayDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecapItineraryDayDtoCopyWith<_RecapItineraryDayDto> get copyWith => __$RecapItineraryDayDtoCopyWithImpl<_RecapItineraryDayDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecapItineraryDayDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecapItineraryDayDto&&(identical(other.date, date) || other.date == date)&&(identical(other.dayIndex, dayIndex) || other.dayIndex == dayIndex)&&(identical(other.destinationId, destinationId) || other.destinationId == destinationId)&&const DeepCollectionEquality().equals(other.activities, _activities)&&const DeepCollectionEquality().equals(other.legs, _legs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,dayIndex,destinationId,const DeepCollectionEquality().hash(_activities),const DeepCollectionEquality().hash(_legs));
}

@override
String toString() {
    return 'RecapItineraryDayDto(date: $date, dayIndex: $dayIndex, destinationId: $destinationId, activities: $activities, legs: $legs)';
}


}

/// @nodoc
abstract mixin class _$RecapItineraryDayDtoCopyWith<$Res> implements $RecapItineraryDayDtoCopyWith<$Res> {
  factory _$RecapItineraryDayDtoCopyWith(_RecapItineraryDayDto value, $Res Function(_RecapItineraryDayDto) _then) = __$RecapItineraryDayDtoCopyWithImpl;
@override @useResult
$Res call({
 String date, int? dayIndex, String? destinationId, List<RecapActivityDto> activities, List<RecapLegDto> legs
});




}
/// @nodoc
class __$RecapItineraryDayDtoCopyWithImpl<$Res>
    implements _$RecapItineraryDayDtoCopyWith<$Res> {
  __$RecapItineraryDayDtoCopyWithImpl(this._self, this._then);

  final _RecapItineraryDayDto _self;
  final $Res Function(_RecapItineraryDayDto) _then;

/// Create a copy of RecapItineraryDayDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? dayIndex = freezed,Object? destinationId = freezed,Object? activities = null,Object? legs = null,}) {
  return _then(_RecapItineraryDayDto(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,dayIndex: freezed == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int?,destinationId: freezed == destinationId ? _self.destinationId : destinationId // ignore: cast_nullable_to_non_nullable
as String?,activities: null == activities ? _self._activities : activities // ignore: cast_nullable_to_non_nullable
as List<RecapActivityDto>,legs: null == legs ? _self._legs : legs // ignore: cast_nullable_to_non_nullable
as List<RecapLegDto>,
  ));
}


}


/// @nodoc
mixin _$RecapActivityDto {

 String get id; String? get startTime; String? get endTime; RecapPlaceDto? get place;
/// Create a copy of RecapActivityDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecapActivityDtoCopyWith<RecapActivityDto> get copyWith => _$RecapActivityDtoCopyWithImpl<RecapActivityDto>(this as RecapActivityDto, _$identity);

  /// Serializes this RecapActivityDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecapActivityDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecapActivityDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.place, _this.place) || other.place == _this.place));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecapActivityDto;
  return Object.hash(runtimeType,_this.id,_this.startTime,_this.endTime,_this.place);
}

@override
String toString() {
  final _this = this as RecapActivityDto;
  return 'RecapActivityDto(id: ${_this.id}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, place: ${_this.place})';
}


}

/// @nodoc
abstract mixin class $RecapActivityDtoCopyWith<$Res>  {
  factory $RecapActivityDtoCopyWith(RecapActivityDto value, $Res Function(RecapActivityDto) _then) = _$RecapActivityDtoCopyWithImpl;
@useResult
$Res call({
 String id, String? startTime, String? endTime, RecapPlaceDto? place
});


$RecapPlaceDtoCopyWith<$Res>? get place;

}
/// @nodoc
class _$RecapActivityDtoCopyWithImpl<$Res>
    implements $RecapActivityDtoCopyWith<$Res> {
  _$RecapActivityDtoCopyWithImpl(this._self, this._then);

  final RecapActivityDto _self;
  final $Res Function(RecapActivityDto) _then;

/// Create a copy of RecapActivityDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? startTime = freezed,Object? endTime = freezed,Object? place = freezed,}) {
  return _then(RecapActivityDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as RecapPlaceDto?,
  ));
}
/// Create a copy of RecapActivityDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecapPlaceDtoCopyWith<$Res>? get place {
    if (_self.place == null) {
    return null;
  }

  return $RecapPlaceDtoCopyWith<$Res>(_self.place!, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}


/// Adds pattern-matching-related methods to [RecapActivityDto].
extension RecapActivityDtoPatterns on RecapActivityDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecapActivityDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecapActivityDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecapActivityDto value)  $default,){
final _that = this;
switch (_that) {
case _RecapActivityDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecapActivityDto value)?  $default,){
final _that = this;
switch (_that) {
case _RecapActivityDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? startTime,  String? endTime,  RecapPlaceDto? place)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecapActivityDto() when $default != null:
return $default(_that.id,_that.startTime,_that.endTime,_that.place);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? startTime,  String? endTime,  RecapPlaceDto? place)  $default,) {final _that = this;
switch (_that) {
case _RecapActivityDto():
return $default(_that.id,_that.startTime,_that.endTime,_that.place);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? startTime,  String? endTime,  RecapPlaceDto? place)?  $default,) {final _that = this;
switch (_that) {
case _RecapActivityDto() when $default != null:
return $default(_that.id,_that.startTime,_that.endTime,_that.place);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecapActivityDto implements RecapActivityDto {
  const _RecapActivityDto({required this.id, this.startTime, this.endTime, this.place});
  factory _RecapActivityDto.fromJson(Map<String, dynamic> json) => _$RecapActivityDtoFromJson(json);

@override final  String id;
@override final  String? startTime;
@override final  String? endTime;
@override final  RecapPlaceDto? place;

/// Create a copy of RecapActivityDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecapActivityDtoCopyWith<_RecapActivityDto> get copyWith => __$RecapActivityDtoCopyWithImpl<_RecapActivityDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecapActivityDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecapActivityDto&&(identical(other.id, id) || other.id == id)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.place, place) || other.place == place));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,startTime,endTime,place);
}

@override
String toString() {
    return 'RecapActivityDto(id: $id, startTime: $startTime, endTime: $endTime, place: $place)';
}


}

/// @nodoc
abstract mixin class _$RecapActivityDtoCopyWith<$Res> implements $RecapActivityDtoCopyWith<$Res> {
  factory _$RecapActivityDtoCopyWith(_RecapActivityDto value, $Res Function(_RecapActivityDto) _then) = __$RecapActivityDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String? startTime, String? endTime, RecapPlaceDto? place
});


@override $RecapPlaceDtoCopyWith<$Res>? get place;

}
/// @nodoc
class __$RecapActivityDtoCopyWithImpl<$Res>
    implements _$RecapActivityDtoCopyWith<$Res> {
  __$RecapActivityDtoCopyWithImpl(this._self, this._then);

  final _RecapActivityDto _self;
  final $Res Function(_RecapActivityDto) _then;

/// Create a copy of RecapActivityDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? startTime = freezed,Object? endTime = freezed,Object? place = freezed,}) {
  return _then(_RecapActivityDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as RecapPlaceDto?,
  ));
}

/// Create a copy of RecapActivityDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecapPlaceDtoCopyWith<$Res>? get place {
    if (_self.place == null) {
    return null;
  }

  return $RecapPlaceDtoCopyWith<$Res>(_self.place!, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}


/// @nodoc
mixin _$RecapPlaceDto {

 String? get id; String? get origin; String? get address;/// URL ký không được ghi ra JSON (ADR-E11 mục 5).
@JsonKey(fromJson: recapPhotoOrNull, includeToJson: false) RecapPhotoDto? get coverPhoto;
/// Create a copy of RecapPlaceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecapPlaceDtoCopyWith<RecapPlaceDto> get copyWith => _$RecapPlaceDtoCopyWithImpl<RecapPlaceDto>(this as RecapPlaceDto, _$identity);

  /// Serializes this RecapPlaceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecapPlaceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecapPlaceDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.origin, _this.origin) || other.origin == _this.origin)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.coverPhoto, _this.coverPhoto) || other.coverPhoto == _this.coverPhoto));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecapPlaceDto;
  return Object.hash(runtimeType,_this.id,_this.origin,_this.address,_this.coverPhoto);
}

@override
String toString() {
  final _this = this as RecapPlaceDto;
  return 'RecapPlaceDto(id: ${_this.id}, origin: ${_this.origin}, address: ${_this.address}, coverPhoto: ${_this.coverPhoto})';
}


}

/// @nodoc
abstract mixin class $RecapPlaceDtoCopyWith<$Res>  {
  factory $RecapPlaceDtoCopyWith(RecapPlaceDto value, $Res Function(RecapPlaceDto) _then) = _$RecapPlaceDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? origin, String? address,@JsonKey(fromJson: recapPhotoOrNull, includeToJson: false) RecapPhotoDto? coverPhoto
});


$RecapPhotoDtoCopyWith<$Res>? get coverPhoto;

}
/// @nodoc
class _$RecapPlaceDtoCopyWithImpl<$Res>
    implements $RecapPlaceDtoCopyWith<$Res> {
  _$RecapPlaceDtoCopyWithImpl(this._self, this._then);

  final RecapPlaceDto _self;
  final $Res Function(RecapPlaceDto) _then;

/// Create a copy of RecapPlaceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? origin = freezed,Object? address = freezed,Object? coverPhoto = freezed,}) {
  return _then(RecapPlaceDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,origin: freezed == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,coverPhoto: freezed == coverPhoto ? _self.coverPhoto : coverPhoto // ignore: cast_nullable_to_non_nullable
as RecapPhotoDto?,
  ));
}
/// Create a copy of RecapPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecapPhotoDtoCopyWith<$Res>? get coverPhoto {
    if (_self.coverPhoto == null) {
    return null;
  }

  return $RecapPhotoDtoCopyWith<$Res>(_self.coverPhoto!, (value) {
    return _then(_self.copyWith(coverPhoto: value));
  });
}
}


/// Adds pattern-matching-related methods to [RecapPlaceDto].
extension RecapPlaceDtoPatterns on RecapPlaceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecapPlaceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecapPlaceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecapPlaceDto value)  $default,){
final _that = this;
switch (_that) {
case _RecapPlaceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecapPlaceDto value)?  $default,){
final _that = this;
switch (_that) {
case _RecapPlaceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? origin,  String? address, @JsonKey(fromJson: recapPhotoOrNull, includeToJson: false)  RecapPhotoDto? coverPhoto)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecapPlaceDto() when $default != null:
return $default(_that.id,_that.origin,_that.address,_that.coverPhoto);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? origin,  String? address, @JsonKey(fromJson: recapPhotoOrNull, includeToJson: false)  RecapPhotoDto? coverPhoto)  $default,) {final _that = this;
switch (_that) {
case _RecapPlaceDto():
return $default(_that.id,_that.origin,_that.address,_that.coverPhoto);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? origin,  String? address, @JsonKey(fromJson: recapPhotoOrNull, includeToJson: false)  RecapPhotoDto? coverPhoto)?  $default,) {final _that = this;
switch (_that) {
case _RecapPlaceDto() when $default != null:
return $default(_that.id,_that.origin,_that.address,_that.coverPhoto);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecapPlaceDto implements RecapPlaceDto {
  const _RecapPlaceDto({this.id, this.origin, this.address, @JsonKey(fromJson: recapPhotoOrNull, includeToJson: false) this.coverPhoto});
  factory _RecapPlaceDto.fromJson(Map<String, dynamic> json) => _$RecapPlaceDtoFromJson(json);

@override final  String? id;
@override final  String? origin;
@override final  String? address;
/// URL ký không được ghi ra JSON (ADR-E11 mục 5).
@override@JsonKey(fromJson: recapPhotoOrNull, includeToJson: false) final  RecapPhotoDto? coverPhoto;

/// Create a copy of RecapPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecapPlaceDtoCopyWith<_RecapPlaceDto> get copyWith => __$RecapPlaceDtoCopyWithImpl<_RecapPlaceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecapPlaceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecapPlaceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.address, address) || other.address == address)&&(identical(other.coverPhoto, coverPhoto) || other.coverPhoto == coverPhoto));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,origin,address,coverPhoto);
}

@override
String toString() {
    return 'RecapPlaceDto(id: $id, origin: $origin, address: $address, coverPhoto: $coverPhoto)';
}


}

/// @nodoc
abstract mixin class _$RecapPlaceDtoCopyWith<$Res> implements $RecapPlaceDtoCopyWith<$Res> {
  factory _$RecapPlaceDtoCopyWith(_RecapPlaceDto value, $Res Function(_RecapPlaceDto) _then) = __$RecapPlaceDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? origin, String? address,@JsonKey(fromJson: recapPhotoOrNull, includeToJson: false) RecapPhotoDto? coverPhoto
});


@override $RecapPhotoDtoCopyWith<$Res>? get coverPhoto;

}
/// @nodoc
class __$RecapPlaceDtoCopyWithImpl<$Res>
    implements _$RecapPlaceDtoCopyWith<$Res> {
  __$RecapPlaceDtoCopyWithImpl(this._self, this._then);

  final _RecapPlaceDto _self;
  final $Res Function(_RecapPlaceDto) _then;

/// Create a copy of RecapPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? origin = freezed,Object? address = freezed,Object? coverPhoto = freezed,}) {
  return _then(_RecapPlaceDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,origin: freezed == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,coverPhoto: freezed == coverPhoto ? _self.coverPhoto : coverPhoto // ignore: cast_nullable_to_non_nullable
as RecapPhotoDto?,
  ));
}

/// Create a copy of RecapPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecapPhotoDtoCopyWith<$Res>? get coverPhoto {
    if (_self.coverPhoto == null) {
    return null;
  }

  return $RecapPhotoDtoCopyWith<$Res>(_self.coverPhoto!, (value) {
    return _then(_self.copyWith(coverPhoto: value));
  });
}
}


/// @nodoc
mixin _$RecapPhotoDto {

 String get url; int get width; int get height; String get author; String? get license; String? get sourceUrl;
/// Create a copy of RecapPhotoDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecapPhotoDtoCopyWith<RecapPhotoDto> get copyWith => _$RecapPhotoDtoCopyWithImpl<RecapPhotoDto>(this as RecapPhotoDto, _$identity);

  /// Serializes this RecapPhotoDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecapPhotoDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecapPhotoDto&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.author, _this.author) || other.author == _this.author)&&(identical(other.license, _this.license) || other.license == _this.license)&&(identical(other.sourceUrl, _this.sourceUrl) || other.sourceUrl == _this.sourceUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecapPhotoDto;
  return Object.hash(runtimeType,_this.url,_this.width,_this.height,_this.author,_this.license,_this.sourceUrl);
}

@override
String toString() {
  final _this = this as RecapPhotoDto;
  return 'RecapPhotoDto(url: ${_this.url}, width: ${_this.width}, height: ${_this.height}, author: ${_this.author}, license: ${_this.license}, sourceUrl: ${_this.sourceUrl})';
}


}

/// @nodoc
abstract mixin class $RecapPhotoDtoCopyWith<$Res>  {
  factory $RecapPhotoDtoCopyWith(RecapPhotoDto value, $Res Function(RecapPhotoDto) _then) = _$RecapPhotoDtoCopyWithImpl;
@useResult
$Res call({
 String url, int width, int height, String author, String? license, String? sourceUrl
});




}
/// @nodoc
class _$RecapPhotoDtoCopyWithImpl<$Res>
    implements $RecapPhotoDtoCopyWith<$Res> {
  _$RecapPhotoDtoCopyWithImpl(this._self, this._then);

  final RecapPhotoDto _self;
  final $Res Function(RecapPhotoDto) _then;

/// Create a copy of RecapPhotoDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? width = null,Object? height = null,Object? author = null,Object? license = freezed,Object? sourceUrl = freezed,}) {
  return _then(RecapPhotoDto(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String,license: freezed == license ? _self.license : license // ignore: cast_nullable_to_non_nullable
as String?,sourceUrl: freezed == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RecapPhotoDto].
extension RecapPhotoDtoPatterns on RecapPhotoDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecapPhotoDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecapPhotoDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecapPhotoDto value)  $default,){
final _that = this;
switch (_that) {
case _RecapPhotoDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecapPhotoDto value)?  $default,){
final _that = this;
switch (_that) {
case _RecapPhotoDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String url,  int width,  int height,  String author,  String? license,  String? sourceUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecapPhotoDto() when $default != null:
return $default(_that.url,_that.width,_that.height,_that.author,_that.license,_that.sourceUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String url,  int width,  int height,  String author,  String? license,  String? sourceUrl)  $default,) {final _that = this;
switch (_that) {
case _RecapPhotoDto():
return $default(_that.url,_that.width,_that.height,_that.author,_that.license,_that.sourceUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String url,  int width,  int height,  String author,  String? license,  String? sourceUrl)?  $default,) {final _that = this;
switch (_that) {
case _RecapPhotoDto() when $default != null:
return $default(_that.url,_that.width,_that.height,_that.author,_that.license,_that.sourceUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecapPhotoDto implements RecapPhotoDto {
  const _RecapPhotoDto({required this.url, required this.width, required this.height, required this.author, this.license, this.sourceUrl});
  factory _RecapPhotoDto.fromJson(Map<String, dynamic> json) => _$RecapPhotoDtoFromJson(json);

@override final  String url;
@override final  int width;
@override final  int height;
@override final  String author;
@override final  String? license;
@override final  String? sourceUrl;

/// Create a copy of RecapPhotoDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecapPhotoDtoCopyWith<_RecapPhotoDto> get copyWith => __$RecapPhotoDtoCopyWithImpl<_RecapPhotoDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecapPhotoDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecapPhotoDto&&(identical(other.url, url) || other.url == url)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.author, author) || other.author == author)&&(identical(other.license, license) || other.license == license)&&(identical(other.sourceUrl, sourceUrl) || other.sourceUrl == sourceUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,url,width,height,author,license,sourceUrl);
}

@override
String toString() {
    return 'RecapPhotoDto(url: $url, width: $width, height: $height, author: $author, license: $license, sourceUrl: $sourceUrl)';
}


}

/// @nodoc
abstract mixin class _$RecapPhotoDtoCopyWith<$Res> implements $RecapPhotoDtoCopyWith<$Res> {
  factory _$RecapPhotoDtoCopyWith(_RecapPhotoDto value, $Res Function(_RecapPhotoDto) _then) = __$RecapPhotoDtoCopyWithImpl;
@override @useResult
$Res call({
 String url, int width, int height, String author, String? license, String? sourceUrl
});




}
/// @nodoc
class __$RecapPhotoDtoCopyWithImpl<$Res>
    implements _$RecapPhotoDtoCopyWith<$Res> {
  __$RecapPhotoDtoCopyWithImpl(this._self, this._then);

  final _RecapPhotoDto _self;
  final $Res Function(_RecapPhotoDto) _then;

/// Create a copy of RecapPhotoDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? width = null,Object? height = null,Object? author = null,Object? license = freezed,Object? sourceUrl = freezed,}) {
  return _then(_RecapPhotoDto(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String,license: freezed == license ? _self.license : license // ignore: cast_nullable_to_non_nullable
as String?,sourceUrl: freezed == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$RecapLegDto {

 String? get fromActivityId; String? get toActivityId; String? get transportMode; RecapLegDurationDto? get duration; RecapLegDistanceDto? get distance; RecapLegSourceDto? get source;
/// Create a copy of RecapLegDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecapLegDtoCopyWith<RecapLegDto> get copyWith => _$RecapLegDtoCopyWithImpl<RecapLegDto>(this as RecapLegDto, _$identity);

  /// Serializes this RecapLegDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecapLegDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecapLegDto&&(identical(other.fromActivityId, _this.fromActivityId) || other.fromActivityId == _this.fromActivityId)&&(identical(other.toActivityId, _this.toActivityId) || other.toActivityId == _this.toActivityId)&&(identical(other.transportMode, _this.transportMode) || other.transportMode == _this.transportMode)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.distance, _this.distance) || other.distance == _this.distance)&&(identical(other.source, _this.source) || other.source == _this.source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecapLegDto;
  return Object.hash(runtimeType,_this.fromActivityId,_this.toActivityId,_this.transportMode,_this.duration,_this.distance,_this.source);
}

@override
String toString() {
  final _this = this as RecapLegDto;
  return 'RecapLegDto(fromActivityId: ${_this.fromActivityId}, toActivityId: ${_this.toActivityId}, transportMode: ${_this.transportMode}, duration: ${_this.duration}, distance: ${_this.distance}, source: ${_this.source})';
}


}

/// @nodoc
abstract mixin class $RecapLegDtoCopyWith<$Res>  {
  factory $RecapLegDtoCopyWith(RecapLegDto value, $Res Function(RecapLegDto) _then) = _$RecapLegDtoCopyWithImpl;
@useResult
$Res call({
 String? fromActivityId, String? toActivityId, String? transportMode, RecapLegDurationDto? duration, RecapLegDistanceDto? distance, RecapLegSourceDto? source
});


$RecapLegDurationDtoCopyWith<$Res>? get duration;$RecapLegDistanceDtoCopyWith<$Res>? get distance;$RecapLegSourceDtoCopyWith<$Res>? get source;

}
/// @nodoc
class _$RecapLegDtoCopyWithImpl<$Res>
    implements $RecapLegDtoCopyWith<$Res> {
  _$RecapLegDtoCopyWithImpl(this._self, this._then);

  final RecapLegDto _self;
  final $Res Function(RecapLegDto) _then;

/// Create a copy of RecapLegDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fromActivityId = freezed,Object? toActivityId = freezed,Object? transportMode = freezed,Object? duration = freezed,Object? distance = freezed,Object? source = freezed,}) {
  return _then(RecapLegDto(
fromActivityId: freezed == fromActivityId ? _self.fromActivityId : fromActivityId // ignore: cast_nullable_to_non_nullable
as String?,toActivityId: freezed == toActivityId ? _self.toActivityId : toActivityId // ignore: cast_nullable_to_non_nullable
as String?,transportMode: freezed == transportMode ? _self.transportMode : transportMode // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as RecapLegDurationDto?,distance: freezed == distance ? _self.distance : distance // ignore: cast_nullable_to_non_nullable
as RecapLegDistanceDto?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as RecapLegSourceDto?,
  ));
}
/// Create a copy of RecapLegDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecapLegDurationDtoCopyWith<$Res>? get duration {
    if (_self.duration == null) {
    return null;
  }

  return $RecapLegDurationDtoCopyWith<$Res>(_self.duration!, (value) {
    return _then(_self.copyWith(duration: value));
  });
}/// Create a copy of RecapLegDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecapLegDistanceDtoCopyWith<$Res>? get distance {
    if (_self.distance == null) {
    return null;
  }

  return $RecapLegDistanceDtoCopyWith<$Res>(_self.distance!, (value) {
    return _then(_self.copyWith(distance: value));
  });
}/// Create a copy of RecapLegDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecapLegSourceDtoCopyWith<$Res>? get source {
    if (_self.source == null) {
    return null;
  }

  return $RecapLegSourceDtoCopyWith<$Res>(_self.source!, (value) {
    return _then(_self.copyWith(source: value));
  });
}
}


/// Adds pattern-matching-related methods to [RecapLegDto].
extension RecapLegDtoPatterns on RecapLegDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecapLegDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecapLegDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecapLegDto value)  $default,){
final _that = this;
switch (_that) {
case _RecapLegDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecapLegDto value)?  $default,){
final _that = this;
switch (_that) {
case _RecapLegDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? fromActivityId,  String? toActivityId,  String? transportMode,  RecapLegDurationDto? duration,  RecapLegDistanceDto? distance,  RecapLegSourceDto? source)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecapLegDto() when $default != null:
return $default(_that.fromActivityId,_that.toActivityId,_that.transportMode,_that.duration,_that.distance,_that.source);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? fromActivityId,  String? toActivityId,  String? transportMode,  RecapLegDurationDto? duration,  RecapLegDistanceDto? distance,  RecapLegSourceDto? source)  $default,) {final _that = this;
switch (_that) {
case _RecapLegDto():
return $default(_that.fromActivityId,_that.toActivityId,_that.transportMode,_that.duration,_that.distance,_that.source);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? fromActivityId,  String? toActivityId,  String? transportMode,  RecapLegDurationDto? duration,  RecapLegDistanceDto? distance,  RecapLegSourceDto? source)?  $default,) {final _that = this;
switch (_that) {
case _RecapLegDto() when $default != null:
return $default(_that.fromActivityId,_that.toActivityId,_that.transportMode,_that.duration,_that.distance,_that.source);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecapLegDto implements RecapLegDto {
  const _RecapLegDto({this.fromActivityId, this.toActivityId, this.transportMode, this.duration, this.distance, this.source});
  factory _RecapLegDto.fromJson(Map<String, dynamic> json) => _$RecapLegDtoFromJson(json);

@override final  String? fromActivityId;
@override final  String? toActivityId;
@override final  String? transportMode;
@override final  RecapLegDurationDto? duration;
@override final  RecapLegDistanceDto? distance;
@override final  RecapLegSourceDto? source;

/// Create a copy of RecapLegDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecapLegDtoCopyWith<_RecapLegDto> get copyWith => __$RecapLegDtoCopyWithImpl<_RecapLegDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecapLegDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecapLegDto&&(identical(other.fromActivityId, fromActivityId) || other.fromActivityId == fromActivityId)&&(identical(other.toActivityId, toActivityId) || other.toActivityId == toActivityId)&&(identical(other.transportMode, transportMode) || other.transportMode == transportMode)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.distance, distance) || other.distance == distance)&&(identical(other.source, source) || other.source == source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,fromActivityId,toActivityId,transportMode,duration,distance,source);
}

@override
String toString() {
    return 'RecapLegDto(fromActivityId: $fromActivityId, toActivityId: $toActivityId, transportMode: $transportMode, duration: $duration, distance: $distance, source: $source)';
}


}

/// @nodoc
abstract mixin class _$RecapLegDtoCopyWith<$Res> implements $RecapLegDtoCopyWith<$Res> {
  factory _$RecapLegDtoCopyWith(_RecapLegDto value, $Res Function(_RecapLegDto) _then) = __$RecapLegDtoCopyWithImpl;
@override @useResult
$Res call({
 String? fromActivityId, String? toActivityId, String? transportMode, RecapLegDurationDto? duration, RecapLegDistanceDto? distance, RecapLegSourceDto? source
});


@override $RecapLegDurationDtoCopyWith<$Res>? get duration;@override $RecapLegDistanceDtoCopyWith<$Res>? get distance;@override $RecapLegSourceDtoCopyWith<$Res>? get source;

}
/// @nodoc
class __$RecapLegDtoCopyWithImpl<$Res>
    implements _$RecapLegDtoCopyWith<$Res> {
  __$RecapLegDtoCopyWithImpl(this._self, this._then);

  final _RecapLegDto _self;
  final $Res Function(_RecapLegDto) _then;

/// Create a copy of RecapLegDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fromActivityId = freezed,Object? toActivityId = freezed,Object? transportMode = freezed,Object? duration = freezed,Object? distance = freezed,Object? source = freezed,}) {
  return _then(_RecapLegDto(
fromActivityId: freezed == fromActivityId ? _self.fromActivityId : fromActivityId // ignore: cast_nullable_to_non_nullable
as String?,toActivityId: freezed == toActivityId ? _self.toActivityId : toActivityId // ignore: cast_nullable_to_non_nullable
as String?,transportMode: freezed == transportMode ? _self.transportMode : transportMode // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as RecapLegDurationDto?,distance: freezed == distance ? _self.distance : distance // ignore: cast_nullable_to_non_nullable
as RecapLegDistanceDto?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as RecapLegSourceDto?,
  ));
}

/// Create a copy of RecapLegDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecapLegDurationDtoCopyWith<$Res>? get duration {
    if (_self.duration == null) {
    return null;
  }

  return $RecapLegDurationDtoCopyWith<$Res>(_self.duration!, (value) {
    return _then(_self.copyWith(duration: value));
  });
}/// Create a copy of RecapLegDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecapLegDistanceDtoCopyWith<$Res>? get distance {
    if (_self.distance == null) {
    return null;
  }

  return $RecapLegDistanceDtoCopyWith<$Res>(_self.distance!, (value) {
    return _then(_self.copyWith(distance: value));
  });
}/// Create a copy of RecapLegDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecapLegSourceDtoCopyWith<$Res>? get source {
    if (_self.source == null) {
    return null;
  }

  return $RecapLegSourceDtoCopyWith<$Res>(_self.source!, (value) {
    return _then(_self.copyWith(source: value));
  });
}
}


/// @nodoc
mixin _$RecapLegDurationDto {

 int? get minutes;
/// Create a copy of RecapLegDurationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecapLegDurationDtoCopyWith<RecapLegDurationDto> get copyWith => _$RecapLegDurationDtoCopyWithImpl<RecapLegDurationDto>(this as RecapLegDurationDto, _$identity);

  /// Serializes this RecapLegDurationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecapLegDurationDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecapLegDurationDto&&(identical(other.minutes, _this.minutes) || other.minutes == _this.minutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecapLegDurationDto;
  return Object.hash(runtimeType,_this.minutes);
}

@override
String toString() {
  final _this = this as RecapLegDurationDto;
  return 'RecapLegDurationDto(minutes: ${_this.minutes})';
}


}

/// @nodoc
abstract mixin class $RecapLegDurationDtoCopyWith<$Res>  {
  factory $RecapLegDurationDtoCopyWith(RecapLegDurationDto value, $Res Function(RecapLegDurationDto) _then) = _$RecapLegDurationDtoCopyWithImpl;
@useResult
$Res call({
 int? minutes
});




}
/// @nodoc
class _$RecapLegDurationDtoCopyWithImpl<$Res>
    implements $RecapLegDurationDtoCopyWith<$Res> {
  _$RecapLegDurationDtoCopyWithImpl(this._self, this._then);

  final RecapLegDurationDto _self;
  final $Res Function(RecapLegDurationDto) _then;

/// Create a copy of RecapLegDurationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? minutes = freezed,}) {
  return _then(RecapLegDurationDto(
minutes: freezed == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [RecapLegDurationDto].
extension RecapLegDurationDtoPatterns on RecapLegDurationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecapLegDurationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecapLegDurationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecapLegDurationDto value)  $default,){
final _that = this;
switch (_that) {
case _RecapLegDurationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecapLegDurationDto value)?  $default,){
final _that = this;
switch (_that) {
case _RecapLegDurationDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? minutes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecapLegDurationDto() when $default != null:
return $default(_that.minutes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? minutes)  $default,) {final _that = this;
switch (_that) {
case _RecapLegDurationDto():
return $default(_that.minutes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? minutes)?  $default,) {final _that = this;
switch (_that) {
case _RecapLegDurationDto() when $default != null:
return $default(_that.minutes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecapLegDurationDto implements RecapLegDurationDto {
  const _RecapLegDurationDto({this.minutes});
  factory _RecapLegDurationDto.fromJson(Map<String, dynamic> json) => _$RecapLegDurationDtoFromJson(json);

@override final  int? minutes;

/// Create a copy of RecapLegDurationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecapLegDurationDtoCopyWith<_RecapLegDurationDto> get copyWith => __$RecapLegDurationDtoCopyWithImpl<_RecapLegDurationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecapLegDurationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecapLegDurationDto&&(identical(other.minutes, minutes) || other.minutes == minutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,minutes);
}

@override
String toString() {
    return 'RecapLegDurationDto(minutes: $minutes)';
}


}

/// @nodoc
abstract mixin class _$RecapLegDurationDtoCopyWith<$Res> implements $RecapLegDurationDtoCopyWith<$Res> {
  factory _$RecapLegDurationDtoCopyWith(_RecapLegDurationDto value, $Res Function(_RecapLegDurationDto) _then) = __$RecapLegDurationDtoCopyWithImpl;
@override @useResult
$Res call({
 int? minutes
});




}
/// @nodoc
class __$RecapLegDurationDtoCopyWithImpl<$Res>
    implements _$RecapLegDurationDtoCopyWith<$Res> {
  __$RecapLegDurationDtoCopyWithImpl(this._self, this._then);

  final _RecapLegDurationDto _self;
  final $Res Function(_RecapLegDurationDto) _then;

/// Create a copy of RecapLegDurationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? minutes = freezed,}) {
  return _then(_RecapLegDurationDto(
minutes: freezed == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$RecapLegDistanceDto {

 int? get meters;
/// Create a copy of RecapLegDistanceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecapLegDistanceDtoCopyWith<RecapLegDistanceDto> get copyWith => _$RecapLegDistanceDtoCopyWithImpl<RecapLegDistanceDto>(this as RecapLegDistanceDto, _$identity);

  /// Serializes this RecapLegDistanceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecapLegDistanceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecapLegDistanceDto&&(identical(other.meters, _this.meters) || other.meters == _this.meters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecapLegDistanceDto;
  return Object.hash(runtimeType,_this.meters);
}

@override
String toString() {
  final _this = this as RecapLegDistanceDto;
  return 'RecapLegDistanceDto(meters: ${_this.meters})';
}


}

/// @nodoc
abstract mixin class $RecapLegDistanceDtoCopyWith<$Res>  {
  factory $RecapLegDistanceDtoCopyWith(RecapLegDistanceDto value, $Res Function(RecapLegDistanceDto) _then) = _$RecapLegDistanceDtoCopyWithImpl;
@useResult
$Res call({
 int? meters
});




}
/// @nodoc
class _$RecapLegDistanceDtoCopyWithImpl<$Res>
    implements $RecapLegDistanceDtoCopyWith<$Res> {
  _$RecapLegDistanceDtoCopyWithImpl(this._self, this._then);

  final RecapLegDistanceDto _self;
  final $Res Function(RecapLegDistanceDto) _then;

/// Create a copy of RecapLegDistanceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meters = freezed,}) {
  return _then(RecapLegDistanceDto(
meters: freezed == meters ? _self.meters : meters // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [RecapLegDistanceDto].
extension RecapLegDistanceDtoPatterns on RecapLegDistanceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecapLegDistanceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecapLegDistanceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecapLegDistanceDto value)  $default,){
final _that = this;
switch (_that) {
case _RecapLegDistanceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecapLegDistanceDto value)?  $default,){
final _that = this;
switch (_that) {
case _RecapLegDistanceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? meters)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecapLegDistanceDto() when $default != null:
return $default(_that.meters);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? meters)  $default,) {final _that = this;
switch (_that) {
case _RecapLegDistanceDto():
return $default(_that.meters);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? meters)?  $default,) {final _that = this;
switch (_that) {
case _RecapLegDistanceDto() when $default != null:
return $default(_that.meters);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecapLegDistanceDto implements RecapLegDistanceDto {
  const _RecapLegDistanceDto({this.meters});
  factory _RecapLegDistanceDto.fromJson(Map<String, dynamic> json) => _$RecapLegDistanceDtoFromJson(json);

@override final  int? meters;

/// Create a copy of RecapLegDistanceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecapLegDistanceDtoCopyWith<_RecapLegDistanceDto> get copyWith => __$RecapLegDistanceDtoCopyWithImpl<_RecapLegDistanceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecapLegDistanceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecapLegDistanceDto&&(identical(other.meters, meters) || other.meters == meters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meters);
}

@override
String toString() {
    return 'RecapLegDistanceDto(meters: $meters)';
}


}

/// @nodoc
abstract mixin class _$RecapLegDistanceDtoCopyWith<$Res> implements $RecapLegDistanceDtoCopyWith<$Res> {
  factory _$RecapLegDistanceDtoCopyWith(_RecapLegDistanceDto value, $Res Function(_RecapLegDistanceDto) _then) = __$RecapLegDistanceDtoCopyWithImpl;
@override @useResult
$Res call({
 int? meters
});




}
/// @nodoc
class __$RecapLegDistanceDtoCopyWithImpl<$Res>
    implements _$RecapLegDistanceDtoCopyWith<$Res> {
  __$RecapLegDistanceDtoCopyWithImpl(this._self, this._then);

  final _RecapLegDistanceDto _self;
  final $Res Function(_RecapLegDistanceDto) _then;

/// Create a copy of RecapLegDistanceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meters = freezed,}) {
  return _then(_RecapLegDistanceDto(
meters: freezed == meters ? _self.meters : meters // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$RecapLegSourceDto {

 String? get name;
/// Create a copy of RecapLegSourceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecapLegSourceDtoCopyWith<RecapLegSourceDto> get copyWith => _$RecapLegSourceDtoCopyWithImpl<RecapLegSourceDto>(this as RecapLegSourceDto, _$identity);

  /// Serializes this RecapLegSourceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecapLegSourceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecapLegSourceDto&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecapLegSourceDto;
  return Object.hash(runtimeType,_this.name);
}

@override
String toString() {
  final _this = this as RecapLegSourceDto;
  return 'RecapLegSourceDto(name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $RecapLegSourceDtoCopyWith<$Res>  {
  factory $RecapLegSourceDtoCopyWith(RecapLegSourceDto value, $Res Function(RecapLegSourceDto) _then) = _$RecapLegSourceDtoCopyWithImpl;
@useResult
$Res call({
 String? name
});




}
/// @nodoc
class _$RecapLegSourceDtoCopyWithImpl<$Res>
    implements $RecapLegSourceDtoCopyWith<$Res> {
  _$RecapLegSourceDtoCopyWithImpl(this._self, this._then);

  final RecapLegSourceDto _self;
  final $Res Function(RecapLegSourceDto) _then;

/// Create a copy of RecapLegSourceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,}) {
  return _then(RecapLegSourceDto(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RecapLegSourceDto].
extension RecapLegSourceDtoPatterns on RecapLegSourceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecapLegSourceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecapLegSourceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecapLegSourceDto value)  $default,){
final _that = this;
switch (_that) {
case _RecapLegSourceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecapLegSourceDto value)?  $default,){
final _that = this;
switch (_that) {
case _RecapLegSourceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecapLegSourceDto() when $default != null:
return $default(_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name)  $default,) {final _that = this;
switch (_that) {
case _RecapLegSourceDto():
return $default(_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name)?  $default,) {final _that = this;
switch (_that) {
case _RecapLegSourceDto() when $default != null:
return $default(_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecapLegSourceDto implements RecapLegSourceDto {
  const _RecapLegSourceDto({this.name});
  factory _RecapLegSourceDto.fromJson(Map<String, dynamic> json) => _$RecapLegSourceDtoFromJson(json);

@override final  String? name;

/// Create a copy of RecapLegSourceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecapLegSourceDtoCopyWith<_RecapLegSourceDto> get copyWith => __$RecapLegSourceDtoCopyWithImpl<_RecapLegSourceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecapLegSourceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecapLegSourceDto&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name);
}

@override
String toString() {
    return 'RecapLegSourceDto(name: $name)';
}


}

/// @nodoc
abstract mixin class _$RecapLegSourceDtoCopyWith<$Res> implements $RecapLegSourceDtoCopyWith<$Res> {
  factory _$RecapLegSourceDtoCopyWith(_RecapLegSourceDto value, $Res Function(_RecapLegSourceDto) _then) = __$RecapLegSourceDtoCopyWithImpl;
@override @useResult
$Res call({
 String? name
});




}
/// @nodoc
class __$RecapLegSourceDtoCopyWithImpl<$Res>
    implements _$RecapLegSourceDtoCopyWith<$Res> {
  __$RecapLegSourceDtoCopyWithImpl(this._self, this._then);

  final _RecapLegSourceDto _self;
  final $Res Function(_RecapLegSourceDto) _then;

/// Create a copy of RecapLegSourceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,}) {
  return _then(_RecapLegSourceDto(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
