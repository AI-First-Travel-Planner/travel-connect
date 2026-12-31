// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trip_members_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TripMemberDto {

 String get id; String get role; String get name; ProfileSummaryDto? get profile; bool get isMe;
/// Create a copy of TripMemberDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripMemberDtoCopyWith<TripMemberDto> get copyWith => _$TripMemberDtoCopyWithImpl<TripMemberDto>(this as TripMemberDto, _$identity);

  /// Serializes this TripMemberDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripMemberDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripMemberDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.profile, _this.profile) || other.profile == _this.profile)&&(identical(other.isMe, _this.isMe) || other.isMe == _this.isMe));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripMemberDto;
  return Object.hash(runtimeType,_this.id,_this.role,_this.name,_this.profile,_this.isMe);
}



}

/// @nodoc
abstract mixin class $TripMemberDtoCopyWith<$Res>  {
  factory $TripMemberDtoCopyWith(TripMemberDto value, $Res Function(TripMemberDto) _then) = _$TripMemberDtoCopyWithImpl;
@useResult
$Res call({
 String id, String role, String name, ProfileSummaryDto? profile, bool isMe
});


$ProfileSummaryDtoCopyWith<$Res>? get profile;

}
/// @nodoc
class _$TripMemberDtoCopyWithImpl<$Res>
    implements $TripMemberDtoCopyWith<$Res> {
  _$TripMemberDtoCopyWithImpl(this._self, this._then);

  final TripMemberDto _self;
  final $Res Function(TripMemberDto) _then;

/// Create a copy of TripMemberDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? role = null,Object? name = null,Object? profile = freezed,Object? isMe = null,}) {
  return _then(TripMemberDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as ProfileSummaryDto?,isMe: null == isMe ? _self.isMe : isMe // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of TripMemberDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSummaryDtoCopyWith<$Res>? get profile {
    if (_self.profile == null) {
    return null;
  }

  return $ProfileSummaryDtoCopyWith<$Res>(_self.profile!, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}


/// Adds pattern-matching-related methods to [TripMemberDto].
extension TripMemberDtoPatterns on TripMemberDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripMemberDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripMemberDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripMemberDto value)  $default,){
final _that = this;
switch (_that) {
case _TripMemberDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripMemberDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripMemberDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String role,  String name,  ProfileSummaryDto? profile,  bool isMe)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripMemberDto() when $default != null:
return $default(_that.id,_that.role,_that.name,_that.profile,_that.isMe);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String role,  String name,  ProfileSummaryDto? profile,  bool isMe)  $default,) {final _that = this;
switch (_that) {
case _TripMemberDto():
return $default(_that.id,_that.role,_that.name,_that.profile,_that.isMe);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String role,  String name,  ProfileSummaryDto? profile,  bool isMe)?  $default,) {final _that = this;
switch (_that) {
case _TripMemberDto() when $default != null:
return $default(_that.id,_that.role,_that.name,_that.profile,_that.isMe);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripMemberDto implements TripMemberDto {
  const _TripMemberDto({required this.id, required this.role, required this.name, this.profile, this.isMe = false});
  factory _TripMemberDto.fromJson(Map<String, dynamic> json) => _$TripMemberDtoFromJson(json);

@override final  String id;
@override final  String role;
@override final  String name;
@override final  ProfileSummaryDto? profile;
@override@JsonKey() final  bool isMe;

/// Create a copy of TripMemberDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripMemberDtoCopyWith<_TripMemberDto> get copyWith => __$TripMemberDtoCopyWithImpl<_TripMemberDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripMemberDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripMemberDto&&(identical(other.id, id) || other.id == id)&&(identical(other.role, role) || other.role == role)&&(identical(other.name, name) || other.name == name)&&(identical(other.profile, profile) || other.profile == profile)&&(identical(other.isMe, isMe) || other.isMe == isMe));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,role,name,profile,isMe);
}



}

/// @nodoc
abstract mixin class _$TripMemberDtoCopyWith<$Res> implements $TripMemberDtoCopyWith<$Res> {
  factory _$TripMemberDtoCopyWith(_TripMemberDto value, $Res Function(_TripMemberDto) _then) = __$TripMemberDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String role, String name, ProfileSummaryDto? profile, bool isMe
});


@override $ProfileSummaryDtoCopyWith<$Res>? get profile;

}
/// @nodoc
class __$TripMemberDtoCopyWithImpl<$Res>
    implements _$TripMemberDtoCopyWith<$Res> {
  __$TripMemberDtoCopyWithImpl(this._self, this._then);

  final _TripMemberDto _self;
  final $Res Function(_TripMemberDto) _then;

/// Create a copy of TripMemberDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? role = null,Object? name = null,Object? profile = freezed,Object? isMe = null,}) {
  return _then(_TripMemberDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as ProfileSummaryDto?,isMe: null == isMe ? _self.isMe : isMe // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of TripMemberDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSummaryDtoCopyWith<$Res>? get profile {
    if (_self.profile == null) {
    return null;
  }

  return $ProfileSummaryDtoCopyWith<$Res>(_self.profile!, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}


/// @nodoc
mixin _$TripInvitationDto {

 String get id; ProfileSummaryDto get invitee; String get role; String get status;
/// Create a copy of TripInvitationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripInvitationDtoCopyWith<TripInvitationDto> get copyWith => _$TripInvitationDtoCopyWithImpl<TripInvitationDto>(this as TripInvitationDto, _$identity);

  /// Serializes this TripInvitationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripInvitationDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripInvitationDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.invitee, _this.invitee) || other.invitee == _this.invitee)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripInvitationDto;
  return Object.hash(runtimeType,_this.id,_this.invitee,_this.role,_this.status);
}



}

/// @nodoc
abstract mixin class $TripInvitationDtoCopyWith<$Res>  {
  factory $TripInvitationDtoCopyWith(TripInvitationDto value, $Res Function(TripInvitationDto) _then) = _$TripInvitationDtoCopyWithImpl;
@useResult
$Res call({
 String id, ProfileSummaryDto invitee, String role, String status
});


$ProfileSummaryDtoCopyWith<$Res> get invitee;

}
/// @nodoc
class _$TripInvitationDtoCopyWithImpl<$Res>
    implements $TripInvitationDtoCopyWith<$Res> {
  _$TripInvitationDtoCopyWithImpl(this._self, this._then);

  final TripInvitationDto _self;
  final $Res Function(TripInvitationDto) _then;

/// Create a copy of TripInvitationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? invitee = null,Object? role = null,Object? status = null,}) {
  return _then(TripInvitationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,invitee: null == invitee ? _self.invitee : invitee // ignore: cast_nullable_to_non_nullable
as ProfileSummaryDto,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of TripInvitationDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSummaryDtoCopyWith<$Res> get invitee {
  
  return $ProfileSummaryDtoCopyWith<$Res>(_self.invitee, (value) {
    return _then(_self.copyWith(invitee: value));
  });
}
}


/// Adds pattern-matching-related methods to [TripInvitationDto].
extension TripInvitationDtoPatterns on TripInvitationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripInvitationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripInvitationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripInvitationDto value)  $default,){
final _that = this;
switch (_that) {
case _TripInvitationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripInvitationDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripInvitationDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ProfileSummaryDto invitee,  String role,  String status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripInvitationDto() when $default != null:
return $default(_that.id,_that.invitee,_that.role,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ProfileSummaryDto invitee,  String role,  String status)  $default,) {final _that = this;
switch (_that) {
case _TripInvitationDto():
return $default(_that.id,_that.invitee,_that.role,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ProfileSummaryDto invitee,  String role,  String status)?  $default,) {final _that = this;
switch (_that) {
case _TripInvitationDto() when $default != null:
return $default(_that.id,_that.invitee,_that.role,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripInvitationDto implements TripInvitationDto {
  const _TripInvitationDto({required this.id, required this.invitee, required this.role, required this.status});
  factory _TripInvitationDto.fromJson(Map<String, dynamic> json) => _$TripInvitationDtoFromJson(json);

@override final  String id;
@override final  ProfileSummaryDto invitee;
@override final  String role;
@override final  String status;

/// Create a copy of TripInvitationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripInvitationDtoCopyWith<_TripInvitationDto> get copyWith => __$TripInvitationDtoCopyWithImpl<_TripInvitationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripInvitationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripInvitationDto&&(identical(other.id, id) || other.id == id)&&(identical(other.invitee, invitee) || other.invitee == invitee)&&(identical(other.role, role) || other.role == role)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,invitee,role,status);
}



}

/// @nodoc
abstract mixin class _$TripInvitationDtoCopyWith<$Res> implements $TripInvitationDtoCopyWith<$Res> {
  factory _$TripInvitationDtoCopyWith(_TripInvitationDto value, $Res Function(_TripInvitationDto) _then) = __$TripInvitationDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, ProfileSummaryDto invitee, String role, String status
});


@override $ProfileSummaryDtoCopyWith<$Res> get invitee;

}
/// @nodoc
class __$TripInvitationDtoCopyWithImpl<$Res>
    implements _$TripInvitationDtoCopyWith<$Res> {
  __$TripInvitationDtoCopyWithImpl(this._self, this._then);

  final _TripInvitationDto _self;
  final $Res Function(_TripInvitationDto) _then;

/// Create a copy of TripInvitationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? invitee = null,Object? role = null,Object? status = null,}) {
  return _then(_TripInvitationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,invitee: null == invitee ? _self.invitee : invitee // ignore: cast_nullable_to_non_nullable
as ProfileSummaryDto,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of TripInvitationDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSummaryDtoCopyWith<$Res> get invitee {
  
  return $ProfileSummaryDtoCopyWith<$Res>(_self.invitee, (value) {
    return _then(_self.copyWith(invitee: value));
  });
}
}


/// @nodoc
mixin _$TripJoinRequestDto {

 String get id; ProfileSummaryDto get applicant;
/// Create a copy of TripJoinRequestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripJoinRequestDtoCopyWith<TripJoinRequestDto> get copyWith => _$TripJoinRequestDtoCopyWithImpl<TripJoinRequestDto>(this as TripJoinRequestDto, _$identity);

  /// Serializes this TripJoinRequestDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripJoinRequestDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripJoinRequestDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.applicant, _this.applicant) || other.applicant == _this.applicant));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripJoinRequestDto;
  return Object.hash(runtimeType,_this.id,_this.applicant);
}



}

/// @nodoc
abstract mixin class $TripJoinRequestDtoCopyWith<$Res>  {
  factory $TripJoinRequestDtoCopyWith(TripJoinRequestDto value, $Res Function(TripJoinRequestDto) _then) = _$TripJoinRequestDtoCopyWithImpl;
@useResult
$Res call({
 String id, ProfileSummaryDto applicant
});


$ProfileSummaryDtoCopyWith<$Res> get applicant;

}
/// @nodoc
class _$TripJoinRequestDtoCopyWithImpl<$Res>
    implements $TripJoinRequestDtoCopyWith<$Res> {
  _$TripJoinRequestDtoCopyWithImpl(this._self, this._then);

  final TripJoinRequestDto _self;
  final $Res Function(TripJoinRequestDto) _then;

/// Create a copy of TripJoinRequestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? applicant = null,}) {
  return _then(TripJoinRequestDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,applicant: null == applicant ? _self.applicant : applicant // ignore: cast_nullable_to_non_nullable
as ProfileSummaryDto,
  ));
}
/// Create a copy of TripJoinRequestDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSummaryDtoCopyWith<$Res> get applicant {
  
  return $ProfileSummaryDtoCopyWith<$Res>(_self.applicant, (value) {
    return _then(_self.copyWith(applicant: value));
  });
}
}


/// Adds pattern-matching-related methods to [TripJoinRequestDto].
extension TripJoinRequestDtoPatterns on TripJoinRequestDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripJoinRequestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripJoinRequestDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripJoinRequestDto value)  $default,){
final _that = this;
switch (_that) {
case _TripJoinRequestDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripJoinRequestDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripJoinRequestDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ProfileSummaryDto applicant)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripJoinRequestDto() when $default != null:
return $default(_that.id,_that.applicant);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ProfileSummaryDto applicant)  $default,) {final _that = this;
switch (_that) {
case _TripJoinRequestDto():
return $default(_that.id,_that.applicant);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ProfileSummaryDto applicant)?  $default,) {final _that = this;
switch (_that) {
case _TripJoinRequestDto() when $default != null:
return $default(_that.id,_that.applicant);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripJoinRequestDto implements TripJoinRequestDto {
  const _TripJoinRequestDto({required this.id, required this.applicant});
  factory _TripJoinRequestDto.fromJson(Map<String, dynamic> json) => _$TripJoinRequestDtoFromJson(json);

@override final  String id;
@override final  ProfileSummaryDto applicant;

/// Create a copy of TripJoinRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripJoinRequestDtoCopyWith<_TripJoinRequestDto> get copyWith => __$TripJoinRequestDtoCopyWithImpl<_TripJoinRequestDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripJoinRequestDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripJoinRequestDto&&(identical(other.id, id) || other.id == id)&&(identical(other.applicant, applicant) || other.applicant == applicant));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,applicant);
}



}

/// @nodoc
abstract mixin class _$TripJoinRequestDtoCopyWith<$Res> implements $TripJoinRequestDtoCopyWith<$Res> {
  factory _$TripJoinRequestDtoCopyWith(_TripJoinRequestDto value, $Res Function(_TripJoinRequestDto) _then) = __$TripJoinRequestDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, ProfileSummaryDto applicant
});


@override $ProfileSummaryDtoCopyWith<$Res> get applicant;

}
/// @nodoc
class __$TripJoinRequestDtoCopyWithImpl<$Res>
    implements _$TripJoinRequestDtoCopyWith<$Res> {
  __$TripJoinRequestDtoCopyWithImpl(this._self, this._then);

  final _TripJoinRequestDto _self;
  final $Res Function(_TripJoinRequestDto) _then;

/// Create a copy of TripJoinRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? applicant = null,}) {
  return _then(_TripJoinRequestDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,applicant: null == applicant ? _self.applicant : applicant // ignore: cast_nullable_to_non_nullable
as ProfileSummaryDto,
  ));
}

/// Create a copy of TripJoinRequestDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSummaryDtoCopyWith<$Res> get applicant {
  
  return $ProfileSummaryDtoCopyWith<$Res>(_self.applicant, (value) {
    return _then(_self.copyWith(applicant: value));
  });
}
}


/// @nodoc
mixin _$TripMembersDto {

 String get myRole; List<TripMemberDto> get members; List<TripInvitationDto> get invitations; List<TripJoinRequestDto> get joinRequests;
/// Create a copy of TripMembersDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripMembersDtoCopyWith<TripMembersDto> get copyWith => _$TripMembersDtoCopyWithImpl<TripMembersDto>(this as TripMembersDto, _$identity);

  /// Serializes this TripMembersDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripMembersDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripMembersDto&&(identical(other.myRole, _this.myRole) || other.myRole == _this.myRole)&&const DeepCollectionEquality().equals(other.members, _this.members)&&const DeepCollectionEquality().equals(other.invitations, _this.invitations)&&const DeepCollectionEquality().equals(other.joinRequests, _this.joinRequests));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripMembersDto;
  return Object.hash(runtimeType,_this.myRole,const DeepCollectionEquality().hash(_this.members),const DeepCollectionEquality().hash(_this.invitations),const DeepCollectionEquality().hash(_this.joinRequests));
}



}

/// @nodoc
abstract mixin class $TripMembersDtoCopyWith<$Res>  {
  factory $TripMembersDtoCopyWith(TripMembersDto value, $Res Function(TripMembersDto) _then) = _$TripMembersDtoCopyWithImpl;
@useResult
$Res call({
 String myRole, List<TripMemberDto> members, List<TripInvitationDto> invitations, List<TripJoinRequestDto> joinRequests
});




}
/// @nodoc
class _$TripMembersDtoCopyWithImpl<$Res>
    implements $TripMembersDtoCopyWith<$Res> {
  _$TripMembersDtoCopyWithImpl(this._self, this._then);

  final TripMembersDto _self;
  final $Res Function(TripMembersDto) _then;

/// Create a copy of TripMembersDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? myRole = null,Object? members = null,Object? invitations = null,Object? joinRequests = null,}) {
  return _then(TripMembersDto(
myRole: null == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as String,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<TripMemberDto>,invitations: null == invitations ? _self.invitations : invitations // ignore: cast_nullable_to_non_nullable
as List<TripInvitationDto>,joinRequests: null == joinRequests ? _self.joinRequests : joinRequests // ignore: cast_nullable_to_non_nullable
as List<TripJoinRequestDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [TripMembersDto].
extension TripMembersDtoPatterns on TripMembersDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripMembersDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripMembersDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripMembersDto value)  $default,){
final _that = this;
switch (_that) {
case _TripMembersDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripMembersDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripMembersDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String myRole,  List<TripMemberDto> members,  List<TripInvitationDto> invitations,  List<TripJoinRequestDto> joinRequests)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripMembersDto() when $default != null:
return $default(_that.myRole,_that.members,_that.invitations,_that.joinRequests);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String myRole,  List<TripMemberDto> members,  List<TripInvitationDto> invitations,  List<TripJoinRequestDto> joinRequests)  $default,) {final _that = this;
switch (_that) {
case _TripMembersDto():
return $default(_that.myRole,_that.members,_that.invitations,_that.joinRequests);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String myRole,  List<TripMemberDto> members,  List<TripInvitationDto> invitations,  List<TripJoinRequestDto> joinRequests)?  $default,) {final _that = this;
switch (_that) {
case _TripMembersDto() when $default != null:
return $default(_that.myRole,_that.members,_that.invitations,_that.joinRequests);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripMembersDto implements TripMembersDto {
  const _TripMembersDto({required this.myRole, required  List<TripMemberDto> members, required  List<TripInvitationDto> invitations, required  List<TripJoinRequestDto> joinRequests}): _members = members,_invitations = invitations,_joinRequests = joinRequests;
  factory _TripMembersDto.fromJson(Map<String, dynamic> json) => _$TripMembersDtoFromJson(json);

@override final  String myRole;
 final  List<TripMemberDto> _members;
@override List<TripMemberDto> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}

 final  List<TripInvitationDto> _invitations;
@override List<TripInvitationDto> get invitations {
  if (_invitations is EqualUnmodifiableListView) return _invitations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_invitations);
}

 final  List<TripJoinRequestDto> _joinRequests;
@override List<TripJoinRequestDto> get joinRequests {
  if (_joinRequests is EqualUnmodifiableListView) return _joinRequests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_joinRequests);
}


/// Create a copy of TripMembersDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripMembersDtoCopyWith<_TripMembersDto> get copyWith => __$TripMembersDtoCopyWithImpl<_TripMembersDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripMembersDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripMembersDto&&(identical(other.myRole, myRole) || other.myRole == myRole)&&const DeepCollectionEquality().equals(other.members, _members)&&const DeepCollectionEquality().equals(other.invitations, _invitations)&&const DeepCollectionEquality().equals(other.joinRequests, _joinRequests));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,myRole,const DeepCollectionEquality().hash(_members),const DeepCollectionEquality().hash(_invitations),const DeepCollectionEquality().hash(_joinRequests));
}



}

/// @nodoc
abstract mixin class _$TripMembersDtoCopyWith<$Res> implements $TripMembersDtoCopyWith<$Res> {
  factory _$TripMembersDtoCopyWith(_TripMembersDto value, $Res Function(_TripMembersDto) _then) = __$TripMembersDtoCopyWithImpl;
@override @useResult
$Res call({
 String myRole, List<TripMemberDto> members, List<TripInvitationDto> invitations, List<TripJoinRequestDto> joinRequests
});




}
/// @nodoc
class __$TripMembersDtoCopyWithImpl<$Res>
    implements _$TripMembersDtoCopyWith<$Res> {
  __$TripMembersDtoCopyWithImpl(this._self, this._then);

  final _TripMembersDto _self;
  final $Res Function(_TripMembersDto) _then;

/// Create a copy of TripMembersDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? myRole = null,Object? members = null,Object? invitations = null,Object? joinRequests = null,}) {
  return _then(_TripMembersDto(
myRole: null == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as String,members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<TripMemberDto>,invitations: null == invitations ? _self._invitations : invitations // ignore: cast_nullable_to_non_nullable
as List<TripInvitationDto>,joinRequests: null == joinRequests ? _self._joinRequests : joinRequests // ignore: cast_nullable_to_non_nullable
as List<TripJoinRequestDto>,
  ));
}


}


/// @nodoc
mixin _$TripJoinCodeDto {

 String get code; String get joinUrl; DateTime get expiresAt;
/// Create a copy of TripJoinCodeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripJoinCodeDtoCopyWith<TripJoinCodeDto> get copyWith => _$TripJoinCodeDtoCopyWithImpl<TripJoinCodeDto>(this as TripJoinCodeDto, _$identity);

  /// Serializes this TripJoinCodeDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripJoinCodeDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripJoinCodeDto&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.joinUrl, _this.joinUrl) || other.joinUrl == _this.joinUrl)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripJoinCodeDto;
  return Object.hash(runtimeType,_this.code,_this.joinUrl,_this.expiresAt);
}



}

/// @nodoc
abstract mixin class $TripJoinCodeDtoCopyWith<$Res>  {
  factory $TripJoinCodeDtoCopyWith(TripJoinCodeDto value, $Res Function(TripJoinCodeDto) _then) = _$TripJoinCodeDtoCopyWithImpl;
@useResult
$Res call({
 String code, String joinUrl, DateTime expiresAt
});




}
/// @nodoc
class _$TripJoinCodeDtoCopyWithImpl<$Res>
    implements $TripJoinCodeDtoCopyWith<$Res> {
  _$TripJoinCodeDtoCopyWithImpl(this._self, this._then);

  final TripJoinCodeDto _self;
  final $Res Function(TripJoinCodeDto) _then;

/// Create a copy of TripJoinCodeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? joinUrl = null,Object? expiresAt = null,}) {
  return _then(TripJoinCodeDto(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,joinUrl: null == joinUrl ? _self.joinUrl : joinUrl // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [TripJoinCodeDto].
extension TripJoinCodeDtoPatterns on TripJoinCodeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripJoinCodeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripJoinCodeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripJoinCodeDto value)  $default,){
final _that = this;
switch (_that) {
case _TripJoinCodeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripJoinCodeDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripJoinCodeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String joinUrl,  DateTime expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripJoinCodeDto() when $default != null:
return $default(_that.code,_that.joinUrl,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String joinUrl,  DateTime expiresAt)  $default,) {final _that = this;
switch (_that) {
case _TripJoinCodeDto():
return $default(_that.code,_that.joinUrl,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String joinUrl,  DateTime expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _TripJoinCodeDto() when $default != null:
return $default(_that.code,_that.joinUrl,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripJoinCodeDto implements TripJoinCodeDto {
  const _TripJoinCodeDto({required this.code, required this.joinUrl, required this.expiresAt});
  factory _TripJoinCodeDto.fromJson(Map<String, dynamic> json) => _$TripJoinCodeDtoFromJson(json);

@override final  String code;
@override final  String joinUrl;
@override final  DateTime expiresAt;

/// Create a copy of TripJoinCodeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripJoinCodeDtoCopyWith<_TripJoinCodeDto> get copyWith => __$TripJoinCodeDtoCopyWithImpl<_TripJoinCodeDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripJoinCodeDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripJoinCodeDto&&(identical(other.code, code) || other.code == code)&&(identical(other.joinUrl, joinUrl) || other.joinUrl == joinUrl)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,code,joinUrl,expiresAt);
}



}

/// @nodoc
abstract mixin class _$TripJoinCodeDtoCopyWith<$Res> implements $TripJoinCodeDtoCopyWith<$Res> {
  factory _$TripJoinCodeDtoCopyWith(_TripJoinCodeDto value, $Res Function(_TripJoinCodeDto) _then) = __$TripJoinCodeDtoCopyWithImpl;
@override @useResult
$Res call({
 String code, String joinUrl, DateTime expiresAt
});




}
/// @nodoc
class __$TripJoinCodeDtoCopyWithImpl<$Res>
    implements _$TripJoinCodeDtoCopyWith<$Res> {
  __$TripJoinCodeDtoCopyWithImpl(this._self, this._then);

  final _TripJoinCodeDto _self;
  final $Res Function(_TripJoinCodeDto) _then;

/// Create a copy of TripJoinCodeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? joinUrl = null,Object? expiresAt = null,}) {
  return _then(_TripJoinCodeDto(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,joinUrl: null == joinUrl ? _self.joinUrl : joinUrl // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$MyTripInvitationDto {

 String get id; String get tripTitle; String get startDate; String get endDate; ProfileSummaryDto get inviter; String get role;
/// Create a copy of MyTripInvitationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyTripInvitationDtoCopyWith<MyTripInvitationDto> get copyWith => _$MyTripInvitationDtoCopyWithImpl<MyTripInvitationDto>(this as MyTripInvitationDto, _$identity);

  /// Serializes this MyTripInvitationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MyTripInvitationDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyTripInvitationDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.tripTitle, _this.tripTitle) || other.tripTitle == _this.tripTitle)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.inviter, _this.inviter) || other.inviter == _this.inviter)&&(identical(other.role, _this.role) || other.role == _this.role));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MyTripInvitationDto;
  return Object.hash(runtimeType,_this.id,_this.tripTitle,_this.startDate,_this.endDate,_this.inviter,_this.role);
}



}

/// @nodoc
abstract mixin class $MyTripInvitationDtoCopyWith<$Res>  {
  factory $MyTripInvitationDtoCopyWith(MyTripInvitationDto value, $Res Function(MyTripInvitationDto) _then) = _$MyTripInvitationDtoCopyWithImpl;
@useResult
$Res call({
 String id, String tripTitle, String startDate, String endDate, ProfileSummaryDto inviter, String role
});


$ProfileSummaryDtoCopyWith<$Res> get inviter;

}
/// @nodoc
class _$MyTripInvitationDtoCopyWithImpl<$Res>
    implements $MyTripInvitationDtoCopyWith<$Res> {
  _$MyTripInvitationDtoCopyWithImpl(this._self, this._then);

  final MyTripInvitationDto _self;
  final $Res Function(MyTripInvitationDto) _then;

/// Create a copy of MyTripInvitationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tripTitle = null,Object? startDate = null,Object? endDate = null,Object? inviter = null,Object? role = null,}) {
  return _then(MyTripInvitationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tripTitle: null == tripTitle ? _self.tripTitle : tripTitle // ignore: cast_nullable_to_non_nullable
as String,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String,inviter: null == inviter ? _self.inviter : inviter // ignore: cast_nullable_to_non_nullable
as ProfileSummaryDto,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of MyTripInvitationDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSummaryDtoCopyWith<$Res> get inviter {
  
  return $ProfileSummaryDtoCopyWith<$Res>(_self.inviter, (value) {
    return _then(_self.copyWith(inviter: value));
  });
}
}


/// Adds pattern-matching-related methods to [MyTripInvitationDto].
extension MyTripInvitationDtoPatterns on MyTripInvitationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyTripInvitationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyTripInvitationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyTripInvitationDto value)  $default,){
final _that = this;
switch (_that) {
case _MyTripInvitationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyTripInvitationDto value)?  $default,){
final _that = this;
switch (_that) {
case _MyTripInvitationDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String tripTitle,  String startDate,  String endDate,  ProfileSummaryDto inviter,  String role)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyTripInvitationDto() when $default != null:
return $default(_that.id,_that.tripTitle,_that.startDate,_that.endDate,_that.inviter,_that.role);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String tripTitle,  String startDate,  String endDate,  ProfileSummaryDto inviter,  String role)  $default,) {final _that = this;
switch (_that) {
case _MyTripInvitationDto():
return $default(_that.id,_that.tripTitle,_that.startDate,_that.endDate,_that.inviter,_that.role);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String tripTitle,  String startDate,  String endDate,  ProfileSummaryDto inviter,  String role)?  $default,) {final _that = this;
switch (_that) {
case _MyTripInvitationDto() when $default != null:
return $default(_that.id,_that.tripTitle,_that.startDate,_that.endDate,_that.inviter,_that.role);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MyTripInvitationDto implements MyTripInvitationDto {
  const _MyTripInvitationDto({required this.id, required this.tripTitle, required this.startDate, required this.endDate, required this.inviter, required this.role});
  factory _MyTripInvitationDto.fromJson(Map<String, dynamic> json) => _$MyTripInvitationDtoFromJson(json);

@override final  String id;
@override final  String tripTitle;
@override final  String startDate;
@override final  String endDate;
@override final  ProfileSummaryDto inviter;
@override final  String role;

/// Create a copy of MyTripInvitationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyTripInvitationDtoCopyWith<_MyTripInvitationDto> get copyWith => __$MyTripInvitationDtoCopyWithImpl<_MyTripInvitationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MyTripInvitationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyTripInvitationDto&&(identical(other.id, id) || other.id == id)&&(identical(other.tripTitle, tripTitle) || other.tripTitle == tripTitle)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.inviter, inviter) || other.inviter == inviter)&&(identical(other.role, role) || other.role == role));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,tripTitle,startDate,endDate,inviter,role);
}



}

/// @nodoc
abstract mixin class _$MyTripInvitationDtoCopyWith<$Res> implements $MyTripInvitationDtoCopyWith<$Res> {
  factory _$MyTripInvitationDtoCopyWith(_MyTripInvitationDto value, $Res Function(_MyTripInvitationDto) _then) = __$MyTripInvitationDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String tripTitle, String startDate, String endDate, ProfileSummaryDto inviter, String role
});


@override $ProfileSummaryDtoCopyWith<$Res> get inviter;

}
/// @nodoc
class __$MyTripInvitationDtoCopyWithImpl<$Res>
    implements _$MyTripInvitationDtoCopyWith<$Res> {
  __$MyTripInvitationDtoCopyWithImpl(this._self, this._then);

  final _MyTripInvitationDto _self;
  final $Res Function(_MyTripInvitationDto) _then;

/// Create a copy of MyTripInvitationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tripTitle = null,Object? startDate = null,Object? endDate = null,Object? inviter = null,Object? role = null,}) {
  return _then(_MyTripInvitationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tripTitle: null == tripTitle ? _self.tripTitle : tripTitle // ignore: cast_nullable_to_non_nullable
as String,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String,inviter: null == inviter ? _self.inviter : inviter // ignore: cast_nullable_to_non_nullable
as ProfileSummaryDto,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of MyTripInvitationDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSummaryDtoCopyWith<$Res> get inviter {
  
  return $ProfileSummaryDtoCopyWith<$Res>(_self.inviter, (value) {
    return _then(_self.copyWith(inviter: value));
  });
}
}


/// @nodoc
mixin _$MyJoinRequestDto {

 String get id; String get ownerName;
/// Create a copy of MyJoinRequestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyJoinRequestDtoCopyWith<MyJoinRequestDto> get copyWith => _$MyJoinRequestDtoCopyWithImpl<MyJoinRequestDto>(this as MyJoinRequestDto, _$identity);

  /// Serializes this MyJoinRequestDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MyJoinRequestDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyJoinRequestDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.ownerName, _this.ownerName) || other.ownerName == _this.ownerName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MyJoinRequestDto;
  return Object.hash(runtimeType,_this.id,_this.ownerName);
}



}

/// @nodoc
abstract mixin class $MyJoinRequestDtoCopyWith<$Res>  {
  factory $MyJoinRequestDtoCopyWith(MyJoinRequestDto value, $Res Function(MyJoinRequestDto) _then) = _$MyJoinRequestDtoCopyWithImpl;
@useResult
$Res call({
 String id, String ownerName
});




}
/// @nodoc
class _$MyJoinRequestDtoCopyWithImpl<$Res>
    implements $MyJoinRequestDtoCopyWith<$Res> {
  _$MyJoinRequestDtoCopyWithImpl(this._self, this._then);

  final MyJoinRequestDto _self;
  final $Res Function(MyJoinRequestDto) _then;

/// Create a copy of MyJoinRequestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? ownerName = null,}) {
  return _then(MyJoinRequestDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownerName: null == ownerName ? _self.ownerName : ownerName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MyJoinRequestDto].
extension MyJoinRequestDtoPatterns on MyJoinRequestDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyJoinRequestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyJoinRequestDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyJoinRequestDto value)  $default,){
final _that = this;
switch (_that) {
case _MyJoinRequestDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyJoinRequestDto value)?  $default,){
final _that = this;
switch (_that) {
case _MyJoinRequestDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String ownerName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyJoinRequestDto() when $default != null:
return $default(_that.id,_that.ownerName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String ownerName)  $default,) {final _that = this;
switch (_that) {
case _MyJoinRequestDto():
return $default(_that.id,_that.ownerName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String ownerName)?  $default,) {final _that = this;
switch (_that) {
case _MyJoinRequestDto() when $default != null:
return $default(_that.id,_that.ownerName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MyJoinRequestDto implements MyJoinRequestDto {
  const _MyJoinRequestDto({required this.id, required this.ownerName});
  factory _MyJoinRequestDto.fromJson(Map<String, dynamic> json) => _$MyJoinRequestDtoFromJson(json);

@override final  String id;
@override final  String ownerName;

/// Create a copy of MyJoinRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyJoinRequestDtoCopyWith<_MyJoinRequestDto> get copyWith => __$MyJoinRequestDtoCopyWithImpl<_MyJoinRequestDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MyJoinRequestDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyJoinRequestDto&&(identical(other.id, id) || other.id == id)&&(identical(other.ownerName, ownerName) || other.ownerName == ownerName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,ownerName);
}



}

/// @nodoc
abstract mixin class _$MyJoinRequestDtoCopyWith<$Res> implements $MyJoinRequestDtoCopyWith<$Res> {
  factory _$MyJoinRequestDtoCopyWith(_MyJoinRequestDto value, $Res Function(_MyJoinRequestDto) _then) = __$MyJoinRequestDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String ownerName
});




}
/// @nodoc
class __$MyJoinRequestDtoCopyWithImpl<$Res>
    implements _$MyJoinRequestDtoCopyWith<$Res> {
  __$MyJoinRequestDtoCopyWithImpl(this._self, this._then);

  final _MyJoinRequestDto _self;
  final $Res Function(_MyJoinRequestDto) _then;

/// Create a copy of MyJoinRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? ownerName = null,}) {
  return _then(_MyJoinRequestDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownerName: null == ownerName ? _self.ownerName : ownerName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TripPartyDto {

 int get version; List<StagingTripStopDto> get destinations; int? get travelerCount; StagingTripPlanningDto? get planning;
/// Create a copy of TripPartyDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripPartyDtoCopyWith<TripPartyDto> get copyWith => _$TripPartyDtoCopyWithImpl<TripPartyDto>(this as TripPartyDto, _$identity);

  /// Serializes this TripPartyDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripPartyDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripPartyDto&&(identical(other.version, _this.version) || other.version == _this.version)&&const DeepCollectionEquality().equals(other.destinations, _this.destinations)&&(identical(other.travelerCount, _this.travelerCount) || other.travelerCount == _this.travelerCount)&&(identical(other.planning, _this.planning) || other.planning == _this.planning));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripPartyDto;
  return Object.hash(runtimeType,_this.version,const DeepCollectionEquality().hash(_this.destinations),_this.travelerCount,_this.planning);
}



}

/// @nodoc
abstract mixin class $TripPartyDtoCopyWith<$Res>  {
  factory $TripPartyDtoCopyWith(TripPartyDto value, $Res Function(TripPartyDto) _then) = _$TripPartyDtoCopyWithImpl;
@useResult
$Res call({
 int version, List<StagingTripStopDto> destinations, int? travelerCount, StagingTripPlanningDto? planning
});


$StagingTripPlanningDtoCopyWith<$Res>? get planning;

}
/// @nodoc
class _$TripPartyDtoCopyWithImpl<$Res>
    implements $TripPartyDtoCopyWith<$Res> {
  _$TripPartyDtoCopyWithImpl(this._self, this._then);

  final TripPartyDto _self;
  final $Res Function(TripPartyDto) _then;

/// Create a copy of TripPartyDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? destinations = null,Object? travelerCount = freezed,Object? planning = freezed,}) {
  return _then(TripPartyDto(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,destinations: null == destinations ? _self.destinations : destinations // ignore: cast_nullable_to_non_nullable
as List<StagingTripStopDto>,travelerCount: freezed == travelerCount ? _self.travelerCount : travelerCount // ignore: cast_nullable_to_non_nullable
as int?,planning: freezed == planning ? _self.planning : planning // ignore: cast_nullable_to_non_nullable
as StagingTripPlanningDto?,
  ));
}
/// Create a copy of TripPartyDto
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


/// Adds pattern-matching-related methods to [TripPartyDto].
extension TripPartyDtoPatterns on TripPartyDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripPartyDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripPartyDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripPartyDto value)  $default,){
final _that = this;
switch (_that) {
case _TripPartyDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripPartyDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripPartyDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int version,  List<StagingTripStopDto> destinations,  int? travelerCount,  StagingTripPlanningDto? planning)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripPartyDto() when $default != null:
return $default(_that.version,_that.destinations,_that.travelerCount,_that.planning);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int version,  List<StagingTripStopDto> destinations,  int? travelerCount,  StagingTripPlanningDto? planning)  $default,) {final _that = this;
switch (_that) {
case _TripPartyDto():
return $default(_that.version,_that.destinations,_that.travelerCount,_that.planning);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int version,  List<StagingTripStopDto> destinations,  int? travelerCount,  StagingTripPlanningDto? planning)?  $default,) {final _that = this;
switch (_that) {
case _TripPartyDto() when $default != null:
return $default(_that.version,_that.destinations,_that.travelerCount,_that.planning);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripPartyDto implements TripPartyDto {
  const _TripPartyDto({required this.version,  List<StagingTripStopDto> destinations = const <StagingTripStopDto>[], this.travelerCount, this.planning}): _destinations = destinations;
  factory _TripPartyDto.fromJson(Map<String, dynamic> json) => _$TripPartyDtoFromJson(json);

@override final  int version;
 final  List<StagingTripStopDto> _destinations;
@override@JsonKey() List<StagingTripStopDto> get destinations {
  if (_destinations is EqualUnmodifiableListView) return _destinations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_destinations);
}

@override final  int? travelerCount;
@override final  StagingTripPlanningDto? planning;

/// Create a copy of TripPartyDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripPartyDtoCopyWith<_TripPartyDto> get copyWith => __$TripPartyDtoCopyWithImpl<_TripPartyDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripPartyDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripPartyDto&&(identical(other.version, version) || other.version == version)&&const DeepCollectionEquality().equals(other.destinations, _destinations)&&(identical(other.travelerCount, travelerCount) || other.travelerCount == travelerCount)&&(identical(other.planning, planning) || other.planning == planning));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,version,const DeepCollectionEquality().hash(_destinations),travelerCount,planning);
}



}

/// @nodoc
abstract mixin class _$TripPartyDtoCopyWith<$Res> implements $TripPartyDtoCopyWith<$Res> {
  factory _$TripPartyDtoCopyWith(_TripPartyDto value, $Res Function(_TripPartyDto) _then) = __$TripPartyDtoCopyWithImpl;
@override @useResult
$Res call({
 int version, List<StagingTripStopDto> destinations, int? travelerCount, StagingTripPlanningDto? planning
});


@override $StagingTripPlanningDtoCopyWith<$Res>? get planning;

}
/// @nodoc
class __$TripPartyDtoCopyWithImpl<$Res>
    implements _$TripPartyDtoCopyWith<$Res> {
  __$TripPartyDtoCopyWithImpl(this._self, this._then);

  final _TripPartyDto _self;
  final $Res Function(_TripPartyDto) _then;

/// Create a copy of TripPartyDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? destinations = null,Object? travelerCount = freezed,Object? planning = freezed,}) {
  return _then(_TripPartyDto(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,destinations: null == destinations ? _self._destinations : destinations // ignore: cast_nullable_to_non_nullable
as List<StagingTripStopDto>,travelerCount: freezed == travelerCount ? _self.travelerCount : travelerCount // ignore: cast_nullable_to_non_nullable
as int?,planning: freezed == planning ? _self.planning : planning // ignore: cast_nullable_to_non_nullable
as StagingTripPlanningDto?,
  ));
}

/// Create a copy of TripPartyDto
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

// dart format on
