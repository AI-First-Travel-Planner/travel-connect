// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'person_profile_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PersonProfileDto {

 String get accountId; String? get displayName; String? get username; String? get bio; String? get profileVisibility; int? get followerCount; int? get followingCount; int? get likeCount; MediaRefDto? get avatar; bool get isMe; bool get isFollowing; bool get isFollowedBy; bool get isBlocked; bool get isAuthorHidden;
/// Create a copy of PersonProfileDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonProfileDtoCopyWith<PersonProfileDto> get copyWith => _$PersonProfileDtoCopyWithImpl<PersonProfileDto>(this as PersonProfileDto, _$identity);

  /// Serializes this PersonProfileDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PersonProfileDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonProfileDto&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&(identical(other.profileVisibility, _this.profileVisibility) || other.profileVisibility == _this.profileVisibility)&&(identical(other.followerCount, _this.followerCount) || other.followerCount == _this.followerCount)&&(identical(other.followingCount, _this.followingCount) || other.followingCount == _this.followingCount)&&(identical(other.likeCount, _this.likeCount) || other.likeCount == _this.likeCount)&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar)&&(identical(other.isMe, _this.isMe) || other.isMe == _this.isMe)&&(identical(other.isFollowing, _this.isFollowing) || other.isFollowing == _this.isFollowing)&&(identical(other.isFollowedBy, _this.isFollowedBy) || other.isFollowedBy == _this.isFollowedBy)&&(identical(other.isBlocked, _this.isBlocked) || other.isBlocked == _this.isBlocked)&&(identical(other.isAuthorHidden, _this.isAuthorHidden) || other.isAuthorHidden == _this.isAuthorHidden));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PersonProfileDto;
  return Object.hash(runtimeType,_this.accountId,_this.displayName,_this.username,_this.bio,_this.profileVisibility,_this.followerCount,_this.followingCount,_this.likeCount,_this.avatar,_this.isMe,_this.isFollowing,_this.isFollowedBy,_this.isBlocked,_this.isAuthorHidden);
}

@override
String toString() {
  final _this = this as PersonProfileDto;
  return 'PersonProfileDto(accountId: ${_this.accountId}, displayName: ${_this.displayName}, username: ${_this.username}, bio: ${_this.bio}, profileVisibility: ${_this.profileVisibility}, followerCount: ${_this.followerCount}, followingCount: ${_this.followingCount}, likeCount: ${_this.likeCount}, avatar: ${_this.avatar}, isMe: ${_this.isMe}, isFollowing: ${_this.isFollowing}, isFollowedBy: ${_this.isFollowedBy}, isBlocked: ${_this.isBlocked}, isAuthorHidden: ${_this.isAuthorHidden})';
}


}

/// @nodoc
abstract mixin class $PersonProfileDtoCopyWith<$Res>  {
  factory $PersonProfileDtoCopyWith(PersonProfileDto value, $Res Function(PersonProfileDto) _then) = _$PersonProfileDtoCopyWithImpl;
@useResult
$Res call({
 String accountId, String? displayName, String? username, String? bio, String? profileVisibility, int? followerCount, int? followingCount, int? likeCount, MediaRefDto? avatar, bool isMe, bool isFollowing, bool isFollowedBy, bool isBlocked, bool isAuthorHidden
});


$MediaRefDtoCopyWith<$Res>? get avatar;

}
/// @nodoc
class _$PersonProfileDtoCopyWithImpl<$Res>
    implements $PersonProfileDtoCopyWith<$Res> {
  _$PersonProfileDtoCopyWithImpl(this._self, this._then);

  final PersonProfileDto _self;
  final $Res Function(PersonProfileDto) _then;

/// Create a copy of PersonProfileDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accountId = null,Object? displayName = freezed,Object? username = freezed,Object? bio = freezed,Object? profileVisibility = freezed,Object? followerCount = freezed,Object? followingCount = freezed,Object? likeCount = freezed,Object? avatar = freezed,Object? isMe = null,Object? isFollowing = null,Object? isFollowedBy = null,Object? isBlocked = null,Object? isAuthorHidden = null,}) {
  return _then(PersonProfileDto(
accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,profileVisibility: freezed == profileVisibility ? _self.profileVisibility : profileVisibility // ignore: cast_nullable_to_non_nullable
as String?,followerCount: freezed == followerCount ? _self.followerCount : followerCount // ignore: cast_nullable_to_non_nullable
as int?,followingCount: freezed == followingCount ? _self.followingCount : followingCount // ignore: cast_nullable_to_non_nullable
as int?,likeCount: freezed == likeCount ? _self.likeCount : likeCount // ignore: cast_nullable_to_non_nullable
as int?,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as MediaRefDto?,isMe: null == isMe ? _self.isMe : isMe // ignore: cast_nullable_to_non_nullable
as bool,isFollowing: null == isFollowing ? _self.isFollowing : isFollowing // ignore: cast_nullable_to_non_nullable
as bool,isFollowedBy: null == isFollowedBy ? _self.isFollowedBy : isFollowedBy // ignore: cast_nullable_to_non_nullable
as bool,isBlocked: null == isBlocked ? _self.isBlocked : isBlocked // ignore: cast_nullable_to_non_nullable
as bool,isAuthorHidden: null == isAuthorHidden ? _self.isAuthorHidden : isAuthorHidden // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of PersonProfileDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaRefDtoCopyWith<$Res>? get avatar {
    if (_self.avatar == null) {
    return null;
  }

  return $MediaRefDtoCopyWith<$Res>(_self.avatar!, (value) {
    return _then(_self.copyWith(avatar: value));
  });
}
}


/// Adds pattern-matching-related methods to [PersonProfileDto].
extension PersonProfileDtoPatterns on PersonProfileDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PersonProfileDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PersonProfileDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PersonProfileDto value)  $default,){
final _that = this;
switch (_that) {
case _PersonProfileDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PersonProfileDto value)?  $default,){
final _that = this;
switch (_that) {
case _PersonProfileDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String accountId,  String? displayName,  String? username,  String? bio,  String? profileVisibility,  int? followerCount,  int? followingCount,  int? likeCount,  MediaRefDto? avatar,  bool isMe,  bool isFollowing,  bool isFollowedBy,  bool isBlocked,  bool isAuthorHidden)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PersonProfileDto() when $default != null:
return $default(_that.accountId,_that.displayName,_that.username,_that.bio,_that.profileVisibility,_that.followerCount,_that.followingCount,_that.likeCount,_that.avatar,_that.isMe,_that.isFollowing,_that.isFollowedBy,_that.isBlocked,_that.isAuthorHidden);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String accountId,  String? displayName,  String? username,  String? bio,  String? profileVisibility,  int? followerCount,  int? followingCount,  int? likeCount,  MediaRefDto? avatar,  bool isMe,  bool isFollowing,  bool isFollowedBy,  bool isBlocked,  bool isAuthorHidden)  $default,) {final _that = this;
switch (_that) {
case _PersonProfileDto():
return $default(_that.accountId,_that.displayName,_that.username,_that.bio,_that.profileVisibility,_that.followerCount,_that.followingCount,_that.likeCount,_that.avatar,_that.isMe,_that.isFollowing,_that.isFollowedBy,_that.isBlocked,_that.isAuthorHidden);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String accountId,  String? displayName,  String? username,  String? bio,  String? profileVisibility,  int? followerCount,  int? followingCount,  int? likeCount,  MediaRefDto? avatar,  bool isMe,  bool isFollowing,  bool isFollowedBy,  bool isBlocked,  bool isAuthorHidden)?  $default,) {final _that = this;
switch (_that) {
case _PersonProfileDto() when $default != null:
return $default(_that.accountId,_that.displayName,_that.username,_that.bio,_that.profileVisibility,_that.followerCount,_that.followingCount,_that.likeCount,_that.avatar,_that.isMe,_that.isFollowing,_that.isFollowedBy,_that.isBlocked,_that.isAuthorHidden);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PersonProfileDto implements PersonProfileDto {
  const _PersonProfileDto({required this.accountId, this.displayName, this.username, this.bio, this.profileVisibility, this.followerCount, this.followingCount, this.likeCount, this.avatar, this.isMe = false, this.isFollowing = false, this.isFollowedBy = false, this.isBlocked = false, this.isAuthorHidden = false});
  factory _PersonProfileDto.fromJson(Map<String, dynamic> json) => _$PersonProfileDtoFromJson(json);

@override final  String accountId;
@override final  String? displayName;
@override final  String? username;
@override final  String? bio;
@override final  String? profileVisibility;
@override final  int? followerCount;
@override final  int? followingCount;
@override final  int? likeCount;
@override final  MediaRefDto? avatar;
@override@JsonKey() final  bool isMe;
@override@JsonKey() final  bool isFollowing;
@override@JsonKey() final  bool isFollowedBy;
@override@JsonKey() final  bool isBlocked;
@override@JsonKey() final  bool isAuthorHidden;

/// Create a copy of PersonProfileDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PersonProfileDtoCopyWith<_PersonProfileDto> get copyWith => __$PersonProfileDtoCopyWithImpl<_PersonProfileDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PersonProfileDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PersonProfileDto&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.username, username) || other.username == username)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.profileVisibility, profileVisibility) || other.profileVisibility == profileVisibility)&&(identical(other.followerCount, followerCount) || other.followerCount == followerCount)&&(identical(other.followingCount, followingCount) || other.followingCount == followingCount)&&(identical(other.likeCount, likeCount) || other.likeCount == likeCount)&&(identical(other.avatar, avatar) || other.avatar == avatar)&&(identical(other.isMe, isMe) || other.isMe == isMe)&&(identical(other.isFollowing, isFollowing) || other.isFollowing == isFollowing)&&(identical(other.isFollowedBy, isFollowedBy) || other.isFollowedBy == isFollowedBy)&&(identical(other.isBlocked, isBlocked) || other.isBlocked == isBlocked)&&(identical(other.isAuthorHidden, isAuthorHidden) || other.isAuthorHidden == isAuthorHidden));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accountId,displayName,username,bio,profileVisibility,followerCount,followingCount,likeCount,avatar,isMe,isFollowing,isFollowedBy,isBlocked,isAuthorHidden);
}

@override
String toString() {
    return 'PersonProfileDto(accountId: $accountId, displayName: $displayName, username: $username, bio: $bio, profileVisibility: $profileVisibility, followerCount: $followerCount, followingCount: $followingCount, likeCount: $likeCount, avatar: $avatar, isMe: $isMe, isFollowing: $isFollowing, isFollowedBy: $isFollowedBy, isBlocked: $isBlocked, isAuthorHidden: $isAuthorHidden)';
}


}

/// @nodoc
abstract mixin class _$PersonProfileDtoCopyWith<$Res> implements $PersonProfileDtoCopyWith<$Res> {
  factory _$PersonProfileDtoCopyWith(_PersonProfileDto value, $Res Function(_PersonProfileDto) _then) = __$PersonProfileDtoCopyWithImpl;
@override @useResult
$Res call({
 String accountId, String? displayName, String? username, String? bio, String? profileVisibility, int? followerCount, int? followingCount, int? likeCount, MediaRefDto? avatar, bool isMe, bool isFollowing, bool isFollowedBy, bool isBlocked, bool isAuthorHidden
});


@override $MediaRefDtoCopyWith<$Res>? get avatar;

}
/// @nodoc
class __$PersonProfileDtoCopyWithImpl<$Res>
    implements _$PersonProfileDtoCopyWith<$Res> {
  __$PersonProfileDtoCopyWithImpl(this._self, this._then);

  final _PersonProfileDto _self;
  final $Res Function(_PersonProfileDto) _then;

/// Create a copy of PersonProfileDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accountId = null,Object? displayName = freezed,Object? username = freezed,Object? bio = freezed,Object? profileVisibility = freezed,Object? followerCount = freezed,Object? followingCount = freezed,Object? likeCount = freezed,Object? avatar = freezed,Object? isMe = null,Object? isFollowing = null,Object? isFollowedBy = null,Object? isBlocked = null,Object? isAuthorHidden = null,}) {
  return _then(_PersonProfileDto(
accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,profileVisibility: freezed == profileVisibility ? _self.profileVisibility : profileVisibility // ignore: cast_nullable_to_non_nullable
as String?,followerCount: freezed == followerCount ? _self.followerCount : followerCount // ignore: cast_nullable_to_non_nullable
as int?,followingCount: freezed == followingCount ? _self.followingCount : followingCount // ignore: cast_nullable_to_non_nullable
as int?,likeCount: freezed == likeCount ? _self.likeCount : likeCount // ignore: cast_nullable_to_non_nullable
as int?,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as MediaRefDto?,isMe: null == isMe ? _self.isMe : isMe // ignore: cast_nullable_to_non_nullable
as bool,isFollowing: null == isFollowing ? _self.isFollowing : isFollowing // ignore: cast_nullable_to_non_nullable
as bool,isFollowedBy: null == isFollowedBy ? _self.isFollowedBy : isFollowedBy // ignore: cast_nullable_to_non_nullable
as bool,isBlocked: null == isBlocked ? _self.isBlocked : isBlocked // ignore: cast_nullable_to_non_nullable
as bool,isAuthorHidden: null == isAuthorHidden ? _self.isAuthorHidden : isAuthorHidden // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of PersonProfileDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaRefDtoCopyWith<$Res>? get avatar {
    if (_self.avatar == null) {
    return null;
  }

  return $MediaRefDtoCopyWith<$Res>(_self.avatar!, (value) {
    return _then(_self.copyWith(avatar: value));
  });
}
}

// dart format on
