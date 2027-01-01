// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'checkin_place_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CheckinPlaceDto {

 String get placeId; String get name; String get type; String get destinationName; String? get destinationId; String? get address; int? get distanceMeters;/// Chỉ có ở `todayPlaces`.
 String? get tripId;@JsonKey(fromJson: photoFromJson, includeToJson: false) DestinationPhoto? get coverPhoto;
/// Create a copy of CheckinPlaceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckinPlaceDtoCopyWith<CheckinPlaceDto> get copyWith => _$CheckinPlaceDtoCopyWithImpl<CheckinPlaceDto>(this as CheckinPlaceDto, _$identity);

  /// Serializes this CheckinPlaceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CheckinPlaceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckinPlaceDto&&(identical(other.placeId, _this.placeId) || other.placeId == _this.placeId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.destinationName, _this.destinationName) || other.destinationName == _this.destinationName)&&(identical(other.destinationId, _this.destinationId) || other.destinationId == _this.destinationId)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.distanceMeters, _this.distanceMeters) || other.distanceMeters == _this.distanceMeters)&&(identical(other.tripId, _this.tripId) || other.tripId == _this.tripId)&&(identical(other.coverPhoto, _this.coverPhoto) || other.coverPhoto == _this.coverPhoto));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CheckinPlaceDto;
  return Object.hash(runtimeType,_this.placeId,_this.name,_this.type,_this.destinationName,_this.destinationId,_this.address,_this.distanceMeters,_this.tripId,_this.coverPhoto);
}

@override
String toString() {
  final _this = this as CheckinPlaceDto;
  return 'CheckinPlaceDto(placeId: ${_this.placeId}, name: ${_this.name}, type: ${_this.type}, destinationName: ${_this.destinationName}, destinationId: ${_this.destinationId}, address: ${_this.address}, distanceMeters: ${_this.distanceMeters}, tripId: ${_this.tripId}, coverPhoto: ${_this.coverPhoto})';
}


}

/// @nodoc
abstract mixin class $CheckinPlaceDtoCopyWith<$Res>  {
  factory $CheckinPlaceDtoCopyWith(CheckinPlaceDto value, $Res Function(CheckinPlaceDto) _then) = _$CheckinPlaceDtoCopyWithImpl;
@useResult
$Res call({
 String placeId, String name, String type, String destinationName, String? destinationId, String? address, int? distanceMeters, String? tripId,@JsonKey(fromJson: photoFromJson, includeToJson: false) DestinationPhoto? coverPhoto
});




}
/// @nodoc
class _$CheckinPlaceDtoCopyWithImpl<$Res>
    implements $CheckinPlaceDtoCopyWith<$Res> {
  _$CheckinPlaceDtoCopyWithImpl(this._self, this._then);

  final CheckinPlaceDto _self;
  final $Res Function(CheckinPlaceDto) _then;

/// Create a copy of CheckinPlaceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? placeId = null,Object? name = null,Object? type = null,Object? destinationName = null,Object? destinationId = freezed,Object? address = freezed,Object? distanceMeters = freezed,Object? tripId = freezed,Object? coverPhoto = freezed,}) {
  return _then(CheckinPlaceDto(
placeId: null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,destinationName: null == destinationName ? _self.destinationName : destinationName // ignore: cast_nullable_to_non_nullable
as String,destinationId: freezed == destinationId ? _self.destinationId : destinationId // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int?,tripId: freezed == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String?,coverPhoto: freezed == coverPhoto ? _self.coverPhoto : coverPhoto // ignore: cast_nullable_to_non_nullable
as DestinationPhoto?,
  ));
}

}


/// Adds pattern-matching-related methods to [CheckinPlaceDto].
extension CheckinPlaceDtoPatterns on CheckinPlaceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckinPlaceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckinPlaceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckinPlaceDto value)  $default,){
final _that = this;
switch (_that) {
case _CheckinPlaceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckinPlaceDto value)?  $default,){
final _that = this;
switch (_that) {
case _CheckinPlaceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String placeId,  String name,  String type,  String destinationName,  String? destinationId,  String? address,  int? distanceMeters,  String? tripId, @JsonKey(fromJson: photoFromJson, includeToJson: false)  DestinationPhoto? coverPhoto)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckinPlaceDto() when $default != null:
return $default(_that.placeId,_that.name,_that.type,_that.destinationName,_that.destinationId,_that.address,_that.distanceMeters,_that.tripId,_that.coverPhoto);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String placeId,  String name,  String type,  String destinationName,  String? destinationId,  String? address,  int? distanceMeters,  String? tripId, @JsonKey(fromJson: photoFromJson, includeToJson: false)  DestinationPhoto? coverPhoto)  $default,) {final _that = this;
switch (_that) {
case _CheckinPlaceDto():
return $default(_that.placeId,_that.name,_that.type,_that.destinationName,_that.destinationId,_that.address,_that.distanceMeters,_that.tripId,_that.coverPhoto);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String placeId,  String name,  String type,  String destinationName,  String? destinationId,  String? address,  int? distanceMeters,  String? tripId, @JsonKey(fromJson: photoFromJson, includeToJson: false)  DestinationPhoto? coverPhoto)?  $default,) {final _that = this;
switch (_that) {
case _CheckinPlaceDto() when $default != null:
return $default(_that.placeId,_that.name,_that.type,_that.destinationName,_that.destinationId,_that.address,_that.distanceMeters,_that.tripId,_that.coverPhoto);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CheckinPlaceDto implements CheckinPlaceDto {
  const _CheckinPlaceDto({required this.placeId, required this.name, required this.type, required this.destinationName, this.destinationId, this.address, this.distanceMeters, this.tripId, @JsonKey(fromJson: photoFromJson, includeToJson: false) this.coverPhoto});
  factory _CheckinPlaceDto.fromJson(Map<String, dynamic> json) => _$CheckinPlaceDtoFromJson(json);

@override final  String placeId;
@override final  String name;
@override final  String type;
@override final  String destinationName;
@override final  String? destinationId;
@override final  String? address;
@override final  int? distanceMeters;
/// Chỉ có ở `todayPlaces`.
@override final  String? tripId;
@override@JsonKey(fromJson: photoFromJson, includeToJson: false) final  DestinationPhoto? coverPhoto;

/// Create a copy of CheckinPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckinPlaceDtoCopyWith<_CheckinPlaceDto> get copyWith => __$CheckinPlaceDtoCopyWithImpl<_CheckinPlaceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CheckinPlaceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckinPlaceDto&&(identical(other.placeId, placeId) || other.placeId == placeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.destinationName, destinationName) || other.destinationName == destinationName)&&(identical(other.destinationId, destinationId) || other.destinationId == destinationId)&&(identical(other.address, address) || other.address == address)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.coverPhoto, coverPhoto) || other.coverPhoto == coverPhoto));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,placeId,name,type,destinationName,destinationId,address,distanceMeters,tripId,coverPhoto);
}

@override
String toString() {
    return 'CheckinPlaceDto(placeId: $placeId, name: $name, type: $type, destinationName: $destinationName, destinationId: $destinationId, address: $address, distanceMeters: $distanceMeters, tripId: $tripId, coverPhoto: $coverPhoto)';
}


}

/// @nodoc
abstract mixin class _$CheckinPlaceDtoCopyWith<$Res> implements $CheckinPlaceDtoCopyWith<$Res> {
  factory _$CheckinPlaceDtoCopyWith(_CheckinPlaceDto value, $Res Function(_CheckinPlaceDto) _then) = __$CheckinPlaceDtoCopyWithImpl;
@override @useResult
$Res call({
 String placeId, String name, String type, String destinationName, String? destinationId, String? address, int? distanceMeters, String? tripId,@JsonKey(fromJson: photoFromJson, includeToJson: false) DestinationPhoto? coverPhoto
});




}
/// @nodoc
class __$CheckinPlaceDtoCopyWithImpl<$Res>
    implements _$CheckinPlaceDtoCopyWith<$Res> {
  __$CheckinPlaceDtoCopyWithImpl(this._self, this._then);

  final _CheckinPlaceDto _self;
  final $Res Function(_CheckinPlaceDto) _then;

/// Create a copy of CheckinPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? placeId = null,Object? name = null,Object? type = null,Object? destinationName = null,Object? destinationId = freezed,Object? address = freezed,Object? distanceMeters = freezed,Object? tripId = freezed,Object? coverPhoto = freezed,}) {
  return _then(_CheckinPlaceDto(
placeId: null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,destinationName: null == destinationName ? _self.destinationName : destinationName // ignore: cast_nullable_to_non_nullable
as String,destinationId: freezed == destinationId ? _self.destinationId : destinationId // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int?,tripId: freezed == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String?,coverPhoto: freezed == coverPhoto ? _self.coverPhoto : coverPhoto // ignore: cast_nullable_to_non_nullable
as DestinationPhoto?,
  ));
}


}


/// @nodoc
mixin _$CheckinPlaceSuggestionsDto {

 List<CheckinPlaceDto> get todayPlaces; List<CheckinPlaceDto> get nearbyPlaces; List<CheckinPlaceDto> get searchResults; String? get suggestedTripId;
/// Create a copy of CheckinPlaceSuggestionsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckinPlaceSuggestionsDtoCopyWith<CheckinPlaceSuggestionsDto> get copyWith => _$CheckinPlaceSuggestionsDtoCopyWithImpl<CheckinPlaceSuggestionsDto>(this as CheckinPlaceSuggestionsDto, _$identity);

  /// Serializes this CheckinPlaceSuggestionsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CheckinPlaceSuggestionsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckinPlaceSuggestionsDto&&const DeepCollectionEquality().equals(other.todayPlaces, _this.todayPlaces)&&const DeepCollectionEquality().equals(other.nearbyPlaces, _this.nearbyPlaces)&&const DeepCollectionEquality().equals(other.searchResults, _this.searchResults)&&(identical(other.suggestedTripId, _this.suggestedTripId) || other.suggestedTripId == _this.suggestedTripId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CheckinPlaceSuggestionsDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.todayPlaces),const DeepCollectionEquality().hash(_this.nearbyPlaces),const DeepCollectionEquality().hash(_this.searchResults),_this.suggestedTripId);
}

@override
String toString() {
  final _this = this as CheckinPlaceSuggestionsDto;
  return 'CheckinPlaceSuggestionsDto(todayPlaces: ${_this.todayPlaces}, nearbyPlaces: ${_this.nearbyPlaces}, searchResults: ${_this.searchResults}, suggestedTripId: ${_this.suggestedTripId})';
}


}

/// @nodoc
abstract mixin class $CheckinPlaceSuggestionsDtoCopyWith<$Res>  {
  factory $CheckinPlaceSuggestionsDtoCopyWith(CheckinPlaceSuggestionsDto value, $Res Function(CheckinPlaceSuggestionsDto) _then) = _$CheckinPlaceSuggestionsDtoCopyWithImpl;
@useResult
$Res call({
 List<CheckinPlaceDto> todayPlaces, List<CheckinPlaceDto> nearbyPlaces, List<CheckinPlaceDto> searchResults, String? suggestedTripId
});




}
/// @nodoc
class _$CheckinPlaceSuggestionsDtoCopyWithImpl<$Res>
    implements $CheckinPlaceSuggestionsDtoCopyWith<$Res> {
  _$CheckinPlaceSuggestionsDtoCopyWithImpl(this._self, this._then);

  final CheckinPlaceSuggestionsDto _self;
  final $Res Function(CheckinPlaceSuggestionsDto) _then;

/// Create a copy of CheckinPlaceSuggestionsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? todayPlaces = null,Object? nearbyPlaces = null,Object? searchResults = null,Object? suggestedTripId = freezed,}) {
  return _then(CheckinPlaceSuggestionsDto(
todayPlaces: null == todayPlaces ? _self.todayPlaces : todayPlaces // ignore: cast_nullable_to_non_nullable
as List<CheckinPlaceDto>,nearbyPlaces: null == nearbyPlaces ? _self.nearbyPlaces : nearbyPlaces // ignore: cast_nullable_to_non_nullable
as List<CheckinPlaceDto>,searchResults: null == searchResults ? _self.searchResults : searchResults // ignore: cast_nullable_to_non_nullable
as List<CheckinPlaceDto>,suggestedTripId: freezed == suggestedTripId ? _self.suggestedTripId : suggestedTripId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CheckinPlaceSuggestionsDto].
extension CheckinPlaceSuggestionsDtoPatterns on CheckinPlaceSuggestionsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckinPlaceSuggestionsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckinPlaceSuggestionsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckinPlaceSuggestionsDto value)  $default,){
final _that = this;
switch (_that) {
case _CheckinPlaceSuggestionsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckinPlaceSuggestionsDto value)?  $default,){
final _that = this;
switch (_that) {
case _CheckinPlaceSuggestionsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CheckinPlaceDto> todayPlaces,  List<CheckinPlaceDto> nearbyPlaces,  List<CheckinPlaceDto> searchResults,  String? suggestedTripId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckinPlaceSuggestionsDto() when $default != null:
return $default(_that.todayPlaces,_that.nearbyPlaces,_that.searchResults,_that.suggestedTripId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CheckinPlaceDto> todayPlaces,  List<CheckinPlaceDto> nearbyPlaces,  List<CheckinPlaceDto> searchResults,  String? suggestedTripId)  $default,) {final _that = this;
switch (_that) {
case _CheckinPlaceSuggestionsDto():
return $default(_that.todayPlaces,_that.nearbyPlaces,_that.searchResults,_that.suggestedTripId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CheckinPlaceDto> todayPlaces,  List<CheckinPlaceDto> nearbyPlaces,  List<CheckinPlaceDto> searchResults,  String? suggestedTripId)?  $default,) {final _that = this;
switch (_that) {
case _CheckinPlaceSuggestionsDto() when $default != null:
return $default(_that.todayPlaces,_that.nearbyPlaces,_that.searchResults,_that.suggestedTripId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CheckinPlaceSuggestionsDto implements CheckinPlaceSuggestionsDto {
  const _CheckinPlaceSuggestionsDto({required  List<CheckinPlaceDto> todayPlaces, required  List<CheckinPlaceDto> nearbyPlaces, required  List<CheckinPlaceDto> searchResults, this.suggestedTripId}): _todayPlaces = todayPlaces,_nearbyPlaces = nearbyPlaces,_searchResults = searchResults;
  factory _CheckinPlaceSuggestionsDto.fromJson(Map<String, dynamic> json) => _$CheckinPlaceSuggestionsDtoFromJson(json);

 final  List<CheckinPlaceDto> _todayPlaces;
@override List<CheckinPlaceDto> get todayPlaces {
  if (_todayPlaces is EqualUnmodifiableListView) return _todayPlaces;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_todayPlaces);
}

 final  List<CheckinPlaceDto> _nearbyPlaces;
@override List<CheckinPlaceDto> get nearbyPlaces {
  if (_nearbyPlaces is EqualUnmodifiableListView) return _nearbyPlaces;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_nearbyPlaces);
}

 final  List<CheckinPlaceDto> _searchResults;
@override List<CheckinPlaceDto> get searchResults {
  if (_searchResults is EqualUnmodifiableListView) return _searchResults;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_searchResults);
}

@override final  String? suggestedTripId;

/// Create a copy of CheckinPlaceSuggestionsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckinPlaceSuggestionsDtoCopyWith<_CheckinPlaceSuggestionsDto> get copyWith => __$CheckinPlaceSuggestionsDtoCopyWithImpl<_CheckinPlaceSuggestionsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CheckinPlaceSuggestionsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckinPlaceSuggestionsDto&&const DeepCollectionEquality().equals(other.todayPlaces, _todayPlaces)&&const DeepCollectionEquality().equals(other.nearbyPlaces, _nearbyPlaces)&&const DeepCollectionEquality().equals(other.searchResults, _searchResults)&&(identical(other.suggestedTripId, suggestedTripId) || other.suggestedTripId == suggestedTripId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_todayPlaces),const DeepCollectionEquality().hash(_nearbyPlaces),const DeepCollectionEquality().hash(_searchResults),suggestedTripId);
}

@override
String toString() {
    return 'CheckinPlaceSuggestionsDto(todayPlaces: $todayPlaces, nearbyPlaces: $nearbyPlaces, searchResults: $searchResults, suggestedTripId: $suggestedTripId)';
}


}

/// @nodoc
abstract mixin class _$CheckinPlaceSuggestionsDtoCopyWith<$Res> implements $CheckinPlaceSuggestionsDtoCopyWith<$Res> {
  factory _$CheckinPlaceSuggestionsDtoCopyWith(_CheckinPlaceSuggestionsDto value, $Res Function(_CheckinPlaceSuggestionsDto) _then) = __$CheckinPlaceSuggestionsDtoCopyWithImpl;
@override @useResult
$Res call({
 List<CheckinPlaceDto> todayPlaces, List<CheckinPlaceDto> nearbyPlaces, List<CheckinPlaceDto> searchResults, String? suggestedTripId
});




}
/// @nodoc
class __$CheckinPlaceSuggestionsDtoCopyWithImpl<$Res>
    implements _$CheckinPlaceSuggestionsDtoCopyWith<$Res> {
  __$CheckinPlaceSuggestionsDtoCopyWithImpl(this._self, this._then);

  final _CheckinPlaceSuggestionsDto _self;
  final $Res Function(_CheckinPlaceSuggestionsDto) _then;

/// Create a copy of CheckinPlaceSuggestionsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? todayPlaces = null,Object? nearbyPlaces = null,Object? searchResults = null,Object? suggestedTripId = freezed,}) {
  return _then(_CheckinPlaceSuggestionsDto(
todayPlaces: null == todayPlaces ? _self._todayPlaces : todayPlaces // ignore: cast_nullable_to_non_nullable
as List<CheckinPlaceDto>,nearbyPlaces: null == nearbyPlaces ? _self._nearbyPlaces : nearbyPlaces // ignore: cast_nullable_to_non_nullable
as List<CheckinPlaceDto>,searchResults: null == searchResults ? _self._searchResults : searchResults // ignore: cast_nullable_to_non_nullable
as List<CheckinPlaceDto>,suggestedTripId: freezed == suggestedTripId ? _self.suggestedTripId : suggestedTripId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
