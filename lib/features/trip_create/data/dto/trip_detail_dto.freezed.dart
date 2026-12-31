// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trip_detail_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TripDetailPlanningDto {

 String get jobId; String get jobStatus; bool get optionsPending;
/// Create a copy of TripDetailPlanningDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripDetailPlanningDtoCopyWith<TripDetailPlanningDto> get copyWith => _$TripDetailPlanningDtoCopyWithImpl<TripDetailPlanningDto>(this as TripDetailPlanningDto, _$identity);

  /// Serializes this TripDetailPlanningDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripDetailPlanningDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripDetailPlanningDto&&(identical(other.jobId, _this.jobId) || other.jobId == _this.jobId)&&(identical(other.jobStatus, _this.jobStatus) || other.jobStatus == _this.jobStatus)&&(identical(other.optionsPending, _this.optionsPending) || other.optionsPending == _this.optionsPending));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripDetailPlanningDto;
  return Object.hash(runtimeType,_this.jobId,_this.jobStatus,_this.optionsPending);
}

@override
String toString() {
  final _this = this as TripDetailPlanningDto;
  return 'TripDetailPlanningDto(jobId: ${_this.jobId}, jobStatus: ${_this.jobStatus}, optionsPending: ${_this.optionsPending})';
}


}

/// @nodoc
abstract mixin class $TripDetailPlanningDtoCopyWith<$Res>  {
  factory $TripDetailPlanningDtoCopyWith(TripDetailPlanningDto value, $Res Function(TripDetailPlanningDto) _then) = _$TripDetailPlanningDtoCopyWithImpl;
@useResult
$Res call({
 String jobId, String jobStatus, bool optionsPending
});




}
/// @nodoc
class _$TripDetailPlanningDtoCopyWithImpl<$Res>
    implements $TripDetailPlanningDtoCopyWith<$Res> {
  _$TripDetailPlanningDtoCopyWithImpl(this._self, this._then);

  final TripDetailPlanningDto _self;
  final $Res Function(TripDetailPlanningDto) _then;

/// Create a copy of TripDetailPlanningDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? jobId = null,Object? jobStatus = null,Object? optionsPending = null,}) {
  return _then(TripDetailPlanningDto(
jobId: null == jobId ? _self.jobId : jobId // ignore: cast_nullable_to_non_nullable
as String,jobStatus: null == jobStatus ? _self.jobStatus : jobStatus // ignore: cast_nullable_to_non_nullable
as String,optionsPending: null == optionsPending ? _self.optionsPending : optionsPending // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TripDetailPlanningDto].
extension TripDetailPlanningDtoPatterns on TripDetailPlanningDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripDetailPlanningDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripDetailPlanningDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripDetailPlanningDto value)  $default,){
final _that = this;
switch (_that) {
case _TripDetailPlanningDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripDetailPlanningDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripDetailPlanningDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String jobId,  String jobStatus,  bool optionsPending)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripDetailPlanningDto() when $default != null:
return $default(_that.jobId,_that.jobStatus,_that.optionsPending);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String jobId,  String jobStatus,  bool optionsPending)  $default,) {final _that = this;
switch (_that) {
case _TripDetailPlanningDto():
return $default(_that.jobId,_that.jobStatus,_that.optionsPending);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String jobId,  String jobStatus,  bool optionsPending)?  $default,) {final _that = this;
switch (_that) {
case _TripDetailPlanningDto() when $default != null:
return $default(_that.jobId,_that.jobStatus,_that.optionsPending);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripDetailPlanningDto implements TripDetailPlanningDto {
  const _TripDetailPlanningDto({required this.jobId, required this.jobStatus, required this.optionsPending});
  factory _TripDetailPlanningDto.fromJson(Map<String, dynamic> json) => _$TripDetailPlanningDtoFromJson(json);

@override final  String jobId;
@override final  String jobStatus;
@override final  bool optionsPending;

/// Create a copy of TripDetailPlanningDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripDetailPlanningDtoCopyWith<_TripDetailPlanningDto> get copyWith => __$TripDetailPlanningDtoCopyWithImpl<_TripDetailPlanningDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripDetailPlanningDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripDetailPlanningDto&&(identical(other.jobId, jobId) || other.jobId == jobId)&&(identical(other.jobStatus, jobStatus) || other.jobStatus == jobStatus)&&(identical(other.optionsPending, optionsPending) || other.optionsPending == optionsPending));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,jobId,jobStatus,optionsPending);
}

@override
String toString() {
    return 'TripDetailPlanningDto(jobId: $jobId, jobStatus: $jobStatus, optionsPending: $optionsPending)';
}


}

/// @nodoc
abstract mixin class _$TripDetailPlanningDtoCopyWith<$Res> implements $TripDetailPlanningDtoCopyWith<$Res> {
  factory _$TripDetailPlanningDtoCopyWith(_TripDetailPlanningDto value, $Res Function(_TripDetailPlanningDto) _then) = __$TripDetailPlanningDtoCopyWithImpl;
@override @useResult
$Res call({
 String jobId, String jobStatus, bool optionsPending
});




}
/// @nodoc
class __$TripDetailPlanningDtoCopyWithImpl<$Res>
    implements _$TripDetailPlanningDtoCopyWith<$Res> {
  __$TripDetailPlanningDtoCopyWithImpl(this._self, this._then);

  final _TripDetailPlanningDto _self;
  final $Res Function(_TripDetailPlanningDto) _then;

/// Create a copy of TripDetailPlanningDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? jobId = null,Object? jobStatus = null,Object? optionsPending = null,}) {
  return _then(_TripDetailPlanningDto(
jobId: null == jobId ? _self.jobId : jobId // ignore: cast_nullable_to_non_nullable
as String,jobStatus: null == jobStatus ? _self.jobStatus : jobStatus // ignore: cast_nullable_to_non_nullable
as String,optionsPending: null == optionsPending ? _self.optionsPending : optionsPending // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$TripDetailDto {

 String get id; int get version; List<StagingTripStopDto> get destinations; String get startDate; String get endDate; int get budgetVnd; String? get departureTime; String? get returnTime; int? get travelerCount; List<String>? get interests; String? get preferredTransport; String? get intercityTransport; bool get hasItinerary; bool get itineraryMismatch; TripDetailPlanningDto? get planning; String? get myRole;
/// Create a copy of TripDetailDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripDetailDtoCopyWith<TripDetailDto> get copyWith => _$TripDetailDtoCopyWithImpl<TripDetailDto>(this as TripDetailDto, _$identity);

  /// Serializes this TripDetailDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripDetailDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripDetailDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.version, _this.version) || other.version == _this.version)&&const DeepCollectionEquality().equals(other.destinations, _this.destinations)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.budgetVnd, _this.budgetVnd) || other.budgetVnd == _this.budgetVnd)&&(identical(other.departureTime, _this.departureTime) || other.departureTime == _this.departureTime)&&(identical(other.returnTime, _this.returnTime) || other.returnTime == _this.returnTime)&&(identical(other.travelerCount, _this.travelerCount) || other.travelerCount == _this.travelerCount)&&const DeepCollectionEquality().equals(other.interests, _this.interests)&&(identical(other.preferredTransport, _this.preferredTransport) || other.preferredTransport == _this.preferredTransport)&&(identical(other.intercityTransport, _this.intercityTransport) || other.intercityTransport == _this.intercityTransport)&&(identical(other.hasItinerary, _this.hasItinerary) || other.hasItinerary == _this.hasItinerary)&&(identical(other.itineraryMismatch, _this.itineraryMismatch) || other.itineraryMismatch == _this.itineraryMismatch)&&(identical(other.planning, _this.planning) || other.planning == _this.planning)&&(identical(other.myRole, _this.myRole) || other.myRole == _this.myRole));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripDetailDto;
  return Object.hash(runtimeType,_this.id,_this.version,const DeepCollectionEquality().hash(_this.destinations),_this.startDate,_this.endDate,_this.budgetVnd,_this.departureTime,_this.returnTime,_this.travelerCount,const DeepCollectionEquality().hash(_this.interests),_this.preferredTransport,_this.intercityTransport,_this.hasItinerary,_this.itineraryMismatch,_this.planning,_this.myRole);
}

@override
String toString() {
  final _this = this as TripDetailDto;
  return 'TripDetailDto(id: ${_this.id}, version: ${_this.version}, destinations: ${_this.destinations}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, budgetVnd: ${_this.budgetVnd}, departureTime: ${_this.departureTime}, returnTime: ${_this.returnTime}, travelerCount: ${_this.travelerCount}, interests: ${_this.interests}, preferredTransport: ${_this.preferredTransport}, intercityTransport: ${_this.intercityTransport}, hasItinerary: ${_this.hasItinerary}, itineraryMismatch: ${_this.itineraryMismatch}, planning: ${_this.planning}, myRole: ${_this.myRole})';
}


}

/// @nodoc
abstract mixin class $TripDetailDtoCopyWith<$Res>  {
  factory $TripDetailDtoCopyWith(TripDetailDto value, $Res Function(TripDetailDto) _then) = _$TripDetailDtoCopyWithImpl;
@useResult
$Res call({
 String id, int version, List<StagingTripStopDto> destinations, String startDate, String endDate, int budgetVnd, String? departureTime, String? returnTime, int? travelerCount, List<String>? interests, String? preferredTransport, String? intercityTransport, bool hasItinerary, bool itineraryMismatch, TripDetailPlanningDto? planning, String? myRole
});


$TripDetailPlanningDtoCopyWith<$Res>? get planning;

}
/// @nodoc
class _$TripDetailDtoCopyWithImpl<$Res>
    implements $TripDetailDtoCopyWith<$Res> {
  _$TripDetailDtoCopyWithImpl(this._self, this._then);

  final TripDetailDto _self;
  final $Res Function(TripDetailDto) _then;

/// Create a copy of TripDetailDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? version = null,Object? destinations = null,Object? startDate = null,Object? endDate = null,Object? budgetVnd = null,Object? departureTime = freezed,Object? returnTime = freezed,Object? travelerCount = freezed,Object? interests = freezed,Object? preferredTransport = freezed,Object? intercityTransport = freezed,Object? hasItinerary = null,Object? itineraryMismatch = null,Object? planning = freezed,Object? myRole = freezed,}) {
  return _then(TripDetailDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,destinations: null == destinations ? _self.destinations : destinations // ignore: cast_nullable_to_non_nullable
as List<StagingTripStopDto>,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String,budgetVnd: null == budgetVnd ? _self.budgetVnd : budgetVnd // ignore: cast_nullable_to_non_nullable
as int,departureTime: freezed == departureTime ? _self.departureTime : departureTime // ignore: cast_nullable_to_non_nullable
as String?,returnTime: freezed == returnTime ? _self.returnTime : returnTime // ignore: cast_nullable_to_non_nullable
as String?,travelerCount: freezed == travelerCount ? _self.travelerCount : travelerCount // ignore: cast_nullable_to_non_nullable
as int?,interests: freezed == interests ? _self.interests : interests // ignore: cast_nullable_to_non_nullable
as List<String>?,preferredTransport: freezed == preferredTransport ? _self.preferredTransport : preferredTransport // ignore: cast_nullable_to_non_nullable
as String?,intercityTransport: freezed == intercityTransport ? _self.intercityTransport : intercityTransport // ignore: cast_nullable_to_non_nullable
as String?,hasItinerary: null == hasItinerary ? _self.hasItinerary : hasItinerary // ignore: cast_nullable_to_non_nullable
as bool,itineraryMismatch: null == itineraryMismatch ? _self.itineraryMismatch : itineraryMismatch // ignore: cast_nullable_to_non_nullable
as bool,planning: freezed == planning ? _self.planning : planning // ignore: cast_nullable_to_non_nullable
as TripDetailPlanningDto?,myRole: freezed == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of TripDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripDetailPlanningDtoCopyWith<$Res>? get planning {
    if (_self.planning == null) {
    return null;
  }

  return $TripDetailPlanningDtoCopyWith<$Res>(_self.planning!, (value) {
    return _then(_self.copyWith(planning: value));
  });
}
}


/// Adds pattern-matching-related methods to [TripDetailDto].
extension TripDetailDtoPatterns on TripDetailDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripDetailDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripDetailDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripDetailDto value)  $default,){
final _that = this;
switch (_that) {
case _TripDetailDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripDetailDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripDetailDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int version,  List<StagingTripStopDto> destinations,  String startDate,  String endDate,  int budgetVnd,  String? departureTime,  String? returnTime,  int? travelerCount,  List<String>? interests,  String? preferredTransport,  String? intercityTransport,  bool hasItinerary,  bool itineraryMismatch,  TripDetailPlanningDto? planning,  String? myRole)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripDetailDto() when $default != null:
return $default(_that.id,_that.version,_that.destinations,_that.startDate,_that.endDate,_that.budgetVnd,_that.departureTime,_that.returnTime,_that.travelerCount,_that.interests,_that.preferredTransport,_that.intercityTransport,_that.hasItinerary,_that.itineraryMismatch,_that.planning,_that.myRole);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int version,  List<StagingTripStopDto> destinations,  String startDate,  String endDate,  int budgetVnd,  String? departureTime,  String? returnTime,  int? travelerCount,  List<String>? interests,  String? preferredTransport,  String? intercityTransport,  bool hasItinerary,  bool itineraryMismatch,  TripDetailPlanningDto? planning,  String? myRole)  $default,) {final _that = this;
switch (_that) {
case _TripDetailDto():
return $default(_that.id,_that.version,_that.destinations,_that.startDate,_that.endDate,_that.budgetVnd,_that.departureTime,_that.returnTime,_that.travelerCount,_that.interests,_that.preferredTransport,_that.intercityTransport,_that.hasItinerary,_that.itineraryMismatch,_that.planning,_that.myRole);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int version,  List<StagingTripStopDto> destinations,  String startDate,  String endDate,  int budgetVnd,  String? departureTime,  String? returnTime,  int? travelerCount,  List<String>? interests,  String? preferredTransport,  String? intercityTransport,  bool hasItinerary,  bool itineraryMismatch,  TripDetailPlanningDto? planning,  String? myRole)?  $default,) {final _that = this;
switch (_that) {
case _TripDetailDto() when $default != null:
return $default(_that.id,_that.version,_that.destinations,_that.startDate,_that.endDate,_that.budgetVnd,_that.departureTime,_that.returnTime,_that.travelerCount,_that.interests,_that.preferredTransport,_that.intercityTransport,_that.hasItinerary,_that.itineraryMismatch,_that.planning,_that.myRole);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripDetailDto implements TripDetailDto {
  const _TripDetailDto({required this.id, required this.version, required  List<StagingTripStopDto> destinations, required this.startDate, required this.endDate, required this.budgetVnd, this.departureTime, this.returnTime, this.travelerCount,  List<String>? interests, this.preferredTransport, this.intercityTransport, required this.hasItinerary, required this.itineraryMismatch, this.planning, this.myRole}): _destinations = destinations,_interests = interests;
  factory _TripDetailDto.fromJson(Map<String, dynamic> json) => _$TripDetailDtoFromJson(json);

@override final  String id;
@override final  int version;
 final  List<StagingTripStopDto> _destinations;
@override List<StagingTripStopDto> get destinations {
  if (_destinations is EqualUnmodifiableListView) return _destinations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_destinations);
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
@override final  bool hasItinerary;
@override final  bool itineraryMismatch;
@override final  TripDetailPlanningDto? planning;
@override final  String? myRole;

/// Create a copy of TripDetailDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripDetailDtoCopyWith<_TripDetailDto> get copyWith => __$TripDetailDtoCopyWithImpl<_TripDetailDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripDetailDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripDetailDto&&(identical(other.id, id) || other.id == id)&&(identical(other.version, version) || other.version == version)&&const DeepCollectionEquality().equals(other.destinations, _destinations)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.budgetVnd, budgetVnd) || other.budgetVnd == budgetVnd)&&(identical(other.departureTime, departureTime) || other.departureTime == departureTime)&&(identical(other.returnTime, returnTime) || other.returnTime == returnTime)&&(identical(other.travelerCount, travelerCount) || other.travelerCount == travelerCount)&&const DeepCollectionEquality().equals(other.interests, _interests)&&(identical(other.preferredTransport, preferredTransport) || other.preferredTransport == preferredTransport)&&(identical(other.intercityTransport, intercityTransport) || other.intercityTransport == intercityTransport)&&(identical(other.hasItinerary, hasItinerary) || other.hasItinerary == hasItinerary)&&(identical(other.itineraryMismatch, itineraryMismatch) || other.itineraryMismatch == itineraryMismatch)&&(identical(other.planning, planning) || other.planning == planning)&&(identical(other.myRole, myRole) || other.myRole == myRole));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,version,const DeepCollectionEquality().hash(_destinations),startDate,endDate,budgetVnd,departureTime,returnTime,travelerCount,const DeepCollectionEquality().hash(_interests),preferredTransport,intercityTransport,hasItinerary,itineraryMismatch,planning,myRole);
}

@override
String toString() {
    return 'TripDetailDto(id: $id, version: $version, destinations: $destinations, startDate: $startDate, endDate: $endDate, budgetVnd: $budgetVnd, departureTime: $departureTime, returnTime: $returnTime, travelerCount: $travelerCount, interests: $interests, preferredTransport: $preferredTransport, intercityTransport: $intercityTransport, hasItinerary: $hasItinerary, itineraryMismatch: $itineraryMismatch, planning: $planning, myRole: $myRole)';
}


}

/// @nodoc
abstract mixin class _$TripDetailDtoCopyWith<$Res> implements $TripDetailDtoCopyWith<$Res> {
  factory _$TripDetailDtoCopyWith(_TripDetailDto value, $Res Function(_TripDetailDto) _then) = __$TripDetailDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, int version, List<StagingTripStopDto> destinations, String startDate, String endDate, int budgetVnd, String? departureTime, String? returnTime, int? travelerCount, List<String>? interests, String? preferredTransport, String? intercityTransport, bool hasItinerary, bool itineraryMismatch, TripDetailPlanningDto? planning, String? myRole
});


@override $TripDetailPlanningDtoCopyWith<$Res>? get planning;

}
/// @nodoc
class __$TripDetailDtoCopyWithImpl<$Res>
    implements _$TripDetailDtoCopyWith<$Res> {
  __$TripDetailDtoCopyWithImpl(this._self, this._then);

  final _TripDetailDto _self;
  final $Res Function(_TripDetailDto) _then;

/// Create a copy of TripDetailDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? version = null,Object? destinations = null,Object? startDate = null,Object? endDate = null,Object? budgetVnd = null,Object? departureTime = freezed,Object? returnTime = freezed,Object? travelerCount = freezed,Object? interests = freezed,Object? preferredTransport = freezed,Object? intercityTransport = freezed,Object? hasItinerary = null,Object? itineraryMismatch = null,Object? planning = freezed,Object? myRole = freezed,}) {
  return _then(_TripDetailDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,destinations: null == destinations ? _self._destinations : destinations // ignore: cast_nullable_to_non_nullable
as List<StagingTripStopDto>,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String,budgetVnd: null == budgetVnd ? _self.budgetVnd : budgetVnd // ignore: cast_nullable_to_non_nullable
as int,departureTime: freezed == departureTime ? _self.departureTime : departureTime // ignore: cast_nullable_to_non_nullable
as String?,returnTime: freezed == returnTime ? _self.returnTime : returnTime // ignore: cast_nullable_to_non_nullable
as String?,travelerCount: freezed == travelerCount ? _self.travelerCount : travelerCount // ignore: cast_nullable_to_non_nullable
as int?,interests: freezed == interests ? _self._interests : interests // ignore: cast_nullable_to_non_nullable
as List<String>?,preferredTransport: freezed == preferredTransport ? _self.preferredTransport : preferredTransport // ignore: cast_nullable_to_non_nullable
as String?,intercityTransport: freezed == intercityTransport ? _self.intercityTransport : intercityTransport // ignore: cast_nullable_to_non_nullable
as String?,hasItinerary: null == hasItinerary ? _self.hasItinerary : hasItinerary // ignore: cast_nullable_to_non_nullable
as bool,itineraryMismatch: null == itineraryMismatch ? _self.itineraryMismatch : itineraryMismatch // ignore: cast_nullable_to_non_nullable
as bool,planning: freezed == planning ? _self.planning : planning // ignore: cast_nullable_to_non_nullable
as TripDetailPlanningDto?,myRole: freezed == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of TripDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripDetailPlanningDtoCopyWith<$Res>? get planning {
    if (_self.planning == null) {
    return null;
  }

  return $TripDetailPlanningDtoCopyWith<$Res>(_self.planning!, (value) {
    return _then(_self.copyWith(planning: value));
  });
}
}

// dart format on
