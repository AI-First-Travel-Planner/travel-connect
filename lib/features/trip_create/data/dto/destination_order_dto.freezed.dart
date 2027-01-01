// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'destination_order_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DestinationOrderDto {

 String get status; List<String>? get suggestedOrder; int? get inputTotalTravelMinutes; int? get suggestedTotalTravelMinutes; List<DestinationLegDto>? get inputLegs; List<DestinationLegDto>? get suggestedLegs;
/// Create a copy of DestinationOrderDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DestinationOrderDtoCopyWith<DestinationOrderDto> get copyWith => _$DestinationOrderDtoCopyWithImpl<DestinationOrderDto>(this as DestinationOrderDto, _$identity);

  /// Serializes this DestinationOrderDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DestinationOrderDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DestinationOrderDto&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.suggestedOrder, _this.suggestedOrder)&&(identical(other.inputTotalTravelMinutes, _this.inputTotalTravelMinutes) || other.inputTotalTravelMinutes == _this.inputTotalTravelMinutes)&&(identical(other.suggestedTotalTravelMinutes, _this.suggestedTotalTravelMinutes) || other.suggestedTotalTravelMinutes == _this.suggestedTotalTravelMinutes)&&const DeepCollectionEquality().equals(other.inputLegs, _this.inputLegs)&&const DeepCollectionEquality().equals(other.suggestedLegs, _this.suggestedLegs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DestinationOrderDto;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.suggestedOrder),_this.inputTotalTravelMinutes,_this.suggestedTotalTravelMinutes,const DeepCollectionEquality().hash(_this.inputLegs),const DeepCollectionEquality().hash(_this.suggestedLegs));
}

@override
String toString() {
  final _this = this as DestinationOrderDto;
  return 'DestinationOrderDto(status: ${_this.status}, suggestedOrder: ${_this.suggestedOrder}, inputTotalTravelMinutes: ${_this.inputTotalTravelMinutes}, suggestedTotalTravelMinutes: ${_this.suggestedTotalTravelMinutes}, inputLegs: ${_this.inputLegs}, suggestedLegs: ${_this.suggestedLegs})';
}


}

/// @nodoc
abstract mixin class $DestinationOrderDtoCopyWith<$Res>  {
  factory $DestinationOrderDtoCopyWith(DestinationOrderDto value, $Res Function(DestinationOrderDto) _then) = _$DestinationOrderDtoCopyWithImpl;
@useResult
$Res call({
 String status, List<String>? suggestedOrder, int? inputTotalTravelMinutes, int? suggestedTotalTravelMinutes, List<DestinationLegDto>? inputLegs, List<DestinationLegDto>? suggestedLegs
});




}
/// @nodoc
class _$DestinationOrderDtoCopyWithImpl<$Res>
    implements $DestinationOrderDtoCopyWith<$Res> {
  _$DestinationOrderDtoCopyWithImpl(this._self, this._then);

  final DestinationOrderDto _self;
  final $Res Function(DestinationOrderDto) _then;

/// Create a copy of DestinationOrderDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? suggestedOrder = freezed,Object? inputTotalTravelMinutes = freezed,Object? suggestedTotalTravelMinutes = freezed,Object? inputLegs = freezed,Object? suggestedLegs = freezed,}) {
  return _then(DestinationOrderDto(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,suggestedOrder: freezed == suggestedOrder ? _self.suggestedOrder : suggestedOrder // ignore: cast_nullable_to_non_nullable
as List<String>?,inputTotalTravelMinutes: freezed == inputTotalTravelMinutes ? _self.inputTotalTravelMinutes : inputTotalTravelMinutes // ignore: cast_nullable_to_non_nullable
as int?,suggestedTotalTravelMinutes: freezed == suggestedTotalTravelMinutes ? _self.suggestedTotalTravelMinutes : suggestedTotalTravelMinutes // ignore: cast_nullable_to_non_nullable
as int?,inputLegs: freezed == inputLegs ? _self.inputLegs : inputLegs // ignore: cast_nullable_to_non_nullable
as List<DestinationLegDto>?,suggestedLegs: freezed == suggestedLegs ? _self.suggestedLegs : suggestedLegs // ignore: cast_nullable_to_non_nullable
as List<DestinationLegDto>?,
  ));
}

}


/// Adds pattern-matching-related methods to [DestinationOrderDto].
extension DestinationOrderDtoPatterns on DestinationOrderDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DestinationOrderDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DestinationOrderDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DestinationOrderDto value)  $default,){
final _that = this;
switch (_that) {
case _DestinationOrderDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DestinationOrderDto value)?  $default,){
final _that = this;
switch (_that) {
case _DestinationOrderDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String status,  List<String>? suggestedOrder,  int? inputTotalTravelMinutes,  int? suggestedTotalTravelMinutes,  List<DestinationLegDto>? inputLegs,  List<DestinationLegDto>? suggestedLegs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DestinationOrderDto() when $default != null:
return $default(_that.status,_that.suggestedOrder,_that.inputTotalTravelMinutes,_that.suggestedTotalTravelMinutes,_that.inputLegs,_that.suggestedLegs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String status,  List<String>? suggestedOrder,  int? inputTotalTravelMinutes,  int? suggestedTotalTravelMinutes,  List<DestinationLegDto>? inputLegs,  List<DestinationLegDto>? suggestedLegs)  $default,) {final _that = this;
switch (_that) {
case _DestinationOrderDto():
return $default(_that.status,_that.suggestedOrder,_that.inputTotalTravelMinutes,_that.suggestedTotalTravelMinutes,_that.inputLegs,_that.suggestedLegs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String status,  List<String>? suggestedOrder,  int? inputTotalTravelMinutes,  int? suggestedTotalTravelMinutes,  List<DestinationLegDto>? inputLegs,  List<DestinationLegDto>? suggestedLegs)?  $default,) {final _that = this;
switch (_that) {
case _DestinationOrderDto() when $default != null:
return $default(_that.status,_that.suggestedOrder,_that.inputTotalTravelMinutes,_that.suggestedTotalTravelMinutes,_that.inputLegs,_that.suggestedLegs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DestinationOrderDto implements DestinationOrderDto {
  const _DestinationOrderDto({required this.status,  List<String>? suggestedOrder, this.inputTotalTravelMinutes, this.suggestedTotalTravelMinutes,  List<DestinationLegDto>? inputLegs,  List<DestinationLegDto>? suggestedLegs}): _suggestedOrder = suggestedOrder,_inputLegs = inputLegs,_suggestedLegs = suggestedLegs;
  factory _DestinationOrderDto.fromJson(Map<String, dynamic> json) => _$DestinationOrderDtoFromJson(json);

@override final  String status;
 final  List<String>? _suggestedOrder;
@override List<String>? get suggestedOrder {
  final value = _suggestedOrder;
  if (value == null) return null;
  if (_suggestedOrder is EqualUnmodifiableListView) return _suggestedOrder;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  int? inputTotalTravelMinutes;
@override final  int? suggestedTotalTravelMinutes;
 final  List<DestinationLegDto>? _inputLegs;
@override List<DestinationLegDto>? get inputLegs {
  final value = _inputLegs;
  if (value == null) return null;
  if (_inputLegs is EqualUnmodifiableListView) return _inputLegs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<DestinationLegDto>? _suggestedLegs;
@override List<DestinationLegDto>? get suggestedLegs {
  final value = _suggestedLegs;
  if (value == null) return null;
  if (_suggestedLegs is EqualUnmodifiableListView) return _suggestedLegs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of DestinationOrderDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DestinationOrderDtoCopyWith<_DestinationOrderDto> get copyWith => __$DestinationOrderDtoCopyWithImpl<_DestinationOrderDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DestinationOrderDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DestinationOrderDto&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.suggestedOrder, _suggestedOrder)&&(identical(other.inputTotalTravelMinutes, inputTotalTravelMinutes) || other.inputTotalTravelMinutes == inputTotalTravelMinutes)&&(identical(other.suggestedTotalTravelMinutes, suggestedTotalTravelMinutes) || other.suggestedTotalTravelMinutes == suggestedTotalTravelMinutes)&&const DeepCollectionEquality().equals(other.inputLegs, _inputLegs)&&const DeepCollectionEquality().equals(other.suggestedLegs, _suggestedLegs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_suggestedOrder),inputTotalTravelMinutes,suggestedTotalTravelMinutes,const DeepCollectionEquality().hash(_inputLegs),const DeepCollectionEquality().hash(_suggestedLegs));
}

@override
String toString() {
    return 'DestinationOrderDto(status: $status, suggestedOrder: $suggestedOrder, inputTotalTravelMinutes: $inputTotalTravelMinutes, suggestedTotalTravelMinutes: $suggestedTotalTravelMinutes, inputLegs: $inputLegs, suggestedLegs: $suggestedLegs)';
}


}

/// @nodoc
abstract mixin class _$DestinationOrderDtoCopyWith<$Res> implements $DestinationOrderDtoCopyWith<$Res> {
  factory _$DestinationOrderDtoCopyWith(_DestinationOrderDto value, $Res Function(_DestinationOrderDto) _then) = __$DestinationOrderDtoCopyWithImpl;
@override @useResult
$Res call({
 String status, List<String>? suggestedOrder, int? inputTotalTravelMinutes, int? suggestedTotalTravelMinutes, List<DestinationLegDto>? inputLegs, List<DestinationLegDto>? suggestedLegs
});




}
/// @nodoc
class __$DestinationOrderDtoCopyWithImpl<$Res>
    implements _$DestinationOrderDtoCopyWith<$Res> {
  __$DestinationOrderDtoCopyWithImpl(this._self, this._then);

  final _DestinationOrderDto _self;
  final $Res Function(_DestinationOrderDto) _then;

/// Create a copy of DestinationOrderDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? suggestedOrder = freezed,Object? inputTotalTravelMinutes = freezed,Object? suggestedTotalTravelMinutes = freezed,Object? inputLegs = freezed,Object? suggestedLegs = freezed,}) {
  return _then(_DestinationOrderDto(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,suggestedOrder: freezed == suggestedOrder ? _self._suggestedOrder : suggestedOrder // ignore: cast_nullable_to_non_nullable
as List<String>?,inputTotalTravelMinutes: freezed == inputTotalTravelMinutes ? _self.inputTotalTravelMinutes : inputTotalTravelMinutes // ignore: cast_nullable_to_non_nullable
as int?,suggestedTotalTravelMinutes: freezed == suggestedTotalTravelMinutes ? _self.suggestedTotalTravelMinutes : suggestedTotalTravelMinutes // ignore: cast_nullable_to_non_nullable
as int?,inputLegs: freezed == inputLegs ? _self._inputLegs : inputLegs // ignore: cast_nullable_to_non_nullable
as List<DestinationLegDto>?,suggestedLegs: freezed == suggestedLegs ? _self._suggestedLegs : suggestedLegs // ignore: cast_nullable_to_non_nullable
as List<DestinationLegDto>?,
  ));
}


}


/// @nodoc
mixin _$DestinationLegDto {

 String? get fromDestinationId; String? get toDestinationId; int? get travelMinutes;
/// Create a copy of DestinationLegDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DestinationLegDtoCopyWith<DestinationLegDto> get copyWith => _$DestinationLegDtoCopyWithImpl<DestinationLegDto>(this as DestinationLegDto, _$identity);

  /// Serializes this DestinationLegDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DestinationLegDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DestinationLegDto&&(identical(other.fromDestinationId, _this.fromDestinationId) || other.fromDestinationId == _this.fromDestinationId)&&(identical(other.toDestinationId, _this.toDestinationId) || other.toDestinationId == _this.toDestinationId)&&(identical(other.travelMinutes, _this.travelMinutes) || other.travelMinutes == _this.travelMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DestinationLegDto;
  return Object.hash(runtimeType,_this.fromDestinationId,_this.toDestinationId,_this.travelMinutes);
}

@override
String toString() {
  final _this = this as DestinationLegDto;
  return 'DestinationLegDto(fromDestinationId: ${_this.fromDestinationId}, toDestinationId: ${_this.toDestinationId}, travelMinutes: ${_this.travelMinutes})';
}


}

/// @nodoc
abstract mixin class $DestinationLegDtoCopyWith<$Res>  {
  factory $DestinationLegDtoCopyWith(DestinationLegDto value, $Res Function(DestinationLegDto) _then) = _$DestinationLegDtoCopyWithImpl;
@useResult
$Res call({
 String? fromDestinationId, String? toDestinationId, int? travelMinutes
});




}
/// @nodoc
class _$DestinationLegDtoCopyWithImpl<$Res>
    implements $DestinationLegDtoCopyWith<$Res> {
  _$DestinationLegDtoCopyWithImpl(this._self, this._then);

  final DestinationLegDto _self;
  final $Res Function(DestinationLegDto) _then;

/// Create a copy of DestinationLegDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fromDestinationId = freezed,Object? toDestinationId = freezed,Object? travelMinutes = freezed,}) {
  return _then(DestinationLegDto(
fromDestinationId: freezed == fromDestinationId ? _self.fromDestinationId : fromDestinationId // ignore: cast_nullable_to_non_nullable
as String?,toDestinationId: freezed == toDestinationId ? _self.toDestinationId : toDestinationId // ignore: cast_nullable_to_non_nullable
as String?,travelMinutes: freezed == travelMinutes ? _self.travelMinutes : travelMinutes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [DestinationLegDto].
extension DestinationLegDtoPatterns on DestinationLegDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DestinationLegDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DestinationLegDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DestinationLegDto value)  $default,){
final _that = this;
switch (_that) {
case _DestinationLegDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DestinationLegDto value)?  $default,){
final _that = this;
switch (_that) {
case _DestinationLegDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? fromDestinationId,  String? toDestinationId,  int? travelMinutes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DestinationLegDto() when $default != null:
return $default(_that.fromDestinationId,_that.toDestinationId,_that.travelMinutes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? fromDestinationId,  String? toDestinationId,  int? travelMinutes)  $default,) {final _that = this;
switch (_that) {
case _DestinationLegDto():
return $default(_that.fromDestinationId,_that.toDestinationId,_that.travelMinutes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? fromDestinationId,  String? toDestinationId,  int? travelMinutes)?  $default,) {final _that = this;
switch (_that) {
case _DestinationLegDto() when $default != null:
return $default(_that.fromDestinationId,_that.toDestinationId,_that.travelMinutes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DestinationLegDto implements DestinationLegDto {
  const _DestinationLegDto({this.fromDestinationId, this.toDestinationId, this.travelMinutes});
  factory _DestinationLegDto.fromJson(Map<String, dynamic> json) => _$DestinationLegDtoFromJson(json);

@override final  String? fromDestinationId;
@override final  String? toDestinationId;
@override final  int? travelMinutes;

/// Create a copy of DestinationLegDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DestinationLegDtoCopyWith<_DestinationLegDto> get copyWith => __$DestinationLegDtoCopyWithImpl<_DestinationLegDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DestinationLegDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DestinationLegDto&&(identical(other.fromDestinationId, fromDestinationId) || other.fromDestinationId == fromDestinationId)&&(identical(other.toDestinationId, toDestinationId) || other.toDestinationId == toDestinationId)&&(identical(other.travelMinutes, travelMinutes) || other.travelMinutes == travelMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,fromDestinationId,toDestinationId,travelMinutes);
}

@override
String toString() {
    return 'DestinationLegDto(fromDestinationId: $fromDestinationId, toDestinationId: $toDestinationId, travelMinutes: $travelMinutes)';
}


}

/// @nodoc
abstract mixin class _$DestinationLegDtoCopyWith<$Res> implements $DestinationLegDtoCopyWith<$Res> {
  factory _$DestinationLegDtoCopyWith(_DestinationLegDto value, $Res Function(_DestinationLegDto) _then) = __$DestinationLegDtoCopyWithImpl;
@override @useResult
$Res call({
 String? fromDestinationId, String? toDestinationId, int? travelMinutes
});




}
/// @nodoc
class __$DestinationLegDtoCopyWithImpl<$Res>
    implements _$DestinationLegDtoCopyWith<$Res> {
  __$DestinationLegDtoCopyWithImpl(this._self, this._then);

  final _DestinationLegDto _self;
  final $Res Function(_DestinationLegDto) _then;

/// Create a copy of DestinationLegDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fromDestinationId = freezed,Object? toDestinationId = freezed,Object? travelMinutes = freezed,}) {
  return _then(_DestinationLegDto(
fromDestinationId: freezed == fromDestinationId ? _self.fromDestinationId : fromDestinationId // ignore: cast_nullable_to_non_nullable
as String?,toDestinationId: freezed == toDestinationId ? _self.toDestinationId : toDestinationId // ignore: cast_nullable_to_non_nullable
as String?,travelMinutes: freezed == travelMinutes ? _self.travelMinutes : travelMinutes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
