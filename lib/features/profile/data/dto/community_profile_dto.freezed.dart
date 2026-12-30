// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'community_profile_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProfileAvatarDto {

 String? get mediaId; String? get url; String? get thumbUrl;
/// Create a copy of ProfileAvatarDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileAvatarDtoCopyWith<ProfileAvatarDto> get copyWith => _$ProfileAvatarDtoCopyWithImpl<ProfileAvatarDto>(this as ProfileAvatarDto, _$identity);

  /// Serializes this ProfileAvatarDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProfileAvatarDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileAvatarDto&&(identical(other.mediaId, _this.mediaId) || other.mediaId == _this.mediaId)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.thumbUrl, _this.thumbUrl) || other.thumbUrl == _this.thumbUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProfileAvatarDto;
  return Object.hash(runtimeType,_this.mediaId,_this.url,_this.thumbUrl);
}



}

/// @nodoc
abstract mixin class $ProfileAvatarDtoCopyWith<$Res>  {
  factory $ProfileAvatarDtoCopyWith(ProfileAvatarDto value, $Res Function(ProfileAvatarDto) _then) = _$ProfileAvatarDtoCopyWithImpl;
@useResult
$Res call({
 String? mediaId, String? url, String? thumbUrl
});




}
/// @nodoc
class _$ProfileAvatarDtoCopyWithImpl<$Res>
    implements $ProfileAvatarDtoCopyWith<$Res> {
  _$ProfileAvatarDtoCopyWithImpl(this._self, this._then);

  final ProfileAvatarDto _self;
  final $Res Function(ProfileAvatarDto) _then;

/// Create a copy of ProfileAvatarDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mediaId = freezed,Object? url = freezed,Object? thumbUrl = freezed,}) {
  return _then(ProfileAvatarDto(
mediaId: freezed == mediaId ? _self.mediaId : mediaId // ignore: cast_nullable_to_non_nullable
as String?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProfileAvatarDto].
extension ProfileAvatarDtoPatterns on ProfileAvatarDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileAvatarDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileAvatarDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileAvatarDto value)  $default,){
final _that = this;
switch (_that) {
case _ProfileAvatarDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileAvatarDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileAvatarDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? mediaId,  String? url,  String? thumbUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileAvatarDto() when $default != null:
return $default(_that.mediaId,_that.url,_that.thumbUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? mediaId,  String? url,  String? thumbUrl)  $default,) {final _that = this;
switch (_that) {
case _ProfileAvatarDto():
return $default(_that.mediaId,_that.url,_that.thumbUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? mediaId,  String? url,  String? thumbUrl)?  $default,) {final _that = this;
switch (_that) {
case _ProfileAvatarDto() when $default != null:
return $default(_that.mediaId,_that.url,_that.thumbUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProfileAvatarDto implements ProfileAvatarDto {
  const _ProfileAvatarDto({this.mediaId, this.url, this.thumbUrl});
  factory _ProfileAvatarDto.fromJson(Map<String, dynamic> json) => _$ProfileAvatarDtoFromJson(json);

@override final  String? mediaId;
@override final  String? url;
@override final  String? thumbUrl;

/// Create a copy of ProfileAvatarDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileAvatarDtoCopyWith<_ProfileAvatarDto> get copyWith => __$ProfileAvatarDtoCopyWithImpl<_ProfileAvatarDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProfileAvatarDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileAvatarDto&&(identical(other.mediaId, mediaId) || other.mediaId == mediaId)&&(identical(other.url, url) || other.url == url)&&(identical(other.thumbUrl, thumbUrl) || other.thumbUrl == thumbUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mediaId,url,thumbUrl);
}



}

/// @nodoc
abstract mixin class _$ProfileAvatarDtoCopyWith<$Res> implements $ProfileAvatarDtoCopyWith<$Res> {
  factory _$ProfileAvatarDtoCopyWith(_ProfileAvatarDto value, $Res Function(_ProfileAvatarDto) _then) = __$ProfileAvatarDtoCopyWithImpl;
@override @useResult
$Res call({
 String? mediaId, String? url, String? thumbUrl
});




}
/// @nodoc
class __$ProfileAvatarDtoCopyWithImpl<$Res>
    implements _$ProfileAvatarDtoCopyWith<$Res> {
  __$ProfileAvatarDtoCopyWithImpl(this._self, this._then);

  final _ProfileAvatarDto _self;
  final $Res Function(_ProfileAvatarDto) _then;

/// Create a copy of ProfileAvatarDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mediaId = freezed,Object? url = freezed,Object? thumbUrl = freezed,}) {
  return _then(_ProfileAvatarDto(
mediaId: freezed == mediaId ? _self.mediaId : mediaId // ignore: cast_nullable_to_non_nullable
as String?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$CommunityProfileDto {

 String get accountId; String? get displayName; String? get username; String? get bio; String get profileVisibility; int? get followerCount; int? get followingCount; ProfileAvatarDto? get avatar;
/// Create a copy of CommunityProfileDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommunityProfileDtoCopyWith<CommunityProfileDto> get copyWith => _$CommunityProfileDtoCopyWithImpl<CommunityProfileDto>(this as CommunityProfileDto, _$identity);

  /// Serializes this CommunityProfileDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CommunityProfileDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommunityProfileDto&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&(identical(other.profileVisibility, _this.profileVisibility) || other.profileVisibility == _this.profileVisibility)&&(identical(other.followerCount, _this.followerCount) || other.followerCount == _this.followerCount)&&(identical(other.followingCount, _this.followingCount) || other.followingCount == _this.followingCount)&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CommunityProfileDto;
  return Object.hash(runtimeType,_this.accountId,_this.displayName,_this.username,_this.bio,_this.profileVisibility,_this.followerCount,_this.followingCount,_this.avatar);
}

@override
String toString() {
  final _this = this as CommunityProfileDto;
  return 'CommunityProfileDto(accountId: ${_this.accountId}, displayName: ${_this.displayName}, username: ${_this.username}, bio: ${_this.bio}, profileVisibility: ${_this.profileVisibility}, followerCount: ${_this.followerCount}, followingCount: ${_this.followingCount}, avatar: ${_this.avatar})';
}


}

/// @nodoc
abstract mixin class $CommunityProfileDtoCopyWith<$Res>  {
  factory $CommunityProfileDtoCopyWith(CommunityProfileDto value, $Res Function(CommunityProfileDto) _then) = _$CommunityProfileDtoCopyWithImpl;
@useResult
$Res call({
 String accountId, String? displayName, String? username, String? bio, String profileVisibility, int? followerCount, int? followingCount, ProfileAvatarDto? avatar
});


$ProfileAvatarDtoCopyWith<$Res>? get avatar;

}
/// @nodoc
class _$CommunityProfileDtoCopyWithImpl<$Res>
    implements $CommunityProfileDtoCopyWith<$Res> {
  _$CommunityProfileDtoCopyWithImpl(this._self, this._then);

  final CommunityProfileDto _self;
  final $Res Function(CommunityProfileDto) _then;

/// Create a copy of CommunityProfileDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accountId = null,Object? displayName = freezed,Object? username = freezed,Object? bio = freezed,Object? profileVisibility = null,Object? followerCount = freezed,Object? followingCount = freezed,Object? avatar = freezed,}) {
  return _then(CommunityProfileDto(
accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,profileVisibility: null == profileVisibility ? _self.profileVisibility : profileVisibility // ignore: cast_nullable_to_non_nullable
as String,followerCount: freezed == followerCount ? _self.followerCount : followerCount // ignore: cast_nullable_to_non_nullable
as int?,followingCount: freezed == followingCount ? _self.followingCount : followingCount // ignore: cast_nullable_to_non_nullable
as int?,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as ProfileAvatarDto?,
  ));
}
/// Create a copy of CommunityProfileDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileAvatarDtoCopyWith<$Res>? get avatar {
    if (_self.avatar == null) {
    return null;
  }

  return $ProfileAvatarDtoCopyWith<$Res>(_self.avatar!, (value) {
    return _then(_self.copyWith(avatar: value));
  });
}
}


/// Adds pattern-matching-related methods to [CommunityProfileDto].
extension CommunityProfileDtoPatterns on CommunityProfileDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommunityProfileDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommunityProfileDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommunityProfileDto value)  $default,){
final _that = this;
switch (_that) {
case _CommunityProfileDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommunityProfileDto value)?  $default,){
final _that = this;
switch (_that) {
case _CommunityProfileDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String accountId,  String? displayName,  String? username,  String? bio,  String profileVisibility,  int? followerCount,  int? followingCount,  ProfileAvatarDto? avatar)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CommunityProfileDto() when $default != null:
return $default(_that.accountId,_that.displayName,_that.username,_that.bio,_that.profileVisibility,_that.followerCount,_that.followingCount,_that.avatar);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String accountId,  String? displayName,  String? username,  String? bio,  String profileVisibility,  int? followerCount,  int? followingCount,  ProfileAvatarDto? avatar)  $default,) {final _that = this;
switch (_that) {
case _CommunityProfileDto():
return $default(_that.accountId,_that.displayName,_that.username,_that.bio,_that.profileVisibility,_that.followerCount,_that.followingCount,_that.avatar);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String accountId,  String? displayName,  String? username,  String? bio,  String profileVisibility,  int? followerCount,  int? followingCount,  ProfileAvatarDto? avatar)?  $default,) {final _that = this;
switch (_that) {
case _CommunityProfileDto() when $default != null:
return $default(_that.accountId,_that.displayName,_that.username,_that.bio,_that.profileVisibility,_that.followerCount,_that.followingCount,_that.avatar);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CommunityProfileDto implements CommunityProfileDto {
  const _CommunityProfileDto({required this.accountId, this.displayName, this.username, this.bio, required this.profileVisibility, this.followerCount, this.followingCount, this.avatar});
  factory _CommunityProfileDto.fromJson(Map<String, dynamic> json) => _$CommunityProfileDtoFromJson(json);

@override final  String accountId;
@override final  String? displayName;
@override final  String? username;
@override final  String? bio;
@override final  String profileVisibility;
@override final  int? followerCount;
@override final  int? followingCount;
@override final  ProfileAvatarDto? avatar;

/// Create a copy of CommunityProfileDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommunityProfileDtoCopyWith<_CommunityProfileDto> get copyWith => __$CommunityProfileDtoCopyWithImpl<_CommunityProfileDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CommunityProfileDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommunityProfileDto&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.username, username) || other.username == username)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.profileVisibility, profileVisibility) || other.profileVisibility == profileVisibility)&&(identical(other.followerCount, followerCount) || other.followerCount == followerCount)&&(identical(other.followingCount, followingCount) || other.followingCount == followingCount)&&(identical(other.avatar, avatar) || other.avatar == avatar));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accountId,displayName,username,bio,profileVisibility,followerCount,followingCount,avatar);
}

@override
String toString() {
    return 'CommunityProfileDto(accountId: $accountId, displayName: $displayName, username: $username, bio: $bio, profileVisibility: $profileVisibility, followerCount: $followerCount, followingCount: $followingCount, avatar: $avatar)';
}


}

/// @nodoc
abstract mixin class _$CommunityProfileDtoCopyWith<$Res> implements $CommunityProfileDtoCopyWith<$Res> {
  factory _$CommunityProfileDtoCopyWith(_CommunityProfileDto value, $Res Function(_CommunityProfileDto) _then) = __$CommunityProfileDtoCopyWithImpl;
@override @useResult
$Res call({
 String accountId, String? displayName, String? username, String? bio, String profileVisibility, int? followerCount, int? followingCount, ProfileAvatarDto? avatar
});


@override $ProfileAvatarDtoCopyWith<$Res>? get avatar;

}
/// @nodoc
class __$CommunityProfileDtoCopyWithImpl<$Res>
    implements _$CommunityProfileDtoCopyWith<$Res> {
  __$CommunityProfileDtoCopyWithImpl(this._self, this._then);

  final _CommunityProfileDto _self;
  final $Res Function(_CommunityProfileDto) _then;

/// Create a copy of CommunityProfileDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accountId = null,Object? displayName = freezed,Object? username = freezed,Object? bio = freezed,Object? profileVisibility = null,Object? followerCount = freezed,Object? followingCount = freezed,Object? avatar = freezed,}) {
  return _then(_CommunityProfileDto(
accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,profileVisibility: null == profileVisibility ? _self.profileVisibility : profileVisibility // ignore: cast_nullable_to_non_nullable
as String,followerCount: freezed == followerCount ? _self.followerCount : followerCount // ignore: cast_nullable_to_non_nullable
as int?,followingCount: freezed == followingCount ? _self.followingCount : followingCount // ignore: cast_nullable_to_non_nullable
as int?,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as ProfileAvatarDto?,
  ));
}

/// Create a copy of CommunityProfileDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileAvatarDtoCopyWith<$Res>? get avatar {
    if (_self.avatar == null) {
    return null;
  }

  return $ProfileAvatarDtoCopyWith<$Res>(_self.avatar!, (value) {
    return _then(_self.copyWith(avatar: value));
  });
}
}


/// @nodoc
mixin _$UsernameAvailabilityDto {

 String get username; bool get isAvailable;
/// Create a copy of UsernameAvailabilityDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UsernameAvailabilityDtoCopyWith<UsernameAvailabilityDto> get copyWith => _$UsernameAvailabilityDtoCopyWithImpl<UsernameAvailabilityDto>(this as UsernameAvailabilityDto, _$identity);

  /// Serializes this UsernameAvailabilityDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UsernameAvailabilityDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UsernameAvailabilityDto&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.isAvailable, _this.isAvailable) || other.isAvailable == _this.isAvailable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UsernameAvailabilityDto;
  return Object.hash(runtimeType,_this.username,_this.isAvailable);
}

@override
String toString() {
  final _this = this as UsernameAvailabilityDto;
  return 'UsernameAvailabilityDto(username: ${_this.username}, isAvailable: ${_this.isAvailable})';
}


}

/// @nodoc
abstract mixin class $UsernameAvailabilityDtoCopyWith<$Res>  {
  factory $UsernameAvailabilityDtoCopyWith(UsernameAvailabilityDto value, $Res Function(UsernameAvailabilityDto) _then) = _$UsernameAvailabilityDtoCopyWithImpl;
@useResult
$Res call({
 String username, bool isAvailable
});




}
/// @nodoc
class _$UsernameAvailabilityDtoCopyWithImpl<$Res>
    implements $UsernameAvailabilityDtoCopyWith<$Res> {
  _$UsernameAvailabilityDtoCopyWithImpl(this._self, this._then);

  final UsernameAvailabilityDto _self;
  final $Res Function(UsernameAvailabilityDto) _then;

/// Create a copy of UsernameAvailabilityDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? username = null,Object? isAvailable = null,}) {
  return _then(UsernameAvailabilityDto(
username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,isAvailable: null == isAvailable ? _self.isAvailable : isAvailable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [UsernameAvailabilityDto].
extension UsernameAvailabilityDtoPatterns on UsernameAvailabilityDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UsernameAvailabilityDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UsernameAvailabilityDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UsernameAvailabilityDto value)  $default,){
final _that = this;
switch (_that) {
case _UsernameAvailabilityDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UsernameAvailabilityDto value)?  $default,){
final _that = this;
switch (_that) {
case _UsernameAvailabilityDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String username,  bool isAvailable)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UsernameAvailabilityDto() when $default != null:
return $default(_that.username,_that.isAvailable);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String username,  bool isAvailable)  $default,) {final _that = this;
switch (_that) {
case _UsernameAvailabilityDto():
return $default(_that.username,_that.isAvailable);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String username,  bool isAvailable)?  $default,) {final _that = this;
switch (_that) {
case _UsernameAvailabilityDto() when $default != null:
return $default(_that.username,_that.isAvailable);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UsernameAvailabilityDto implements UsernameAvailabilityDto {
  const _UsernameAvailabilityDto({required this.username, required this.isAvailable});
  factory _UsernameAvailabilityDto.fromJson(Map<String, dynamic> json) => _$UsernameAvailabilityDtoFromJson(json);

@override final  String username;
@override final  bool isAvailable;

/// Create a copy of UsernameAvailabilityDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UsernameAvailabilityDtoCopyWith<_UsernameAvailabilityDto> get copyWith => __$UsernameAvailabilityDtoCopyWithImpl<_UsernameAvailabilityDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UsernameAvailabilityDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UsernameAvailabilityDto&&(identical(other.username, username) || other.username == username)&&(identical(other.isAvailable, isAvailable) || other.isAvailable == isAvailable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,username,isAvailable);
}

@override
String toString() {
    return 'UsernameAvailabilityDto(username: $username, isAvailable: $isAvailable)';
}


}

/// @nodoc
abstract mixin class _$UsernameAvailabilityDtoCopyWith<$Res> implements $UsernameAvailabilityDtoCopyWith<$Res> {
  factory _$UsernameAvailabilityDtoCopyWith(_UsernameAvailabilityDto value, $Res Function(_UsernameAvailabilityDto) _then) = __$UsernameAvailabilityDtoCopyWithImpl;
@override @useResult
$Res call({
 String username, bool isAvailable
});




}
/// @nodoc
class __$UsernameAvailabilityDtoCopyWithImpl<$Res>
    implements _$UsernameAvailabilityDtoCopyWith<$Res> {
  __$UsernameAvailabilityDtoCopyWithImpl(this._self, this._then);

  final _UsernameAvailabilityDto _self;
  final $Res Function(_UsernameAvailabilityDto) _then;

/// Create a copy of UsernameAvailabilityDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? username = null,Object? isAvailable = null,}) {
  return _then(_UsernameAvailabilityDto(
username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,isAvailable: null == isAvailable ? _self.isAvailable : isAvailable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
