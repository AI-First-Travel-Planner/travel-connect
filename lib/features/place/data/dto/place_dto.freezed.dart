// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'place_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PlaceDto {

 String get id; String get type; String get name; String? get address; String? get category; String? get diningCategory; CoordinatesDto? get coordinates; List<String>? get dishes; OpeningHoursDto get openingHours; VisitDurationDto get visitDuration; PriceDto get price; double? get rating; int? get ratingCount; String? get updatedAt;@JsonKey(fromJson: _photoOrNull) PhotoDto? get coverPhoto; String? get providerUrl;
/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceDtoCopyWith<PlaceDto> get copyWith => _$PlaceDtoCopyWithImpl<PlaceDto>(this as PlaceDto, _$identity);

  /// Serializes this PlaceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlaceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.diningCategory, _this.diningCategory) || other.diningCategory == _this.diningCategory)&&(identical(other.coordinates, _this.coordinates) || other.coordinates == _this.coordinates)&&const DeepCollectionEquality().equals(other.dishes, _this.dishes)&&(identical(other.openingHours, _this.openingHours) || other.openingHours == _this.openingHours)&&(identical(other.visitDuration, _this.visitDuration) || other.visitDuration == _this.visitDuration)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.ratingCount, _this.ratingCount) || other.ratingCount == _this.ratingCount)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.coverPhoto, _this.coverPhoto) || other.coverPhoto == _this.coverPhoto)&&(identical(other.providerUrl, _this.providerUrl) || other.providerUrl == _this.providerUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlaceDto;
  return Object.hash(runtimeType,_this.id,_this.type,_this.name,_this.address,_this.category,_this.diningCategory,_this.coordinates,const DeepCollectionEquality().hash(_this.dishes),_this.openingHours,_this.visitDuration,_this.price,_this.rating,_this.ratingCount,_this.updatedAt,_this.coverPhoto,_this.providerUrl);
}

@override
String toString() {
  final _this = this as PlaceDto;
  return 'PlaceDto(id: ${_this.id}, type: ${_this.type}, name: ${_this.name}, address: ${_this.address}, category: ${_this.category}, diningCategory: ${_this.diningCategory}, coordinates: ${_this.coordinates}, dishes: ${_this.dishes}, openingHours: ${_this.openingHours}, visitDuration: ${_this.visitDuration}, price: ${_this.price}, rating: ${_this.rating}, ratingCount: ${_this.ratingCount}, updatedAt: ${_this.updatedAt}, coverPhoto: ${_this.coverPhoto}, providerUrl: ${_this.providerUrl})';
}


}

/// @nodoc
abstract mixin class $PlaceDtoCopyWith<$Res>  {
  factory $PlaceDtoCopyWith(PlaceDto value, $Res Function(PlaceDto) _then) = _$PlaceDtoCopyWithImpl;
@useResult
$Res call({
 String id, String type, String name, String? address, String? category, String? diningCategory, CoordinatesDto? coordinates, List<String>? dishes, OpeningHoursDto openingHours, VisitDurationDto visitDuration, PriceDto price, double? rating, int? ratingCount, String? updatedAt,@JsonKey(fromJson: _photoOrNull) PhotoDto? coverPhoto, String? providerUrl
});


$CoordinatesDtoCopyWith<$Res>? get coordinates;$OpeningHoursDtoCopyWith<$Res> get openingHours;$VisitDurationDtoCopyWith<$Res> get visitDuration;$PriceDtoCopyWith<$Res> get price;$PhotoDtoCopyWith<$Res>? get coverPhoto;

}
/// @nodoc
class _$PlaceDtoCopyWithImpl<$Res>
    implements $PlaceDtoCopyWith<$Res> {
  _$PlaceDtoCopyWithImpl(this._self, this._then);

  final PlaceDto _self;
  final $Res Function(PlaceDto) _then;

/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? name = null,Object? address = freezed,Object? category = freezed,Object? diningCategory = freezed,Object? coordinates = freezed,Object? dishes = freezed,Object? openingHours = null,Object? visitDuration = null,Object? price = null,Object? rating = freezed,Object? ratingCount = freezed,Object? updatedAt = freezed,Object? coverPhoto = freezed,Object? providerUrl = freezed,}) {
  return _then(PlaceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,diningCategory: freezed == diningCategory ? _self.diningCategory : diningCategory // ignore: cast_nullable_to_non_nullable
as String?,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as CoordinatesDto?,dishes: freezed == dishes ? _self.dishes : dishes // ignore: cast_nullable_to_non_nullable
as List<String>?,openingHours: null == openingHours ? _self.openingHours : openingHours // ignore: cast_nullable_to_non_nullable
as OpeningHoursDto,visitDuration: null == visitDuration ? _self.visitDuration : visitDuration // ignore: cast_nullable_to_non_nullable
as VisitDurationDto,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as PriceDto,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,ratingCount: freezed == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,coverPhoto: freezed == coverPhoto ? _self.coverPhoto : coverPhoto // ignore: cast_nullable_to_non_nullable
as PhotoDto?,providerUrl: freezed == providerUrl ? _self.providerUrl : providerUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CoordinatesDtoCopyWith<$Res>? get coordinates {
    if (_self.coordinates == null) {
    return null;
  }

  return $CoordinatesDtoCopyWith<$Res>(_self.coordinates!, (value) {
    return _then(_self.copyWith(coordinates: value));
  });
}/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OpeningHoursDtoCopyWith<$Res> get openingHours {
  
  return $OpeningHoursDtoCopyWith<$Res>(_self.openingHours, (value) {
    return _then(_self.copyWith(openingHours: value));
  });
}/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VisitDurationDtoCopyWith<$Res> get visitDuration {
  
  return $VisitDurationDtoCopyWith<$Res>(_self.visitDuration, (value) {
    return _then(_self.copyWith(visitDuration: value));
  });
}/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PriceDtoCopyWith<$Res> get price {
  
  return $PriceDtoCopyWith<$Res>(_self.price, (value) {
    return _then(_self.copyWith(price: value));
  });
}/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoDtoCopyWith<$Res>? get coverPhoto {
    if (_self.coverPhoto == null) {
    return null;
  }

  return $PhotoDtoCopyWith<$Res>(_self.coverPhoto!, (value) {
    return _then(_self.copyWith(coverPhoto: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlaceDto].
extension PlaceDtoPatterns on PlaceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaceDto value)  $default,){
final _that = this;
switch (_that) {
case _PlaceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaceDto value)?  $default,){
final _that = this;
switch (_that) {
case _PlaceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String type,  String name,  String? address,  String? category,  String? diningCategory,  CoordinatesDto? coordinates,  List<String>? dishes,  OpeningHoursDto openingHours,  VisitDurationDto visitDuration,  PriceDto price,  double? rating,  int? ratingCount,  String? updatedAt, @JsonKey(fromJson: _photoOrNull)  PhotoDto? coverPhoto,  String? providerUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaceDto() when $default != null:
return $default(_that.id,_that.type,_that.name,_that.address,_that.category,_that.diningCategory,_that.coordinates,_that.dishes,_that.openingHours,_that.visitDuration,_that.price,_that.rating,_that.ratingCount,_that.updatedAt,_that.coverPhoto,_that.providerUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String type,  String name,  String? address,  String? category,  String? diningCategory,  CoordinatesDto? coordinates,  List<String>? dishes,  OpeningHoursDto openingHours,  VisitDurationDto visitDuration,  PriceDto price,  double? rating,  int? ratingCount,  String? updatedAt, @JsonKey(fromJson: _photoOrNull)  PhotoDto? coverPhoto,  String? providerUrl)  $default,) {final _that = this;
switch (_that) {
case _PlaceDto():
return $default(_that.id,_that.type,_that.name,_that.address,_that.category,_that.diningCategory,_that.coordinates,_that.dishes,_that.openingHours,_that.visitDuration,_that.price,_that.rating,_that.ratingCount,_that.updatedAt,_that.coverPhoto,_that.providerUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String type,  String name,  String? address,  String? category,  String? diningCategory,  CoordinatesDto? coordinates,  List<String>? dishes,  OpeningHoursDto openingHours,  VisitDurationDto visitDuration,  PriceDto price,  double? rating,  int? ratingCount,  String? updatedAt, @JsonKey(fromJson: _photoOrNull)  PhotoDto? coverPhoto,  String? providerUrl)?  $default,) {final _that = this;
switch (_that) {
case _PlaceDto() when $default != null:
return $default(_that.id,_that.type,_that.name,_that.address,_that.category,_that.diningCategory,_that.coordinates,_that.dishes,_that.openingHours,_that.visitDuration,_that.price,_that.rating,_that.ratingCount,_that.updatedAt,_that.coverPhoto,_that.providerUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlaceDto implements PlaceDto {
  const _PlaceDto({required this.id, required this.type, required this.name, this.address, this.category, this.diningCategory, this.coordinates,  List<String>? dishes, required this.openingHours, required this.visitDuration, required this.price, this.rating, this.ratingCount, this.updatedAt, @JsonKey(fromJson: _photoOrNull) this.coverPhoto, this.providerUrl}): _dishes = dishes;
  factory _PlaceDto.fromJson(Map<String, dynamic> json) => _$PlaceDtoFromJson(json);

@override final  String id;
@override final  String type;
@override final  String name;
@override final  String? address;
@override final  String? category;
@override final  String? diningCategory;
@override final  CoordinatesDto? coordinates;
 final  List<String>? _dishes;
@override List<String>? get dishes {
  final value = _dishes;
  if (value == null) return null;
  if (_dishes is EqualUnmodifiableListView) return _dishes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  OpeningHoursDto openingHours;
@override final  VisitDurationDto visitDuration;
@override final  PriceDto price;
@override final  double? rating;
@override final  int? ratingCount;
@override final  String? updatedAt;
@override@JsonKey(fromJson: _photoOrNull) final  PhotoDto? coverPhoto;
@override final  String? providerUrl;

/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceDtoCopyWith<_PlaceDto> get copyWith => __$PlaceDtoCopyWithImpl<_PlaceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlaceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.name, name) || other.name == name)&&(identical(other.address, address) || other.address == address)&&(identical(other.category, category) || other.category == category)&&(identical(other.diningCategory, diningCategory) || other.diningCategory == diningCategory)&&(identical(other.coordinates, coordinates) || other.coordinates == coordinates)&&const DeepCollectionEquality().equals(other.dishes, _dishes)&&(identical(other.openingHours, openingHours) || other.openingHours == openingHours)&&(identical(other.visitDuration, visitDuration) || other.visitDuration == visitDuration)&&(identical(other.price, price) || other.price == price)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.ratingCount, ratingCount) || other.ratingCount == ratingCount)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.coverPhoto, coverPhoto) || other.coverPhoto == coverPhoto)&&(identical(other.providerUrl, providerUrl) || other.providerUrl == providerUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,name,address,category,diningCategory,coordinates,const DeepCollectionEquality().hash(_dishes),openingHours,visitDuration,price,rating,ratingCount,updatedAt,coverPhoto,providerUrl);
}

@override
String toString() {
    return 'PlaceDto(id: $id, type: $type, name: $name, address: $address, category: $category, diningCategory: $diningCategory, coordinates: $coordinates, dishes: $dishes, openingHours: $openingHours, visitDuration: $visitDuration, price: $price, rating: $rating, ratingCount: $ratingCount, updatedAt: $updatedAt, coverPhoto: $coverPhoto, providerUrl: $providerUrl)';
}


}

/// @nodoc
abstract mixin class _$PlaceDtoCopyWith<$Res> implements $PlaceDtoCopyWith<$Res> {
  factory _$PlaceDtoCopyWith(_PlaceDto value, $Res Function(_PlaceDto) _then) = __$PlaceDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String type, String name, String? address, String? category, String? diningCategory, CoordinatesDto? coordinates, List<String>? dishes, OpeningHoursDto openingHours, VisitDurationDto visitDuration, PriceDto price, double? rating, int? ratingCount, String? updatedAt,@JsonKey(fromJson: _photoOrNull) PhotoDto? coverPhoto, String? providerUrl
});


@override $CoordinatesDtoCopyWith<$Res>? get coordinates;@override $OpeningHoursDtoCopyWith<$Res> get openingHours;@override $VisitDurationDtoCopyWith<$Res> get visitDuration;@override $PriceDtoCopyWith<$Res> get price;@override $PhotoDtoCopyWith<$Res>? get coverPhoto;

}
/// @nodoc
class __$PlaceDtoCopyWithImpl<$Res>
    implements _$PlaceDtoCopyWith<$Res> {
  __$PlaceDtoCopyWithImpl(this._self, this._then);

  final _PlaceDto _self;
  final $Res Function(_PlaceDto) _then;

/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? name = null,Object? address = freezed,Object? category = freezed,Object? diningCategory = freezed,Object? coordinates = freezed,Object? dishes = freezed,Object? openingHours = null,Object? visitDuration = null,Object? price = null,Object? rating = freezed,Object? ratingCount = freezed,Object? updatedAt = freezed,Object? coverPhoto = freezed,Object? providerUrl = freezed,}) {
  return _then(_PlaceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,diningCategory: freezed == diningCategory ? _self.diningCategory : diningCategory // ignore: cast_nullable_to_non_nullable
as String?,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as CoordinatesDto?,dishes: freezed == dishes ? _self._dishes : dishes // ignore: cast_nullable_to_non_nullable
as List<String>?,openingHours: null == openingHours ? _self.openingHours : openingHours // ignore: cast_nullable_to_non_nullable
as OpeningHoursDto,visitDuration: null == visitDuration ? _self.visitDuration : visitDuration // ignore: cast_nullable_to_non_nullable
as VisitDurationDto,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as PriceDto,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,ratingCount: freezed == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,coverPhoto: freezed == coverPhoto ? _self.coverPhoto : coverPhoto // ignore: cast_nullable_to_non_nullable
as PhotoDto?,providerUrl: freezed == providerUrl ? _self.providerUrl : providerUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CoordinatesDtoCopyWith<$Res>? get coordinates {
    if (_self.coordinates == null) {
    return null;
  }

  return $CoordinatesDtoCopyWith<$Res>(_self.coordinates!, (value) {
    return _then(_self.copyWith(coordinates: value));
  });
}/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OpeningHoursDtoCopyWith<$Res> get openingHours {
  
  return $OpeningHoursDtoCopyWith<$Res>(_self.openingHours, (value) {
    return _then(_self.copyWith(openingHours: value));
  });
}/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VisitDurationDtoCopyWith<$Res> get visitDuration {
  
  return $VisitDurationDtoCopyWith<$Res>(_self.visitDuration, (value) {
    return _then(_self.copyWith(visitDuration: value));
  });
}/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PriceDtoCopyWith<$Res> get price {
  
  return $PriceDtoCopyWith<$Res>(_self.price, (value) {
    return _then(_self.copyWith(price: value));
  });
}/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoDtoCopyWith<$Res>? get coverPhoto {
    if (_self.coverPhoto == null) {
    return null;
  }

  return $PhotoDtoCopyWith<$Res>(_self.coverPhoto!, (value) {
    return _then(_self.copyWith(coverPhoto: value));
  });
}
}


/// @nodoc
mixin _$PhotoDto {

 String get url; int get width; int get height; String get author; String? get license; String? get licenseUrl; String? get sourceUrl;
/// Create a copy of PhotoDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoDtoCopyWith<PhotoDto> get copyWith => _$PhotoDtoCopyWithImpl<PhotoDto>(this as PhotoDto, _$identity);

  /// Serializes this PhotoDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PhotoDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoDto&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.author, _this.author) || other.author == _this.author)&&(identical(other.license, _this.license) || other.license == _this.license)&&(identical(other.licenseUrl, _this.licenseUrl) || other.licenseUrl == _this.licenseUrl)&&(identical(other.sourceUrl, _this.sourceUrl) || other.sourceUrl == _this.sourceUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PhotoDto;
  return Object.hash(runtimeType,_this.url,_this.width,_this.height,_this.author,_this.license,_this.licenseUrl,_this.sourceUrl);
}

@override
String toString() {
  final _this = this as PhotoDto;
  return 'PhotoDto(url: ${_this.url}, width: ${_this.width}, height: ${_this.height}, author: ${_this.author}, license: ${_this.license}, licenseUrl: ${_this.licenseUrl}, sourceUrl: ${_this.sourceUrl})';
}


}

/// @nodoc
abstract mixin class $PhotoDtoCopyWith<$Res>  {
  factory $PhotoDtoCopyWith(PhotoDto value, $Res Function(PhotoDto) _then) = _$PhotoDtoCopyWithImpl;
@useResult
$Res call({
 String url, int width, int height, String author, String? license, String? licenseUrl, String? sourceUrl
});




}
/// @nodoc
class _$PhotoDtoCopyWithImpl<$Res>
    implements $PhotoDtoCopyWith<$Res> {
  _$PhotoDtoCopyWithImpl(this._self, this._then);

  final PhotoDto _self;
  final $Res Function(PhotoDto) _then;

/// Create a copy of PhotoDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? width = null,Object? height = null,Object? author = null,Object? license = freezed,Object? licenseUrl = freezed,Object? sourceUrl = freezed,}) {
  return _then(PhotoDto(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String,license: freezed == license ? _self.license : license // ignore: cast_nullable_to_non_nullable
as String?,licenseUrl: freezed == licenseUrl ? _self.licenseUrl : licenseUrl // ignore: cast_nullable_to_non_nullable
as String?,sourceUrl: freezed == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PhotoDto].
extension PhotoDtoPatterns on PhotoDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PhotoDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PhotoDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PhotoDto value)  $default,){
final _that = this;
switch (_that) {
case _PhotoDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PhotoDto value)?  $default,){
final _that = this;
switch (_that) {
case _PhotoDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String url,  int width,  int height,  String author,  String? license,  String? licenseUrl,  String? sourceUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PhotoDto() when $default != null:
return $default(_that.url,_that.width,_that.height,_that.author,_that.license,_that.licenseUrl,_that.sourceUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String url,  int width,  int height,  String author,  String? license,  String? licenseUrl,  String? sourceUrl)  $default,) {final _that = this;
switch (_that) {
case _PhotoDto():
return $default(_that.url,_that.width,_that.height,_that.author,_that.license,_that.licenseUrl,_that.sourceUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String url,  int width,  int height,  String author,  String? license,  String? licenseUrl,  String? sourceUrl)?  $default,) {final _that = this;
switch (_that) {
case _PhotoDto() when $default != null:
return $default(_that.url,_that.width,_that.height,_that.author,_that.license,_that.licenseUrl,_that.sourceUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PhotoDto implements PhotoDto {
  const _PhotoDto({required this.url, required this.width, required this.height, required this.author, this.license, this.licenseUrl, this.sourceUrl});
  factory _PhotoDto.fromJson(Map<String, dynamic> json) => _$PhotoDtoFromJson(json);

@override final  String url;
@override final  int width;
@override final  int height;
@override final  String author;
@override final  String? license;
@override final  String? licenseUrl;
@override final  String? sourceUrl;

/// Create a copy of PhotoDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhotoDtoCopyWith<_PhotoDto> get copyWith => __$PhotoDtoCopyWithImpl<_PhotoDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PhotoDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhotoDto&&(identical(other.url, url) || other.url == url)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.author, author) || other.author == author)&&(identical(other.license, license) || other.license == license)&&(identical(other.licenseUrl, licenseUrl) || other.licenseUrl == licenseUrl)&&(identical(other.sourceUrl, sourceUrl) || other.sourceUrl == sourceUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,url,width,height,author,license,licenseUrl,sourceUrl);
}

@override
String toString() {
    return 'PhotoDto(url: $url, width: $width, height: $height, author: $author, license: $license, licenseUrl: $licenseUrl, sourceUrl: $sourceUrl)';
}


}

/// @nodoc
abstract mixin class _$PhotoDtoCopyWith<$Res> implements $PhotoDtoCopyWith<$Res> {
  factory _$PhotoDtoCopyWith(_PhotoDto value, $Res Function(_PhotoDto) _then) = __$PhotoDtoCopyWithImpl;
@override @useResult
$Res call({
 String url, int width, int height, String author, String? license, String? licenseUrl, String? sourceUrl
});




}
/// @nodoc
class __$PhotoDtoCopyWithImpl<$Res>
    implements _$PhotoDtoCopyWith<$Res> {
  __$PhotoDtoCopyWithImpl(this._self, this._then);

  final _PhotoDto _self;
  final $Res Function(_PhotoDto) _then;

/// Create a copy of PhotoDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? width = null,Object? height = null,Object? author = null,Object? license = freezed,Object? licenseUrl = freezed,Object? sourceUrl = freezed,}) {
  return _then(_PhotoDto(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String,license: freezed == license ? _self.license : license // ignore: cast_nullable_to_non_nullable
as String?,licenseUrl: freezed == licenseUrl ? _self.licenseUrl : licenseUrl // ignore: cast_nullable_to_non_nullable
as String?,sourceUrl: freezed == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$CoordinatesDto {

 double get lat; double get lng;
/// Create a copy of CoordinatesDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CoordinatesDtoCopyWith<CoordinatesDto> get copyWith => _$CoordinatesDtoCopyWithImpl<CoordinatesDto>(this as CoordinatesDto, _$identity);

  /// Serializes this CoordinatesDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CoordinatesDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CoordinatesDto&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CoordinatesDto;
  return Object.hash(runtimeType,_this.lat,_this.lng);
}

@override
String toString() {
  final _this = this as CoordinatesDto;
  return 'CoordinatesDto(lat: ${_this.lat}, lng: ${_this.lng})';
}


}

/// @nodoc
abstract mixin class $CoordinatesDtoCopyWith<$Res>  {
  factory $CoordinatesDtoCopyWith(CoordinatesDto value, $Res Function(CoordinatesDto) _then) = _$CoordinatesDtoCopyWithImpl;
@useResult
$Res call({
 double lat, double lng
});




}
/// @nodoc
class _$CoordinatesDtoCopyWithImpl<$Res>
    implements $CoordinatesDtoCopyWith<$Res> {
  _$CoordinatesDtoCopyWithImpl(this._self, this._then);

  final CoordinatesDto _self;
  final $Res Function(CoordinatesDto) _then;

/// Create a copy of CoordinatesDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lat = null,Object? lng = null,}) {
  return _then(CoordinatesDto(
lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [CoordinatesDto].
extension CoordinatesDtoPatterns on CoordinatesDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CoordinatesDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CoordinatesDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CoordinatesDto value)  $default,){
final _that = this;
switch (_that) {
case _CoordinatesDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CoordinatesDto value)?  $default,){
final _that = this;
switch (_that) {
case _CoordinatesDto() when $default != null:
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
case _CoordinatesDto() when $default != null:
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
case _CoordinatesDto():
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
case _CoordinatesDto() when $default != null:
return $default(_that.lat,_that.lng);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CoordinatesDto implements CoordinatesDto {
  const _CoordinatesDto({required this.lat, required this.lng});
  factory _CoordinatesDto.fromJson(Map<String, dynamic> json) => _$CoordinatesDtoFromJson(json);

@override final  double lat;
@override final  double lng;

/// Create a copy of CoordinatesDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CoordinatesDtoCopyWith<_CoordinatesDto> get copyWith => __$CoordinatesDtoCopyWithImpl<_CoordinatesDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CoordinatesDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CoordinatesDto&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lat,lng);
}

@override
String toString() {
    return 'CoordinatesDto(lat: $lat, lng: $lng)';
}


}

/// @nodoc
abstract mixin class _$CoordinatesDtoCopyWith<$Res> implements $CoordinatesDtoCopyWith<$Res> {
  factory _$CoordinatesDtoCopyWith(_CoordinatesDto value, $Res Function(_CoordinatesDto) _then) = __$CoordinatesDtoCopyWithImpl;
@override @useResult
$Res call({
 double lat, double lng
});




}
/// @nodoc
class __$CoordinatesDtoCopyWithImpl<$Res>
    implements _$CoordinatesDtoCopyWith<$Res> {
  __$CoordinatesDtoCopyWithImpl(this._self, this._then);

  final _CoordinatesDto _self;
  final $Res Function(_CoordinatesDto) _then;

/// Create a copy of CoordinatesDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lat = null,Object? lng = null,}) {
  return _then(_CoordinatesDto(
lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$OpeningHoursDto {

 String get status; List<DayHoursDto>? get weekly; List<String> get closedDates;
/// Create a copy of OpeningHoursDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpeningHoursDtoCopyWith<OpeningHoursDto> get copyWith => _$OpeningHoursDtoCopyWithImpl<OpeningHoursDto>(this as OpeningHoursDto, _$identity);

  /// Serializes this OpeningHoursDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OpeningHoursDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpeningHoursDto&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.weekly, _this.weekly)&&const DeepCollectionEquality().equals(other.closedDates, _this.closedDates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OpeningHoursDto;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.weekly),const DeepCollectionEquality().hash(_this.closedDates));
}

@override
String toString() {
  final _this = this as OpeningHoursDto;
  return 'OpeningHoursDto(status: ${_this.status}, weekly: ${_this.weekly}, closedDates: ${_this.closedDates})';
}


}

/// @nodoc
abstract mixin class $OpeningHoursDtoCopyWith<$Res>  {
  factory $OpeningHoursDtoCopyWith(OpeningHoursDto value, $Res Function(OpeningHoursDto) _then) = _$OpeningHoursDtoCopyWithImpl;
@useResult
$Res call({
 String status, List<DayHoursDto>? weekly, List<String> closedDates
});




}
/// @nodoc
class _$OpeningHoursDtoCopyWithImpl<$Res>
    implements $OpeningHoursDtoCopyWith<$Res> {
  _$OpeningHoursDtoCopyWithImpl(this._self, this._then);

  final OpeningHoursDto _self;
  final $Res Function(OpeningHoursDto) _then;

/// Create a copy of OpeningHoursDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? weekly = freezed,Object? closedDates = null,}) {
  return _then(OpeningHoursDto(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,weekly: freezed == weekly ? _self.weekly : weekly // ignore: cast_nullable_to_non_nullable
as List<DayHoursDto>?,closedDates: null == closedDates ? _self.closedDates : closedDates // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [OpeningHoursDto].
extension OpeningHoursDtoPatterns on OpeningHoursDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OpeningHoursDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OpeningHoursDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OpeningHoursDto value)  $default,){
final _that = this;
switch (_that) {
case _OpeningHoursDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OpeningHoursDto value)?  $default,){
final _that = this;
switch (_that) {
case _OpeningHoursDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String status,  List<DayHoursDto>? weekly,  List<String> closedDates)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OpeningHoursDto() when $default != null:
return $default(_that.status,_that.weekly,_that.closedDates);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String status,  List<DayHoursDto>? weekly,  List<String> closedDates)  $default,) {final _that = this;
switch (_that) {
case _OpeningHoursDto():
return $default(_that.status,_that.weekly,_that.closedDates);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String status,  List<DayHoursDto>? weekly,  List<String> closedDates)?  $default,) {final _that = this;
switch (_that) {
case _OpeningHoursDto() when $default != null:
return $default(_that.status,_that.weekly,_that.closedDates);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OpeningHoursDto implements OpeningHoursDto {
  const _OpeningHoursDto({required this.status,  List<DayHoursDto>? weekly,  List<String> closedDates = const <String>[]}): _weekly = weekly,_closedDates = closedDates;
  factory _OpeningHoursDto.fromJson(Map<String, dynamic> json) => _$OpeningHoursDtoFromJson(json);

@override final  String status;
 final  List<DayHoursDto>? _weekly;
@override List<DayHoursDto>? get weekly {
  final value = _weekly;
  if (value == null) return null;
  if (_weekly is EqualUnmodifiableListView) return _weekly;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<String> _closedDates;
@override@JsonKey() List<String> get closedDates {
  if (_closedDates is EqualUnmodifiableListView) return _closedDates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_closedDates);
}


/// Create a copy of OpeningHoursDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpeningHoursDtoCopyWith<_OpeningHoursDto> get copyWith => __$OpeningHoursDtoCopyWithImpl<_OpeningHoursDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OpeningHoursDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpeningHoursDto&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.weekly, _weekly)&&const DeepCollectionEquality().equals(other.closedDates, _closedDates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_weekly),const DeepCollectionEquality().hash(_closedDates));
}

@override
String toString() {
    return 'OpeningHoursDto(status: $status, weekly: $weekly, closedDates: $closedDates)';
}


}

/// @nodoc
abstract mixin class _$OpeningHoursDtoCopyWith<$Res> implements $OpeningHoursDtoCopyWith<$Res> {
  factory _$OpeningHoursDtoCopyWith(_OpeningHoursDto value, $Res Function(_OpeningHoursDto) _then) = __$OpeningHoursDtoCopyWithImpl;
@override @useResult
$Res call({
 String status, List<DayHoursDto>? weekly, List<String> closedDates
});




}
/// @nodoc
class __$OpeningHoursDtoCopyWithImpl<$Res>
    implements _$OpeningHoursDtoCopyWith<$Res> {
  __$OpeningHoursDtoCopyWithImpl(this._self, this._then);

  final _OpeningHoursDto _self;
  final $Res Function(_OpeningHoursDto) _then;

/// Create a copy of OpeningHoursDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? weekly = freezed,Object? closedDates = null,}) {
  return _then(_OpeningHoursDto(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,weekly: freezed == weekly ? _self._weekly : weekly // ignore: cast_nullable_to_non_nullable
as List<DayHoursDto>?,closedDates: null == closedDates ? _self._closedDates : closedDates // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$DayHoursDto {

 int get dayOfWeek; bool get isClosed; List<PeriodDto> get periods;
/// Create a copy of DayHoursDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayHoursDtoCopyWith<DayHoursDto> get copyWith => _$DayHoursDtoCopyWithImpl<DayHoursDto>(this as DayHoursDto, _$identity);

  /// Serializes this DayHoursDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DayHoursDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayHoursDto&&(identical(other.dayOfWeek, _this.dayOfWeek) || other.dayOfWeek == _this.dayOfWeek)&&(identical(other.isClosed, _this.isClosed) || other.isClosed == _this.isClosed)&&const DeepCollectionEquality().equals(other.periods, _this.periods));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DayHoursDto;
  return Object.hash(runtimeType,_this.dayOfWeek,_this.isClosed,const DeepCollectionEquality().hash(_this.periods));
}

@override
String toString() {
  final _this = this as DayHoursDto;
  return 'DayHoursDto(dayOfWeek: ${_this.dayOfWeek}, isClosed: ${_this.isClosed}, periods: ${_this.periods})';
}


}

/// @nodoc
abstract mixin class $DayHoursDtoCopyWith<$Res>  {
  factory $DayHoursDtoCopyWith(DayHoursDto value, $Res Function(DayHoursDto) _then) = _$DayHoursDtoCopyWithImpl;
@useResult
$Res call({
 int dayOfWeek, bool isClosed, List<PeriodDto> periods
});




}
/// @nodoc
class _$DayHoursDtoCopyWithImpl<$Res>
    implements $DayHoursDtoCopyWith<$Res> {
  _$DayHoursDtoCopyWithImpl(this._self, this._then);

  final DayHoursDto _self;
  final $Res Function(DayHoursDto) _then;

/// Create a copy of DayHoursDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dayOfWeek = null,Object? isClosed = null,Object? periods = null,}) {
  return _then(DayHoursDto(
dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,isClosed: null == isClosed ? _self.isClosed : isClosed // ignore: cast_nullable_to_non_nullable
as bool,periods: null == periods ? _self.periods : periods // ignore: cast_nullable_to_non_nullable
as List<PeriodDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [DayHoursDto].
extension DayHoursDtoPatterns on DayHoursDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DayHoursDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DayHoursDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DayHoursDto value)  $default,){
final _that = this;
switch (_that) {
case _DayHoursDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DayHoursDto value)?  $default,){
final _that = this;
switch (_that) {
case _DayHoursDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int dayOfWeek,  bool isClosed,  List<PeriodDto> periods)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DayHoursDto() when $default != null:
return $default(_that.dayOfWeek,_that.isClosed,_that.periods);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int dayOfWeek,  bool isClosed,  List<PeriodDto> periods)  $default,) {final _that = this;
switch (_that) {
case _DayHoursDto():
return $default(_that.dayOfWeek,_that.isClosed,_that.periods);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int dayOfWeek,  bool isClosed,  List<PeriodDto> periods)?  $default,) {final _that = this;
switch (_that) {
case _DayHoursDto() when $default != null:
return $default(_that.dayOfWeek,_that.isClosed,_that.periods);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DayHoursDto implements DayHoursDto {
  const _DayHoursDto({required this.dayOfWeek, required this.isClosed,  List<PeriodDto> periods = const <PeriodDto>[]}): _periods = periods;
  factory _DayHoursDto.fromJson(Map<String, dynamic> json) => _$DayHoursDtoFromJson(json);

@override final  int dayOfWeek;
@override final  bool isClosed;
 final  List<PeriodDto> _periods;
@override@JsonKey() List<PeriodDto> get periods {
  if (_periods is EqualUnmodifiableListView) return _periods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_periods);
}


/// Create a copy of DayHoursDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DayHoursDtoCopyWith<_DayHoursDto> get copyWith => __$DayHoursDtoCopyWithImpl<_DayHoursDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DayHoursDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DayHoursDto&&(identical(other.dayOfWeek, dayOfWeek) || other.dayOfWeek == dayOfWeek)&&(identical(other.isClosed, isClosed) || other.isClosed == isClosed)&&const DeepCollectionEquality().equals(other.periods, _periods));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,dayOfWeek,isClosed,const DeepCollectionEquality().hash(_periods));
}

@override
String toString() {
    return 'DayHoursDto(dayOfWeek: $dayOfWeek, isClosed: $isClosed, periods: $periods)';
}


}

/// @nodoc
abstract mixin class _$DayHoursDtoCopyWith<$Res> implements $DayHoursDtoCopyWith<$Res> {
  factory _$DayHoursDtoCopyWith(_DayHoursDto value, $Res Function(_DayHoursDto) _then) = __$DayHoursDtoCopyWithImpl;
@override @useResult
$Res call({
 int dayOfWeek, bool isClosed, List<PeriodDto> periods
});




}
/// @nodoc
class __$DayHoursDtoCopyWithImpl<$Res>
    implements _$DayHoursDtoCopyWith<$Res> {
  __$DayHoursDtoCopyWithImpl(this._self, this._then);

  final _DayHoursDto _self;
  final $Res Function(_DayHoursDto) _then;

/// Create a copy of DayHoursDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dayOfWeek = null,Object? isClosed = null,Object? periods = null,}) {
  return _then(_DayHoursDto(
dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,isClosed: null == isClosed ? _self.isClosed : isClosed // ignore: cast_nullable_to_non_nullable
as bool,periods: null == periods ? _self._periods : periods // ignore: cast_nullable_to_non_nullable
as List<PeriodDto>,
  ));
}


}


/// @nodoc
mixin _$PeriodDto {

 String get open; String get close;
/// Create a copy of PeriodDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PeriodDtoCopyWith<PeriodDto> get copyWith => _$PeriodDtoCopyWithImpl<PeriodDto>(this as PeriodDto, _$identity);

  /// Serializes this PeriodDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PeriodDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PeriodDto&&(identical(other.open, _this.open) || other.open == _this.open)&&(identical(other.close, _this.close) || other.close == _this.close));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PeriodDto;
  return Object.hash(runtimeType,_this.open,_this.close);
}

@override
String toString() {
  final _this = this as PeriodDto;
  return 'PeriodDto(open: ${_this.open}, close: ${_this.close})';
}


}

/// @nodoc
abstract mixin class $PeriodDtoCopyWith<$Res>  {
  factory $PeriodDtoCopyWith(PeriodDto value, $Res Function(PeriodDto) _then) = _$PeriodDtoCopyWithImpl;
@useResult
$Res call({
 String open, String close
});




}
/// @nodoc
class _$PeriodDtoCopyWithImpl<$Res>
    implements $PeriodDtoCopyWith<$Res> {
  _$PeriodDtoCopyWithImpl(this._self, this._then);

  final PeriodDto _self;
  final $Res Function(PeriodDto) _then;

/// Create a copy of PeriodDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? open = null,Object? close = null,}) {
  return _then(PeriodDto(
open: null == open ? _self.open : open // ignore: cast_nullable_to_non_nullable
as String,close: null == close ? _self.close : close // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PeriodDto].
extension PeriodDtoPatterns on PeriodDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PeriodDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PeriodDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PeriodDto value)  $default,){
final _that = this;
switch (_that) {
case _PeriodDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PeriodDto value)?  $default,){
final _that = this;
switch (_that) {
case _PeriodDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String open,  String close)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PeriodDto() when $default != null:
return $default(_that.open,_that.close);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String open,  String close)  $default,) {final _that = this;
switch (_that) {
case _PeriodDto():
return $default(_that.open,_that.close);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String open,  String close)?  $default,) {final _that = this;
switch (_that) {
case _PeriodDto() when $default != null:
return $default(_that.open,_that.close);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PeriodDto implements PeriodDto {
  const _PeriodDto({required this.open, required this.close});
  factory _PeriodDto.fromJson(Map<String, dynamic> json) => _$PeriodDtoFromJson(json);

@override final  String open;
@override final  String close;

/// Create a copy of PeriodDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PeriodDtoCopyWith<_PeriodDto> get copyWith => __$PeriodDtoCopyWithImpl<_PeriodDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PeriodDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PeriodDto&&(identical(other.open, open) || other.open == open)&&(identical(other.close, close) || other.close == close));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,open,close);
}

@override
String toString() {
    return 'PeriodDto(open: $open, close: $close)';
}


}

/// @nodoc
abstract mixin class _$PeriodDtoCopyWith<$Res> implements $PeriodDtoCopyWith<$Res> {
  factory _$PeriodDtoCopyWith(_PeriodDto value, $Res Function(_PeriodDto) _then) = __$PeriodDtoCopyWithImpl;
@override @useResult
$Res call({
 String open, String close
});




}
/// @nodoc
class __$PeriodDtoCopyWithImpl<$Res>
    implements _$PeriodDtoCopyWith<$Res> {
  __$PeriodDtoCopyWithImpl(this._self, this._then);

  final _PeriodDto _self;
  final $Res Function(_PeriodDto) _then;

/// Create a copy of PeriodDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? open = null,Object? close = null,}) {
  return _then(_PeriodDto(
open: null == open ? _self.open : open // ignore: cast_nullable_to_non_nullable
as String,close: null == close ? _self.close : close // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$VisitDurationDto {

 int? get minutes; String get status; String? get source;
/// Create a copy of VisitDurationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VisitDurationDtoCopyWith<VisitDurationDto> get copyWith => _$VisitDurationDtoCopyWithImpl<VisitDurationDto>(this as VisitDurationDto, _$identity);

  /// Serializes this VisitDurationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VisitDurationDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VisitDurationDto&&(identical(other.minutes, _this.minutes) || other.minutes == _this.minutes)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.source, _this.source) || other.source == _this.source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VisitDurationDto;
  return Object.hash(runtimeType,_this.minutes,_this.status,_this.source);
}

@override
String toString() {
  final _this = this as VisitDurationDto;
  return 'VisitDurationDto(minutes: ${_this.minutes}, status: ${_this.status}, source: ${_this.source})';
}


}

/// @nodoc
abstract mixin class $VisitDurationDtoCopyWith<$Res>  {
  factory $VisitDurationDtoCopyWith(VisitDurationDto value, $Res Function(VisitDurationDto) _then) = _$VisitDurationDtoCopyWithImpl;
@useResult
$Res call({
 int? minutes, String status, String? source
});




}
/// @nodoc
class _$VisitDurationDtoCopyWithImpl<$Res>
    implements $VisitDurationDtoCopyWith<$Res> {
  _$VisitDurationDtoCopyWithImpl(this._self, this._then);

  final VisitDurationDto _self;
  final $Res Function(VisitDurationDto) _then;

/// Create a copy of VisitDurationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? minutes = freezed,Object? status = null,Object? source = freezed,}) {
  return _then(VisitDurationDto(
minutes: freezed == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [VisitDurationDto].
extension VisitDurationDtoPatterns on VisitDurationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VisitDurationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VisitDurationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VisitDurationDto value)  $default,){
final _that = this;
switch (_that) {
case _VisitDurationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VisitDurationDto value)?  $default,){
final _that = this;
switch (_that) {
case _VisitDurationDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? minutes,  String status,  String? source)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VisitDurationDto() when $default != null:
return $default(_that.minutes,_that.status,_that.source);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? minutes,  String status,  String? source)  $default,) {final _that = this;
switch (_that) {
case _VisitDurationDto():
return $default(_that.minutes,_that.status,_that.source);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? minutes,  String status,  String? source)?  $default,) {final _that = this;
switch (_that) {
case _VisitDurationDto() when $default != null:
return $default(_that.minutes,_that.status,_that.source);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VisitDurationDto implements VisitDurationDto {
  const _VisitDurationDto({this.minutes, required this.status, this.source});
  factory _VisitDurationDto.fromJson(Map<String, dynamic> json) => _$VisitDurationDtoFromJson(json);

@override final  int? minutes;
@override final  String status;
@override final  String? source;

/// Create a copy of VisitDurationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VisitDurationDtoCopyWith<_VisitDurationDto> get copyWith => __$VisitDurationDtoCopyWithImpl<_VisitDurationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VisitDurationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VisitDurationDto&&(identical(other.minutes, minutes) || other.minutes == minutes)&&(identical(other.status, status) || other.status == status)&&(identical(other.source, source) || other.source == source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,minutes,status,source);
}

@override
String toString() {
    return 'VisitDurationDto(minutes: $minutes, status: $status, source: $source)';
}


}

/// @nodoc
abstract mixin class _$VisitDurationDtoCopyWith<$Res> implements $VisitDurationDtoCopyWith<$Res> {
  factory _$VisitDurationDtoCopyWith(_VisitDurationDto value, $Res Function(_VisitDurationDto) _then) = __$VisitDurationDtoCopyWithImpl;
@override @useResult
$Res call({
 int? minutes, String status, String? source
});




}
/// @nodoc
class __$VisitDurationDtoCopyWithImpl<$Res>
    implements _$VisitDurationDtoCopyWith<$Res> {
  __$VisitDurationDtoCopyWithImpl(this._self, this._then);

  final _VisitDurationDto _self;
  final $Res Function(_VisitDurationDto) _then;

/// Create a copy of VisitDurationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? minutes = freezed,Object? status = null,Object? source = freezed,}) {
  return _then(_VisitDurationDto(
minutes: freezed == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PriceDto {

 int? get amountVnd; String get status; String get unit; String? get updatedAt;
/// Create a copy of PriceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PriceDtoCopyWith<PriceDto> get copyWith => _$PriceDtoCopyWithImpl<PriceDto>(this as PriceDto, _$identity);

  /// Serializes this PriceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PriceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PriceDto&&(identical(other.amountVnd, _this.amountVnd) || other.amountVnd == _this.amountVnd)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PriceDto;
  return Object.hash(runtimeType,_this.amountVnd,_this.status,_this.unit,_this.updatedAt);
}

@override
String toString() {
  final _this = this as PriceDto;
  return 'PriceDto(amountVnd: ${_this.amountVnd}, status: ${_this.status}, unit: ${_this.unit}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $PriceDtoCopyWith<$Res>  {
  factory $PriceDtoCopyWith(PriceDto value, $Res Function(PriceDto) _then) = _$PriceDtoCopyWithImpl;
@useResult
$Res call({
 int? amountVnd, String status, String unit, String? updatedAt
});




}
/// @nodoc
class _$PriceDtoCopyWithImpl<$Res>
    implements $PriceDtoCopyWith<$Res> {
  _$PriceDtoCopyWithImpl(this._self, this._then);

  final PriceDto _self;
  final $Res Function(PriceDto) _then;

/// Create a copy of PriceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? amountVnd = freezed,Object? status = null,Object? unit = null,Object? updatedAt = freezed,}) {
  return _then(PriceDto(
amountVnd: freezed == amountVnd ? _self.amountVnd : amountVnd // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PriceDto].
extension PriceDtoPatterns on PriceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PriceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PriceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PriceDto value)  $default,){
final _that = this;
switch (_that) {
case _PriceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PriceDto value)?  $default,){
final _that = this;
switch (_that) {
case _PriceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? amountVnd,  String status,  String unit,  String? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PriceDto() when $default != null:
return $default(_that.amountVnd,_that.status,_that.unit,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? amountVnd,  String status,  String unit,  String? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _PriceDto():
return $default(_that.amountVnd,_that.status,_that.unit,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? amountVnd,  String status,  String unit,  String? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _PriceDto() when $default != null:
return $default(_that.amountVnd,_that.status,_that.unit,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PriceDto implements PriceDto {
  const _PriceDto({this.amountVnd, required this.status, required this.unit, this.updatedAt});
  factory _PriceDto.fromJson(Map<String, dynamic> json) => _$PriceDtoFromJson(json);

@override final  int? amountVnd;
@override final  String status;
@override final  String unit;
@override final  String? updatedAt;

/// Create a copy of PriceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PriceDtoCopyWith<_PriceDto> get copyWith => __$PriceDtoCopyWithImpl<_PriceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PriceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PriceDto&&(identical(other.amountVnd, amountVnd) || other.amountVnd == amountVnd)&&(identical(other.status, status) || other.status == status)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,amountVnd,status,unit,updatedAt);
}

@override
String toString() {
    return 'PriceDto(amountVnd: $amountVnd, status: $status, unit: $unit, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$PriceDtoCopyWith<$Res> implements $PriceDtoCopyWith<$Res> {
  factory _$PriceDtoCopyWith(_PriceDto value, $Res Function(_PriceDto) _then) = __$PriceDtoCopyWithImpl;
@override @useResult
$Res call({
 int? amountVnd, String status, String unit, String? updatedAt
});




}
/// @nodoc
class __$PriceDtoCopyWithImpl<$Res>
    implements _$PriceDtoCopyWith<$Res> {
  __$PriceDtoCopyWithImpl(this._self, this._then);

  final _PriceDto _self;
  final $Res Function(_PriceDto) _then;

/// Create a copy of PriceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? amountVnd = freezed,Object? status = null,Object? unit = null,Object? updatedAt = freezed,}) {
  return _then(_PriceDto(
amountVnd: freezed == amountVnd ? _self.amountVnd : amountVnd // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$IntroductionDto {

 String get text; String? get sourceUrl;
/// Create a copy of IntroductionDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IntroductionDtoCopyWith<IntroductionDto> get copyWith => _$IntroductionDtoCopyWithImpl<IntroductionDto>(this as IntroductionDto, _$identity);

  /// Serializes this IntroductionDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as IntroductionDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IntroductionDto&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.sourceUrl, _this.sourceUrl) || other.sourceUrl == _this.sourceUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as IntroductionDto;
  return Object.hash(runtimeType,_this.text,_this.sourceUrl);
}

@override
String toString() {
  final _this = this as IntroductionDto;
  return 'IntroductionDto(text: ${_this.text}, sourceUrl: ${_this.sourceUrl})';
}


}

/// @nodoc
abstract mixin class $IntroductionDtoCopyWith<$Res>  {
  factory $IntroductionDtoCopyWith(IntroductionDto value, $Res Function(IntroductionDto) _then) = _$IntroductionDtoCopyWithImpl;
@useResult
$Res call({
 String text, String? sourceUrl
});




}
/// @nodoc
class _$IntroductionDtoCopyWithImpl<$Res>
    implements $IntroductionDtoCopyWith<$Res> {
  _$IntroductionDtoCopyWithImpl(this._self, this._then);

  final IntroductionDto _self;
  final $Res Function(IntroductionDto) _then;

/// Create a copy of IntroductionDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? sourceUrl = freezed,}) {
  return _then(IntroductionDto(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,sourceUrl: freezed == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [IntroductionDto].
extension IntroductionDtoPatterns on IntroductionDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IntroductionDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IntroductionDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IntroductionDto value)  $default,){
final _that = this;
switch (_that) {
case _IntroductionDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IntroductionDto value)?  $default,){
final _that = this;
switch (_that) {
case _IntroductionDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String text,  String? sourceUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IntroductionDto() when $default != null:
return $default(_that.text,_that.sourceUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String text,  String? sourceUrl)  $default,) {final _that = this;
switch (_that) {
case _IntroductionDto():
return $default(_that.text,_that.sourceUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String text,  String? sourceUrl)?  $default,) {final _that = this;
switch (_that) {
case _IntroductionDto() when $default != null:
return $default(_that.text,_that.sourceUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _IntroductionDto implements IntroductionDto {
  const _IntroductionDto({required this.text, this.sourceUrl});
  factory _IntroductionDto.fromJson(Map<String, dynamic> json) => _$IntroductionDtoFromJson(json);

@override final  String text;
@override final  String? sourceUrl;

/// Create a copy of IntroductionDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IntroductionDtoCopyWith<_IntroductionDto> get copyWith => __$IntroductionDtoCopyWithImpl<_IntroductionDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$IntroductionDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IntroductionDto&&(identical(other.text, text) || other.text == text)&&(identical(other.sourceUrl, sourceUrl) || other.sourceUrl == sourceUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,text,sourceUrl);
}

@override
String toString() {
    return 'IntroductionDto(text: $text, sourceUrl: $sourceUrl)';
}


}

/// @nodoc
abstract mixin class _$IntroductionDtoCopyWith<$Res> implements $IntroductionDtoCopyWith<$Res> {
  factory _$IntroductionDtoCopyWith(_IntroductionDto value, $Res Function(_IntroductionDto) _then) = __$IntroductionDtoCopyWithImpl;
@override @useResult
$Res call({
 String text, String? sourceUrl
});




}
/// @nodoc
class __$IntroductionDtoCopyWithImpl<$Res>
    implements _$IntroductionDtoCopyWith<$Res> {
  __$IntroductionDtoCopyWithImpl(this._self, this._then);

  final _IntroductionDto _self;
  final $Res Function(_IntroductionDto) _then;

/// Create a copy of IntroductionDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? sourceUrl = freezed,}) {
  return _then(_IntroductionDto(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,sourceUrl: freezed == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PlaceDetailDto {

 PlaceDto get place; IntroductionDto? get introduction; String? get phone;@JsonKey(fromJson: _photoList) List<PhotoDto> get photos;
/// Create a copy of PlaceDetailDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceDetailDtoCopyWith<PlaceDetailDto> get copyWith => _$PlaceDetailDtoCopyWithImpl<PlaceDetailDto>(this as PlaceDetailDto, _$identity);

  /// Serializes this PlaceDetailDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlaceDetailDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceDetailDto&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.introduction, _this.introduction) || other.introduction == _this.introduction)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&const DeepCollectionEquality().equals(other.photos, _this.photos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlaceDetailDto;
  return Object.hash(runtimeType,_this.place,_this.introduction,_this.phone,const DeepCollectionEquality().hash(_this.photos));
}

@override
String toString() {
  final _this = this as PlaceDetailDto;
  return 'PlaceDetailDto(place: ${_this.place}, introduction: ${_this.introduction}, phone: ${_this.phone}, photos: ${_this.photos})';
}


}

/// @nodoc
abstract mixin class $PlaceDetailDtoCopyWith<$Res>  {
  factory $PlaceDetailDtoCopyWith(PlaceDetailDto value, $Res Function(PlaceDetailDto) _then) = _$PlaceDetailDtoCopyWithImpl;
@useResult
$Res call({
 PlaceDto place, IntroductionDto? introduction, String? phone,@JsonKey(fromJson: _photoList) List<PhotoDto> photos
});


$PlaceDtoCopyWith<$Res> get place;$IntroductionDtoCopyWith<$Res>? get introduction;

}
/// @nodoc
class _$PlaceDetailDtoCopyWithImpl<$Res>
    implements $PlaceDetailDtoCopyWith<$Res> {
  _$PlaceDetailDtoCopyWithImpl(this._self, this._then);

  final PlaceDetailDto _self;
  final $Res Function(PlaceDetailDto) _then;

/// Create a copy of PlaceDetailDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? place = null,Object? introduction = freezed,Object? phone = freezed,Object? photos = null,}) {
  return _then(PlaceDetailDto(
place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as PlaceDto,introduction: freezed == introduction ? _self.introduction : introduction // ignore: cast_nullable_to_non_nullable
as IntroductionDto?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<PhotoDto>,
  ));
}
/// Create a copy of PlaceDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceDtoCopyWith<$Res> get place {
  
  return $PlaceDtoCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of PlaceDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IntroductionDtoCopyWith<$Res>? get introduction {
    if (_self.introduction == null) {
    return null;
  }

  return $IntroductionDtoCopyWith<$Res>(_self.introduction!, (value) {
    return _then(_self.copyWith(introduction: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlaceDetailDto].
extension PlaceDetailDtoPatterns on PlaceDetailDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaceDetailDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaceDetailDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaceDetailDto value)  $default,){
final _that = this;
switch (_that) {
case _PlaceDetailDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaceDetailDto value)?  $default,){
final _that = this;
switch (_that) {
case _PlaceDetailDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PlaceDto place,  IntroductionDto? introduction,  String? phone, @JsonKey(fromJson: _photoList)  List<PhotoDto> photos)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaceDetailDto() when $default != null:
return $default(_that.place,_that.introduction,_that.phone,_that.photos);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PlaceDto place,  IntroductionDto? introduction,  String? phone, @JsonKey(fromJson: _photoList)  List<PhotoDto> photos)  $default,) {final _that = this;
switch (_that) {
case _PlaceDetailDto():
return $default(_that.place,_that.introduction,_that.phone,_that.photos);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PlaceDto place,  IntroductionDto? introduction,  String? phone, @JsonKey(fromJson: _photoList)  List<PhotoDto> photos)?  $default,) {final _that = this;
switch (_that) {
case _PlaceDetailDto() when $default != null:
return $default(_that.place,_that.introduction,_that.phone,_that.photos);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlaceDetailDto implements PlaceDetailDto {
  const _PlaceDetailDto({required this.place, this.introduction, this.phone, @JsonKey(fromJson: _photoList)  List<PhotoDto> photos = const <PhotoDto>[]}): _photos = photos;
  factory _PlaceDetailDto.fromJson(Map<String, dynamic> json) => _$PlaceDetailDtoFromJson(json);

@override final  PlaceDto place;
@override final  IntroductionDto? introduction;
@override final  String? phone;
 final  List<PhotoDto> _photos;
@override@JsonKey(fromJson: _photoList) List<PhotoDto> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}


/// Create a copy of PlaceDetailDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceDetailDtoCopyWith<_PlaceDetailDto> get copyWith => __$PlaceDetailDtoCopyWithImpl<_PlaceDetailDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlaceDetailDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceDetailDto&&(identical(other.place, place) || other.place == place)&&(identical(other.introduction, introduction) || other.introduction == introduction)&&(identical(other.phone, phone) || other.phone == phone)&&const DeepCollectionEquality().equals(other.photos, _photos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,place,introduction,phone,const DeepCollectionEquality().hash(_photos));
}

@override
String toString() {
    return 'PlaceDetailDto(place: $place, introduction: $introduction, phone: $phone, photos: $photos)';
}


}

/// @nodoc
abstract mixin class _$PlaceDetailDtoCopyWith<$Res> implements $PlaceDetailDtoCopyWith<$Res> {
  factory _$PlaceDetailDtoCopyWith(_PlaceDetailDto value, $Res Function(_PlaceDetailDto) _then) = __$PlaceDetailDtoCopyWithImpl;
@override @useResult
$Res call({
 PlaceDto place, IntroductionDto? introduction, String? phone,@JsonKey(fromJson: _photoList) List<PhotoDto> photos
});


@override $PlaceDtoCopyWith<$Res> get place;@override $IntroductionDtoCopyWith<$Res>? get introduction;

}
/// @nodoc
class __$PlaceDetailDtoCopyWithImpl<$Res>
    implements _$PlaceDetailDtoCopyWith<$Res> {
  __$PlaceDetailDtoCopyWithImpl(this._self, this._then);

  final _PlaceDetailDto _self;
  final $Res Function(_PlaceDetailDto) _then;

/// Create a copy of PlaceDetailDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? place = null,Object? introduction = freezed,Object? phone = freezed,Object? photos = null,}) {
  return _then(_PlaceDetailDto(
place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as PlaceDto,introduction: freezed == introduction ? _self.introduction : introduction // ignore: cast_nullable_to_non_nullable
as IntroductionDto?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<PhotoDto>,
  ));
}

/// Create a copy of PlaceDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceDtoCopyWith<$Res> get place {
  
  return $PlaceDtoCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of PlaceDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IntroductionDtoCopyWith<$Res>? get introduction {
    if (_self.introduction == null) {
    return null;
  }

  return $IntroductionDtoCopyWith<$Res>(_self.introduction!, (value) {
    return _then(_self.copyWith(introduction: value));
  });
}
}


/// @nodoc
mixin _$NearbyPlaceDto {

 PlaceDto get place; int get distanceMeters;
/// Create a copy of NearbyPlaceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NearbyPlaceDtoCopyWith<NearbyPlaceDto> get copyWith => _$NearbyPlaceDtoCopyWithImpl<NearbyPlaceDto>(this as NearbyPlaceDto, _$identity);

  /// Serializes this NearbyPlaceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NearbyPlaceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyPlaceDto&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.distanceMeters, _this.distanceMeters) || other.distanceMeters == _this.distanceMeters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NearbyPlaceDto;
  return Object.hash(runtimeType,_this.place,_this.distanceMeters);
}

@override
String toString() {
  final _this = this as NearbyPlaceDto;
  return 'NearbyPlaceDto(place: ${_this.place}, distanceMeters: ${_this.distanceMeters})';
}


}

/// @nodoc
abstract mixin class $NearbyPlaceDtoCopyWith<$Res>  {
  factory $NearbyPlaceDtoCopyWith(NearbyPlaceDto value, $Res Function(NearbyPlaceDto) _then) = _$NearbyPlaceDtoCopyWithImpl;
@useResult
$Res call({
 PlaceDto place, int distanceMeters
});


$PlaceDtoCopyWith<$Res> get place;

}
/// @nodoc
class _$NearbyPlaceDtoCopyWithImpl<$Res>
    implements $NearbyPlaceDtoCopyWith<$Res> {
  _$NearbyPlaceDtoCopyWithImpl(this._self, this._then);

  final NearbyPlaceDto _self;
  final $Res Function(NearbyPlaceDto) _then;

/// Create a copy of NearbyPlaceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? place = null,Object? distanceMeters = null,}) {
  return _then(NearbyPlaceDto(
place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as PlaceDto,distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of NearbyPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceDtoCopyWith<$Res> get place {
  
  return $PlaceDtoCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}


/// Adds pattern-matching-related methods to [NearbyPlaceDto].
extension NearbyPlaceDtoPatterns on NearbyPlaceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NearbyPlaceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NearbyPlaceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NearbyPlaceDto value)  $default,){
final _that = this;
switch (_that) {
case _NearbyPlaceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NearbyPlaceDto value)?  $default,){
final _that = this;
switch (_that) {
case _NearbyPlaceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PlaceDto place,  int distanceMeters)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NearbyPlaceDto() when $default != null:
return $default(_that.place,_that.distanceMeters);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PlaceDto place,  int distanceMeters)  $default,) {final _that = this;
switch (_that) {
case _NearbyPlaceDto():
return $default(_that.place,_that.distanceMeters);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PlaceDto place,  int distanceMeters)?  $default,) {final _that = this;
switch (_that) {
case _NearbyPlaceDto() when $default != null:
return $default(_that.place,_that.distanceMeters);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NearbyPlaceDto implements NearbyPlaceDto {
  const _NearbyPlaceDto({required this.place, required this.distanceMeters});
  factory _NearbyPlaceDto.fromJson(Map<String, dynamic> json) => _$NearbyPlaceDtoFromJson(json);

@override final  PlaceDto place;
@override final  int distanceMeters;

/// Create a copy of NearbyPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NearbyPlaceDtoCopyWith<_NearbyPlaceDto> get copyWith => __$NearbyPlaceDtoCopyWithImpl<_NearbyPlaceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NearbyPlaceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NearbyPlaceDto&&(identical(other.place, place) || other.place == place)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,place,distanceMeters);
}

@override
String toString() {
    return 'NearbyPlaceDto(place: $place, distanceMeters: $distanceMeters)';
}


}

/// @nodoc
abstract mixin class _$NearbyPlaceDtoCopyWith<$Res> implements $NearbyPlaceDtoCopyWith<$Res> {
  factory _$NearbyPlaceDtoCopyWith(_NearbyPlaceDto value, $Res Function(_NearbyPlaceDto) _then) = __$NearbyPlaceDtoCopyWithImpl;
@override @useResult
$Res call({
 PlaceDto place, int distanceMeters
});


@override $PlaceDtoCopyWith<$Res> get place;

}
/// @nodoc
class __$NearbyPlaceDtoCopyWithImpl<$Res>
    implements _$NearbyPlaceDtoCopyWith<$Res> {
  __$NearbyPlaceDtoCopyWithImpl(this._self, this._then);

  final _NearbyPlaceDto _self;
  final $Res Function(_NearbyPlaceDto) _then;

/// Create a copy of NearbyPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? place = null,Object? distanceMeters = null,}) {
  return _then(_NearbyPlaceDto(
place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as PlaceDto,distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of NearbyPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceDtoCopyWith<$Res> get place {
  
  return $PlaceDtoCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}

// dart format on
