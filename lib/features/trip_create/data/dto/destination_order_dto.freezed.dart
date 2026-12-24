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

 String get status; List<String>? get suggestedOrder; int? get inputTotalTravelMinutes; int? get suggestedTotalTravelMinutes;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DestinationOrderDto&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.suggestedOrder, _this.suggestedOrder)&&(identical(other.inputTotalTravelMinutes, _this.inputTotalTravelMinutes) || other.inputTotalTravelMinutes == _this.inputTotalTravelMinutes)&&(identical(other.suggestedTotalTravelMinutes, _this.suggestedTotalTravelMinutes) || other.suggestedTotalTravelMinutes == _this.suggestedTotalTravelMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DestinationOrderDto;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.suggestedOrder),_this.inputTotalTravelMinutes,_this.suggestedTotalTravelMinutes);
}

@override
String toString() {
  final _this = this as DestinationOrderDto;
  return 'DestinationOrderDto(status: ${_this.status}, suggestedOrder: ${_this.suggestedOrder}, inputTotalTravelMinutes: ${_this.inputTotalTravelMinutes}, suggestedTotalTravelMinutes: ${_this.suggestedTotalTravelMinutes})';
}


}

/// @nodoc
abstract mixin class $DestinationOrderDtoCopyWith<$Res>  {
  factory $DestinationOrderDtoCopyWith(DestinationOrderDto value, $Res Function(DestinationOrderDto) _then) = _$DestinationOrderDtoCopyWithImpl;
@useResult
$Res call({
 String status, List<String>? suggestedOrder, int? inputTotalTravelMinutes, int? suggestedTotalTravelMinutes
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
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? suggestedOrder = freezed,Object? inputTotalTravelMinutes = freezed,Object? suggestedTotalTravelMinutes = freezed,}) {
  return _then(DestinationOrderDto(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,suggestedOrder: freezed == suggestedOrder ? _self.suggestedOrder : suggestedOrder // ignore: cast_nullable_to_non_nullable
as List<String>?,inputTotalTravelMinutes: freezed == inputTotalTravelMinutes ? _self.inputTotalTravelMinutes : inputTotalTravelMinutes // ignore: cast_nullable_to_non_nullable
as int?,suggestedTotalTravelMinutes: freezed == suggestedTotalTravelMinutes ? _self.suggestedTotalTravelMinutes : suggestedTotalTravelMinutes // ignore: cast_nullable_to_non_nullable
as int?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String status,  List<String>? suggestedOrder,  int? inputTotalTravelMinutes,  int? suggestedTotalTravelMinutes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DestinationOrderDto() when $default != null:
return $default(_that.status,_that.suggestedOrder,_that.inputTotalTravelMinutes,_that.suggestedTotalTravelMinutes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String status,  List<String>? suggestedOrder,  int? inputTotalTravelMinutes,  int? suggestedTotalTravelMinutes)  $default,) {final _that = this;
switch (_that) {
case _DestinationOrderDto():
return $default(_that.status,_that.suggestedOrder,_that.inputTotalTravelMinutes,_that.suggestedTotalTravelMinutes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String status,  List<String>? suggestedOrder,  int? inputTotalTravelMinutes,  int? suggestedTotalTravelMinutes)?  $default,) {final _that = this;
switch (_that) {
case _DestinationOrderDto() when $default != null:
return $default(_that.status,_that.suggestedOrder,_that.inputTotalTravelMinutes,_that.suggestedTotalTravelMinutes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DestinationOrderDto implements DestinationOrderDto {
  const _DestinationOrderDto({required this.status,  List<String>? suggestedOrder, this.inputTotalTravelMinutes, this.suggestedTotalTravelMinutes}): _suggestedOrder = suggestedOrder;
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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DestinationOrderDto&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.suggestedOrder, _suggestedOrder)&&(identical(other.inputTotalTravelMinutes, inputTotalTravelMinutes) || other.inputTotalTravelMinutes == inputTotalTravelMinutes)&&(identical(other.suggestedTotalTravelMinutes, suggestedTotalTravelMinutes) || other.suggestedTotalTravelMinutes == suggestedTotalTravelMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_suggestedOrder),inputTotalTravelMinutes,suggestedTotalTravelMinutes);
}

@override
String toString() {
    return 'DestinationOrderDto(status: $status, suggestedOrder: $suggestedOrder, inputTotalTravelMinutes: $inputTotalTravelMinutes, suggestedTotalTravelMinutes: $suggestedTotalTravelMinutes)';
}


}

/// @nodoc
abstract mixin class _$DestinationOrderDtoCopyWith<$Res> implements $DestinationOrderDtoCopyWith<$Res> {
  factory _$DestinationOrderDtoCopyWith(_DestinationOrderDto value, $Res Function(_DestinationOrderDto) _then) = __$DestinationOrderDtoCopyWithImpl;
@override @useResult
$Res call({
 String status, List<String>? suggestedOrder, int? inputTotalTravelMinutes, int? suggestedTotalTravelMinutes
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
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? suggestedOrder = freezed,Object? inputTotalTravelMinutes = freezed,Object? suggestedTotalTravelMinutes = freezed,}) {
  return _then(_DestinationOrderDto(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,suggestedOrder: freezed == suggestedOrder ? _self._suggestedOrder : suggestedOrder // ignore: cast_nullable_to_non_nullable
as List<String>?,inputTotalTravelMinutes: freezed == inputTotalTravelMinutes ? _self.inputTotalTravelMinutes : inputTotalTravelMinutes // ignore: cast_nullable_to_non_nullable
as int?,suggestedTotalTravelMinutes: freezed == suggestedTotalTravelMinutes ? _self.suggestedTotalTravelMinutes : suggestedTotalTravelMinutes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
