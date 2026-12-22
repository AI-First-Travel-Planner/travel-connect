// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'plan_option_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PlanViolationDto {

 String get activityId; String get type;
/// Create a copy of PlanViolationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanViolationDtoCopyWith<PlanViolationDto> get copyWith => _$PlanViolationDtoCopyWithImpl<PlanViolationDto>(this as PlanViolationDto, _$identity);

  /// Serializes this PlanViolationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlanViolationDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanViolationDto&&(identical(other.activityId, _this.activityId) || other.activityId == _this.activityId)&&(identical(other.type, _this.type) || other.type == _this.type));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlanViolationDto;
  return Object.hash(runtimeType,_this.activityId,_this.type);
}

@override
String toString() {
  final _this = this as PlanViolationDto;
  return 'PlanViolationDto(activityId: ${_this.activityId}, type: ${_this.type})';
}


}

/// @nodoc
abstract mixin class $PlanViolationDtoCopyWith<$Res>  {
  factory $PlanViolationDtoCopyWith(PlanViolationDto value, $Res Function(PlanViolationDto) _then) = _$PlanViolationDtoCopyWithImpl;
@useResult
$Res call({
 String activityId, String type
});




}
/// @nodoc
class _$PlanViolationDtoCopyWithImpl<$Res>
    implements $PlanViolationDtoCopyWith<$Res> {
  _$PlanViolationDtoCopyWithImpl(this._self, this._then);

  final PlanViolationDto _self;
  final $Res Function(PlanViolationDto) _then;

/// Create a copy of PlanViolationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? activityId = null,Object? type = null,}) {
  return _then(PlanViolationDto(
activityId: null == activityId ? _self.activityId : activityId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PlanViolationDto].
extension PlanViolationDtoPatterns on PlanViolationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanViolationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanViolationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanViolationDto value)  $default,){
final _that = this;
switch (_that) {
case _PlanViolationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanViolationDto value)?  $default,){
final _that = this;
switch (_that) {
case _PlanViolationDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String activityId,  String type)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanViolationDto() when $default != null:
return $default(_that.activityId,_that.type);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String activityId,  String type)  $default,) {final _that = this;
switch (_that) {
case _PlanViolationDto():
return $default(_that.activityId,_that.type);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String activityId,  String type)?  $default,) {final _that = this;
switch (_that) {
case _PlanViolationDto() when $default != null:
return $default(_that.activityId,_that.type);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlanViolationDto implements PlanViolationDto {
  const _PlanViolationDto({required this.activityId, required this.type});
  factory _PlanViolationDto.fromJson(Map<String, dynamic> json) => _$PlanViolationDtoFromJson(json);

@override final  String activityId;
@override final  String type;

/// Create a copy of PlanViolationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanViolationDtoCopyWith<_PlanViolationDto> get copyWith => __$PlanViolationDtoCopyWithImpl<_PlanViolationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanViolationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanViolationDto&&(identical(other.activityId, activityId) || other.activityId == activityId)&&(identical(other.type, type) || other.type == type));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,activityId,type);
}

@override
String toString() {
    return 'PlanViolationDto(activityId: $activityId, type: $type)';
}


}

/// @nodoc
abstract mixin class _$PlanViolationDtoCopyWith<$Res> implements $PlanViolationDtoCopyWith<$Res> {
  factory _$PlanViolationDtoCopyWith(_PlanViolationDto value, $Res Function(_PlanViolationDto) _then) = __$PlanViolationDtoCopyWithImpl;
@override @useResult
$Res call({
 String activityId, String type
});




}
/// @nodoc
class __$PlanViolationDtoCopyWithImpl<$Res>
    implements _$PlanViolationDtoCopyWith<$Res> {
  __$PlanViolationDtoCopyWithImpl(this._self, this._then);

  final _PlanViolationDto _self;
  final $Res Function(_PlanViolationDto) _then;

/// Create a copy of PlanViolationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? activityId = null,Object? type = null,}) {
  return _then(_PlanViolationDto(
activityId: null == activityId ? _self.activityId : activityId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PlacePriceDto {

 int? get amountVnd; String? get status;
/// Create a copy of PlacePriceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlacePriceDtoCopyWith<PlacePriceDto> get copyWith => _$PlacePriceDtoCopyWithImpl<PlacePriceDto>(this as PlacePriceDto, _$identity);

  /// Serializes this PlacePriceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlacePriceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlacePriceDto&&(identical(other.amountVnd, _this.amountVnd) || other.amountVnd == _this.amountVnd)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlacePriceDto;
  return Object.hash(runtimeType,_this.amountVnd,_this.status);
}

@override
String toString() {
  final _this = this as PlacePriceDto;
  return 'PlacePriceDto(amountVnd: ${_this.amountVnd}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $PlacePriceDtoCopyWith<$Res>  {
  factory $PlacePriceDtoCopyWith(PlacePriceDto value, $Res Function(PlacePriceDto) _then) = _$PlacePriceDtoCopyWithImpl;
@useResult
$Res call({
 int? amountVnd, String? status
});




}
/// @nodoc
class _$PlacePriceDtoCopyWithImpl<$Res>
    implements $PlacePriceDtoCopyWith<$Res> {
  _$PlacePriceDtoCopyWithImpl(this._self, this._then);

  final PlacePriceDto _self;
  final $Res Function(PlacePriceDto) _then;

/// Create a copy of PlacePriceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? amountVnd = freezed,Object? status = freezed,}) {
  return _then(PlacePriceDto(
amountVnd: freezed == amountVnd ? _self.amountVnd : amountVnd // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlacePriceDto].
extension PlacePriceDtoPatterns on PlacePriceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlacePriceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlacePriceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlacePriceDto value)  $default,){
final _that = this;
switch (_that) {
case _PlacePriceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlacePriceDto value)?  $default,){
final _that = this;
switch (_that) {
case _PlacePriceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? amountVnd,  String? status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlacePriceDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? amountVnd,  String? status)  $default,) {final _that = this;
switch (_that) {
case _PlacePriceDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? amountVnd,  String? status)?  $default,) {final _that = this;
switch (_that) {
case _PlacePriceDto() when $default != null:
return $default(_that.amountVnd,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlacePriceDto implements PlacePriceDto {
  const _PlacePriceDto({this.amountVnd, this.status});
  factory _PlacePriceDto.fromJson(Map<String, dynamic> json) => _$PlacePriceDtoFromJson(json);

@override final  int? amountVnd;
@override final  String? status;

/// Create a copy of PlacePriceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlacePriceDtoCopyWith<_PlacePriceDto> get copyWith => __$PlacePriceDtoCopyWithImpl<_PlacePriceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlacePriceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlacePriceDto&&(identical(other.amountVnd, amountVnd) || other.amountVnd == amountVnd)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,amountVnd,status);
}

@override
String toString() {
    return 'PlacePriceDto(amountVnd: $amountVnd, status: $status)';
}


}

/// @nodoc
abstract mixin class _$PlacePriceDtoCopyWith<$Res> implements $PlacePriceDtoCopyWith<$Res> {
  factory _$PlacePriceDtoCopyWith(_PlacePriceDto value, $Res Function(_PlacePriceDto) _then) = __$PlacePriceDtoCopyWithImpl;
@override @useResult
$Res call({
 int? amountVnd, String? status
});




}
/// @nodoc
class __$PlacePriceDtoCopyWithImpl<$Res>
    implements _$PlacePriceDtoCopyWith<$Res> {
  __$PlacePriceDtoCopyWithImpl(this._self, this._then);

  final _PlacePriceDto _self;
  final $Res Function(_PlacePriceDto) _then;

/// Create a copy of PlacePriceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? amountVnd = freezed,Object? status = freezed,}) {
  return _then(_PlacePriceDto(
amountVnd: freezed == amountVnd ? _self.amountVnd : amountVnd // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PlanPlaceDto {

 String get id; String get type; String get name; PlacePriceDto? get price;
/// Create a copy of PlanPlaceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanPlaceDtoCopyWith<PlanPlaceDto> get copyWith => _$PlanPlaceDtoCopyWithImpl<PlanPlaceDto>(this as PlanPlaceDto, _$identity);

  /// Serializes this PlanPlaceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlanPlaceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanPlaceDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.price, _this.price) || other.price == _this.price));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlanPlaceDto;
  return Object.hash(runtimeType,_this.id,_this.type,_this.name,_this.price);
}

@override
String toString() {
  final _this = this as PlanPlaceDto;
  return 'PlanPlaceDto(id: ${_this.id}, type: ${_this.type}, name: ${_this.name}, price: ${_this.price})';
}


}

/// @nodoc
abstract mixin class $PlanPlaceDtoCopyWith<$Res>  {
  factory $PlanPlaceDtoCopyWith(PlanPlaceDto value, $Res Function(PlanPlaceDto) _then) = _$PlanPlaceDtoCopyWithImpl;
@useResult
$Res call({
 String id, String type, String name, PlacePriceDto? price
});


$PlacePriceDtoCopyWith<$Res>? get price;

}
/// @nodoc
class _$PlanPlaceDtoCopyWithImpl<$Res>
    implements $PlanPlaceDtoCopyWith<$Res> {
  _$PlanPlaceDtoCopyWithImpl(this._self, this._then);

  final PlanPlaceDto _self;
  final $Res Function(PlanPlaceDto) _then;

/// Create a copy of PlanPlaceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? name = null,Object? price = freezed,}) {
  return _then(PlanPlaceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as PlacePriceDto?,
  ));
}
/// Create a copy of PlanPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlacePriceDtoCopyWith<$Res>? get price {
    if (_self.price == null) {
    return null;
  }

  return $PlacePriceDtoCopyWith<$Res>(_self.price!, (value) {
    return _then(_self.copyWith(price: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlanPlaceDto].
extension PlanPlaceDtoPatterns on PlanPlaceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanPlaceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanPlaceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanPlaceDto value)  $default,){
final _that = this;
switch (_that) {
case _PlanPlaceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanPlaceDto value)?  $default,){
final _that = this;
switch (_that) {
case _PlanPlaceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String type,  String name,  PlacePriceDto? price)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanPlaceDto() when $default != null:
return $default(_that.id,_that.type,_that.name,_that.price);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String type,  String name,  PlacePriceDto? price)  $default,) {final _that = this;
switch (_that) {
case _PlanPlaceDto():
return $default(_that.id,_that.type,_that.name,_that.price);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String type,  String name,  PlacePriceDto? price)?  $default,) {final _that = this;
switch (_that) {
case _PlanPlaceDto() when $default != null:
return $default(_that.id,_that.type,_that.name,_that.price);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlanPlaceDto implements PlanPlaceDto {
  const _PlanPlaceDto({required this.id, required this.type, required this.name, this.price});
  factory _PlanPlaceDto.fromJson(Map<String, dynamic> json) => _$PlanPlaceDtoFromJson(json);

@override final  String id;
@override final  String type;
@override final  String name;
@override final  PlacePriceDto? price;

/// Create a copy of PlanPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanPlaceDtoCopyWith<_PlanPlaceDto> get copyWith => __$PlanPlaceDtoCopyWithImpl<_PlanPlaceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanPlaceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanPlaceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,name,price);
}

@override
String toString() {
    return 'PlanPlaceDto(id: $id, type: $type, name: $name, price: $price)';
}


}

/// @nodoc
abstract mixin class _$PlanPlaceDtoCopyWith<$Res> implements $PlanPlaceDtoCopyWith<$Res> {
  factory _$PlanPlaceDtoCopyWith(_PlanPlaceDto value, $Res Function(_PlanPlaceDto) _then) = __$PlanPlaceDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String type, String name, PlacePriceDto? price
});


@override $PlacePriceDtoCopyWith<$Res>? get price;

}
/// @nodoc
class __$PlanPlaceDtoCopyWithImpl<$Res>
    implements _$PlanPlaceDtoCopyWith<$Res> {
  __$PlanPlaceDtoCopyWithImpl(this._self, this._then);

  final _PlanPlaceDto _self;
  final $Res Function(_PlanPlaceDto) _then;

/// Create a copy of PlanPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? name = null,Object? price = freezed,}) {
  return _then(_PlanPlaceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as PlacePriceDto?,
  ));
}

/// Create a copy of PlanPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlacePriceDtoCopyWith<$Res>? get price {
    if (_self.price == null) {
    return null;
  }

  return $PlacePriceDtoCopyWith<$Res>(_self.price!, (value) {
    return _then(_self.copyWith(price: value));
  });
}
}


/// @nodoc
mixin _$PlanActivityDto {

 String get id; String get startTime; String get endTime; PlanPlaceDto get place; bool get isPinned;
/// Create a copy of PlanActivityDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanActivityDtoCopyWith<PlanActivityDto> get copyWith => _$PlanActivityDtoCopyWithImpl<PlanActivityDto>(this as PlanActivityDto, _$identity);

  /// Serializes this PlanActivityDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlanActivityDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanActivityDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.isPinned, _this.isPinned) || other.isPinned == _this.isPinned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlanActivityDto;
  return Object.hash(runtimeType,_this.id,_this.startTime,_this.endTime,_this.place,_this.isPinned);
}

@override
String toString() {
  final _this = this as PlanActivityDto;
  return 'PlanActivityDto(id: ${_this.id}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, place: ${_this.place}, isPinned: ${_this.isPinned})';
}


}

/// @nodoc
abstract mixin class $PlanActivityDtoCopyWith<$Res>  {
  factory $PlanActivityDtoCopyWith(PlanActivityDto value, $Res Function(PlanActivityDto) _then) = _$PlanActivityDtoCopyWithImpl;
@useResult
$Res call({
 String id, String startTime, String endTime, PlanPlaceDto place, bool isPinned
});


$PlanPlaceDtoCopyWith<$Res> get place;

}
/// @nodoc
class _$PlanActivityDtoCopyWithImpl<$Res>
    implements $PlanActivityDtoCopyWith<$Res> {
  _$PlanActivityDtoCopyWithImpl(this._self, this._then);

  final PlanActivityDto _self;
  final $Res Function(PlanActivityDto) _then;

/// Create a copy of PlanActivityDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? startTime = null,Object? endTime = null,Object? place = null,Object? isPinned = null,}) {
  return _then(PlanActivityDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as PlanPlaceDto,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of PlanActivityDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlanPlaceDtoCopyWith<$Res> get place {
  
  return $PlanPlaceDtoCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlanActivityDto].
extension PlanActivityDtoPatterns on PlanActivityDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanActivityDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanActivityDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanActivityDto value)  $default,){
final _that = this;
switch (_that) {
case _PlanActivityDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanActivityDto value)?  $default,){
final _that = this;
switch (_that) {
case _PlanActivityDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String startTime,  String endTime,  PlanPlaceDto place,  bool isPinned)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanActivityDto() when $default != null:
return $default(_that.id,_that.startTime,_that.endTime,_that.place,_that.isPinned);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String startTime,  String endTime,  PlanPlaceDto place,  bool isPinned)  $default,) {final _that = this;
switch (_that) {
case _PlanActivityDto():
return $default(_that.id,_that.startTime,_that.endTime,_that.place,_that.isPinned);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String startTime,  String endTime,  PlanPlaceDto place,  bool isPinned)?  $default,) {final _that = this;
switch (_that) {
case _PlanActivityDto() when $default != null:
return $default(_that.id,_that.startTime,_that.endTime,_that.place,_that.isPinned);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlanActivityDto implements PlanActivityDto {
  const _PlanActivityDto({required this.id, required this.startTime, required this.endTime, required this.place, this.isPinned = false});
  factory _PlanActivityDto.fromJson(Map<String, dynamic> json) => _$PlanActivityDtoFromJson(json);

@override final  String id;
@override final  String startTime;
@override final  String endTime;
@override final  PlanPlaceDto place;
@override@JsonKey() final  bool isPinned;

/// Create a copy of PlanActivityDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanActivityDtoCopyWith<_PlanActivityDto> get copyWith => __$PlanActivityDtoCopyWithImpl<_PlanActivityDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanActivityDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanActivityDto&&(identical(other.id, id) || other.id == id)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.place, place) || other.place == place)&&(identical(other.isPinned, isPinned) || other.isPinned == isPinned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,startTime,endTime,place,isPinned);
}

@override
String toString() {
    return 'PlanActivityDto(id: $id, startTime: $startTime, endTime: $endTime, place: $place, isPinned: $isPinned)';
}


}

/// @nodoc
abstract mixin class _$PlanActivityDtoCopyWith<$Res> implements $PlanActivityDtoCopyWith<$Res> {
  factory _$PlanActivityDtoCopyWith(_PlanActivityDto value, $Res Function(_PlanActivityDto) _then) = __$PlanActivityDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String startTime, String endTime, PlanPlaceDto place, bool isPinned
});


@override $PlanPlaceDtoCopyWith<$Res> get place;

}
/// @nodoc
class __$PlanActivityDtoCopyWithImpl<$Res>
    implements _$PlanActivityDtoCopyWith<$Res> {
  __$PlanActivityDtoCopyWithImpl(this._self, this._then);

  final _PlanActivityDto _self;
  final $Res Function(_PlanActivityDto) _then;

/// Create a copy of PlanActivityDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? startTime = null,Object? endTime = null,Object? place = null,Object? isPinned = null,}) {
  return _then(_PlanActivityDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as PlanPlaceDto,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of PlanActivityDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlanPlaceDtoCopyWith<$Res> get place {
  
  return $PlanPlaceDtoCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}


/// @nodoc
mixin _$PlanDayDto {

 String get date; int get dayIndex; List<PlanActivityDto> get activities;
/// Create a copy of PlanDayDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanDayDtoCopyWith<PlanDayDto> get copyWith => _$PlanDayDtoCopyWithImpl<PlanDayDto>(this as PlanDayDto, _$identity);

  /// Serializes this PlanDayDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlanDayDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanDayDto&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.dayIndex, _this.dayIndex) || other.dayIndex == _this.dayIndex)&&const DeepCollectionEquality().equals(other.activities, _this.activities));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlanDayDto;
  return Object.hash(runtimeType,_this.date,_this.dayIndex,const DeepCollectionEquality().hash(_this.activities));
}

@override
String toString() {
  final _this = this as PlanDayDto;
  return 'PlanDayDto(date: ${_this.date}, dayIndex: ${_this.dayIndex}, activities: ${_this.activities})';
}


}

/// @nodoc
abstract mixin class $PlanDayDtoCopyWith<$Res>  {
  factory $PlanDayDtoCopyWith(PlanDayDto value, $Res Function(PlanDayDto) _then) = _$PlanDayDtoCopyWithImpl;
@useResult
$Res call({
 String date, int dayIndex, List<PlanActivityDto> activities
});




}
/// @nodoc
class _$PlanDayDtoCopyWithImpl<$Res>
    implements $PlanDayDtoCopyWith<$Res> {
  _$PlanDayDtoCopyWithImpl(this._self, this._then);

  final PlanDayDto _self;
  final $Res Function(PlanDayDto) _then;

/// Create a copy of PlanDayDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? dayIndex = null,Object? activities = null,}) {
  return _then(PlanDayDto(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,dayIndex: null == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int,activities: null == activities ? _self.activities : activities // ignore: cast_nullable_to_non_nullable
as List<PlanActivityDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [PlanDayDto].
extension PlanDayDtoPatterns on PlanDayDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanDayDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanDayDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanDayDto value)  $default,){
final _that = this;
switch (_that) {
case _PlanDayDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanDayDto value)?  $default,){
final _that = this;
switch (_that) {
case _PlanDayDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date,  int dayIndex,  List<PlanActivityDto> activities)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanDayDto() when $default != null:
return $default(_that.date,_that.dayIndex,_that.activities);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date,  int dayIndex,  List<PlanActivityDto> activities)  $default,) {final _that = this;
switch (_that) {
case _PlanDayDto():
return $default(_that.date,_that.dayIndex,_that.activities);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date,  int dayIndex,  List<PlanActivityDto> activities)?  $default,) {final _that = this;
switch (_that) {
case _PlanDayDto() when $default != null:
return $default(_that.date,_that.dayIndex,_that.activities);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlanDayDto implements PlanDayDto {
  const _PlanDayDto({required this.date, required this.dayIndex,  List<PlanActivityDto> activities = const <PlanActivityDto>[]}): _activities = activities;
  factory _PlanDayDto.fromJson(Map<String, dynamic> json) => _$PlanDayDtoFromJson(json);

@override final  String date;
@override final  int dayIndex;
 final  List<PlanActivityDto> _activities;
@override@JsonKey() List<PlanActivityDto> get activities {
  if (_activities is EqualUnmodifiableListView) return _activities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_activities);
}


/// Create a copy of PlanDayDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanDayDtoCopyWith<_PlanDayDto> get copyWith => __$PlanDayDtoCopyWithImpl<_PlanDayDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanDayDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanDayDto&&(identical(other.date, date) || other.date == date)&&(identical(other.dayIndex, dayIndex) || other.dayIndex == dayIndex)&&const DeepCollectionEquality().equals(other.activities, _activities));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,dayIndex,const DeepCollectionEquality().hash(_activities));
}

@override
String toString() {
    return 'PlanDayDto(date: $date, dayIndex: $dayIndex, activities: $activities)';
}


}

/// @nodoc
abstract mixin class _$PlanDayDtoCopyWith<$Res> implements $PlanDayDtoCopyWith<$Res> {
  factory _$PlanDayDtoCopyWith(_PlanDayDto value, $Res Function(_PlanDayDto) _then) = __$PlanDayDtoCopyWithImpl;
@override @useResult
$Res call({
 String date, int dayIndex, List<PlanActivityDto> activities
});




}
/// @nodoc
class __$PlanDayDtoCopyWithImpl<$Res>
    implements _$PlanDayDtoCopyWith<$Res> {
  __$PlanDayDtoCopyWithImpl(this._self, this._then);

  final _PlanDayDto _self;
  final $Res Function(_PlanDayDto) _then;

/// Create a copy of PlanDayDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? dayIndex = null,Object? activities = null,}) {
  return _then(_PlanDayDto(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,dayIndex: null == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int,activities: null == activities ? _self._activities : activities // ignore: cast_nullable_to_non_nullable
as List<PlanActivityDto>,
  ));
}


}


/// @nodoc
mixin _$CostEstimateDto {

 int get totalVnd; bool get isOverBudget; int get overBudgetVnd; bool get isIncomplete; bool get excludesIntercityTransport; List<String> get notIncluded; int get travelerCountUsed; bool get isTravelerCountAssumed;
/// Create a copy of CostEstimateDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CostEstimateDtoCopyWith<CostEstimateDto> get copyWith => _$CostEstimateDtoCopyWithImpl<CostEstimateDto>(this as CostEstimateDto, _$identity);

  /// Serializes this CostEstimateDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CostEstimateDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CostEstimateDto&&(identical(other.totalVnd, _this.totalVnd) || other.totalVnd == _this.totalVnd)&&(identical(other.isOverBudget, _this.isOverBudget) || other.isOverBudget == _this.isOverBudget)&&(identical(other.overBudgetVnd, _this.overBudgetVnd) || other.overBudgetVnd == _this.overBudgetVnd)&&(identical(other.isIncomplete, _this.isIncomplete) || other.isIncomplete == _this.isIncomplete)&&(identical(other.excludesIntercityTransport, _this.excludesIntercityTransport) || other.excludesIntercityTransport == _this.excludesIntercityTransport)&&const DeepCollectionEquality().equals(other.notIncluded, _this.notIncluded)&&(identical(other.travelerCountUsed, _this.travelerCountUsed) || other.travelerCountUsed == _this.travelerCountUsed)&&(identical(other.isTravelerCountAssumed, _this.isTravelerCountAssumed) || other.isTravelerCountAssumed == _this.isTravelerCountAssumed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CostEstimateDto;
  return Object.hash(runtimeType,_this.totalVnd,_this.isOverBudget,_this.overBudgetVnd,_this.isIncomplete,_this.excludesIntercityTransport,const DeepCollectionEquality().hash(_this.notIncluded),_this.travelerCountUsed,_this.isTravelerCountAssumed);
}

@override
String toString() {
  final _this = this as CostEstimateDto;
  return 'CostEstimateDto(totalVnd: ${_this.totalVnd}, isOverBudget: ${_this.isOverBudget}, overBudgetVnd: ${_this.overBudgetVnd}, isIncomplete: ${_this.isIncomplete}, excludesIntercityTransport: ${_this.excludesIntercityTransport}, notIncluded: ${_this.notIncluded}, travelerCountUsed: ${_this.travelerCountUsed}, isTravelerCountAssumed: ${_this.isTravelerCountAssumed})';
}


}

/// @nodoc
abstract mixin class $CostEstimateDtoCopyWith<$Res>  {
  factory $CostEstimateDtoCopyWith(CostEstimateDto value, $Res Function(CostEstimateDto) _then) = _$CostEstimateDtoCopyWithImpl;
@useResult
$Res call({
 int totalVnd, bool isOverBudget, int overBudgetVnd, bool isIncomplete, bool excludesIntercityTransport, List<String> notIncluded, int travelerCountUsed, bool isTravelerCountAssumed
});




}
/// @nodoc
class _$CostEstimateDtoCopyWithImpl<$Res>
    implements $CostEstimateDtoCopyWith<$Res> {
  _$CostEstimateDtoCopyWithImpl(this._self, this._then);

  final CostEstimateDto _self;
  final $Res Function(CostEstimateDto) _then;

/// Create a copy of CostEstimateDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalVnd = null,Object? isOverBudget = null,Object? overBudgetVnd = null,Object? isIncomplete = null,Object? excludesIntercityTransport = null,Object? notIncluded = null,Object? travelerCountUsed = null,Object? isTravelerCountAssumed = null,}) {
  return _then(CostEstimateDto(
totalVnd: null == totalVnd ? _self.totalVnd : totalVnd // ignore: cast_nullable_to_non_nullable
as int,isOverBudget: null == isOverBudget ? _self.isOverBudget : isOverBudget // ignore: cast_nullable_to_non_nullable
as bool,overBudgetVnd: null == overBudgetVnd ? _self.overBudgetVnd : overBudgetVnd // ignore: cast_nullable_to_non_nullable
as int,isIncomplete: null == isIncomplete ? _self.isIncomplete : isIncomplete // ignore: cast_nullable_to_non_nullable
as bool,excludesIntercityTransport: null == excludesIntercityTransport ? _self.excludesIntercityTransport : excludesIntercityTransport // ignore: cast_nullable_to_non_nullable
as bool,notIncluded: null == notIncluded ? _self.notIncluded : notIncluded // ignore: cast_nullable_to_non_nullable
as List<String>,travelerCountUsed: null == travelerCountUsed ? _self.travelerCountUsed : travelerCountUsed // ignore: cast_nullable_to_non_nullable
as int,isTravelerCountAssumed: null == isTravelerCountAssumed ? _self.isTravelerCountAssumed : isTravelerCountAssumed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CostEstimateDto].
extension CostEstimateDtoPatterns on CostEstimateDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CostEstimateDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CostEstimateDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CostEstimateDto value)  $default,){
final _that = this;
switch (_that) {
case _CostEstimateDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CostEstimateDto value)?  $default,){
final _that = this;
switch (_that) {
case _CostEstimateDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int totalVnd,  bool isOverBudget,  int overBudgetVnd,  bool isIncomplete,  bool excludesIntercityTransport,  List<String> notIncluded,  int travelerCountUsed,  bool isTravelerCountAssumed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CostEstimateDto() when $default != null:
return $default(_that.totalVnd,_that.isOverBudget,_that.overBudgetVnd,_that.isIncomplete,_that.excludesIntercityTransport,_that.notIncluded,_that.travelerCountUsed,_that.isTravelerCountAssumed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int totalVnd,  bool isOverBudget,  int overBudgetVnd,  bool isIncomplete,  bool excludesIntercityTransport,  List<String> notIncluded,  int travelerCountUsed,  bool isTravelerCountAssumed)  $default,) {final _that = this;
switch (_that) {
case _CostEstimateDto():
return $default(_that.totalVnd,_that.isOverBudget,_that.overBudgetVnd,_that.isIncomplete,_that.excludesIntercityTransport,_that.notIncluded,_that.travelerCountUsed,_that.isTravelerCountAssumed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int totalVnd,  bool isOverBudget,  int overBudgetVnd,  bool isIncomplete,  bool excludesIntercityTransport,  List<String> notIncluded,  int travelerCountUsed,  bool isTravelerCountAssumed)?  $default,) {final _that = this;
switch (_that) {
case _CostEstimateDto() when $default != null:
return $default(_that.totalVnd,_that.isOverBudget,_that.overBudgetVnd,_that.isIncomplete,_that.excludesIntercityTransport,_that.notIncluded,_that.travelerCountUsed,_that.isTravelerCountAssumed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CostEstimateDto implements CostEstimateDto {
  const _CostEstimateDto({required this.totalVnd, this.isOverBudget = false, this.overBudgetVnd = 0, this.isIncomplete = false, this.excludesIntercityTransport = false,  List<String> notIncluded = const <String>[], required this.travelerCountUsed, this.isTravelerCountAssumed = false}): _notIncluded = notIncluded;
  factory _CostEstimateDto.fromJson(Map<String, dynamic> json) => _$CostEstimateDtoFromJson(json);

@override final  int totalVnd;
@override@JsonKey() final  bool isOverBudget;
@override@JsonKey() final  int overBudgetVnd;
@override@JsonKey() final  bool isIncomplete;
@override@JsonKey() final  bool excludesIntercityTransport;
 final  List<String> _notIncluded;
@override@JsonKey() List<String> get notIncluded {
  if (_notIncluded is EqualUnmodifiableListView) return _notIncluded;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notIncluded);
}

@override final  int travelerCountUsed;
@override@JsonKey() final  bool isTravelerCountAssumed;

/// Create a copy of CostEstimateDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CostEstimateDtoCopyWith<_CostEstimateDto> get copyWith => __$CostEstimateDtoCopyWithImpl<_CostEstimateDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CostEstimateDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CostEstimateDto&&(identical(other.totalVnd, totalVnd) || other.totalVnd == totalVnd)&&(identical(other.isOverBudget, isOverBudget) || other.isOverBudget == isOverBudget)&&(identical(other.overBudgetVnd, overBudgetVnd) || other.overBudgetVnd == overBudgetVnd)&&(identical(other.isIncomplete, isIncomplete) || other.isIncomplete == isIncomplete)&&(identical(other.excludesIntercityTransport, excludesIntercityTransport) || other.excludesIntercityTransport == excludesIntercityTransport)&&const DeepCollectionEquality().equals(other.notIncluded, _notIncluded)&&(identical(other.travelerCountUsed, travelerCountUsed) || other.travelerCountUsed == travelerCountUsed)&&(identical(other.isTravelerCountAssumed, isTravelerCountAssumed) || other.isTravelerCountAssumed == isTravelerCountAssumed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,totalVnd,isOverBudget,overBudgetVnd,isIncomplete,excludesIntercityTransport,const DeepCollectionEquality().hash(_notIncluded),travelerCountUsed,isTravelerCountAssumed);
}

@override
String toString() {
    return 'CostEstimateDto(totalVnd: $totalVnd, isOverBudget: $isOverBudget, overBudgetVnd: $overBudgetVnd, isIncomplete: $isIncomplete, excludesIntercityTransport: $excludesIntercityTransport, notIncluded: $notIncluded, travelerCountUsed: $travelerCountUsed, isTravelerCountAssumed: $isTravelerCountAssumed)';
}


}

/// @nodoc
abstract mixin class _$CostEstimateDtoCopyWith<$Res> implements $CostEstimateDtoCopyWith<$Res> {
  factory _$CostEstimateDtoCopyWith(_CostEstimateDto value, $Res Function(_CostEstimateDto) _then) = __$CostEstimateDtoCopyWithImpl;
@override @useResult
$Res call({
 int totalVnd, bool isOverBudget, int overBudgetVnd, bool isIncomplete, bool excludesIntercityTransport, List<String> notIncluded, int travelerCountUsed, bool isTravelerCountAssumed
});




}
/// @nodoc
class __$CostEstimateDtoCopyWithImpl<$Res>
    implements _$CostEstimateDtoCopyWith<$Res> {
  __$CostEstimateDtoCopyWithImpl(this._self, this._then);

  final _CostEstimateDto _self;
  final $Res Function(_CostEstimateDto) _then;

/// Create a copy of CostEstimateDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalVnd = null,Object? isOverBudget = null,Object? overBudgetVnd = null,Object? isIncomplete = null,Object? excludesIntercityTransport = null,Object? notIncluded = null,Object? travelerCountUsed = null,Object? isTravelerCountAssumed = null,}) {
  return _then(_CostEstimateDto(
totalVnd: null == totalVnd ? _self.totalVnd : totalVnd // ignore: cast_nullable_to_non_nullable
as int,isOverBudget: null == isOverBudget ? _self.isOverBudget : isOverBudget // ignore: cast_nullable_to_non_nullable
as bool,overBudgetVnd: null == overBudgetVnd ? _self.overBudgetVnd : overBudgetVnd // ignore: cast_nullable_to_non_nullable
as int,isIncomplete: null == isIncomplete ? _self.isIncomplete : isIncomplete // ignore: cast_nullable_to_non_nullable
as bool,excludesIntercityTransport: null == excludesIntercityTransport ? _self.excludesIntercityTransport : excludesIntercityTransport // ignore: cast_nullable_to_non_nullable
as bool,notIncluded: null == notIncluded ? _self._notIncluded : notIncluded // ignore: cast_nullable_to_non_nullable
as List<String>,travelerCountUsed: null == travelerCountUsed ? _self.travelerCountUsed : travelerCountUsed // ignore: cast_nullable_to_non_nullable
as int,isTravelerCountAssumed: null == isTravelerCountAssumed ? _self.isTravelerCountAssumed : isTravelerCountAssumed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$PlanOptionDto {

 String get id; String get jobId; int get rank; String get kind; List<PlanViolationDto> get violations; int get calendarDays; List<PlanDayDto> get days; CostEstimateDto get costEstimate;
/// Create a copy of PlanOptionDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanOptionDtoCopyWith<PlanOptionDto> get copyWith => _$PlanOptionDtoCopyWithImpl<PlanOptionDto>(this as PlanOptionDto, _$identity);

  /// Serializes this PlanOptionDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlanOptionDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanOptionDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.jobId, _this.jobId) || other.jobId == _this.jobId)&&(identical(other.rank, _this.rank) || other.rank == _this.rank)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&const DeepCollectionEquality().equals(other.violations, _this.violations)&&(identical(other.calendarDays, _this.calendarDays) || other.calendarDays == _this.calendarDays)&&const DeepCollectionEquality().equals(other.days, _this.days)&&(identical(other.costEstimate, _this.costEstimate) || other.costEstimate == _this.costEstimate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlanOptionDto;
  return Object.hash(runtimeType,_this.id,_this.jobId,_this.rank,_this.kind,const DeepCollectionEquality().hash(_this.violations),_this.calendarDays,const DeepCollectionEquality().hash(_this.days),_this.costEstimate);
}

@override
String toString() {
  final _this = this as PlanOptionDto;
  return 'PlanOptionDto(id: ${_this.id}, jobId: ${_this.jobId}, rank: ${_this.rank}, kind: ${_this.kind}, violations: ${_this.violations}, calendarDays: ${_this.calendarDays}, days: ${_this.days}, costEstimate: ${_this.costEstimate})';
}


}

/// @nodoc
abstract mixin class $PlanOptionDtoCopyWith<$Res>  {
  factory $PlanOptionDtoCopyWith(PlanOptionDto value, $Res Function(PlanOptionDto) _then) = _$PlanOptionDtoCopyWithImpl;
@useResult
$Res call({
 String id, String jobId, int rank, String kind, List<PlanViolationDto> violations, int calendarDays, List<PlanDayDto> days, CostEstimateDto costEstimate
});


$CostEstimateDtoCopyWith<$Res> get costEstimate;

}
/// @nodoc
class _$PlanOptionDtoCopyWithImpl<$Res>
    implements $PlanOptionDtoCopyWith<$Res> {
  _$PlanOptionDtoCopyWithImpl(this._self, this._then);

  final PlanOptionDto _self;
  final $Res Function(PlanOptionDto) _then;

/// Create a copy of PlanOptionDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? jobId = null,Object? rank = null,Object? kind = null,Object? violations = null,Object? calendarDays = null,Object? days = null,Object? costEstimate = null,}) {
  return _then(PlanOptionDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,jobId: null == jobId ? _self.jobId : jobId // ignore: cast_nullable_to_non_nullable
as String,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,violations: null == violations ? _self.violations : violations // ignore: cast_nullable_to_non_nullable
as List<PlanViolationDto>,calendarDays: null == calendarDays ? _self.calendarDays : calendarDays // ignore: cast_nullable_to_non_nullable
as int,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<PlanDayDto>,costEstimate: null == costEstimate ? _self.costEstimate : costEstimate // ignore: cast_nullable_to_non_nullable
as CostEstimateDto,
  ));
}
/// Create a copy of PlanOptionDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CostEstimateDtoCopyWith<$Res> get costEstimate {
  
  return $CostEstimateDtoCopyWith<$Res>(_self.costEstimate, (value) {
    return _then(_self.copyWith(costEstimate: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlanOptionDto].
extension PlanOptionDtoPatterns on PlanOptionDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanOptionDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanOptionDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanOptionDto value)  $default,){
final _that = this;
switch (_that) {
case _PlanOptionDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanOptionDto value)?  $default,){
final _that = this;
switch (_that) {
case _PlanOptionDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String jobId,  int rank,  String kind,  List<PlanViolationDto> violations,  int calendarDays,  List<PlanDayDto> days,  CostEstimateDto costEstimate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanOptionDto() when $default != null:
return $default(_that.id,_that.jobId,_that.rank,_that.kind,_that.violations,_that.calendarDays,_that.days,_that.costEstimate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String jobId,  int rank,  String kind,  List<PlanViolationDto> violations,  int calendarDays,  List<PlanDayDto> days,  CostEstimateDto costEstimate)  $default,) {final _that = this;
switch (_that) {
case _PlanOptionDto():
return $default(_that.id,_that.jobId,_that.rank,_that.kind,_that.violations,_that.calendarDays,_that.days,_that.costEstimate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String jobId,  int rank,  String kind,  List<PlanViolationDto> violations,  int calendarDays,  List<PlanDayDto> days,  CostEstimateDto costEstimate)?  $default,) {final _that = this;
switch (_that) {
case _PlanOptionDto() when $default != null:
return $default(_that.id,_that.jobId,_that.rank,_that.kind,_that.violations,_that.calendarDays,_that.days,_that.costEstimate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlanOptionDto implements PlanOptionDto {
  const _PlanOptionDto({required this.id, required this.jobId, required this.rank, required this.kind,  List<PlanViolationDto> violations = const <PlanViolationDto>[], required this.calendarDays,  List<PlanDayDto> days = const <PlanDayDto>[], required this.costEstimate}): _violations = violations,_days = days;
  factory _PlanOptionDto.fromJson(Map<String, dynamic> json) => _$PlanOptionDtoFromJson(json);

@override final  String id;
@override final  String jobId;
@override final  int rank;
@override final  String kind;
 final  List<PlanViolationDto> _violations;
@override@JsonKey() List<PlanViolationDto> get violations {
  if (_violations is EqualUnmodifiableListView) return _violations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_violations);
}

@override final  int calendarDays;
 final  List<PlanDayDto> _days;
@override@JsonKey() List<PlanDayDto> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}

@override final  CostEstimateDto costEstimate;

/// Create a copy of PlanOptionDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanOptionDtoCopyWith<_PlanOptionDto> get copyWith => __$PlanOptionDtoCopyWithImpl<_PlanOptionDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanOptionDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanOptionDto&&(identical(other.id, id) || other.id == id)&&(identical(other.jobId, jobId) || other.jobId == jobId)&&(identical(other.rank, rank) || other.rank == rank)&&(identical(other.kind, kind) || other.kind == kind)&&const DeepCollectionEquality().equals(other.violations, _violations)&&(identical(other.calendarDays, calendarDays) || other.calendarDays == calendarDays)&&const DeepCollectionEquality().equals(other.days, _days)&&(identical(other.costEstimate, costEstimate) || other.costEstimate == costEstimate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,jobId,rank,kind,const DeepCollectionEquality().hash(_violations),calendarDays,const DeepCollectionEquality().hash(_days),costEstimate);
}

@override
String toString() {
    return 'PlanOptionDto(id: $id, jobId: $jobId, rank: $rank, kind: $kind, violations: $violations, calendarDays: $calendarDays, days: $days, costEstimate: $costEstimate)';
}


}

/// @nodoc
abstract mixin class _$PlanOptionDtoCopyWith<$Res> implements $PlanOptionDtoCopyWith<$Res> {
  factory _$PlanOptionDtoCopyWith(_PlanOptionDto value, $Res Function(_PlanOptionDto) _then) = __$PlanOptionDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String jobId, int rank, String kind, List<PlanViolationDto> violations, int calendarDays, List<PlanDayDto> days, CostEstimateDto costEstimate
});


@override $CostEstimateDtoCopyWith<$Res> get costEstimate;

}
/// @nodoc
class __$PlanOptionDtoCopyWithImpl<$Res>
    implements _$PlanOptionDtoCopyWith<$Res> {
  __$PlanOptionDtoCopyWithImpl(this._self, this._then);

  final _PlanOptionDto _self;
  final $Res Function(_PlanOptionDto) _then;

/// Create a copy of PlanOptionDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? jobId = null,Object? rank = null,Object? kind = null,Object? violations = null,Object? calendarDays = null,Object? days = null,Object? costEstimate = null,}) {
  return _then(_PlanOptionDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,jobId: null == jobId ? _self.jobId : jobId // ignore: cast_nullable_to_non_nullable
as String,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,violations: null == violations ? _self._violations : violations // ignore: cast_nullable_to_non_nullable
as List<PlanViolationDto>,calendarDays: null == calendarDays ? _self.calendarDays : calendarDays // ignore: cast_nullable_to_non_nullable
as int,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<PlanDayDto>,costEstimate: null == costEstimate ? _self.costEstimate : costEstimate // ignore: cast_nullable_to_non_nullable
as CostEstimateDto,
  ));
}

/// Create a copy of PlanOptionDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CostEstimateDtoCopyWith<$Res> get costEstimate {
  
  return $CostEstimateDtoCopyWith<$Res>(_self.costEstimate, (value) {
    return _then(_self.copyWith(costEstimate: value));
  });
}
}

// dart format on
