// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NotificationTargetDto {

 String get kind; bool get available; String? get tripId; String? get jobId; String? get postId; String? get commentId; String? get accountId;
/// Create a copy of NotificationTargetDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationTargetDtoCopyWith<NotificationTargetDto> get copyWith => _$NotificationTargetDtoCopyWithImpl<NotificationTargetDto>(this as NotificationTargetDto, _$identity);

  /// Serializes this NotificationTargetDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationTargetDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationTargetDto&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.available, _this.available) || other.available == _this.available)&&(identical(other.tripId, _this.tripId) || other.tripId == _this.tripId)&&(identical(other.jobId, _this.jobId) || other.jobId == _this.jobId)&&(identical(other.postId, _this.postId) || other.postId == _this.postId)&&(identical(other.commentId, _this.commentId) || other.commentId == _this.commentId)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationTargetDto;
  return Object.hash(runtimeType,_this.kind,_this.available,_this.tripId,_this.jobId,_this.postId,_this.commentId,_this.accountId);
}

@override
String toString() {
  final _this = this as NotificationTargetDto;
  return 'NotificationTargetDto(kind: ${_this.kind}, available: ${_this.available}, tripId: ${_this.tripId}, jobId: ${_this.jobId}, postId: ${_this.postId}, commentId: ${_this.commentId}, accountId: ${_this.accountId})';
}


}

/// @nodoc
abstract mixin class $NotificationTargetDtoCopyWith<$Res>  {
  factory $NotificationTargetDtoCopyWith(NotificationTargetDto value, $Res Function(NotificationTargetDto) _then) = _$NotificationTargetDtoCopyWithImpl;
@useResult
$Res call({
 String kind, bool available, String? tripId, String? jobId, String? postId, String? commentId, String? accountId
});




}
/// @nodoc
class _$NotificationTargetDtoCopyWithImpl<$Res>
    implements $NotificationTargetDtoCopyWith<$Res> {
  _$NotificationTargetDtoCopyWithImpl(this._self, this._then);

  final NotificationTargetDto _self;
  final $Res Function(NotificationTargetDto) _then;

/// Create a copy of NotificationTargetDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? available = null,Object? tripId = freezed,Object? jobId = freezed,Object? postId = freezed,Object? commentId = freezed,Object? accountId = freezed,}) {
  return _then(NotificationTargetDto(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,tripId: freezed == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String?,jobId: freezed == jobId ? _self.jobId : jobId // ignore: cast_nullable_to_non_nullable
as String?,postId: freezed == postId ? _self.postId : postId // ignore: cast_nullable_to_non_nullable
as String?,commentId: freezed == commentId ? _self.commentId : commentId // ignore: cast_nullable_to_non_nullable
as String?,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationTargetDto].
extension NotificationTargetDtoPatterns on NotificationTargetDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationTargetDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationTargetDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationTargetDto value)  $default,){
final _that = this;
switch (_that) {
case _NotificationTargetDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationTargetDto value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationTargetDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String kind,  bool available,  String? tripId,  String? jobId,  String? postId,  String? commentId,  String? accountId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationTargetDto() when $default != null:
return $default(_that.kind,_that.available,_that.tripId,_that.jobId,_that.postId,_that.commentId,_that.accountId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String kind,  bool available,  String? tripId,  String? jobId,  String? postId,  String? commentId,  String? accountId)  $default,) {final _that = this;
switch (_that) {
case _NotificationTargetDto():
return $default(_that.kind,_that.available,_that.tripId,_that.jobId,_that.postId,_that.commentId,_that.accountId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String kind,  bool available,  String? tripId,  String? jobId,  String? postId,  String? commentId,  String? accountId)?  $default,) {final _that = this;
switch (_that) {
case _NotificationTargetDto() when $default != null:
return $default(_that.kind,_that.available,_that.tripId,_that.jobId,_that.postId,_that.commentId,_that.accountId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NotificationTargetDto implements NotificationTargetDto {
  const _NotificationTargetDto({required this.kind, required this.available, this.tripId, this.jobId, this.postId, this.commentId, this.accountId});
  factory _NotificationTargetDto.fromJson(Map<String, dynamic> json) => _$NotificationTargetDtoFromJson(json);

@override final  String kind;
@override final  bool available;
@override final  String? tripId;
@override final  String? jobId;
@override final  String? postId;
@override final  String? commentId;
@override final  String? accountId;

/// Create a copy of NotificationTargetDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationTargetDtoCopyWith<_NotificationTargetDto> get copyWith => __$NotificationTargetDtoCopyWithImpl<_NotificationTargetDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationTargetDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationTargetDto&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.available, available) || other.available == available)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.jobId, jobId) || other.jobId == jobId)&&(identical(other.postId, postId) || other.postId == postId)&&(identical(other.commentId, commentId) || other.commentId == commentId)&&(identical(other.accountId, accountId) || other.accountId == accountId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,available,tripId,jobId,postId,commentId,accountId);
}

@override
String toString() {
    return 'NotificationTargetDto(kind: $kind, available: $available, tripId: $tripId, jobId: $jobId, postId: $postId, commentId: $commentId, accountId: $accountId)';
}


}

/// @nodoc
abstract mixin class _$NotificationTargetDtoCopyWith<$Res> implements $NotificationTargetDtoCopyWith<$Res> {
  factory _$NotificationTargetDtoCopyWith(_NotificationTargetDto value, $Res Function(_NotificationTargetDto) _then) = __$NotificationTargetDtoCopyWithImpl;
@override @useResult
$Res call({
 String kind, bool available, String? tripId, String? jobId, String? postId, String? commentId, String? accountId
});




}
/// @nodoc
class __$NotificationTargetDtoCopyWithImpl<$Res>
    implements _$NotificationTargetDtoCopyWith<$Res> {
  __$NotificationTargetDtoCopyWithImpl(this._self, this._then);

  final _NotificationTargetDto _self;
  final $Res Function(_NotificationTargetDto) _then;

/// Create a copy of NotificationTargetDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? available = null,Object? tripId = freezed,Object? jobId = freezed,Object? postId = freezed,Object? commentId = freezed,Object? accountId = freezed,}) {
  return _then(_NotificationTargetDto(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,tripId: freezed == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String?,jobId: freezed == jobId ? _self.jobId : jobId // ignore: cast_nullable_to_non_nullable
as String?,postId: freezed == postId ? _self.postId : postId // ignore: cast_nullable_to_non_nullable
as String?,commentId: freezed == commentId ? _self.commentId : commentId // ignore: cast_nullable_to_non_nullable
as String?,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$NotificationActorDto {

 MediaRefDto? get avatar;
/// Create a copy of NotificationActorDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationActorDtoCopyWith<NotificationActorDto> get copyWith => _$NotificationActorDtoCopyWithImpl<NotificationActorDto>(this as NotificationActorDto, _$identity);

  /// Serializes this NotificationActorDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationActorDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationActorDto&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationActorDto;
  return Object.hash(runtimeType,_this.avatar);
}

@override
String toString() {
  final _this = this as NotificationActorDto;
  return 'NotificationActorDto(avatar: ${_this.avatar})';
}


}

/// @nodoc
abstract mixin class $NotificationActorDtoCopyWith<$Res>  {
  factory $NotificationActorDtoCopyWith(NotificationActorDto value, $Res Function(NotificationActorDto) _then) = _$NotificationActorDtoCopyWithImpl;
@useResult
$Res call({
 MediaRefDto? avatar
});


$MediaRefDtoCopyWith<$Res>? get avatar;

}
/// @nodoc
class _$NotificationActorDtoCopyWithImpl<$Res>
    implements $NotificationActorDtoCopyWith<$Res> {
  _$NotificationActorDtoCopyWithImpl(this._self, this._then);

  final NotificationActorDto _self;
  final $Res Function(NotificationActorDto) _then;

/// Create a copy of NotificationActorDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? avatar = freezed,}) {
  return _then(NotificationActorDto(
avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as MediaRefDto?,
  ));
}
/// Create a copy of NotificationActorDto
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


/// Adds pattern-matching-related methods to [NotificationActorDto].
extension NotificationActorDtoPatterns on NotificationActorDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationActorDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationActorDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationActorDto value)  $default,){
final _that = this;
switch (_that) {
case _NotificationActorDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationActorDto value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationActorDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MediaRefDto? avatar)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationActorDto() when $default != null:
return $default(_that.avatar);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MediaRefDto? avatar)  $default,) {final _that = this;
switch (_that) {
case _NotificationActorDto():
return $default(_that.avatar);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MediaRefDto? avatar)?  $default,) {final _that = this;
switch (_that) {
case _NotificationActorDto() when $default != null:
return $default(_that.avatar);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NotificationActorDto implements NotificationActorDto {
  const _NotificationActorDto({this.avatar});
  factory _NotificationActorDto.fromJson(Map<String, dynamic> json) => _$NotificationActorDtoFromJson(json);

@override final  MediaRefDto? avatar;

/// Create a copy of NotificationActorDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationActorDtoCopyWith<_NotificationActorDto> get copyWith => __$NotificationActorDtoCopyWithImpl<_NotificationActorDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationActorDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationActorDto&&(identical(other.avatar, avatar) || other.avatar == avatar));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,avatar);
}

@override
String toString() {
    return 'NotificationActorDto(avatar: $avatar)';
}


}

/// @nodoc
abstract mixin class _$NotificationActorDtoCopyWith<$Res> implements $NotificationActorDtoCopyWith<$Res> {
  factory _$NotificationActorDtoCopyWith(_NotificationActorDto value, $Res Function(_NotificationActorDto) _then) = __$NotificationActorDtoCopyWithImpl;
@override @useResult
$Res call({
 MediaRefDto? avatar
});


@override $MediaRefDtoCopyWith<$Res>? get avatar;

}
/// @nodoc
class __$NotificationActorDtoCopyWithImpl<$Res>
    implements _$NotificationActorDtoCopyWith<$Res> {
  __$NotificationActorDtoCopyWithImpl(this._self, this._then);

  final _NotificationActorDto _self;
  final $Res Function(_NotificationActorDto) _then;

/// Create a copy of NotificationActorDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? avatar = freezed,}) {
  return _then(_NotificationActorDto(
avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as MediaRefDto?,
  ));
}

/// Create a copy of NotificationActorDto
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
mixin _$NotificationDto {

 String get id; String get type; String get title; String get body;@JsonKey(fromJson: _actorOrNull) NotificationActorDto? get actor; int get groupedCount; NotificationTargetDto get target; DateTime? get readAt; DateTime get createdAt;
/// Create a copy of NotificationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationDtoCopyWith<NotificationDto> get copyWith => _$NotificationDtoCopyWithImpl<NotificationDto>(this as NotificationDto, _$identity);

  /// Serializes this NotificationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.actor, _this.actor) || other.actor == _this.actor)&&(identical(other.groupedCount, _this.groupedCount) || other.groupedCount == _this.groupedCount)&&(identical(other.target, _this.target) || other.target == _this.target)&&(identical(other.readAt, _this.readAt) || other.readAt == _this.readAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationDto;
  return Object.hash(runtimeType,_this.id,_this.type,_this.title,_this.body,_this.actor,_this.groupedCount,_this.target,_this.readAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as NotificationDto;
  return 'NotificationDto(id: ${_this.id}, type: ${_this.type}, title: ${_this.title}, body: ${_this.body}, actor: ${_this.actor}, groupedCount: ${_this.groupedCount}, target: ${_this.target}, readAt: ${_this.readAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $NotificationDtoCopyWith<$Res>  {
  factory $NotificationDtoCopyWith(NotificationDto value, $Res Function(NotificationDto) _then) = _$NotificationDtoCopyWithImpl;
@useResult
$Res call({
 String id, String type, String title, String body,@JsonKey(fromJson: _actorOrNull) NotificationActorDto? actor, int groupedCount, NotificationTargetDto target, DateTime? readAt, DateTime createdAt
});


$NotificationActorDtoCopyWith<$Res>? get actor;$NotificationTargetDtoCopyWith<$Res> get target;

}
/// @nodoc
class _$NotificationDtoCopyWithImpl<$Res>
    implements $NotificationDtoCopyWith<$Res> {
  _$NotificationDtoCopyWithImpl(this._self, this._then);

  final NotificationDto _self;
  final $Res Function(NotificationDto) _then;

/// Create a copy of NotificationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? title = null,Object? body = null,Object? actor = freezed,Object? groupedCount = null,Object? target = null,Object? readAt = freezed,Object? createdAt = null,}) {
  return _then(NotificationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,actor: freezed == actor ? _self.actor : actor // ignore: cast_nullable_to_non_nullable
as NotificationActorDto?,groupedCount: null == groupedCount ? _self.groupedCount : groupedCount // ignore: cast_nullable_to_non_nullable
as int,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as NotificationTargetDto,readAt: freezed == readAt ? _self.readAt : readAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of NotificationDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationActorDtoCopyWith<$Res>? get actor {
    if (_self.actor == null) {
    return null;
  }

  return $NotificationActorDtoCopyWith<$Res>(_self.actor!, (value) {
    return _then(_self.copyWith(actor: value));
  });
}/// Create a copy of NotificationDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationTargetDtoCopyWith<$Res> get target {
  
  return $NotificationTargetDtoCopyWith<$Res>(_self.target, (value) {
    return _then(_self.copyWith(target: value));
  });
}
}


/// Adds pattern-matching-related methods to [NotificationDto].
extension NotificationDtoPatterns on NotificationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationDto value)  $default,){
final _that = this;
switch (_that) {
case _NotificationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationDto value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String type,  String title,  String body, @JsonKey(fromJson: _actorOrNull)  NotificationActorDto? actor,  int groupedCount,  NotificationTargetDto target,  DateTime? readAt,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationDto() when $default != null:
return $default(_that.id,_that.type,_that.title,_that.body,_that.actor,_that.groupedCount,_that.target,_that.readAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String type,  String title,  String body, @JsonKey(fromJson: _actorOrNull)  NotificationActorDto? actor,  int groupedCount,  NotificationTargetDto target,  DateTime? readAt,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _NotificationDto():
return $default(_that.id,_that.type,_that.title,_that.body,_that.actor,_that.groupedCount,_that.target,_that.readAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String type,  String title,  String body, @JsonKey(fromJson: _actorOrNull)  NotificationActorDto? actor,  int groupedCount,  NotificationTargetDto target,  DateTime? readAt,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _NotificationDto() when $default != null:
return $default(_that.id,_that.type,_that.title,_that.body,_that.actor,_that.groupedCount,_that.target,_that.readAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NotificationDto implements NotificationDto {
  const _NotificationDto({required this.id, required this.type, required this.title, required this.body, @JsonKey(fromJson: _actorOrNull) this.actor, required this.groupedCount, required this.target, this.readAt, required this.createdAt});
  factory _NotificationDto.fromJson(Map<String, dynamic> json) => _$NotificationDtoFromJson(json);

@override final  String id;
@override final  String type;
@override final  String title;
@override final  String body;
@override@JsonKey(fromJson: _actorOrNull) final  NotificationActorDto? actor;
@override final  int groupedCount;
@override final  NotificationTargetDto target;
@override final  DateTime? readAt;
@override final  DateTime createdAt;

/// Create a copy of NotificationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationDtoCopyWith<_NotificationDto> get copyWith => __$NotificationDtoCopyWithImpl<_NotificationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationDto&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.actor, actor) || other.actor == actor)&&(identical(other.groupedCount, groupedCount) || other.groupedCount == groupedCount)&&(identical(other.target, target) || other.target == target)&&(identical(other.readAt, readAt) || other.readAt == readAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,title,body,actor,groupedCount,target,readAt,createdAt);
}

@override
String toString() {
    return 'NotificationDto(id: $id, type: $type, title: $title, body: $body, actor: $actor, groupedCount: $groupedCount, target: $target, readAt: $readAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$NotificationDtoCopyWith<$Res> implements $NotificationDtoCopyWith<$Res> {
  factory _$NotificationDtoCopyWith(_NotificationDto value, $Res Function(_NotificationDto) _then) = __$NotificationDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String type, String title, String body,@JsonKey(fromJson: _actorOrNull) NotificationActorDto? actor, int groupedCount, NotificationTargetDto target, DateTime? readAt, DateTime createdAt
});


@override $NotificationActorDtoCopyWith<$Res>? get actor;@override $NotificationTargetDtoCopyWith<$Res> get target;

}
/// @nodoc
class __$NotificationDtoCopyWithImpl<$Res>
    implements _$NotificationDtoCopyWith<$Res> {
  __$NotificationDtoCopyWithImpl(this._self, this._then);

  final _NotificationDto _self;
  final $Res Function(_NotificationDto) _then;

/// Create a copy of NotificationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? title = null,Object? body = null,Object? actor = freezed,Object? groupedCount = null,Object? target = null,Object? readAt = freezed,Object? createdAt = null,}) {
  return _then(_NotificationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,actor: freezed == actor ? _self.actor : actor // ignore: cast_nullable_to_non_nullable
as NotificationActorDto?,groupedCount: null == groupedCount ? _self.groupedCount : groupedCount // ignore: cast_nullable_to_non_nullable
as int,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as NotificationTargetDto,readAt: freezed == readAt ? _self.readAt : readAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of NotificationDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationActorDtoCopyWith<$Res>? get actor {
    if (_self.actor == null) {
    return null;
  }

  return $NotificationActorDtoCopyWith<$Res>(_self.actor!, (value) {
    return _then(_self.copyWith(actor: value));
  });
}/// Create a copy of NotificationDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationTargetDtoCopyWith<$Res> get target {
  
  return $NotificationTargetDtoCopyWith<$Res>(_self.target, (value) {
    return _then(_self.copyWith(target: value));
  });
}
}

// dart format on
