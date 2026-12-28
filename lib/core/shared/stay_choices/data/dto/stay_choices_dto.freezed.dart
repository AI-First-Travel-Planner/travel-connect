// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stay_choices_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LodgingOptionsDto {

 String? get destinationId; List<StayChoiceDto>? get choices;
/// Create a copy of LodgingOptionsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LodgingOptionsDtoCopyWith<LodgingOptionsDto> get copyWith => _$LodgingOptionsDtoCopyWithImpl<LodgingOptionsDto>(this as LodgingOptionsDto, _$identity);

  /// Serializes this LodgingOptionsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LodgingOptionsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LodgingOptionsDto&&(identical(other.destinationId, _this.destinationId) || other.destinationId == _this.destinationId)&&const DeepCollectionEquality().equals(other.choices, _this.choices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LodgingOptionsDto;
  return Object.hash(runtimeType,_this.destinationId,const DeepCollectionEquality().hash(_this.choices));
}

@override
String toString() {
  final _this = this as LodgingOptionsDto;
  return 'LodgingOptionsDto(destinationId: ${_this.destinationId}, choices: ${_this.choices})';
}


}

/// @nodoc
abstract mixin class $LodgingOptionsDtoCopyWith<$Res>  {
  factory $LodgingOptionsDtoCopyWith(LodgingOptionsDto value, $Res Function(LodgingOptionsDto) _then) = _$LodgingOptionsDtoCopyWithImpl;
@useResult
$Res call({
 String? destinationId, List<StayChoiceDto>? choices
});




}
/// @nodoc
class _$LodgingOptionsDtoCopyWithImpl<$Res>
    implements $LodgingOptionsDtoCopyWith<$Res> {
  _$LodgingOptionsDtoCopyWithImpl(this._self, this._then);

  final LodgingOptionsDto _self;
  final $Res Function(LodgingOptionsDto) _then;

/// Create a copy of LodgingOptionsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? destinationId = freezed,Object? choices = freezed,}) {
  return _then(LodgingOptionsDto(
destinationId: freezed == destinationId ? _self.destinationId : destinationId // ignore: cast_nullable_to_non_nullable
as String?,choices: freezed == choices ? _self.choices : choices // ignore: cast_nullable_to_non_nullable
as List<StayChoiceDto>?,
  ));
}

}


/// Adds pattern-matching-related methods to [LodgingOptionsDto].
extension LodgingOptionsDtoPatterns on LodgingOptionsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LodgingOptionsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LodgingOptionsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LodgingOptionsDto value)  $default,){
final _that = this;
switch (_that) {
case _LodgingOptionsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LodgingOptionsDto value)?  $default,){
final _that = this;
switch (_that) {
case _LodgingOptionsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? destinationId,  List<StayChoiceDto>? choices)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LodgingOptionsDto() when $default != null:
return $default(_that.destinationId,_that.choices);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? destinationId,  List<StayChoiceDto>? choices)  $default,) {final _that = this;
switch (_that) {
case _LodgingOptionsDto():
return $default(_that.destinationId,_that.choices);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? destinationId,  List<StayChoiceDto>? choices)?  $default,) {final _that = this;
switch (_that) {
case _LodgingOptionsDto() when $default != null:
return $default(_that.destinationId,_that.choices);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _LodgingOptionsDto implements LodgingOptionsDto {
  const _LodgingOptionsDto({this.destinationId,  List<StayChoiceDto>? choices}): _choices = choices;
  factory _LodgingOptionsDto.fromJson(Map<String, dynamic> json) => _$LodgingOptionsDtoFromJson(json);

@override final  String? destinationId;
 final  List<StayChoiceDto>? _choices;
@override List<StayChoiceDto>? get choices {
  final value = _choices;
  if (value == null) return null;
  if (_choices is EqualUnmodifiableListView) return _choices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of LodgingOptionsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LodgingOptionsDtoCopyWith<_LodgingOptionsDto> get copyWith => __$LodgingOptionsDtoCopyWithImpl<_LodgingOptionsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LodgingOptionsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LodgingOptionsDto&&(identical(other.destinationId, destinationId) || other.destinationId == destinationId)&&const DeepCollectionEquality().equals(other.choices, _choices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,destinationId,const DeepCollectionEquality().hash(_choices));
}

@override
String toString() {
    return 'LodgingOptionsDto(destinationId: $destinationId, choices: $choices)';
}


}

/// @nodoc
abstract mixin class _$LodgingOptionsDtoCopyWith<$Res> implements $LodgingOptionsDtoCopyWith<$Res> {
  factory _$LodgingOptionsDtoCopyWith(_LodgingOptionsDto value, $Res Function(_LodgingOptionsDto) _then) = __$LodgingOptionsDtoCopyWithImpl;
@override @useResult
$Res call({
 String? destinationId, List<StayChoiceDto>? choices
});




}
/// @nodoc
class __$LodgingOptionsDtoCopyWithImpl<$Res>
    implements _$LodgingOptionsDtoCopyWith<$Res> {
  __$LodgingOptionsDtoCopyWithImpl(this._self, this._then);

  final _LodgingOptionsDto _self;
  final $Res Function(_LodgingOptionsDto) _then;

/// Create a copy of LodgingOptionsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? destinationId = freezed,Object? choices = freezed,}) {
  return _then(_LodgingOptionsDto(
destinationId: freezed == destinationId ? _self.destinationId : destinationId // ignore: cast_nullable_to_non_nullable
as String?,choices: freezed == choices ? _self._choices : choices // ignore: cast_nullable_to_non_nullable
as List<StayChoiceDto>?,
  ));
}


}


/// @nodoc
mixin _$StayChoiceDto {

 int? get rank; String? get meal; bool? get isSelected; bool? get isUsedForCost; StayPlaceDto? get place; StayDistanceDto? get distance;
/// Create a copy of StayChoiceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StayChoiceDtoCopyWith<StayChoiceDto> get copyWith => _$StayChoiceDtoCopyWithImpl<StayChoiceDto>(this as StayChoiceDto, _$identity);

  /// Serializes this StayChoiceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StayChoiceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StayChoiceDto&&(identical(other.rank, _this.rank) || other.rank == _this.rank)&&(identical(other.meal, _this.meal) || other.meal == _this.meal)&&(identical(other.isSelected, _this.isSelected) || other.isSelected == _this.isSelected)&&(identical(other.isUsedForCost, _this.isUsedForCost) || other.isUsedForCost == _this.isUsedForCost)&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.distance, _this.distance) || other.distance == _this.distance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StayChoiceDto;
  return Object.hash(runtimeType,_this.rank,_this.meal,_this.isSelected,_this.isUsedForCost,_this.place,_this.distance);
}

@override
String toString() {
  final _this = this as StayChoiceDto;
  return 'StayChoiceDto(rank: ${_this.rank}, meal: ${_this.meal}, isSelected: ${_this.isSelected}, isUsedForCost: ${_this.isUsedForCost}, place: ${_this.place}, distance: ${_this.distance})';
}


}

/// @nodoc
abstract mixin class $StayChoiceDtoCopyWith<$Res>  {
  factory $StayChoiceDtoCopyWith(StayChoiceDto value, $Res Function(StayChoiceDto) _then) = _$StayChoiceDtoCopyWithImpl;
@useResult
$Res call({
 int? rank, String? meal, bool? isSelected, bool? isUsedForCost, StayPlaceDto? place, StayDistanceDto? distance
});


$StayPlaceDtoCopyWith<$Res>? get place;$StayDistanceDtoCopyWith<$Res>? get distance;

}
/// @nodoc
class _$StayChoiceDtoCopyWithImpl<$Res>
    implements $StayChoiceDtoCopyWith<$Res> {
  _$StayChoiceDtoCopyWithImpl(this._self, this._then);

  final StayChoiceDto _self;
  final $Res Function(StayChoiceDto) _then;

/// Create a copy of StayChoiceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rank = freezed,Object? meal = freezed,Object? isSelected = freezed,Object? isUsedForCost = freezed,Object? place = freezed,Object? distance = freezed,}) {
  return _then(StayChoiceDto(
rank: freezed == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int?,meal: freezed == meal ? _self.meal : meal // ignore: cast_nullable_to_non_nullable
as String?,isSelected: freezed == isSelected ? _self.isSelected : isSelected // ignore: cast_nullable_to_non_nullable
as bool?,isUsedForCost: freezed == isUsedForCost ? _self.isUsedForCost : isUsedForCost // ignore: cast_nullable_to_non_nullable
as bool?,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as StayPlaceDto?,distance: freezed == distance ? _self.distance : distance // ignore: cast_nullable_to_non_nullable
as StayDistanceDto?,
  ));
}
/// Create a copy of StayChoiceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StayPlaceDtoCopyWith<$Res>? get place {
    if (_self.place == null) {
    return null;
  }

  return $StayPlaceDtoCopyWith<$Res>(_self.place!, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of StayChoiceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StayDistanceDtoCopyWith<$Res>? get distance {
    if (_self.distance == null) {
    return null;
  }

  return $StayDistanceDtoCopyWith<$Res>(_self.distance!, (value) {
    return _then(_self.copyWith(distance: value));
  });
}
}


/// Adds pattern-matching-related methods to [StayChoiceDto].
extension StayChoiceDtoPatterns on StayChoiceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StayChoiceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StayChoiceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StayChoiceDto value)  $default,){
final _that = this;
switch (_that) {
case _StayChoiceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StayChoiceDto value)?  $default,){
final _that = this;
switch (_that) {
case _StayChoiceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? rank,  String? meal,  bool? isSelected,  bool? isUsedForCost,  StayPlaceDto? place,  StayDistanceDto? distance)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StayChoiceDto() when $default != null:
return $default(_that.rank,_that.meal,_that.isSelected,_that.isUsedForCost,_that.place,_that.distance);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? rank,  String? meal,  bool? isSelected,  bool? isUsedForCost,  StayPlaceDto? place,  StayDistanceDto? distance)  $default,) {final _that = this;
switch (_that) {
case _StayChoiceDto():
return $default(_that.rank,_that.meal,_that.isSelected,_that.isUsedForCost,_that.place,_that.distance);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? rank,  String? meal,  bool? isSelected,  bool? isUsedForCost,  StayPlaceDto? place,  StayDistanceDto? distance)?  $default,) {final _that = this;
switch (_that) {
case _StayChoiceDto() when $default != null:
return $default(_that.rank,_that.meal,_that.isSelected,_that.isUsedForCost,_that.place,_that.distance);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _StayChoiceDto implements StayChoiceDto {
  const _StayChoiceDto({this.rank, this.meal, this.isSelected, this.isUsedForCost, this.place, this.distance});
  factory _StayChoiceDto.fromJson(Map<String, dynamic> json) => _$StayChoiceDtoFromJson(json);

@override final  int? rank;
@override final  String? meal;
@override final  bool? isSelected;
@override final  bool? isUsedForCost;
@override final  StayPlaceDto? place;
@override final  StayDistanceDto? distance;

/// Create a copy of StayChoiceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StayChoiceDtoCopyWith<_StayChoiceDto> get copyWith => __$StayChoiceDtoCopyWithImpl<_StayChoiceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StayChoiceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StayChoiceDto&&(identical(other.rank, rank) || other.rank == rank)&&(identical(other.meal, meal) || other.meal == meal)&&(identical(other.isSelected, isSelected) || other.isSelected == isSelected)&&(identical(other.isUsedForCost, isUsedForCost) || other.isUsedForCost == isUsedForCost)&&(identical(other.place, place) || other.place == place)&&(identical(other.distance, distance) || other.distance == distance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,rank,meal,isSelected,isUsedForCost,place,distance);
}

@override
String toString() {
    return 'StayChoiceDto(rank: $rank, meal: $meal, isSelected: $isSelected, isUsedForCost: $isUsedForCost, place: $place, distance: $distance)';
}


}

/// @nodoc
abstract mixin class _$StayChoiceDtoCopyWith<$Res> implements $StayChoiceDtoCopyWith<$Res> {
  factory _$StayChoiceDtoCopyWith(_StayChoiceDto value, $Res Function(_StayChoiceDto) _then) = __$StayChoiceDtoCopyWithImpl;
@override @useResult
$Res call({
 int? rank, String? meal, bool? isSelected, bool? isUsedForCost, StayPlaceDto? place, StayDistanceDto? distance
});


@override $StayPlaceDtoCopyWith<$Res>? get place;@override $StayDistanceDtoCopyWith<$Res>? get distance;

}
/// @nodoc
class __$StayChoiceDtoCopyWithImpl<$Res>
    implements _$StayChoiceDtoCopyWith<$Res> {
  __$StayChoiceDtoCopyWithImpl(this._self, this._then);

  final _StayChoiceDto _self;
  final $Res Function(_StayChoiceDto) _then;

/// Create a copy of StayChoiceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rank = freezed,Object? meal = freezed,Object? isSelected = freezed,Object? isUsedForCost = freezed,Object? place = freezed,Object? distance = freezed,}) {
  return _then(_StayChoiceDto(
rank: freezed == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int?,meal: freezed == meal ? _self.meal : meal // ignore: cast_nullable_to_non_nullable
as String?,isSelected: freezed == isSelected ? _self.isSelected : isSelected // ignore: cast_nullable_to_non_nullable
as bool?,isUsedForCost: freezed == isUsedForCost ? _self.isUsedForCost : isUsedForCost // ignore: cast_nullable_to_non_nullable
as bool?,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as StayPlaceDto?,distance: freezed == distance ? _self.distance : distance // ignore: cast_nullable_to_non_nullable
as StayDistanceDto?,
  ));
}

/// Create a copy of StayChoiceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StayPlaceDtoCopyWith<$Res>? get place {
    if (_self.place == null) {
    return null;
  }

  return $StayPlaceDtoCopyWith<$Res>(_self.place!, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of StayChoiceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StayDistanceDtoCopyWith<$Res>? get distance {
    if (_self.distance == null) {
    return null;
  }

  return $StayDistanceDtoCopyWith<$Res>(_self.distance!, (value) {
    return _then(_self.copyWith(distance: value));
  });
}
}


/// @nodoc
mixin _$StayPlaceDto {

 String? get id; String? get name; StayPriceDto? get price; double? get rating; int? get ratingCount; String? get address; PlaceCoordinatesDto? get coordinates;
/// Create a copy of StayPlaceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StayPlaceDtoCopyWith<StayPlaceDto> get copyWith => _$StayPlaceDtoCopyWithImpl<StayPlaceDto>(this as StayPlaceDto, _$identity);

  /// Serializes this StayPlaceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StayPlaceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StayPlaceDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.ratingCount, _this.ratingCount) || other.ratingCount == _this.ratingCount)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.coordinates, _this.coordinates) || other.coordinates == _this.coordinates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StayPlaceDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.price,_this.rating,_this.ratingCount,_this.address,_this.coordinates);
}

@override
String toString() {
  final _this = this as StayPlaceDto;
  return 'StayPlaceDto(id: ${_this.id}, name: ${_this.name}, price: ${_this.price}, rating: ${_this.rating}, ratingCount: ${_this.ratingCount}, address: ${_this.address}, coordinates: ${_this.coordinates})';
}


}

/// @nodoc
abstract mixin class $StayPlaceDtoCopyWith<$Res>  {
  factory $StayPlaceDtoCopyWith(StayPlaceDto value, $Res Function(StayPlaceDto) _then) = _$StayPlaceDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? name, StayPriceDto? price, double? rating, int? ratingCount, String? address, PlaceCoordinatesDto? coordinates
});


$StayPriceDtoCopyWith<$Res>? get price;$PlaceCoordinatesDtoCopyWith<$Res>? get coordinates;

}
/// @nodoc
class _$StayPlaceDtoCopyWithImpl<$Res>
    implements $StayPlaceDtoCopyWith<$Res> {
  _$StayPlaceDtoCopyWithImpl(this._self, this._then);

  final StayPlaceDto _self;
  final $Res Function(StayPlaceDto) _then;

/// Create a copy of StayPlaceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? price = freezed,Object? rating = freezed,Object? ratingCount = freezed,Object? address = freezed,Object? coordinates = freezed,}) {
  return _then(StayPlaceDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as StayPriceDto?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,ratingCount: freezed == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as PlaceCoordinatesDto?,
  ));
}
/// Create a copy of StayPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StayPriceDtoCopyWith<$Res>? get price {
    if (_self.price == null) {
    return null;
  }

  return $StayPriceDtoCopyWith<$Res>(_self.price!, (value) {
    return _then(_self.copyWith(price: value));
  });
}/// Create a copy of StayPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceCoordinatesDtoCopyWith<$Res>? get coordinates {
    if (_self.coordinates == null) {
    return null;
  }

  return $PlaceCoordinatesDtoCopyWith<$Res>(_self.coordinates!, (value) {
    return _then(_self.copyWith(coordinates: value));
  });
}
}


/// Adds pattern-matching-related methods to [StayPlaceDto].
extension StayPlaceDtoPatterns on StayPlaceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StayPlaceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StayPlaceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StayPlaceDto value)  $default,){
final _that = this;
switch (_that) {
case _StayPlaceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StayPlaceDto value)?  $default,){
final _that = this;
switch (_that) {
case _StayPlaceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? name,  StayPriceDto? price,  double? rating,  int? ratingCount,  String? address,  PlaceCoordinatesDto? coordinates)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StayPlaceDto() when $default != null:
return $default(_that.id,_that.name,_that.price,_that.rating,_that.ratingCount,_that.address,_that.coordinates);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? name,  StayPriceDto? price,  double? rating,  int? ratingCount,  String? address,  PlaceCoordinatesDto? coordinates)  $default,) {final _that = this;
switch (_that) {
case _StayPlaceDto():
return $default(_that.id,_that.name,_that.price,_that.rating,_that.ratingCount,_that.address,_that.coordinates);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? name,  StayPriceDto? price,  double? rating,  int? ratingCount,  String? address,  PlaceCoordinatesDto? coordinates)?  $default,) {final _that = this;
switch (_that) {
case _StayPlaceDto() when $default != null:
return $default(_that.id,_that.name,_that.price,_that.rating,_that.ratingCount,_that.address,_that.coordinates);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _StayPlaceDto implements StayPlaceDto {
  const _StayPlaceDto({this.id, this.name, this.price, this.rating, this.ratingCount, this.address, this.coordinates});
  factory _StayPlaceDto.fromJson(Map<String, dynamic> json) => _$StayPlaceDtoFromJson(json);

@override final  String? id;
@override final  String? name;
@override final  StayPriceDto? price;
@override final  double? rating;
@override final  int? ratingCount;
@override final  String? address;
@override final  PlaceCoordinatesDto? coordinates;

/// Create a copy of StayPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StayPlaceDtoCopyWith<_StayPlaceDto> get copyWith => __$StayPlaceDtoCopyWithImpl<_StayPlaceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StayPlaceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StayPlaceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.ratingCount, ratingCount) || other.ratingCount == ratingCount)&&(identical(other.address, address) || other.address == address)&&(identical(other.coordinates, coordinates) || other.coordinates == coordinates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,price,rating,ratingCount,address,coordinates);
}

@override
String toString() {
    return 'StayPlaceDto(id: $id, name: $name, price: $price, rating: $rating, ratingCount: $ratingCount, address: $address, coordinates: $coordinates)';
}


}

/// @nodoc
abstract mixin class _$StayPlaceDtoCopyWith<$Res> implements $StayPlaceDtoCopyWith<$Res> {
  factory _$StayPlaceDtoCopyWith(_StayPlaceDto value, $Res Function(_StayPlaceDto) _then) = __$StayPlaceDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? name, StayPriceDto? price, double? rating, int? ratingCount, String? address, PlaceCoordinatesDto? coordinates
});


@override $StayPriceDtoCopyWith<$Res>? get price;@override $PlaceCoordinatesDtoCopyWith<$Res>? get coordinates;

}
/// @nodoc
class __$StayPlaceDtoCopyWithImpl<$Res>
    implements _$StayPlaceDtoCopyWith<$Res> {
  __$StayPlaceDtoCopyWithImpl(this._self, this._then);

  final _StayPlaceDto _self;
  final $Res Function(_StayPlaceDto) _then;

/// Create a copy of StayPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? price = freezed,Object? rating = freezed,Object? ratingCount = freezed,Object? address = freezed,Object? coordinates = freezed,}) {
  return _then(_StayPlaceDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as StayPriceDto?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,ratingCount: freezed == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as PlaceCoordinatesDto?,
  ));
}

/// Create a copy of StayPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StayPriceDtoCopyWith<$Res>? get price {
    if (_self.price == null) {
    return null;
  }

  return $StayPriceDtoCopyWith<$Res>(_self.price!, (value) {
    return _then(_self.copyWith(price: value));
  });
}/// Create a copy of StayPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceCoordinatesDtoCopyWith<$Res>? get coordinates {
    if (_self.coordinates == null) {
    return null;
  }

  return $PlaceCoordinatesDtoCopyWith<$Res>(_self.coordinates!, (value) {
    return _then(_self.copyWith(coordinates: value));
  });
}
}


/// @nodoc
mixin _$PlaceCoordinatesDto {

 double? get lat; double? get lng;
/// Create a copy of PlaceCoordinatesDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceCoordinatesDtoCopyWith<PlaceCoordinatesDto> get copyWith => _$PlaceCoordinatesDtoCopyWithImpl<PlaceCoordinatesDto>(this as PlaceCoordinatesDto, _$identity);

  /// Serializes this PlaceCoordinatesDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlaceCoordinatesDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceCoordinatesDto&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlaceCoordinatesDto;
  return Object.hash(runtimeType,_this.lat,_this.lng);
}

@override
String toString() {
  final _this = this as PlaceCoordinatesDto;
  return 'PlaceCoordinatesDto(lat: ${_this.lat}, lng: ${_this.lng})';
}


}

/// @nodoc
abstract mixin class $PlaceCoordinatesDtoCopyWith<$Res>  {
  factory $PlaceCoordinatesDtoCopyWith(PlaceCoordinatesDto value, $Res Function(PlaceCoordinatesDto) _then) = _$PlaceCoordinatesDtoCopyWithImpl;
@useResult
$Res call({
 double? lat, double? lng
});




}
/// @nodoc
class _$PlaceCoordinatesDtoCopyWithImpl<$Res>
    implements $PlaceCoordinatesDtoCopyWith<$Res> {
  _$PlaceCoordinatesDtoCopyWithImpl(this._self, this._then);

  final PlaceCoordinatesDto _self;
  final $Res Function(PlaceCoordinatesDto) _then;

/// Create a copy of PlaceCoordinatesDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lat = freezed,Object? lng = freezed,}) {
  return _then(PlaceCoordinatesDto(
lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlaceCoordinatesDto].
extension PlaceCoordinatesDtoPatterns on PlaceCoordinatesDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaceCoordinatesDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaceCoordinatesDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaceCoordinatesDto value)  $default,){
final _that = this;
switch (_that) {
case _PlaceCoordinatesDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaceCoordinatesDto value)?  $default,){
final _that = this;
switch (_that) {
case _PlaceCoordinatesDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double? lat,  double? lng)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaceCoordinatesDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double? lat,  double? lng)  $default,) {final _that = this;
switch (_that) {
case _PlaceCoordinatesDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double? lat,  double? lng)?  $default,) {final _that = this;
switch (_that) {
case _PlaceCoordinatesDto() when $default != null:
return $default(_that.lat,_that.lng);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlaceCoordinatesDto implements PlaceCoordinatesDto {
  const _PlaceCoordinatesDto({this.lat, this.lng});
  factory _PlaceCoordinatesDto.fromJson(Map<String, dynamic> json) => _$PlaceCoordinatesDtoFromJson(json);

@override final  double? lat;
@override final  double? lng;

/// Create a copy of PlaceCoordinatesDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceCoordinatesDtoCopyWith<_PlaceCoordinatesDto> get copyWith => __$PlaceCoordinatesDtoCopyWithImpl<_PlaceCoordinatesDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlaceCoordinatesDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceCoordinatesDto&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lat,lng);
}

@override
String toString() {
    return 'PlaceCoordinatesDto(lat: $lat, lng: $lng)';
}


}

/// @nodoc
abstract mixin class _$PlaceCoordinatesDtoCopyWith<$Res> implements $PlaceCoordinatesDtoCopyWith<$Res> {
  factory _$PlaceCoordinatesDtoCopyWith(_PlaceCoordinatesDto value, $Res Function(_PlaceCoordinatesDto) _then) = __$PlaceCoordinatesDtoCopyWithImpl;
@override @useResult
$Res call({
 double? lat, double? lng
});




}
/// @nodoc
class __$PlaceCoordinatesDtoCopyWithImpl<$Res>
    implements _$PlaceCoordinatesDtoCopyWith<$Res> {
  __$PlaceCoordinatesDtoCopyWithImpl(this._self, this._then);

  final _PlaceCoordinatesDto _self;
  final $Res Function(_PlaceCoordinatesDto) _then;

/// Create a copy of PlaceCoordinatesDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lat = freezed,Object? lng = freezed,}) {
  return _then(_PlaceCoordinatesDto(
lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$StayPriceDto {

 int? get amountVnd; String? get status; String? get unit;
/// Create a copy of StayPriceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StayPriceDtoCopyWith<StayPriceDto> get copyWith => _$StayPriceDtoCopyWithImpl<StayPriceDto>(this as StayPriceDto, _$identity);

  /// Serializes this StayPriceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StayPriceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StayPriceDto&&(identical(other.amountVnd, _this.amountVnd) || other.amountVnd == _this.amountVnd)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.unit, _this.unit) || other.unit == _this.unit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StayPriceDto;
  return Object.hash(runtimeType,_this.amountVnd,_this.status,_this.unit);
}

@override
String toString() {
  final _this = this as StayPriceDto;
  return 'StayPriceDto(amountVnd: ${_this.amountVnd}, status: ${_this.status}, unit: ${_this.unit})';
}


}

/// @nodoc
abstract mixin class $StayPriceDtoCopyWith<$Res>  {
  factory $StayPriceDtoCopyWith(StayPriceDto value, $Res Function(StayPriceDto) _then) = _$StayPriceDtoCopyWithImpl;
@useResult
$Res call({
 int? amountVnd, String? status, String? unit
});




}
/// @nodoc
class _$StayPriceDtoCopyWithImpl<$Res>
    implements $StayPriceDtoCopyWith<$Res> {
  _$StayPriceDtoCopyWithImpl(this._self, this._then);

  final StayPriceDto _self;
  final $Res Function(StayPriceDto) _then;

/// Create a copy of StayPriceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? amountVnd = freezed,Object? status = freezed,Object? unit = freezed,}) {
  return _then(StayPriceDto(
amountVnd: freezed == amountVnd ? _self.amountVnd : amountVnd // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [StayPriceDto].
extension StayPriceDtoPatterns on StayPriceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StayPriceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StayPriceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StayPriceDto value)  $default,){
final _that = this;
switch (_that) {
case _StayPriceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StayPriceDto value)?  $default,){
final _that = this;
switch (_that) {
case _StayPriceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? amountVnd,  String? status,  String? unit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StayPriceDto() when $default != null:
return $default(_that.amountVnd,_that.status,_that.unit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? amountVnd,  String? status,  String? unit)  $default,) {final _that = this;
switch (_that) {
case _StayPriceDto():
return $default(_that.amountVnd,_that.status,_that.unit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? amountVnd,  String? status,  String? unit)?  $default,) {final _that = this;
switch (_that) {
case _StayPriceDto() when $default != null:
return $default(_that.amountVnd,_that.status,_that.unit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StayPriceDto implements StayPriceDto {
  const _StayPriceDto({this.amountVnd, this.status, this.unit});
  factory _StayPriceDto.fromJson(Map<String, dynamic> json) => _$StayPriceDtoFromJson(json);

@override final  int? amountVnd;
@override final  String? status;
@override final  String? unit;

/// Create a copy of StayPriceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StayPriceDtoCopyWith<_StayPriceDto> get copyWith => __$StayPriceDtoCopyWithImpl<_StayPriceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StayPriceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StayPriceDto&&(identical(other.amountVnd, amountVnd) || other.amountVnd == amountVnd)&&(identical(other.status, status) || other.status == status)&&(identical(other.unit, unit) || other.unit == unit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,amountVnd,status,unit);
}

@override
String toString() {
    return 'StayPriceDto(amountVnd: $amountVnd, status: $status, unit: $unit)';
}


}

/// @nodoc
abstract mixin class _$StayPriceDtoCopyWith<$Res> implements $StayPriceDtoCopyWith<$Res> {
  factory _$StayPriceDtoCopyWith(_StayPriceDto value, $Res Function(_StayPriceDto) _then) = __$StayPriceDtoCopyWithImpl;
@override @useResult
$Res call({
 int? amountVnd, String? status, String? unit
});




}
/// @nodoc
class __$StayPriceDtoCopyWithImpl<$Res>
    implements _$StayPriceDtoCopyWith<$Res> {
  __$StayPriceDtoCopyWithImpl(this._self, this._then);

  final _StayPriceDto _self;
  final $Res Function(_StayPriceDto) _then;

/// Create a copy of StayPriceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? amountVnd = freezed,Object? status = freezed,Object? unit = freezed,}) {
  return _then(_StayPriceDto(
amountVnd: freezed == amountVnd ? _self.amountVnd : amountVnd // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$StayDistanceDto {

 int? get meters; String? get status;
/// Create a copy of StayDistanceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StayDistanceDtoCopyWith<StayDistanceDto> get copyWith => _$StayDistanceDtoCopyWithImpl<StayDistanceDto>(this as StayDistanceDto, _$identity);

  /// Serializes this StayDistanceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StayDistanceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StayDistanceDto&&(identical(other.meters, _this.meters) || other.meters == _this.meters)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StayDistanceDto;
  return Object.hash(runtimeType,_this.meters,_this.status);
}

@override
String toString() {
  final _this = this as StayDistanceDto;
  return 'StayDistanceDto(meters: ${_this.meters}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $StayDistanceDtoCopyWith<$Res>  {
  factory $StayDistanceDtoCopyWith(StayDistanceDto value, $Res Function(StayDistanceDto) _then) = _$StayDistanceDtoCopyWithImpl;
@useResult
$Res call({
 int? meters, String? status
});




}
/// @nodoc
class _$StayDistanceDtoCopyWithImpl<$Res>
    implements $StayDistanceDtoCopyWith<$Res> {
  _$StayDistanceDtoCopyWithImpl(this._self, this._then);

  final StayDistanceDto _self;
  final $Res Function(StayDistanceDto) _then;

/// Create a copy of StayDistanceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meters = freezed,Object? status = freezed,}) {
  return _then(StayDistanceDto(
meters: freezed == meters ? _self.meters : meters // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [StayDistanceDto].
extension StayDistanceDtoPatterns on StayDistanceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StayDistanceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StayDistanceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StayDistanceDto value)  $default,){
final _that = this;
switch (_that) {
case _StayDistanceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StayDistanceDto value)?  $default,){
final _that = this;
switch (_that) {
case _StayDistanceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? meters,  String? status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StayDistanceDto() when $default != null:
return $default(_that.meters,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? meters,  String? status)  $default,) {final _that = this;
switch (_that) {
case _StayDistanceDto():
return $default(_that.meters,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? meters,  String? status)?  $default,) {final _that = this;
switch (_that) {
case _StayDistanceDto() when $default != null:
return $default(_that.meters,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StayDistanceDto implements StayDistanceDto {
  const _StayDistanceDto({this.meters, this.status});
  factory _StayDistanceDto.fromJson(Map<String, dynamic> json) => _$StayDistanceDtoFromJson(json);

@override final  int? meters;
@override final  String? status;

/// Create a copy of StayDistanceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StayDistanceDtoCopyWith<_StayDistanceDto> get copyWith => __$StayDistanceDtoCopyWithImpl<_StayDistanceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StayDistanceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StayDistanceDto&&(identical(other.meters, meters) || other.meters == meters)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meters,status);
}

@override
String toString() {
    return 'StayDistanceDto(meters: $meters, status: $status)';
}


}

/// @nodoc
abstract mixin class _$StayDistanceDtoCopyWith<$Res> implements $StayDistanceDtoCopyWith<$Res> {
  factory _$StayDistanceDtoCopyWith(_StayDistanceDto value, $Res Function(_StayDistanceDto) _then) = __$StayDistanceDtoCopyWithImpl;
@override @useResult
$Res call({
 int? meters, String? status
});




}
/// @nodoc
class __$StayDistanceDtoCopyWithImpl<$Res>
    implements _$StayDistanceDtoCopyWith<$Res> {
  __$StayDistanceDtoCopyWithImpl(this._self, this._then);

  final _StayDistanceDto _self;
  final $Res Function(_StayDistanceDto) _then;

/// Create a copy of StayDistanceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meters = freezed,Object? status = freezed,}) {
  return _then(_StayDistanceDto(
meters: freezed == meters ? _self.meters : meters // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
