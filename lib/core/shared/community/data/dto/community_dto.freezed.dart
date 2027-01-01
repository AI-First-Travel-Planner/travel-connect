// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'community_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MediaRefDto {

 String? get mediaId; String? get url; String? get thumbUrl;
/// Create a copy of MediaRefDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaRefDtoCopyWith<MediaRefDto> get copyWith => _$MediaRefDtoCopyWithImpl<MediaRefDto>(this as MediaRefDto, _$identity);

  /// Serializes this MediaRefDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MediaRefDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaRefDto&&(identical(other.mediaId, _this.mediaId) || other.mediaId == _this.mediaId)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.thumbUrl, _this.thumbUrl) || other.thumbUrl == _this.thumbUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MediaRefDto;
  return Object.hash(runtimeType,_this.mediaId,_this.url,_this.thumbUrl);
}



}

/// @nodoc
abstract mixin class $MediaRefDtoCopyWith<$Res>  {
  factory $MediaRefDtoCopyWith(MediaRefDto value, $Res Function(MediaRefDto) _then) = _$MediaRefDtoCopyWithImpl;
@useResult
$Res call({
 String? mediaId, String? url, String? thumbUrl
});




}
/// @nodoc
class _$MediaRefDtoCopyWithImpl<$Res>
    implements $MediaRefDtoCopyWith<$Res> {
  _$MediaRefDtoCopyWithImpl(this._self, this._then);

  final MediaRefDto _self;
  final $Res Function(MediaRefDto) _then;

/// Create a copy of MediaRefDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mediaId = freezed,Object? url = freezed,Object? thumbUrl = freezed,}) {
  return _then(MediaRefDto(
mediaId: freezed == mediaId ? _self.mediaId : mediaId // ignore: cast_nullable_to_non_nullable
as String?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MediaRefDto].
extension MediaRefDtoPatterns on MediaRefDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MediaRefDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MediaRefDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MediaRefDto value)  $default,){
final _that = this;
switch (_that) {
case _MediaRefDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MediaRefDto value)?  $default,){
final _that = this;
switch (_that) {
case _MediaRefDto() when $default != null:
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
case _MediaRefDto() when $default != null:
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
case _MediaRefDto():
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
case _MediaRefDto() when $default != null:
return $default(_that.mediaId,_that.url,_that.thumbUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MediaRefDto implements MediaRefDto {
  const _MediaRefDto({this.mediaId, this.url, this.thumbUrl});
  factory _MediaRefDto.fromJson(Map<String, dynamic> json) => _$MediaRefDtoFromJson(json);

@override final  String? mediaId;
@override final  String? url;
@override final  String? thumbUrl;

/// Create a copy of MediaRefDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MediaRefDtoCopyWith<_MediaRefDto> get copyWith => __$MediaRefDtoCopyWithImpl<_MediaRefDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MediaRefDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MediaRefDto&&(identical(other.mediaId, mediaId) || other.mediaId == mediaId)&&(identical(other.url, url) || other.url == url)&&(identical(other.thumbUrl, thumbUrl) || other.thumbUrl == thumbUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mediaId,url,thumbUrl);
}



}

/// @nodoc
abstract mixin class _$MediaRefDtoCopyWith<$Res> implements $MediaRefDtoCopyWith<$Res> {
  factory _$MediaRefDtoCopyWith(_MediaRefDto value, $Res Function(_MediaRefDto) _then) = __$MediaRefDtoCopyWithImpl;
@override @useResult
$Res call({
 String? mediaId, String? url, String? thumbUrl
});




}
/// @nodoc
class __$MediaRefDtoCopyWithImpl<$Res>
    implements _$MediaRefDtoCopyWith<$Res> {
  __$MediaRefDtoCopyWithImpl(this._self, this._then);

  final _MediaRefDto _self;
  final $Res Function(_MediaRefDto) _then;

/// Create a copy of MediaRefDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mediaId = freezed,Object? url = freezed,Object? thumbUrl = freezed,}) {
  return _then(_MediaRefDto(
mediaId: freezed == mediaId ? _self.mediaId : mediaId // ignore: cast_nullable_to_non_nullable
as String?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ProfileSummaryDto {

 String get accountId; String? get displayName; String? get username; MediaRefDto? get avatar; bool get isFollowing;
/// Create a copy of ProfileSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileSummaryDtoCopyWith<ProfileSummaryDto> get copyWith => _$ProfileSummaryDtoCopyWithImpl<ProfileSummaryDto>(this as ProfileSummaryDto, _$identity);

  /// Serializes this ProfileSummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProfileSummaryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileSummaryDto&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar)&&(identical(other.isFollowing, _this.isFollowing) || other.isFollowing == _this.isFollowing));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProfileSummaryDto;
  return Object.hash(runtimeType,_this.accountId,_this.displayName,_this.username,_this.avatar,_this.isFollowing);
}

@override
String toString() {
  final _this = this as ProfileSummaryDto;
  return 'ProfileSummaryDto(accountId: ${_this.accountId}, displayName: ${_this.displayName}, username: ${_this.username}, avatar: ${_this.avatar}, isFollowing: ${_this.isFollowing})';
}


}

/// @nodoc
abstract mixin class $ProfileSummaryDtoCopyWith<$Res>  {
  factory $ProfileSummaryDtoCopyWith(ProfileSummaryDto value, $Res Function(ProfileSummaryDto) _then) = _$ProfileSummaryDtoCopyWithImpl;
@useResult
$Res call({
 String accountId, String? displayName, String? username, MediaRefDto? avatar, bool isFollowing
});


$MediaRefDtoCopyWith<$Res>? get avatar;

}
/// @nodoc
class _$ProfileSummaryDtoCopyWithImpl<$Res>
    implements $ProfileSummaryDtoCopyWith<$Res> {
  _$ProfileSummaryDtoCopyWithImpl(this._self, this._then);

  final ProfileSummaryDto _self;
  final $Res Function(ProfileSummaryDto) _then;

/// Create a copy of ProfileSummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accountId = null,Object? displayName = freezed,Object? username = freezed,Object? avatar = freezed,Object? isFollowing = null,}) {
  return _then(ProfileSummaryDto(
accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as MediaRefDto?,isFollowing: null == isFollowing ? _self.isFollowing : isFollowing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ProfileSummaryDto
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


/// Adds pattern-matching-related methods to [ProfileSummaryDto].
extension ProfileSummaryDtoPatterns on ProfileSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _ProfileSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String accountId,  String? displayName,  String? username,  MediaRefDto? avatar,  bool isFollowing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileSummaryDto() when $default != null:
return $default(_that.accountId,_that.displayName,_that.username,_that.avatar,_that.isFollowing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String accountId,  String? displayName,  String? username,  MediaRefDto? avatar,  bool isFollowing)  $default,) {final _that = this;
switch (_that) {
case _ProfileSummaryDto():
return $default(_that.accountId,_that.displayName,_that.username,_that.avatar,_that.isFollowing);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String accountId,  String? displayName,  String? username,  MediaRefDto? avatar,  bool isFollowing)?  $default,) {final _that = this;
switch (_that) {
case _ProfileSummaryDto() when $default != null:
return $default(_that.accountId,_that.displayName,_that.username,_that.avatar,_that.isFollowing);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProfileSummaryDto implements ProfileSummaryDto {
  const _ProfileSummaryDto({required this.accountId, this.displayName, this.username, this.avatar, this.isFollowing = false});
  factory _ProfileSummaryDto.fromJson(Map<String, dynamic> json) => _$ProfileSummaryDtoFromJson(json);

@override final  String accountId;
@override final  String? displayName;
@override final  String? username;
@override final  MediaRefDto? avatar;
@override@JsonKey() final  bool isFollowing;

/// Create a copy of ProfileSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileSummaryDtoCopyWith<_ProfileSummaryDto> get copyWith => __$ProfileSummaryDtoCopyWithImpl<_ProfileSummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProfileSummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileSummaryDto&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.username, username) || other.username == username)&&(identical(other.avatar, avatar) || other.avatar == avatar)&&(identical(other.isFollowing, isFollowing) || other.isFollowing == isFollowing));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accountId,displayName,username,avatar,isFollowing);
}

@override
String toString() {
    return 'ProfileSummaryDto(accountId: $accountId, displayName: $displayName, username: $username, avatar: $avatar, isFollowing: $isFollowing)';
}


}

/// @nodoc
abstract mixin class _$ProfileSummaryDtoCopyWith<$Res> implements $ProfileSummaryDtoCopyWith<$Res> {
  factory _$ProfileSummaryDtoCopyWith(_ProfileSummaryDto value, $Res Function(_ProfileSummaryDto) _then) = __$ProfileSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 String accountId, String? displayName, String? username, MediaRefDto? avatar, bool isFollowing
});


@override $MediaRefDtoCopyWith<$Res>? get avatar;

}
/// @nodoc
class __$ProfileSummaryDtoCopyWithImpl<$Res>
    implements _$ProfileSummaryDtoCopyWith<$Res> {
  __$ProfileSummaryDtoCopyWithImpl(this._self, this._then);

  final _ProfileSummaryDto _self;
  final $Res Function(_ProfileSummaryDto) _then;

/// Create a copy of ProfileSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accountId = null,Object? displayName = freezed,Object? username = freezed,Object? avatar = freezed,Object? isFollowing = null,}) {
  return _then(_ProfileSummaryDto(
accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as MediaRefDto?,isFollowing: null == isFollowing ? _self.isFollowing : isFollowing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ProfileSummaryDto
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


/// @nodoc
mixin _$DestinationDto {

 String get id; String get name;
/// Create a copy of DestinationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DestinationDtoCopyWith<DestinationDto> get copyWith => _$DestinationDtoCopyWithImpl<DestinationDto>(this as DestinationDto, _$identity);

  /// Serializes this DestinationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DestinationDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DestinationDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DestinationDto;
  return Object.hash(runtimeType,_this.id,_this.name);
}

@override
String toString() {
  final _this = this as DestinationDto;
  return 'DestinationDto(id: ${_this.id}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $DestinationDtoCopyWith<$Res>  {
  factory $DestinationDtoCopyWith(DestinationDto value, $Res Function(DestinationDto) _then) = _$DestinationDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class _$DestinationDtoCopyWithImpl<$Res>
    implements $DestinationDtoCopyWith<$Res> {
  _$DestinationDtoCopyWithImpl(this._self, this._then);

  final DestinationDto _self;
  final $Res Function(DestinationDto) _then;

/// Create a copy of DestinationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,}) {
  return _then(DestinationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DestinationDto].
extension DestinationDtoPatterns on DestinationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DestinationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DestinationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DestinationDto value)  $default,){
final _that = this;
switch (_that) {
case _DestinationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DestinationDto value)?  $default,){
final _that = this;
switch (_that) {
case _DestinationDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DestinationDto() when $default != null:
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name)  $default,) {final _that = this;
switch (_that) {
case _DestinationDto():
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name)?  $default,) {final _that = this;
switch (_that) {
case _DestinationDto() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DestinationDto implements DestinationDto {
  const _DestinationDto({required this.id, required this.name});
  factory _DestinationDto.fromJson(Map<String, dynamic> json) => _$DestinationDtoFromJson(json);

@override final  String id;
@override final  String name;

/// Create a copy of DestinationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DestinationDtoCopyWith<_DestinationDto> get copyWith => __$DestinationDtoCopyWithImpl<_DestinationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DestinationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DestinationDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name);
}

@override
String toString() {
    return 'DestinationDto(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$DestinationDtoCopyWith<$Res> implements $DestinationDtoCopyWith<$Res> {
  factory _$DestinationDtoCopyWith(_DestinationDto value, $Res Function(_DestinationDto) _then) = __$DestinationDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class __$DestinationDtoCopyWithImpl<$Res>
    implements _$DestinationDtoCopyWith<$Res> {
  __$DestinationDtoCopyWithImpl(this._self, this._then);

  final _DestinationDto _self;
  final $Res Function(_DestinationDto) _then;

/// Create a copy of DestinationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,}) {
  return _then(_DestinationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CostDto {

 int? get totalVnd; bool get isIncomplete;
/// Create a copy of CostDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CostDtoCopyWith<CostDto> get copyWith => _$CostDtoCopyWithImpl<CostDto>(this as CostDto, _$identity);

  /// Serializes this CostDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CostDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CostDto&&(identical(other.totalVnd, _this.totalVnd) || other.totalVnd == _this.totalVnd)&&(identical(other.isIncomplete, _this.isIncomplete) || other.isIncomplete == _this.isIncomplete));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CostDto;
  return Object.hash(runtimeType,_this.totalVnd,_this.isIncomplete);
}

@override
String toString() {
  final _this = this as CostDto;
  return 'CostDto(totalVnd: ${_this.totalVnd}, isIncomplete: ${_this.isIncomplete})';
}


}

/// @nodoc
abstract mixin class $CostDtoCopyWith<$Res>  {
  factory $CostDtoCopyWith(CostDto value, $Res Function(CostDto) _then) = _$CostDtoCopyWithImpl;
@useResult
$Res call({
 int? totalVnd, bool isIncomplete
});




}
/// @nodoc
class _$CostDtoCopyWithImpl<$Res>
    implements $CostDtoCopyWith<$Res> {
  _$CostDtoCopyWithImpl(this._self, this._then);

  final CostDto _self;
  final $Res Function(CostDto) _then;

/// Create a copy of CostDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalVnd = freezed,Object? isIncomplete = null,}) {
  return _then(CostDto(
totalVnd: freezed == totalVnd ? _self.totalVnd : totalVnd // ignore: cast_nullable_to_non_nullable
as int?,isIncomplete: null == isIncomplete ? _self.isIncomplete : isIncomplete // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CostDto].
extension CostDtoPatterns on CostDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CostDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CostDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CostDto value)  $default,){
final _that = this;
switch (_that) {
case _CostDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CostDto value)?  $default,){
final _that = this;
switch (_that) {
case _CostDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? totalVnd,  bool isIncomplete)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CostDto() when $default != null:
return $default(_that.totalVnd,_that.isIncomplete);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? totalVnd,  bool isIncomplete)  $default,) {final _that = this;
switch (_that) {
case _CostDto():
return $default(_that.totalVnd,_that.isIncomplete);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? totalVnd,  bool isIncomplete)?  $default,) {final _that = this;
switch (_that) {
case _CostDto() when $default != null:
return $default(_that.totalVnd,_that.isIncomplete);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CostDto implements CostDto {
  const _CostDto({this.totalVnd, this.isIncomplete = false});
  factory _CostDto.fromJson(Map<String, dynamic> json) => _$CostDtoFromJson(json);

@override final  int? totalVnd;
@override@JsonKey() final  bool isIncomplete;

/// Create a copy of CostDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CostDtoCopyWith<_CostDto> get copyWith => __$CostDtoCopyWithImpl<_CostDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CostDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CostDto&&(identical(other.totalVnd, totalVnd) || other.totalVnd == totalVnd)&&(identical(other.isIncomplete, isIncomplete) || other.isIncomplete == isIncomplete));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,totalVnd,isIncomplete);
}

@override
String toString() {
    return 'CostDto(totalVnd: $totalVnd, isIncomplete: $isIncomplete)';
}


}

/// @nodoc
abstract mixin class _$CostDtoCopyWith<$Res> implements $CostDtoCopyWith<$Res> {
  factory _$CostDtoCopyWith(_CostDto value, $Res Function(_CostDto) _then) = __$CostDtoCopyWithImpl;
@override @useResult
$Res call({
 int? totalVnd, bool isIncomplete
});




}
/// @nodoc
class __$CostDtoCopyWithImpl<$Res>
    implements _$CostDtoCopyWith<$Res> {
  __$CostDtoCopyWithImpl(this._self, this._then);

  final _CostDto _self;
  final $Res Function(_CostDto) _then;

/// Create a copy of CostDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalVnd = freezed,Object? isIncomplete = null,}) {
  return _then(_CostDto(
totalVnd: freezed == totalVnd ? _self.totalVnd : totalVnd // ignore: cast_nullable_to_non_nullable
as int?,isIncomplete: null == isIncomplete ? _self.isIncomplete : isIncomplete // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$StopCountDto {

 String get type; int get count;
/// Create a copy of StopCountDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StopCountDtoCopyWith<StopCountDto> get copyWith => _$StopCountDtoCopyWithImpl<StopCountDto>(this as StopCountDto, _$identity);

  /// Serializes this StopCountDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StopCountDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StopCountDto&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.count, _this.count) || other.count == _this.count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StopCountDto;
  return Object.hash(runtimeType,_this.type,_this.count);
}

@override
String toString() {
  final _this = this as StopCountDto;
  return 'StopCountDto(type: ${_this.type}, count: ${_this.count})';
}


}

/// @nodoc
abstract mixin class $StopCountDtoCopyWith<$Res>  {
  factory $StopCountDtoCopyWith(StopCountDto value, $Res Function(StopCountDto) _then) = _$StopCountDtoCopyWithImpl;
@useResult
$Res call({
 String type, int count
});




}
/// @nodoc
class _$StopCountDtoCopyWithImpl<$Res>
    implements $StopCountDtoCopyWith<$Res> {
  _$StopCountDtoCopyWithImpl(this._self, this._then);

  final StopCountDto _self;
  final $Res Function(StopCountDto) _then;

/// Create a copy of StopCountDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? count = null,}) {
  return _then(StopCountDto(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [StopCountDto].
extension StopCountDtoPatterns on StopCountDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StopCountDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StopCountDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StopCountDto value)  $default,){
final _that = this;
switch (_that) {
case _StopCountDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StopCountDto value)?  $default,){
final _that = this;
switch (_that) {
case _StopCountDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String type,  int count)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StopCountDto() when $default != null:
return $default(_that.type,_that.count);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String type,  int count)  $default,) {final _that = this;
switch (_that) {
case _StopCountDto():
return $default(_that.type,_that.count);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String type,  int count)?  $default,) {final _that = this;
switch (_that) {
case _StopCountDto() when $default != null:
return $default(_that.type,_that.count);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StopCountDto implements StopCountDto {
  const _StopCountDto({required this.type, required this.count});
  factory _StopCountDto.fromJson(Map<String, dynamic> json) => _$StopCountDtoFromJson(json);

@override final  String type;
@override final  int count;

/// Create a copy of StopCountDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StopCountDtoCopyWith<_StopCountDto> get copyWith => __$StopCountDtoCopyWithImpl<_StopCountDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StopCountDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StopCountDto&&(identical(other.type, type) || other.type == type)&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,count);
}

@override
String toString() {
    return 'StopCountDto(type: $type, count: $count)';
}


}

/// @nodoc
abstract mixin class _$StopCountDtoCopyWith<$Res> implements $StopCountDtoCopyWith<$Res> {
  factory _$StopCountDtoCopyWith(_StopCountDto value, $Res Function(_StopCountDto) _then) = __$StopCountDtoCopyWithImpl;
@override @useResult
$Res call({
 String type, int count
});




}
/// @nodoc
class __$StopCountDtoCopyWithImpl<$Res>
    implements _$StopCountDtoCopyWith<$Res> {
  __$StopCountDtoCopyWithImpl(this._self, this._then);

  final _StopCountDto _self;
  final $Res Function(_StopCountDto) _then;

/// Create a copy of StopCountDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? count = null,}) {
  return _then(_StopCountDto(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$SharedTripSummaryDto {

 String get id; ProfileSummaryDto get author; bool get isMine; String? get caption; List<DestinationDto> get destinations; int get dayCount; int get activityCount; int? get travelerCount; String? get startDate; String? get endDate; CostDto? get costEstimate; List<StopCountDto> get stopCountsByType; int get likeCount; int get commentCount; bool get isLiked; bool get isSaved; String? get copiedTripId; DateTime? get publishedAt; DateTime get updatedAt;
/// Create a copy of SharedTripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharedTripSummaryDtoCopyWith<SharedTripSummaryDto> get copyWith => _$SharedTripSummaryDtoCopyWithImpl<SharedTripSummaryDto>(this as SharedTripSummaryDto, _$identity);

  /// Serializes this SharedTripSummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SharedTripSummaryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharedTripSummaryDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.author, _this.author) || other.author == _this.author)&&(identical(other.isMine, _this.isMine) || other.isMine == _this.isMine)&&(identical(other.caption, _this.caption) || other.caption == _this.caption)&&const DeepCollectionEquality().equals(other.destinations, _this.destinations)&&(identical(other.dayCount, _this.dayCount) || other.dayCount == _this.dayCount)&&(identical(other.activityCount, _this.activityCount) || other.activityCount == _this.activityCount)&&(identical(other.travelerCount, _this.travelerCount) || other.travelerCount == _this.travelerCount)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.costEstimate, _this.costEstimate) || other.costEstimate == _this.costEstimate)&&const DeepCollectionEquality().equals(other.stopCountsByType, _this.stopCountsByType)&&(identical(other.likeCount, _this.likeCount) || other.likeCount == _this.likeCount)&&(identical(other.commentCount, _this.commentCount) || other.commentCount == _this.commentCount)&&(identical(other.isLiked, _this.isLiked) || other.isLiked == _this.isLiked)&&(identical(other.isSaved, _this.isSaved) || other.isSaved == _this.isSaved)&&(identical(other.copiedTripId, _this.copiedTripId) || other.copiedTripId == _this.copiedTripId)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SharedTripSummaryDto;
  return Object.hashAll([runtimeType,_this.id,_this.author,_this.isMine,_this.caption,const DeepCollectionEquality().hash(_this.destinations),_this.dayCount,_this.activityCount,_this.travelerCount,_this.startDate,_this.endDate,_this.costEstimate,const DeepCollectionEquality().hash(_this.stopCountsByType),_this.likeCount,_this.commentCount,_this.isLiked,_this.isSaved,_this.copiedTripId,_this.publishedAt,_this.updatedAt]);
}

@override
String toString() {
  final _this = this as SharedTripSummaryDto;
  return 'SharedTripSummaryDto(id: ${_this.id}, author: ${_this.author}, isMine: ${_this.isMine}, caption: ${_this.caption}, destinations: ${_this.destinations}, dayCount: ${_this.dayCount}, activityCount: ${_this.activityCount}, travelerCount: ${_this.travelerCount}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, costEstimate: ${_this.costEstimate}, stopCountsByType: ${_this.stopCountsByType}, likeCount: ${_this.likeCount}, commentCount: ${_this.commentCount}, isLiked: ${_this.isLiked}, isSaved: ${_this.isSaved}, copiedTripId: ${_this.copiedTripId}, publishedAt: ${_this.publishedAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $SharedTripSummaryDtoCopyWith<$Res>  {
  factory $SharedTripSummaryDtoCopyWith(SharedTripSummaryDto value, $Res Function(SharedTripSummaryDto) _then) = _$SharedTripSummaryDtoCopyWithImpl;
@useResult
$Res call({
 String id, ProfileSummaryDto author, bool isMine, String? caption, List<DestinationDto> destinations, int dayCount, int activityCount, int? travelerCount, String? startDate, String? endDate, CostDto? costEstimate, List<StopCountDto> stopCountsByType, int likeCount, int commentCount, bool isLiked, bool isSaved, String? copiedTripId, DateTime? publishedAt, DateTime updatedAt
});


$ProfileSummaryDtoCopyWith<$Res> get author;$CostDtoCopyWith<$Res>? get costEstimate;

}
/// @nodoc
class _$SharedTripSummaryDtoCopyWithImpl<$Res>
    implements $SharedTripSummaryDtoCopyWith<$Res> {
  _$SharedTripSummaryDtoCopyWithImpl(this._self, this._then);

  final SharedTripSummaryDto _self;
  final $Res Function(SharedTripSummaryDto) _then;

/// Create a copy of SharedTripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? author = null,Object? isMine = null,Object? caption = freezed,Object? destinations = null,Object? dayCount = null,Object? activityCount = null,Object? travelerCount = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? costEstimate = freezed,Object? stopCountsByType = null,Object? likeCount = null,Object? commentCount = null,Object? isLiked = null,Object? isSaved = null,Object? copiedTripId = freezed,Object? publishedAt = freezed,Object? updatedAt = null,}) {
  return _then(SharedTripSummaryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as ProfileSummaryDto,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,caption: freezed == caption ? _self.caption : caption // ignore: cast_nullable_to_non_nullable
as String?,destinations: null == destinations ? _self.destinations : destinations // ignore: cast_nullable_to_non_nullable
as List<DestinationDto>,dayCount: null == dayCount ? _self.dayCount : dayCount // ignore: cast_nullable_to_non_nullable
as int,activityCount: null == activityCount ? _self.activityCount : activityCount // ignore: cast_nullable_to_non_nullable
as int,travelerCount: freezed == travelerCount ? _self.travelerCount : travelerCount // ignore: cast_nullable_to_non_nullable
as int?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String?,costEstimate: freezed == costEstimate ? _self.costEstimate : costEstimate // ignore: cast_nullable_to_non_nullable
as CostDto?,stopCountsByType: null == stopCountsByType ? _self.stopCountsByType : stopCountsByType // ignore: cast_nullable_to_non_nullable
as List<StopCountDto>,likeCount: null == likeCount ? _self.likeCount : likeCount // ignore: cast_nullable_to_non_nullable
as int,commentCount: null == commentCount ? _self.commentCount : commentCount // ignore: cast_nullable_to_non_nullable
as int,isLiked: null == isLiked ? _self.isLiked : isLiked // ignore: cast_nullable_to_non_nullable
as bool,isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,copiedTripId: freezed == copiedTripId ? _self.copiedTripId : copiedTripId // ignore: cast_nullable_to_non_nullable
as String?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of SharedTripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSummaryDtoCopyWith<$Res> get author {
  
  return $ProfileSummaryDtoCopyWith<$Res>(_self.author, (value) {
    return _then(_self.copyWith(author: value));
  });
}/// Create a copy of SharedTripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CostDtoCopyWith<$Res>? get costEstimate {
    if (_self.costEstimate == null) {
    return null;
  }

  return $CostDtoCopyWith<$Res>(_self.costEstimate!, (value) {
    return _then(_self.copyWith(costEstimate: value));
  });
}
}


/// Adds pattern-matching-related methods to [SharedTripSummaryDto].
extension SharedTripSummaryDtoPatterns on SharedTripSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SharedTripSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SharedTripSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SharedTripSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _SharedTripSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SharedTripSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _SharedTripSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ProfileSummaryDto author,  bool isMine,  String? caption,  List<DestinationDto> destinations,  int dayCount,  int activityCount,  int? travelerCount,  String? startDate,  String? endDate,  CostDto? costEstimate,  List<StopCountDto> stopCountsByType,  int likeCount,  int commentCount,  bool isLiked,  bool isSaved,  String? copiedTripId,  DateTime? publishedAt,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SharedTripSummaryDto() when $default != null:
return $default(_that.id,_that.author,_that.isMine,_that.caption,_that.destinations,_that.dayCount,_that.activityCount,_that.travelerCount,_that.startDate,_that.endDate,_that.costEstimate,_that.stopCountsByType,_that.likeCount,_that.commentCount,_that.isLiked,_that.isSaved,_that.copiedTripId,_that.publishedAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ProfileSummaryDto author,  bool isMine,  String? caption,  List<DestinationDto> destinations,  int dayCount,  int activityCount,  int? travelerCount,  String? startDate,  String? endDate,  CostDto? costEstimate,  List<StopCountDto> stopCountsByType,  int likeCount,  int commentCount,  bool isLiked,  bool isSaved,  String? copiedTripId,  DateTime? publishedAt,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _SharedTripSummaryDto():
return $default(_that.id,_that.author,_that.isMine,_that.caption,_that.destinations,_that.dayCount,_that.activityCount,_that.travelerCount,_that.startDate,_that.endDate,_that.costEstimate,_that.stopCountsByType,_that.likeCount,_that.commentCount,_that.isLiked,_that.isSaved,_that.copiedTripId,_that.publishedAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ProfileSummaryDto author,  bool isMine,  String? caption,  List<DestinationDto> destinations,  int dayCount,  int activityCount,  int? travelerCount,  String? startDate,  String? endDate,  CostDto? costEstimate,  List<StopCountDto> stopCountsByType,  int likeCount,  int commentCount,  bool isLiked,  bool isSaved,  String? copiedTripId,  DateTime? publishedAt,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _SharedTripSummaryDto() when $default != null:
return $default(_that.id,_that.author,_that.isMine,_that.caption,_that.destinations,_that.dayCount,_that.activityCount,_that.travelerCount,_that.startDate,_that.endDate,_that.costEstimate,_that.stopCountsByType,_that.likeCount,_that.commentCount,_that.isLiked,_that.isSaved,_that.copiedTripId,_that.publishedAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SharedTripSummaryDto implements SharedTripSummaryDto {
  const _SharedTripSummaryDto({required this.id, required this.author, this.isMine = false, this.caption,  List<DestinationDto> destinations = const <DestinationDto>[], required this.dayCount, required this.activityCount, this.travelerCount, this.startDate, this.endDate, this.costEstimate,  List<StopCountDto> stopCountsByType = const <StopCountDto>[], this.likeCount = 0, this.commentCount = 0, this.isLiked = false, this.isSaved = false, this.copiedTripId, this.publishedAt, required this.updatedAt}): _destinations = destinations,_stopCountsByType = stopCountsByType;
  factory _SharedTripSummaryDto.fromJson(Map<String, dynamic> json) => _$SharedTripSummaryDtoFromJson(json);

@override final  String id;
@override final  ProfileSummaryDto author;
@override@JsonKey() final  bool isMine;
@override final  String? caption;
 final  List<DestinationDto> _destinations;
@override@JsonKey() List<DestinationDto> get destinations {
  if (_destinations is EqualUnmodifiableListView) return _destinations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_destinations);
}

@override final  int dayCount;
@override final  int activityCount;
@override final  int? travelerCount;
@override final  String? startDate;
@override final  String? endDate;
@override final  CostDto? costEstimate;
 final  List<StopCountDto> _stopCountsByType;
@override@JsonKey() List<StopCountDto> get stopCountsByType {
  if (_stopCountsByType is EqualUnmodifiableListView) return _stopCountsByType;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stopCountsByType);
}

@override@JsonKey() final  int likeCount;
@override@JsonKey() final  int commentCount;
@override@JsonKey() final  bool isLiked;
@override@JsonKey() final  bool isSaved;
@override final  String? copiedTripId;
@override final  DateTime? publishedAt;
@override final  DateTime updatedAt;

/// Create a copy of SharedTripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SharedTripSummaryDtoCopyWith<_SharedTripSummaryDto> get copyWith => __$SharedTripSummaryDtoCopyWithImpl<_SharedTripSummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SharedTripSummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SharedTripSummaryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.author, author) || other.author == author)&&(identical(other.isMine, isMine) || other.isMine == isMine)&&(identical(other.caption, caption) || other.caption == caption)&&const DeepCollectionEquality().equals(other.destinations, _destinations)&&(identical(other.dayCount, dayCount) || other.dayCount == dayCount)&&(identical(other.activityCount, activityCount) || other.activityCount == activityCount)&&(identical(other.travelerCount, travelerCount) || other.travelerCount == travelerCount)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.costEstimate, costEstimate) || other.costEstimate == costEstimate)&&const DeepCollectionEquality().equals(other.stopCountsByType, _stopCountsByType)&&(identical(other.likeCount, likeCount) || other.likeCount == likeCount)&&(identical(other.commentCount, commentCount) || other.commentCount == commentCount)&&(identical(other.isLiked, isLiked) || other.isLiked == isLiked)&&(identical(other.isSaved, isSaved) || other.isSaved == isSaved)&&(identical(other.copiedTripId, copiedTripId) || other.copiedTripId == copiedTripId)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,author,isMine,caption,const DeepCollectionEquality().hash(_destinations),dayCount,activityCount,travelerCount,startDate,endDate,costEstimate,const DeepCollectionEquality().hash(_stopCountsByType),likeCount,commentCount,isLiked,isSaved,copiedTripId,publishedAt,updatedAt]);
}

@override
String toString() {
    return 'SharedTripSummaryDto(id: $id, author: $author, isMine: $isMine, caption: $caption, destinations: $destinations, dayCount: $dayCount, activityCount: $activityCount, travelerCount: $travelerCount, startDate: $startDate, endDate: $endDate, costEstimate: $costEstimate, stopCountsByType: $stopCountsByType, likeCount: $likeCount, commentCount: $commentCount, isLiked: $isLiked, isSaved: $isSaved, copiedTripId: $copiedTripId, publishedAt: $publishedAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$SharedTripSummaryDtoCopyWith<$Res> implements $SharedTripSummaryDtoCopyWith<$Res> {
  factory _$SharedTripSummaryDtoCopyWith(_SharedTripSummaryDto value, $Res Function(_SharedTripSummaryDto) _then) = __$SharedTripSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, ProfileSummaryDto author, bool isMine, String? caption, List<DestinationDto> destinations, int dayCount, int activityCount, int? travelerCount, String? startDate, String? endDate, CostDto? costEstimate, List<StopCountDto> stopCountsByType, int likeCount, int commentCount, bool isLiked, bool isSaved, String? copiedTripId, DateTime? publishedAt, DateTime updatedAt
});


@override $ProfileSummaryDtoCopyWith<$Res> get author;@override $CostDtoCopyWith<$Res>? get costEstimate;

}
/// @nodoc
class __$SharedTripSummaryDtoCopyWithImpl<$Res>
    implements _$SharedTripSummaryDtoCopyWith<$Res> {
  __$SharedTripSummaryDtoCopyWithImpl(this._self, this._then);

  final _SharedTripSummaryDto _self;
  final $Res Function(_SharedTripSummaryDto) _then;

/// Create a copy of SharedTripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? author = null,Object? isMine = null,Object? caption = freezed,Object? destinations = null,Object? dayCount = null,Object? activityCount = null,Object? travelerCount = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? costEstimate = freezed,Object? stopCountsByType = null,Object? likeCount = null,Object? commentCount = null,Object? isLiked = null,Object? isSaved = null,Object? copiedTripId = freezed,Object? publishedAt = freezed,Object? updatedAt = null,}) {
  return _then(_SharedTripSummaryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as ProfileSummaryDto,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,caption: freezed == caption ? _self.caption : caption // ignore: cast_nullable_to_non_nullable
as String?,destinations: null == destinations ? _self._destinations : destinations // ignore: cast_nullable_to_non_nullable
as List<DestinationDto>,dayCount: null == dayCount ? _self.dayCount : dayCount // ignore: cast_nullable_to_non_nullable
as int,activityCount: null == activityCount ? _self.activityCount : activityCount // ignore: cast_nullable_to_non_nullable
as int,travelerCount: freezed == travelerCount ? _self.travelerCount : travelerCount // ignore: cast_nullable_to_non_nullable
as int?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String?,costEstimate: freezed == costEstimate ? _self.costEstimate : costEstimate // ignore: cast_nullable_to_non_nullable
as CostDto?,stopCountsByType: null == stopCountsByType ? _self._stopCountsByType : stopCountsByType // ignore: cast_nullable_to_non_nullable
as List<StopCountDto>,likeCount: null == likeCount ? _self.likeCount : likeCount // ignore: cast_nullable_to_non_nullable
as int,commentCount: null == commentCount ? _self.commentCount : commentCount // ignore: cast_nullable_to_non_nullable
as int,isLiked: null == isLiked ? _self.isLiked : isLiked // ignore: cast_nullable_to_non_nullable
as bool,isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,copiedTripId: freezed == copiedTripId ? _self.copiedTripId : copiedTripId // ignore: cast_nullable_to_non_nullable
as String?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of SharedTripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSummaryDtoCopyWith<$Res> get author {
  
  return $ProfileSummaryDtoCopyWith<$Res>(_self.author, (value) {
    return _then(_self.copyWith(author: value));
  });
}/// Create a copy of SharedTripSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CostDtoCopyWith<$Res>? get costEstimate {
    if (_self.costEstimate == null) {
    return null;
  }

  return $CostDtoCopyWith<$Res>(_self.costEstimate!, (value) {
    return _then(_self.copyWith(costEstimate: value));
  });
}
}


/// @nodoc
mixin _$CheckInPlaceDto {

 String get placeId; String get name; String get type; String? get address; String? get destinationName;
/// Create a copy of CheckInPlaceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckInPlaceDtoCopyWith<CheckInPlaceDto> get copyWith => _$CheckInPlaceDtoCopyWithImpl<CheckInPlaceDto>(this as CheckInPlaceDto, _$identity);

  /// Serializes this CheckInPlaceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CheckInPlaceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckInPlaceDto&&(identical(other.placeId, _this.placeId) || other.placeId == _this.placeId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.destinationName, _this.destinationName) || other.destinationName == _this.destinationName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CheckInPlaceDto;
  return Object.hash(runtimeType,_this.placeId,_this.name,_this.type,_this.address,_this.destinationName);
}

@override
String toString() {
  final _this = this as CheckInPlaceDto;
  return 'CheckInPlaceDto(placeId: ${_this.placeId}, name: ${_this.name}, type: ${_this.type}, address: ${_this.address}, destinationName: ${_this.destinationName})';
}


}

/// @nodoc
abstract mixin class $CheckInPlaceDtoCopyWith<$Res>  {
  factory $CheckInPlaceDtoCopyWith(CheckInPlaceDto value, $Res Function(CheckInPlaceDto) _then) = _$CheckInPlaceDtoCopyWithImpl;
@useResult
$Res call({
 String placeId, String name, String type, String? address, String? destinationName
});




}
/// @nodoc
class _$CheckInPlaceDtoCopyWithImpl<$Res>
    implements $CheckInPlaceDtoCopyWith<$Res> {
  _$CheckInPlaceDtoCopyWithImpl(this._self, this._then);

  final CheckInPlaceDto _self;
  final $Res Function(CheckInPlaceDto) _then;

/// Create a copy of CheckInPlaceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? placeId = null,Object? name = null,Object? type = null,Object? address = freezed,Object? destinationName = freezed,}) {
  return _then(CheckInPlaceDto(
placeId: null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,destinationName: freezed == destinationName ? _self.destinationName : destinationName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CheckInPlaceDto].
extension CheckInPlaceDtoPatterns on CheckInPlaceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckInPlaceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckInPlaceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckInPlaceDto value)  $default,){
final _that = this;
switch (_that) {
case _CheckInPlaceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckInPlaceDto value)?  $default,){
final _that = this;
switch (_that) {
case _CheckInPlaceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String placeId,  String name,  String type,  String? address,  String? destinationName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckInPlaceDto() when $default != null:
return $default(_that.placeId,_that.name,_that.type,_that.address,_that.destinationName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String placeId,  String name,  String type,  String? address,  String? destinationName)  $default,) {final _that = this;
switch (_that) {
case _CheckInPlaceDto():
return $default(_that.placeId,_that.name,_that.type,_that.address,_that.destinationName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String placeId,  String name,  String type,  String? address,  String? destinationName)?  $default,) {final _that = this;
switch (_that) {
case _CheckInPlaceDto() when $default != null:
return $default(_that.placeId,_that.name,_that.type,_that.address,_that.destinationName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CheckInPlaceDto implements CheckInPlaceDto {
  const _CheckInPlaceDto({required this.placeId, required this.name, required this.type, this.address, this.destinationName});
  factory _CheckInPlaceDto.fromJson(Map<String, dynamic> json) => _$CheckInPlaceDtoFromJson(json);

@override final  String placeId;
@override final  String name;
@override final  String type;
@override final  String? address;
@override final  String? destinationName;

/// Create a copy of CheckInPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckInPlaceDtoCopyWith<_CheckInPlaceDto> get copyWith => __$CheckInPlaceDtoCopyWithImpl<_CheckInPlaceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CheckInPlaceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckInPlaceDto&&(identical(other.placeId, placeId) || other.placeId == placeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.address, address) || other.address == address)&&(identical(other.destinationName, destinationName) || other.destinationName == destinationName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,placeId,name,type,address,destinationName);
}

@override
String toString() {
    return 'CheckInPlaceDto(placeId: $placeId, name: $name, type: $type, address: $address, destinationName: $destinationName)';
}


}

/// @nodoc
abstract mixin class _$CheckInPlaceDtoCopyWith<$Res> implements $CheckInPlaceDtoCopyWith<$Res> {
  factory _$CheckInPlaceDtoCopyWith(_CheckInPlaceDto value, $Res Function(_CheckInPlaceDto) _then) = __$CheckInPlaceDtoCopyWithImpl;
@override @useResult
$Res call({
 String placeId, String name, String type, String? address, String? destinationName
});




}
/// @nodoc
class __$CheckInPlaceDtoCopyWithImpl<$Res>
    implements _$CheckInPlaceDtoCopyWith<$Res> {
  __$CheckInPlaceDtoCopyWithImpl(this._self, this._then);

  final _CheckInPlaceDto _self;
  final $Res Function(_CheckInPlaceDto) _then;

/// Create a copy of CheckInPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? placeId = null,Object? name = null,Object? type = null,Object? address = freezed,Object? destinationName = freezed,}) {
  return _then(_CheckInPlaceDto(
placeId: null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,destinationName: freezed == destinationName ? _self.destinationName : destinationName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$FourRatingsDto {

 int? get food; int? get price; int? get space; int? get service;
/// Create a copy of FourRatingsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FourRatingsDtoCopyWith<FourRatingsDto> get copyWith => _$FourRatingsDtoCopyWithImpl<FourRatingsDto>(this as FourRatingsDto, _$identity);

  /// Serializes this FourRatingsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FourRatingsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FourRatingsDto&&(identical(other.food, _this.food) || other.food == _this.food)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.space, _this.space) || other.space == _this.space)&&(identical(other.service, _this.service) || other.service == _this.service));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FourRatingsDto;
  return Object.hash(runtimeType,_this.food,_this.price,_this.space,_this.service);
}

@override
String toString() {
  final _this = this as FourRatingsDto;
  return 'FourRatingsDto(food: ${_this.food}, price: ${_this.price}, space: ${_this.space}, service: ${_this.service})';
}


}

/// @nodoc
abstract mixin class $FourRatingsDtoCopyWith<$Res>  {
  factory $FourRatingsDtoCopyWith(FourRatingsDto value, $Res Function(FourRatingsDto) _then) = _$FourRatingsDtoCopyWithImpl;
@useResult
$Res call({
 int? food, int? price, int? space, int? service
});




}
/// @nodoc
class _$FourRatingsDtoCopyWithImpl<$Res>
    implements $FourRatingsDtoCopyWith<$Res> {
  _$FourRatingsDtoCopyWithImpl(this._self, this._then);

  final FourRatingsDto _self;
  final $Res Function(FourRatingsDto) _then;

/// Create a copy of FourRatingsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? food = freezed,Object? price = freezed,Object? space = freezed,Object? service = freezed,}) {
  return _then(FourRatingsDto(
food: freezed == food ? _self.food : food // ignore: cast_nullable_to_non_nullable
as int?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int?,space: freezed == space ? _self.space : space // ignore: cast_nullable_to_non_nullable
as int?,service: freezed == service ? _self.service : service // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [FourRatingsDto].
extension FourRatingsDtoPatterns on FourRatingsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FourRatingsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FourRatingsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FourRatingsDto value)  $default,){
final _that = this;
switch (_that) {
case _FourRatingsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FourRatingsDto value)?  $default,){
final _that = this;
switch (_that) {
case _FourRatingsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? food,  int? price,  int? space,  int? service)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FourRatingsDto() when $default != null:
return $default(_that.food,_that.price,_that.space,_that.service);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? food,  int? price,  int? space,  int? service)  $default,) {final _that = this;
switch (_that) {
case _FourRatingsDto():
return $default(_that.food,_that.price,_that.space,_that.service);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? food,  int? price,  int? space,  int? service)?  $default,) {final _that = this;
switch (_that) {
case _FourRatingsDto() when $default != null:
return $default(_that.food,_that.price,_that.space,_that.service);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FourRatingsDto implements FourRatingsDto {
  const _FourRatingsDto({this.food, this.price, this.space, this.service});
  factory _FourRatingsDto.fromJson(Map<String, dynamic> json) => _$FourRatingsDtoFromJson(json);

@override final  int? food;
@override final  int? price;
@override final  int? space;
@override final  int? service;

/// Create a copy of FourRatingsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FourRatingsDtoCopyWith<_FourRatingsDto> get copyWith => __$FourRatingsDtoCopyWithImpl<_FourRatingsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FourRatingsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FourRatingsDto&&(identical(other.food, food) || other.food == food)&&(identical(other.price, price) || other.price == price)&&(identical(other.space, space) || other.space == space)&&(identical(other.service, service) || other.service == service));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,food,price,space,service);
}

@override
String toString() {
    return 'FourRatingsDto(food: $food, price: $price, space: $space, service: $service)';
}


}

/// @nodoc
abstract mixin class _$FourRatingsDtoCopyWith<$Res> implements $FourRatingsDtoCopyWith<$Res> {
  factory _$FourRatingsDtoCopyWith(_FourRatingsDto value, $Res Function(_FourRatingsDto) _then) = __$FourRatingsDtoCopyWithImpl;
@override @useResult
$Res call({
 int? food, int? price, int? space, int? service
});




}
/// @nodoc
class __$FourRatingsDtoCopyWithImpl<$Res>
    implements _$FourRatingsDtoCopyWith<$Res> {
  __$FourRatingsDtoCopyWithImpl(this._self, this._then);

  final _FourRatingsDto _self;
  final $Res Function(_FourRatingsDto) _then;

/// Create a copy of FourRatingsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? food = freezed,Object? price = freezed,Object? space = freezed,Object? service = freezed,}) {
  return _then(_FourRatingsDto(
food: freezed == food ? _self.food : food // ignore: cast_nullable_to_non_nullable
as int?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int?,space: freezed == space ? _self.space : space // ignore: cast_nullable_to_non_nullable
as int?,service: freezed == service ? _self.service : service // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$CheckInDto {

 String get id; ProfileSummaryDto get author; bool get isMine; CheckInPlaceDto get place; List<MediaRefDto> get photos; String? get story; FourRatingsDto? get ratings; int? get costVnd; String get visibility; bool get isVerified; DateTime get visitedOn; int get likeCount; int get commentCount; bool get isLiked; bool get isSaved; int get version; DateTime get createdAt; String? get tripId;
/// Create a copy of CheckInDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckInDtoCopyWith<CheckInDto> get copyWith => _$CheckInDtoCopyWithImpl<CheckInDto>(this as CheckInDto, _$identity);

  /// Serializes this CheckInDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CheckInDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckInDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.author, _this.author) || other.author == _this.author)&&(identical(other.isMine, _this.isMine) || other.isMine == _this.isMine)&&(identical(other.place, _this.place) || other.place == _this.place)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&(identical(other.story, _this.story) || other.story == _this.story)&&(identical(other.ratings, _this.ratings) || other.ratings == _this.ratings)&&(identical(other.costVnd, _this.costVnd) || other.costVnd == _this.costVnd)&&(identical(other.visibility, _this.visibility) || other.visibility == _this.visibility)&&(identical(other.isVerified, _this.isVerified) || other.isVerified == _this.isVerified)&&(identical(other.visitedOn, _this.visitedOn) || other.visitedOn == _this.visitedOn)&&(identical(other.likeCount, _this.likeCount) || other.likeCount == _this.likeCount)&&(identical(other.commentCount, _this.commentCount) || other.commentCount == _this.commentCount)&&(identical(other.isLiked, _this.isLiked) || other.isLiked == _this.isLiked)&&(identical(other.isSaved, _this.isSaved) || other.isSaved == _this.isSaved)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.tripId, _this.tripId) || other.tripId == _this.tripId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CheckInDto;
  return Object.hash(runtimeType,_this.id,_this.author,_this.isMine,_this.place,const DeepCollectionEquality().hash(_this.photos),_this.story,_this.ratings,_this.costVnd,_this.visibility,_this.isVerified,_this.visitedOn,_this.likeCount,_this.commentCount,_this.isLiked,_this.isSaved,_this.version,_this.createdAt,_this.tripId);
}



}

/// @nodoc
abstract mixin class $CheckInDtoCopyWith<$Res>  {
  factory $CheckInDtoCopyWith(CheckInDto value, $Res Function(CheckInDto) _then) = _$CheckInDtoCopyWithImpl;
@useResult
$Res call({
 String id, ProfileSummaryDto author, bool isMine, CheckInPlaceDto place, List<MediaRefDto> photos, String? story, FourRatingsDto? ratings, int? costVnd, String visibility, bool isVerified, DateTime visitedOn, int likeCount, int commentCount, bool isLiked, bool isSaved, int version, DateTime createdAt, String? tripId
});


$ProfileSummaryDtoCopyWith<$Res> get author;$CheckInPlaceDtoCopyWith<$Res> get place;$FourRatingsDtoCopyWith<$Res>? get ratings;

}
/// @nodoc
class _$CheckInDtoCopyWithImpl<$Res>
    implements $CheckInDtoCopyWith<$Res> {
  _$CheckInDtoCopyWithImpl(this._self, this._then);

  final CheckInDto _self;
  final $Res Function(CheckInDto) _then;

/// Create a copy of CheckInDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? author = null,Object? isMine = null,Object? place = null,Object? photos = null,Object? story = freezed,Object? ratings = freezed,Object? costVnd = freezed,Object? visibility = null,Object? isVerified = null,Object? visitedOn = null,Object? likeCount = null,Object? commentCount = null,Object? isLiked = null,Object? isSaved = null,Object? version = null,Object? createdAt = null,Object? tripId = freezed,}) {
  return _then(CheckInDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as ProfileSummaryDto,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as CheckInPlaceDto,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<MediaRefDto>,story: freezed == story ? _self.story : story // ignore: cast_nullable_to_non_nullable
as String?,ratings: freezed == ratings ? _self.ratings : ratings // ignore: cast_nullable_to_non_nullable
as FourRatingsDto?,costVnd: freezed == costVnd ? _self.costVnd : costVnd // ignore: cast_nullable_to_non_nullable
as int?,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as String,isVerified: null == isVerified ? _self.isVerified : isVerified // ignore: cast_nullable_to_non_nullable
as bool,visitedOn: null == visitedOn ? _self.visitedOn : visitedOn // ignore: cast_nullable_to_non_nullable
as DateTime,likeCount: null == likeCount ? _self.likeCount : likeCount // ignore: cast_nullable_to_non_nullable
as int,commentCount: null == commentCount ? _self.commentCount : commentCount // ignore: cast_nullable_to_non_nullable
as int,isLiked: null == isLiked ? _self.isLiked : isLiked // ignore: cast_nullable_to_non_nullable
as bool,isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,tripId: freezed == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of CheckInDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSummaryDtoCopyWith<$Res> get author {
  
  return $ProfileSummaryDtoCopyWith<$Res>(_self.author, (value) {
    return _then(_self.copyWith(author: value));
  });
}/// Create a copy of CheckInDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CheckInPlaceDtoCopyWith<$Res> get place {
  
  return $CheckInPlaceDtoCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of CheckInDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FourRatingsDtoCopyWith<$Res>? get ratings {
    if (_self.ratings == null) {
    return null;
  }

  return $FourRatingsDtoCopyWith<$Res>(_self.ratings!, (value) {
    return _then(_self.copyWith(ratings: value));
  });
}
}


/// Adds pattern-matching-related methods to [CheckInDto].
extension CheckInDtoPatterns on CheckInDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckInDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckInDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckInDto value)  $default,){
final _that = this;
switch (_that) {
case _CheckInDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckInDto value)?  $default,){
final _that = this;
switch (_that) {
case _CheckInDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ProfileSummaryDto author,  bool isMine,  CheckInPlaceDto place,  List<MediaRefDto> photos,  String? story,  FourRatingsDto? ratings,  int? costVnd,  String visibility,  bool isVerified,  DateTime visitedOn,  int likeCount,  int commentCount,  bool isLiked,  bool isSaved,  int version,  DateTime createdAt,  String? tripId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckInDto() when $default != null:
return $default(_that.id,_that.author,_that.isMine,_that.place,_that.photos,_that.story,_that.ratings,_that.costVnd,_that.visibility,_that.isVerified,_that.visitedOn,_that.likeCount,_that.commentCount,_that.isLiked,_that.isSaved,_that.version,_that.createdAt,_that.tripId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ProfileSummaryDto author,  bool isMine,  CheckInPlaceDto place,  List<MediaRefDto> photos,  String? story,  FourRatingsDto? ratings,  int? costVnd,  String visibility,  bool isVerified,  DateTime visitedOn,  int likeCount,  int commentCount,  bool isLiked,  bool isSaved,  int version,  DateTime createdAt,  String? tripId)  $default,) {final _that = this;
switch (_that) {
case _CheckInDto():
return $default(_that.id,_that.author,_that.isMine,_that.place,_that.photos,_that.story,_that.ratings,_that.costVnd,_that.visibility,_that.isVerified,_that.visitedOn,_that.likeCount,_that.commentCount,_that.isLiked,_that.isSaved,_that.version,_that.createdAt,_that.tripId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ProfileSummaryDto author,  bool isMine,  CheckInPlaceDto place,  List<MediaRefDto> photos,  String? story,  FourRatingsDto? ratings,  int? costVnd,  String visibility,  bool isVerified,  DateTime visitedOn,  int likeCount,  int commentCount,  bool isLiked,  bool isSaved,  int version,  DateTime createdAt,  String? tripId)?  $default,) {final _that = this;
switch (_that) {
case _CheckInDto() when $default != null:
return $default(_that.id,_that.author,_that.isMine,_that.place,_that.photos,_that.story,_that.ratings,_that.costVnd,_that.visibility,_that.isVerified,_that.visitedOn,_that.likeCount,_that.commentCount,_that.isLiked,_that.isSaved,_that.version,_that.createdAt,_that.tripId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CheckInDto implements CheckInDto {
  const _CheckInDto({required this.id, required this.author, required this.isMine, required this.place, required  List<MediaRefDto> photos, this.story, this.ratings, this.costVnd, required this.visibility, required this.isVerified, required this.visitedOn, required this.likeCount, required this.commentCount, required this.isLiked, required this.isSaved, required this.version, required this.createdAt, this.tripId}): _photos = photos;
  factory _CheckInDto.fromJson(Map<String, dynamic> json) => _$CheckInDtoFromJson(json);

@override final  String id;
@override final  ProfileSummaryDto author;
@override final  bool isMine;
@override final  CheckInPlaceDto place;
 final  List<MediaRefDto> _photos;
@override List<MediaRefDto> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

@override final  String? story;
@override final  FourRatingsDto? ratings;
@override final  int? costVnd;
@override final  String visibility;
@override final  bool isVerified;
@override final  DateTime visitedOn;
@override final  int likeCount;
@override final  int commentCount;
@override final  bool isLiked;
@override final  bool isSaved;
@override final  int version;
@override final  DateTime createdAt;
@override final  String? tripId;

/// Create a copy of CheckInDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckInDtoCopyWith<_CheckInDto> get copyWith => __$CheckInDtoCopyWithImpl<_CheckInDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CheckInDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckInDto&&(identical(other.id, id) || other.id == id)&&(identical(other.author, author) || other.author == author)&&(identical(other.isMine, isMine) || other.isMine == isMine)&&(identical(other.place, place) || other.place == place)&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.story, story) || other.story == story)&&(identical(other.ratings, ratings) || other.ratings == ratings)&&(identical(other.costVnd, costVnd) || other.costVnd == costVnd)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&(identical(other.isVerified, isVerified) || other.isVerified == isVerified)&&(identical(other.visitedOn, visitedOn) || other.visitedOn == visitedOn)&&(identical(other.likeCount, likeCount) || other.likeCount == likeCount)&&(identical(other.commentCount, commentCount) || other.commentCount == commentCount)&&(identical(other.isLiked, isLiked) || other.isLiked == isLiked)&&(identical(other.isSaved, isSaved) || other.isSaved == isSaved)&&(identical(other.version, version) || other.version == version)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.tripId, tripId) || other.tripId == tripId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,author,isMine,place,const DeepCollectionEquality().hash(_photos),story,ratings,costVnd,visibility,isVerified,visitedOn,likeCount,commentCount,isLiked,isSaved,version,createdAt,tripId);
}



}

/// @nodoc
abstract mixin class _$CheckInDtoCopyWith<$Res> implements $CheckInDtoCopyWith<$Res> {
  factory _$CheckInDtoCopyWith(_CheckInDto value, $Res Function(_CheckInDto) _then) = __$CheckInDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, ProfileSummaryDto author, bool isMine, CheckInPlaceDto place, List<MediaRefDto> photos, String? story, FourRatingsDto? ratings, int? costVnd, String visibility, bool isVerified, DateTime visitedOn, int likeCount, int commentCount, bool isLiked, bool isSaved, int version, DateTime createdAt, String? tripId
});


@override $ProfileSummaryDtoCopyWith<$Res> get author;@override $CheckInPlaceDtoCopyWith<$Res> get place;@override $FourRatingsDtoCopyWith<$Res>? get ratings;

}
/// @nodoc
class __$CheckInDtoCopyWithImpl<$Res>
    implements _$CheckInDtoCopyWith<$Res> {
  __$CheckInDtoCopyWithImpl(this._self, this._then);

  final _CheckInDto _self;
  final $Res Function(_CheckInDto) _then;

/// Create a copy of CheckInDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? author = null,Object? isMine = null,Object? place = null,Object? photos = null,Object? story = freezed,Object? ratings = freezed,Object? costVnd = freezed,Object? visibility = null,Object? isVerified = null,Object? visitedOn = null,Object? likeCount = null,Object? commentCount = null,Object? isLiked = null,Object? isSaved = null,Object? version = null,Object? createdAt = null,Object? tripId = freezed,}) {
  return _then(_CheckInDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as ProfileSummaryDto,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as CheckInPlaceDto,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<MediaRefDto>,story: freezed == story ? _self.story : story // ignore: cast_nullable_to_non_nullable
as String?,ratings: freezed == ratings ? _self.ratings : ratings // ignore: cast_nullable_to_non_nullable
as FourRatingsDto?,costVnd: freezed == costVnd ? _self.costVnd : costVnd // ignore: cast_nullable_to_non_nullable
as int?,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as String,isVerified: null == isVerified ? _self.isVerified : isVerified // ignore: cast_nullable_to_non_nullable
as bool,visitedOn: null == visitedOn ? _self.visitedOn : visitedOn // ignore: cast_nullable_to_non_nullable
as DateTime,likeCount: null == likeCount ? _self.likeCount : likeCount // ignore: cast_nullable_to_non_nullable
as int,commentCount: null == commentCount ? _self.commentCount : commentCount // ignore: cast_nullable_to_non_nullable
as int,isLiked: null == isLiked ? _self.isLiked : isLiked // ignore: cast_nullable_to_non_nullable
as bool,isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,tripId: freezed == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of CheckInDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSummaryDtoCopyWith<$Res> get author {
  
  return $ProfileSummaryDtoCopyWith<$Res>(_self.author, (value) {
    return _then(_self.copyWith(author: value));
  });
}/// Create a copy of CheckInDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CheckInPlaceDtoCopyWith<$Res> get place {
  
  return $CheckInPlaceDtoCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of CheckInDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FourRatingsDtoCopyWith<$Res>? get ratings {
    if (_self.ratings == null) {
    return null;
  }

  return $FourRatingsDtoCopyWith<$Res>(_self.ratings!, (value) {
    return _then(_self.copyWith(ratings: value));
  });
}
}


/// @nodoc
mixin _$SharedPlaceDto {

 String get id; String? get name; String? get type; String? get category; Object? get coordinates; Object? get address; Object? get rating; Object? get ratingCount;@JsonKey(fromJson: coverPhotoUrl, includeToJson: false) Uri? get coverPhoto;
/// Create a copy of SharedPlaceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharedPlaceDtoCopyWith<SharedPlaceDto> get copyWith => _$SharedPlaceDtoCopyWithImpl<SharedPlaceDto>(this as SharedPlaceDto, _$identity);

  /// Serializes this SharedPlaceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SharedPlaceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharedPlaceDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.category, _this.category) || other.category == _this.category)&&const DeepCollectionEquality().equals(other.coordinates, _this.coordinates)&&const DeepCollectionEquality().equals(other.address, _this.address)&&const DeepCollectionEquality().equals(other.rating, _this.rating)&&const DeepCollectionEquality().equals(other.ratingCount, _this.ratingCount)&&(identical(other.coverPhoto, _this.coverPhoto) || other.coverPhoto == _this.coverPhoto));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SharedPlaceDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.type,_this.category,const DeepCollectionEquality().hash(_this.coordinates),const DeepCollectionEquality().hash(_this.address),const DeepCollectionEquality().hash(_this.rating),const DeepCollectionEquality().hash(_this.ratingCount),_this.coverPhoto);
}



}

/// @nodoc
abstract mixin class $SharedPlaceDtoCopyWith<$Res>  {
  factory $SharedPlaceDtoCopyWith(SharedPlaceDto value, $Res Function(SharedPlaceDto) _then) = _$SharedPlaceDtoCopyWithImpl;
@useResult
$Res call({
 String id, String? name, String? type, String? category, Object? coordinates, Object? address, Object? rating, Object? ratingCount,@JsonKey(fromJson: coverPhotoUrl, includeToJson: false) Uri? coverPhoto
});




}
/// @nodoc
class _$SharedPlaceDtoCopyWithImpl<$Res>
    implements $SharedPlaceDtoCopyWith<$Res> {
  _$SharedPlaceDtoCopyWithImpl(this._self, this._then);

  final SharedPlaceDto _self;
  final $Res Function(SharedPlaceDto) _then;

/// Create a copy of SharedPlaceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = freezed,Object? type = freezed,Object? category = freezed,Object? coordinates = freezed,Object? address = freezed,Object? rating = freezed,Object? ratingCount = freezed,Object? coverPhoto = freezed,}) {
  return _then(SharedPlaceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,coordinates: freezed == coordinates ? _self.coordinates : coordinates ,address: freezed == address ? _self.address : address ,rating: freezed == rating ? _self.rating : rating ,ratingCount: freezed == ratingCount ? _self.ratingCount : ratingCount ,coverPhoto: freezed == coverPhoto ? _self.coverPhoto : coverPhoto // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}

}


/// Adds pattern-matching-related methods to [SharedPlaceDto].
extension SharedPlaceDtoPatterns on SharedPlaceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SharedPlaceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SharedPlaceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SharedPlaceDto value)  $default,){
final _that = this;
switch (_that) {
case _SharedPlaceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SharedPlaceDto value)?  $default,){
final _that = this;
switch (_that) {
case _SharedPlaceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? name,  String? type,  String? category,  Object? coordinates,  Object? address,  Object? rating,  Object? ratingCount, @JsonKey(fromJson: coverPhotoUrl, includeToJson: false)  Uri? coverPhoto)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SharedPlaceDto() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.category,_that.coordinates,_that.address,_that.rating,_that.ratingCount,_that.coverPhoto);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? name,  String? type,  String? category,  Object? coordinates,  Object? address,  Object? rating,  Object? ratingCount, @JsonKey(fromJson: coverPhotoUrl, includeToJson: false)  Uri? coverPhoto)  $default,) {final _that = this;
switch (_that) {
case _SharedPlaceDto():
return $default(_that.id,_that.name,_that.type,_that.category,_that.coordinates,_that.address,_that.rating,_that.ratingCount,_that.coverPhoto);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? name,  String? type,  String? category,  Object? coordinates,  Object? address,  Object? rating,  Object? ratingCount, @JsonKey(fromJson: coverPhotoUrl, includeToJson: false)  Uri? coverPhoto)?  $default,) {final _that = this;
switch (_that) {
case _SharedPlaceDto() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.category,_that.coordinates,_that.address,_that.rating,_that.ratingCount,_that.coverPhoto);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SharedPlaceDto implements SharedPlaceDto {
  const _SharedPlaceDto({required this.id, this.name, this.type, this.category, this.coordinates, this.address, this.rating, this.ratingCount, @JsonKey(fromJson: coverPhotoUrl, includeToJson: false) this.coverPhoto});
  factory _SharedPlaceDto.fromJson(Map<String, dynamic> json) => _$SharedPlaceDtoFromJson(json);

@override final  String id;
@override final  String? name;
@override final  String? type;
@override final  String? category;
@override final  Object? coordinates;
@override final  Object? address;
@override final  Object? rating;
@override final  Object? ratingCount;
@override@JsonKey(fromJson: coverPhotoUrl, includeToJson: false) final  Uri? coverPhoto;

/// Create a copy of SharedPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SharedPlaceDtoCopyWith<_SharedPlaceDto> get copyWith => __$SharedPlaceDtoCopyWithImpl<_SharedPlaceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SharedPlaceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SharedPlaceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other.coordinates, coordinates)&&const DeepCollectionEquality().equals(other.address, address)&&const DeepCollectionEquality().equals(other.rating, rating)&&const DeepCollectionEquality().equals(other.ratingCount, ratingCount)&&(identical(other.coverPhoto, coverPhoto) || other.coverPhoto == coverPhoto));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,type,category,const DeepCollectionEquality().hash(coordinates),const DeepCollectionEquality().hash(address),const DeepCollectionEquality().hash(rating),const DeepCollectionEquality().hash(ratingCount),coverPhoto);
}



}

/// @nodoc
abstract mixin class _$SharedPlaceDtoCopyWith<$Res> implements $SharedPlaceDtoCopyWith<$Res> {
  factory _$SharedPlaceDtoCopyWith(_SharedPlaceDto value, $Res Function(_SharedPlaceDto) _then) = __$SharedPlaceDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String? name, String? type, String? category, Object? coordinates, Object? address, Object? rating, Object? ratingCount,@JsonKey(fromJson: coverPhotoUrl, includeToJson: false) Uri? coverPhoto
});




}
/// @nodoc
class __$SharedPlaceDtoCopyWithImpl<$Res>
    implements _$SharedPlaceDtoCopyWith<$Res> {
  __$SharedPlaceDtoCopyWithImpl(this._self, this._then);

  final _SharedPlaceDto _self;
  final $Res Function(_SharedPlaceDto) _then;

/// Create a copy of SharedPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = freezed,Object? type = freezed,Object? category = freezed,Object? coordinates = freezed,Object? address = freezed,Object? rating = freezed,Object? ratingCount = freezed,Object? coverPhoto = freezed,}) {
  return _then(_SharedPlaceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,coordinates: freezed == coordinates ? _self.coordinates : coordinates ,address: freezed == address ? _self.address : address ,rating: freezed == rating ? _self.rating : rating ,ratingCount: freezed == ratingCount ? _self.ratingCount : ratingCount ,coverPhoto: freezed == coverPhoto ? _self.coverPhoto : coverPhoto // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}


}


/// @nodoc
mixin _$SharedActivityDto {

 SharedPlaceDto get place; String get startTime; String? get endTime;
/// Create a copy of SharedActivityDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharedActivityDtoCopyWith<SharedActivityDto> get copyWith => _$SharedActivityDtoCopyWithImpl<SharedActivityDto>(this as SharedActivityDto, _$identity);

  /// Serializes this SharedActivityDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SharedActivityDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharedActivityDto&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SharedActivityDto;
  return Object.hash(runtimeType,_this.place,_this.startTime,_this.endTime);
}

@override
String toString() {
  final _this = this as SharedActivityDto;
  return 'SharedActivityDto(place: ${_this.place}, startTime: ${_this.startTime}, endTime: ${_this.endTime})';
}


}

/// @nodoc
abstract mixin class $SharedActivityDtoCopyWith<$Res>  {
  factory $SharedActivityDtoCopyWith(SharedActivityDto value, $Res Function(SharedActivityDto) _then) = _$SharedActivityDtoCopyWithImpl;
@useResult
$Res call({
 SharedPlaceDto place, String startTime, String? endTime
});


$SharedPlaceDtoCopyWith<$Res> get place;

}
/// @nodoc
class _$SharedActivityDtoCopyWithImpl<$Res>
    implements $SharedActivityDtoCopyWith<$Res> {
  _$SharedActivityDtoCopyWithImpl(this._self, this._then);

  final SharedActivityDto _self;
  final $Res Function(SharedActivityDto) _then;

/// Create a copy of SharedActivityDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? place = null,Object? startTime = null,Object? endTime = freezed,}) {
  return _then(SharedActivityDto(
place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as SharedPlaceDto,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of SharedActivityDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SharedPlaceDtoCopyWith<$Res> get place {
  
  return $SharedPlaceDtoCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}


/// Adds pattern-matching-related methods to [SharedActivityDto].
extension SharedActivityDtoPatterns on SharedActivityDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SharedActivityDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SharedActivityDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SharedActivityDto value)  $default,){
final _that = this;
switch (_that) {
case _SharedActivityDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SharedActivityDto value)?  $default,){
final _that = this;
switch (_that) {
case _SharedActivityDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SharedPlaceDto place,  String startTime,  String? endTime)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SharedActivityDto() when $default != null:
return $default(_that.place,_that.startTime,_that.endTime);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SharedPlaceDto place,  String startTime,  String? endTime)  $default,) {final _that = this;
switch (_that) {
case _SharedActivityDto():
return $default(_that.place,_that.startTime,_that.endTime);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SharedPlaceDto place,  String startTime,  String? endTime)?  $default,) {final _that = this;
switch (_that) {
case _SharedActivityDto() when $default != null:
return $default(_that.place,_that.startTime,_that.endTime);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SharedActivityDto implements SharedActivityDto {
  const _SharedActivityDto({required this.place, required this.startTime, this.endTime});
  factory _SharedActivityDto.fromJson(Map<String, dynamic> json) => _$SharedActivityDtoFromJson(json);

@override final  SharedPlaceDto place;
@override final  String startTime;
@override final  String? endTime;

/// Create a copy of SharedActivityDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SharedActivityDtoCopyWith<_SharedActivityDto> get copyWith => __$SharedActivityDtoCopyWithImpl<_SharedActivityDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SharedActivityDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SharedActivityDto&&(identical(other.place, place) || other.place == place)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,place,startTime,endTime);
}

@override
String toString() {
    return 'SharedActivityDto(place: $place, startTime: $startTime, endTime: $endTime)';
}


}

/// @nodoc
abstract mixin class _$SharedActivityDtoCopyWith<$Res> implements $SharedActivityDtoCopyWith<$Res> {
  factory _$SharedActivityDtoCopyWith(_SharedActivityDto value, $Res Function(_SharedActivityDto) _then) = __$SharedActivityDtoCopyWithImpl;
@override @useResult
$Res call({
 SharedPlaceDto place, String startTime, String? endTime
});


@override $SharedPlaceDtoCopyWith<$Res> get place;

}
/// @nodoc
class __$SharedActivityDtoCopyWithImpl<$Res>
    implements _$SharedActivityDtoCopyWith<$Res> {
  __$SharedActivityDtoCopyWithImpl(this._self, this._then);

  final _SharedActivityDto _self;
  final $Res Function(_SharedActivityDto) _then;

/// Create a copy of SharedActivityDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? place = null,Object? startTime = null,Object? endTime = freezed,}) {
  return _then(_SharedActivityDto(
place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as SharedPlaceDto,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of SharedActivityDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SharedPlaceDtoCopyWith<$Res> get place {
  
  return $SharedPlaceDtoCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}


/// @nodoc
mixin _$SharedDayDto {

 String? get date; Object? get destinationId; List<SharedActivityDto> get activities;
/// Create a copy of SharedDayDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharedDayDtoCopyWith<SharedDayDto> get copyWith => _$SharedDayDtoCopyWithImpl<SharedDayDto>(this as SharedDayDto, _$identity);

  /// Serializes this SharedDayDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SharedDayDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharedDayDto&&(identical(other.date, _this.date) || other.date == _this.date)&&const DeepCollectionEquality().equals(other.destinationId, _this.destinationId)&&const DeepCollectionEquality().equals(other.activities, _this.activities));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SharedDayDto;
  return Object.hash(runtimeType,_this.date,const DeepCollectionEquality().hash(_this.destinationId),const DeepCollectionEquality().hash(_this.activities));
}

@override
String toString() {
  final _this = this as SharedDayDto;
  return 'SharedDayDto(date: ${_this.date}, destinationId: ${_this.destinationId}, activities: ${_this.activities})';
}


}

/// @nodoc
abstract mixin class $SharedDayDtoCopyWith<$Res>  {
  factory $SharedDayDtoCopyWith(SharedDayDto value, $Res Function(SharedDayDto) _then) = _$SharedDayDtoCopyWithImpl;
@useResult
$Res call({
 String? date, Object? destinationId, List<SharedActivityDto> activities
});




}
/// @nodoc
class _$SharedDayDtoCopyWithImpl<$Res>
    implements $SharedDayDtoCopyWith<$Res> {
  _$SharedDayDtoCopyWithImpl(this._self, this._then);

  final SharedDayDto _self;
  final $Res Function(SharedDayDto) _then;

/// Create a copy of SharedDayDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = freezed,Object? destinationId = freezed,Object? activities = null,}) {
  return _then(SharedDayDto(
date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,destinationId: freezed == destinationId ? _self.destinationId : destinationId ,activities: null == activities ? _self.activities : activities // ignore: cast_nullable_to_non_nullable
as List<SharedActivityDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [SharedDayDto].
extension SharedDayDtoPatterns on SharedDayDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SharedDayDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SharedDayDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SharedDayDto value)  $default,){
final _that = this;
switch (_that) {
case _SharedDayDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SharedDayDto value)?  $default,){
final _that = this;
switch (_that) {
case _SharedDayDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? date,  Object? destinationId,  List<SharedActivityDto> activities)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SharedDayDto() when $default != null:
return $default(_that.date,_that.destinationId,_that.activities);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? date,  Object? destinationId,  List<SharedActivityDto> activities)  $default,) {final _that = this;
switch (_that) {
case _SharedDayDto():
return $default(_that.date,_that.destinationId,_that.activities);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? date,  Object? destinationId,  List<SharedActivityDto> activities)?  $default,) {final _that = this;
switch (_that) {
case _SharedDayDto() when $default != null:
return $default(_that.date,_that.destinationId,_that.activities);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SharedDayDto implements SharedDayDto {
  const _SharedDayDto({this.date, this.destinationId,  List<SharedActivityDto> activities = const <SharedActivityDto>[]}): _activities = activities;
  factory _SharedDayDto.fromJson(Map<String, dynamic> json) => _$SharedDayDtoFromJson(json);

@override final  String? date;
@override final  Object? destinationId;
 final  List<SharedActivityDto> _activities;
@override@JsonKey() List<SharedActivityDto> get activities {
  if (_activities is EqualUnmodifiableListView) return _activities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_activities);
}


/// Create a copy of SharedDayDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SharedDayDtoCopyWith<_SharedDayDto> get copyWith => __$SharedDayDtoCopyWithImpl<_SharedDayDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SharedDayDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SharedDayDto&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other.destinationId, destinationId)&&const DeepCollectionEquality().equals(other.activities, _activities));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,const DeepCollectionEquality().hash(destinationId),const DeepCollectionEquality().hash(_activities));
}

@override
String toString() {
    return 'SharedDayDto(date: $date, destinationId: $destinationId, activities: $activities)';
}


}

/// @nodoc
abstract mixin class _$SharedDayDtoCopyWith<$Res> implements $SharedDayDtoCopyWith<$Res> {
  factory _$SharedDayDtoCopyWith(_SharedDayDto value, $Res Function(_SharedDayDto) _then) = __$SharedDayDtoCopyWithImpl;
@override @useResult
$Res call({
 String? date, Object? destinationId, List<SharedActivityDto> activities
});




}
/// @nodoc
class __$SharedDayDtoCopyWithImpl<$Res>
    implements _$SharedDayDtoCopyWith<$Res> {
  __$SharedDayDtoCopyWithImpl(this._self, this._then);

  final _SharedDayDto _self;
  final $Res Function(_SharedDayDto) _then;

/// Create a copy of SharedDayDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = freezed,Object? destinationId = freezed,Object? activities = null,}) {
  return _then(_SharedDayDto(
date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,destinationId: freezed == destinationId ? _self.destinationId : destinationId ,activities: null == activities ? _self._activities : activities // ignore: cast_nullable_to_non_nullable
as List<SharedActivityDto>,
  ));
}


}


/// @nodoc
mixin _$SharedItineraryDto {

 List<SharedDayDto> get days;
/// Create a copy of SharedItineraryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharedItineraryDtoCopyWith<SharedItineraryDto> get copyWith => _$SharedItineraryDtoCopyWithImpl<SharedItineraryDto>(this as SharedItineraryDto, _$identity);

  /// Serializes this SharedItineraryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SharedItineraryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharedItineraryDto&&const DeepCollectionEquality().equals(other.days, _this.days));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SharedItineraryDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.days));
}

@override
String toString() {
  final _this = this as SharedItineraryDto;
  return 'SharedItineraryDto(days: ${_this.days})';
}


}

/// @nodoc
abstract mixin class $SharedItineraryDtoCopyWith<$Res>  {
  factory $SharedItineraryDtoCopyWith(SharedItineraryDto value, $Res Function(SharedItineraryDto) _then) = _$SharedItineraryDtoCopyWithImpl;
@useResult
$Res call({
 List<SharedDayDto> days
});




}
/// @nodoc
class _$SharedItineraryDtoCopyWithImpl<$Res>
    implements $SharedItineraryDtoCopyWith<$Res> {
  _$SharedItineraryDtoCopyWithImpl(this._self, this._then);

  final SharedItineraryDto _self;
  final $Res Function(SharedItineraryDto) _then;

/// Create a copy of SharedItineraryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? days = null,}) {
  return _then(SharedItineraryDto(
days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<SharedDayDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [SharedItineraryDto].
extension SharedItineraryDtoPatterns on SharedItineraryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SharedItineraryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SharedItineraryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SharedItineraryDto value)  $default,){
final _that = this;
switch (_that) {
case _SharedItineraryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SharedItineraryDto value)?  $default,){
final _that = this;
switch (_that) {
case _SharedItineraryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<SharedDayDto> days)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SharedItineraryDto() when $default != null:
return $default(_that.days);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<SharedDayDto> days)  $default,) {final _that = this;
switch (_that) {
case _SharedItineraryDto():
return $default(_that.days);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<SharedDayDto> days)?  $default,) {final _that = this;
switch (_that) {
case _SharedItineraryDto() when $default != null:
return $default(_that.days);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SharedItineraryDto implements SharedItineraryDto {
  const _SharedItineraryDto({ List<SharedDayDto> days = const <SharedDayDto>[]}): _days = days;
  factory _SharedItineraryDto.fromJson(Map<String, dynamic> json) => _$SharedItineraryDtoFromJson(json);

 final  List<SharedDayDto> _days;
@override@JsonKey() List<SharedDayDto> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}


/// Create a copy of SharedItineraryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SharedItineraryDtoCopyWith<_SharedItineraryDto> get copyWith => __$SharedItineraryDtoCopyWithImpl<_SharedItineraryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SharedItineraryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SharedItineraryDto&&const DeepCollectionEquality().equals(other.days, _days));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_days));
}

@override
String toString() {
    return 'SharedItineraryDto(days: $days)';
}


}

/// @nodoc
abstract mixin class _$SharedItineraryDtoCopyWith<$Res> implements $SharedItineraryDtoCopyWith<$Res> {
  factory _$SharedItineraryDtoCopyWith(_SharedItineraryDto value, $Res Function(_SharedItineraryDto) _then) = __$SharedItineraryDtoCopyWithImpl;
@override @useResult
$Res call({
 List<SharedDayDto> days
});




}
/// @nodoc
class __$SharedItineraryDtoCopyWithImpl<$Res>
    implements _$SharedItineraryDtoCopyWith<$Res> {
  __$SharedItineraryDtoCopyWithImpl(this._self, this._then);

  final _SharedItineraryDto _self;
  final $Res Function(_SharedItineraryDto) _then;

/// Create a copy of SharedItineraryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? days = null,}) {
  return _then(_SharedItineraryDto(
days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<SharedDayDto>,
  ));
}


}

// dart format on
