// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trip_map_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ItineraryMapDto {

 int get itineraryVersion; String? get polylineEncoding; List<MapDayDto> get days;
/// Create a copy of ItineraryMapDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItineraryMapDtoCopyWith<ItineraryMapDto> get copyWith => _$ItineraryMapDtoCopyWithImpl<ItineraryMapDto>(this as ItineraryMapDto, _$identity);

  /// Serializes this ItineraryMapDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ItineraryMapDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItineraryMapDto&&(identical(other.itineraryVersion, _this.itineraryVersion) || other.itineraryVersion == _this.itineraryVersion)&&(identical(other.polylineEncoding, _this.polylineEncoding) || other.polylineEncoding == _this.polylineEncoding)&&const DeepCollectionEquality().equals(other.days, _this.days));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ItineraryMapDto;
  return Object.hash(runtimeType,_this.itineraryVersion,_this.polylineEncoding,const DeepCollectionEquality().hash(_this.days));
}

@override
String toString() {
  final _this = this as ItineraryMapDto;
  return 'ItineraryMapDto(itineraryVersion: ${_this.itineraryVersion}, polylineEncoding: ${_this.polylineEncoding}, days: ${_this.days})';
}


}

/// @nodoc
abstract mixin class $ItineraryMapDtoCopyWith<$Res>  {
  factory $ItineraryMapDtoCopyWith(ItineraryMapDto value, $Res Function(ItineraryMapDto) _then) = _$ItineraryMapDtoCopyWithImpl;
@useResult
$Res call({
 int itineraryVersion, String? polylineEncoding, List<MapDayDto> days
});




}
/// @nodoc
class _$ItineraryMapDtoCopyWithImpl<$Res>
    implements $ItineraryMapDtoCopyWith<$Res> {
  _$ItineraryMapDtoCopyWithImpl(this._self, this._then);

  final ItineraryMapDto _self;
  final $Res Function(ItineraryMapDto) _then;

/// Create a copy of ItineraryMapDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itineraryVersion = null,Object? polylineEncoding = freezed,Object? days = null,}) {
  return _then(ItineraryMapDto(
itineraryVersion: null == itineraryVersion ? _self.itineraryVersion : itineraryVersion // ignore: cast_nullable_to_non_nullable
as int,polylineEncoding: freezed == polylineEncoding ? _self.polylineEncoding : polylineEncoding // ignore: cast_nullable_to_non_nullable
as String?,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<MapDayDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [ItineraryMapDto].
extension ItineraryMapDtoPatterns on ItineraryMapDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItineraryMapDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItineraryMapDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItineraryMapDto value)  $default,){
final _that = this;
switch (_that) {
case _ItineraryMapDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItineraryMapDto value)?  $default,){
final _that = this;
switch (_that) {
case _ItineraryMapDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int itineraryVersion,  String? polylineEncoding,  List<MapDayDto> days)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItineraryMapDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int itineraryVersion,  String? polylineEncoding,  List<MapDayDto> days)  $default,) {final _that = this;
switch (_that) {
case _ItineraryMapDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int itineraryVersion,  String? polylineEncoding,  List<MapDayDto> days)?  $default,) {final _that = this;
switch (_that) {
case _ItineraryMapDto() when $default != null:
return $default(_that.itineraryVersion,_that.polylineEncoding,_that.days);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ItineraryMapDto implements ItineraryMapDto {
  const _ItineraryMapDto({required this.itineraryVersion, this.polylineEncoding,  List<MapDayDto> days = const <MapDayDto>[]}): _days = days;
  factory _ItineraryMapDto.fromJson(Map<String, dynamic> json) => _$ItineraryMapDtoFromJson(json);

@override final  int itineraryVersion;
@override final  String? polylineEncoding;
 final  List<MapDayDto> _days;
@override@JsonKey() List<MapDayDto> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}


/// Create a copy of ItineraryMapDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItineraryMapDtoCopyWith<_ItineraryMapDto> get copyWith => __$ItineraryMapDtoCopyWithImpl<_ItineraryMapDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItineraryMapDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItineraryMapDto&&(identical(other.itineraryVersion, itineraryVersion) || other.itineraryVersion == itineraryVersion)&&(identical(other.polylineEncoding, polylineEncoding) || other.polylineEncoding == polylineEncoding)&&const DeepCollectionEquality().equals(other.days, _days));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,itineraryVersion,polylineEncoding,const DeepCollectionEquality().hash(_days));
}

@override
String toString() {
    return 'ItineraryMapDto(itineraryVersion: $itineraryVersion, polylineEncoding: $polylineEncoding, days: $days)';
}


}

/// @nodoc
abstract mixin class _$ItineraryMapDtoCopyWith<$Res> implements $ItineraryMapDtoCopyWith<$Res> {
  factory _$ItineraryMapDtoCopyWith(_ItineraryMapDto value, $Res Function(_ItineraryMapDto) _then) = __$ItineraryMapDtoCopyWithImpl;
@override @useResult
$Res call({
 int itineraryVersion, String? polylineEncoding, List<MapDayDto> days
});




}
/// @nodoc
class __$ItineraryMapDtoCopyWithImpl<$Res>
    implements _$ItineraryMapDtoCopyWith<$Res> {
  __$ItineraryMapDtoCopyWithImpl(this._self, this._then);

  final _ItineraryMapDto _self;
  final $Res Function(_ItineraryMapDto) _then;

/// Create a copy of ItineraryMapDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itineraryVersion = null,Object? polylineEncoding = freezed,Object? days = null,}) {
  return _then(_ItineraryMapDto(
itineraryVersion: null == itineraryVersion ? _self.itineraryVersion : itineraryVersion // ignore: cast_nullable_to_non_nullable
as int,polylineEncoding: freezed == polylineEncoding ? _self.polylineEncoding : polylineEncoding // ignore: cast_nullable_to_non_nullable
as String?,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<MapDayDto>,
  ));
}


}


/// @nodoc
mixin _$MapDayDto {

 String get date; List<MapPointDto> get points; List<MapUnlocatableDto> get unlocatable; List<MapSegmentDto> get segments;
/// Create a copy of MapDayDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapDayDtoCopyWith<MapDayDto> get copyWith => _$MapDayDtoCopyWithImpl<MapDayDto>(this as MapDayDto, _$identity);

  /// Serializes this MapDayDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MapDayDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapDayDto&&(identical(other.date, _this.date) || other.date == _this.date)&&const DeepCollectionEquality().equals(other.points, _this.points)&&const DeepCollectionEquality().equals(other.unlocatable, _this.unlocatable)&&const DeepCollectionEquality().equals(other.segments, _this.segments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MapDayDto;
  return Object.hash(runtimeType,_this.date,const DeepCollectionEquality().hash(_this.points),const DeepCollectionEquality().hash(_this.unlocatable),const DeepCollectionEquality().hash(_this.segments));
}

@override
String toString() {
  final _this = this as MapDayDto;
  return 'MapDayDto(date: ${_this.date}, points: ${_this.points}, unlocatable: ${_this.unlocatable}, segments: ${_this.segments})';
}


}

/// @nodoc
abstract mixin class $MapDayDtoCopyWith<$Res>  {
  factory $MapDayDtoCopyWith(MapDayDto value, $Res Function(MapDayDto) _then) = _$MapDayDtoCopyWithImpl;
@useResult
$Res call({
 String date, List<MapPointDto> points, List<MapUnlocatableDto> unlocatable, List<MapSegmentDto> segments
});




}
/// @nodoc
class _$MapDayDtoCopyWithImpl<$Res>
    implements $MapDayDtoCopyWith<$Res> {
  _$MapDayDtoCopyWithImpl(this._self, this._then);

  final MapDayDto _self;
  final $Res Function(MapDayDto) _then;

/// Create a copy of MapDayDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? points = null,Object? unlocatable = null,Object? segments = null,}) {
  return _then(MapDayDto(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as List<MapPointDto>,unlocatable: null == unlocatable ? _self.unlocatable : unlocatable // ignore: cast_nullable_to_non_nullable
as List<MapUnlocatableDto>,segments: null == segments ? _self.segments : segments // ignore: cast_nullable_to_non_nullable
as List<MapSegmentDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [MapDayDto].
extension MapDayDtoPatterns on MapDayDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapDayDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapDayDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapDayDto value)  $default,){
final _that = this;
switch (_that) {
case _MapDayDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapDayDto value)?  $default,){
final _that = this;
switch (_that) {
case _MapDayDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date,  List<MapPointDto> points,  List<MapUnlocatableDto> unlocatable,  List<MapSegmentDto> segments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapDayDto() when $default != null:
return $default(_that.date,_that.points,_that.unlocatable,_that.segments);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date,  List<MapPointDto> points,  List<MapUnlocatableDto> unlocatable,  List<MapSegmentDto> segments)  $default,) {final _that = this;
switch (_that) {
case _MapDayDto():
return $default(_that.date,_that.points,_that.unlocatable,_that.segments);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date,  List<MapPointDto> points,  List<MapUnlocatableDto> unlocatable,  List<MapSegmentDto> segments)?  $default,) {final _that = this;
switch (_that) {
case _MapDayDto() when $default != null:
return $default(_that.date,_that.points,_that.unlocatable,_that.segments);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _MapDayDto implements MapDayDto {
  const _MapDayDto({required this.date,  List<MapPointDto> points = const <MapPointDto>[],  List<MapUnlocatableDto> unlocatable = const <MapUnlocatableDto>[],  List<MapSegmentDto> segments = const <MapSegmentDto>[]}): _points = points,_unlocatable = unlocatable,_segments = segments;
  factory _MapDayDto.fromJson(Map<String, dynamic> json) => _$MapDayDtoFromJson(json);

@override final  String date;
 final  List<MapPointDto> _points;
@override@JsonKey() List<MapPointDto> get points {
  if (_points is EqualUnmodifiableListView) return _points;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_points);
}

 final  List<MapUnlocatableDto> _unlocatable;
@override@JsonKey() List<MapUnlocatableDto> get unlocatable {
  if (_unlocatable is EqualUnmodifiableListView) return _unlocatable;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_unlocatable);
}

 final  List<MapSegmentDto> _segments;
@override@JsonKey() List<MapSegmentDto> get segments {
  if (_segments is EqualUnmodifiableListView) return _segments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_segments);
}


/// Create a copy of MapDayDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapDayDtoCopyWith<_MapDayDto> get copyWith => __$MapDayDtoCopyWithImpl<_MapDayDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MapDayDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapDayDto&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other.points, _points)&&const DeepCollectionEquality().equals(other.unlocatable, _unlocatable)&&const DeepCollectionEquality().equals(other.segments, _segments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,const DeepCollectionEquality().hash(_points),const DeepCollectionEquality().hash(_unlocatable),const DeepCollectionEquality().hash(_segments));
}

@override
String toString() {
    return 'MapDayDto(date: $date, points: $points, unlocatable: $unlocatable, segments: $segments)';
}


}

/// @nodoc
abstract mixin class _$MapDayDtoCopyWith<$Res> implements $MapDayDtoCopyWith<$Res> {
  factory _$MapDayDtoCopyWith(_MapDayDto value, $Res Function(_MapDayDto) _then) = __$MapDayDtoCopyWithImpl;
@override @useResult
$Res call({
 String date, List<MapPointDto> points, List<MapUnlocatableDto> unlocatable, List<MapSegmentDto> segments
});




}
/// @nodoc
class __$MapDayDtoCopyWithImpl<$Res>
    implements _$MapDayDtoCopyWith<$Res> {
  __$MapDayDtoCopyWithImpl(this._self, this._then);

  final _MapDayDto _self;
  final $Res Function(_MapDayDto) _then;

/// Create a copy of MapDayDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? points = null,Object? unlocatable = null,Object? segments = null,}) {
  return _then(_MapDayDto(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self._points : points // ignore: cast_nullable_to_non_nullable
as List<MapPointDto>,unlocatable: null == unlocatable ? _self._unlocatable : unlocatable // ignore: cast_nullable_to_non_nullable
as List<MapUnlocatableDto>,segments: null == segments ? _self._segments : segments // ignore: cast_nullable_to_non_nullable
as List<MapSegmentDto>,
  ));
}


}


/// @nodoc
mixin _$MapPointDto {

 int get order; String get activityId; String? get placeId; String get name; String? get type; MapCoordinatesDto? get coordinates;
/// Create a copy of MapPointDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapPointDtoCopyWith<MapPointDto> get copyWith => _$MapPointDtoCopyWithImpl<MapPointDto>(this as MapPointDto, _$identity);

  /// Serializes this MapPointDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MapPointDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapPointDto&&(identical(other.order, _this.order) || other.order == _this.order)&&(identical(other.activityId, _this.activityId) || other.activityId == _this.activityId)&&(identical(other.placeId, _this.placeId) || other.placeId == _this.placeId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.coordinates, _this.coordinates) || other.coordinates == _this.coordinates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MapPointDto;
  return Object.hash(runtimeType,_this.order,_this.activityId,_this.placeId,_this.name,_this.type,_this.coordinates);
}

@override
String toString() {
  final _this = this as MapPointDto;
  return 'MapPointDto(order: ${_this.order}, activityId: ${_this.activityId}, placeId: ${_this.placeId}, name: ${_this.name}, type: ${_this.type}, coordinates: ${_this.coordinates})';
}


}

/// @nodoc
abstract mixin class $MapPointDtoCopyWith<$Res>  {
  factory $MapPointDtoCopyWith(MapPointDto value, $Res Function(MapPointDto) _then) = _$MapPointDtoCopyWithImpl;
@useResult
$Res call({
 int order, String activityId, String? placeId, String name, String? type, MapCoordinatesDto? coordinates
});


$MapCoordinatesDtoCopyWith<$Res>? get coordinates;

}
/// @nodoc
class _$MapPointDtoCopyWithImpl<$Res>
    implements $MapPointDtoCopyWith<$Res> {
  _$MapPointDtoCopyWithImpl(this._self, this._then);

  final MapPointDto _self;
  final $Res Function(MapPointDto) _then;

/// Create a copy of MapPointDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? order = null,Object? activityId = null,Object? placeId = freezed,Object? name = null,Object? type = freezed,Object? coordinates = freezed,}) {
  return _then(MapPointDto(
order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,activityId: null == activityId ? _self.activityId : activityId // ignore: cast_nullable_to_non_nullable
as String,placeId: freezed == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as MapCoordinatesDto?,
  ));
}
/// Create a copy of MapPointDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapCoordinatesDtoCopyWith<$Res>? get coordinates {
    if (_self.coordinates == null) {
    return null;
  }

  return $MapCoordinatesDtoCopyWith<$Res>(_self.coordinates!, (value) {
    return _then(_self.copyWith(coordinates: value));
  });
}
}


/// Adds pattern-matching-related methods to [MapPointDto].
extension MapPointDtoPatterns on MapPointDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapPointDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapPointDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapPointDto value)  $default,){
final _that = this;
switch (_that) {
case _MapPointDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapPointDto value)?  $default,){
final _that = this;
switch (_that) {
case _MapPointDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int order,  String activityId,  String? placeId,  String name,  String? type,  MapCoordinatesDto? coordinates)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapPointDto() when $default != null:
return $default(_that.order,_that.activityId,_that.placeId,_that.name,_that.type,_that.coordinates);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int order,  String activityId,  String? placeId,  String name,  String? type,  MapCoordinatesDto? coordinates)  $default,) {final _that = this;
switch (_that) {
case _MapPointDto():
return $default(_that.order,_that.activityId,_that.placeId,_that.name,_that.type,_that.coordinates);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int order,  String activityId,  String? placeId,  String name,  String? type,  MapCoordinatesDto? coordinates)?  $default,) {final _that = this;
switch (_that) {
case _MapPointDto() when $default != null:
return $default(_that.order,_that.activityId,_that.placeId,_that.name,_that.type,_that.coordinates);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _MapPointDto implements MapPointDto {
  const _MapPointDto({required this.order, required this.activityId, this.placeId, required this.name, this.type, this.coordinates});
  factory _MapPointDto.fromJson(Map<String, dynamic> json) => _$MapPointDtoFromJson(json);

@override final  int order;
@override final  String activityId;
@override final  String? placeId;
@override final  String name;
@override final  String? type;
@override final  MapCoordinatesDto? coordinates;

/// Create a copy of MapPointDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapPointDtoCopyWith<_MapPointDto> get copyWith => __$MapPointDtoCopyWithImpl<_MapPointDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MapPointDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapPointDto&&(identical(other.order, order) || other.order == order)&&(identical(other.activityId, activityId) || other.activityId == activityId)&&(identical(other.placeId, placeId) || other.placeId == placeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.coordinates, coordinates) || other.coordinates == coordinates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,order,activityId,placeId,name,type,coordinates);
}

@override
String toString() {
    return 'MapPointDto(order: $order, activityId: $activityId, placeId: $placeId, name: $name, type: $type, coordinates: $coordinates)';
}


}

/// @nodoc
abstract mixin class _$MapPointDtoCopyWith<$Res> implements $MapPointDtoCopyWith<$Res> {
  factory _$MapPointDtoCopyWith(_MapPointDto value, $Res Function(_MapPointDto) _then) = __$MapPointDtoCopyWithImpl;
@override @useResult
$Res call({
 int order, String activityId, String? placeId, String name, String? type, MapCoordinatesDto? coordinates
});


@override $MapCoordinatesDtoCopyWith<$Res>? get coordinates;

}
/// @nodoc
class __$MapPointDtoCopyWithImpl<$Res>
    implements _$MapPointDtoCopyWith<$Res> {
  __$MapPointDtoCopyWithImpl(this._self, this._then);

  final _MapPointDto _self;
  final $Res Function(_MapPointDto) _then;

/// Create a copy of MapPointDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? order = null,Object? activityId = null,Object? placeId = freezed,Object? name = null,Object? type = freezed,Object? coordinates = freezed,}) {
  return _then(_MapPointDto(
order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,activityId: null == activityId ? _self.activityId : activityId // ignore: cast_nullable_to_non_nullable
as String,placeId: freezed == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as MapCoordinatesDto?,
  ));
}

/// Create a copy of MapPointDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapCoordinatesDtoCopyWith<$Res>? get coordinates {
    if (_self.coordinates == null) {
    return null;
  }

  return $MapCoordinatesDtoCopyWith<$Res>(_self.coordinates!, (value) {
    return _then(_self.copyWith(coordinates: value));
  });
}
}


/// @nodoc
mixin _$MapCoordinatesDto {

 double get lat; double get lng;
/// Create a copy of MapCoordinatesDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapCoordinatesDtoCopyWith<MapCoordinatesDto> get copyWith => _$MapCoordinatesDtoCopyWithImpl<MapCoordinatesDto>(this as MapCoordinatesDto, _$identity);

  /// Serializes this MapCoordinatesDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MapCoordinatesDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapCoordinatesDto&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MapCoordinatesDto;
  return Object.hash(runtimeType,_this.lat,_this.lng);
}

@override
String toString() {
  final _this = this as MapCoordinatesDto;
  return 'MapCoordinatesDto(lat: ${_this.lat}, lng: ${_this.lng})';
}


}

/// @nodoc
abstract mixin class $MapCoordinatesDtoCopyWith<$Res>  {
  factory $MapCoordinatesDtoCopyWith(MapCoordinatesDto value, $Res Function(MapCoordinatesDto) _then) = _$MapCoordinatesDtoCopyWithImpl;
@useResult
$Res call({
 double lat, double lng
});




}
/// @nodoc
class _$MapCoordinatesDtoCopyWithImpl<$Res>
    implements $MapCoordinatesDtoCopyWith<$Res> {
  _$MapCoordinatesDtoCopyWithImpl(this._self, this._then);

  final MapCoordinatesDto _self;
  final $Res Function(MapCoordinatesDto) _then;

/// Create a copy of MapCoordinatesDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lat = null,Object? lng = null,}) {
  return _then(MapCoordinatesDto(
lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [MapCoordinatesDto].
extension MapCoordinatesDtoPatterns on MapCoordinatesDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapCoordinatesDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapCoordinatesDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapCoordinatesDto value)  $default,){
final _that = this;
switch (_that) {
case _MapCoordinatesDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapCoordinatesDto value)?  $default,){
final _that = this;
switch (_that) {
case _MapCoordinatesDto() when $default != null:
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
case _MapCoordinatesDto() when $default != null:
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
case _MapCoordinatesDto():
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
case _MapCoordinatesDto() when $default != null:
return $default(_that.lat,_that.lng);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MapCoordinatesDto implements MapCoordinatesDto {
  const _MapCoordinatesDto({required this.lat, required this.lng});
  factory _MapCoordinatesDto.fromJson(Map<String, dynamic> json) => _$MapCoordinatesDtoFromJson(json);

@override final  double lat;
@override final  double lng;

/// Create a copy of MapCoordinatesDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapCoordinatesDtoCopyWith<_MapCoordinatesDto> get copyWith => __$MapCoordinatesDtoCopyWithImpl<_MapCoordinatesDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MapCoordinatesDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapCoordinatesDto&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lat,lng);
}

@override
String toString() {
    return 'MapCoordinatesDto(lat: $lat, lng: $lng)';
}


}

/// @nodoc
abstract mixin class _$MapCoordinatesDtoCopyWith<$Res> implements $MapCoordinatesDtoCopyWith<$Res> {
  factory _$MapCoordinatesDtoCopyWith(_MapCoordinatesDto value, $Res Function(_MapCoordinatesDto) _then) = __$MapCoordinatesDtoCopyWithImpl;
@override @useResult
$Res call({
 double lat, double lng
});




}
/// @nodoc
class __$MapCoordinatesDtoCopyWithImpl<$Res>
    implements _$MapCoordinatesDtoCopyWith<$Res> {
  __$MapCoordinatesDtoCopyWithImpl(this._self, this._then);

  final _MapCoordinatesDto _self;
  final $Res Function(_MapCoordinatesDto) _then;

/// Create a copy of MapCoordinatesDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lat = null,Object? lng = null,}) {
  return _then(_MapCoordinatesDto(
lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$MapUnlocatableDto {

 int get order; String get activityId; String? get placeId; String get name; String? get type;
/// Create a copy of MapUnlocatableDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapUnlocatableDtoCopyWith<MapUnlocatableDto> get copyWith => _$MapUnlocatableDtoCopyWithImpl<MapUnlocatableDto>(this as MapUnlocatableDto, _$identity);

  /// Serializes this MapUnlocatableDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MapUnlocatableDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapUnlocatableDto&&(identical(other.order, _this.order) || other.order == _this.order)&&(identical(other.activityId, _this.activityId) || other.activityId == _this.activityId)&&(identical(other.placeId, _this.placeId) || other.placeId == _this.placeId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MapUnlocatableDto;
  return Object.hash(runtimeType,_this.order,_this.activityId,_this.placeId,_this.name,_this.type);
}

@override
String toString() {
  final _this = this as MapUnlocatableDto;
  return 'MapUnlocatableDto(order: ${_this.order}, activityId: ${_this.activityId}, placeId: ${_this.placeId}, name: ${_this.name}, type: ${_this.type})';
}


}

/// @nodoc
abstract mixin class $MapUnlocatableDtoCopyWith<$Res>  {
  factory $MapUnlocatableDtoCopyWith(MapUnlocatableDto value, $Res Function(MapUnlocatableDto) _then) = _$MapUnlocatableDtoCopyWithImpl;
@useResult
$Res call({
 int order, String activityId, String? placeId, String name, String? type
});




}
/// @nodoc
class _$MapUnlocatableDtoCopyWithImpl<$Res>
    implements $MapUnlocatableDtoCopyWith<$Res> {
  _$MapUnlocatableDtoCopyWithImpl(this._self, this._then);

  final MapUnlocatableDto _self;
  final $Res Function(MapUnlocatableDto) _then;

/// Create a copy of MapUnlocatableDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? order = null,Object? activityId = null,Object? placeId = freezed,Object? name = null,Object? type = freezed,}) {
  return _then(MapUnlocatableDto(
order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,activityId: null == activityId ? _self.activityId : activityId // ignore: cast_nullable_to_non_nullable
as String,placeId: freezed == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MapUnlocatableDto].
extension MapUnlocatableDtoPatterns on MapUnlocatableDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapUnlocatableDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapUnlocatableDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapUnlocatableDto value)  $default,){
final _that = this;
switch (_that) {
case _MapUnlocatableDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapUnlocatableDto value)?  $default,){
final _that = this;
switch (_that) {
case _MapUnlocatableDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int order,  String activityId,  String? placeId,  String name,  String? type)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapUnlocatableDto() when $default != null:
return $default(_that.order,_that.activityId,_that.placeId,_that.name,_that.type);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int order,  String activityId,  String? placeId,  String name,  String? type)  $default,) {final _that = this;
switch (_that) {
case _MapUnlocatableDto():
return $default(_that.order,_that.activityId,_that.placeId,_that.name,_that.type);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int order,  String activityId,  String? placeId,  String name,  String? type)?  $default,) {final _that = this;
switch (_that) {
case _MapUnlocatableDto() when $default != null:
return $default(_that.order,_that.activityId,_that.placeId,_that.name,_that.type);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MapUnlocatableDto implements MapUnlocatableDto {
  const _MapUnlocatableDto({required this.order, required this.activityId, this.placeId, required this.name, this.type});
  factory _MapUnlocatableDto.fromJson(Map<String, dynamic> json) => _$MapUnlocatableDtoFromJson(json);

@override final  int order;
@override final  String activityId;
@override final  String? placeId;
@override final  String name;
@override final  String? type;

/// Create a copy of MapUnlocatableDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapUnlocatableDtoCopyWith<_MapUnlocatableDto> get copyWith => __$MapUnlocatableDtoCopyWithImpl<_MapUnlocatableDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MapUnlocatableDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapUnlocatableDto&&(identical(other.order, order) || other.order == order)&&(identical(other.activityId, activityId) || other.activityId == activityId)&&(identical(other.placeId, placeId) || other.placeId == placeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,order,activityId,placeId,name,type);
}

@override
String toString() {
    return 'MapUnlocatableDto(order: $order, activityId: $activityId, placeId: $placeId, name: $name, type: $type)';
}


}

/// @nodoc
abstract mixin class _$MapUnlocatableDtoCopyWith<$Res> implements $MapUnlocatableDtoCopyWith<$Res> {
  factory _$MapUnlocatableDtoCopyWith(_MapUnlocatableDto value, $Res Function(_MapUnlocatableDto) _then) = __$MapUnlocatableDtoCopyWithImpl;
@override @useResult
$Res call({
 int order, String activityId, String? placeId, String name, String? type
});




}
/// @nodoc
class __$MapUnlocatableDtoCopyWithImpl<$Res>
    implements _$MapUnlocatableDtoCopyWith<$Res> {
  __$MapUnlocatableDtoCopyWithImpl(this._self, this._then);

  final _MapUnlocatableDto _self;
  final $Res Function(_MapUnlocatableDto) _then;

/// Create a copy of MapUnlocatableDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? order = null,Object? activityId = null,Object? placeId = freezed,Object? name = null,Object? type = freezed,}) {
  return _then(_MapUnlocatableDto(
order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,activityId: null == activityId ? _self.activityId : activityId // ignore: cast_nullable_to_non_nullable
as String,placeId: freezed == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$MapSegmentDto {

 String? get legId; String? get fromActivityId; String? get toActivityId; String? get status; String? get encodedPolyline;
/// Create a copy of MapSegmentDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapSegmentDtoCopyWith<MapSegmentDto> get copyWith => _$MapSegmentDtoCopyWithImpl<MapSegmentDto>(this as MapSegmentDto, _$identity);

  /// Serializes this MapSegmentDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MapSegmentDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapSegmentDto&&(identical(other.legId, _this.legId) || other.legId == _this.legId)&&(identical(other.fromActivityId, _this.fromActivityId) || other.fromActivityId == _this.fromActivityId)&&(identical(other.toActivityId, _this.toActivityId) || other.toActivityId == _this.toActivityId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.encodedPolyline, _this.encodedPolyline) || other.encodedPolyline == _this.encodedPolyline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MapSegmentDto;
  return Object.hash(runtimeType,_this.legId,_this.fromActivityId,_this.toActivityId,_this.status,_this.encodedPolyline);
}

@override
String toString() {
  final _this = this as MapSegmentDto;
  return 'MapSegmentDto(legId: ${_this.legId}, fromActivityId: ${_this.fromActivityId}, toActivityId: ${_this.toActivityId}, status: ${_this.status}, encodedPolyline: ${_this.encodedPolyline})';
}


}

/// @nodoc
abstract mixin class $MapSegmentDtoCopyWith<$Res>  {
  factory $MapSegmentDtoCopyWith(MapSegmentDto value, $Res Function(MapSegmentDto) _then) = _$MapSegmentDtoCopyWithImpl;
@useResult
$Res call({
 String? legId, String? fromActivityId, String? toActivityId, String? status, String? encodedPolyline
});




}
/// @nodoc
class _$MapSegmentDtoCopyWithImpl<$Res>
    implements $MapSegmentDtoCopyWith<$Res> {
  _$MapSegmentDtoCopyWithImpl(this._self, this._then);

  final MapSegmentDto _self;
  final $Res Function(MapSegmentDto) _then;

/// Create a copy of MapSegmentDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? legId = freezed,Object? fromActivityId = freezed,Object? toActivityId = freezed,Object? status = freezed,Object? encodedPolyline = freezed,}) {
  return _then(MapSegmentDto(
legId: freezed == legId ? _self.legId : legId // ignore: cast_nullable_to_non_nullable
as String?,fromActivityId: freezed == fromActivityId ? _self.fromActivityId : fromActivityId // ignore: cast_nullable_to_non_nullable
as String?,toActivityId: freezed == toActivityId ? _self.toActivityId : toActivityId // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,encodedPolyline: freezed == encodedPolyline ? _self.encodedPolyline : encodedPolyline // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MapSegmentDto].
extension MapSegmentDtoPatterns on MapSegmentDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapSegmentDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapSegmentDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapSegmentDto value)  $default,){
final _that = this;
switch (_that) {
case _MapSegmentDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapSegmentDto value)?  $default,){
final _that = this;
switch (_that) {
case _MapSegmentDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? legId,  String? fromActivityId,  String? toActivityId,  String? status,  String? encodedPolyline)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapSegmentDto() when $default != null:
return $default(_that.legId,_that.fromActivityId,_that.toActivityId,_that.status,_that.encodedPolyline);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? legId,  String? fromActivityId,  String? toActivityId,  String? status,  String? encodedPolyline)  $default,) {final _that = this;
switch (_that) {
case _MapSegmentDto():
return $default(_that.legId,_that.fromActivityId,_that.toActivityId,_that.status,_that.encodedPolyline);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? legId,  String? fromActivityId,  String? toActivityId,  String? status,  String? encodedPolyline)?  $default,) {final _that = this;
switch (_that) {
case _MapSegmentDto() when $default != null:
return $default(_that.legId,_that.fromActivityId,_that.toActivityId,_that.status,_that.encodedPolyline);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MapSegmentDto implements MapSegmentDto {
  const _MapSegmentDto({this.legId, this.fromActivityId, this.toActivityId, this.status, this.encodedPolyline});
  factory _MapSegmentDto.fromJson(Map<String, dynamic> json) => _$MapSegmentDtoFromJson(json);

@override final  String? legId;
@override final  String? fromActivityId;
@override final  String? toActivityId;
@override final  String? status;
@override final  String? encodedPolyline;

/// Create a copy of MapSegmentDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapSegmentDtoCopyWith<_MapSegmentDto> get copyWith => __$MapSegmentDtoCopyWithImpl<_MapSegmentDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MapSegmentDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapSegmentDto&&(identical(other.legId, legId) || other.legId == legId)&&(identical(other.fromActivityId, fromActivityId) || other.fromActivityId == fromActivityId)&&(identical(other.toActivityId, toActivityId) || other.toActivityId == toActivityId)&&(identical(other.status, status) || other.status == status)&&(identical(other.encodedPolyline, encodedPolyline) || other.encodedPolyline == encodedPolyline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,legId,fromActivityId,toActivityId,status,encodedPolyline);
}

@override
String toString() {
    return 'MapSegmentDto(legId: $legId, fromActivityId: $fromActivityId, toActivityId: $toActivityId, status: $status, encodedPolyline: $encodedPolyline)';
}


}

/// @nodoc
abstract mixin class _$MapSegmentDtoCopyWith<$Res> implements $MapSegmentDtoCopyWith<$Res> {
  factory _$MapSegmentDtoCopyWith(_MapSegmentDto value, $Res Function(_MapSegmentDto) _then) = __$MapSegmentDtoCopyWithImpl;
@override @useResult
$Res call({
 String? legId, String? fromActivityId, String? toActivityId, String? status, String? encodedPolyline
});




}
/// @nodoc
class __$MapSegmentDtoCopyWithImpl<$Res>
    implements _$MapSegmentDtoCopyWith<$Res> {
  __$MapSegmentDtoCopyWithImpl(this._self, this._then);

  final _MapSegmentDto _self;
  final $Res Function(_MapSegmentDto) _then;

/// Create a copy of MapSegmentDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? legId = freezed,Object? fromActivityId = freezed,Object? toActivityId = freezed,Object? status = freezed,Object? encodedPolyline = freezed,}) {
  return _then(_MapSegmentDto(
legId: freezed == legId ? _self.legId : legId // ignore: cast_nullable_to_non_nullable
as String?,fromActivityId: freezed == fromActivityId ? _self.fromActivityId : fromActivityId // ignore: cast_nullable_to_non_nullable
as String?,toActivityId: freezed == toActivityId ? _self.toActivityId : toActivityId // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,encodedPolyline: freezed == encodedPolyline ? _self.encodedPolyline : encodedPolyline // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$MapItineraryDto {

 int get version; List<MapItineraryDayDto> get days;
/// Create a copy of MapItineraryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapItineraryDtoCopyWith<MapItineraryDto> get copyWith => _$MapItineraryDtoCopyWithImpl<MapItineraryDto>(this as MapItineraryDto, _$identity);

  /// Serializes this MapItineraryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MapItineraryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapItineraryDto&&(identical(other.version, _this.version) || other.version == _this.version)&&const DeepCollectionEquality().equals(other.days, _this.days));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MapItineraryDto;
  return Object.hash(runtimeType,_this.version,const DeepCollectionEquality().hash(_this.days));
}

@override
String toString() {
  final _this = this as MapItineraryDto;
  return 'MapItineraryDto(version: ${_this.version}, days: ${_this.days})';
}


}

/// @nodoc
abstract mixin class $MapItineraryDtoCopyWith<$Res>  {
  factory $MapItineraryDtoCopyWith(MapItineraryDto value, $Res Function(MapItineraryDto) _then) = _$MapItineraryDtoCopyWithImpl;
@useResult
$Res call({
 int version, List<MapItineraryDayDto> days
});




}
/// @nodoc
class _$MapItineraryDtoCopyWithImpl<$Res>
    implements $MapItineraryDtoCopyWith<$Res> {
  _$MapItineraryDtoCopyWithImpl(this._self, this._then);

  final MapItineraryDto _self;
  final $Res Function(MapItineraryDto) _then;

/// Create a copy of MapItineraryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? days = null,}) {
  return _then(MapItineraryDto(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<MapItineraryDayDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [MapItineraryDto].
extension MapItineraryDtoPatterns on MapItineraryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapItineraryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapItineraryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapItineraryDto value)  $default,){
final _that = this;
switch (_that) {
case _MapItineraryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapItineraryDto value)?  $default,){
final _that = this;
switch (_that) {
case _MapItineraryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int version,  List<MapItineraryDayDto> days)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapItineraryDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int version,  List<MapItineraryDayDto> days)  $default,) {final _that = this;
switch (_that) {
case _MapItineraryDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int version,  List<MapItineraryDayDto> days)?  $default,) {final _that = this;
switch (_that) {
case _MapItineraryDto() when $default != null:
return $default(_that.version,_that.days);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _MapItineraryDto implements MapItineraryDto {
  const _MapItineraryDto({required this.version,  List<MapItineraryDayDto> days = const <MapItineraryDayDto>[]}): _days = days;
  factory _MapItineraryDto.fromJson(Map<String, dynamic> json) => _$MapItineraryDtoFromJson(json);

@override final  int version;
 final  List<MapItineraryDayDto> _days;
@override@JsonKey() List<MapItineraryDayDto> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}


/// Create a copy of MapItineraryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapItineraryDtoCopyWith<_MapItineraryDto> get copyWith => __$MapItineraryDtoCopyWithImpl<_MapItineraryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MapItineraryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapItineraryDto&&(identical(other.version, version) || other.version == version)&&const DeepCollectionEquality().equals(other.days, _days));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,version,const DeepCollectionEquality().hash(_days));
}

@override
String toString() {
    return 'MapItineraryDto(version: $version, days: $days)';
}


}

/// @nodoc
abstract mixin class _$MapItineraryDtoCopyWith<$Res> implements $MapItineraryDtoCopyWith<$Res> {
  factory _$MapItineraryDtoCopyWith(_MapItineraryDto value, $Res Function(_MapItineraryDto) _then) = __$MapItineraryDtoCopyWithImpl;
@override @useResult
$Res call({
 int version, List<MapItineraryDayDto> days
});




}
/// @nodoc
class __$MapItineraryDtoCopyWithImpl<$Res>
    implements _$MapItineraryDtoCopyWith<$Res> {
  __$MapItineraryDtoCopyWithImpl(this._self, this._then);

  final _MapItineraryDto _self;
  final $Res Function(_MapItineraryDto) _then;

/// Create a copy of MapItineraryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? days = null,}) {
  return _then(_MapItineraryDto(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<MapItineraryDayDto>,
  ));
}


}


/// @nodoc
mixin _$MapItineraryDayDto {

 String get date; int? get dayIndex; List<MapActivityDto> get activities; List<MapLegDto> get legs;
/// Create a copy of MapItineraryDayDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapItineraryDayDtoCopyWith<MapItineraryDayDto> get copyWith => _$MapItineraryDayDtoCopyWithImpl<MapItineraryDayDto>(this as MapItineraryDayDto, _$identity);

  /// Serializes this MapItineraryDayDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MapItineraryDayDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapItineraryDayDto&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.dayIndex, _this.dayIndex) || other.dayIndex == _this.dayIndex)&&const DeepCollectionEquality().equals(other.activities, _this.activities)&&const DeepCollectionEquality().equals(other.legs, _this.legs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MapItineraryDayDto;
  return Object.hash(runtimeType,_this.date,_this.dayIndex,const DeepCollectionEquality().hash(_this.activities),const DeepCollectionEquality().hash(_this.legs));
}

@override
String toString() {
  final _this = this as MapItineraryDayDto;
  return 'MapItineraryDayDto(date: ${_this.date}, dayIndex: ${_this.dayIndex}, activities: ${_this.activities}, legs: ${_this.legs})';
}


}

/// @nodoc
abstract mixin class $MapItineraryDayDtoCopyWith<$Res>  {
  factory $MapItineraryDayDtoCopyWith(MapItineraryDayDto value, $Res Function(MapItineraryDayDto) _then) = _$MapItineraryDayDtoCopyWithImpl;
@useResult
$Res call({
 String date, int? dayIndex, List<MapActivityDto> activities, List<MapLegDto> legs
});




}
/// @nodoc
class _$MapItineraryDayDtoCopyWithImpl<$Res>
    implements $MapItineraryDayDtoCopyWith<$Res> {
  _$MapItineraryDayDtoCopyWithImpl(this._self, this._then);

  final MapItineraryDayDto _self;
  final $Res Function(MapItineraryDayDto) _then;

/// Create a copy of MapItineraryDayDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? dayIndex = freezed,Object? activities = null,Object? legs = null,}) {
  return _then(MapItineraryDayDto(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,dayIndex: freezed == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int?,activities: null == activities ? _self.activities : activities // ignore: cast_nullable_to_non_nullable
as List<MapActivityDto>,legs: null == legs ? _self.legs : legs // ignore: cast_nullable_to_non_nullable
as List<MapLegDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [MapItineraryDayDto].
extension MapItineraryDayDtoPatterns on MapItineraryDayDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapItineraryDayDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapItineraryDayDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapItineraryDayDto value)  $default,){
final _that = this;
switch (_that) {
case _MapItineraryDayDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapItineraryDayDto value)?  $default,){
final _that = this;
switch (_that) {
case _MapItineraryDayDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date,  int? dayIndex,  List<MapActivityDto> activities,  List<MapLegDto> legs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapItineraryDayDto() when $default != null:
return $default(_that.date,_that.dayIndex,_that.activities,_that.legs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date,  int? dayIndex,  List<MapActivityDto> activities,  List<MapLegDto> legs)  $default,) {final _that = this;
switch (_that) {
case _MapItineraryDayDto():
return $default(_that.date,_that.dayIndex,_that.activities,_that.legs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date,  int? dayIndex,  List<MapActivityDto> activities,  List<MapLegDto> legs)?  $default,) {final _that = this;
switch (_that) {
case _MapItineraryDayDto() when $default != null:
return $default(_that.date,_that.dayIndex,_that.activities,_that.legs);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _MapItineraryDayDto implements MapItineraryDayDto {
  const _MapItineraryDayDto({required this.date, this.dayIndex,  List<MapActivityDto> activities = const <MapActivityDto>[],  List<MapLegDto> legs = const <MapLegDto>[]}): _activities = activities,_legs = legs;
  factory _MapItineraryDayDto.fromJson(Map<String, dynamic> json) => _$MapItineraryDayDtoFromJson(json);

@override final  String date;
@override final  int? dayIndex;
 final  List<MapActivityDto> _activities;
@override@JsonKey() List<MapActivityDto> get activities {
  if (_activities is EqualUnmodifiableListView) return _activities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_activities);
}

 final  List<MapLegDto> _legs;
@override@JsonKey() List<MapLegDto> get legs {
  if (_legs is EqualUnmodifiableListView) return _legs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_legs);
}


/// Create a copy of MapItineraryDayDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapItineraryDayDtoCopyWith<_MapItineraryDayDto> get copyWith => __$MapItineraryDayDtoCopyWithImpl<_MapItineraryDayDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MapItineraryDayDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapItineraryDayDto&&(identical(other.date, date) || other.date == date)&&(identical(other.dayIndex, dayIndex) || other.dayIndex == dayIndex)&&const DeepCollectionEquality().equals(other.activities, _activities)&&const DeepCollectionEquality().equals(other.legs, _legs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,dayIndex,const DeepCollectionEquality().hash(_activities),const DeepCollectionEquality().hash(_legs));
}

@override
String toString() {
    return 'MapItineraryDayDto(date: $date, dayIndex: $dayIndex, activities: $activities, legs: $legs)';
}


}

/// @nodoc
abstract mixin class _$MapItineraryDayDtoCopyWith<$Res> implements $MapItineraryDayDtoCopyWith<$Res> {
  factory _$MapItineraryDayDtoCopyWith(_MapItineraryDayDto value, $Res Function(_MapItineraryDayDto) _then) = __$MapItineraryDayDtoCopyWithImpl;
@override @useResult
$Res call({
 String date, int? dayIndex, List<MapActivityDto> activities, List<MapLegDto> legs
});




}
/// @nodoc
class __$MapItineraryDayDtoCopyWithImpl<$Res>
    implements _$MapItineraryDayDtoCopyWith<$Res> {
  __$MapItineraryDayDtoCopyWithImpl(this._self, this._then);

  final _MapItineraryDayDto _self;
  final $Res Function(_MapItineraryDayDto) _then;

/// Create a copy of MapItineraryDayDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? dayIndex = freezed,Object? activities = null,Object? legs = null,}) {
  return _then(_MapItineraryDayDto(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,dayIndex: freezed == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int?,activities: null == activities ? _self._activities : activities // ignore: cast_nullable_to_non_nullable
as List<MapActivityDto>,legs: null == legs ? _self._legs : legs // ignore: cast_nullable_to_non_nullable
as List<MapLegDto>,
  ));
}


}


/// @nodoc
mixin _$MapActivityDto {

 String get id; String? get startTime; MapPlaceDto? get place;
/// Create a copy of MapActivityDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapActivityDtoCopyWith<MapActivityDto> get copyWith => _$MapActivityDtoCopyWithImpl<MapActivityDto>(this as MapActivityDto, _$identity);

  /// Serializes this MapActivityDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MapActivityDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapActivityDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.place, _this.place) || other.place == _this.place));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MapActivityDto;
  return Object.hash(runtimeType,_this.id,_this.startTime,_this.place);
}

@override
String toString() {
  final _this = this as MapActivityDto;
  return 'MapActivityDto(id: ${_this.id}, startTime: ${_this.startTime}, place: ${_this.place})';
}


}

/// @nodoc
abstract mixin class $MapActivityDtoCopyWith<$Res>  {
  factory $MapActivityDtoCopyWith(MapActivityDto value, $Res Function(MapActivityDto) _then) = _$MapActivityDtoCopyWithImpl;
@useResult
$Res call({
 String id, String? startTime, MapPlaceDto? place
});


$MapPlaceDtoCopyWith<$Res>? get place;

}
/// @nodoc
class _$MapActivityDtoCopyWithImpl<$Res>
    implements $MapActivityDtoCopyWith<$Res> {
  _$MapActivityDtoCopyWithImpl(this._self, this._then);

  final MapActivityDto _self;
  final $Res Function(MapActivityDto) _then;

/// Create a copy of MapActivityDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? startTime = freezed,Object? place = freezed,}) {
  return _then(MapActivityDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as MapPlaceDto?,
  ));
}
/// Create a copy of MapActivityDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPlaceDtoCopyWith<$Res>? get place {
    if (_self.place == null) {
    return null;
  }

  return $MapPlaceDtoCopyWith<$Res>(_self.place!, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}


/// Adds pattern-matching-related methods to [MapActivityDto].
extension MapActivityDtoPatterns on MapActivityDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapActivityDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapActivityDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapActivityDto value)  $default,){
final _that = this;
switch (_that) {
case _MapActivityDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapActivityDto value)?  $default,){
final _that = this;
switch (_that) {
case _MapActivityDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? startTime,  MapPlaceDto? place)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapActivityDto() when $default != null:
return $default(_that.id,_that.startTime,_that.place);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? startTime,  MapPlaceDto? place)  $default,) {final _that = this;
switch (_that) {
case _MapActivityDto():
return $default(_that.id,_that.startTime,_that.place);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? startTime,  MapPlaceDto? place)?  $default,) {final _that = this;
switch (_that) {
case _MapActivityDto() when $default != null:
return $default(_that.id,_that.startTime,_that.place);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _MapActivityDto implements MapActivityDto {
  const _MapActivityDto({required this.id, this.startTime, this.place});
  factory _MapActivityDto.fromJson(Map<String, dynamic> json) => _$MapActivityDtoFromJson(json);

@override final  String id;
@override final  String? startTime;
@override final  MapPlaceDto? place;

/// Create a copy of MapActivityDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapActivityDtoCopyWith<_MapActivityDto> get copyWith => __$MapActivityDtoCopyWithImpl<_MapActivityDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MapActivityDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapActivityDto&&(identical(other.id, id) || other.id == id)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.place, place) || other.place == place));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,startTime,place);
}

@override
String toString() {
    return 'MapActivityDto(id: $id, startTime: $startTime, place: $place)';
}


}

/// @nodoc
abstract mixin class _$MapActivityDtoCopyWith<$Res> implements $MapActivityDtoCopyWith<$Res> {
  factory _$MapActivityDtoCopyWith(_MapActivityDto value, $Res Function(_MapActivityDto) _then) = __$MapActivityDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String? startTime, MapPlaceDto? place
});


@override $MapPlaceDtoCopyWith<$Res>? get place;

}
/// @nodoc
class __$MapActivityDtoCopyWithImpl<$Res>
    implements _$MapActivityDtoCopyWith<$Res> {
  __$MapActivityDtoCopyWithImpl(this._self, this._then);

  final _MapActivityDto _self;
  final $Res Function(_MapActivityDto) _then;

/// Create a copy of MapActivityDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? startTime = freezed,Object? place = freezed,}) {
  return _then(_MapActivityDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as MapPlaceDto?,
  ));
}

/// Create a copy of MapActivityDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPlaceDtoCopyWith<$Res>? get place {
    if (_self.place == null) {
    return null;
  }

  return $MapPlaceDtoCopyWith<$Res>(_self.place!, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}


/// @nodoc
mixin _$MapPlaceDto {

 String? get address; double? get rating; int? get ratingCount;
/// Create a copy of MapPlaceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapPlaceDtoCopyWith<MapPlaceDto> get copyWith => _$MapPlaceDtoCopyWithImpl<MapPlaceDto>(this as MapPlaceDto, _$identity);

  /// Serializes this MapPlaceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MapPlaceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapPlaceDto&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.ratingCount, _this.ratingCount) || other.ratingCount == _this.ratingCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MapPlaceDto;
  return Object.hash(runtimeType,_this.address,_this.rating,_this.ratingCount);
}

@override
String toString() {
  final _this = this as MapPlaceDto;
  return 'MapPlaceDto(address: ${_this.address}, rating: ${_this.rating}, ratingCount: ${_this.ratingCount})';
}


}

/// @nodoc
abstract mixin class $MapPlaceDtoCopyWith<$Res>  {
  factory $MapPlaceDtoCopyWith(MapPlaceDto value, $Res Function(MapPlaceDto) _then) = _$MapPlaceDtoCopyWithImpl;
@useResult
$Res call({
 String? address, double? rating, int? ratingCount
});




}
/// @nodoc
class _$MapPlaceDtoCopyWithImpl<$Res>
    implements $MapPlaceDtoCopyWith<$Res> {
  _$MapPlaceDtoCopyWithImpl(this._self, this._then);

  final MapPlaceDto _self;
  final $Res Function(MapPlaceDto) _then;

/// Create a copy of MapPlaceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? address = freezed,Object? rating = freezed,Object? ratingCount = freezed,}) {
  return _then(MapPlaceDto(
address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,ratingCount: freezed == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [MapPlaceDto].
extension MapPlaceDtoPatterns on MapPlaceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapPlaceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapPlaceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapPlaceDto value)  $default,){
final _that = this;
switch (_that) {
case _MapPlaceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapPlaceDto value)?  $default,){
final _that = this;
switch (_that) {
case _MapPlaceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? address,  double? rating,  int? ratingCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapPlaceDto() when $default != null:
return $default(_that.address,_that.rating,_that.ratingCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? address,  double? rating,  int? ratingCount)  $default,) {final _that = this;
switch (_that) {
case _MapPlaceDto():
return $default(_that.address,_that.rating,_that.ratingCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? address,  double? rating,  int? ratingCount)?  $default,) {final _that = this;
switch (_that) {
case _MapPlaceDto() when $default != null:
return $default(_that.address,_that.rating,_that.ratingCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MapPlaceDto implements MapPlaceDto {
  const _MapPlaceDto({this.address, this.rating, this.ratingCount});
  factory _MapPlaceDto.fromJson(Map<String, dynamic> json) => _$MapPlaceDtoFromJson(json);

@override final  String? address;
@override final  double? rating;
@override final  int? ratingCount;

/// Create a copy of MapPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapPlaceDtoCopyWith<_MapPlaceDto> get copyWith => __$MapPlaceDtoCopyWithImpl<_MapPlaceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MapPlaceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapPlaceDto&&(identical(other.address, address) || other.address == address)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.ratingCount, ratingCount) || other.ratingCount == ratingCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,address,rating,ratingCount);
}

@override
String toString() {
    return 'MapPlaceDto(address: $address, rating: $rating, ratingCount: $ratingCount)';
}


}

/// @nodoc
abstract mixin class _$MapPlaceDtoCopyWith<$Res> implements $MapPlaceDtoCopyWith<$Res> {
  factory _$MapPlaceDtoCopyWith(_MapPlaceDto value, $Res Function(_MapPlaceDto) _then) = __$MapPlaceDtoCopyWithImpl;
@override @useResult
$Res call({
 String? address, double? rating, int? ratingCount
});




}
/// @nodoc
class __$MapPlaceDtoCopyWithImpl<$Res>
    implements _$MapPlaceDtoCopyWith<$Res> {
  __$MapPlaceDtoCopyWithImpl(this._self, this._then);

  final _MapPlaceDto _self;
  final $Res Function(_MapPlaceDto) _then;

/// Create a copy of MapPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? address = freezed,Object? rating = freezed,Object? ratingCount = freezed,}) {
  return _then(_MapPlaceDto(
address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,ratingCount: freezed == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$MapLegDto {

 String get id; String? get fromActivityId; String? get toActivityId; String? get transportMode; MapLegDurationDto? get duration; MapLegDistanceDto? get distance; MapLegSourceDto? get source;
/// Create a copy of MapLegDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapLegDtoCopyWith<MapLegDto> get copyWith => _$MapLegDtoCopyWithImpl<MapLegDto>(this as MapLegDto, _$identity);

  /// Serializes this MapLegDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MapLegDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapLegDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fromActivityId, _this.fromActivityId) || other.fromActivityId == _this.fromActivityId)&&(identical(other.toActivityId, _this.toActivityId) || other.toActivityId == _this.toActivityId)&&(identical(other.transportMode, _this.transportMode) || other.transportMode == _this.transportMode)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.distance, _this.distance) || other.distance == _this.distance)&&(identical(other.source, _this.source) || other.source == _this.source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MapLegDto;
  return Object.hash(runtimeType,_this.id,_this.fromActivityId,_this.toActivityId,_this.transportMode,_this.duration,_this.distance,_this.source);
}

@override
String toString() {
  final _this = this as MapLegDto;
  return 'MapLegDto(id: ${_this.id}, fromActivityId: ${_this.fromActivityId}, toActivityId: ${_this.toActivityId}, transportMode: ${_this.transportMode}, duration: ${_this.duration}, distance: ${_this.distance}, source: ${_this.source})';
}


}

/// @nodoc
abstract mixin class $MapLegDtoCopyWith<$Res>  {
  factory $MapLegDtoCopyWith(MapLegDto value, $Res Function(MapLegDto) _then) = _$MapLegDtoCopyWithImpl;
@useResult
$Res call({
 String id, String? fromActivityId, String? toActivityId, String? transportMode, MapLegDurationDto? duration, MapLegDistanceDto? distance, MapLegSourceDto? source
});


$MapLegDurationDtoCopyWith<$Res>? get duration;$MapLegDistanceDtoCopyWith<$Res>? get distance;$MapLegSourceDtoCopyWith<$Res>? get source;

}
/// @nodoc
class _$MapLegDtoCopyWithImpl<$Res>
    implements $MapLegDtoCopyWith<$Res> {
  _$MapLegDtoCopyWithImpl(this._self, this._then);

  final MapLegDto _self;
  final $Res Function(MapLegDto) _then;

/// Create a copy of MapLegDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fromActivityId = freezed,Object? toActivityId = freezed,Object? transportMode = freezed,Object? duration = freezed,Object? distance = freezed,Object? source = freezed,}) {
  return _then(MapLegDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromActivityId: freezed == fromActivityId ? _self.fromActivityId : fromActivityId // ignore: cast_nullable_to_non_nullable
as String?,toActivityId: freezed == toActivityId ? _self.toActivityId : toActivityId // ignore: cast_nullable_to_non_nullable
as String?,transportMode: freezed == transportMode ? _self.transportMode : transportMode // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as MapLegDurationDto?,distance: freezed == distance ? _self.distance : distance // ignore: cast_nullable_to_non_nullable
as MapLegDistanceDto?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as MapLegSourceDto?,
  ));
}
/// Create a copy of MapLegDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapLegDurationDtoCopyWith<$Res>? get duration {
    if (_self.duration == null) {
    return null;
  }

  return $MapLegDurationDtoCopyWith<$Res>(_self.duration!, (value) {
    return _then(_self.copyWith(duration: value));
  });
}/// Create a copy of MapLegDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapLegDistanceDtoCopyWith<$Res>? get distance {
    if (_self.distance == null) {
    return null;
  }

  return $MapLegDistanceDtoCopyWith<$Res>(_self.distance!, (value) {
    return _then(_self.copyWith(distance: value));
  });
}/// Create a copy of MapLegDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapLegSourceDtoCopyWith<$Res>? get source {
    if (_self.source == null) {
    return null;
  }

  return $MapLegSourceDtoCopyWith<$Res>(_self.source!, (value) {
    return _then(_self.copyWith(source: value));
  });
}
}


/// Adds pattern-matching-related methods to [MapLegDto].
extension MapLegDtoPatterns on MapLegDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapLegDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapLegDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapLegDto value)  $default,){
final _that = this;
switch (_that) {
case _MapLegDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapLegDto value)?  $default,){
final _that = this;
switch (_that) {
case _MapLegDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? fromActivityId,  String? toActivityId,  String? transportMode,  MapLegDurationDto? duration,  MapLegDistanceDto? distance,  MapLegSourceDto? source)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapLegDto() when $default != null:
return $default(_that.id,_that.fromActivityId,_that.toActivityId,_that.transportMode,_that.duration,_that.distance,_that.source);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? fromActivityId,  String? toActivityId,  String? transportMode,  MapLegDurationDto? duration,  MapLegDistanceDto? distance,  MapLegSourceDto? source)  $default,) {final _that = this;
switch (_that) {
case _MapLegDto():
return $default(_that.id,_that.fromActivityId,_that.toActivityId,_that.transportMode,_that.duration,_that.distance,_that.source);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? fromActivityId,  String? toActivityId,  String? transportMode,  MapLegDurationDto? duration,  MapLegDistanceDto? distance,  MapLegSourceDto? source)?  $default,) {final _that = this;
switch (_that) {
case _MapLegDto() when $default != null:
return $default(_that.id,_that.fromActivityId,_that.toActivityId,_that.transportMode,_that.duration,_that.distance,_that.source);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _MapLegDto implements MapLegDto {
  const _MapLegDto({required this.id, this.fromActivityId, this.toActivityId, this.transportMode, this.duration, this.distance, this.source});
  factory _MapLegDto.fromJson(Map<String, dynamic> json) => _$MapLegDtoFromJson(json);

@override final  String id;
@override final  String? fromActivityId;
@override final  String? toActivityId;
@override final  String? transportMode;
@override final  MapLegDurationDto? duration;
@override final  MapLegDistanceDto? distance;
@override final  MapLegSourceDto? source;

/// Create a copy of MapLegDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapLegDtoCopyWith<_MapLegDto> get copyWith => __$MapLegDtoCopyWithImpl<_MapLegDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MapLegDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapLegDto&&(identical(other.id, id) || other.id == id)&&(identical(other.fromActivityId, fromActivityId) || other.fromActivityId == fromActivityId)&&(identical(other.toActivityId, toActivityId) || other.toActivityId == toActivityId)&&(identical(other.transportMode, transportMode) || other.transportMode == transportMode)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.distance, distance) || other.distance == distance)&&(identical(other.source, source) || other.source == source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromActivityId,toActivityId,transportMode,duration,distance,source);
}

@override
String toString() {
    return 'MapLegDto(id: $id, fromActivityId: $fromActivityId, toActivityId: $toActivityId, transportMode: $transportMode, duration: $duration, distance: $distance, source: $source)';
}


}

/// @nodoc
abstract mixin class _$MapLegDtoCopyWith<$Res> implements $MapLegDtoCopyWith<$Res> {
  factory _$MapLegDtoCopyWith(_MapLegDto value, $Res Function(_MapLegDto) _then) = __$MapLegDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String? fromActivityId, String? toActivityId, String? transportMode, MapLegDurationDto? duration, MapLegDistanceDto? distance, MapLegSourceDto? source
});


@override $MapLegDurationDtoCopyWith<$Res>? get duration;@override $MapLegDistanceDtoCopyWith<$Res>? get distance;@override $MapLegSourceDtoCopyWith<$Res>? get source;

}
/// @nodoc
class __$MapLegDtoCopyWithImpl<$Res>
    implements _$MapLegDtoCopyWith<$Res> {
  __$MapLegDtoCopyWithImpl(this._self, this._then);

  final _MapLegDto _self;
  final $Res Function(_MapLegDto) _then;

/// Create a copy of MapLegDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromActivityId = freezed,Object? toActivityId = freezed,Object? transportMode = freezed,Object? duration = freezed,Object? distance = freezed,Object? source = freezed,}) {
  return _then(_MapLegDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromActivityId: freezed == fromActivityId ? _self.fromActivityId : fromActivityId // ignore: cast_nullable_to_non_nullable
as String?,toActivityId: freezed == toActivityId ? _self.toActivityId : toActivityId // ignore: cast_nullable_to_non_nullable
as String?,transportMode: freezed == transportMode ? _self.transportMode : transportMode // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as MapLegDurationDto?,distance: freezed == distance ? _self.distance : distance // ignore: cast_nullable_to_non_nullable
as MapLegDistanceDto?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as MapLegSourceDto?,
  ));
}

/// Create a copy of MapLegDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapLegDurationDtoCopyWith<$Res>? get duration {
    if (_self.duration == null) {
    return null;
  }

  return $MapLegDurationDtoCopyWith<$Res>(_self.duration!, (value) {
    return _then(_self.copyWith(duration: value));
  });
}/// Create a copy of MapLegDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapLegDistanceDtoCopyWith<$Res>? get distance {
    if (_self.distance == null) {
    return null;
  }

  return $MapLegDistanceDtoCopyWith<$Res>(_self.distance!, (value) {
    return _then(_self.copyWith(distance: value));
  });
}/// Create a copy of MapLegDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapLegSourceDtoCopyWith<$Res>? get source {
    if (_self.source == null) {
    return null;
  }

  return $MapLegSourceDtoCopyWith<$Res>(_self.source!, (value) {
    return _then(_self.copyWith(source: value));
  });
}
}


/// @nodoc
mixin _$MapLegDurationDto {

 int? get minutes;
/// Create a copy of MapLegDurationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapLegDurationDtoCopyWith<MapLegDurationDto> get copyWith => _$MapLegDurationDtoCopyWithImpl<MapLegDurationDto>(this as MapLegDurationDto, _$identity);

  /// Serializes this MapLegDurationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MapLegDurationDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapLegDurationDto&&(identical(other.minutes, _this.minutes) || other.minutes == _this.minutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MapLegDurationDto;
  return Object.hash(runtimeType,_this.minutes);
}

@override
String toString() {
  final _this = this as MapLegDurationDto;
  return 'MapLegDurationDto(minutes: ${_this.minutes})';
}


}

/// @nodoc
abstract mixin class $MapLegDurationDtoCopyWith<$Res>  {
  factory $MapLegDurationDtoCopyWith(MapLegDurationDto value, $Res Function(MapLegDurationDto) _then) = _$MapLegDurationDtoCopyWithImpl;
@useResult
$Res call({
 int? minutes
});




}
/// @nodoc
class _$MapLegDurationDtoCopyWithImpl<$Res>
    implements $MapLegDurationDtoCopyWith<$Res> {
  _$MapLegDurationDtoCopyWithImpl(this._self, this._then);

  final MapLegDurationDto _self;
  final $Res Function(MapLegDurationDto) _then;

/// Create a copy of MapLegDurationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? minutes = freezed,}) {
  return _then(MapLegDurationDto(
minutes: freezed == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [MapLegDurationDto].
extension MapLegDurationDtoPatterns on MapLegDurationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapLegDurationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapLegDurationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapLegDurationDto value)  $default,){
final _that = this;
switch (_that) {
case _MapLegDurationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapLegDurationDto value)?  $default,){
final _that = this;
switch (_that) {
case _MapLegDurationDto() when $default != null:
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
case _MapLegDurationDto() when $default != null:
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
case _MapLegDurationDto():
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
case _MapLegDurationDto() when $default != null:
return $default(_that.minutes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MapLegDurationDto implements MapLegDurationDto {
  const _MapLegDurationDto({this.minutes});
  factory _MapLegDurationDto.fromJson(Map<String, dynamic> json) => _$MapLegDurationDtoFromJson(json);

@override final  int? minutes;

/// Create a copy of MapLegDurationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapLegDurationDtoCopyWith<_MapLegDurationDto> get copyWith => __$MapLegDurationDtoCopyWithImpl<_MapLegDurationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MapLegDurationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapLegDurationDto&&(identical(other.minutes, minutes) || other.minutes == minutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,minutes);
}

@override
String toString() {
    return 'MapLegDurationDto(minutes: $minutes)';
}


}

/// @nodoc
abstract mixin class _$MapLegDurationDtoCopyWith<$Res> implements $MapLegDurationDtoCopyWith<$Res> {
  factory _$MapLegDurationDtoCopyWith(_MapLegDurationDto value, $Res Function(_MapLegDurationDto) _then) = __$MapLegDurationDtoCopyWithImpl;
@override @useResult
$Res call({
 int? minutes
});




}
/// @nodoc
class __$MapLegDurationDtoCopyWithImpl<$Res>
    implements _$MapLegDurationDtoCopyWith<$Res> {
  __$MapLegDurationDtoCopyWithImpl(this._self, this._then);

  final _MapLegDurationDto _self;
  final $Res Function(_MapLegDurationDto) _then;

/// Create a copy of MapLegDurationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? minutes = freezed,}) {
  return _then(_MapLegDurationDto(
minutes: freezed == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$MapLegDistanceDto {

 int? get meters;
/// Create a copy of MapLegDistanceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapLegDistanceDtoCopyWith<MapLegDistanceDto> get copyWith => _$MapLegDistanceDtoCopyWithImpl<MapLegDistanceDto>(this as MapLegDistanceDto, _$identity);

  /// Serializes this MapLegDistanceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MapLegDistanceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapLegDistanceDto&&(identical(other.meters, _this.meters) || other.meters == _this.meters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MapLegDistanceDto;
  return Object.hash(runtimeType,_this.meters);
}

@override
String toString() {
  final _this = this as MapLegDistanceDto;
  return 'MapLegDistanceDto(meters: ${_this.meters})';
}


}

/// @nodoc
abstract mixin class $MapLegDistanceDtoCopyWith<$Res>  {
  factory $MapLegDistanceDtoCopyWith(MapLegDistanceDto value, $Res Function(MapLegDistanceDto) _then) = _$MapLegDistanceDtoCopyWithImpl;
@useResult
$Res call({
 int? meters
});




}
/// @nodoc
class _$MapLegDistanceDtoCopyWithImpl<$Res>
    implements $MapLegDistanceDtoCopyWith<$Res> {
  _$MapLegDistanceDtoCopyWithImpl(this._self, this._then);

  final MapLegDistanceDto _self;
  final $Res Function(MapLegDistanceDto) _then;

/// Create a copy of MapLegDistanceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meters = freezed,}) {
  return _then(MapLegDistanceDto(
meters: freezed == meters ? _self.meters : meters // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [MapLegDistanceDto].
extension MapLegDistanceDtoPatterns on MapLegDistanceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapLegDistanceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapLegDistanceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapLegDistanceDto value)  $default,){
final _that = this;
switch (_that) {
case _MapLegDistanceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapLegDistanceDto value)?  $default,){
final _that = this;
switch (_that) {
case _MapLegDistanceDto() when $default != null:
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
case _MapLegDistanceDto() when $default != null:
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
case _MapLegDistanceDto():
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
case _MapLegDistanceDto() when $default != null:
return $default(_that.meters);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MapLegDistanceDto implements MapLegDistanceDto {
  const _MapLegDistanceDto({this.meters});
  factory _MapLegDistanceDto.fromJson(Map<String, dynamic> json) => _$MapLegDistanceDtoFromJson(json);

@override final  int? meters;

/// Create a copy of MapLegDistanceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapLegDistanceDtoCopyWith<_MapLegDistanceDto> get copyWith => __$MapLegDistanceDtoCopyWithImpl<_MapLegDistanceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MapLegDistanceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapLegDistanceDto&&(identical(other.meters, meters) || other.meters == meters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meters);
}

@override
String toString() {
    return 'MapLegDistanceDto(meters: $meters)';
}


}

/// @nodoc
abstract mixin class _$MapLegDistanceDtoCopyWith<$Res> implements $MapLegDistanceDtoCopyWith<$Res> {
  factory _$MapLegDistanceDtoCopyWith(_MapLegDistanceDto value, $Res Function(_MapLegDistanceDto) _then) = __$MapLegDistanceDtoCopyWithImpl;
@override @useResult
$Res call({
 int? meters
});




}
/// @nodoc
class __$MapLegDistanceDtoCopyWithImpl<$Res>
    implements _$MapLegDistanceDtoCopyWith<$Res> {
  __$MapLegDistanceDtoCopyWithImpl(this._self, this._then);

  final _MapLegDistanceDto _self;
  final $Res Function(_MapLegDistanceDto) _then;

/// Create a copy of MapLegDistanceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meters = freezed,}) {
  return _then(_MapLegDistanceDto(
meters: freezed == meters ? _self.meters : meters // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$MapLegSourceDto {

 String? get name; bool? get isEstimate;
/// Create a copy of MapLegSourceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapLegSourceDtoCopyWith<MapLegSourceDto> get copyWith => _$MapLegSourceDtoCopyWithImpl<MapLegSourceDto>(this as MapLegSourceDto, _$identity);

  /// Serializes this MapLegSourceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MapLegSourceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapLegSourceDto&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.isEstimate, _this.isEstimate) || other.isEstimate == _this.isEstimate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MapLegSourceDto;
  return Object.hash(runtimeType,_this.name,_this.isEstimate);
}

@override
String toString() {
  final _this = this as MapLegSourceDto;
  return 'MapLegSourceDto(name: ${_this.name}, isEstimate: ${_this.isEstimate})';
}


}

/// @nodoc
abstract mixin class $MapLegSourceDtoCopyWith<$Res>  {
  factory $MapLegSourceDtoCopyWith(MapLegSourceDto value, $Res Function(MapLegSourceDto) _then) = _$MapLegSourceDtoCopyWithImpl;
@useResult
$Res call({
 String? name, bool? isEstimate
});




}
/// @nodoc
class _$MapLegSourceDtoCopyWithImpl<$Res>
    implements $MapLegSourceDtoCopyWith<$Res> {
  _$MapLegSourceDtoCopyWithImpl(this._self, this._then);

  final MapLegSourceDto _self;
  final $Res Function(MapLegSourceDto) _then;

/// Create a copy of MapLegSourceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? isEstimate = freezed,}) {
  return _then(MapLegSourceDto(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,isEstimate: freezed == isEstimate ? _self.isEstimate : isEstimate // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [MapLegSourceDto].
extension MapLegSourceDtoPatterns on MapLegSourceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapLegSourceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapLegSourceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapLegSourceDto value)  $default,){
final _that = this;
switch (_that) {
case _MapLegSourceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapLegSourceDto value)?  $default,){
final _that = this;
switch (_that) {
case _MapLegSourceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name,  bool? isEstimate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapLegSourceDto() when $default != null:
return $default(_that.name,_that.isEstimate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name,  bool? isEstimate)  $default,) {final _that = this;
switch (_that) {
case _MapLegSourceDto():
return $default(_that.name,_that.isEstimate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name,  bool? isEstimate)?  $default,) {final _that = this;
switch (_that) {
case _MapLegSourceDto() when $default != null:
return $default(_that.name,_that.isEstimate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MapLegSourceDto implements MapLegSourceDto {
  const _MapLegSourceDto({this.name, this.isEstimate});
  factory _MapLegSourceDto.fromJson(Map<String, dynamic> json) => _$MapLegSourceDtoFromJson(json);

@override final  String? name;
@override final  bool? isEstimate;

/// Create a copy of MapLegSourceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapLegSourceDtoCopyWith<_MapLegSourceDto> get copyWith => __$MapLegSourceDtoCopyWithImpl<_MapLegSourceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MapLegSourceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapLegSourceDto&&(identical(other.name, name) || other.name == name)&&(identical(other.isEstimate, isEstimate) || other.isEstimate == isEstimate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,isEstimate);
}

@override
String toString() {
    return 'MapLegSourceDto(name: $name, isEstimate: $isEstimate)';
}


}

/// @nodoc
abstract mixin class _$MapLegSourceDtoCopyWith<$Res> implements $MapLegSourceDtoCopyWith<$Res> {
  factory _$MapLegSourceDtoCopyWith(_MapLegSourceDto value, $Res Function(_MapLegSourceDto) _then) = __$MapLegSourceDtoCopyWithImpl;
@override @useResult
$Res call({
 String? name, bool? isEstimate
});




}
/// @nodoc
class __$MapLegSourceDtoCopyWithImpl<$Res>
    implements _$MapLegSourceDtoCopyWith<$Res> {
  __$MapLegSourceDtoCopyWithImpl(this._self, this._then);

  final _MapLegSourceDto _self;
  final $Res Function(_MapLegSourceDto) _then;

/// Create a copy of MapLegSourceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? isEstimate = freezed,}) {
  return _then(_MapLegSourceDto(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,isEstimate: freezed == isEstimate ? _self.isEstimate : isEstimate // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
