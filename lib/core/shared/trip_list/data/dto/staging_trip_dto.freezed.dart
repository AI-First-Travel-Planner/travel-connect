// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'staging_trip_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StagingTripStopDto {

 String get destinationId; String get name; int get order;
/// Create a copy of StagingTripStopDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StagingTripStopDtoCopyWith<StagingTripStopDto> get copyWith => _$StagingTripStopDtoCopyWithImpl<StagingTripStopDto>(this as StagingTripStopDto, _$identity);

  /// Serializes this StagingTripStopDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StagingTripStopDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StagingTripStopDto&&(identical(other.destinationId, _this.destinationId) || other.destinationId == _this.destinationId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.order, _this.order) || other.order == _this.order));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StagingTripStopDto;
  return Object.hash(runtimeType,_this.destinationId,_this.name,_this.order);
}

@override
String toString() {
  final _this = this as StagingTripStopDto;
  return 'StagingTripStopDto(destinationId: ${_this.destinationId}, name: ${_this.name}, order: ${_this.order})';
}


}

/// @nodoc
abstract mixin class $StagingTripStopDtoCopyWith<$Res>  {
  factory $StagingTripStopDtoCopyWith(StagingTripStopDto value, $Res Function(StagingTripStopDto) _then) = _$StagingTripStopDtoCopyWithImpl;
@useResult
$Res call({
 String destinationId, String name, int order
});




}
/// @nodoc
class _$StagingTripStopDtoCopyWithImpl<$Res>
    implements $StagingTripStopDtoCopyWith<$Res> {
  _$StagingTripStopDtoCopyWithImpl(this._self, this._then);

  final StagingTripStopDto _self;
  final $Res Function(StagingTripStopDto) _then;

/// Create a copy of StagingTripStopDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? destinationId = null,Object? name = null,Object? order = null,}) {
  return _then(StagingTripStopDto(
destinationId: null == destinationId ? _self.destinationId : destinationId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [StagingTripStopDto].
extension StagingTripStopDtoPatterns on StagingTripStopDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StagingTripStopDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StagingTripStopDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StagingTripStopDto value)  $default,){
final _that = this;
switch (_that) {
case _StagingTripStopDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StagingTripStopDto value)?  $default,){
final _that = this;
switch (_that) {
case _StagingTripStopDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String destinationId,  String name,  int order)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StagingTripStopDto() when $default != null:
return $default(_that.destinationId,_that.name,_that.order);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String destinationId,  String name,  int order)  $default,) {final _that = this;
switch (_that) {
case _StagingTripStopDto():
return $default(_that.destinationId,_that.name,_that.order);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String destinationId,  String name,  int order)?  $default,) {final _that = this;
switch (_that) {
case _StagingTripStopDto() when $default != null:
return $default(_that.destinationId,_that.name,_that.order);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StagingTripStopDto implements StagingTripStopDto {
  const _StagingTripStopDto({required this.destinationId, required this.name, required this.order});
  factory _StagingTripStopDto.fromJson(Map<String, dynamic> json) => _$StagingTripStopDtoFromJson(json);

@override final  String destinationId;
@override final  String name;
@override final  int order;

/// Create a copy of StagingTripStopDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StagingTripStopDtoCopyWith<_StagingTripStopDto> get copyWith => __$StagingTripStopDtoCopyWithImpl<_StagingTripStopDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StagingTripStopDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StagingTripStopDto&&(identical(other.destinationId, destinationId) || other.destinationId == destinationId)&&(identical(other.name, name) || other.name == name)&&(identical(other.order, order) || other.order == order));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,destinationId,name,order);
}

@override
String toString() {
    return 'StagingTripStopDto(destinationId: $destinationId, name: $name, order: $order)';
}


}

/// @nodoc
abstract mixin class _$StagingTripStopDtoCopyWith<$Res> implements $StagingTripStopDtoCopyWith<$Res> {
  factory _$StagingTripStopDtoCopyWith(_StagingTripStopDto value, $Res Function(_StagingTripStopDto) _then) = __$StagingTripStopDtoCopyWithImpl;
@override @useResult
$Res call({
 String destinationId, String name, int order
});




}
/// @nodoc
class __$StagingTripStopDtoCopyWithImpl<$Res>
    implements _$StagingTripStopDtoCopyWith<$Res> {
  __$StagingTripStopDtoCopyWithImpl(this._self, this._then);

  final _StagingTripStopDto _self;
  final $Res Function(_StagingTripStopDto) _then;

/// Create a copy of StagingTripStopDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? destinationId = null,Object? name = null,Object? order = null,}) {
  return _then(_StagingTripStopDto(
destinationId: null == destinationId ? _self.destinationId : destinationId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$StagingTripPlanningDto {

 String get jobStatus; bool get optionsPending;
/// Create a copy of StagingTripPlanningDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StagingTripPlanningDtoCopyWith<StagingTripPlanningDto> get copyWith => _$StagingTripPlanningDtoCopyWithImpl<StagingTripPlanningDto>(this as StagingTripPlanningDto, _$identity);

  /// Serializes this StagingTripPlanningDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StagingTripPlanningDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StagingTripPlanningDto&&(identical(other.jobStatus, _this.jobStatus) || other.jobStatus == _this.jobStatus)&&(identical(other.optionsPending, _this.optionsPending) || other.optionsPending == _this.optionsPending));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StagingTripPlanningDto;
  return Object.hash(runtimeType,_this.jobStatus,_this.optionsPending);
}

@override
String toString() {
  final _this = this as StagingTripPlanningDto;
  return 'StagingTripPlanningDto(jobStatus: ${_this.jobStatus}, optionsPending: ${_this.optionsPending})';
}


}

/// @nodoc
abstract mixin class $StagingTripPlanningDtoCopyWith<$Res>  {
  factory $StagingTripPlanningDtoCopyWith(StagingTripPlanningDto value, $Res Function(StagingTripPlanningDto) _then) = _$StagingTripPlanningDtoCopyWithImpl;
@useResult
$Res call({
 String jobStatus, bool optionsPending
});




}
/// @nodoc
class _$StagingTripPlanningDtoCopyWithImpl<$Res>
    implements $StagingTripPlanningDtoCopyWith<$Res> {
  _$StagingTripPlanningDtoCopyWithImpl(this._self, this._then);

  final StagingTripPlanningDto _self;
  final $Res Function(StagingTripPlanningDto) _then;

/// Create a copy of StagingTripPlanningDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? jobStatus = null,Object? optionsPending = null,}) {
  return _then(StagingTripPlanningDto(
jobStatus: null == jobStatus ? _self.jobStatus : jobStatus // ignore: cast_nullable_to_non_nullable
as String,optionsPending: null == optionsPending ? _self.optionsPending : optionsPending // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [StagingTripPlanningDto].
extension StagingTripPlanningDtoPatterns on StagingTripPlanningDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StagingTripPlanningDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StagingTripPlanningDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StagingTripPlanningDto value)  $default,){
final _that = this;
switch (_that) {
case _StagingTripPlanningDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StagingTripPlanningDto value)?  $default,){
final _that = this;
switch (_that) {
case _StagingTripPlanningDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String jobStatus,  bool optionsPending)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StagingTripPlanningDto() when $default != null:
return $default(_that.jobStatus,_that.optionsPending);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String jobStatus,  bool optionsPending)  $default,) {final _that = this;
switch (_that) {
case _StagingTripPlanningDto():
return $default(_that.jobStatus,_that.optionsPending);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String jobStatus,  bool optionsPending)?  $default,) {final _that = this;
switch (_that) {
case _StagingTripPlanningDto() when $default != null:
return $default(_that.jobStatus,_that.optionsPending);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StagingTripPlanningDto implements StagingTripPlanningDto {
  const _StagingTripPlanningDto({required this.jobStatus, required this.optionsPending});
  factory _StagingTripPlanningDto.fromJson(Map<String, dynamic> json) => _$StagingTripPlanningDtoFromJson(json);

@override final  String jobStatus;
@override final  bool optionsPending;

/// Create a copy of StagingTripPlanningDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StagingTripPlanningDtoCopyWith<_StagingTripPlanningDto> get copyWith => __$StagingTripPlanningDtoCopyWithImpl<_StagingTripPlanningDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StagingTripPlanningDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StagingTripPlanningDto&&(identical(other.jobStatus, jobStatus) || other.jobStatus == jobStatus)&&(identical(other.optionsPending, optionsPending) || other.optionsPending == optionsPending));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,jobStatus,optionsPending);
}

@override
String toString() {
    return 'StagingTripPlanningDto(jobStatus: $jobStatus, optionsPending: $optionsPending)';
}


}

/// @nodoc
abstract mixin class _$StagingTripPlanningDtoCopyWith<$Res> implements $StagingTripPlanningDtoCopyWith<$Res> {
  factory _$StagingTripPlanningDtoCopyWith(_StagingTripPlanningDto value, $Res Function(_StagingTripPlanningDto) _then) = __$StagingTripPlanningDtoCopyWithImpl;
@override @useResult
$Res call({
 String jobStatus, bool optionsPending
});




}
/// @nodoc
class __$StagingTripPlanningDtoCopyWithImpl<$Res>
    implements _$StagingTripPlanningDtoCopyWith<$Res> {
  __$StagingTripPlanningDtoCopyWithImpl(this._self, this._then);

  final _StagingTripPlanningDto _self;
  final $Res Function(_StagingTripPlanningDto) _then;

/// Create a copy of StagingTripPlanningDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? jobStatus = null,Object? optionsPending = null,}) {
  return _then(_StagingTripPlanningDto(
jobStatus: null == jobStatus ? _self.jobStatus : jobStatus // ignore: cast_nullable_to_non_nullable
as String,optionsPending: null == optionsPending ? _self.optionsPending : optionsPending // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$StagingTripSummaryDto {

 String get id; List<StagingTripStopDto> get destinations; String? get startDate; String? get endDate; int? get calendarDays; bool get hasItinerary; bool get itineraryMismatch; StagingTripPlanningDto? get planning; String? get updatedAt; String? get myRole; int? get memberCount;
/// Create a copy of StagingTripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StagingTripSummaryDtoCopyWith<StagingTripSummaryDto> get copyWith => _$StagingTripSummaryDtoCopyWithImpl<StagingTripSummaryDto>(this as StagingTripSummaryDto, _$identity);

  /// Serializes this StagingTripSummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StagingTripSummaryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StagingTripSummaryDto&&(identical(other.id, _this.id) || other.id == _this.id)&&const DeepCollectionEquality().equals(other.destinations, _this.destinations)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.calendarDays, _this.calendarDays) || other.calendarDays == _this.calendarDays)&&(identical(other.hasItinerary, _this.hasItinerary) || other.hasItinerary == _this.hasItinerary)&&(identical(other.itineraryMismatch, _this.itineraryMismatch) || other.itineraryMismatch == _this.itineraryMismatch)&&(identical(other.planning, _this.planning) || other.planning == _this.planning)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.myRole, _this.myRole) || other.myRole == _this.myRole)&&(identical(other.memberCount, _this.memberCount) || other.memberCount == _this.memberCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StagingTripSummaryDto;
  return Object.hash(runtimeType,_this.id,const DeepCollectionEquality().hash(_this.destinations),_this.startDate,_this.endDate,_this.calendarDays,_this.hasItinerary,_this.itineraryMismatch,_this.planning,_this.updatedAt,_this.myRole,_this.memberCount);
}

@override
String toString() {
  final _this = this as StagingTripSummaryDto;
  return 'StagingTripSummaryDto(id: ${_this.id}, destinations: ${_this.destinations}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, calendarDays: ${_this.calendarDays}, hasItinerary: ${_this.hasItinerary}, itineraryMismatch: ${_this.itineraryMismatch}, planning: ${_this.planning}, updatedAt: ${_this.updatedAt}, myRole: ${_this.myRole}, memberCount: ${_this.memberCount})';
}


}

/// @nodoc
abstract mixin class $StagingTripSummaryDtoCopyWith<$Res>  {
  factory $StagingTripSummaryDtoCopyWith(StagingTripSummaryDto value, $Res Function(StagingTripSummaryDto) _then) = _$StagingTripSummaryDtoCopyWithImpl;
@useResult
$Res call({
 String id, List<StagingTripStopDto> destinations, String? startDate, String? endDate, int? calendarDays, bool hasItinerary, bool itineraryMismatch, StagingTripPlanningDto? planning, String? updatedAt, String? myRole, int? memberCount
});


$StagingTripPlanningDtoCopyWith<$Res>? get planning;

}
/// @nodoc
class _$StagingTripSummaryDtoCopyWithImpl<$Res>
    implements $StagingTripSummaryDtoCopyWith<$Res> {
  _$StagingTripSummaryDtoCopyWithImpl(this._self, this._then);

  final StagingTripSummaryDto _self;
  final $Res Function(StagingTripSummaryDto) _then;

/// Create a copy of StagingTripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? destinations = null,Object? startDate = freezed,Object? endDate = freezed,Object? calendarDays = freezed,Object? hasItinerary = null,Object? itineraryMismatch = null,Object? planning = freezed,Object? updatedAt = freezed,Object? myRole = freezed,Object? memberCount = freezed,}) {
  return _then(StagingTripSummaryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,destinations: null == destinations ? _self.destinations : destinations // ignore: cast_nullable_to_non_nullable
as List<StagingTripStopDto>,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String?,calendarDays: freezed == calendarDays ? _self.calendarDays : calendarDays // ignore: cast_nullable_to_non_nullable
as int?,hasItinerary: null == hasItinerary ? _self.hasItinerary : hasItinerary // ignore: cast_nullable_to_non_nullable
as bool,itineraryMismatch: null == itineraryMismatch ? _self.itineraryMismatch : itineraryMismatch // ignore: cast_nullable_to_non_nullable
as bool,planning: freezed == planning ? _self.planning : planning // ignore: cast_nullable_to_non_nullable
as StagingTripPlanningDto?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,myRole: freezed == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as String?,memberCount: freezed == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of StagingTripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StagingTripPlanningDtoCopyWith<$Res>? get planning {
    if (_self.planning == null) {
    return null;
  }

  return $StagingTripPlanningDtoCopyWith<$Res>(_self.planning!, (value) {
    return _then(_self.copyWith(planning: value));
  });
}
}


/// Adds pattern-matching-related methods to [StagingTripSummaryDto].
extension StagingTripSummaryDtoPatterns on StagingTripSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StagingTripSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StagingTripSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StagingTripSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _StagingTripSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StagingTripSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _StagingTripSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  List<StagingTripStopDto> destinations,  String? startDate,  String? endDate,  int? calendarDays,  bool hasItinerary,  bool itineraryMismatch,  StagingTripPlanningDto? planning,  String? updatedAt,  String? myRole,  int? memberCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StagingTripSummaryDto() when $default != null:
return $default(_that.id,_that.destinations,_that.startDate,_that.endDate,_that.calendarDays,_that.hasItinerary,_that.itineraryMismatch,_that.planning,_that.updatedAt,_that.myRole,_that.memberCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  List<StagingTripStopDto> destinations,  String? startDate,  String? endDate,  int? calendarDays,  bool hasItinerary,  bool itineraryMismatch,  StagingTripPlanningDto? planning,  String? updatedAt,  String? myRole,  int? memberCount)  $default,) {final _that = this;
switch (_that) {
case _StagingTripSummaryDto():
return $default(_that.id,_that.destinations,_that.startDate,_that.endDate,_that.calendarDays,_that.hasItinerary,_that.itineraryMismatch,_that.planning,_that.updatedAt,_that.myRole,_that.memberCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  List<StagingTripStopDto> destinations,  String? startDate,  String? endDate,  int? calendarDays,  bool hasItinerary,  bool itineraryMismatch,  StagingTripPlanningDto? planning,  String? updatedAt,  String? myRole,  int? memberCount)?  $default,) {final _that = this;
switch (_that) {
case _StagingTripSummaryDto() when $default != null:
return $default(_that.id,_that.destinations,_that.startDate,_that.endDate,_that.calendarDays,_that.hasItinerary,_that.itineraryMismatch,_that.planning,_that.updatedAt,_that.myRole,_that.memberCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StagingTripSummaryDto implements StagingTripSummaryDto {
  const _StagingTripSummaryDto({required this.id, required  List<StagingTripStopDto> destinations, this.startDate, this.endDate, this.calendarDays, required this.hasItinerary, required this.itineraryMismatch, this.planning, this.updatedAt, this.myRole, this.memberCount}): _destinations = destinations;
  factory _StagingTripSummaryDto.fromJson(Map<String, dynamic> json) => _$StagingTripSummaryDtoFromJson(json);

@override final  String id;
 final  List<StagingTripStopDto> _destinations;
@override List<StagingTripStopDto> get destinations {
  if (_destinations is EqualUnmodifiableListView) return _destinations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_destinations);
}

@override final  String? startDate;
@override final  String? endDate;
@override final  int? calendarDays;
@override final  bool hasItinerary;
@override final  bool itineraryMismatch;
@override final  StagingTripPlanningDto? planning;
@override final  String? updatedAt;
@override final  String? myRole;
@override final  int? memberCount;

/// Create a copy of StagingTripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StagingTripSummaryDtoCopyWith<_StagingTripSummaryDto> get copyWith => __$StagingTripSummaryDtoCopyWithImpl<_StagingTripSummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StagingTripSummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StagingTripSummaryDto&&(identical(other.id, id) || other.id == id)&&const DeepCollectionEquality().equals(other.destinations, _destinations)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.calendarDays, calendarDays) || other.calendarDays == calendarDays)&&(identical(other.hasItinerary, hasItinerary) || other.hasItinerary == hasItinerary)&&(identical(other.itineraryMismatch, itineraryMismatch) || other.itineraryMismatch == itineraryMismatch)&&(identical(other.planning, planning) || other.planning == planning)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.myRole, myRole) || other.myRole == myRole)&&(identical(other.memberCount, memberCount) || other.memberCount == memberCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,const DeepCollectionEquality().hash(_destinations),startDate,endDate,calendarDays,hasItinerary,itineraryMismatch,planning,updatedAt,myRole,memberCount);
}

@override
String toString() {
    return 'StagingTripSummaryDto(id: $id, destinations: $destinations, startDate: $startDate, endDate: $endDate, calendarDays: $calendarDays, hasItinerary: $hasItinerary, itineraryMismatch: $itineraryMismatch, planning: $planning, updatedAt: $updatedAt, myRole: $myRole, memberCount: $memberCount)';
}


}

/// @nodoc
abstract mixin class _$StagingTripSummaryDtoCopyWith<$Res> implements $StagingTripSummaryDtoCopyWith<$Res> {
  factory _$StagingTripSummaryDtoCopyWith(_StagingTripSummaryDto value, $Res Function(_StagingTripSummaryDto) _then) = __$StagingTripSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, List<StagingTripStopDto> destinations, String? startDate, String? endDate, int? calendarDays, bool hasItinerary, bool itineraryMismatch, StagingTripPlanningDto? planning, String? updatedAt, String? myRole, int? memberCount
});


@override $StagingTripPlanningDtoCopyWith<$Res>? get planning;

}
/// @nodoc
class __$StagingTripSummaryDtoCopyWithImpl<$Res>
    implements _$StagingTripSummaryDtoCopyWith<$Res> {
  __$StagingTripSummaryDtoCopyWithImpl(this._self, this._then);

  final _StagingTripSummaryDto _self;
  final $Res Function(_StagingTripSummaryDto) _then;

/// Create a copy of StagingTripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? destinations = null,Object? startDate = freezed,Object? endDate = freezed,Object? calendarDays = freezed,Object? hasItinerary = null,Object? itineraryMismatch = null,Object? planning = freezed,Object? updatedAt = freezed,Object? myRole = freezed,Object? memberCount = freezed,}) {
  return _then(_StagingTripSummaryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,destinations: null == destinations ? _self._destinations : destinations // ignore: cast_nullable_to_non_nullable
as List<StagingTripStopDto>,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String?,calendarDays: freezed == calendarDays ? _self.calendarDays : calendarDays // ignore: cast_nullable_to_non_nullable
as int?,hasItinerary: null == hasItinerary ? _self.hasItinerary : hasItinerary // ignore: cast_nullable_to_non_nullable
as bool,itineraryMismatch: null == itineraryMismatch ? _self.itineraryMismatch : itineraryMismatch // ignore: cast_nullable_to_non_nullable
as bool,planning: freezed == planning ? _self.planning : planning // ignore: cast_nullable_to_non_nullable
as StagingTripPlanningDto?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,myRole: freezed == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as String?,memberCount: freezed == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of StagingTripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StagingTripPlanningDtoCopyWith<$Res>? get planning {
    if (_self.planning == null) {
    return null;
  }

  return $StagingTripPlanningDtoCopyWith<$Res>(_self.planning!, (value) {
    return _then(_self.copyWith(planning: value));
  });
}
}


/// @nodoc
mixin _$StagingTripStateDto {

 String get id; bool get hasItinerary; StagingTripPlanningDto? get planning; int? get memberCount;
/// Create a copy of StagingTripStateDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StagingTripStateDtoCopyWith<StagingTripStateDto> get copyWith => _$StagingTripStateDtoCopyWithImpl<StagingTripStateDto>(this as StagingTripStateDto, _$identity);

  /// Serializes this StagingTripStateDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StagingTripStateDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StagingTripStateDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.hasItinerary, _this.hasItinerary) || other.hasItinerary == _this.hasItinerary)&&(identical(other.planning, _this.planning) || other.planning == _this.planning)&&(identical(other.memberCount, _this.memberCount) || other.memberCount == _this.memberCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StagingTripStateDto;
  return Object.hash(runtimeType,_this.id,_this.hasItinerary,_this.planning,_this.memberCount);
}

@override
String toString() {
  final _this = this as StagingTripStateDto;
  return 'StagingTripStateDto(id: ${_this.id}, hasItinerary: ${_this.hasItinerary}, planning: ${_this.planning}, memberCount: ${_this.memberCount})';
}


}

/// @nodoc
abstract mixin class $StagingTripStateDtoCopyWith<$Res>  {
  factory $StagingTripStateDtoCopyWith(StagingTripStateDto value, $Res Function(StagingTripStateDto) _then) = _$StagingTripStateDtoCopyWithImpl;
@useResult
$Res call({
 String id, bool hasItinerary, StagingTripPlanningDto? planning, int? memberCount
});


$StagingTripPlanningDtoCopyWith<$Res>? get planning;

}
/// @nodoc
class _$StagingTripStateDtoCopyWithImpl<$Res>
    implements $StagingTripStateDtoCopyWith<$Res> {
  _$StagingTripStateDtoCopyWithImpl(this._self, this._then);

  final StagingTripStateDto _self;
  final $Res Function(StagingTripStateDto) _then;

/// Create a copy of StagingTripStateDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? hasItinerary = null,Object? planning = freezed,Object? memberCount = freezed,}) {
  return _then(StagingTripStateDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,hasItinerary: null == hasItinerary ? _self.hasItinerary : hasItinerary // ignore: cast_nullable_to_non_nullable
as bool,planning: freezed == planning ? _self.planning : planning // ignore: cast_nullable_to_non_nullable
as StagingTripPlanningDto?,memberCount: freezed == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of StagingTripStateDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StagingTripPlanningDtoCopyWith<$Res>? get planning {
    if (_self.planning == null) {
    return null;
  }

  return $StagingTripPlanningDtoCopyWith<$Res>(_self.planning!, (value) {
    return _then(_self.copyWith(planning: value));
  });
}
}


/// Adds pattern-matching-related methods to [StagingTripStateDto].
extension StagingTripStateDtoPatterns on StagingTripStateDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StagingTripStateDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StagingTripStateDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StagingTripStateDto value)  $default,){
final _that = this;
switch (_that) {
case _StagingTripStateDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StagingTripStateDto value)?  $default,){
final _that = this;
switch (_that) {
case _StagingTripStateDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  bool hasItinerary,  StagingTripPlanningDto? planning,  int? memberCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StagingTripStateDto() when $default != null:
return $default(_that.id,_that.hasItinerary,_that.planning,_that.memberCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  bool hasItinerary,  StagingTripPlanningDto? planning,  int? memberCount)  $default,) {final _that = this;
switch (_that) {
case _StagingTripStateDto():
return $default(_that.id,_that.hasItinerary,_that.planning,_that.memberCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  bool hasItinerary,  StagingTripPlanningDto? planning,  int? memberCount)?  $default,) {final _that = this;
switch (_that) {
case _StagingTripStateDto() when $default != null:
return $default(_that.id,_that.hasItinerary,_that.planning,_that.memberCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StagingTripStateDto implements StagingTripStateDto {
  const _StagingTripStateDto({required this.id, required this.hasItinerary, this.planning, this.memberCount});
  factory _StagingTripStateDto.fromJson(Map<String, dynamic> json) => _$StagingTripStateDtoFromJson(json);

@override final  String id;
@override final  bool hasItinerary;
@override final  StagingTripPlanningDto? planning;
@override final  int? memberCount;

/// Create a copy of StagingTripStateDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StagingTripStateDtoCopyWith<_StagingTripStateDto> get copyWith => __$StagingTripStateDtoCopyWithImpl<_StagingTripStateDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StagingTripStateDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StagingTripStateDto&&(identical(other.id, id) || other.id == id)&&(identical(other.hasItinerary, hasItinerary) || other.hasItinerary == hasItinerary)&&(identical(other.planning, planning) || other.planning == planning)&&(identical(other.memberCount, memberCount) || other.memberCount == memberCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,hasItinerary,planning,memberCount);
}

@override
String toString() {
    return 'StagingTripStateDto(id: $id, hasItinerary: $hasItinerary, planning: $planning, memberCount: $memberCount)';
}


}

/// @nodoc
abstract mixin class _$StagingTripStateDtoCopyWith<$Res> implements $StagingTripStateDtoCopyWith<$Res> {
  factory _$StagingTripStateDtoCopyWith(_StagingTripStateDto value, $Res Function(_StagingTripStateDto) _then) = __$StagingTripStateDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, bool hasItinerary, StagingTripPlanningDto? planning, int? memberCount
});


@override $StagingTripPlanningDtoCopyWith<$Res>? get planning;

}
/// @nodoc
class __$StagingTripStateDtoCopyWithImpl<$Res>
    implements _$StagingTripStateDtoCopyWith<$Res> {
  __$StagingTripStateDtoCopyWithImpl(this._self, this._then);

  final _StagingTripStateDto _self;
  final $Res Function(_StagingTripStateDto) _then;

/// Create a copy of StagingTripStateDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? hasItinerary = null,Object? planning = freezed,Object? memberCount = freezed,}) {
  return _then(_StagingTripStateDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,hasItinerary: null == hasItinerary ? _self.hasItinerary : hasItinerary // ignore: cast_nullable_to_non_nullable
as bool,planning: freezed == planning ? _self.planning : planning // ignore: cast_nullable_to_non_nullable
as StagingTripPlanningDto?,memberCount: freezed == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of StagingTripStateDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StagingTripPlanningDtoCopyWith<$Res>? get planning {
    if (_self.planning == null) {
    return null;
  }

  return $StagingTripPlanningDtoCopyWith<$Res>(_self.planning!, (value) {
    return _then(_self.copyWith(planning: value));
  });
}
}


/// @nodoc
mixin _$StagingTripDeletedDto {

 String get id; String get deletedAt;
/// Create a copy of StagingTripDeletedDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StagingTripDeletedDtoCopyWith<StagingTripDeletedDto> get copyWith => _$StagingTripDeletedDtoCopyWithImpl<StagingTripDeletedDto>(this as StagingTripDeletedDto, _$identity);

  /// Serializes this StagingTripDeletedDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StagingTripDeletedDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StagingTripDeletedDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StagingTripDeletedDto;
  return Object.hash(runtimeType,_this.id,_this.deletedAt);
}

@override
String toString() {
  final _this = this as StagingTripDeletedDto;
  return 'StagingTripDeletedDto(id: ${_this.id}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $StagingTripDeletedDtoCopyWith<$Res>  {
  factory $StagingTripDeletedDtoCopyWith(StagingTripDeletedDto value, $Res Function(StagingTripDeletedDto) _then) = _$StagingTripDeletedDtoCopyWithImpl;
@useResult
$Res call({
 String id, String deletedAt
});




}
/// @nodoc
class _$StagingTripDeletedDtoCopyWithImpl<$Res>
    implements $StagingTripDeletedDtoCopyWith<$Res> {
  _$StagingTripDeletedDtoCopyWithImpl(this._self, this._then);

  final StagingTripDeletedDto _self;
  final $Res Function(StagingTripDeletedDto) _then;

/// Create a copy of StagingTripDeletedDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? deletedAt = null,}) {
  return _then(StagingTripDeletedDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,deletedAt: null == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [StagingTripDeletedDto].
extension StagingTripDeletedDtoPatterns on StagingTripDeletedDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StagingTripDeletedDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StagingTripDeletedDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StagingTripDeletedDto value)  $default,){
final _that = this;
switch (_that) {
case _StagingTripDeletedDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StagingTripDeletedDto value)?  $default,){
final _that = this;
switch (_that) {
case _StagingTripDeletedDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StagingTripDeletedDto() when $default != null:
return $default(_that.id,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String deletedAt)  $default,) {final _that = this;
switch (_that) {
case _StagingTripDeletedDto():
return $default(_that.id,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _StagingTripDeletedDto() when $default != null:
return $default(_that.id,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StagingTripDeletedDto implements StagingTripDeletedDto {
  const _StagingTripDeletedDto({required this.id, required this.deletedAt});
  factory _StagingTripDeletedDto.fromJson(Map<String, dynamic> json) => _$StagingTripDeletedDtoFromJson(json);

@override final  String id;
@override final  String deletedAt;

/// Create a copy of StagingTripDeletedDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StagingTripDeletedDtoCopyWith<_StagingTripDeletedDto> get copyWith => __$StagingTripDeletedDtoCopyWithImpl<_StagingTripDeletedDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StagingTripDeletedDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StagingTripDeletedDto&&(identical(other.id, id) || other.id == id)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,deletedAt);
}

@override
String toString() {
    return 'StagingTripDeletedDto(id: $id, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$StagingTripDeletedDtoCopyWith<$Res> implements $StagingTripDeletedDtoCopyWith<$Res> {
  factory _$StagingTripDeletedDtoCopyWith(_StagingTripDeletedDto value, $Res Function(_StagingTripDeletedDto) _then) = __$StagingTripDeletedDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String deletedAt
});




}
/// @nodoc
class __$StagingTripDeletedDtoCopyWithImpl<$Res>
    implements _$StagingTripDeletedDtoCopyWith<$Res> {
  __$StagingTripDeletedDtoCopyWithImpl(this._self, this._then);

  final _StagingTripDeletedDto _self;
  final $Res Function(_StagingTripDeletedDto) _then;

/// Create a copy of StagingTripDeletedDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? deletedAt = null,}) {
  return _then(_StagingTripDeletedDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,deletedAt: null == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$StagingPaginationDto {

 int get limit; int get offset; int get total;
/// Create a copy of StagingPaginationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StagingPaginationDtoCopyWith<StagingPaginationDto> get copyWith => _$StagingPaginationDtoCopyWithImpl<StagingPaginationDto>(this as StagingPaginationDto, _$identity);

  /// Serializes this StagingPaginationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StagingPaginationDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StagingPaginationDto&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.offset, _this.offset) || other.offset == _this.offset)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StagingPaginationDto;
  return Object.hash(runtimeType,_this.limit,_this.offset,_this.total);
}

@override
String toString() {
  final _this = this as StagingPaginationDto;
  return 'StagingPaginationDto(limit: ${_this.limit}, offset: ${_this.offset}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $StagingPaginationDtoCopyWith<$Res>  {
  factory $StagingPaginationDtoCopyWith(StagingPaginationDto value, $Res Function(StagingPaginationDto) _then) = _$StagingPaginationDtoCopyWithImpl;
@useResult
$Res call({
 int limit, int offset, int total
});




}
/// @nodoc
class _$StagingPaginationDtoCopyWithImpl<$Res>
    implements $StagingPaginationDtoCopyWith<$Res> {
  _$StagingPaginationDtoCopyWithImpl(this._self, this._then);

  final StagingPaginationDto _self;
  final $Res Function(StagingPaginationDto) _then;

/// Create a copy of StagingPaginationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? limit = null,Object? offset = null,Object? total = null,}) {
  return _then(StagingPaginationDto(
limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [StagingPaginationDto].
extension StagingPaginationDtoPatterns on StagingPaginationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StagingPaginationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StagingPaginationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StagingPaginationDto value)  $default,){
final _that = this;
switch (_that) {
case _StagingPaginationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StagingPaginationDto value)?  $default,){
final _that = this;
switch (_that) {
case _StagingPaginationDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int limit,  int offset,  int total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StagingPaginationDto() when $default != null:
return $default(_that.limit,_that.offset,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int limit,  int offset,  int total)  $default,) {final _that = this;
switch (_that) {
case _StagingPaginationDto():
return $default(_that.limit,_that.offset,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int limit,  int offset,  int total)?  $default,) {final _that = this;
switch (_that) {
case _StagingPaginationDto() when $default != null:
return $default(_that.limit,_that.offset,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StagingPaginationDto implements StagingPaginationDto {
  const _StagingPaginationDto({required this.limit, required this.offset, required this.total});
  factory _StagingPaginationDto.fromJson(Map<String, dynamic> json) => _$StagingPaginationDtoFromJson(json);

@override final  int limit;
@override final  int offset;
@override final  int total;

/// Create a copy of StagingPaginationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StagingPaginationDtoCopyWith<_StagingPaginationDto> get copyWith => __$StagingPaginationDtoCopyWithImpl<_StagingPaginationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StagingPaginationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StagingPaginationDto&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.offset, offset) || other.offset == offset)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,limit,offset,total);
}

@override
String toString() {
    return 'StagingPaginationDto(limit: $limit, offset: $offset, total: $total)';
}


}

/// @nodoc
abstract mixin class _$StagingPaginationDtoCopyWith<$Res> implements $StagingPaginationDtoCopyWith<$Res> {
  factory _$StagingPaginationDtoCopyWith(_StagingPaginationDto value, $Res Function(_StagingPaginationDto) _then) = __$StagingPaginationDtoCopyWithImpl;
@override @useResult
$Res call({
 int limit, int offset, int total
});




}
/// @nodoc
class __$StagingPaginationDtoCopyWithImpl<$Res>
    implements _$StagingPaginationDtoCopyWith<$Res> {
  __$StagingPaginationDtoCopyWithImpl(this._self, this._then);

  final _StagingPaginationDto _self;
  final $Res Function(_StagingPaginationDto) _then;

/// Create a copy of StagingPaginationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? limit = null,Object? offset = null,Object? total = null,}) {
  return _then(_StagingPaginationDto(
limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
