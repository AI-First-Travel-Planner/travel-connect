// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tour_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TourSummaryDto {

 String get id; String get destinationId; String get name; String? get providerName;@JsonKey(fromJson: photoFromJson, includeToJson: false) DestinationPhoto? get coverImage; TourPriceDto get price; TourDurationDto get duration; bool get isSample;
/// Create a copy of TourSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TourSummaryDtoCopyWith<TourSummaryDto> get copyWith => _$TourSummaryDtoCopyWithImpl<TourSummaryDto>(this as TourSummaryDto, _$identity);

  /// Serializes this TourSummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TourSummaryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TourSummaryDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.destinationId, _this.destinationId) || other.destinationId == _this.destinationId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.providerName, _this.providerName) || other.providerName == _this.providerName)&&(identical(other.coverImage, _this.coverImage) || other.coverImage == _this.coverImage)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.isSample, _this.isSample) || other.isSample == _this.isSample));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TourSummaryDto;
  return Object.hash(runtimeType,_this.id,_this.destinationId,_this.name,_this.providerName,_this.coverImage,_this.price,_this.duration,_this.isSample);
}



}

/// @nodoc
abstract mixin class $TourSummaryDtoCopyWith<$Res>  {
  factory $TourSummaryDtoCopyWith(TourSummaryDto value, $Res Function(TourSummaryDto) _then) = _$TourSummaryDtoCopyWithImpl;
@useResult
$Res call({
 String id, String destinationId, String name, String? providerName,@JsonKey(fromJson: photoFromJson, includeToJson: false) DestinationPhoto? coverImage, TourPriceDto price, TourDurationDto duration, bool isSample
});


$TourPriceDtoCopyWith<$Res> get price;$TourDurationDtoCopyWith<$Res> get duration;

}
/// @nodoc
class _$TourSummaryDtoCopyWithImpl<$Res>
    implements $TourSummaryDtoCopyWith<$Res> {
  _$TourSummaryDtoCopyWithImpl(this._self, this._then);

  final TourSummaryDto _self;
  final $Res Function(TourSummaryDto) _then;

/// Create a copy of TourSummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? destinationId = null,Object? name = null,Object? providerName = freezed,Object? coverImage = freezed,Object? price = null,Object? duration = null,Object? isSample = null,}) {
  return _then(TourSummaryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,destinationId: null == destinationId ? _self.destinationId : destinationId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,providerName: freezed == providerName ? _self.providerName : providerName // ignore: cast_nullable_to_non_nullable
as String?,coverImage: freezed == coverImage ? _self.coverImage : coverImage // ignore: cast_nullable_to_non_nullable
as DestinationPhoto?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as TourPriceDto,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as TourDurationDto,isSample: null == isSample ? _self.isSample : isSample // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of TourSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TourPriceDtoCopyWith<$Res> get price {
  
  return $TourPriceDtoCopyWith<$Res>(_self.price, (value) {
    return _then(_self.copyWith(price: value));
  });
}/// Create a copy of TourSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TourDurationDtoCopyWith<$Res> get duration {
  
  return $TourDurationDtoCopyWith<$Res>(_self.duration, (value) {
    return _then(_self.copyWith(duration: value));
  });
}
}


/// Adds pattern-matching-related methods to [TourSummaryDto].
extension TourSummaryDtoPatterns on TourSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TourSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TourSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TourSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _TourSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TourSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _TourSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String destinationId,  String name,  String? providerName, @JsonKey(fromJson: photoFromJson, includeToJson: false)  DestinationPhoto? coverImage,  TourPriceDto price,  TourDurationDto duration,  bool isSample)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TourSummaryDto() when $default != null:
return $default(_that.id,_that.destinationId,_that.name,_that.providerName,_that.coverImage,_that.price,_that.duration,_that.isSample);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String destinationId,  String name,  String? providerName, @JsonKey(fromJson: photoFromJson, includeToJson: false)  DestinationPhoto? coverImage,  TourPriceDto price,  TourDurationDto duration,  bool isSample)  $default,) {final _that = this;
switch (_that) {
case _TourSummaryDto():
return $default(_that.id,_that.destinationId,_that.name,_that.providerName,_that.coverImage,_that.price,_that.duration,_that.isSample);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String destinationId,  String name,  String? providerName, @JsonKey(fromJson: photoFromJson, includeToJson: false)  DestinationPhoto? coverImage,  TourPriceDto price,  TourDurationDto duration,  bool isSample)?  $default,) {final _that = this;
switch (_that) {
case _TourSummaryDto() when $default != null:
return $default(_that.id,_that.destinationId,_that.name,_that.providerName,_that.coverImage,_that.price,_that.duration,_that.isSample);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TourSummaryDto implements TourSummaryDto {
  const _TourSummaryDto({required this.id, required this.destinationId, required this.name, this.providerName, @JsonKey(fromJson: photoFromJson, includeToJson: false) this.coverImage, required this.price, required this.duration, required this.isSample});
  factory _TourSummaryDto.fromJson(Map<String, dynamic> json) => _$TourSummaryDtoFromJson(json);

@override final  String id;
@override final  String destinationId;
@override final  String name;
@override final  String? providerName;
@override@JsonKey(fromJson: photoFromJson, includeToJson: false) final  DestinationPhoto? coverImage;
@override final  TourPriceDto price;
@override final  TourDurationDto duration;
@override final  bool isSample;

/// Create a copy of TourSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TourSummaryDtoCopyWith<_TourSummaryDto> get copyWith => __$TourSummaryDtoCopyWithImpl<_TourSummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TourSummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TourSummaryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.destinationId, destinationId) || other.destinationId == destinationId)&&(identical(other.name, name) || other.name == name)&&(identical(other.providerName, providerName) || other.providerName == providerName)&&(identical(other.coverImage, coverImage) || other.coverImage == coverImage)&&(identical(other.price, price) || other.price == price)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.isSample, isSample) || other.isSample == isSample));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,destinationId,name,providerName,coverImage,price,duration,isSample);
}



}

/// @nodoc
abstract mixin class _$TourSummaryDtoCopyWith<$Res> implements $TourSummaryDtoCopyWith<$Res> {
  factory _$TourSummaryDtoCopyWith(_TourSummaryDto value, $Res Function(_TourSummaryDto) _then) = __$TourSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String destinationId, String name, String? providerName,@JsonKey(fromJson: photoFromJson, includeToJson: false) DestinationPhoto? coverImage, TourPriceDto price, TourDurationDto duration, bool isSample
});


@override $TourPriceDtoCopyWith<$Res> get price;@override $TourDurationDtoCopyWith<$Res> get duration;

}
/// @nodoc
class __$TourSummaryDtoCopyWithImpl<$Res>
    implements _$TourSummaryDtoCopyWith<$Res> {
  __$TourSummaryDtoCopyWithImpl(this._self, this._then);

  final _TourSummaryDto _self;
  final $Res Function(_TourSummaryDto) _then;

/// Create a copy of TourSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? destinationId = null,Object? name = null,Object? providerName = freezed,Object? coverImage = freezed,Object? price = null,Object? duration = null,Object? isSample = null,}) {
  return _then(_TourSummaryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,destinationId: null == destinationId ? _self.destinationId : destinationId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,providerName: freezed == providerName ? _self.providerName : providerName // ignore: cast_nullable_to_non_nullable
as String?,coverImage: freezed == coverImage ? _self.coverImage : coverImage // ignore: cast_nullable_to_non_nullable
as DestinationPhoto?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as TourPriceDto,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as TourDurationDto,isSample: null == isSample ? _self.isSample : isSample // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of TourSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TourPriceDtoCopyWith<$Res> get price {
  
  return $TourPriceDtoCopyWith<$Res>(_self.price, (value) {
    return _then(_self.copyWith(price: value));
  });
}/// Create a copy of TourSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TourDurationDtoCopyWith<$Res> get duration {
  
  return $TourDurationDtoCopyWith<$Res>(_self.duration, (value) {
    return _then(_self.copyWith(duration: value));
  });
}
}


/// @nodoc
mixin _$TourDto {

 String get id; String get destinationId; String get name; String? get providerName; String? get providerUrl;@JsonKey(fromJson: _photosFromJson, includeToJson: false) List<DestinationPhoto> get images; TourPriceDto get price; TourDurationDto get duration; List<String> get includes; List<String> get excludes; bool get isSample;
/// Create a copy of TourDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TourDtoCopyWith<TourDto> get copyWith => _$TourDtoCopyWithImpl<TourDto>(this as TourDto, _$identity);

  /// Serializes this TourDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TourDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TourDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.destinationId, _this.destinationId) || other.destinationId == _this.destinationId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.providerName, _this.providerName) || other.providerName == _this.providerName)&&(identical(other.providerUrl, _this.providerUrl) || other.providerUrl == _this.providerUrl)&&const DeepCollectionEquality().equals(other.images, _this.images)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&const DeepCollectionEquality().equals(other.includes, _this.includes)&&const DeepCollectionEquality().equals(other.excludes, _this.excludes)&&(identical(other.isSample, _this.isSample) || other.isSample == _this.isSample));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TourDto;
  return Object.hash(runtimeType,_this.id,_this.destinationId,_this.name,_this.providerName,_this.providerUrl,const DeepCollectionEquality().hash(_this.images),_this.price,_this.duration,const DeepCollectionEquality().hash(_this.includes),const DeepCollectionEquality().hash(_this.excludes),_this.isSample);
}



}

/// @nodoc
abstract mixin class $TourDtoCopyWith<$Res>  {
  factory $TourDtoCopyWith(TourDto value, $Res Function(TourDto) _then) = _$TourDtoCopyWithImpl;
@useResult
$Res call({
 String id, String destinationId, String name, String? providerName, String? providerUrl,@JsonKey(fromJson: _photosFromJson, includeToJson: false) List<DestinationPhoto> images, TourPriceDto price, TourDurationDto duration, List<String> includes, List<String> excludes, bool isSample
});


$TourPriceDtoCopyWith<$Res> get price;$TourDurationDtoCopyWith<$Res> get duration;

}
/// @nodoc
class _$TourDtoCopyWithImpl<$Res>
    implements $TourDtoCopyWith<$Res> {
  _$TourDtoCopyWithImpl(this._self, this._then);

  final TourDto _self;
  final $Res Function(TourDto) _then;

/// Create a copy of TourDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? destinationId = null,Object? name = null,Object? providerName = freezed,Object? providerUrl = freezed,Object? images = null,Object? price = null,Object? duration = null,Object? includes = null,Object? excludes = null,Object? isSample = null,}) {
  return _then(TourDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,destinationId: null == destinationId ? _self.destinationId : destinationId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,providerName: freezed == providerName ? _self.providerName : providerName // ignore: cast_nullable_to_non_nullable
as String?,providerUrl: freezed == providerUrl ? _self.providerUrl : providerUrl // ignore: cast_nullable_to_non_nullable
as String?,images: null == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as List<DestinationPhoto>,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as TourPriceDto,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as TourDurationDto,includes: null == includes ? _self.includes : includes // ignore: cast_nullable_to_non_nullable
as List<String>,excludes: null == excludes ? _self.excludes : excludes // ignore: cast_nullable_to_non_nullable
as List<String>,isSample: null == isSample ? _self.isSample : isSample // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of TourDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TourPriceDtoCopyWith<$Res> get price {
  
  return $TourPriceDtoCopyWith<$Res>(_self.price, (value) {
    return _then(_self.copyWith(price: value));
  });
}/// Create a copy of TourDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TourDurationDtoCopyWith<$Res> get duration {
  
  return $TourDurationDtoCopyWith<$Res>(_self.duration, (value) {
    return _then(_self.copyWith(duration: value));
  });
}
}


/// Adds pattern-matching-related methods to [TourDto].
extension TourDtoPatterns on TourDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TourDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TourDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TourDto value)  $default,){
final _that = this;
switch (_that) {
case _TourDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TourDto value)?  $default,){
final _that = this;
switch (_that) {
case _TourDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String destinationId,  String name,  String? providerName,  String? providerUrl, @JsonKey(fromJson: _photosFromJson, includeToJson: false)  List<DestinationPhoto> images,  TourPriceDto price,  TourDurationDto duration,  List<String> includes,  List<String> excludes,  bool isSample)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TourDto() when $default != null:
return $default(_that.id,_that.destinationId,_that.name,_that.providerName,_that.providerUrl,_that.images,_that.price,_that.duration,_that.includes,_that.excludes,_that.isSample);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String destinationId,  String name,  String? providerName,  String? providerUrl, @JsonKey(fromJson: _photosFromJson, includeToJson: false)  List<DestinationPhoto> images,  TourPriceDto price,  TourDurationDto duration,  List<String> includes,  List<String> excludes,  bool isSample)  $default,) {final _that = this;
switch (_that) {
case _TourDto():
return $default(_that.id,_that.destinationId,_that.name,_that.providerName,_that.providerUrl,_that.images,_that.price,_that.duration,_that.includes,_that.excludes,_that.isSample);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String destinationId,  String name,  String? providerName,  String? providerUrl, @JsonKey(fromJson: _photosFromJson, includeToJson: false)  List<DestinationPhoto> images,  TourPriceDto price,  TourDurationDto duration,  List<String> includes,  List<String> excludes,  bool isSample)?  $default,) {final _that = this;
switch (_that) {
case _TourDto() when $default != null:
return $default(_that.id,_that.destinationId,_that.name,_that.providerName,_that.providerUrl,_that.images,_that.price,_that.duration,_that.includes,_that.excludes,_that.isSample);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TourDto implements TourDto {
  const _TourDto({required this.id, required this.destinationId, required this.name, this.providerName, this.providerUrl, @JsonKey(fromJson: _photosFromJson, includeToJson: false) required  List<DestinationPhoto> images, required this.price, required this.duration, required  List<String> includes, required  List<String> excludes, required this.isSample}): _images = images,_includes = includes,_excludes = excludes;
  factory _TourDto.fromJson(Map<String, dynamic> json) => _$TourDtoFromJson(json);

@override final  String id;
@override final  String destinationId;
@override final  String name;
@override final  String? providerName;
@override final  String? providerUrl;
 final  List<DestinationPhoto> _images;
@override@JsonKey(fromJson: _photosFromJson, includeToJson: false) List<DestinationPhoto> get images {
  if (_images is EqualUnmodifiableListView) return _images;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_images);
}

@override final  TourPriceDto price;
@override final  TourDurationDto duration;
 final  List<String> _includes;
@override List<String> get includes {
  if (_includes is EqualUnmodifiableListView) return _includes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_includes);
}

 final  List<String> _excludes;
@override List<String> get excludes {
  if (_excludes is EqualUnmodifiableListView) return _excludes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_excludes);
}

@override final  bool isSample;

/// Create a copy of TourDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TourDtoCopyWith<_TourDto> get copyWith => __$TourDtoCopyWithImpl<_TourDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TourDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TourDto&&(identical(other.id, id) || other.id == id)&&(identical(other.destinationId, destinationId) || other.destinationId == destinationId)&&(identical(other.name, name) || other.name == name)&&(identical(other.providerName, providerName) || other.providerName == providerName)&&(identical(other.providerUrl, providerUrl) || other.providerUrl == providerUrl)&&const DeepCollectionEquality().equals(other.images, _images)&&(identical(other.price, price) || other.price == price)&&(identical(other.duration, duration) || other.duration == duration)&&const DeepCollectionEquality().equals(other.includes, _includes)&&const DeepCollectionEquality().equals(other.excludes, _excludes)&&(identical(other.isSample, isSample) || other.isSample == isSample));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,destinationId,name,providerName,providerUrl,const DeepCollectionEquality().hash(_images),price,duration,const DeepCollectionEquality().hash(_includes),const DeepCollectionEquality().hash(_excludes),isSample);
}



}

/// @nodoc
abstract mixin class _$TourDtoCopyWith<$Res> implements $TourDtoCopyWith<$Res> {
  factory _$TourDtoCopyWith(_TourDto value, $Res Function(_TourDto) _then) = __$TourDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String destinationId, String name, String? providerName, String? providerUrl,@JsonKey(fromJson: _photosFromJson, includeToJson: false) List<DestinationPhoto> images, TourPriceDto price, TourDurationDto duration, List<String> includes, List<String> excludes, bool isSample
});


@override $TourPriceDtoCopyWith<$Res> get price;@override $TourDurationDtoCopyWith<$Res> get duration;

}
/// @nodoc
class __$TourDtoCopyWithImpl<$Res>
    implements _$TourDtoCopyWith<$Res> {
  __$TourDtoCopyWithImpl(this._self, this._then);

  final _TourDto _self;
  final $Res Function(_TourDto) _then;

/// Create a copy of TourDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? destinationId = null,Object? name = null,Object? providerName = freezed,Object? providerUrl = freezed,Object? images = null,Object? price = null,Object? duration = null,Object? includes = null,Object? excludes = null,Object? isSample = null,}) {
  return _then(_TourDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,destinationId: null == destinationId ? _self.destinationId : destinationId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,providerName: freezed == providerName ? _self.providerName : providerName // ignore: cast_nullable_to_non_nullable
as String?,providerUrl: freezed == providerUrl ? _self.providerUrl : providerUrl // ignore: cast_nullable_to_non_nullable
as String?,images: null == images ? _self._images : images // ignore: cast_nullable_to_non_nullable
as List<DestinationPhoto>,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as TourPriceDto,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as TourDurationDto,includes: null == includes ? _self._includes : includes // ignore: cast_nullable_to_non_nullable
as List<String>,excludes: null == excludes ? _self._excludes : excludes // ignore: cast_nullable_to_non_nullable
as List<String>,isSample: null == isSample ? _self.isSample : isSample // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of TourDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TourPriceDtoCopyWith<$Res> get price {
  
  return $TourPriceDtoCopyWith<$Res>(_self.price, (value) {
    return _then(_self.copyWith(price: value));
  });
}/// Create a copy of TourDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TourDurationDtoCopyWith<$Res> get duration {
  
  return $TourDurationDtoCopyWith<$Res>(_self.duration, (value) {
    return _then(_self.copyWith(duration: value));
  });
}
}


/// @nodoc
mixin _$TourPriceDto {

 int? get amountVnd; String get status;
/// Create a copy of TourPriceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TourPriceDtoCopyWith<TourPriceDto> get copyWith => _$TourPriceDtoCopyWithImpl<TourPriceDto>(this as TourPriceDto, _$identity);

  /// Serializes this TourPriceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TourPriceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TourPriceDto&&(identical(other.amountVnd, _this.amountVnd) || other.amountVnd == _this.amountVnd)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TourPriceDto;
  return Object.hash(runtimeType,_this.amountVnd,_this.status);
}



}

/// @nodoc
abstract mixin class $TourPriceDtoCopyWith<$Res>  {
  factory $TourPriceDtoCopyWith(TourPriceDto value, $Res Function(TourPriceDto) _then) = _$TourPriceDtoCopyWithImpl;
@useResult
$Res call({
 int? amountVnd, String status
});




}
/// @nodoc
class _$TourPriceDtoCopyWithImpl<$Res>
    implements $TourPriceDtoCopyWith<$Res> {
  _$TourPriceDtoCopyWithImpl(this._self, this._then);

  final TourPriceDto _self;
  final $Res Function(TourPriceDto) _then;

/// Create a copy of TourPriceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? amountVnd = freezed,Object? status = null,}) {
  return _then(TourPriceDto(
amountVnd: freezed == amountVnd ? _self.amountVnd : amountVnd // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TourPriceDto].
extension TourPriceDtoPatterns on TourPriceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TourPriceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TourPriceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TourPriceDto value)  $default,){
final _that = this;
switch (_that) {
case _TourPriceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TourPriceDto value)?  $default,){
final _that = this;
switch (_that) {
case _TourPriceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? amountVnd,  String status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TourPriceDto() when $default != null:
return $default(_that.amountVnd,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? amountVnd,  String status)  $default,) {final _that = this;
switch (_that) {
case _TourPriceDto():
return $default(_that.amountVnd,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? amountVnd,  String status)?  $default,) {final _that = this;
switch (_that) {
case _TourPriceDto() when $default != null:
return $default(_that.amountVnd,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TourPriceDto implements TourPriceDto {
  const _TourPriceDto({this.amountVnd, required this.status});
  factory _TourPriceDto.fromJson(Map<String, dynamic> json) => _$TourPriceDtoFromJson(json);

@override final  int? amountVnd;
@override final  String status;

/// Create a copy of TourPriceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TourPriceDtoCopyWith<_TourPriceDto> get copyWith => __$TourPriceDtoCopyWithImpl<_TourPriceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TourPriceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TourPriceDto&&(identical(other.amountVnd, amountVnd) || other.amountVnd == amountVnd)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,amountVnd,status);
}



}

/// @nodoc
abstract mixin class _$TourPriceDtoCopyWith<$Res> implements $TourPriceDtoCopyWith<$Res> {
  factory _$TourPriceDtoCopyWith(_TourPriceDto value, $Res Function(_TourPriceDto) _then) = __$TourPriceDtoCopyWithImpl;
@override @useResult
$Res call({
 int? amountVnd, String status
});




}
/// @nodoc
class __$TourPriceDtoCopyWithImpl<$Res>
    implements _$TourPriceDtoCopyWith<$Res> {
  __$TourPriceDtoCopyWithImpl(this._self, this._then);

  final _TourPriceDto _self;
  final $Res Function(_TourPriceDto) _then;

/// Create a copy of TourPriceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? amountVnd = freezed,Object? status = null,}) {
  return _then(_TourPriceDto(
amountVnd: freezed == amountVnd ? _self.amountVnd : amountVnd // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TourDurationDto {

 int? get minutes; String get status;
/// Create a copy of TourDurationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TourDurationDtoCopyWith<TourDurationDto> get copyWith => _$TourDurationDtoCopyWithImpl<TourDurationDto>(this as TourDurationDto, _$identity);

  /// Serializes this TourDurationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TourDurationDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TourDurationDto&&(identical(other.minutes, _this.minutes) || other.minutes == _this.minutes)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TourDurationDto;
  return Object.hash(runtimeType,_this.minutes,_this.status);
}



}

/// @nodoc
abstract mixin class $TourDurationDtoCopyWith<$Res>  {
  factory $TourDurationDtoCopyWith(TourDurationDto value, $Res Function(TourDurationDto) _then) = _$TourDurationDtoCopyWithImpl;
@useResult
$Res call({
 int? minutes, String status
});




}
/// @nodoc
class _$TourDurationDtoCopyWithImpl<$Res>
    implements $TourDurationDtoCopyWith<$Res> {
  _$TourDurationDtoCopyWithImpl(this._self, this._then);

  final TourDurationDto _self;
  final $Res Function(TourDurationDto) _then;

/// Create a copy of TourDurationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? minutes = freezed,Object? status = null,}) {
  return _then(TourDurationDto(
minutes: freezed == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TourDurationDto].
extension TourDurationDtoPatterns on TourDurationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TourDurationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TourDurationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TourDurationDto value)  $default,){
final _that = this;
switch (_that) {
case _TourDurationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TourDurationDto value)?  $default,){
final _that = this;
switch (_that) {
case _TourDurationDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? minutes,  String status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TourDurationDto() when $default != null:
return $default(_that.minutes,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? minutes,  String status)  $default,) {final _that = this;
switch (_that) {
case _TourDurationDto():
return $default(_that.minutes,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? minutes,  String status)?  $default,) {final _that = this;
switch (_that) {
case _TourDurationDto() when $default != null:
return $default(_that.minutes,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TourDurationDto implements TourDurationDto {
  const _TourDurationDto({this.minutes, required this.status});
  factory _TourDurationDto.fromJson(Map<String, dynamic> json) => _$TourDurationDtoFromJson(json);

@override final  int? minutes;
@override final  String status;

/// Create a copy of TourDurationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TourDurationDtoCopyWith<_TourDurationDto> get copyWith => __$TourDurationDtoCopyWithImpl<_TourDurationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TourDurationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TourDurationDto&&(identical(other.minutes, minutes) || other.minutes == minutes)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,minutes,status);
}



}

/// @nodoc
abstract mixin class _$TourDurationDtoCopyWith<$Res> implements $TourDurationDtoCopyWith<$Res> {
  factory _$TourDurationDtoCopyWith(_TourDurationDto value, $Res Function(_TourDurationDto) _then) = __$TourDurationDtoCopyWithImpl;
@override @useResult
$Res call({
 int? minutes, String status
});




}
/// @nodoc
class __$TourDurationDtoCopyWithImpl<$Res>
    implements _$TourDurationDtoCopyWith<$Res> {
  __$TourDurationDtoCopyWithImpl(this._self, this._then);

  final _TourDurationDto _self;
  final $Res Function(_TourDurationDto) _then;

/// Create a copy of TourDurationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? minutes = freezed,Object? status = null,}) {
  return _then(_TourDurationDto(
minutes: freezed == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
