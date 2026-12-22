// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'travel_profile_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TravelProfileDto {

 int? get age; List<String>? get interests; String? get travelStyle; int? get usualBudgetVnd; String? get preferredTransport;
/// Create a copy of TravelProfileDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TravelProfileDtoCopyWith<TravelProfileDto> get copyWith => _$TravelProfileDtoCopyWithImpl<TravelProfileDto>(this as TravelProfileDto, _$identity);

  /// Serializes this TravelProfileDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TravelProfileDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TravelProfileDto&&(identical(other.age, _this.age) || other.age == _this.age)&&const DeepCollectionEquality().equals(other.interests, _this.interests)&&(identical(other.travelStyle, _this.travelStyle) || other.travelStyle == _this.travelStyle)&&(identical(other.usualBudgetVnd, _this.usualBudgetVnd) || other.usualBudgetVnd == _this.usualBudgetVnd)&&(identical(other.preferredTransport, _this.preferredTransport) || other.preferredTransport == _this.preferredTransport));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TravelProfileDto;
  return Object.hash(runtimeType,_this.age,const DeepCollectionEquality().hash(_this.interests),_this.travelStyle,_this.usualBudgetVnd,_this.preferredTransport);
}

@override
String toString() {
  final _this = this as TravelProfileDto;
  return 'TravelProfileDto(age: ${_this.age}, interests: ${_this.interests}, travelStyle: ${_this.travelStyle}, usualBudgetVnd: ${_this.usualBudgetVnd}, preferredTransport: ${_this.preferredTransport})';
}


}

/// @nodoc
abstract mixin class $TravelProfileDtoCopyWith<$Res>  {
  factory $TravelProfileDtoCopyWith(TravelProfileDto value, $Res Function(TravelProfileDto) _then) = _$TravelProfileDtoCopyWithImpl;
@useResult
$Res call({
 int? age, List<String>? interests, String? travelStyle, int? usualBudgetVnd, String? preferredTransport
});




}
/// @nodoc
class _$TravelProfileDtoCopyWithImpl<$Res>
    implements $TravelProfileDtoCopyWith<$Res> {
  _$TravelProfileDtoCopyWithImpl(this._self, this._then);

  final TravelProfileDto _self;
  final $Res Function(TravelProfileDto) _then;

/// Create a copy of TravelProfileDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? age = freezed,Object? interests = freezed,Object? travelStyle = freezed,Object? usualBudgetVnd = freezed,Object? preferredTransport = freezed,}) {
  return _then(TravelProfileDto(
age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int?,interests: freezed == interests ? _self.interests : interests // ignore: cast_nullable_to_non_nullable
as List<String>?,travelStyle: freezed == travelStyle ? _self.travelStyle : travelStyle // ignore: cast_nullable_to_non_nullable
as String?,usualBudgetVnd: freezed == usualBudgetVnd ? _self.usualBudgetVnd : usualBudgetVnd // ignore: cast_nullable_to_non_nullable
as int?,preferredTransport: freezed == preferredTransport ? _self.preferredTransport : preferredTransport // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TravelProfileDto].
extension TravelProfileDtoPatterns on TravelProfileDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TravelProfileDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TravelProfileDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TravelProfileDto value)  $default,){
final _that = this;
switch (_that) {
case _TravelProfileDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TravelProfileDto value)?  $default,){
final _that = this;
switch (_that) {
case _TravelProfileDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? age,  List<String>? interests,  String? travelStyle,  int? usualBudgetVnd,  String? preferredTransport)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TravelProfileDto() when $default != null:
return $default(_that.age,_that.interests,_that.travelStyle,_that.usualBudgetVnd,_that.preferredTransport);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? age,  List<String>? interests,  String? travelStyle,  int? usualBudgetVnd,  String? preferredTransport)  $default,) {final _that = this;
switch (_that) {
case _TravelProfileDto():
return $default(_that.age,_that.interests,_that.travelStyle,_that.usualBudgetVnd,_that.preferredTransport);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? age,  List<String>? interests,  String? travelStyle,  int? usualBudgetVnd,  String? preferredTransport)?  $default,) {final _that = this;
switch (_that) {
case _TravelProfileDto() when $default != null:
return $default(_that.age,_that.interests,_that.travelStyle,_that.usualBudgetVnd,_that.preferredTransport);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TravelProfileDto implements TravelProfileDto {
  const _TravelProfileDto({this.age,  List<String>? interests, this.travelStyle, this.usualBudgetVnd, this.preferredTransport}): _interests = interests;
  factory _TravelProfileDto.fromJson(Map<String, dynamic> json) => _$TravelProfileDtoFromJson(json);

@override final  int? age;
 final  List<String>? _interests;
@override List<String>? get interests {
  final value = _interests;
  if (value == null) return null;
  if (_interests is EqualUnmodifiableListView) return _interests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? travelStyle;
@override final  int? usualBudgetVnd;
@override final  String? preferredTransport;

/// Create a copy of TravelProfileDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TravelProfileDtoCopyWith<_TravelProfileDto> get copyWith => __$TravelProfileDtoCopyWithImpl<_TravelProfileDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TravelProfileDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TravelProfileDto&&(identical(other.age, age) || other.age == age)&&const DeepCollectionEquality().equals(other.interests, _interests)&&(identical(other.travelStyle, travelStyle) || other.travelStyle == travelStyle)&&(identical(other.usualBudgetVnd, usualBudgetVnd) || other.usualBudgetVnd == usualBudgetVnd)&&(identical(other.preferredTransport, preferredTransport) || other.preferredTransport == preferredTransport));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,age,const DeepCollectionEquality().hash(_interests),travelStyle,usualBudgetVnd,preferredTransport);
}

@override
String toString() {
    return 'TravelProfileDto(age: $age, interests: $interests, travelStyle: $travelStyle, usualBudgetVnd: $usualBudgetVnd, preferredTransport: $preferredTransport)';
}


}

/// @nodoc
abstract mixin class _$TravelProfileDtoCopyWith<$Res> implements $TravelProfileDtoCopyWith<$Res> {
  factory _$TravelProfileDtoCopyWith(_TravelProfileDto value, $Res Function(_TravelProfileDto) _then) = __$TravelProfileDtoCopyWithImpl;
@override @useResult
$Res call({
 int? age, List<String>? interests, String? travelStyle, int? usualBudgetVnd, String? preferredTransport
});




}
/// @nodoc
class __$TravelProfileDtoCopyWithImpl<$Res>
    implements _$TravelProfileDtoCopyWith<$Res> {
  __$TravelProfileDtoCopyWithImpl(this._self, this._then);

  final _TravelProfileDto _self;
  final $Res Function(_TravelProfileDto) _then;

/// Create a copy of TravelProfileDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? age = freezed,Object? interests = freezed,Object? travelStyle = freezed,Object? usualBudgetVnd = freezed,Object? preferredTransport = freezed,}) {
  return _then(_TravelProfileDto(
age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int?,interests: freezed == interests ? _self._interests : interests // ignore: cast_nullable_to_non_nullable
as List<String>?,travelStyle: freezed == travelStyle ? _self.travelStyle : travelStyle // ignore: cast_nullable_to_non_nullable
as String?,usualBudgetVnd: freezed == usualBudgetVnd ? _self.usualBudgetVnd : usualBudgetVnd // ignore: cast_nullable_to_non_nullable
as int?,preferredTransport: freezed == preferredTransport ? _self.preferredTransport : preferredTransport // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
