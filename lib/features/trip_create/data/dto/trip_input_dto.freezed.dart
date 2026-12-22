// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trip_input_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TripInputDto {

 List<String> get destinationIds; String get startDate; String get endDate; int get budgetVnd; String? get departureTime; String? get returnTime; int? get travelerCount; List<String>? get interests; String? get preferredTransport; String? get intercityTransport;
/// Create a copy of TripInputDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripInputDtoCopyWith<TripInputDto> get copyWith => _$TripInputDtoCopyWithImpl<TripInputDto>(this as TripInputDto, _$identity);

  /// Serializes this TripInputDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripInputDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripInputDto&&const DeepCollectionEquality().equals(other.destinationIds, _this.destinationIds)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.budgetVnd, _this.budgetVnd) || other.budgetVnd == _this.budgetVnd)&&(identical(other.departureTime, _this.departureTime) || other.departureTime == _this.departureTime)&&(identical(other.returnTime, _this.returnTime) || other.returnTime == _this.returnTime)&&(identical(other.travelerCount, _this.travelerCount) || other.travelerCount == _this.travelerCount)&&const DeepCollectionEquality().equals(other.interests, _this.interests)&&(identical(other.preferredTransport, _this.preferredTransport) || other.preferredTransport == _this.preferredTransport)&&(identical(other.intercityTransport, _this.intercityTransport) || other.intercityTransport == _this.intercityTransport));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripInputDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.destinationIds),_this.startDate,_this.endDate,_this.budgetVnd,_this.departureTime,_this.returnTime,_this.travelerCount,const DeepCollectionEquality().hash(_this.interests),_this.preferredTransport,_this.intercityTransport);
}

@override
String toString() {
  final _this = this as TripInputDto;
  return 'TripInputDto(destinationIds: ${_this.destinationIds}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, budgetVnd: ${_this.budgetVnd}, departureTime: ${_this.departureTime}, returnTime: ${_this.returnTime}, travelerCount: ${_this.travelerCount}, interests: ${_this.interests}, preferredTransport: ${_this.preferredTransport}, intercityTransport: ${_this.intercityTransport})';
}


}

/// @nodoc
abstract mixin class $TripInputDtoCopyWith<$Res>  {
  factory $TripInputDtoCopyWith(TripInputDto value, $Res Function(TripInputDto) _then) = _$TripInputDtoCopyWithImpl;
@useResult
$Res call({
 List<String> destinationIds, String startDate, String endDate, int budgetVnd, String? departureTime, String? returnTime, int? travelerCount, List<String>? interests, String? preferredTransport, String? intercityTransport
});




}
/// @nodoc
class _$TripInputDtoCopyWithImpl<$Res>
    implements $TripInputDtoCopyWith<$Res> {
  _$TripInputDtoCopyWithImpl(this._self, this._then);

  final TripInputDto _self;
  final $Res Function(TripInputDto) _then;

/// Create a copy of TripInputDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? destinationIds = null,Object? startDate = null,Object? endDate = null,Object? budgetVnd = null,Object? departureTime = freezed,Object? returnTime = freezed,Object? travelerCount = freezed,Object? interests = freezed,Object? preferredTransport = freezed,Object? intercityTransport = freezed,}) {
  return _then(TripInputDto(
destinationIds: null == destinationIds ? _self.destinationIds : destinationIds // ignore: cast_nullable_to_non_nullable
as List<String>,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String,budgetVnd: null == budgetVnd ? _self.budgetVnd : budgetVnd // ignore: cast_nullable_to_non_nullable
as int,departureTime: freezed == departureTime ? _self.departureTime : departureTime // ignore: cast_nullable_to_non_nullable
as String?,returnTime: freezed == returnTime ? _self.returnTime : returnTime // ignore: cast_nullable_to_non_nullable
as String?,travelerCount: freezed == travelerCount ? _self.travelerCount : travelerCount // ignore: cast_nullable_to_non_nullable
as int?,interests: freezed == interests ? _self.interests : interests // ignore: cast_nullable_to_non_nullable
as List<String>?,preferredTransport: freezed == preferredTransport ? _self.preferredTransport : preferredTransport // ignore: cast_nullable_to_non_nullable
as String?,intercityTransport: freezed == intercityTransport ? _self.intercityTransport : intercityTransport // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TripInputDto].
extension TripInputDtoPatterns on TripInputDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripInputDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripInputDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripInputDto value)  $default,){
final _that = this;
switch (_that) {
case _TripInputDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripInputDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripInputDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> destinationIds,  String startDate,  String endDate,  int budgetVnd,  String? departureTime,  String? returnTime,  int? travelerCount,  List<String>? interests,  String? preferredTransport,  String? intercityTransport)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripInputDto() when $default != null:
return $default(_that.destinationIds,_that.startDate,_that.endDate,_that.budgetVnd,_that.departureTime,_that.returnTime,_that.travelerCount,_that.interests,_that.preferredTransport,_that.intercityTransport);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> destinationIds,  String startDate,  String endDate,  int budgetVnd,  String? departureTime,  String? returnTime,  int? travelerCount,  List<String>? interests,  String? preferredTransport,  String? intercityTransport)  $default,) {final _that = this;
switch (_that) {
case _TripInputDto():
return $default(_that.destinationIds,_that.startDate,_that.endDate,_that.budgetVnd,_that.departureTime,_that.returnTime,_that.travelerCount,_that.interests,_that.preferredTransport,_that.intercityTransport);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> destinationIds,  String startDate,  String endDate,  int budgetVnd,  String? departureTime,  String? returnTime,  int? travelerCount,  List<String>? interests,  String? preferredTransport,  String? intercityTransport)?  $default,) {final _that = this;
switch (_that) {
case _TripInputDto() when $default != null:
return $default(_that.destinationIds,_that.startDate,_that.endDate,_that.budgetVnd,_that.departureTime,_that.returnTime,_that.travelerCount,_that.interests,_that.preferredTransport,_that.intercityTransport);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripInputDto implements TripInputDto {
  const _TripInputDto({required  List<String> destinationIds, required this.startDate, required this.endDate, required this.budgetVnd, this.departureTime, this.returnTime, this.travelerCount,  List<String>? interests, this.preferredTransport, this.intercityTransport}): _destinationIds = destinationIds,_interests = interests;
  factory _TripInputDto.fromJson(Map<String, dynamic> json) => _$TripInputDtoFromJson(json);

 final  List<String> _destinationIds;
@override List<String> get destinationIds {
  if (_destinationIds is EqualUnmodifiableListView) return _destinationIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_destinationIds);
}

@override final  String startDate;
@override final  String endDate;
@override final  int budgetVnd;
@override final  String? departureTime;
@override final  String? returnTime;
@override final  int? travelerCount;
 final  List<String>? _interests;
@override List<String>? get interests {
  final value = _interests;
  if (value == null) return null;
  if (_interests is EqualUnmodifiableListView) return _interests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? preferredTransport;
@override final  String? intercityTransport;

/// Create a copy of TripInputDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripInputDtoCopyWith<_TripInputDto> get copyWith => __$TripInputDtoCopyWithImpl<_TripInputDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripInputDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripInputDto&&const DeepCollectionEquality().equals(other.destinationIds, _destinationIds)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.budgetVnd, budgetVnd) || other.budgetVnd == budgetVnd)&&(identical(other.departureTime, departureTime) || other.departureTime == departureTime)&&(identical(other.returnTime, returnTime) || other.returnTime == returnTime)&&(identical(other.travelerCount, travelerCount) || other.travelerCount == travelerCount)&&const DeepCollectionEquality().equals(other.interests, _interests)&&(identical(other.preferredTransport, preferredTransport) || other.preferredTransport == preferredTransport)&&(identical(other.intercityTransport, intercityTransport) || other.intercityTransport == intercityTransport));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_destinationIds),startDate,endDate,budgetVnd,departureTime,returnTime,travelerCount,const DeepCollectionEquality().hash(_interests),preferredTransport,intercityTransport);
}

@override
String toString() {
    return 'TripInputDto(destinationIds: $destinationIds, startDate: $startDate, endDate: $endDate, budgetVnd: $budgetVnd, departureTime: $departureTime, returnTime: $returnTime, travelerCount: $travelerCount, interests: $interests, preferredTransport: $preferredTransport, intercityTransport: $intercityTransport)';
}


}

/// @nodoc
abstract mixin class _$TripInputDtoCopyWith<$Res> implements $TripInputDtoCopyWith<$Res> {
  factory _$TripInputDtoCopyWith(_TripInputDto value, $Res Function(_TripInputDto) _then) = __$TripInputDtoCopyWithImpl;
@override @useResult
$Res call({
 List<String> destinationIds, String startDate, String endDate, int budgetVnd, String? departureTime, String? returnTime, int? travelerCount, List<String>? interests, String? preferredTransport, String? intercityTransport
});




}
/// @nodoc
class __$TripInputDtoCopyWithImpl<$Res>
    implements _$TripInputDtoCopyWith<$Res> {
  __$TripInputDtoCopyWithImpl(this._self, this._then);

  final _TripInputDto _self;
  final $Res Function(_TripInputDto) _then;

/// Create a copy of TripInputDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? destinationIds = null,Object? startDate = null,Object? endDate = null,Object? budgetVnd = null,Object? departureTime = freezed,Object? returnTime = freezed,Object? travelerCount = freezed,Object? interests = freezed,Object? preferredTransport = freezed,Object? intercityTransport = freezed,}) {
  return _then(_TripInputDto(
destinationIds: null == destinationIds ? _self._destinationIds : destinationIds // ignore: cast_nullable_to_non_nullable
as List<String>,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String,budgetVnd: null == budgetVnd ? _self.budgetVnd : budgetVnd // ignore: cast_nullable_to_non_nullable
as int,departureTime: freezed == departureTime ? _self.departureTime : departureTime // ignore: cast_nullable_to_non_nullable
as String?,returnTime: freezed == returnTime ? _self.returnTime : returnTime // ignore: cast_nullable_to_non_nullable
as String?,travelerCount: freezed == travelerCount ? _self.travelerCount : travelerCount // ignore: cast_nullable_to_non_nullable
as int?,interests: freezed == interests ? _self._interests : interests // ignore: cast_nullable_to_non_nullable
as List<String>?,preferredTransport: freezed == preferredTransport ? _self.preferredTransport : preferredTransport // ignore: cast_nullable_to_non_nullable
as String?,intercityTransport: freezed == intercityTransport ? _self.intercityTransport : intercityTransport // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$TripCreatedDto {

 String get id; int get version;
/// Create a copy of TripCreatedDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripCreatedDtoCopyWith<TripCreatedDto> get copyWith => _$TripCreatedDtoCopyWithImpl<TripCreatedDto>(this as TripCreatedDto, _$identity);

  /// Serializes this TripCreatedDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripCreatedDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripCreatedDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.version, _this.version) || other.version == _this.version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripCreatedDto;
  return Object.hash(runtimeType,_this.id,_this.version);
}

@override
String toString() {
  final _this = this as TripCreatedDto;
  return 'TripCreatedDto(id: ${_this.id}, version: ${_this.version})';
}


}

/// @nodoc
abstract mixin class $TripCreatedDtoCopyWith<$Res>  {
  factory $TripCreatedDtoCopyWith(TripCreatedDto value, $Res Function(TripCreatedDto) _then) = _$TripCreatedDtoCopyWithImpl;
@useResult
$Res call({
 String id, int version
});




}
/// @nodoc
class _$TripCreatedDtoCopyWithImpl<$Res>
    implements $TripCreatedDtoCopyWith<$Res> {
  _$TripCreatedDtoCopyWithImpl(this._self, this._then);

  final TripCreatedDto _self;
  final $Res Function(TripCreatedDto) _then;

/// Create a copy of TripCreatedDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? version = null,}) {
  return _then(TripCreatedDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TripCreatedDto].
extension TripCreatedDtoPatterns on TripCreatedDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripCreatedDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripCreatedDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripCreatedDto value)  $default,){
final _that = this;
switch (_that) {
case _TripCreatedDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripCreatedDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripCreatedDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int version)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripCreatedDto() when $default != null:
return $default(_that.id,_that.version);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int version)  $default,) {final _that = this;
switch (_that) {
case _TripCreatedDto():
return $default(_that.id,_that.version);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int version)?  $default,) {final _that = this;
switch (_that) {
case _TripCreatedDto() when $default != null:
return $default(_that.id,_that.version);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripCreatedDto implements TripCreatedDto {
  const _TripCreatedDto({required this.id, required this.version});
  factory _TripCreatedDto.fromJson(Map<String, dynamic> json) => _$TripCreatedDtoFromJson(json);

@override final  String id;
@override final  int version;

/// Create a copy of TripCreatedDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripCreatedDtoCopyWith<_TripCreatedDto> get copyWith => __$TripCreatedDtoCopyWithImpl<_TripCreatedDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripCreatedDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripCreatedDto&&(identical(other.id, id) || other.id == id)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,version);
}

@override
String toString() {
    return 'TripCreatedDto(id: $id, version: $version)';
}


}

/// @nodoc
abstract mixin class _$TripCreatedDtoCopyWith<$Res> implements $TripCreatedDtoCopyWith<$Res> {
  factory _$TripCreatedDtoCopyWith(_TripCreatedDto value, $Res Function(_TripCreatedDto) _then) = __$TripCreatedDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, int version
});




}
/// @nodoc
class __$TripCreatedDtoCopyWithImpl<$Res>
    implements _$TripCreatedDtoCopyWith<$Res> {
  __$TripCreatedDtoCopyWithImpl(this._self, this._then);

  final _TripCreatedDto _self;
  final $Res Function(_TripCreatedDto) _then;

/// Create a copy of TripCreatedDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? version = null,}) {
  return _then(_TripCreatedDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
