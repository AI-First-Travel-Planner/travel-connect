// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'explore_place_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExplorePlaceDto {

 String get id; String get type; String get name; String? get address; String? get category; String? get diningCategory; ExploreCoordinatesDto? get coordinates; double? get rating; int? get ratingCount;
/// Create a copy of ExplorePlaceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExplorePlaceDtoCopyWith<ExplorePlaceDto> get copyWith => _$ExplorePlaceDtoCopyWithImpl<ExplorePlaceDto>(this as ExplorePlaceDto, _$identity);

  /// Serializes this ExplorePlaceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExplorePlaceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExplorePlaceDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.diningCategory, _this.diningCategory) || other.diningCategory == _this.diningCategory)&&(identical(other.coordinates, _this.coordinates) || other.coordinates == _this.coordinates)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.ratingCount, _this.ratingCount) || other.ratingCount == _this.ratingCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExplorePlaceDto;
  return Object.hash(runtimeType,_this.id,_this.type,_this.name,_this.address,_this.category,_this.diningCategory,_this.coordinates,_this.rating,_this.ratingCount);
}

@override
String toString() {
  final _this = this as ExplorePlaceDto;
  return 'ExplorePlaceDto(id: ${_this.id}, type: ${_this.type}, name: ${_this.name}, address: ${_this.address}, category: ${_this.category}, diningCategory: ${_this.diningCategory}, coordinates: ${_this.coordinates}, rating: ${_this.rating}, ratingCount: ${_this.ratingCount})';
}


}

/// @nodoc
abstract mixin class $ExplorePlaceDtoCopyWith<$Res>  {
  factory $ExplorePlaceDtoCopyWith(ExplorePlaceDto value, $Res Function(ExplorePlaceDto) _then) = _$ExplorePlaceDtoCopyWithImpl;
@useResult
$Res call({
 String id, String type, String name, String? address, String? category, String? diningCategory, ExploreCoordinatesDto? coordinates, double? rating, int? ratingCount
});


$ExploreCoordinatesDtoCopyWith<$Res>? get coordinates;

}
/// @nodoc
class _$ExplorePlaceDtoCopyWithImpl<$Res>
    implements $ExplorePlaceDtoCopyWith<$Res> {
  _$ExplorePlaceDtoCopyWithImpl(this._self, this._then);

  final ExplorePlaceDto _self;
  final $Res Function(ExplorePlaceDto) _then;

/// Create a copy of ExplorePlaceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? name = null,Object? address = freezed,Object? category = freezed,Object? diningCategory = freezed,Object? coordinates = freezed,Object? rating = freezed,Object? ratingCount = freezed,}) {
  return _then(ExplorePlaceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,diningCategory: freezed == diningCategory ? _self.diningCategory : diningCategory // ignore: cast_nullable_to_non_nullable
as String?,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as ExploreCoordinatesDto?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,ratingCount: freezed == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of ExplorePlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExploreCoordinatesDtoCopyWith<$Res>? get coordinates {
    if (_self.coordinates == null) {
    return null;
  }

  return $ExploreCoordinatesDtoCopyWith<$Res>(_self.coordinates!, (value) {
    return _then(_self.copyWith(coordinates: value));
  });
}
}


/// Adds pattern-matching-related methods to [ExplorePlaceDto].
extension ExplorePlaceDtoPatterns on ExplorePlaceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExplorePlaceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExplorePlaceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExplorePlaceDto value)  $default,){
final _that = this;
switch (_that) {
case _ExplorePlaceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExplorePlaceDto value)?  $default,){
final _that = this;
switch (_that) {
case _ExplorePlaceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String type,  String name,  String? address,  String? category,  String? diningCategory,  ExploreCoordinatesDto? coordinates,  double? rating,  int? ratingCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExplorePlaceDto() when $default != null:
return $default(_that.id,_that.type,_that.name,_that.address,_that.category,_that.diningCategory,_that.coordinates,_that.rating,_that.ratingCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String type,  String name,  String? address,  String? category,  String? diningCategory,  ExploreCoordinatesDto? coordinates,  double? rating,  int? ratingCount)  $default,) {final _that = this;
switch (_that) {
case _ExplorePlaceDto():
return $default(_that.id,_that.type,_that.name,_that.address,_that.category,_that.diningCategory,_that.coordinates,_that.rating,_that.ratingCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String type,  String name,  String? address,  String? category,  String? diningCategory,  ExploreCoordinatesDto? coordinates,  double? rating,  int? ratingCount)?  $default,) {final _that = this;
switch (_that) {
case _ExplorePlaceDto() when $default != null:
return $default(_that.id,_that.type,_that.name,_that.address,_that.category,_that.diningCategory,_that.coordinates,_that.rating,_that.ratingCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExplorePlaceDto implements ExplorePlaceDto {
  const _ExplorePlaceDto({required this.id, required this.type, required this.name, this.address, this.category, this.diningCategory, this.coordinates, this.rating, this.ratingCount});
  factory _ExplorePlaceDto.fromJson(Map<String, dynamic> json) => _$ExplorePlaceDtoFromJson(json);

@override final  String id;
@override final  String type;
@override final  String name;
@override final  String? address;
@override final  String? category;
@override final  String? diningCategory;
@override final  ExploreCoordinatesDto? coordinates;
@override final  double? rating;
@override final  int? ratingCount;

/// Create a copy of ExplorePlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExplorePlaceDtoCopyWith<_ExplorePlaceDto> get copyWith => __$ExplorePlaceDtoCopyWithImpl<_ExplorePlaceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExplorePlaceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExplorePlaceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.name, name) || other.name == name)&&(identical(other.address, address) || other.address == address)&&(identical(other.category, category) || other.category == category)&&(identical(other.diningCategory, diningCategory) || other.diningCategory == diningCategory)&&(identical(other.coordinates, coordinates) || other.coordinates == coordinates)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.ratingCount, ratingCount) || other.ratingCount == ratingCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,name,address,category,diningCategory,coordinates,rating,ratingCount);
}

@override
String toString() {
    return 'ExplorePlaceDto(id: $id, type: $type, name: $name, address: $address, category: $category, diningCategory: $diningCategory, coordinates: $coordinates, rating: $rating, ratingCount: $ratingCount)';
}


}

/// @nodoc
abstract mixin class _$ExplorePlaceDtoCopyWith<$Res> implements $ExplorePlaceDtoCopyWith<$Res> {
  factory _$ExplorePlaceDtoCopyWith(_ExplorePlaceDto value, $Res Function(_ExplorePlaceDto) _then) = __$ExplorePlaceDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String type, String name, String? address, String? category, String? diningCategory, ExploreCoordinatesDto? coordinates, double? rating, int? ratingCount
});


@override $ExploreCoordinatesDtoCopyWith<$Res>? get coordinates;

}
/// @nodoc
class __$ExplorePlaceDtoCopyWithImpl<$Res>
    implements _$ExplorePlaceDtoCopyWith<$Res> {
  __$ExplorePlaceDtoCopyWithImpl(this._self, this._then);

  final _ExplorePlaceDto _self;
  final $Res Function(_ExplorePlaceDto) _then;

/// Create a copy of ExplorePlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? name = null,Object? address = freezed,Object? category = freezed,Object? diningCategory = freezed,Object? coordinates = freezed,Object? rating = freezed,Object? ratingCount = freezed,}) {
  return _then(_ExplorePlaceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,diningCategory: freezed == diningCategory ? _self.diningCategory : diningCategory // ignore: cast_nullable_to_non_nullable
as String?,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as ExploreCoordinatesDto?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,ratingCount: freezed == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of ExplorePlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExploreCoordinatesDtoCopyWith<$Res>? get coordinates {
    if (_self.coordinates == null) {
    return null;
  }

  return $ExploreCoordinatesDtoCopyWith<$Res>(_self.coordinates!, (value) {
    return _then(_self.copyWith(coordinates: value));
  });
}
}


/// @nodoc
mixin _$ExploreCoordinatesDto {

 double get lat; double get lng;
/// Create a copy of ExploreCoordinatesDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExploreCoordinatesDtoCopyWith<ExploreCoordinatesDto> get copyWith => _$ExploreCoordinatesDtoCopyWithImpl<ExploreCoordinatesDto>(this as ExploreCoordinatesDto, _$identity);

  /// Serializes this ExploreCoordinatesDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExploreCoordinatesDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExploreCoordinatesDto&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExploreCoordinatesDto;
  return Object.hash(runtimeType,_this.lat,_this.lng);
}

@override
String toString() {
  final _this = this as ExploreCoordinatesDto;
  return 'ExploreCoordinatesDto(lat: ${_this.lat}, lng: ${_this.lng})';
}


}

/// @nodoc
abstract mixin class $ExploreCoordinatesDtoCopyWith<$Res>  {
  factory $ExploreCoordinatesDtoCopyWith(ExploreCoordinatesDto value, $Res Function(ExploreCoordinatesDto) _then) = _$ExploreCoordinatesDtoCopyWithImpl;
@useResult
$Res call({
 double lat, double lng
});




}
/// @nodoc
class _$ExploreCoordinatesDtoCopyWithImpl<$Res>
    implements $ExploreCoordinatesDtoCopyWith<$Res> {
  _$ExploreCoordinatesDtoCopyWithImpl(this._self, this._then);

  final ExploreCoordinatesDto _self;
  final $Res Function(ExploreCoordinatesDto) _then;

/// Create a copy of ExploreCoordinatesDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lat = null,Object? lng = null,}) {
  return _then(ExploreCoordinatesDto(
lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [ExploreCoordinatesDto].
extension ExploreCoordinatesDtoPatterns on ExploreCoordinatesDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExploreCoordinatesDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExploreCoordinatesDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExploreCoordinatesDto value)  $default,){
final _that = this;
switch (_that) {
case _ExploreCoordinatesDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExploreCoordinatesDto value)?  $default,){
final _that = this;
switch (_that) {
case _ExploreCoordinatesDto() when $default != null:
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
case _ExploreCoordinatesDto() when $default != null:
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
case _ExploreCoordinatesDto():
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
case _ExploreCoordinatesDto() when $default != null:
return $default(_that.lat,_that.lng);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExploreCoordinatesDto implements ExploreCoordinatesDto {
  const _ExploreCoordinatesDto({required this.lat, required this.lng});
  factory _ExploreCoordinatesDto.fromJson(Map<String, dynamic> json) => _$ExploreCoordinatesDtoFromJson(json);

@override final  double lat;
@override final  double lng;

/// Create a copy of ExploreCoordinatesDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExploreCoordinatesDtoCopyWith<_ExploreCoordinatesDto> get copyWith => __$ExploreCoordinatesDtoCopyWithImpl<_ExploreCoordinatesDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExploreCoordinatesDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExploreCoordinatesDto&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lat,lng);
}

@override
String toString() {
    return 'ExploreCoordinatesDto(lat: $lat, lng: $lng)';
}


}

/// @nodoc
abstract mixin class _$ExploreCoordinatesDtoCopyWith<$Res> implements $ExploreCoordinatesDtoCopyWith<$Res> {
  factory _$ExploreCoordinatesDtoCopyWith(_ExploreCoordinatesDto value, $Res Function(_ExploreCoordinatesDto) _then) = __$ExploreCoordinatesDtoCopyWithImpl;
@override @useResult
$Res call({
 double lat, double lng
});




}
/// @nodoc
class __$ExploreCoordinatesDtoCopyWithImpl<$Res>
    implements _$ExploreCoordinatesDtoCopyWith<$Res> {
  __$ExploreCoordinatesDtoCopyWithImpl(this._self, this._then);

  final _ExploreCoordinatesDto _self;
  final $Res Function(_ExploreCoordinatesDto) _then;

/// Create a copy of ExploreCoordinatesDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lat = null,Object? lng = null,}) {
  return _then(_ExploreCoordinatesDto(
lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
