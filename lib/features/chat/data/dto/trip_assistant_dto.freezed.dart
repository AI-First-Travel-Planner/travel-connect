// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trip_assistant_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TripAssistantDto {

 String get tripId; List<String> get destinationNames;@JsonKey(fromJson: _dateFromJson) DateTime? get startDate;@JsonKey(name: 'photo', fromJson: _photoUrlFromJson) String? get photoUrl; TripAssistantMessageDto get lastMessage; DateTime get lastMessageAt;
/// Create a copy of TripAssistantDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripAssistantDtoCopyWith<TripAssistantDto> get copyWith => _$TripAssistantDtoCopyWithImpl<TripAssistantDto>(this as TripAssistantDto, _$identity);

  /// Serializes this TripAssistantDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripAssistantDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripAssistantDto&&(identical(other.tripId, _this.tripId) || other.tripId == _this.tripId)&&const DeepCollectionEquality().equals(other.destinationNames, _this.destinationNames)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.lastMessage, _this.lastMessage) || other.lastMessage == _this.lastMessage)&&(identical(other.lastMessageAt, _this.lastMessageAt) || other.lastMessageAt == _this.lastMessageAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripAssistantDto;
  return Object.hash(runtimeType,_this.tripId,const DeepCollectionEquality().hash(_this.destinationNames),_this.startDate,_this.photoUrl,_this.lastMessage,_this.lastMessageAt);
}



}

/// @nodoc
abstract mixin class $TripAssistantDtoCopyWith<$Res>  {
  factory $TripAssistantDtoCopyWith(TripAssistantDto value, $Res Function(TripAssistantDto) _then) = _$TripAssistantDtoCopyWithImpl;
@useResult
$Res call({
 String tripId, List<String> destinationNames,@JsonKey(fromJson: _dateFromJson) DateTime? startDate,@JsonKey(name: 'photo', fromJson: _photoUrlFromJson) String? photoUrl, TripAssistantMessageDto lastMessage, DateTime lastMessageAt
});


$TripAssistantMessageDtoCopyWith<$Res> get lastMessage;

}
/// @nodoc
class _$TripAssistantDtoCopyWithImpl<$Res>
    implements $TripAssistantDtoCopyWith<$Res> {
  _$TripAssistantDtoCopyWithImpl(this._self, this._then);

  final TripAssistantDto _self;
  final $Res Function(TripAssistantDto) _then;

/// Create a copy of TripAssistantDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tripId = null,Object? destinationNames = null,Object? startDate = freezed,Object? photoUrl = freezed,Object? lastMessage = null,Object? lastMessageAt = null,}) {
  return _then(TripAssistantDto(
tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,destinationNames: null == destinationNames ? _self.destinationNames : destinationNames // ignore: cast_nullable_to_non_nullable
as List<String>,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,lastMessage: null == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as TripAssistantMessageDto,lastMessageAt: null == lastMessageAt ? _self.lastMessageAt : lastMessageAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of TripAssistantDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripAssistantMessageDtoCopyWith<$Res> get lastMessage {
  
  return $TripAssistantMessageDtoCopyWith<$Res>(_self.lastMessage, (value) {
    return _then(_self.copyWith(lastMessage: value));
  });
}
}


/// Adds pattern-matching-related methods to [TripAssistantDto].
extension TripAssistantDtoPatterns on TripAssistantDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripAssistantDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripAssistantDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripAssistantDto value)  $default,){
final _that = this;
switch (_that) {
case _TripAssistantDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripAssistantDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripAssistantDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String tripId,  List<String> destinationNames, @JsonKey(fromJson: _dateFromJson)  DateTime? startDate, @JsonKey(name: 'photo', fromJson: _photoUrlFromJson)  String? photoUrl,  TripAssistantMessageDto lastMessage,  DateTime lastMessageAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripAssistantDto() when $default != null:
return $default(_that.tripId,_that.destinationNames,_that.startDate,_that.photoUrl,_that.lastMessage,_that.lastMessageAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String tripId,  List<String> destinationNames, @JsonKey(fromJson: _dateFromJson)  DateTime? startDate, @JsonKey(name: 'photo', fromJson: _photoUrlFromJson)  String? photoUrl,  TripAssistantMessageDto lastMessage,  DateTime lastMessageAt)  $default,) {final _that = this;
switch (_that) {
case _TripAssistantDto():
return $default(_that.tripId,_that.destinationNames,_that.startDate,_that.photoUrl,_that.lastMessage,_that.lastMessageAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String tripId,  List<String> destinationNames, @JsonKey(fromJson: _dateFromJson)  DateTime? startDate, @JsonKey(name: 'photo', fromJson: _photoUrlFromJson)  String? photoUrl,  TripAssistantMessageDto lastMessage,  DateTime lastMessageAt)?  $default,) {final _that = this;
switch (_that) {
case _TripAssistantDto() when $default != null:
return $default(_that.tripId,_that.destinationNames,_that.startDate,_that.photoUrl,_that.lastMessage,_that.lastMessageAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripAssistantDto implements TripAssistantDto {
  const _TripAssistantDto({required this.tripId, required  List<String> destinationNames, @JsonKey(fromJson: _dateFromJson) this.startDate, @JsonKey(name: 'photo', fromJson: _photoUrlFromJson) this.photoUrl, required this.lastMessage, required this.lastMessageAt}): _destinationNames = destinationNames;
  factory _TripAssistantDto.fromJson(Map<String, dynamic> json) => _$TripAssistantDtoFromJson(json);

@override final  String tripId;
 final  List<String> _destinationNames;
@override List<String> get destinationNames {
  if (_destinationNames is EqualUnmodifiableListView) return _destinationNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_destinationNames);
}

@override@JsonKey(fromJson: _dateFromJson) final  DateTime? startDate;
@override@JsonKey(name: 'photo', fromJson: _photoUrlFromJson) final  String? photoUrl;
@override final  TripAssistantMessageDto lastMessage;
@override final  DateTime lastMessageAt;

/// Create a copy of TripAssistantDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripAssistantDtoCopyWith<_TripAssistantDto> get copyWith => __$TripAssistantDtoCopyWithImpl<_TripAssistantDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripAssistantDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripAssistantDto&&(identical(other.tripId, tripId) || other.tripId == tripId)&&const DeepCollectionEquality().equals(other.destinationNames, _destinationNames)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.lastMessage, lastMessage) || other.lastMessage == lastMessage)&&(identical(other.lastMessageAt, lastMessageAt) || other.lastMessageAt == lastMessageAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tripId,const DeepCollectionEquality().hash(_destinationNames),startDate,photoUrl,lastMessage,lastMessageAt);
}



}

/// @nodoc
abstract mixin class _$TripAssistantDtoCopyWith<$Res> implements $TripAssistantDtoCopyWith<$Res> {
  factory _$TripAssistantDtoCopyWith(_TripAssistantDto value, $Res Function(_TripAssistantDto) _then) = __$TripAssistantDtoCopyWithImpl;
@override @useResult
$Res call({
 String tripId, List<String> destinationNames,@JsonKey(fromJson: _dateFromJson) DateTime? startDate,@JsonKey(name: 'photo', fromJson: _photoUrlFromJson) String? photoUrl, TripAssistantMessageDto lastMessage, DateTime lastMessageAt
});


@override $TripAssistantMessageDtoCopyWith<$Res> get lastMessage;

}
/// @nodoc
class __$TripAssistantDtoCopyWithImpl<$Res>
    implements _$TripAssistantDtoCopyWith<$Res> {
  __$TripAssistantDtoCopyWithImpl(this._self, this._then);

  final _TripAssistantDto _self;
  final $Res Function(_TripAssistantDto) _then;

/// Create a copy of TripAssistantDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tripId = null,Object? destinationNames = null,Object? startDate = freezed,Object? photoUrl = freezed,Object? lastMessage = null,Object? lastMessageAt = null,}) {
  return _then(_TripAssistantDto(
tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,destinationNames: null == destinationNames ? _self._destinationNames : destinationNames // ignore: cast_nullable_to_non_nullable
as List<String>,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,lastMessage: null == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as TripAssistantMessageDto,lastMessageAt: null == lastMessageAt ? _self.lastMessageAt : lastMessageAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of TripAssistantDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripAssistantMessageDtoCopyWith<$Res> get lastMessage {
  
  return $TripAssistantMessageDtoCopyWith<$Res>(_self.lastMessage, (value) {
    return _then(_self.copyWith(lastMessage: value));
  });
}
}


/// @nodoc
mixin _$TripAssistantMessageDto {

 String get role; String get status; String? get text;
/// Create a copy of TripAssistantMessageDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripAssistantMessageDtoCopyWith<TripAssistantMessageDto> get copyWith => _$TripAssistantMessageDtoCopyWithImpl<TripAssistantMessageDto>(this as TripAssistantMessageDto, _$identity);

  /// Serializes this TripAssistantMessageDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripAssistantMessageDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripAssistantMessageDto&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.text, _this.text) || other.text == _this.text));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripAssistantMessageDto;
  return Object.hash(runtimeType,_this.role,_this.status,_this.text);
}



}

/// @nodoc
abstract mixin class $TripAssistantMessageDtoCopyWith<$Res>  {
  factory $TripAssistantMessageDtoCopyWith(TripAssistantMessageDto value, $Res Function(TripAssistantMessageDto) _then) = _$TripAssistantMessageDtoCopyWithImpl;
@useResult
$Res call({
 String role, String status, String? text
});




}
/// @nodoc
class _$TripAssistantMessageDtoCopyWithImpl<$Res>
    implements $TripAssistantMessageDtoCopyWith<$Res> {
  _$TripAssistantMessageDtoCopyWithImpl(this._self, this._then);

  final TripAssistantMessageDto _self;
  final $Res Function(TripAssistantMessageDto) _then;

/// Create a copy of TripAssistantMessageDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = null,Object? status = null,Object? text = freezed,}) {
  return _then(TripAssistantMessageDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TripAssistantMessageDto].
extension TripAssistantMessageDtoPatterns on TripAssistantMessageDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripAssistantMessageDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripAssistantMessageDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripAssistantMessageDto value)  $default,){
final _that = this;
switch (_that) {
case _TripAssistantMessageDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripAssistantMessageDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripAssistantMessageDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String role,  String status,  String? text)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripAssistantMessageDto() when $default != null:
return $default(_that.role,_that.status,_that.text);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String role,  String status,  String? text)  $default,) {final _that = this;
switch (_that) {
case _TripAssistantMessageDto():
return $default(_that.role,_that.status,_that.text);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String role,  String status,  String? text)?  $default,) {final _that = this;
switch (_that) {
case _TripAssistantMessageDto() when $default != null:
return $default(_that.role,_that.status,_that.text);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripAssistantMessageDto implements TripAssistantMessageDto {
  const _TripAssistantMessageDto({required this.role, required this.status, this.text});
  factory _TripAssistantMessageDto.fromJson(Map<String, dynamic> json) => _$TripAssistantMessageDtoFromJson(json);

@override final  String role;
@override final  String status;
@override final  String? text;

/// Create a copy of TripAssistantMessageDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripAssistantMessageDtoCopyWith<_TripAssistantMessageDto> get copyWith => __$TripAssistantMessageDtoCopyWithImpl<_TripAssistantMessageDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripAssistantMessageDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripAssistantMessageDto&&(identical(other.role, role) || other.role == role)&&(identical(other.status, status) || other.status == status)&&(identical(other.text, text) || other.text == text));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,role,status,text);
}



}

/// @nodoc
abstract mixin class _$TripAssistantMessageDtoCopyWith<$Res> implements $TripAssistantMessageDtoCopyWith<$Res> {
  factory _$TripAssistantMessageDtoCopyWith(_TripAssistantMessageDto value, $Res Function(_TripAssistantMessageDto) _then) = __$TripAssistantMessageDtoCopyWithImpl;
@override @useResult
$Res call({
 String role, String status, String? text
});




}
/// @nodoc
class __$TripAssistantMessageDtoCopyWithImpl<$Res>
    implements _$TripAssistantMessageDtoCopyWith<$Res> {
  __$TripAssistantMessageDtoCopyWithImpl(this._self, this._then);

  final _TripAssistantMessageDto _self;
  final $Res Function(_TripAssistantMessageDto) _then;

/// Create a copy of TripAssistantMessageDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = null,Object? status = null,Object? text = freezed,}) {
  return _then(_TripAssistantMessageDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
