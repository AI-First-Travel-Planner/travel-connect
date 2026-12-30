// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'itinerary_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ItineraryDto {

 String get tripId; int get version; List<ItineraryDayDto> get days; List<LodgingOptionsDto>? get lodgingOptions; CostEstimateDto? get costEstimate; String? get timezone; ItineraryMismatchDto? get mismatch;/// Giữ phần tử thô: `PlaceDto` bắt buộc `id` và `name`, một dòng thiếu thì parse thẳng sẽ làm hỏng cả lịch.
/// Mapper đọc từng dòng và bỏ dòng hỏng (TASK-088 FR-T088-1). Schema staging chỉ ghi `JsonNode`.
 List<Object?> get unscheduledSuggestions;
/// Create a copy of ItineraryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItineraryDtoCopyWith<ItineraryDto> get copyWith => _$ItineraryDtoCopyWithImpl<ItineraryDto>(this as ItineraryDto, _$identity);

  /// Serializes this ItineraryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ItineraryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItineraryDto&&(identical(other.tripId, _this.tripId) || other.tripId == _this.tripId)&&(identical(other.version, _this.version) || other.version == _this.version)&&const DeepCollectionEquality().equals(other.days, _this.days)&&const DeepCollectionEquality().equals(other.lodgingOptions, _this.lodgingOptions)&&(identical(other.costEstimate, _this.costEstimate) || other.costEstimate == _this.costEstimate)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.mismatch, _this.mismatch) || other.mismatch == _this.mismatch)&&const DeepCollectionEquality().equals(other.unscheduledSuggestions, _this.unscheduledSuggestions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ItineraryDto;
  return Object.hash(runtimeType,_this.tripId,_this.version,const DeepCollectionEquality().hash(_this.days),const DeepCollectionEquality().hash(_this.lodgingOptions),_this.costEstimate,_this.timezone,_this.mismatch,const DeepCollectionEquality().hash(_this.unscheduledSuggestions));
}

@override
String toString() {
  final _this = this as ItineraryDto;
  return 'ItineraryDto(tripId: ${_this.tripId}, version: ${_this.version}, days: ${_this.days}, lodgingOptions: ${_this.lodgingOptions}, costEstimate: ${_this.costEstimate}, timezone: ${_this.timezone}, mismatch: ${_this.mismatch}, unscheduledSuggestions: ${_this.unscheduledSuggestions})';
}


}

/// @nodoc
abstract mixin class $ItineraryDtoCopyWith<$Res>  {
  factory $ItineraryDtoCopyWith(ItineraryDto value, $Res Function(ItineraryDto) _then) = _$ItineraryDtoCopyWithImpl;
@useResult
$Res call({
 String tripId, int version, List<ItineraryDayDto> days, List<LodgingOptionsDto>? lodgingOptions, CostEstimateDto? costEstimate, String? timezone, ItineraryMismatchDto? mismatch, List<Object?> unscheduledSuggestions
});


$CostEstimateDtoCopyWith<$Res>? get costEstimate;$ItineraryMismatchDtoCopyWith<$Res>? get mismatch;

}
/// @nodoc
class _$ItineraryDtoCopyWithImpl<$Res>
    implements $ItineraryDtoCopyWith<$Res> {
  _$ItineraryDtoCopyWithImpl(this._self, this._then);

  final ItineraryDto _self;
  final $Res Function(ItineraryDto) _then;

/// Create a copy of ItineraryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tripId = null,Object? version = null,Object? days = null,Object? lodgingOptions = freezed,Object? costEstimate = freezed,Object? timezone = freezed,Object? mismatch = freezed,Object? unscheduledSuggestions = null,}) {
  return _then(ItineraryDto(
tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<ItineraryDayDto>,lodgingOptions: freezed == lodgingOptions ? _self.lodgingOptions : lodgingOptions // ignore: cast_nullable_to_non_nullable
as List<LodgingOptionsDto>?,costEstimate: freezed == costEstimate ? _self.costEstimate : costEstimate // ignore: cast_nullable_to_non_nullable
as CostEstimateDto?,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,mismatch: freezed == mismatch ? _self.mismatch : mismatch // ignore: cast_nullable_to_non_nullable
as ItineraryMismatchDto?,unscheduledSuggestions: null == unscheduledSuggestions ? _self.unscheduledSuggestions : unscheduledSuggestions // ignore: cast_nullable_to_non_nullable
as List<Object?>,
  ));
}
/// Create a copy of ItineraryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CostEstimateDtoCopyWith<$Res>? get costEstimate {
    if (_self.costEstimate == null) {
    return null;
  }

  return $CostEstimateDtoCopyWith<$Res>(_self.costEstimate!, (value) {
    return _then(_self.copyWith(costEstimate: value));
  });
}/// Create a copy of ItineraryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItineraryMismatchDtoCopyWith<$Res>? get mismatch {
    if (_self.mismatch == null) {
    return null;
  }

  return $ItineraryMismatchDtoCopyWith<$Res>(_self.mismatch!, (value) {
    return _then(_self.copyWith(mismatch: value));
  });
}
}


/// Adds pattern-matching-related methods to [ItineraryDto].
extension ItineraryDtoPatterns on ItineraryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItineraryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItineraryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItineraryDto value)  $default,){
final _that = this;
switch (_that) {
case _ItineraryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItineraryDto value)?  $default,){
final _that = this;
switch (_that) {
case _ItineraryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String tripId,  int version,  List<ItineraryDayDto> days,  List<LodgingOptionsDto>? lodgingOptions,  CostEstimateDto? costEstimate,  String? timezone,  ItineraryMismatchDto? mismatch,  List<Object?> unscheduledSuggestions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItineraryDto() when $default != null:
return $default(_that.tripId,_that.version,_that.days,_that.lodgingOptions,_that.costEstimate,_that.timezone,_that.mismatch,_that.unscheduledSuggestions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String tripId,  int version,  List<ItineraryDayDto> days,  List<LodgingOptionsDto>? lodgingOptions,  CostEstimateDto? costEstimate,  String? timezone,  ItineraryMismatchDto? mismatch,  List<Object?> unscheduledSuggestions)  $default,) {final _that = this;
switch (_that) {
case _ItineraryDto():
return $default(_that.tripId,_that.version,_that.days,_that.lodgingOptions,_that.costEstimate,_that.timezone,_that.mismatch,_that.unscheduledSuggestions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String tripId,  int version,  List<ItineraryDayDto> days,  List<LodgingOptionsDto>? lodgingOptions,  CostEstimateDto? costEstimate,  String? timezone,  ItineraryMismatchDto? mismatch,  List<Object?> unscheduledSuggestions)?  $default,) {final _that = this;
switch (_that) {
case _ItineraryDto() when $default != null:
return $default(_that.tripId,_that.version,_that.days,_that.lodgingOptions,_that.costEstimate,_that.timezone,_that.mismatch,_that.unscheduledSuggestions);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ItineraryDto implements ItineraryDto {
  const _ItineraryDto({required this.tripId, required this.version,  List<ItineraryDayDto> days = const <ItineraryDayDto>[],  List<LodgingOptionsDto>? lodgingOptions, this.costEstimate, this.timezone, this.mismatch,  List<Object?> unscheduledSuggestions = const <Object?>[]}): _days = days,_lodgingOptions = lodgingOptions,_unscheduledSuggestions = unscheduledSuggestions;
  factory _ItineraryDto.fromJson(Map<String, dynamic> json) => _$ItineraryDtoFromJson(json);

@override final  String tripId;
@override final  int version;
 final  List<ItineraryDayDto> _days;
@override@JsonKey() List<ItineraryDayDto> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}

 final  List<LodgingOptionsDto>? _lodgingOptions;
@override List<LodgingOptionsDto>? get lodgingOptions {
  final value = _lodgingOptions;
  if (value == null) return null;
  if (_lodgingOptions is EqualUnmodifiableListView) return _lodgingOptions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  CostEstimateDto? costEstimate;
@override final  String? timezone;
@override final  ItineraryMismatchDto? mismatch;
/// Giữ phần tử thô: `PlaceDto` bắt buộc `id` và `name`, một dòng thiếu thì parse thẳng sẽ làm hỏng cả lịch.
/// Mapper đọc từng dòng và bỏ dòng hỏng (TASK-088 FR-T088-1). Schema staging chỉ ghi `JsonNode`.
 final  List<Object?> _unscheduledSuggestions;
/// Giữ phần tử thô: `PlaceDto` bắt buộc `id` và `name`, một dòng thiếu thì parse thẳng sẽ làm hỏng cả lịch.
/// Mapper đọc từng dòng và bỏ dòng hỏng (TASK-088 FR-T088-1). Schema staging chỉ ghi `JsonNode`.
@override@JsonKey() List<Object?> get unscheduledSuggestions {
  if (_unscheduledSuggestions is EqualUnmodifiableListView) return _unscheduledSuggestions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_unscheduledSuggestions);
}


/// Create a copy of ItineraryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItineraryDtoCopyWith<_ItineraryDto> get copyWith => __$ItineraryDtoCopyWithImpl<_ItineraryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItineraryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItineraryDto&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.version, version) || other.version == version)&&const DeepCollectionEquality().equals(other.days, _days)&&const DeepCollectionEquality().equals(other.lodgingOptions, _lodgingOptions)&&(identical(other.costEstimate, costEstimate) || other.costEstimate == costEstimate)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.mismatch, mismatch) || other.mismatch == mismatch)&&const DeepCollectionEquality().equals(other.unscheduledSuggestions, _unscheduledSuggestions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tripId,version,const DeepCollectionEquality().hash(_days),const DeepCollectionEquality().hash(_lodgingOptions),costEstimate,timezone,mismatch,const DeepCollectionEquality().hash(_unscheduledSuggestions));
}

@override
String toString() {
    return 'ItineraryDto(tripId: $tripId, version: $version, days: $days, lodgingOptions: $lodgingOptions, costEstimate: $costEstimate, timezone: $timezone, mismatch: $mismatch, unscheduledSuggestions: $unscheduledSuggestions)';
}


}

/// @nodoc
abstract mixin class _$ItineraryDtoCopyWith<$Res> implements $ItineraryDtoCopyWith<$Res> {
  factory _$ItineraryDtoCopyWith(_ItineraryDto value, $Res Function(_ItineraryDto) _then) = __$ItineraryDtoCopyWithImpl;
@override @useResult
$Res call({
 String tripId, int version, List<ItineraryDayDto> days, List<LodgingOptionsDto>? lodgingOptions, CostEstimateDto? costEstimate, String? timezone, ItineraryMismatchDto? mismatch, List<Object?> unscheduledSuggestions
});


@override $CostEstimateDtoCopyWith<$Res>? get costEstimate;@override $ItineraryMismatchDtoCopyWith<$Res>? get mismatch;

}
/// @nodoc
class __$ItineraryDtoCopyWithImpl<$Res>
    implements _$ItineraryDtoCopyWith<$Res> {
  __$ItineraryDtoCopyWithImpl(this._self, this._then);

  final _ItineraryDto _self;
  final $Res Function(_ItineraryDto) _then;

/// Create a copy of ItineraryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tripId = null,Object? version = null,Object? days = null,Object? lodgingOptions = freezed,Object? costEstimate = freezed,Object? timezone = freezed,Object? mismatch = freezed,Object? unscheduledSuggestions = null,}) {
  return _then(_ItineraryDto(
tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<ItineraryDayDto>,lodgingOptions: freezed == lodgingOptions ? _self._lodgingOptions : lodgingOptions // ignore: cast_nullable_to_non_nullable
as List<LodgingOptionsDto>?,costEstimate: freezed == costEstimate ? _self.costEstimate : costEstimate // ignore: cast_nullable_to_non_nullable
as CostEstimateDto?,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,mismatch: freezed == mismatch ? _self.mismatch : mismatch // ignore: cast_nullable_to_non_nullable
as ItineraryMismatchDto?,unscheduledSuggestions: null == unscheduledSuggestions ? _self._unscheduledSuggestions : unscheduledSuggestions // ignore: cast_nullable_to_non_nullable
as List<Object?>,
  ));
}

/// Create a copy of ItineraryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CostEstimateDtoCopyWith<$Res>? get costEstimate {
    if (_self.costEstimate == null) {
    return null;
  }

  return $CostEstimateDtoCopyWith<$Res>(_self.costEstimate!, (value) {
    return _then(_self.copyWith(costEstimate: value));
  });
}/// Create a copy of ItineraryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItineraryMismatchDtoCopyWith<$Res>? get mismatch {
    if (_self.mismatch == null) {
    return null;
  }

  return $ItineraryMismatchDtoCopyWith<$Res>(_self.mismatch!, (value) {
    return _then(_self.copyWith(mismatch: value));
  });
}
}


/// @nodoc
mixin _$ItineraryMismatchDto {

 bool get isMismatched;
/// Create a copy of ItineraryMismatchDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItineraryMismatchDtoCopyWith<ItineraryMismatchDto> get copyWith => _$ItineraryMismatchDtoCopyWithImpl<ItineraryMismatchDto>(this as ItineraryMismatchDto, _$identity);

  /// Serializes this ItineraryMismatchDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ItineraryMismatchDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItineraryMismatchDto&&(identical(other.isMismatched, _this.isMismatched) || other.isMismatched == _this.isMismatched));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ItineraryMismatchDto;
  return Object.hash(runtimeType,_this.isMismatched);
}

@override
String toString() {
  final _this = this as ItineraryMismatchDto;
  return 'ItineraryMismatchDto(isMismatched: ${_this.isMismatched})';
}


}

/// @nodoc
abstract mixin class $ItineraryMismatchDtoCopyWith<$Res>  {
  factory $ItineraryMismatchDtoCopyWith(ItineraryMismatchDto value, $Res Function(ItineraryMismatchDto) _then) = _$ItineraryMismatchDtoCopyWithImpl;
@useResult
$Res call({
 bool isMismatched
});




}
/// @nodoc
class _$ItineraryMismatchDtoCopyWithImpl<$Res>
    implements $ItineraryMismatchDtoCopyWith<$Res> {
  _$ItineraryMismatchDtoCopyWithImpl(this._self, this._then);

  final ItineraryMismatchDto _self;
  final $Res Function(ItineraryMismatchDto) _then;

/// Create a copy of ItineraryMismatchDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isMismatched = null,}) {
  return _then(ItineraryMismatchDto(
isMismatched: null == isMismatched ? _self.isMismatched : isMismatched // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ItineraryMismatchDto].
extension ItineraryMismatchDtoPatterns on ItineraryMismatchDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItineraryMismatchDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItineraryMismatchDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItineraryMismatchDto value)  $default,){
final _that = this;
switch (_that) {
case _ItineraryMismatchDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItineraryMismatchDto value)?  $default,){
final _that = this;
switch (_that) {
case _ItineraryMismatchDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isMismatched)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItineraryMismatchDto() when $default != null:
return $default(_that.isMismatched);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isMismatched)  $default,) {final _that = this;
switch (_that) {
case _ItineraryMismatchDto():
return $default(_that.isMismatched);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isMismatched)?  $default,) {final _that = this;
switch (_that) {
case _ItineraryMismatchDto() when $default != null:
return $default(_that.isMismatched);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ItineraryMismatchDto implements ItineraryMismatchDto {
  const _ItineraryMismatchDto({this.isMismatched = false});
  factory _ItineraryMismatchDto.fromJson(Map<String, dynamic> json) => _$ItineraryMismatchDtoFromJson(json);

@override@JsonKey() final  bool isMismatched;

/// Create a copy of ItineraryMismatchDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItineraryMismatchDtoCopyWith<_ItineraryMismatchDto> get copyWith => __$ItineraryMismatchDtoCopyWithImpl<_ItineraryMismatchDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItineraryMismatchDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItineraryMismatchDto&&(identical(other.isMismatched, isMismatched) || other.isMismatched == isMismatched));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,isMismatched);
}

@override
String toString() {
    return 'ItineraryMismatchDto(isMismatched: $isMismatched)';
}


}

/// @nodoc
abstract mixin class _$ItineraryMismatchDtoCopyWith<$Res> implements $ItineraryMismatchDtoCopyWith<$Res> {
  factory _$ItineraryMismatchDtoCopyWith(_ItineraryMismatchDto value, $Res Function(_ItineraryMismatchDto) _then) = __$ItineraryMismatchDtoCopyWithImpl;
@override @useResult
$Res call({
 bool isMismatched
});




}
/// @nodoc
class __$ItineraryMismatchDtoCopyWithImpl<$Res>
    implements _$ItineraryMismatchDtoCopyWith<$Res> {
  __$ItineraryMismatchDtoCopyWithImpl(this._self, this._then);

  final _ItineraryMismatchDto _self;
  final $Res Function(_ItineraryMismatchDto) _then;

/// Create a copy of ItineraryMismatchDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isMismatched = null,}) {
  return _then(_ItineraryMismatchDto(
isMismatched: null == isMismatched ? _self.isMismatched : isMismatched // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ItineraryDayDto {

 String get date; int get dayIndex; String get destinationId; List<ActivityDto> get activities; List<LegDto> get legs; List<StayChoiceDto>? get diningOptions;
/// Create a copy of ItineraryDayDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItineraryDayDtoCopyWith<ItineraryDayDto> get copyWith => _$ItineraryDayDtoCopyWithImpl<ItineraryDayDto>(this as ItineraryDayDto, _$identity);

  /// Serializes this ItineraryDayDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ItineraryDayDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItineraryDayDto&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.dayIndex, _this.dayIndex) || other.dayIndex == _this.dayIndex)&&(identical(other.destinationId, _this.destinationId) || other.destinationId == _this.destinationId)&&const DeepCollectionEquality().equals(other.activities, _this.activities)&&const DeepCollectionEquality().equals(other.legs, _this.legs)&&const DeepCollectionEquality().equals(other.diningOptions, _this.diningOptions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ItineraryDayDto;
  return Object.hash(runtimeType,_this.date,_this.dayIndex,_this.destinationId,const DeepCollectionEquality().hash(_this.activities),const DeepCollectionEquality().hash(_this.legs),const DeepCollectionEquality().hash(_this.diningOptions));
}

@override
String toString() {
  final _this = this as ItineraryDayDto;
  return 'ItineraryDayDto(date: ${_this.date}, dayIndex: ${_this.dayIndex}, destinationId: ${_this.destinationId}, activities: ${_this.activities}, legs: ${_this.legs}, diningOptions: ${_this.diningOptions})';
}


}

/// @nodoc
abstract mixin class $ItineraryDayDtoCopyWith<$Res>  {
  factory $ItineraryDayDtoCopyWith(ItineraryDayDto value, $Res Function(ItineraryDayDto) _then) = _$ItineraryDayDtoCopyWithImpl;
@useResult
$Res call({
 String date, int dayIndex, String destinationId, List<ActivityDto> activities, List<LegDto> legs, List<StayChoiceDto>? diningOptions
});




}
/// @nodoc
class _$ItineraryDayDtoCopyWithImpl<$Res>
    implements $ItineraryDayDtoCopyWith<$Res> {
  _$ItineraryDayDtoCopyWithImpl(this._self, this._then);

  final ItineraryDayDto _self;
  final $Res Function(ItineraryDayDto) _then;

/// Create a copy of ItineraryDayDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? dayIndex = null,Object? destinationId = null,Object? activities = null,Object? legs = null,Object? diningOptions = freezed,}) {
  return _then(ItineraryDayDto(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,dayIndex: null == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int,destinationId: null == destinationId ? _self.destinationId : destinationId // ignore: cast_nullable_to_non_nullable
as String,activities: null == activities ? _self.activities : activities // ignore: cast_nullable_to_non_nullable
as List<ActivityDto>,legs: null == legs ? _self.legs : legs // ignore: cast_nullable_to_non_nullable
as List<LegDto>,diningOptions: freezed == diningOptions ? _self.diningOptions : diningOptions // ignore: cast_nullable_to_non_nullable
as List<StayChoiceDto>?,
  ));
}

}


/// Adds pattern-matching-related methods to [ItineraryDayDto].
extension ItineraryDayDtoPatterns on ItineraryDayDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItineraryDayDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItineraryDayDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItineraryDayDto value)  $default,){
final _that = this;
switch (_that) {
case _ItineraryDayDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItineraryDayDto value)?  $default,){
final _that = this;
switch (_that) {
case _ItineraryDayDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date,  int dayIndex,  String destinationId,  List<ActivityDto> activities,  List<LegDto> legs,  List<StayChoiceDto>? diningOptions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItineraryDayDto() when $default != null:
return $default(_that.date,_that.dayIndex,_that.destinationId,_that.activities,_that.legs,_that.diningOptions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date,  int dayIndex,  String destinationId,  List<ActivityDto> activities,  List<LegDto> legs,  List<StayChoiceDto>? diningOptions)  $default,) {final _that = this;
switch (_that) {
case _ItineraryDayDto():
return $default(_that.date,_that.dayIndex,_that.destinationId,_that.activities,_that.legs,_that.diningOptions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date,  int dayIndex,  String destinationId,  List<ActivityDto> activities,  List<LegDto> legs,  List<StayChoiceDto>? diningOptions)?  $default,) {final _that = this;
switch (_that) {
case _ItineraryDayDto() when $default != null:
return $default(_that.date,_that.dayIndex,_that.destinationId,_that.activities,_that.legs,_that.diningOptions);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ItineraryDayDto implements ItineraryDayDto {
  const _ItineraryDayDto({required this.date, required this.dayIndex, required this.destinationId,  List<ActivityDto> activities = const <ActivityDto>[],  List<LegDto> legs = const <LegDto>[],  List<StayChoiceDto>? diningOptions}): _activities = activities,_legs = legs,_diningOptions = diningOptions;
  factory _ItineraryDayDto.fromJson(Map<String, dynamic> json) => _$ItineraryDayDtoFromJson(json);

@override final  String date;
@override final  int dayIndex;
@override final  String destinationId;
 final  List<ActivityDto> _activities;
@override@JsonKey() List<ActivityDto> get activities {
  if (_activities is EqualUnmodifiableListView) return _activities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_activities);
}

 final  List<LegDto> _legs;
@override@JsonKey() List<LegDto> get legs {
  if (_legs is EqualUnmodifiableListView) return _legs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_legs);
}

 final  List<StayChoiceDto>? _diningOptions;
@override List<StayChoiceDto>? get diningOptions {
  final value = _diningOptions;
  if (value == null) return null;
  if (_diningOptions is EqualUnmodifiableListView) return _diningOptions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of ItineraryDayDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItineraryDayDtoCopyWith<_ItineraryDayDto> get copyWith => __$ItineraryDayDtoCopyWithImpl<_ItineraryDayDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItineraryDayDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItineraryDayDto&&(identical(other.date, date) || other.date == date)&&(identical(other.dayIndex, dayIndex) || other.dayIndex == dayIndex)&&(identical(other.destinationId, destinationId) || other.destinationId == destinationId)&&const DeepCollectionEquality().equals(other.activities, _activities)&&const DeepCollectionEquality().equals(other.legs, _legs)&&const DeepCollectionEquality().equals(other.diningOptions, _diningOptions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,dayIndex,destinationId,const DeepCollectionEquality().hash(_activities),const DeepCollectionEquality().hash(_legs),const DeepCollectionEquality().hash(_diningOptions));
}

@override
String toString() {
    return 'ItineraryDayDto(date: $date, dayIndex: $dayIndex, destinationId: $destinationId, activities: $activities, legs: $legs, diningOptions: $diningOptions)';
}


}

/// @nodoc
abstract mixin class _$ItineraryDayDtoCopyWith<$Res> implements $ItineraryDayDtoCopyWith<$Res> {
  factory _$ItineraryDayDtoCopyWith(_ItineraryDayDto value, $Res Function(_ItineraryDayDto) _then) = __$ItineraryDayDtoCopyWithImpl;
@override @useResult
$Res call({
 String date, int dayIndex, String destinationId, List<ActivityDto> activities, List<LegDto> legs, List<StayChoiceDto>? diningOptions
});




}
/// @nodoc
class __$ItineraryDayDtoCopyWithImpl<$Res>
    implements _$ItineraryDayDtoCopyWith<$Res> {
  __$ItineraryDayDtoCopyWithImpl(this._self, this._then);

  final _ItineraryDayDto _self;
  final $Res Function(_ItineraryDayDto) _then;

/// Create a copy of ItineraryDayDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? dayIndex = null,Object? destinationId = null,Object? activities = null,Object? legs = null,Object? diningOptions = freezed,}) {
  return _then(_ItineraryDayDto(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,dayIndex: null == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int,destinationId: null == destinationId ? _self.destinationId : destinationId // ignore: cast_nullable_to_non_nullable
as String,activities: null == activities ? _self._activities : activities // ignore: cast_nullable_to_non_nullable
as List<ActivityDto>,legs: null == legs ? _self._legs : legs // ignore: cast_nullable_to_non_nullable
as List<LegDto>,diningOptions: freezed == diningOptions ? _self._diningOptions : diningOptions // ignore: cast_nullable_to_non_nullable
as List<StayChoiceDto>?,
  ));
}


}


/// @nodoc
mixin _$ActivityDto {

 String get id; int? get version; int? get position; String? get kind; String get date; String get startTime; String get endTime; int? get durationMinutes; PlaceDto get place; bool get isPinned; bool get isManuallyEdited; List<ActivityWarningDto> get warnings; ActivityBackupDto? get backup; String? get note; int? get budgetVnd;
/// Create a copy of ActivityDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActivityDtoCopyWith<ActivityDto> get copyWith => _$ActivityDtoCopyWithImpl<ActivityDto>(this as ActivityDto, _$identity);

  /// Serializes this ActivityDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ActivityDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActivityDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes)&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.isPinned, _this.isPinned) || other.isPinned == _this.isPinned)&&(identical(other.isManuallyEdited, _this.isManuallyEdited) || other.isManuallyEdited == _this.isManuallyEdited)&&const DeepCollectionEquality().equals(other.warnings, _this.warnings)&&(identical(other.backup, _this.backup) || other.backup == _this.backup)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.budgetVnd, _this.budgetVnd) || other.budgetVnd == _this.budgetVnd));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ActivityDto;
  return Object.hash(runtimeType,_this.id,_this.version,_this.position,_this.kind,_this.date,_this.startTime,_this.endTime,_this.durationMinutes,_this.place,_this.isPinned,_this.isManuallyEdited,const DeepCollectionEquality().hash(_this.warnings),_this.backup,_this.note,_this.budgetVnd);
}

@override
String toString() {
  final _this = this as ActivityDto;
  return 'ActivityDto(id: ${_this.id}, version: ${_this.version}, position: ${_this.position}, kind: ${_this.kind}, date: ${_this.date}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, durationMinutes: ${_this.durationMinutes}, place: ${_this.place}, isPinned: ${_this.isPinned}, isManuallyEdited: ${_this.isManuallyEdited}, warnings: ${_this.warnings}, backup: ${_this.backup}, note: ${_this.note}, budgetVnd: ${_this.budgetVnd})';
}


}

/// @nodoc
abstract mixin class $ActivityDtoCopyWith<$Res>  {
  factory $ActivityDtoCopyWith(ActivityDto value, $Res Function(ActivityDto) _then) = _$ActivityDtoCopyWithImpl;
@useResult
$Res call({
 String id, int? version, int? position, String? kind, String date, String startTime, String endTime, int? durationMinutes, PlaceDto place, bool isPinned, bool isManuallyEdited, List<ActivityWarningDto> warnings, ActivityBackupDto? backup, String? note, int? budgetVnd
});


$PlaceDtoCopyWith<$Res> get place;$ActivityBackupDtoCopyWith<$Res>? get backup;

}
/// @nodoc
class _$ActivityDtoCopyWithImpl<$Res>
    implements $ActivityDtoCopyWith<$Res> {
  _$ActivityDtoCopyWithImpl(this._self, this._then);

  final ActivityDto _self;
  final $Res Function(ActivityDto) _then;

/// Create a copy of ActivityDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? version = freezed,Object? position = freezed,Object? kind = freezed,Object? date = null,Object? startTime = null,Object? endTime = null,Object? durationMinutes = freezed,Object? place = null,Object? isPinned = null,Object? isManuallyEdited = null,Object? warnings = null,Object? backup = freezed,Object? note = freezed,Object? budgetVnd = freezed,}) {
  return _then(ActivityDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,version: freezed == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int?,position: freezed == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int?,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,durationMinutes: freezed == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int?,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as PlaceDto,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,isManuallyEdited: null == isManuallyEdited ? _self.isManuallyEdited : isManuallyEdited // ignore: cast_nullable_to_non_nullable
as bool,warnings: null == warnings ? _self.warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<ActivityWarningDto>,backup: freezed == backup ? _self.backup : backup // ignore: cast_nullable_to_non_nullable
as ActivityBackupDto?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,budgetVnd: freezed == budgetVnd ? _self.budgetVnd : budgetVnd // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of ActivityDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceDtoCopyWith<$Res> get place {
  
  return $PlaceDtoCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of ActivityDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ActivityBackupDtoCopyWith<$Res>? get backup {
    if (_self.backup == null) {
    return null;
  }

  return $ActivityBackupDtoCopyWith<$Res>(_self.backup!, (value) {
    return _then(_self.copyWith(backup: value));
  });
}
}


/// Adds pattern-matching-related methods to [ActivityDto].
extension ActivityDtoPatterns on ActivityDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActivityDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActivityDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActivityDto value)  $default,){
final _that = this;
switch (_that) {
case _ActivityDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActivityDto value)?  $default,){
final _that = this;
switch (_that) {
case _ActivityDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int? version,  int? position,  String? kind,  String date,  String startTime,  String endTime,  int? durationMinutes,  PlaceDto place,  bool isPinned,  bool isManuallyEdited,  List<ActivityWarningDto> warnings,  ActivityBackupDto? backup,  String? note,  int? budgetVnd)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActivityDto() when $default != null:
return $default(_that.id,_that.version,_that.position,_that.kind,_that.date,_that.startTime,_that.endTime,_that.durationMinutes,_that.place,_that.isPinned,_that.isManuallyEdited,_that.warnings,_that.backup,_that.note,_that.budgetVnd);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int? version,  int? position,  String? kind,  String date,  String startTime,  String endTime,  int? durationMinutes,  PlaceDto place,  bool isPinned,  bool isManuallyEdited,  List<ActivityWarningDto> warnings,  ActivityBackupDto? backup,  String? note,  int? budgetVnd)  $default,) {final _that = this;
switch (_that) {
case _ActivityDto():
return $default(_that.id,_that.version,_that.position,_that.kind,_that.date,_that.startTime,_that.endTime,_that.durationMinutes,_that.place,_that.isPinned,_that.isManuallyEdited,_that.warnings,_that.backup,_that.note,_that.budgetVnd);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int? version,  int? position,  String? kind,  String date,  String startTime,  String endTime,  int? durationMinutes,  PlaceDto place,  bool isPinned,  bool isManuallyEdited,  List<ActivityWarningDto> warnings,  ActivityBackupDto? backup,  String? note,  int? budgetVnd)?  $default,) {final _that = this;
switch (_that) {
case _ActivityDto() when $default != null:
return $default(_that.id,_that.version,_that.position,_that.kind,_that.date,_that.startTime,_that.endTime,_that.durationMinutes,_that.place,_that.isPinned,_that.isManuallyEdited,_that.warnings,_that.backup,_that.note,_that.budgetVnd);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ActivityDto implements ActivityDto {
  const _ActivityDto({required this.id, this.version, this.position, this.kind, required this.date, required this.startTime, required this.endTime, this.durationMinutes, required this.place, required this.isPinned, this.isManuallyEdited = false,  List<ActivityWarningDto> warnings = const <ActivityWarningDto>[], this.backup, this.note, this.budgetVnd}): _warnings = warnings;
  factory _ActivityDto.fromJson(Map<String, dynamic> json) => _$ActivityDtoFromJson(json);

@override final  String id;
@override final  int? version;
@override final  int? position;
@override final  String? kind;
@override final  String date;
@override final  String startTime;
@override final  String endTime;
@override final  int? durationMinutes;
@override final  PlaceDto place;
@override final  bool isPinned;
@override@JsonKey() final  bool isManuallyEdited;
 final  List<ActivityWarningDto> _warnings;
@override@JsonKey() List<ActivityWarningDto> get warnings {
  if (_warnings is EqualUnmodifiableListView) return _warnings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_warnings);
}

@override final  ActivityBackupDto? backup;
@override final  String? note;
@override final  int? budgetVnd;

/// Create a copy of ActivityDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActivityDtoCopyWith<_ActivityDto> get copyWith => __$ActivityDtoCopyWithImpl<_ActivityDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ActivityDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActivityDto&&(identical(other.id, id) || other.id == id)&&(identical(other.version, version) || other.version == version)&&(identical(other.position, position) || other.position == position)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.date, date) || other.date == date)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.place, place) || other.place == place)&&(identical(other.isPinned, isPinned) || other.isPinned == isPinned)&&(identical(other.isManuallyEdited, isManuallyEdited) || other.isManuallyEdited == isManuallyEdited)&&const DeepCollectionEquality().equals(other.warnings, _warnings)&&(identical(other.backup, backup) || other.backup == backup)&&(identical(other.note, note) || other.note == note)&&(identical(other.budgetVnd, budgetVnd) || other.budgetVnd == budgetVnd));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,version,position,kind,date,startTime,endTime,durationMinutes,place,isPinned,isManuallyEdited,const DeepCollectionEquality().hash(_warnings),backup,note,budgetVnd);
}

@override
String toString() {
    return 'ActivityDto(id: $id, version: $version, position: $position, kind: $kind, date: $date, startTime: $startTime, endTime: $endTime, durationMinutes: $durationMinutes, place: $place, isPinned: $isPinned, isManuallyEdited: $isManuallyEdited, warnings: $warnings, backup: $backup, note: $note, budgetVnd: $budgetVnd)';
}


}

/// @nodoc
abstract mixin class _$ActivityDtoCopyWith<$Res> implements $ActivityDtoCopyWith<$Res> {
  factory _$ActivityDtoCopyWith(_ActivityDto value, $Res Function(_ActivityDto) _then) = __$ActivityDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, int? version, int? position, String? kind, String date, String startTime, String endTime, int? durationMinutes, PlaceDto place, bool isPinned, bool isManuallyEdited, List<ActivityWarningDto> warnings, ActivityBackupDto? backup, String? note, int? budgetVnd
});


@override $PlaceDtoCopyWith<$Res> get place;@override $ActivityBackupDtoCopyWith<$Res>? get backup;

}
/// @nodoc
class __$ActivityDtoCopyWithImpl<$Res>
    implements _$ActivityDtoCopyWith<$Res> {
  __$ActivityDtoCopyWithImpl(this._self, this._then);

  final _ActivityDto _self;
  final $Res Function(_ActivityDto) _then;

/// Create a copy of ActivityDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? version = freezed,Object? position = freezed,Object? kind = freezed,Object? date = null,Object? startTime = null,Object? endTime = null,Object? durationMinutes = freezed,Object? place = null,Object? isPinned = null,Object? isManuallyEdited = null,Object? warnings = null,Object? backup = freezed,Object? note = freezed,Object? budgetVnd = freezed,}) {
  return _then(_ActivityDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,version: freezed == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int?,position: freezed == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int?,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,durationMinutes: freezed == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int?,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as PlaceDto,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,isManuallyEdited: null == isManuallyEdited ? _self.isManuallyEdited : isManuallyEdited // ignore: cast_nullable_to_non_nullable
as bool,warnings: null == warnings ? _self._warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<ActivityWarningDto>,backup: freezed == backup ? _self.backup : backup // ignore: cast_nullable_to_non_nullable
as ActivityBackupDto?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,budgetVnd: freezed == budgetVnd ? _self.budgetVnd : budgetVnd // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of ActivityDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceDtoCopyWith<$Res> get place {
  
  return $PlaceDtoCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of ActivityDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ActivityBackupDtoCopyWith<$Res>? get backup {
    if (_self.backup == null) {
    return null;
  }

  return $ActivityBackupDtoCopyWith<$Res>(_self.backup!, (value) {
    return _then(_self.copyWith(backup: value));
  });
}
}


/// @nodoc
mixin _$ActivityBackupDto {

 PlaceDto get place;
/// Create a copy of ActivityBackupDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActivityBackupDtoCopyWith<ActivityBackupDto> get copyWith => _$ActivityBackupDtoCopyWithImpl<ActivityBackupDto>(this as ActivityBackupDto, _$identity);

  /// Serializes this ActivityBackupDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ActivityBackupDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActivityBackupDto&&(identical(other.place, _this.place) || other.place == _this.place));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ActivityBackupDto;
  return Object.hash(runtimeType,_this.place);
}

@override
String toString() {
  final _this = this as ActivityBackupDto;
  return 'ActivityBackupDto(place: ${_this.place})';
}


}

/// @nodoc
abstract mixin class $ActivityBackupDtoCopyWith<$Res>  {
  factory $ActivityBackupDtoCopyWith(ActivityBackupDto value, $Res Function(ActivityBackupDto) _then) = _$ActivityBackupDtoCopyWithImpl;
@useResult
$Res call({
 PlaceDto place
});


$PlaceDtoCopyWith<$Res> get place;

}
/// @nodoc
class _$ActivityBackupDtoCopyWithImpl<$Res>
    implements $ActivityBackupDtoCopyWith<$Res> {
  _$ActivityBackupDtoCopyWithImpl(this._self, this._then);

  final ActivityBackupDto _self;
  final $Res Function(ActivityBackupDto) _then;

/// Create a copy of ActivityBackupDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? place = null,}) {
  return _then(ActivityBackupDto(
place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as PlaceDto,
  ));
}
/// Create a copy of ActivityBackupDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceDtoCopyWith<$Res> get place {
  
  return $PlaceDtoCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}


/// Adds pattern-matching-related methods to [ActivityBackupDto].
extension ActivityBackupDtoPatterns on ActivityBackupDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActivityBackupDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActivityBackupDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActivityBackupDto value)  $default,){
final _that = this;
switch (_that) {
case _ActivityBackupDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActivityBackupDto value)?  $default,){
final _that = this;
switch (_that) {
case _ActivityBackupDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PlaceDto place)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActivityBackupDto() when $default != null:
return $default(_that.place);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PlaceDto place)  $default,) {final _that = this;
switch (_that) {
case _ActivityBackupDto():
return $default(_that.place);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PlaceDto place)?  $default,) {final _that = this;
switch (_that) {
case _ActivityBackupDto() when $default != null:
return $default(_that.place);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ActivityBackupDto implements ActivityBackupDto {
  const _ActivityBackupDto({required this.place});
  factory _ActivityBackupDto.fromJson(Map<String, dynamic> json) => _$ActivityBackupDtoFromJson(json);

@override final  PlaceDto place;

/// Create a copy of ActivityBackupDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActivityBackupDtoCopyWith<_ActivityBackupDto> get copyWith => __$ActivityBackupDtoCopyWithImpl<_ActivityBackupDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ActivityBackupDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActivityBackupDto&&(identical(other.place, place) || other.place == place));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,place);
}

@override
String toString() {
    return 'ActivityBackupDto(place: $place)';
}


}

/// @nodoc
abstract mixin class _$ActivityBackupDtoCopyWith<$Res> implements $ActivityBackupDtoCopyWith<$Res> {
  factory _$ActivityBackupDtoCopyWith(_ActivityBackupDto value, $Res Function(_ActivityBackupDto) _then) = __$ActivityBackupDtoCopyWithImpl;
@override @useResult
$Res call({
 PlaceDto place
});


@override $PlaceDtoCopyWith<$Res> get place;

}
/// @nodoc
class __$ActivityBackupDtoCopyWithImpl<$Res>
    implements _$ActivityBackupDtoCopyWith<$Res> {
  __$ActivityBackupDtoCopyWithImpl(this._self, this._then);

  final _ActivityBackupDto _self;
  final $Res Function(_ActivityBackupDto) _then;

/// Create a copy of ActivityBackupDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? place = null,}) {
  return _then(_ActivityBackupDto(
place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as PlaceDto,
  ));
}

/// Create a copy of ActivityBackupDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceDtoCopyWith<$Res> get place {
  
  return $PlaceDtoCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}


/// @nodoc
mixin _$PlaceDto {

 String get id; String? get origin; String? get type; String get name; String? get destinationId; double? get rating; int? get ratingCount; OpeningHoursDto? get openingHours; PriceDto? get price; String? get providerUrl; VisitDurationDto? get visitDuration; String? get address; PlaceCoordinatesDto? get coordinates;/// URL ký không được ghi ra JSON (TASK-142 FR-T142-1).
@JsonKey(fromJson: _coverPhotoOrNull, includeToJson: false) CoverPhotoDto? get coverPhoto;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.origin, _this.origin) || other.origin == _this.origin)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.destinationId, _this.destinationId) || other.destinationId == _this.destinationId)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.ratingCount, _this.ratingCount) || other.ratingCount == _this.ratingCount)&&(identical(other.openingHours, _this.openingHours) || other.openingHours == _this.openingHours)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.providerUrl, _this.providerUrl) || other.providerUrl == _this.providerUrl)&&(identical(other.visitDuration, _this.visitDuration) || other.visitDuration == _this.visitDuration)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.coordinates, _this.coordinates) || other.coordinates == _this.coordinates)&&(identical(other.coverPhoto, _this.coverPhoto) || other.coverPhoto == _this.coverPhoto));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlaceDto;
  return Object.hash(runtimeType,_this.id,_this.origin,_this.type,_this.name,_this.destinationId,_this.rating,_this.ratingCount,_this.openingHours,_this.price,_this.providerUrl,_this.visitDuration,_this.address,_this.coordinates,_this.coverPhoto);
}

@override
String toString() {
  final _this = this as PlaceDto;
  return 'PlaceDto(id: ${_this.id}, origin: ${_this.origin}, type: ${_this.type}, name: ${_this.name}, destinationId: ${_this.destinationId}, rating: ${_this.rating}, ratingCount: ${_this.ratingCount}, openingHours: ${_this.openingHours}, price: ${_this.price}, providerUrl: ${_this.providerUrl}, visitDuration: ${_this.visitDuration}, address: ${_this.address}, coordinates: ${_this.coordinates}, coverPhoto: ${_this.coverPhoto})';
}


}

/// @nodoc
abstract mixin class $PlaceDtoCopyWith<$Res>  {
  factory $PlaceDtoCopyWith(PlaceDto value, $Res Function(PlaceDto) _then) = _$PlaceDtoCopyWithImpl;
@useResult
$Res call({
 String id, String? origin, String? type, String name, String? destinationId, double? rating, int? ratingCount, OpeningHoursDto? openingHours, PriceDto? price, String? providerUrl, VisitDurationDto? visitDuration, String? address, PlaceCoordinatesDto? coordinates,@JsonKey(fromJson: _coverPhotoOrNull, includeToJson: false) CoverPhotoDto? coverPhoto
});


$OpeningHoursDtoCopyWith<$Res>? get openingHours;$PriceDtoCopyWith<$Res>? get price;$VisitDurationDtoCopyWith<$Res>? get visitDuration;$PlaceCoordinatesDtoCopyWith<$Res>? get coordinates;$CoverPhotoDtoCopyWith<$Res>? get coverPhoto;

}
/// @nodoc
class _$PlaceDtoCopyWithImpl<$Res>
    implements $PlaceDtoCopyWith<$Res> {
  _$PlaceDtoCopyWithImpl(this._self, this._then);

  final PlaceDto _self;
  final $Res Function(PlaceDto) _then;

/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? origin = freezed,Object? type = freezed,Object? name = null,Object? destinationId = freezed,Object? rating = freezed,Object? ratingCount = freezed,Object? openingHours = freezed,Object? price = freezed,Object? providerUrl = freezed,Object? visitDuration = freezed,Object? address = freezed,Object? coordinates = freezed,Object? coverPhoto = freezed,}) {
  return _then(PlaceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,origin: freezed == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,destinationId: freezed == destinationId ? _self.destinationId : destinationId // ignore: cast_nullable_to_non_nullable
as String?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,ratingCount: freezed == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int?,openingHours: freezed == openingHours ? _self.openingHours : openingHours // ignore: cast_nullable_to_non_nullable
as OpeningHoursDto?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as PriceDto?,providerUrl: freezed == providerUrl ? _self.providerUrl : providerUrl // ignore: cast_nullable_to_non_nullable
as String?,visitDuration: freezed == visitDuration ? _self.visitDuration : visitDuration // ignore: cast_nullable_to_non_nullable
as VisitDurationDto?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as PlaceCoordinatesDto?,coverPhoto: freezed == coverPhoto ? _self.coverPhoto : coverPhoto // ignore: cast_nullable_to_non_nullable
as CoverPhotoDto?,
  ));
}
/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OpeningHoursDtoCopyWith<$Res>? get openingHours {
    if (_self.openingHours == null) {
    return null;
  }

  return $OpeningHoursDtoCopyWith<$Res>(_self.openingHours!, (value) {
    return _then(_self.copyWith(openingHours: value));
  });
}/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PriceDtoCopyWith<$Res>? get price {
    if (_self.price == null) {
    return null;
  }

  return $PriceDtoCopyWith<$Res>(_self.price!, (value) {
    return _then(_self.copyWith(price: value));
  });
}/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VisitDurationDtoCopyWith<$Res>? get visitDuration {
    if (_self.visitDuration == null) {
    return null;
  }

  return $VisitDurationDtoCopyWith<$Res>(_self.visitDuration!, (value) {
    return _then(_self.copyWith(visitDuration: value));
  });
}/// Create a copy of PlaceDto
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
}/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CoverPhotoDtoCopyWith<$Res>? get coverPhoto {
    if (_self.coverPhoto == null) {
    return null;
  }

  return $CoverPhotoDtoCopyWith<$Res>(_self.coverPhoto!, (value) {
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? origin,  String? type,  String name,  String? destinationId,  double? rating,  int? ratingCount,  OpeningHoursDto? openingHours,  PriceDto? price,  String? providerUrl,  VisitDurationDto? visitDuration,  String? address,  PlaceCoordinatesDto? coordinates, @JsonKey(fromJson: _coverPhotoOrNull, includeToJson: false)  CoverPhotoDto? coverPhoto)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaceDto() when $default != null:
return $default(_that.id,_that.origin,_that.type,_that.name,_that.destinationId,_that.rating,_that.ratingCount,_that.openingHours,_that.price,_that.providerUrl,_that.visitDuration,_that.address,_that.coordinates,_that.coverPhoto);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? origin,  String? type,  String name,  String? destinationId,  double? rating,  int? ratingCount,  OpeningHoursDto? openingHours,  PriceDto? price,  String? providerUrl,  VisitDurationDto? visitDuration,  String? address,  PlaceCoordinatesDto? coordinates, @JsonKey(fromJson: _coverPhotoOrNull, includeToJson: false)  CoverPhotoDto? coverPhoto)  $default,) {final _that = this;
switch (_that) {
case _PlaceDto():
return $default(_that.id,_that.origin,_that.type,_that.name,_that.destinationId,_that.rating,_that.ratingCount,_that.openingHours,_that.price,_that.providerUrl,_that.visitDuration,_that.address,_that.coordinates,_that.coverPhoto);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? origin,  String? type,  String name,  String? destinationId,  double? rating,  int? ratingCount,  OpeningHoursDto? openingHours,  PriceDto? price,  String? providerUrl,  VisitDurationDto? visitDuration,  String? address,  PlaceCoordinatesDto? coordinates, @JsonKey(fromJson: _coverPhotoOrNull, includeToJson: false)  CoverPhotoDto? coverPhoto)?  $default,) {final _that = this;
switch (_that) {
case _PlaceDto() when $default != null:
return $default(_that.id,_that.origin,_that.type,_that.name,_that.destinationId,_that.rating,_that.ratingCount,_that.openingHours,_that.price,_that.providerUrl,_that.visitDuration,_that.address,_that.coordinates,_that.coverPhoto);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _PlaceDto implements PlaceDto {
  const _PlaceDto({required this.id, this.origin, this.type, required this.name, this.destinationId, this.rating, this.ratingCount, this.openingHours, this.price, this.providerUrl, this.visitDuration, this.address, this.coordinates, @JsonKey(fromJson: _coverPhotoOrNull, includeToJson: false) this.coverPhoto});
  factory _PlaceDto.fromJson(Map<String, dynamic> json) => _$PlaceDtoFromJson(json);

@override final  String id;
@override final  String? origin;
@override final  String? type;
@override final  String name;
@override final  String? destinationId;
@override final  double? rating;
@override final  int? ratingCount;
@override final  OpeningHoursDto? openingHours;
@override final  PriceDto? price;
@override final  String? providerUrl;
@override final  VisitDurationDto? visitDuration;
@override final  String? address;
@override final  PlaceCoordinatesDto? coordinates;
/// URL ký không được ghi ra JSON (TASK-142 FR-T142-1).
@override@JsonKey(fromJson: _coverPhotoOrNull, includeToJson: false) final  CoverPhotoDto? coverPhoto;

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.type, type) || other.type == type)&&(identical(other.name, name) || other.name == name)&&(identical(other.destinationId, destinationId) || other.destinationId == destinationId)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.ratingCount, ratingCount) || other.ratingCount == ratingCount)&&(identical(other.openingHours, openingHours) || other.openingHours == openingHours)&&(identical(other.price, price) || other.price == price)&&(identical(other.providerUrl, providerUrl) || other.providerUrl == providerUrl)&&(identical(other.visitDuration, visitDuration) || other.visitDuration == visitDuration)&&(identical(other.address, address) || other.address == address)&&(identical(other.coordinates, coordinates) || other.coordinates == coordinates)&&(identical(other.coverPhoto, coverPhoto) || other.coverPhoto == coverPhoto));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,origin,type,name,destinationId,rating,ratingCount,openingHours,price,providerUrl,visitDuration,address,coordinates,coverPhoto);
}

@override
String toString() {
    return 'PlaceDto(id: $id, origin: $origin, type: $type, name: $name, destinationId: $destinationId, rating: $rating, ratingCount: $ratingCount, openingHours: $openingHours, price: $price, providerUrl: $providerUrl, visitDuration: $visitDuration, address: $address, coordinates: $coordinates, coverPhoto: $coverPhoto)';
}


}

/// @nodoc
abstract mixin class _$PlaceDtoCopyWith<$Res> implements $PlaceDtoCopyWith<$Res> {
  factory _$PlaceDtoCopyWith(_PlaceDto value, $Res Function(_PlaceDto) _then) = __$PlaceDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String? origin, String? type, String name, String? destinationId, double? rating, int? ratingCount, OpeningHoursDto? openingHours, PriceDto? price, String? providerUrl, VisitDurationDto? visitDuration, String? address, PlaceCoordinatesDto? coordinates,@JsonKey(fromJson: _coverPhotoOrNull, includeToJson: false) CoverPhotoDto? coverPhoto
});


@override $OpeningHoursDtoCopyWith<$Res>? get openingHours;@override $PriceDtoCopyWith<$Res>? get price;@override $VisitDurationDtoCopyWith<$Res>? get visitDuration;@override $PlaceCoordinatesDtoCopyWith<$Res>? get coordinates;@override $CoverPhotoDtoCopyWith<$Res>? get coverPhoto;

}
/// @nodoc
class __$PlaceDtoCopyWithImpl<$Res>
    implements _$PlaceDtoCopyWith<$Res> {
  __$PlaceDtoCopyWithImpl(this._self, this._then);

  final _PlaceDto _self;
  final $Res Function(_PlaceDto) _then;

/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? origin = freezed,Object? type = freezed,Object? name = null,Object? destinationId = freezed,Object? rating = freezed,Object? ratingCount = freezed,Object? openingHours = freezed,Object? price = freezed,Object? providerUrl = freezed,Object? visitDuration = freezed,Object? address = freezed,Object? coordinates = freezed,Object? coverPhoto = freezed,}) {
  return _then(_PlaceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,origin: freezed == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,destinationId: freezed == destinationId ? _self.destinationId : destinationId // ignore: cast_nullable_to_non_nullable
as String?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,ratingCount: freezed == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int?,openingHours: freezed == openingHours ? _self.openingHours : openingHours // ignore: cast_nullable_to_non_nullable
as OpeningHoursDto?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as PriceDto?,providerUrl: freezed == providerUrl ? _self.providerUrl : providerUrl // ignore: cast_nullable_to_non_nullable
as String?,visitDuration: freezed == visitDuration ? _self.visitDuration : visitDuration // ignore: cast_nullable_to_non_nullable
as VisitDurationDto?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as PlaceCoordinatesDto?,coverPhoto: freezed == coverPhoto ? _self.coverPhoto : coverPhoto // ignore: cast_nullable_to_non_nullable
as CoverPhotoDto?,
  ));
}

/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OpeningHoursDtoCopyWith<$Res>? get openingHours {
    if (_self.openingHours == null) {
    return null;
  }

  return $OpeningHoursDtoCopyWith<$Res>(_self.openingHours!, (value) {
    return _then(_self.copyWith(openingHours: value));
  });
}/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PriceDtoCopyWith<$Res>? get price {
    if (_self.price == null) {
    return null;
  }

  return $PriceDtoCopyWith<$Res>(_self.price!, (value) {
    return _then(_self.copyWith(price: value));
  });
}/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VisitDurationDtoCopyWith<$Res>? get visitDuration {
    if (_self.visitDuration == null) {
    return null;
  }

  return $VisitDurationDtoCopyWith<$Res>(_self.visitDuration!, (value) {
    return _then(_self.copyWith(visitDuration: value));
  });
}/// Create a copy of PlaceDto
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
}/// Create a copy of PlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CoverPhotoDtoCopyWith<$Res>? get coverPhoto {
    if (_self.coverPhoto == null) {
    return null;
  }

  return $CoverPhotoDtoCopyWith<$Res>(_self.coverPhoto!, (value) {
    return _then(_self.copyWith(coverPhoto: value));
  });
}
}


/// @nodoc
mixin _$CoverPhotoDto {

 String get url; int get width; int get height; String get author;
/// Create a copy of CoverPhotoDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CoverPhotoDtoCopyWith<CoverPhotoDto> get copyWith => _$CoverPhotoDtoCopyWithImpl<CoverPhotoDto>(this as CoverPhotoDto, _$identity);

  /// Serializes this CoverPhotoDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CoverPhotoDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CoverPhotoDto&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.author, _this.author) || other.author == _this.author));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CoverPhotoDto;
  return Object.hash(runtimeType,_this.url,_this.width,_this.height,_this.author);
}

@override
String toString() {
  final _this = this as CoverPhotoDto;
  return 'CoverPhotoDto(url: ${_this.url}, width: ${_this.width}, height: ${_this.height}, author: ${_this.author})';
}


}

/// @nodoc
abstract mixin class $CoverPhotoDtoCopyWith<$Res>  {
  factory $CoverPhotoDtoCopyWith(CoverPhotoDto value, $Res Function(CoverPhotoDto) _then) = _$CoverPhotoDtoCopyWithImpl;
@useResult
$Res call({
 String url, int width, int height, String author
});




}
/// @nodoc
class _$CoverPhotoDtoCopyWithImpl<$Res>
    implements $CoverPhotoDtoCopyWith<$Res> {
  _$CoverPhotoDtoCopyWithImpl(this._self, this._then);

  final CoverPhotoDto _self;
  final $Res Function(CoverPhotoDto) _then;

/// Create a copy of CoverPhotoDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? width = null,Object? height = null,Object? author = null,}) {
  return _then(CoverPhotoDto(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CoverPhotoDto].
extension CoverPhotoDtoPatterns on CoverPhotoDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CoverPhotoDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CoverPhotoDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CoverPhotoDto value)  $default,){
final _that = this;
switch (_that) {
case _CoverPhotoDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CoverPhotoDto value)?  $default,){
final _that = this;
switch (_that) {
case _CoverPhotoDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String url,  int width,  int height,  String author)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CoverPhotoDto() when $default != null:
return $default(_that.url,_that.width,_that.height,_that.author);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String url,  int width,  int height,  String author)  $default,) {final _that = this;
switch (_that) {
case _CoverPhotoDto():
return $default(_that.url,_that.width,_that.height,_that.author);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String url,  int width,  int height,  String author)?  $default,) {final _that = this;
switch (_that) {
case _CoverPhotoDto() when $default != null:
return $default(_that.url,_that.width,_that.height,_that.author);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CoverPhotoDto implements CoverPhotoDto {
  const _CoverPhotoDto({required this.url, required this.width, required this.height, required this.author});
  factory _CoverPhotoDto.fromJson(Map<String, dynamic> json) => _$CoverPhotoDtoFromJson(json);

@override final  String url;
@override final  int width;
@override final  int height;
@override final  String author;

/// Create a copy of CoverPhotoDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CoverPhotoDtoCopyWith<_CoverPhotoDto> get copyWith => __$CoverPhotoDtoCopyWithImpl<_CoverPhotoDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CoverPhotoDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CoverPhotoDto&&(identical(other.url, url) || other.url == url)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.author, author) || other.author == author));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,url,width,height,author);
}

@override
String toString() {
    return 'CoverPhotoDto(url: $url, width: $width, height: $height, author: $author)';
}


}

/// @nodoc
abstract mixin class _$CoverPhotoDtoCopyWith<$Res> implements $CoverPhotoDtoCopyWith<$Res> {
  factory _$CoverPhotoDtoCopyWith(_CoverPhotoDto value, $Res Function(_CoverPhotoDto) _then) = __$CoverPhotoDtoCopyWithImpl;
@override @useResult
$Res call({
 String url, int width, int height, String author
});




}
/// @nodoc
class __$CoverPhotoDtoCopyWithImpl<$Res>
    implements _$CoverPhotoDtoCopyWith<$Res> {
  __$CoverPhotoDtoCopyWithImpl(this._self, this._then);

  final _CoverPhotoDto _self;
  final $Res Function(_CoverPhotoDto) _then;

/// Create a copy of CoverPhotoDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? width = null,Object? height = null,Object? author = null,}) {
  return _then(_CoverPhotoDto(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$VisitDurationDto {

 int? get minutes; String get status;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VisitDurationDto&&(identical(other.minutes, _this.minutes) || other.minutes == _this.minutes)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VisitDurationDto;
  return Object.hash(runtimeType,_this.minutes,_this.status);
}

@override
String toString() {
  final _this = this as VisitDurationDto;
  return 'VisitDurationDto(minutes: ${_this.minutes}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $VisitDurationDtoCopyWith<$Res>  {
  factory $VisitDurationDtoCopyWith(VisitDurationDto value, $Res Function(VisitDurationDto) _then) = _$VisitDurationDtoCopyWithImpl;
@useResult
$Res call({
 int? minutes, String status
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
@pragma('vm:prefer-inline') @override $Res call({Object? minutes = freezed,Object? status = null,}) {
  return _then(VisitDurationDto(
minutes: freezed == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? minutes,  String status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VisitDurationDto() when $default != null:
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
case _VisitDurationDto():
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
case _VisitDurationDto() when $default != null:
return $default(_that.minutes,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VisitDurationDto implements VisitDurationDto {
  const _VisitDurationDto({this.minutes, required this.status});
  factory _VisitDurationDto.fromJson(Map<String, dynamic> json) => _$VisitDurationDtoFromJson(json);

@override final  int? minutes;
@override final  String status;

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VisitDurationDto&&(identical(other.minutes, minutes) || other.minutes == minutes)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,minutes,status);
}

@override
String toString() {
    return 'VisitDurationDto(minutes: $minutes, status: $status)';
}


}

/// @nodoc
abstract mixin class _$VisitDurationDtoCopyWith<$Res> implements $VisitDurationDtoCopyWith<$Res> {
  factory _$VisitDurationDtoCopyWith(_VisitDurationDto value, $Res Function(_VisitDurationDto) _then) = __$VisitDurationDtoCopyWithImpl;
@override @useResult
$Res call({
 int? minutes, String status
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
@override @pragma('vm:prefer-inline') $Res call({Object? minutes = freezed,Object? status = null,}) {
  return _then(_VisitDurationDto(
minutes: freezed == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$OpeningHoursDto {

 String get status; List<OpeningDayDto>? get weekly; List<String> get closedDates;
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
 String status, List<OpeningDayDto>? weekly, List<String> closedDates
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
as List<OpeningDayDto>?,closedDates: null == closedDates ? _self.closedDates : closedDates // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String status,  List<OpeningDayDto>? weekly,  List<String> closedDates)?  $default,{required TResult orElse(),}) {final _that = this;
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String status,  List<OpeningDayDto>? weekly,  List<String> closedDates)  $default,) {final _that = this;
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String status,  List<OpeningDayDto>? weekly,  List<String> closedDates)?  $default,) {final _that = this;
switch (_that) {
case _OpeningHoursDto() when $default != null:
return $default(_that.status,_that.weekly,_that.closedDates);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _OpeningHoursDto implements OpeningHoursDto {
  const _OpeningHoursDto({required this.status,  List<OpeningDayDto>? weekly,  List<String> closedDates = const <String>[]}): _weekly = weekly,_closedDates = closedDates;
  factory _OpeningHoursDto.fromJson(Map<String, dynamic> json) => _$OpeningHoursDtoFromJson(json);

@override final  String status;
 final  List<OpeningDayDto>? _weekly;
@override List<OpeningDayDto>? get weekly {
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
 String status, List<OpeningDayDto>? weekly, List<String> closedDates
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
as List<OpeningDayDto>?,closedDates: null == closedDates ? _self._closedDates : closedDates // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$OpeningDayDto {

 int get dayOfWeek; bool get isClosed; List<OpeningPeriodDto> get periods;
/// Create a copy of OpeningDayDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpeningDayDtoCopyWith<OpeningDayDto> get copyWith => _$OpeningDayDtoCopyWithImpl<OpeningDayDto>(this as OpeningDayDto, _$identity);

  /// Serializes this OpeningDayDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OpeningDayDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpeningDayDto&&(identical(other.dayOfWeek, _this.dayOfWeek) || other.dayOfWeek == _this.dayOfWeek)&&(identical(other.isClosed, _this.isClosed) || other.isClosed == _this.isClosed)&&const DeepCollectionEquality().equals(other.periods, _this.periods));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OpeningDayDto;
  return Object.hash(runtimeType,_this.dayOfWeek,_this.isClosed,const DeepCollectionEquality().hash(_this.periods));
}

@override
String toString() {
  final _this = this as OpeningDayDto;
  return 'OpeningDayDto(dayOfWeek: ${_this.dayOfWeek}, isClosed: ${_this.isClosed}, periods: ${_this.periods})';
}


}

/// @nodoc
abstract mixin class $OpeningDayDtoCopyWith<$Res>  {
  factory $OpeningDayDtoCopyWith(OpeningDayDto value, $Res Function(OpeningDayDto) _then) = _$OpeningDayDtoCopyWithImpl;
@useResult
$Res call({
 int dayOfWeek, bool isClosed, List<OpeningPeriodDto> periods
});




}
/// @nodoc
class _$OpeningDayDtoCopyWithImpl<$Res>
    implements $OpeningDayDtoCopyWith<$Res> {
  _$OpeningDayDtoCopyWithImpl(this._self, this._then);

  final OpeningDayDto _self;
  final $Res Function(OpeningDayDto) _then;

/// Create a copy of OpeningDayDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dayOfWeek = null,Object? isClosed = null,Object? periods = null,}) {
  return _then(OpeningDayDto(
dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,isClosed: null == isClosed ? _self.isClosed : isClosed // ignore: cast_nullable_to_non_nullable
as bool,periods: null == periods ? _self.periods : periods // ignore: cast_nullable_to_non_nullable
as List<OpeningPeriodDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [OpeningDayDto].
extension OpeningDayDtoPatterns on OpeningDayDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OpeningDayDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OpeningDayDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OpeningDayDto value)  $default,){
final _that = this;
switch (_that) {
case _OpeningDayDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OpeningDayDto value)?  $default,){
final _that = this;
switch (_that) {
case _OpeningDayDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int dayOfWeek,  bool isClosed,  List<OpeningPeriodDto> periods)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OpeningDayDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int dayOfWeek,  bool isClosed,  List<OpeningPeriodDto> periods)  $default,) {final _that = this;
switch (_that) {
case _OpeningDayDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int dayOfWeek,  bool isClosed,  List<OpeningPeriodDto> periods)?  $default,) {final _that = this;
switch (_that) {
case _OpeningDayDto() when $default != null:
return $default(_that.dayOfWeek,_that.isClosed,_that.periods);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _OpeningDayDto implements OpeningDayDto {
  const _OpeningDayDto({required this.dayOfWeek, required this.isClosed,  List<OpeningPeriodDto> periods = const <OpeningPeriodDto>[]}): _periods = periods;
  factory _OpeningDayDto.fromJson(Map<String, dynamic> json) => _$OpeningDayDtoFromJson(json);

@override final  int dayOfWeek;
@override final  bool isClosed;
 final  List<OpeningPeriodDto> _periods;
@override@JsonKey() List<OpeningPeriodDto> get periods {
  if (_periods is EqualUnmodifiableListView) return _periods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_periods);
}


/// Create a copy of OpeningDayDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpeningDayDtoCopyWith<_OpeningDayDto> get copyWith => __$OpeningDayDtoCopyWithImpl<_OpeningDayDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OpeningDayDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpeningDayDto&&(identical(other.dayOfWeek, dayOfWeek) || other.dayOfWeek == dayOfWeek)&&(identical(other.isClosed, isClosed) || other.isClosed == isClosed)&&const DeepCollectionEquality().equals(other.periods, _periods));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,dayOfWeek,isClosed,const DeepCollectionEquality().hash(_periods));
}

@override
String toString() {
    return 'OpeningDayDto(dayOfWeek: $dayOfWeek, isClosed: $isClosed, periods: $periods)';
}


}

/// @nodoc
abstract mixin class _$OpeningDayDtoCopyWith<$Res> implements $OpeningDayDtoCopyWith<$Res> {
  factory _$OpeningDayDtoCopyWith(_OpeningDayDto value, $Res Function(_OpeningDayDto) _then) = __$OpeningDayDtoCopyWithImpl;
@override @useResult
$Res call({
 int dayOfWeek, bool isClosed, List<OpeningPeriodDto> periods
});




}
/// @nodoc
class __$OpeningDayDtoCopyWithImpl<$Res>
    implements _$OpeningDayDtoCopyWith<$Res> {
  __$OpeningDayDtoCopyWithImpl(this._self, this._then);

  final _OpeningDayDto _self;
  final $Res Function(_OpeningDayDto) _then;

/// Create a copy of OpeningDayDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dayOfWeek = null,Object? isClosed = null,Object? periods = null,}) {
  return _then(_OpeningDayDto(
dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,isClosed: null == isClosed ? _self.isClosed : isClosed // ignore: cast_nullable_to_non_nullable
as bool,periods: null == periods ? _self._periods : periods // ignore: cast_nullable_to_non_nullable
as List<OpeningPeriodDto>,
  ));
}


}


/// @nodoc
mixin _$OpeningPeriodDto {

 String get open; String get close;
/// Create a copy of OpeningPeriodDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpeningPeriodDtoCopyWith<OpeningPeriodDto> get copyWith => _$OpeningPeriodDtoCopyWithImpl<OpeningPeriodDto>(this as OpeningPeriodDto, _$identity);

  /// Serializes this OpeningPeriodDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OpeningPeriodDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpeningPeriodDto&&(identical(other.open, _this.open) || other.open == _this.open)&&(identical(other.close, _this.close) || other.close == _this.close));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OpeningPeriodDto;
  return Object.hash(runtimeType,_this.open,_this.close);
}

@override
String toString() {
  final _this = this as OpeningPeriodDto;
  return 'OpeningPeriodDto(open: ${_this.open}, close: ${_this.close})';
}


}

/// @nodoc
abstract mixin class $OpeningPeriodDtoCopyWith<$Res>  {
  factory $OpeningPeriodDtoCopyWith(OpeningPeriodDto value, $Res Function(OpeningPeriodDto) _then) = _$OpeningPeriodDtoCopyWithImpl;
@useResult
$Res call({
 String open, String close
});




}
/// @nodoc
class _$OpeningPeriodDtoCopyWithImpl<$Res>
    implements $OpeningPeriodDtoCopyWith<$Res> {
  _$OpeningPeriodDtoCopyWithImpl(this._self, this._then);

  final OpeningPeriodDto _self;
  final $Res Function(OpeningPeriodDto) _then;

/// Create a copy of OpeningPeriodDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? open = null,Object? close = null,}) {
  return _then(OpeningPeriodDto(
open: null == open ? _self.open : open // ignore: cast_nullable_to_non_nullable
as String,close: null == close ? _self.close : close // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [OpeningPeriodDto].
extension OpeningPeriodDtoPatterns on OpeningPeriodDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OpeningPeriodDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OpeningPeriodDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OpeningPeriodDto value)  $default,){
final _that = this;
switch (_that) {
case _OpeningPeriodDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OpeningPeriodDto value)?  $default,){
final _that = this;
switch (_that) {
case _OpeningPeriodDto() when $default != null:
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
case _OpeningPeriodDto() when $default != null:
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
case _OpeningPeriodDto():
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
case _OpeningPeriodDto() when $default != null:
return $default(_that.open,_that.close);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OpeningPeriodDto implements OpeningPeriodDto {
  const _OpeningPeriodDto({required this.open, required this.close});
  factory _OpeningPeriodDto.fromJson(Map<String, dynamic> json) => _$OpeningPeriodDtoFromJson(json);

@override final  String open;
@override final  String close;

/// Create a copy of OpeningPeriodDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpeningPeriodDtoCopyWith<_OpeningPeriodDto> get copyWith => __$OpeningPeriodDtoCopyWithImpl<_OpeningPeriodDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OpeningPeriodDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpeningPeriodDto&&(identical(other.open, open) || other.open == open)&&(identical(other.close, close) || other.close == close));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,open,close);
}

@override
String toString() {
    return 'OpeningPeriodDto(open: $open, close: $close)';
}


}

/// @nodoc
abstract mixin class _$OpeningPeriodDtoCopyWith<$Res> implements $OpeningPeriodDtoCopyWith<$Res> {
  factory _$OpeningPeriodDtoCopyWith(_OpeningPeriodDto value, $Res Function(_OpeningPeriodDto) _then) = __$OpeningPeriodDtoCopyWithImpl;
@override @useResult
$Res call({
 String open, String close
});




}
/// @nodoc
class __$OpeningPeriodDtoCopyWithImpl<$Res>
    implements _$OpeningPeriodDtoCopyWith<$Res> {
  __$OpeningPeriodDtoCopyWithImpl(this._self, this._then);

  final _OpeningPeriodDto _self;
  final $Res Function(_OpeningPeriodDto) _then;

/// Create a copy of OpeningPeriodDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? open = null,Object? close = null,}) {
  return _then(_OpeningPeriodDto(
open: null == open ? _self.open : open // ignore: cast_nullable_to_non_nullable
as String,close: null == close ? _self.close : close // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PriceDto {

 int? get amountVnd; String get status;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PriceDto&&(identical(other.amountVnd, _this.amountVnd) || other.amountVnd == _this.amountVnd)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PriceDto;
  return Object.hash(runtimeType,_this.amountVnd,_this.status);
}

@override
String toString() {
  final _this = this as PriceDto;
  return 'PriceDto(amountVnd: ${_this.amountVnd}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $PriceDtoCopyWith<$Res>  {
  factory $PriceDtoCopyWith(PriceDto value, $Res Function(PriceDto) _then) = _$PriceDtoCopyWithImpl;
@useResult
$Res call({
 int? amountVnd, String status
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
@pragma('vm:prefer-inline') @override $Res call({Object? amountVnd = freezed,Object? status = null,}) {
  return _then(PriceDto(
amountVnd: freezed == amountVnd ? _self.amountVnd : amountVnd // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? amountVnd,  String status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PriceDto() when $default != null:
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
case _PriceDto():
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
case _PriceDto() when $default != null:
return $default(_that.amountVnd,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PriceDto implements PriceDto {
  const _PriceDto({this.amountVnd, required this.status});
  factory _PriceDto.fromJson(Map<String, dynamic> json) => _$PriceDtoFromJson(json);

@override final  int? amountVnd;
@override final  String status;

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PriceDto&&(identical(other.amountVnd, amountVnd) || other.amountVnd == amountVnd)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,amountVnd,status);
}

@override
String toString() {
    return 'PriceDto(amountVnd: $amountVnd, status: $status)';
}


}

/// @nodoc
abstract mixin class _$PriceDtoCopyWith<$Res> implements $PriceDtoCopyWith<$Res> {
  factory _$PriceDtoCopyWith(_PriceDto value, $Res Function(_PriceDto) _then) = __$PriceDtoCopyWithImpl;
@override @useResult
$Res call({
 int? amountVnd, String status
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
@override @pragma('vm:prefer-inline') $Res call({Object? amountVnd = freezed,Object? status = null,}) {
  return _then(_PriceDto(
amountVnd: freezed == amountVnd ? _self.amountVnd : amountVnd // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ActivityWarningDto {

 String get type; String? get relatedActivityId; String? get suggestedStartTime;
/// Create a copy of ActivityWarningDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActivityWarningDtoCopyWith<ActivityWarningDto> get copyWith => _$ActivityWarningDtoCopyWithImpl<ActivityWarningDto>(this as ActivityWarningDto, _$identity);

  /// Serializes this ActivityWarningDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ActivityWarningDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActivityWarningDto&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.relatedActivityId, _this.relatedActivityId) || other.relatedActivityId == _this.relatedActivityId)&&(identical(other.suggestedStartTime, _this.suggestedStartTime) || other.suggestedStartTime == _this.suggestedStartTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ActivityWarningDto;
  return Object.hash(runtimeType,_this.type,_this.relatedActivityId,_this.suggestedStartTime);
}

@override
String toString() {
  final _this = this as ActivityWarningDto;
  return 'ActivityWarningDto(type: ${_this.type}, relatedActivityId: ${_this.relatedActivityId}, suggestedStartTime: ${_this.suggestedStartTime})';
}


}

/// @nodoc
abstract mixin class $ActivityWarningDtoCopyWith<$Res>  {
  factory $ActivityWarningDtoCopyWith(ActivityWarningDto value, $Res Function(ActivityWarningDto) _then) = _$ActivityWarningDtoCopyWithImpl;
@useResult
$Res call({
 String type, String? relatedActivityId, String? suggestedStartTime
});




}
/// @nodoc
class _$ActivityWarningDtoCopyWithImpl<$Res>
    implements $ActivityWarningDtoCopyWith<$Res> {
  _$ActivityWarningDtoCopyWithImpl(this._self, this._then);

  final ActivityWarningDto _self;
  final $Res Function(ActivityWarningDto) _then;

/// Create a copy of ActivityWarningDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? relatedActivityId = freezed,Object? suggestedStartTime = freezed,}) {
  return _then(ActivityWarningDto(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,relatedActivityId: freezed == relatedActivityId ? _self.relatedActivityId : relatedActivityId // ignore: cast_nullable_to_non_nullable
as String?,suggestedStartTime: freezed == suggestedStartTime ? _self.suggestedStartTime : suggestedStartTime // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ActivityWarningDto].
extension ActivityWarningDtoPatterns on ActivityWarningDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActivityWarningDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActivityWarningDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActivityWarningDto value)  $default,){
final _that = this;
switch (_that) {
case _ActivityWarningDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActivityWarningDto value)?  $default,){
final _that = this;
switch (_that) {
case _ActivityWarningDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String type,  String? relatedActivityId,  String? suggestedStartTime)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActivityWarningDto() when $default != null:
return $default(_that.type,_that.relatedActivityId,_that.suggestedStartTime);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String type,  String? relatedActivityId,  String? suggestedStartTime)  $default,) {final _that = this;
switch (_that) {
case _ActivityWarningDto():
return $default(_that.type,_that.relatedActivityId,_that.suggestedStartTime);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String type,  String? relatedActivityId,  String? suggestedStartTime)?  $default,) {final _that = this;
switch (_that) {
case _ActivityWarningDto() when $default != null:
return $default(_that.type,_that.relatedActivityId,_that.suggestedStartTime);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ActivityWarningDto implements ActivityWarningDto {
  const _ActivityWarningDto({required this.type, this.relatedActivityId, this.suggestedStartTime});
  factory _ActivityWarningDto.fromJson(Map<String, dynamic> json) => _$ActivityWarningDtoFromJson(json);

@override final  String type;
@override final  String? relatedActivityId;
@override final  String? suggestedStartTime;

/// Create a copy of ActivityWarningDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActivityWarningDtoCopyWith<_ActivityWarningDto> get copyWith => __$ActivityWarningDtoCopyWithImpl<_ActivityWarningDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ActivityWarningDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActivityWarningDto&&(identical(other.type, type) || other.type == type)&&(identical(other.relatedActivityId, relatedActivityId) || other.relatedActivityId == relatedActivityId)&&(identical(other.suggestedStartTime, suggestedStartTime) || other.suggestedStartTime == suggestedStartTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,relatedActivityId,suggestedStartTime);
}

@override
String toString() {
    return 'ActivityWarningDto(type: $type, relatedActivityId: $relatedActivityId, suggestedStartTime: $suggestedStartTime)';
}


}

/// @nodoc
abstract mixin class _$ActivityWarningDtoCopyWith<$Res> implements $ActivityWarningDtoCopyWith<$Res> {
  factory _$ActivityWarningDtoCopyWith(_ActivityWarningDto value, $Res Function(_ActivityWarningDto) _then) = __$ActivityWarningDtoCopyWithImpl;
@override @useResult
$Res call({
 String type, String? relatedActivityId, String? suggestedStartTime
});




}
/// @nodoc
class __$ActivityWarningDtoCopyWithImpl<$Res>
    implements _$ActivityWarningDtoCopyWith<$Res> {
  __$ActivityWarningDtoCopyWithImpl(this._self, this._then);

  final _ActivityWarningDto _self;
  final $Res Function(_ActivityWarningDto) _then;

/// Create a copy of ActivityWarningDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? relatedActivityId = freezed,Object? suggestedStartTime = freezed,}) {
  return _then(_ActivityWarningDto(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,relatedActivityId: freezed == relatedActivityId ? _self.relatedActivityId : relatedActivityId // ignore: cast_nullable_to_non_nullable
as String?,suggestedStartTime: freezed == suggestedStartTime ? _self.suggestedStartTime : suggestedStartTime // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$LegDto {

 String get id; String? get fromActivityId; String? get toActivityId; String? get transportMode; String? get scope; LegDurationDto? get duration; LegDistanceDto? get distance; LegCostDto? get cost; LegSourceDto? get source;
/// Create a copy of LegDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LegDtoCopyWith<LegDto> get copyWith => _$LegDtoCopyWithImpl<LegDto>(this as LegDto, _$identity);

  /// Serializes this LegDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LegDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LegDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fromActivityId, _this.fromActivityId) || other.fromActivityId == _this.fromActivityId)&&(identical(other.toActivityId, _this.toActivityId) || other.toActivityId == _this.toActivityId)&&(identical(other.transportMode, _this.transportMode) || other.transportMode == _this.transportMode)&&(identical(other.scope, _this.scope) || other.scope == _this.scope)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.distance, _this.distance) || other.distance == _this.distance)&&(identical(other.cost, _this.cost) || other.cost == _this.cost)&&(identical(other.source, _this.source) || other.source == _this.source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LegDto;
  return Object.hash(runtimeType,_this.id,_this.fromActivityId,_this.toActivityId,_this.transportMode,_this.scope,_this.duration,_this.distance,_this.cost,_this.source);
}

@override
String toString() {
  final _this = this as LegDto;
  return 'LegDto(id: ${_this.id}, fromActivityId: ${_this.fromActivityId}, toActivityId: ${_this.toActivityId}, transportMode: ${_this.transportMode}, scope: ${_this.scope}, duration: ${_this.duration}, distance: ${_this.distance}, cost: ${_this.cost}, source: ${_this.source})';
}


}

/// @nodoc
abstract mixin class $LegDtoCopyWith<$Res>  {
  factory $LegDtoCopyWith(LegDto value, $Res Function(LegDto) _then) = _$LegDtoCopyWithImpl;
@useResult
$Res call({
 String id, String? fromActivityId, String? toActivityId, String? transportMode, String? scope, LegDurationDto? duration, LegDistanceDto? distance, LegCostDto? cost, LegSourceDto? source
});


$LegDurationDtoCopyWith<$Res>? get duration;$LegDistanceDtoCopyWith<$Res>? get distance;$LegCostDtoCopyWith<$Res>? get cost;$LegSourceDtoCopyWith<$Res>? get source;

}
/// @nodoc
class _$LegDtoCopyWithImpl<$Res>
    implements $LegDtoCopyWith<$Res> {
  _$LegDtoCopyWithImpl(this._self, this._then);

  final LegDto _self;
  final $Res Function(LegDto) _then;

/// Create a copy of LegDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fromActivityId = freezed,Object? toActivityId = freezed,Object? transportMode = freezed,Object? scope = freezed,Object? duration = freezed,Object? distance = freezed,Object? cost = freezed,Object? source = freezed,}) {
  return _then(LegDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromActivityId: freezed == fromActivityId ? _self.fromActivityId : fromActivityId // ignore: cast_nullable_to_non_nullable
as String?,toActivityId: freezed == toActivityId ? _self.toActivityId : toActivityId // ignore: cast_nullable_to_non_nullable
as String?,transportMode: freezed == transportMode ? _self.transportMode : transportMode // ignore: cast_nullable_to_non_nullable
as String?,scope: freezed == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as LegDurationDto?,distance: freezed == distance ? _self.distance : distance // ignore: cast_nullable_to_non_nullable
as LegDistanceDto?,cost: freezed == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as LegCostDto?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as LegSourceDto?,
  ));
}
/// Create a copy of LegDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LegDurationDtoCopyWith<$Res>? get duration {
    if (_self.duration == null) {
    return null;
  }

  return $LegDurationDtoCopyWith<$Res>(_self.duration!, (value) {
    return _then(_self.copyWith(duration: value));
  });
}/// Create a copy of LegDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LegDistanceDtoCopyWith<$Res>? get distance {
    if (_self.distance == null) {
    return null;
  }

  return $LegDistanceDtoCopyWith<$Res>(_self.distance!, (value) {
    return _then(_self.copyWith(distance: value));
  });
}/// Create a copy of LegDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LegCostDtoCopyWith<$Res>? get cost {
    if (_self.cost == null) {
    return null;
  }

  return $LegCostDtoCopyWith<$Res>(_self.cost!, (value) {
    return _then(_self.copyWith(cost: value));
  });
}/// Create a copy of LegDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LegSourceDtoCopyWith<$Res>? get source {
    if (_self.source == null) {
    return null;
  }

  return $LegSourceDtoCopyWith<$Res>(_self.source!, (value) {
    return _then(_self.copyWith(source: value));
  });
}
}


/// Adds pattern-matching-related methods to [LegDto].
extension LegDtoPatterns on LegDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LegDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LegDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LegDto value)  $default,){
final _that = this;
switch (_that) {
case _LegDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LegDto value)?  $default,){
final _that = this;
switch (_that) {
case _LegDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? fromActivityId,  String? toActivityId,  String? transportMode,  String? scope,  LegDurationDto? duration,  LegDistanceDto? distance,  LegCostDto? cost,  LegSourceDto? source)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LegDto() when $default != null:
return $default(_that.id,_that.fromActivityId,_that.toActivityId,_that.transportMode,_that.scope,_that.duration,_that.distance,_that.cost,_that.source);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? fromActivityId,  String? toActivityId,  String? transportMode,  String? scope,  LegDurationDto? duration,  LegDistanceDto? distance,  LegCostDto? cost,  LegSourceDto? source)  $default,) {final _that = this;
switch (_that) {
case _LegDto():
return $default(_that.id,_that.fromActivityId,_that.toActivityId,_that.transportMode,_that.scope,_that.duration,_that.distance,_that.cost,_that.source);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? fromActivityId,  String? toActivityId,  String? transportMode,  String? scope,  LegDurationDto? duration,  LegDistanceDto? distance,  LegCostDto? cost,  LegSourceDto? source)?  $default,) {final _that = this;
switch (_that) {
case _LegDto() when $default != null:
return $default(_that.id,_that.fromActivityId,_that.toActivityId,_that.transportMode,_that.scope,_that.duration,_that.distance,_that.cost,_that.source);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LegDto implements LegDto {
  const _LegDto({required this.id, this.fromActivityId, this.toActivityId, this.transportMode, this.scope, this.duration, this.distance, this.cost, this.source});
  factory _LegDto.fromJson(Map<String, dynamic> json) => _$LegDtoFromJson(json);

@override final  String id;
@override final  String? fromActivityId;
@override final  String? toActivityId;
@override final  String? transportMode;
@override final  String? scope;
@override final  LegDurationDto? duration;
@override final  LegDistanceDto? distance;
@override final  LegCostDto? cost;
@override final  LegSourceDto? source;

/// Create a copy of LegDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LegDtoCopyWith<_LegDto> get copyWith => __$LegDtoCopyWithImpl<_LegDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LegDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LegDto&&(identical(other.id, id) || other.id == id)&&(identical(other.fromActivityId, fromActivityId) || other.fromActivityId == fromActivityId)&&(identical(other.toActivityId, toActivityId) || other.toActivityId == toActivityId)&&(identical(other.transportMode, transportMode) || other.transportMode == transportMode)&&(identical(other.scope, scope) || other.scope == scope)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.distance, distance) || other.distance == distance)&&(identical(other.cost, cost) || other.cost == cost)&&(identical(other.source, source) || other.source == source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromActivityId,toActivityId,transportMode,scope,duration,distance,cost,source);
}

@override
String toString() {
    return 'LegDto(id: $id, fromActivityId: $fromActivityId, toActivityId: $toActivityId, transportMode: $transportMode, scope: $scope, duration: $duration, distance: $distance, cost: $cost, source: $source)';
}


}

/// @nodoc
abstract mixin class _$LegDtoCopyWith<$Res> implements $LegDtoCopyWith<$Res> {
  factory _$LegDtoCopyWith(_LegDto value, $Res Function(_LegDto) _then) = __$LegDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String? fromActivityId, String? toActivityId, String? transportMode, String? scope, LegDurationDto? duration, LegDistanceDto? distance, LegCostDto? cost, LegSourceDto? source
});


@override $LegDurationDtoCopyWith<$Res>? get duration;@override $LegDistanceDtoCopyWith<$Res>? get distance;@override $LegCostDtoCopyWith<$Res>? get cost;@override $LegSourceDtoCopyWith<$Res>? get source;

}
/// @nodoc
class __$LegDtoCopyWithImpl<$Res>
    implements _$LegDtoCopyWith<$Res> {
  __$LegDtoCopyWithImpl(this._self, this._then);

  final _LegDto _self;
  final $Res Function(_LegDto) _then;

/// Create a copy of LegDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromActivityId = freezed,Object? toActivityId = freezed,Object? transportMode = freezed,Object? scope = freezed,Object? duration = freezed,Object? distance = freezed,Object? cost = freezed,Object? source = freezed,}) {
  return _then(_LegDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromActivityId: freezed == fromActivityId ? _self.fromActivityId : fromActivityId // ignore: cast_nullable_to_non_nullable
as String?,toActivityId: freezed == toActivityId ? _self.toActivityId : toActivityId // ignore: cast_nullable_to_non_nullable
as String?,transportMode: freezed == transportMode ? _self.transportMode : transportMode // ignore: cast_nullable_to_non_nullable
as String?,scope: freezed == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as LegDurationDto?,distance: freezed == distance ? _self.distance : distance // ignore: cast_nullable_to_non_nullable
as LegDistanceDto?,cost: freezed == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as LegCostDto?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as LegSourceDto?,
  ));
}

/// Create a copy of LegDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LegDurationDtoCopyWith<$Res>? get duration {
    if (_self.duration == null) {
    return null;
  }

  return $LegDurationDtoCopyWith<$Res>(_self.duration!, (value) {
    return _then(_self.copyWith(duration: value));
  });
}/// Create a copy of LegDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LegDistanceDtoCopyWith<$Res>? get distance {
    if (_self.distance == null) {
    return null;
  }

  return $LegDistanceDtoCopyWith<$Res>(_self.distance!, (value) {
    return _then(_self.copyWith(distance: value));
  });
}/// Create a copy of LegDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LegCostDtoCopyWith<$Res>? get cost {
    if (_self.cost == null) {
    return null;
  }

  return $LegCostDtoCopyWith<$Res>(_self.cost!, (value) {
    return _then(_self.copyWith(cost: value));
  });
}/// Create a copy of LegDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LegSourceDtoCopyWith<$Res>? get source {
    if (_self.source == null) {
    return null;
  }

  return $LegSourceDtoCopyWith<$Res>(_self.source!, (value) {
    return _then(_self.copyWith(source: value));
  });
}
}


/// @nodoc
mixin _$LegDurationDto {

 int? get minutes; String get status;
/// Create a copy of LegDurationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LegDurationDtoCopyWith<LegDurationDto> get copyWith => _$LegDurationDtoCopyWithImpl<LegDurationDto>(this as LegDurationDto, _$identity);

  /// Serializes this LegDurationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LegDurationDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LegDurationDto&&(identical(other.minutes, _this.minutes) || other.minutes == _this.minutes)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LegDurationDto;
  return Object.hash(runtimeType,_this.minutes,_this.status);
}

@override
String toString() {
  final _this = this as LegDurationDto;
  return 'LegDurationDto(minutes: ${_this.minutes}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $LegDurationDtoCopyWith<$Res>  {
  factory $LegDurationDtoCopyWith(LegDurationDto value, $Res Function(LegDurationDto) _then) = _$LegDurationDtoCopyWithImpl;
@useResult
$Res call({
 int? minutes, String status
});




}
/// @nodoc
class _$LegDurationDtoCopyWithImpl<$Res>
    implements $LegDurationDtoCopyWith<$Res> {
  _$LegDurationDtoCopyWithImpl(this._self, this._then);

  final LegDurationDto _self;
  final $Res Function(LegDurationDto) _then;

/// Create a copy of LegDurationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? minutes = freezed,Object? status = null,}) {
  return _then(LegDurationDto(
minutes: freezed == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LegDurationDto].
extension LegDurationDtoPatterns on LegDurationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LegDurationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LegDurationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LegDurationDto value)  $default,){
final _that = this;
switch (_that) {
case _LegDurationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LegDurationDto value)?  $default,){
final _that = this;
switch (_that) {
case _LegDurationDto() when $default != null:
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
case _LegDurationDto() when $default != null:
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
case _LegDurationDto():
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
case _LegDurationDto() when $default != null:
return $default(_that.minutes,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LegDurationDto implements LegDurationDto {
  const _LegDurationDto({this.minutes, required this.status});
  factory _LegDurationDto.fromJson(Map<String, dynamic> json) => _$LegDurationDtoFromJson(json);

@override final  int? minutes;
@override final  String status;

/// Create a copy of LegDurationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LegDurationDtoCopyWith<_LegDurationDto> get copyWith => __$LegDurationDtoCopyWithImpl<_LegDurationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LegDurationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LegDurationDto&&(identical(other.minutes, minutes) || other.minutes == minutes)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,minutes,status);
}

@override
String toString() {
    return 'LegDurationDto(minutes: $minutes, status: $status)';
}


}

/// @nodoc
abstract mixin class _$LegDurationDtoCopyWith<$Res> implements $LegDurationDtoCopyWith<$Res> {
  factory _$LegDurationDtoCopyWith(_LegDurationDto value, $Res Function(_LegDurationDto) _then) = __$LegDurationDtoCopyWithImpl;
@override @useResult
$Res call({
 int? minutes, String status
});




}
/// @nodoc
class __$LegDurationDtoCopyWithImpl<$Res>
    implements _$LegDurationDtoCopyWith<$Res> {
  __$LegDurationDtoCopyWithImpl(this._self, this._then);

  final _LegDurationDto _self;
  final $Res Function(_LegDurationDto) _then;

/// Create a copy of LegDurationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? minutes = freezed,Object? status = null,}) {
  return _then(_LegDurationDto(
minutes: freezed == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$LegCostDto {

 int? get amountVnd; String get status;
/// Create a copy of LegCostDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LegCostDtoCopyWith<LegCostDto> get copyWith => _$LegCostDtoCopyWithImpl<LegCostDto>(this as LegCostDto, _$identity);

  /// Serializes this LegCostDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LegCostDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LegCostDto&&(identical(other.amountVnd, _this.amountVnd) || other.amountVnd == _this.amountVnd)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LegCostDto;
  return Object.hash(runtimeType,_this.amountVnd,_this.status);
}

@override
String toString() {
  final _this = this as LegCostDto;
  return 'LegCostDto(amountVnd: ${_this.amountVnd}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $LegCostDtoCopyWith<$Res>  {
  factory $LegCostDtoCopyWith(LegCostDto value, $Res Function(LegCostDto) _then) = _$LegCostDtoCopyWithImpl;
@useResult
$Res call({
 int? amountVnd, String status
});




}
/// @nodoc
class _$LegCostDtoCopyWithImpl<$Res>
    implements $LegCostDtoCopyWith<$Res> {
  _$LegCostDtoCopyWithImpl(this._self, this._then);

  final LegCostDto _self;
  final $Res Function(LegCostDto) _then;

/// Create a copy of LegCostDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? amountVnd = freezed,Object? status = null,}) {
  return _then(LegCostDto(
amountVnd: freezed == amountVnd ? _self.amountVnd : amountVnd // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LegCostDto].
extension LegCostDtoPatterns on LegCostDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LegCostDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LegCostDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LegCostDto value)  $default,){
final _that = this;
switch (_that) {
case _LegCostDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LegCostDto value)?  $default,){
final _that = this;
switch (_that) {
case _LegCostDto() when $default != null:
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
case _LegCostDto() when $default != null:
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
case _LegCostDto():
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
case _LegCostDto() when $default != null:
return $default(_that.amountVnd,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LegCostDto implements LegCostDto {
  const _LegCostDto({this.amountVnd, required this.status});
  factory _LegCostDto.fromJson(Map<String, dynamic> json) => _$LegCostDtoFromJson(json);

@override final  int? amountVnd;
@override final  String status;

/// Create a copy of LegCostDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LegCostDtoCopyWith<_LegCostDto> get copyWith => __$LegCostDtoCopyWithImpl<_LegCostDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LegCostDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LegCostDto&&(identical(other.amountVnd, amountVnd) || other.amountVnd == amountVnd)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,amountVnd,status);
}

@override
String toString() {
    return 'LegCostDto(amountVnd: $amountVnd, status: $status)';
}


}

/// @nodoc
abstract mixin class _$LegCostDtoCopyWith<$Res> implements $LegCostDtoCopyWith<$Res> {
  factory _$LegCostDtoCopyWith(_LegCostDto value, $Res Function(_LegCostDto) _then) = __$LegCostDtoCopyWithImpl;
@override @useResult
$Res call({
 int? amountVnd, String status
});




}
/// @nodoc
class __$LegCostDtoCopyWithImpl<$Res>
    implements _$LegCostDtoCopyWith<$Res> {
  __$LegCostDtoCopyWithImpl(this._self, this._then);

  final _LegCostDto _self;
  final $Res Function(_LegCostDto) _then;

/// Create a copy of LegCostDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? amountVnd = freezed,Object? status = null,}) {
  return _then(_LegCostDto(
amountVnd: freezed == amountVnd ? _self.amountVnd : amountVnd // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$LegSourceDto {

 bool get isEstimate;
/// Create a copy of LegSourceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LegSourceDtoCopyWith<LegSourceDto> get copyWith => _$LegSourceDtoCopyWithImpl<LegSourceDto>(this as LegSourceDto, _$identity);

  /// Serializes this LegSourceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LegSourceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LegSourceDto&&(identical(other.isEstimate, _this.isEstimate) || other.isEstimate == _this.isEstimate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LegSourceDto;
  return Object.hash(runtimeType,_this.isEstimate);
}

@override
String toString() {
  final _this = this as LegSourceDto;
  return 'LegSourceDto(isEstimate: ${_this.isEstimate})';
}


}

/// @nodoc
abstract mixin class $LegSourceDtoCopyWith<$Res>  {
  factory $LegSourceDtoCopyWith(LegSourceDto value, $Res Function(LegSourceDto) _then) = _$LegSourceDtoCopyWithImpl;
@useResult
$Res call({
 bool isEstimate
});




}
/// @nodoc
class _$LegSourceDtoCopyWithImpl<$Res>
    implements $LegSourceDtoCopyWith<$Res> {
  _$LegSourceDtoCopyWithImpl(this._self, this._then);

  final LegSourceDto _self;
  final $Res Function(LegSourceDto) _then;

/// Create a copy of LegSourceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isEstimate = null,}) {
  return _then(LegSourceDto(
isEstimate: null == isEstimate ? _self.isEstimate : isEstimate // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [LegSourceDto].
extension LegSourceDtoPatterns on LegSourceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LegSourceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LegSourceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LegSourceDto value)  $default,){
final _that = this;
switch (_that) {
case _LegSourceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LegSourceDto value)?  $default,){
final _that = this;
switch (_that) {
case _LegSourceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isEstimate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LegSourceDto() when $default != null:
return $default(_that.isEstimate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isEstimate)  $default,) {final _that = this;
switch (_that) {
case _LegSourceDto():
return $default(_that.isEstimate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isEstimate)?  $default,) {final _that = this;
switch (_that) {
case _LegSourceDto() when $default != null:
return $default(_that.isEstimate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LegSourceDto implements LegSourceDto {
  const _LegSourceDto({this.isEstimate = false});
  factory _LegSourceDto.fromJson(Map<String, dynamic> json) => _$LegSourceDtoFromJson(json);

@override@JsonKey() final  bool isEstimate;

/// Create a copy of LegSourceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LegSourceDtoCopyWith<_LegSourceDto> get copyWith => __$LegSourceDtoCopyWithImpl<_LegSourceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LegSourceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LegSourceDto&&(identical(other.isEstimate, isEstimate) || other.isEstimate == isEstimate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,isEstimate);
}

@override
String toString() {
    return 'LegSourceDto(isEstimate: $isEstimate)';
}


}

/// @nodoc
abstract mixin class _$LegSourceDtoCopyWith<$Res> implements $LegSourceDtoCopyWith<$Res> {
  factory _$LegSourceDtoCopyWith(_LegSourceDto value, $Res Function(_LegSourceDto) _then) = __$LegSourceDtoCopyWithImpl;
@override @useResult
$Res call({
 bool isEstimate
});




}
/// @nodoc
class __$LegSourceDtoCopyWithImpl<$Res>
    implements _$LegSourceDtoCopyWith<$Res> {
  __$LegSourceDtoCopyWithImpl(this._self, this._then);

  final _LegSourceDto _self;
  final $Res Function(_LegSourceDto) _then;

/// Create a copy of LegSourceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isEstimate = null,}) {
  return _then(_LegSourceDto(
isEstimate: null == isEstimate ? _self.isEstimate : isEstimate // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$LegDistanceDto {

 int? get meters; String get status;
/// Create a copy of LegDistanceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LegDistanceDtoCopyWith<LegDistanceDto> get copyWith => _$LegDistanceDtoCopyWithImpl<LegDistanceDto>(this as LegDistanceDto, _$identity);

  /// Serializes this LegDistanceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LegDistanceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LegDistanceDto&&(identical(other.meters, _this.meters) || other.meters == _this.meters)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LegDistanceDto;
  return Object.hash(runtimeType,_this.meters,_this.status);
}

@override
String toString() {
  final _this = this as LegDistanceDto;
  return 'LegDistanceDto(meters: ${_this.meters}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $LegDistanceDtoCopyWith<$Res>  {
  factory $LegDistanceDtoCopyWith(LegDistanceDto value, $Res Function(LegDistanceDto) _then) = _$LegDistanceDtoCopyWithImpl;
@useResult
$Res call({
 int? meters, String status
});




}
/// @nodoc
class _$LegDistanceDtoCopyWithImpl<$Res>
    implements $LegDistanceDtoCopyWith<$Res> {
  _$LegDistanceDtoCopyWithImpl(this._self, this._then);

  final LegDistanceDto _self;
  final $Res Function(LegDistanceDto) _then;

/// Create a copy of LegDistanceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meters = freezed,Object? status = null,}) {
  return _then(LegDistanceDto(
meters: freezed == meters ? _self.meters : meters // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LegDistanceDto].
extension LegDistanceDtoPatterns on LegDistanceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LegDistanceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LegDistanceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LegDistanceDto value)  $default,){
final _that = this;
switch (_that) {
case _LegDistanceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LegDistanceDto value)?  $default,){
final _that = this;
switch (_that) {
case _LegDistanceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? meters,  String status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LegDistanceDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? meters,  String status)  $default,) {final _that = this;
switch (_that) {
case _LegDistanceDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? meters,  String status)?  $default,) {final _that = this;
switch (_that) {
case _LegDistanceDto() when $default != null:
return $default(_that.meters,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LegDistanceDto implements LegDistanceDto {
  const _LegDistanceDto({this.meters, required this.status});
  factory _LegDistanceDto.fromJson(Map<String, dynamic> json) => _$LegDistanceDtoFromJson(json);

@override final  int? meters;
@override final  String status;

/// Create a copy of LegDistanceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LegDistanceDtoCopyWith<_LegDistanceDto> get copyWith => __$LegDistanceDtoCopyWithImpl<_LegDistanceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LegDistanceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LegDistanceDto&&(identical(other.meters, meters) || other.meters == meters)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meters,status);
}

@override
String toString() {
    return 'LegDistanceDto(meters: $meters, status: $status)';
}


}

/// @nodoc
abstract mixin class _$LegDistanceDtoCopyWith<$Res> implements $LegDistanceDtoCopyWith<$Res> {
  factory _$LegDistanceDtoCopyWith(_LegDistanceDto value, $Res Function(_LegDistanceDto) _then) = __$LegDistanceDtoCopyWithImpl;
@override @useResult
$Res call({
 int? meters, String status
});




}
/// @nodoc
class __$LegDistanceDtoCopyWithImpl<$Res>
    implements _$LegDistanceDtoCopyWith<$Res> {
  __$LegDistanceDtoCopyWithImpl(this._self, this._then);

  final _LegDistanceDto _self;
  final $Res Function(_LegDistanceDto) _then;

/// Create a copy of LegDistanceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meters = freezed,Object? status = null,}) {
  return _then(_LegDistanceDto(
meters: freezed == meters ? _self.meters : meters // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PlaceSearchResultDto {

 String get kind; PlaceDto? get place;
/// Create a copy of PlaceSearchResultDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceSearchResultDtoCopyWith<PlaceSearchResultDto> get copyWith => _$PlaceSearchResultDtoCopyWithImpl<PlaceSearchResultDto>(this as PlaceSearchResultDto, _$identity);

  /// Serializes this PlaceSearchResultDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlaceSearchResultDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceSearchResultDto&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.place, _this.place) || other.place == _this.place));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlaceSearchResultDto;
  return Object.hash(runtimeType,_this.kind,_this.place);
}

@override
String toString() {
  final _this = this as PlaceSearchResultDto;
  return 'PlaceSearchResultDto(kind: ${_this.kind}, place: ${_this.place})';
}


}

/// @nodoc
abstract mixin class $PlaceSearchResultDtoCopyWith<$Res>  {
  factory $PlaceSearchResultDtoCopyWith(PlaceSearchResultDto value, $Res Function(PlaceSearchResultDto) _then) = _$PlaceSearchResultDtoCopyWithImpl;
@useResult
$Res call({
 String kind, PlaceDto? place
});


$PlaceDtoCopyWith<$Res>? get place;

}
/// @nodoc
class _$PlaceSearchResultDtoCopyWithImpl<$Res>
    implements $PlaceSearchResultDtoCopyWith<$Res> {
  _$PlaceSearchResultDtoCopyWithImpl(this._self, this._then);

  final PlaceSearchResultDto _self;
  final $Res Function(PlaceSearchResultDto) _then;

/// Create a copy of PlaceSearchResultDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? place = freezed,}) {
  return _then(PlaceSearchResultDto(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as PlaceDto?,
  ));
}
/// Create a copy of PlaceSearchResultDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceDtoCopyWith<$Res>? get place {
    if (_self.place == null) {
    return null;
  }

  return $PlaceDtoCopyWith<$Res>(_self.place!, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlaceSearchResultDto].
extension PlaceSearchResultDtoPatterns on PlaceSearchResultDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaceSearchResultDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaceSearchResultDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaceSearchResultDto value)  $default,){
final _that = this;
switch (_that) {
case _PlaceSearchResultDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaceSearchResultDto value)?  $default,){
final _that = this;
switch (_that) {
case _PlaceSearchResultDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String kind,  PlaceDto? place)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaceSearchResultDto() when $default != null:
return $default(_that.kind,_that.place);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String kind,  PlaceDto? place)  $default,) {final _that = this;
switch (_that) {
case _PlaceSearchResultDto():
return $default(_that.kind,_that.place);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String kind,  PlaceDto? place)?  $default,) {final _that = this;
switch (_that) {
case _PlaceSearchResultDto() when $default != null:
return $default(_that.kind,_that.place);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _PlaceSearchResultDto implements PlaceSearchResultDto {
  const _PlaceSearchResultDto({required this.kind, this.place});
  factory _PlaceSearchResultDto.fromJson(Map<String, dynamic> json) => _$PlaceSearchResultDtoFromJson(json);

@override final  String kind;
@override final  PlaceDto? place;

/// Create a copy of PlaceSearchResultDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceSearchResultDtoCopyWith<_PlaceSearchResultDto> get copyWith => __$PlaceSearchResultDtoCopyWithImpl<_PlaceSearchResultDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlaceSearchResultDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceSearchResultDto&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.place, place) || other.place == place));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,place);
}

@override
String toString() {
    return 'PlaceSearchResultDto(kind: $kind, place: $place)';
}


}

/// @nodoc
abstract mixin class _$PlaceSearchResultDtoCopyWith<$Res> implements $PlaceSearchResultDtoCopyWith<$Res> {
  factory _$PlaceSearchResultDtoCopyWith(_PlaceSearchResultDto value, $Res Function(_PlaceSearchResultDto) _then) = __$PlaceSearchResultDtoCopyWithImpl;
@override @useResult
$Res call({
 String kind, PlaceDto? place
});


@override $PlaceDtoCopyWith<$Res>? get place;

}
/// @nodoc
class __$PlaceSearchResultDtoCopyWithImpl<$Res>
    implements _$PlaceSearchResultDtoCopyWith<$Res> {
  __$PlaceSearchResultDtoCopyWithImpl(this._self, this._then);

  final _PlaceSearchResultDto _self;
  final $Res Function(_PlaceSearchResultDto) _then;

/// Create a copy of PlaceSearchResultDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? place = freezed,}) {
  return _then(_PlaceSearchResultDto(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as PlaceDto?,
  ));
}

/// Create a copy of PlaceSearchResultDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceDtoCopyWith<$Res>? get place {
    if (_self.place == null) {
    return null;
  }

  return $PlaceDtoCopyWith<$Res>(_self.place!, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}

// dart format on
