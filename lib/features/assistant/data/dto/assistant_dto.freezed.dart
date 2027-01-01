// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'assistant_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AssistantReplyRefDto {

 String get id;
/// Create a copy of AssistantReplyRefDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssistantReplyRefDtoCopyWith<AssistantReplyRefDto> get copyWith => _$AssistantReplyRefDtoCopyWithImpl<AssistantReplyRefDto>(this as AssistantReplyRefDto, _$identity);

  /// Serializes this AssistantReplyRefDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AssistantReplyRefDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AssistantReplyRefDto&&(identical(other.id, _this.id) || other.id == _this.id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AssistantReplyRefDto;
  return Object.hash(runtimeType,_this.id);
}

@override
String toString() {
  final _this = this as AssistantReplyRefDto;
  return 'AssistantReplyRefDto(id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $AssistantReplyRefDtoCopyWith<$Res>  {
  factory $AssistantReplyRefDtoCopyWith(AssistantReplyRefDto value, $Res Function(AssistantReplyRefDto) _then) = _$AssistantReplyRefDtoCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class _$AssistantReplyRefDtoCopyWithImpl<$Res>
    implements $AssistantReplyRefDtoCopyWith<$Res> {
  _$AssistantReplyRefDtoCopyWithImpl(this._self, this._then);

  final AssistantReplyRefDto _self;
  final $Res Function(AssistantReplyRefDto) _then;

/// Create a copy of AssistantReplyRefDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,}) {
  return _then(AssistantReplyRefDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AssistantReplyRefDto].
extension AssistantReplyRefDtoPatterns on AssistantReplyRefDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AssistantReplyRefDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AssistantReplyRefDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AssistantReplyRefDto value)  $default,){
final _that = this;
switch (_that) {
case _AssistantReplyRefDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AssistantReplyRefDto value)?  $default,){
final _that = this;
switch (_that) {
case _AssistantReplyRefDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AssistantReplyRefDto() when $default != null:
return $default(_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id)  $default,) {final _that = this;
switch (_that) {
case _AssistantReplyRefDto():
return $default(_that.id);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id)?  $default,) {final _that = this;
switch (_that) {
case _AssistantReplyRefDto() when $default != null:
return $default(_that.id);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AssistantReplyRefDto implements AssistantReplyRefDto {
  const _AssistantReplyRefDto({required this.id});
  factory _AssistantReplyRefDto.fromJson(Map<String, dynamic> json) => _$AssistantReplyRefDtoFromJson(json);

@override final  String id;

/// Create a copy of AssistantReplyRefDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssistantReplyRefDtoCopyWith<_AssistantReplyRefDto> get copyWith => __$AssistantReplyRefDtoCopyWithImpl<_AssistantReplyRefDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AssistantReplyRefDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AssistantReplyRefDto&&(identical(other.id, id) || other.id == id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id);
}

@override
String toString() {
    return 'AssistantReplyRefDto(id: $id)';
}


}

/// @nodoc
abstract mixin class _$AssistantReplyRefDtoCopyWith<$Res> implements $AssistantReplyRefDtoCopyWith<$Res> {
  factory _$AssistantReplyRefDtoCopyWith(_AssistantReplyRefDto value, $Res Function(_AssistantReplyRefDto) _then) = __$AssistantReplyRefDtoCopyWithImpl;
@override @useResult
$Res call({
 String id
});




}
/// @nodoc
class __$AssistantReplyRefDtoCopyWithImpl<$Res>
    implements _$AssistantReplyRefDtoCopyWith<$Res> {
  __$AssistantReplyRefDtoCopyWithImpl(this._self, this._then);

  final _AssistantReplyRefDto _self;
  final $Res Function(_AssistantReplyRefDto) _then;

/// Create a copy of AssistantReplyRefDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(_AssistantReplyRefDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AssistantSendDto {

 String get conversationId; String get userMessageId; AssistantReplyRefDto get reply;
/// Create a copy of AssistantSendDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssistantSendDtoCopyWith<AssistantSendDto> get copyWith => _$AssistantSendDtoCopyWithImpl<AssistantSendDto>(this as AssistantSendDto, _$identity);

  /// Serializes this AssistantSendDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AssistantSendDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AssistantSendDto&&(identical(other.conversationId, _this.conversationId) || other.conversationId == _this.conversationId)&&(identical(other.userMessageId, _this.userMessageId) || other.userMessageId == _this.userMessageId)&&(identical(other.reply, _this.reply) || other.reply == _this.reply));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AssistantSendDto;
  return Object.hash(runtimeType,_this.conversationId,_this.userMessageId,_this.reply);
}

@override
String toString() {
  final _this = this as AssistantSendDto;
  return 'AssistantSendDto(conversationId: ${_this.conversationId}, userMessageId: ${_this.userMessageId}, reply: ${_this.reply})';
}


}

/// @nodoc
abstract mixin class $AssistantSendDtoCopyWith<$Res>  {
  factory $AssistantSendDtoCopyWith(AssistantSendDto value, $Res Function(AssistantSendDto) _then) = _$AssistantSendDtoCopyWithImpl;
@useResult
$Res call({
 String conversationId, String userMessageId, AssistantReplyRefDto reply
});


$AssistantReplyRefDtoCopyWith<$Res> get reply;

}
/// @nodoc
class _$AssistantSendDtoCopyWithImpl<$Res>
    implements $AssistantSendDtoCopyWith<$Res> {
  _$AssistantSendDtoCopyWithImpl(this._self, this._then);

  final AssistantSendDto _self;
  final $Res Function(AssistantSendDto) _then;

/// Create a copy of AssistantSendDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? conversationId = null,Object? userMessageId = null,Object? reply = null,}) {
  return _then(AssistantSendDto(
conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,userMessageId: null == userMessageId ? _self.userMessageId : userMessageId // ignore: cast_nullable_to_non_nullable
as String,reply: null == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as AssistantReplyRefDto,
  ));
}
/// Create a copy of AssistantSendDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AssistantReplyRefDtoCopyWith<$Res> get reply {
  
  return $AssistantReplyRefDtoCopyWith<$Res>(_self.reply, (value) {
    return _then(_self.copyWith(reply: value));
  });
}
}


/// Adds pattern-matching-related methods to [AssistantSendDto].
extension AssistantSendDtoPatterns on AssistantSendDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AssistantSendDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AssistantSendDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AssistantSendDto value)  $default,){
final _that = this;
switch (_that) {
case _AssistantSendDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AssistantSendDto value)?  $default,){
final _that = this;
switch (_that) {
case _AssistantSendDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String conversationId,  String userMessageId,  AssistantReplyRefDto reply)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AssistantSendDto() when $default != null:
return $default(_that.conversationId,_that.userMessageId,_that.reply);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String conversationId,  String userMessageId,  AssistantReplyRefDto reply)  $default,) {final _that = this;
switch (_that) {
case _AssistantSendDto():
return $default(_that.conversationId,_that.userMessageId,_that.reply);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String conversationId,  String userMessageId,  AssistantReplyRefDto reply)?  $default,) {final _that = this;
switch (_that) {
case _AssistantSendDto() when $default != null:
return $default(_that.conversationId,_that.userMessageId,_that.reply);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AssistantSendDto implements AssistantSendDto {
  const _AssistantSendDto({required this.conversationId, required this.userMessageId, required this.reply});
  factory _AssistantSendDto.fromJson(Map<String, dynamic> json) => _$AssistantSendDtoFromJson(json);

@override final  String conversationId;
@override final  String userMessageId;
@override final  AssistantReplyRefDto reply;

/// Create a copy of AssistantSendDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssistantSendDtoCopyWith<_AssistantSendDto> get copyWith => __$AssistantSendDtoCopyWithImpl<_AssistantSendDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AssistantSendDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AssistantSendDto&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId)&&(identical(other.userMessageId, userMessageId) || other.userMessageId == userMessageId)&&(identical(other.reply, reply) || other.reply == reply));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,conversationId,userMessageId,reply);
}

@override
String toString() {
    return 'AssistantSendDto(conversationId: $conversationId, userMessageId: $userMessageId, reply: $reply)';
}


}

/// @nodoc
abstract mixin class _$AssistantSendDtoCopyWith<$Res> implements $AssistantSendDtoCopyWith<$Res> {
  factory _$AssistantSendDtoCopyWith(_AssistantSendDto value, $Res Function(_AssistantSendDto) _then) = __$AssistantSendDtoCopyWithImpl;
@override @useResult
$Res call({
 String conversationId, String userMessageId, AssistantReplyRefDto reply
});


@override $AssistantReplyRefDtoCopyWith<$Res> get reply;

}
/// @nodoc
class __$AssistantSendDtoCopyWithImpl<$Res>
    implements _$AssistantSendDtoCopyWith<$Res> {
  __$AssistantSendDtoCopyWithImpl(this._self, this._then);

  final _AssistantSendDto _self;
  final $Res Function(_AssistantSendDto) _then;

/// Create a copy of AssistantSendDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? conversationId = null,Object? userMessageId = null,Object? reply = null,}) {
  return _then(_AssistantSendDto(
conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,userMessageId: null == userMessageId ? _self.userMessageId : userMessageId // ignore: cast_nullable_to_non_nullable
as String,reply: null == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as AssistantReplyRefDto,
  ));
}

/// Create a copy of AssistantSendDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AssistantReplyRefDtoCopyWith<$Res> get reply {
  
  return $AssistantReplyRefDtoCopyWith<$Res>(_self.reply, (value) {
    return _then(_self.copyWith(reply: value));
  });
}
}


/// @nodoc
mixin _$SuggestedPlaceDto {

 String? get id; String? get name; String? get type;/// Có URL ký, không ghi ra JSON.
@JsonKey(includeToJson: false) Object? get coverPhoto;
/// Create a copy of SuggestedPlaceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SuggestedPlaceDtoCopyWith<SuggestedPlaceDto> get copyWith => _$SuggestedPlaceDtoCopyWithImpl<SuggestedPlaceDto>(this as SuggestedPlaceDto, _$identity);

  /// Serializes this SuggestedPlaceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SuggestedPlaceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SuggestedPlaceDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type)&&const DeepCollectionEquality().equals(other.coverPhoto, _this.coverPhoto));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SuggestedPlaceDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.type,const DeepCollectionEquality().hash(_this.coverPhoto));
}

@override
String toString() {
  final _this = this as SuggestedPlaceDto;
  return 'SuggestedPlaceDto(id: ${_this.id}, name: ${_this.name}, type: ${_this.type}, coverPhoto: ${_this.coverPhoto})';
}


}

/// @nodoc
abstract mixin class $SuggestedPlaceDtoCopyWith<$Res>  {
  factory $SuggestedPlaceDtoCopyWith(SuggestedPlaceDto value, $Res Function(SuggestedPlaceDto) _then) = _$SuggestedPlaceDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? name, String? type,@JsonKey(includeToJson: false) Object? coverPhoto
});




}
/// @nodoc
class _$SuggestedPlaceDtoCopyWithImpl<$Res>
    implements $SuggestedPlaceDtoCopyWith<$Res> {
  _$SuggestedPlaceDtoCopyWithImpl(this._self, this._then);

  final SuggestedPlaceDto _self;
  final $Res Function(SuggestedPlaceDto) _then;

/// Create a copy of SuggestedPlaceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? type = freezed,Object? coverPhoto = freezed,}) {
  return _then(SuggestedPlaceDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,coverPhoto: freezed == coverPhoto ? _self.coverPhoto : coverPhoto ,
  ));
}

}


/// Adds pattern-matching-related methods to [SuggestedPlaceDto].
extension SuggestedPlaceDtoPatterns on SuggestedPlaceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SuggestedPlaceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SuggestedPlaceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SuggestedPlaceDto value)  $default,){
final _that = this;
switch (_that) {
case _SuggestedPlaceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SuggestedPlaceDto value)?  $default,){
final _that = this;
switch (_that) {
case _SuggestedPlaceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? name,  String? type, @JsonKey(includeToJson: false)  Object? coverPhoto)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SuggestedPlaceDto() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.coverPhoto);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? name,  String? type, @JsonKey(includeToJson: false)  Object? coverPhoto)  $default,) {final _that = this;
switch (_that) {
case _SuggestedPlaceDto():
return $default(_that.id,_that.name,_that.type,_that.coverPhoto);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? name,  String? type, @JsonKey(includeToJson: false)  Object? coverPhoto)?  $default,) {final _that = this;
switch (_that) {
case _SuggestedPlaceDto() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.coverPhoto);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SuggestedPlaceDto implements SuggestedPlaceDto {
  const _SuggestedPlaceDto({this.id, this.name, this.type, @JsonKey(includeToJson: false) this.coverPhoto});
  factory _SuggestedPlaceDto.fromJson(Map<String, dynamic> json) => _$SuggestedPlaceDtoFromJson(json);

@override final  String? id;
@override final  String? name;
@override final  String? type;
/// Có URL ký, không ghi ra JSON.
@override@JsonKey(includeToJson: false) final  Object? coverPhoto;

/// Create a copy of SuggestedPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SuggestedPlaceDtoCopyWith<_SuggestedPlaceDto> get copyWith => __$SuggestedPlaceDtoCopyWithImpl<_SuggestedPlaceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SuggestedPlaceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SuggestedPlaceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&const DeepCollectionEquality().equals(other.coverPhoto, coverPhoto));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,type,const DeepCollectionEquality().hash(coverPhoto));
}

@override
String toString() {
    return 'SuggestedPlaceDto(id: $id, name: $name, type: $type, coverPhoto: $coverPhoto)';
}


}

/// @nodoc
abstract mixin class _$SuggestedPlaceDtoCopyWith<$Res> implements $SuggestedPlaceDtoCopyWith<$Res> {
  factory _$SuggestedPlaceDtoCopyWith(_SuggestedPlaceDto value, $Res Function(_SuggestedPlaceDto) _then) = __$SuggestedPlaceDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? name, String? type,@JsonKey(includeToJson: false) Object? coverPhoto
});




}
/// @nodoc
class __$SuggestedPlaceDtoCopyWithImpl<$Res>
    implements _$SuggestedPlaceDtoCopyWith<$Res> {
  __$SuggestedPlaceDtoCopyWithImpl(this._self, this._then);

  final _SuggestedPlaceDto _self;
  final $Res Function(_SuggestedPlaceDto) _then;

/// Create a copy of SuggestedPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? type = freezed,Object? coverPhoto = freezed,}) {
  return _then(_SuggestedPlaceDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,coverPhoto: freezed == coverPhoto ? _self.coverPhoto : coverPhoto ,
  ));
}


}


/// @nodoc
mixin _$PlaceSuggestionDto {

 SuggestedPlaceDto? get place; String? get destinationName; String? get reason;
/// Create a copy of PlaceSuggestionDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceSuggestionDtoCopyWith<PlaceSuggestionDto> get copyWith => _$PlaceSuggestionDtoCopyWithImpl<PlaceSuggestionDto>(this as PlaceSuggestionDto, _$identity);

  /// Serializes this PlaceSuggestionDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlaceSuggestionDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceSuggestionDto&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.destinationName, _this.destinationName) || other.destinationName == _this.destinationName)&&(identical(other.reason, _this.reason) || other.reason == _this.reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlaceSuggestionDto;
  return Object.hash(runtimeType,_this.place,_this.destinationName,_this.reason);
}

@override
String toString() {
  final _this = this as PlaceSuggestionDto;
  return 'PlaceSuggestionDto(place: ${_this.place}, destinationName: ${_this.destinationName}, reason: ${_this.reason})';
}


}

/// @nodoc
abstract mixin class $PlaceSuggestionDtoCopyWith<$Res>  {
  factory $PlaceSuggestionDtoCopyWith(PlaceSuggestionDto value, $Res Function(PlaceSuggestionDto) _then) = _$PlaceSuggestionDtoCopyWithImpl;
@useResult
$Res call({
 SuggestedPlaceDto? place, String? destinationName, String? reason
});


$SuggestedPlaceDtoCopyWith<$Res>? get place;

}
/// @nodoc
class _$PlaceSuggestionDtoCopyWithImpl<$Res>
    implements $PlaceSuggestionDtoCopyWith<$Res> {
  _$PlaceSuggestionDtoCopyWithImpl(this._self, this._then);

  final PlaceSuggestionDto _self;
  final $Res Function(PlaceSuggestionDto) _then;

/// Create a copy of PlaceSuggestionDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? place = freezed,Object? destinationName = freezed,Object? reason = freezed,}) {
  return _then(PlaceSuggestionDto(
place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as SuggestedPlaceDto?,destinationName: freezed == destinationName ? _self.destinationName : destinationName // ignore: cast_nullable_to_non_nullable
as String?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of PlaceSuggestionDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SuggestedPlaceDtoCopyWith<$Res>? get place {
    if (_self.place == null) {
    return null;
  }

  return $SuggestedPlaceDtoCopyWith<$Res>(_self.place!, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlaceSuggestionDto].
extension PlaceSuggestionDtoPatterns on PlaceSuggestionDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaceSuggestionDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaceSuggestionDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaceSuggestionDto value)  $default,){
final _that = this;
switch (_that) {
case _PlaceSuggestionDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaceSuggestionDto value)?  $default,){
final _that = this;
switch (_that) {
case _PlaceSuggestionDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SuggestedPlaceDto? place,  String? destinationName,  String? reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaceSuggestionDto() when $default != null:
return $default(_that.place,_that.destinationName,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SuggestedPlaceDto? place,  String? destinationName,  String? reason)  $default,) {final _that = this;
switch (_that) {
case _PlaceSuggestionDto():
return $default(_that.place,_that.destinationName,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SuggestedPlaceDto? place,  String? destinationName,  String? reason)?  $default,) {final _that = this;
switch (_that) {
case _PlaceSuggestionDto() when $default != null:
return $default(_that.place,_that.destinationName,_that.reason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlaceSuggestionDto implements PlaceSuggestionDto {
  const _PlaceSuggestionDto({this.place, this.destinationName, this.reason});
  factory _PlaceSuggestionDto.fromJson(Map<String, dynamic> json) => _$PlaceSuggestionDtoFromJson(json);

@override final  SuggestedPlaceDto? place;
@override final  String? destinationName;
@override final  String? reason;

/// Create a copy of PlaceSuggestionDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceSuggestionDtoCopyWith<_PlaceSuggestionDto> get copyWith => __$PlaceSuggestionDtoCopyWithImpl<_PlaceSuggestionDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlaceSuggestionDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceSuggestionDto&&(identical(other.place, place) || other.place == place)&&(identical(other.destinationName, destinationName) || other.destinationName == destinationName)&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,place,destinationName,reason);
}

@override
String toString() {
    return 'PlaceSuggestionDto(place: $place, destinationName: $destinationName, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$PlaceSuggestionDtoCopyWith<$Res> implements $PlaceSuggestionDtoCopyWith<$Res> {
  factory _$PlaceSuggestionDtoCopyWith(_PlaceSuggestionDto value, $Res Function(_PlaceSuggestionDto) _then) = __$PlaceSuggestionDtoCopyWithImpl;
@override @useResult
$Res call({
 SuggestedPlaceDto? place, String? destinationName, String? reason
});


@override $SuggestedPlaceDtoCopyWith<$Res>? get place;

}
/// @nodoc
class __$PlaceSuggestionDtoCopyWithImpl<$Res>
    implements _$PlaceSuggestionDtoCopyWith<$Res> {
  __$PlaceSuggestionDtoCopyWithImpl(this._self, this._then);

  final _PlaceSuggestionDto _self;
  final $Res Function(_PlaceSuggestionDto) _then;

/// Create a copy of PlaceSuggestionDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? place = freezed,Object? destinationName = freezed,Object? reason = freezed,}) {
  return _then(_PlaceSuggestionDto(
place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as SuggestedPlaceDto?,destinationName: freezed == destinationName ? _self.destinationName : destinationName // ignore: cast_nullable_to_non_nullable
as String?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of PlaceSuggestionDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SuggestedPlaceDtoCopyWith<$Res>? get place {
    if (_self.place == null) {
    return null;
  }

  return $SuggestedPlaceDtoCopyWith<$Res>(_self.place!, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}


/// @nodoc
mixin _$AssistantMessageDto {

 String get id; String get conversationId; String? get role; String get status; String? get unsupportedReason; String? get text; List<PlaceSuggestionDto> get placeSuggestions; Object? get proposal; Object? get tripDraft;
/// Create a copy of AssistantMessageDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssistantMessageDtoCopyWith<AssistantMessageDto> get copyWith => _$AssistantMessageDtoCopyWithImpl<AssistantMessageDto>(this as AssistantMessageDto, _$identity);

  /// Serializes this AssistantMessageDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AssistantMessageDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AssistantMessageDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.conversationId, _this.conversationId) || other.conversationId == _this.conversationId)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.unsupportedReason, _this.unsupportedReason) || other.unsupportedReason == _this.unsupportedReason)&&(identical(other.text, _this.text) || other.text == _this.text)&&const DeepCollectionEquality().equals(other.placeSuggestions, _this.placeSuggestions)&&const DeepCollectionEquality().equals(other.proposal, _this.proposal)&&const DeepCollectionEquality().equals(other.tripDraft, _this.tripDraft));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AssistantMessageDto;
  return Object.hash(runtimeType,_this.id,_this.conversationId,_this.role,_this.status,_this.unsupportedReason,_this.text,const DeepCollectionEquality().hash(_this.placeSuggestions),const DeepCollectionEquality().hash(_this.proposal),const DeepCollectionEquality().hash(_this.tripDraft));
}

@override
String toString() {
  final _this = this as AssistantMessageDto;
  return 'AssistantMessageDto(id: ${_this.id}, conversationId: ${_this.conversationId}, role: ${_this.role}, status: ${_this.status}, unsupportedReason: ${_this.unsupportedReason}, text: ${_this.text}, placeSuggestions: ${_this.placeSuggestions}, proposal: ${_this.proposal}, tripDraft: ${_this.tripDraft})';
}


}

/// @nodoc
abstract mixin class $AssistantMessageDtoCopyWith<$Res>  {
  factory $AssistantMessageDtoCopyWith(AssistantMessageDto value, $Res Function(AssistantMessageDto) _then) = _$AssistantMessageDtoCopyWithImpl;
@useResult
$Res call({
 String id, String conversationId, String? role, String status, String? unsupportedReason, String? text, List<PlaceSuggestionDto> placeSuggestions, Object? proposal, Object? tripDraft
});




}
/// @nodoc
class _$AssistantMessageDtoCopyWithImpl<$Res>
    implements $AssistantMessageDtoCopyWith<$Res> {
  _$AssistantMessageDtoCopyWithImpl(this._self, this._then);

  final AssistantMessageDto _self;
  final $Res Function(AssistantMessageDto) _then;

/// Create a copy of AssistantMessageDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? conversationId = null,Object? role = freezed,Object? status = null,Object? unsupportedReason = freezed,Object? text = freezed,Object? placeSuggestions = null,Object? proposal = freezed,Object? tripDraft = freezed,}) {
  return _then(AssistantMessageDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,unsupportedReason: freezed == unsupportedReason ? _self.unsupportedReason : unsupportedReason // ignore: cast_nullable_to_non_nullable
as String?,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,placeSuggestions: null == placeSuggestions ? _self.placeSuggestions : placeSuggestions // ignore: cast_nullable_to_non_nullable
as List<PlaceSuggestionDto>,proposal: freezed == proposal ? _self.proposal : proposal ,tripDraft: freezed == tripDraft ? _self.tripDraft : tripDraft ,
  ));
}

}


/// Adds pattern-matching-related methods to [AssistantMessageDto].
extension AssistantMessageDtoPatterns on AssistantMessageDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AssistantMessageDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AssistantMessageDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AssistantMessageDto value)  $default,){
final _that = this;
switch (_that) {
case _AssistantMessageDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AssistantMessageDto value)?  $default,){
final _that = this;
switch (_that) {
case _AssistantMessageDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String conversationId,  String? role,  String status,  String? unsupportedReason,  String? text,  List<PlaceSuggestionDto> placeSuggestions,  Object? proposal,  Object? tripDraft)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AssistantMessageDto() when $default != null:
return $default(_that.id,_that.conversationId,_that.role,_that.status,_that.unsupportedReason,_that.text,_that.placeSuggestions,_that.proposal,_that.tripDraft);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String conversationId,  String? role,  String status,  String? unsupportedReason,  String? text,  List<PlaceSuggestionDto> placeSuggestions,  Object? proposal,  Object? tripDraft)  $default,) {final _that = this;
switch (_that) {
case _AssistantMessageDto():
return $default(_that.id,_that.conversationId,_that.role,_that.status,_that.unsupportedReason,_that.text,_that.placeSuggestions,_that.proposal,_that.tripDraft);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String conversationId,  String? role,  String status,  String? unsupportedReason,  String? text,  List<PlaceSuggestionDto> placeSuggestions,  Object? proposal,  Object? tripDraft)?  $default,) {final _that = this;
switch (_that) {
case _AssistantMessageDto() when $default != null:
return $default(_that.id,_that.conversationId,_that.role,_that.status,_that.unsupportedReason,_that.text,_that.placeSuggestions,_that.proposal,_that.tripDraft);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AssistantMessageDto implements AssistantMessageDto {
  const _AssistantMessageDto({required this.id, required this.conversationId, this.role, required this.status, this.unsupportedReason, this.text,  List<PlaceSuggestionDto> placeSuggestions = const <PlaceSuggestionDto>[], this.proposal, this.tripDraft}): _placeSuggestions = placeSuggestions;
  factory _AssistantMessageDto.fromJson(Map<String, dynamic> json) => _$AssistantMessageDtoFromJson(json);

@override final  String id;
@override final  String conversationId;
@override final  String? role;
@override final  String status;
@override final  String? unsupportedReason;
@override final  String? text;
 final  List<PlaceSuggestionDto> _placeSuggestions;
@override@JsonKey() List<PlaceSuggestionDto> get placeSuggestions {
  if (_placeSuggestions is EqualUnmodifiableListView) return _placeSuggestions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_placeSuggestions);
}

@override final  Object? proposal;
@override final  Object? tripDraft;

/// Create a copy of AssistantMessageDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssistantMessageDtoCopyWith<_AssistantMessageDto> get copyWith => __$AssistantMessageDtoCopyWithImpl<_AssistantMessageDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AssistantMessageDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AssistantMessageDto&&(identical(other.id, id) || other.id == id)&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId)&&(identical(other.role, role) || other.role == role)&&(identical(other.status, status) || other.status == status)&&(identical(other.unsupportedReason, unsupportedReason) || other.unsupportedReason == unsupportedReason)&&(identical(other.text, text) || other.text == text)&&const DeepCollectionEquality().equals(other.placeSuggestions, _placeSuggestions)&&const DeepCollectionEquality().equals(other.proposal, proposal)&&const DeepCollectionEquality().equals(other.tripDraft, tripDraft));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,conversationId,role,status,unsupportedReason,text,const DeepCollectionEquality().hash(_placeSuggestions),const DeepCollectionEquality().hash(proposal),const DeepCollectionEquality().hash(tripDraft));
}

@override
String toString() {
    return 'AssistantMessageDto(id: $id, conversationId: $conversationId, role: $role, status: $status, unsupportedReason: $unsupportedReason, text: $text, placeSuggestions: $placeSuggestions, proposal: $proposal, tripDraft: $tripDraft)';
}


}

/// @nodoc
abstract mixin class _$AssistantMessageDtoCopyWith<$Res> implements $AssistantMessageDtoCopyWith<$Res> {
  factory _$AssistantMessageDtoCopyWith(_AssistantMessageDto value, $Res Function(_AssistantMessageDto) _then) = __$AssistantMessageDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String conversationId, String? role, String status, String? unsupportedReason, String? text, List<PlaceSuggestionDto> placeSuggestions, Object? proposal, Object? tripDraft
});




}
/// @nodoc
class __$AssistantMessageDtoCopyWithImpl<$Res>
    implements _$AssistantMessageDtoCopyWith<$Res> {
  __$AssistantMessageDtoCopyWithImpl(this._self, this._then);

  final _AssistantMessageDto _self;
  final $Res Function(_AssistantMessageDto) _then;

/// Create a copy of AssistantMessageDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? conversationId = null,Object? role = freezed,Object? status = null,Object? unsupportedReason = freezed,Object? text = freezed,Object? placeSuggestions = null,Object? proposal = freezed,Object? tripDraft = freezed,}) {
  return _then(_AssistantMessageDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,unsupportedReason: freezed == unsupportedReason ? _self.unsupportedReason : unsupportedReason // ignore: cast_nullable_to_non_nullable
as String?,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,placeSuggestions: null == placeSuggestions ? _self._placeSuggestions : placeSuggestions // ignore: cast_nullable_to_non_nullable
as List<PlaceSuggestionDto>,proposal: freezed == proposal ? _self.proposal : proposal ,tripDraft: freezed == tripDraft ? _self.tripDraft : tripDraft ,
  ));
}


}


/// @nodoc
mixin _$AssistantHistoryDto {

 String? get conversationId; String? get greeting; List<AssistantMessageDto> get messages; bool get hasMore;
/// Create a copy of AssistantHistoryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssistantHistoryDtoCopyWith<AssistantHistoryDto> get copyWith => _$AssistantHistoryDtoCopyWithImpl<AssistantHistoryDto>(this as AssistantHistoryDto, _$identity);

  /// Serializes this AssistantHistoryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AssistantHistoryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AssistantHistoryDto&&(identical(other.conversationId, _this.conversationId) || other.conversationId == _this.conversationId)&&(identical(other.greeting, _this.greeting) || other.greeting == _this.greeting)&&const DeepCollectionEquality().equals(other.messages, _this.messages)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AssistantHistoryDto;
  return Object.hash(runtimeType,_this.conversationId,_this.greeting,const DeepCollectionEquality().hash(_this.messages),_this.hasMore);
}

@override
String toString() {
  final _this = this as AssistantHistoryDto;
  return 'AssistantHistoryDto(conversationId: ${_this.conversationId}, greeting: ${_this.greeting}, messages: ${_this.messages}, hasMore: ${_this.hasMore})';
}


}

/// @nodoc
abstract mixin class $AssistantHistoryDtoCopyWith<$Res>  {
  factory $AssistantHistoryDtoCopyWith(AssistantHistoryDto value, $Res Function(AssistantHistoryDto) _then) = _$AssistantHistoryDtoCopyWithImpl;
@useResult
$Res call({
 String? conversationId, String? greeting, List<AssistantMessageDto> messages, bool hasMore
});




}
/// @nodoc
class _$AssistantHistoryDtoCopyWithImpl<$Res>
    implements $AssistantHistoryDtoCopyWith<$Res> {
  _$AssistantHistoryDtoCopyWithImpl(this._self, this._then);

  final AssistantHistoryDto _self;
  final $Res Function(AssistantHistoryDto) _then;

/// Create a copy of AssistantHistoryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? conversationId = freezed,Object? greeting = freezed,Object? messages = null,Object? hasMore = null,}) {
  return _then(AssistantHistoryDto(
conversationId: freezed == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String?,greeting: freezed == greeting ? _self.greeting : greeting // ignore: cast_nullable_to_non_nullable
as String?,messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as List<AssistantMessageDto>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AssistantHistoryDto].
extension AssistantHistoryDtoPatterns on AssistantHistoryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AssistantHistoryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AssistantHistoryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AssistantHistoryDto value)  $default,){
final _that = this;
switch (_that) {
case _AssistantHistoryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AssistantHistoryDto value)?  $default,){
final _that = this;
switch (_that) {
case _AssistantHistoryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? conversationId,  String? greeting,  List<AssistantMessageDto> messages,  bool hasMore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AssistantHistoryDto() when $default != null:
return $default(_that.conversationId,_that.greeting,_that.messages,_that.hasMore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? conversationId,  String? greeting,  List<AssistantMessageDto> messages,  bool hasMore)  $default,) {final _that = this;
switch (_that) {
case _AssistantHistoryDto():
return $default(_that.conversationId,_that.greeting,_that.messages,_that.hasMore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? conversationId,  String? greeting,  List<AssistantMessageDto> messages,  bool hasMore)?  $default,) {final _that = this;
switch (_that) {
case _AssistantHistoryDto() when $default != null:
return $default(_that.conversationId,_that.greeting,_that.messages,_that.hasMore);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AssistantHistoryDto implements AssistantHistoryDto {
  const _AssistantHistoryDto({this.conversationId, this.greeting, required  List<AssistantMessageDto> messages, this.hasMore = false}): _messages = messages;
  factory _AssistantHistoryDto.fromJson(Map<String, dynamic> json) => _$AssistantHistoryDtoFromJson(json);

@override final  String? conversationId;
@override final  String? greeting;
 final  List<AssistantMessageDto> _messages;
@override List<AssistantMessageDto> get messages {
  if (_messages is EqualUnmodifiableListView) return _messages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_messages);
}

@override@JsonKey() final  bool hasMore;

/// Create a copy of AssistantHistoryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssistantHistoryDtoCopyWith<_AssistantHistoryDto> get copyWith => __$AssistantHistoryDtoCopyWithImpl<_AssistantHistoryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AssistantHistoryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AssistantHistoryDto&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId)&&(identical(other.greeting, greeting) || other.greeting == greeting)&&const DeepCollectionEquality().equals(other.messages, _messages)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,conversationId,greeting,const DeepCollectionEquality().hash(_messages),hasMore);
}

@override
String toString() {
    return 'AssistantHistoryDto(conversationId: $conversationId, greeting: $greeting, messages: $messages, hasMore: $hasMore)';
}


}

/// @nodoc
abstract mixin class _$AssistantHistoryDtoCopyWith<$Res> implements $AssistantHistoryDtoCopyWith<$Res> {
  factory _$AssistantHistoryDtoCopyWith(_AssistantHistoryDto value, $Res Function(_AssistantHistoryDto) _then) = __$AssistantHistoryDtoCopyWithImpl;
@override @useResult
$Res call({
 String? conversationId, String? greeting, List<AssistantMessageDto> messages, bool hasMore
});




}
/// @nodoc
class __$AssistantHistoryDtoCopyWithImpl<$Res>
    implements _$AssistantHistoryDtoCopyWith<$Res> {
  __$AssistantHistoryDtoCopyWithImpl(this._self, this._then);

  final _AssistantHistoryDto _self;
  final $Res Function(_AssistantHistoryDto) _then;

/// Create a copy of AssistantHistoryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? conversationId = freezed,Object? greeting = freezed,Object? messages = null,Object? hasMore = null,}) {
  return _then(_AssistantHistoryDto(
conversationId: freezed == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String?,greeting: freezed == greeting ? _self.greeting : greeting // ignore: cast_nullable_to_non_nullable
as String?,messages: null == messages ? _self._messages : messages // ignore: cast_nullable_to_non_nullable
as List<AssistantMessageDto>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$PlannedDestinationDto {

 String? get id; String? get name;
/// Create a copy of PlannedDestinationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlannedDestinationDtoCopyWith<PlannedDestinationDto> get copyWith => _$PlannedDestinationDtoCopyWithImpl<PlannedDestinationDto>(this as PlannedDestinationDto, _$identity);

  /// Serializes this PlannedDestinationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlannedDestinationDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlannedDestinationDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlannedDestinationDto;
  return Object.hash(runtimeType,_this.id,_this.name);
}

@override
String toString() {
  final _this = this as PlannedDestinationDto;
  return 'PlannedDestinationDto(id: ${_this.id}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $PlannedDestinationDtoCopyWith<$Res>  {
  factory $PlannedDestinationDtoCopyWith(PlannedDestinationDto value, $Res Function(PlannedDestinationDto) _then) = _$PlannedDestinationDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? name
});




}
/// @nodoc
class _$PlannedDestinationDtoCopyWithImpl<$Res>
    implements $PlannedDestinationDtoCopyWith<$Res> {
  _$PlannedDestinationDtoCopyWithImpl(this._self, this._then);

  final PlannedDestinationDto _self;
  final $Res Function(PlannedDestinationDto) _then;

/// Create a copy of PlannedDestinationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,}) {
  return _then(PlannedDestinationDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlannedDestinationDto].
extension PlannedDestinationDtoPatterns on PlannedDestinationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlannedDestinationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlannedDestinationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlannedDestinationDto value)  $default,){
final _that = this;
switch (_that) {
case _PlannedDestinationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlannedDestinationDto value)?  $default,){
final _that = this;
switch (_that) {
case _PlannedDestinationDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlannedDestinationDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? name)  $default,) {final _that = this;
switch (_that) {
case _PlannedDestinationDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? name)?  $default,) {final _that = this;
switch (_that) {
case _PlannedDestinationDto() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlannedDestinationDto implements PlannedDestinationDto {
  const _PlannedDestinationDto({this.id, this.name});
  factory _PlannedDestinationDto.fromJson(Map<String, dynamic> json) => _$PlannedDestinationDtoFromJson(json);

@override final  String? id;
@override final  String? name;

/// Create a copy of PlannedDestinationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlannedDestinationDtoCopyWith<_PlannedDestinationDto> get copyWith => __$PlannedDestinationDtoCopyWithImpl<_PlannedDestinationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlannedDestinationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlannedDestinationDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name);
}

@override
String toString() {
    return 'PlannedDestinationDto(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$PlannedDestinationDtoCopyWith<$Res> implements $PlannedDestinationDtoCopyWith<$Res> {
  factory _$PlannedDestinationDtoCopyWith(_PlannedDestinationDto value, $Res Function(_PlannedDestinationDto) _then) = __$PlannedDestinationDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? name
});




}
/// @nodoc
class __$PlannedDestinationDtoCopyWithImpl<$Res>
    implements _$PlannedDestinationDtoCopyWith<$Res> {
  __$PlannedDestinationDtoCopyWithImpl(this._self, this._then);

  final _PlannedDestinationDto _self;
  final $Res Function(_PlannedDestinationDto) _then;

/// Create a copy of PlannedDestinationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,}) {
  return _then(_PlannedDestinationDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$TripDraftDto {

 List<PlannedDestinationDto>? get destinations; String? get startDate; String? get endDate; int? get budgetVnd; String? get departureTime; String? get returnTime; int? get travelerCount; List<String>? get interests; String? get preferredTransport; String? get intercityTransport; bool? get isReady;
/// Create a copy of TripDraftDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripDraftDtoCopyWith<TripDraftDto> get copyWith => _$TripDraftDtoCopyWithImpl<TripDraftDto>(this as TripDraftDto, _$identity);

  /// Serializes this TripDraftDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripDraftDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripDraftDto&&const DeepCollectionEquality().equals(other.destinations, _this.destinations)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.budgetVnd, _this.budgetVnd) || other.budgetVnd == _this.budgetVnd)&&(identical(other.departureTime, _this.departureTime) || other.departureTime == _this.departureTime)&&(identical(other.returnTime, _this.returnTime) || other.returnTime == _this.returnTime)&&(identical(other.travelerCount, _this.travelerCount) || other.travelerCount == _this.travelerCount)&&const DeepCollectionEquality().equals(other.interests, _this.interests)&&(identical(other.preferredTransport, _this.preferredTransport) || other.preferredTransport == _this.preferredTransport)&&(identical(other.intercityTransport, _this.intercityTransport) || other.intercityTransport == _this.intercityTransport)&&(identical(other.isReady, _this.isReady) || other.isReady == _this.isReady));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripDraftDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.destinations),_this.startDate,_this.endDate,_this.budgetVnd,_this.departureTime,_this.returnTime,_this.travelerCount,const DeepCollectionEquality().hash(_this.interests),_this.preferredTransport,_this.intercityTransport,_this.isReady);
}

@override
String toString() {
  final _this = this as TripDraftDto;
  return 'TripDraftDto(destinations: ${_this.destinations}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, budgetVnd: ${_this.budgetVnd}, departureTime: ${_this.departureTime}, returnTime: ${_this.returnTime}, travelerCount: ${_this.travelerCount}, interests: ${_this.interests}, preferredTransport: ${_this.preferredTransport}, intercityTransport: ${_this.intercityTransport}, isReady: ${_this.isReady})';
}


}

/// @nodoc
abstract mixin class $TripDraftDtoCopyWith<$Res>  {
  factory $TripDraftDtoCopyWith(TripDraftDto value, $Res Function(TripDraftDto) _then) = _$TripDraftDtoCopyWithImpl;
@useResult
$Res call({
 List<PlannedDestinationDto>? destinations, String? startDate, String? endDate, int? budgetVnd, String? departureTime, String? returnTime, int? travelerCount, List<String>? interests, String? preferredTransport, String? intercityTransport, bool? isReady
});




}
/// @nodoc
class _$TripDraftDtoCopyWithImpl<$Res>
    implements $TripDraftDtoCopyWith<$Res> {
  _$TripDraftDtoCopyWithImpl(this._self, this._then);

  final TripDraftDto _self;
  final $Res Function(TripDraftDto) _then;

/// Create a copy of TripDraftDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? destinations = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? budgetVnd = freezed,Object? departureTime = freezed,Object? returnTime = freezed,Object? travelerCount = freezed,Object? interests = freezed,Object? preferredTransport = freezed,Object? intercityTransport = freezed,Object? isReady = freezed,}) {
  return _then(TripDraftDto(
destinations: freezed == destinations ? _self.destinations : destinations // ignore: cast_nullable_to_non_nullable
as List<PlannedDestinationDto>?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String?,budgetVnd: freezed == budgetVnd ? _self.budgetVnd : budgetVnd // ignore: cast_nullable_to_non_nullable
as int?,departureTime: freezed == departureTime ? _self.departureTime : departureTime // ignore: cast_nullable_to_non_nullable
as String?,returnTime: freezed == returnTime ? _self.returnTime : returnTime // ignore: cast_nullable_to_non_nullable
as String?,travelerCount: freezed == travelerCount ? _self.travelerCount : travelerCount // ignore: cast_nullable_to_non_nullable
as int?,interests: freezed == interests ? _self.interests : interests // ignore: cast_nullable_to_non_nullable
as List<String>?,preferredTransport: freezed == preferredTransport ? _self.preferredTransport : preferredTransport // ignore: cast_nullable_to_non_nullable
as String?,intercityTransport: freezed == intercityTransport ? _self.intercityTransport : intercityTransport // ignore: cast_nullable_to_non_nullable
as String?,isReady: freezed == isReady ? _self.isReady : isReady // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [TripDraftDto].
extension TripDraftDtoPatterns on TripDraftDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripDraftDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripDraftDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripDraftDto value)  $default,){
final _that = this;
switch (_that) {
case _TripDraftDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripDraftDto value)?  $default,){
final _that = this;
switch (_that) {
case _TripDraftDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PlannedDestinationDto>? destinations,  String? startDate,  String? endDate,  int? budgetVnd,  String? departureTime,  String? returnTime,  int? travelerCount,  List<String>? interests,  String? preferredTransport,  String? intercityTransport,  bool? isReady)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripDraftDto() when $default != null:
return $default(_that.destinations,_that.startDate,_that.endDate,_that.budgetVnd,_that.departureTime,_that.returnTime,_that.travelerCount,_that.interests,_that.preferredTransport,_that.intercityTransport,_that.isReady);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PlannedDestinationDto>? destinations,  String? startDate,  String? endDate,  int? budgetVnd,  String? departureTime,  String? returnTime,  int? travelerCount,  List<String>? interests,  String? preferredTransport,  String? intercityTransport,  bool? isReady)  $default,) {final _that = this;
switch (_that) {
case _TripDraftDto():
return $default(_that.destinations,_that.startDate,_that.endDate,_that.budgetVnd,_that.departureTime,_that.returnTime,_that.travelerCount,_that.interests,_that.preferredTransport,_that.intercityTransport,_that.isReady);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PlannedDestinationDto>? destinations,  String? startDate,  String? endDate,  int? budgetVnd,  String? departureTime,  String? returnTime,  int? travelerCount,  List<String>? interests,  String? preferredTransport,  String? intercityTransport,  bool? isReady)?  $default,) {final _that = this;
switch (_that) {
case _TripDraftDto() when $default != null:
return $default(_that.destinations,_that.startDate,_that.endDate,_that.budgetVnd,_that.departureTime,_that.returnTime,_that.travelerCount,_that.interests,_that.preferredTransport,_that.intercityTransport,_that.isReady);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripDraftDto implements TripDraftDto {
  const _TripDraftDto({ List<PlannedDestinationDto>? destinations, this.startDate, this.endDate, this.budgetVnd, this.departureTime, this.returnTime, this.travelerCount,  List<String>? interests, this.preferredTransport, this.intercityTransport, this.isReady}): _destinations = destinations,_interests = interests;
  factory _TripDraftDto.fromJson(Map<String, dynamic> json) => _$TripDraftDtoFromJson(json);

 final  List<PlannedDestinationDto>? _destinations;
@override List<PlannedDestinationDto>? get destinations {
  final value = _destinations;
  if (value == null) return null;
  if (_destinations is EqualUnmodifiableListView) return _destinations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? startDate;
@override final  String? endDate;
@override final  int? budgetVnd;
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
@override final  bool? isReady;

/// Create a copy of TripDraftDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripDraftDtoCopyWith<_TripDraftDto> get copyWith => __$TripDraftDtoCopyWithImpl<_TripDraftDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripDraftDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripDraftDto&&const DeepCollectionEquality().equals(other.destinations, _destinations)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.budgetVnd, budgetVnd) || other.budgetVnd == budgetVnd)&&(identical(other.departureTime, departureTime) || other.departureTime == departureTime)&&(identical(other.returnTime, returnTime) || other.returnTime == returnTime)&&(identical(other.travelerCount, travelerCount) || other.travelerCount == travelerCount)&&const DeepCollectionEquality().equals(other.interests, _interests)&&(identical(other.preferredTransport, preferredTransport) || other.preferredTransport == preferredTransport)&&(identical(other.intercityTransport, intercityTransport) || other.intercityTransport == intercityTransport)&&(identical(other.isReady, isReady) || other.isReady == isReady));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_destinations),startDate,endDate,budgetVnd,departureTime,returnTime,travelerCount,const DeepCollectionEquality().hash(_interests),preferredTransport,intercityTransport,isReady);
}

@override
String toString() {
    return 'TripDraftDto(destinations: $destinations, startDate: $startDate, endDate: $endDate, budgetVnd: $budgetVnd, departureTime: $departureTime, returnTime: $returnTime, travelerCount: $travelerCount, interests: $interests, preferredTransport: $preferredTransport, intercityTransport: $intercityTransport, isReady: $isReady)';
}


}

/// @nodoc
abstract mixin class _$TripDraftDtoCopyWith<$Res> implements $TripDraftDtoCopyWith<$Res> {
  factory _$TripDraftDtoCopyWith(_TripDraftDto value, $Res Function(_TripDraftDto) _then) = __$TripDraftDtoCopyWithImpl;
@override @useResult
$Res call({
 List<PlannedDestinationDto>? destinations, String? startDate, String? endDate, int? budgetVnd, String? departureTime, String? returnTime, int? travelerCount, List<String>? interests, String? preferredTransport, String? intercityTransport, bool? isReady
});




}
/// @nodoc
class __$TripDraftDtoCopyWithImpl<$Res>
    implements _$TripDraftDtoCopyWith<$Res> {
  __$TripDraftDtoCopyWithImpl(this._self, this._then);

  final _TripDraftDto _self;
  final $Res Function(_TripDraftDto) _then;

/// Create a copy of TripDraftDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? destinations = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? budgetVnd = freezed,Object? departureTime = freezed,Object? returnTime = freezed,Object? travelerCount = freezed,Object? interests = freezed,Object? preferredTransport = freezed,Object? intercityTransport = freezed,Object? isReady = freezed,}) {
  return _then(_TripDraftDto(
destinations: freezed == destinations ? _self._destinations : destinations // ignore: cast_nullable_to_non_nullable
as List<PlannedDestinationDto>?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String?,budgetVnd: freezed == budgetVnd ? _self.budgetVnd : budgetVnd // ignore: cast_nullable_to_non_nullable
as int?,departureTime: freezed == departureTime ? _self.departureTime : departureTime // ignore: cast_nullable_to_non_nullable
as String?,returnTime: freezed == returnTime ? _self.returnTime : returnTime // ignore: cast_nullable_to_non_nullable
as String?,travelerCount: freezed == travelerCount ? _self.travelerCount : travelerCount // ignore: cast_nullable_to_non_nullable
as int?,interests: freezed == interests ? _self._interests : interests // ignore: cast_nullable_to_non_nullable
as List<String>?,preferredTransport: freezed == preferredTransport ? _self.preferredTransport : preferredTransport // ignore: cast_nullable_to_non_nullable
as String?,intercityTransport: freezed == intercityTransport ? _self.intercityTransport : intercityTransport // ignore: cast_nullable_to_non_nullable
as String?,isReady: freezed == isReady ? _self.isReady : isReady // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}


/// @nodoc
mixin _$ProposalPointDto {

 String? get date; String? get startTime; String? get endTime; String? get placeId; String? get placeName; String? get meal;
/// Create a copy of ProposalPointDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProposalPointDtoCopyWith<ProposalPointDto> get copyWith => _$ProposalPointDtoCopyWithImpl<ProposalPointDto>(this as ProposalPointDto, _$identity);

  /// Serializes this ProposalPointDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProposalPointDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProposalPointDto&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.placeId, _this.placeId) || other.placeId == _this.placeId)&&(identical(other.placeName, _this.placeName) || other.placeName == _this.placeName)&&(identical(other.meal, _this.meal) || other.meal == _this.meal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProposalPointDto;
  return Object.hash(runtimeType,_this.date,_this.startTime,_this.endTime,_this.placeId,_this.placeName,_this.meal);
}

@override
String toString() {
  final _this = this as ProposalPointDto;
  return 'ProposalPointDto(date: ${_this.date}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, placeId: ${_this.placeId}, placeName: ${_this.placeName}, meal: ${_this.meal})';
}


}

/// @nodoc
abstract mixin class $ProposalPointDtoCopyWith<$Res>  {
  factory $ProposalPointDtoCopyWith(ProposalPointDto value, $Res Function(ProposalPointDto) _then) = _$ProposalPointDtoCopyWithImpl;
@useResult
$Res call({
 String? date, String? startTime, String? endTime, String? placeId, String? placeName, String? meal
});




}
/// @nodoc
class _$ProposalPointDtoCopyWithImpl<$Res>
    implements $ProposalPointDtoCopyWith<$Res> {
  _$ProposalPointDtoCopyWithImpl(this._self, this._then);

  final ProposalPointDto _self;
  final $Res Function(ProposalPointDto) _then;

/// Create a copy of ProposalPointDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = freezed,Object? startTime = freezed,Object? endTime = freezed,Object? placeId = freezed,Object? placeName = freezed,Object? meal = freezed,}) {
  return _then(ProposalPointDto(
date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,placeId: freezed == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String?,placeName: freezed == placeName ? _self.placeName : placeName // ignore: cast_nullable_to_non_nullable
as String?,meal: freezed == meal ? _self.meal : meal // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProposalPointDto].
extension ProposalPointDtoPatterns on ProposalPointDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProposalPointDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProposalPointDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProposalPointDto value)  $default,){
final _that = this;
switch (_that) {
case _ProposalPointDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProposalPointDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProposalPointDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? date,  String? startTime,  String? endTime,  String? placeId,  String? placeName,  String? meal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProposalPointDto() when $default != null:
return $default(_that.date,_that.startTime,_that.endTime,_that.placeId,_that.placeName,_that.meal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? date,  String? startTime,  String? endTime,  String? placeId,  String? placeName,  String? meal)  $default,) {final _that = this;
switch (_that) {
case _ProposalPointDto():
return $default(_that.date,_that.startTime,_that.endTime,_that.placeId,_that.placeName,_that.meal);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? date,  String? startTime,  String? endTime,  String? placeId,  String? placeName,  String? meal)?  $default,) {final _that = this;
switch (_that) {
case _ProposalPointDto() when $default != null:
return $default(_that.date,_that.startTime,_that.endTime,_that.placeId,_that.placeName,_that.meal);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProposalPointDto implements ProposalPointDto {
  const _ProposalPointDto({this.date, this.startTime, this.endTime, this.placeId, this.placeName, this.meal});
  factory _ProposalPointDto.fromJson(Map<String, dynamic> json) => _$ProposalPointDtoFromJson(json);

@override final  String? date;
@override final  String? startTime;
@override final  String? endTime;
@override final  String? placeId;
@override final  String? placeName;
@override final  String? meal;

/// Create a copy of ProposalPointDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProposalPointDtoCopyWith<_ProposalPointDto> get copyWith => __$ProposalPointDtoCopyWithImpl<_ProposalPointDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProposalPointDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProposalPointDto&&(identical(other.date, date) || other.date == date)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.placeId, placeId) || other.placeId == placeId)&&(identical(other.placeName, placeName) || other.placeName == placeName)&&(identical(other.meal, meal) || other.meal == meal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,startTime,endTime,placeId,placeName,meal);
}

@override
String toString() {
    return 'ProposalPointDto(date: $date, startTime: $startTime, endTime: $endTime, placeId: $placeId, placeName: $placeName, meal: $meal)';
}


}

/// @nodoc
abstract mixin class _$ProposalPointDtoCopyWith<$Res> implements $ProposalPointDtoCopyWith<$Res> {
  factory _$ProposalPointDtoCopyWith(_ProposalPointDto value, $Res Function(_ProposalPointDto) _then) = __$ProposalPointDtoCopyWithImpl;
@override @useResult
$Res call({
 String? date, String? startTime, String? endTime, String? placeId, String? placeName, String? meal
});




}
/// @nodoc
class __$ProposalPointDtoCopyWithImpl<$Res>
    implements _$ProposalPointDtoCopyWith<$Res> {
  __$ProposalPointDtoCopyWithImpl(this._self, this._then);

  final _ProposalPointDto _self;
  final $Res Function(_ProposalPointDto) _then;

/// Create a copy of ProposalPointDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = freezed,Object? startTime = freezed,Object? endTime = freezed,Object? placeId = freezed,Object? placeName = freezed,Object? meal = freezed,}) {
  return _then(_ProposalPointDto(
date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,placeId: freezed == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String?,placeName: freezed == placeName ? _self.placeName : placeName // ignore: cast_nullable_to_non_nullable
as String?,meal: freezed == meal ? _self.meal : meal // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ProposalChangeDto {

 String? get kind; String? get activityId; ProposalPointDto? get before; ProposalPointDto? get after; bool? get openingHoursUnknown;
/// Create a copy of ProposalChangeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProposalChangeDtoCopyWith<ProposalChangeDto> get copyWith => _$ProposalChangeDtoCopyWithImpl<ProposalChangeDto>(this as ProposalChangeDto, _$identity);

  /// Serializes this ProposalChangeDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProposalChangeDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProposalChangeDto&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.activityId, _this.activityId) || other.activityId == _this.activityId)&&(identical(other.before, _this.before) || other.before == _this.before)&&(identical(other.after, _this.after) || other.after == _this.after)&&(identical(other.openingHoursUnknown, _this.openingHoursUnknown) || other.openingHoursUnknown == _this.openingHoursUnknown));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProposalChangeDto;
  return Object.hash(runtimeType,_this.kind,_this.activityId,_this.before,_this.after,_this.openingHoursUnknown);
}

@override
String toString() {
  final _this = this as ProposalChangeDto;
  return 'ProposalChangeDto(kind: ${_this.kind}, activityId: ${_this.activityId}, before: ${_this.before}, after: ${_this.after}, openingHoursUnknown: ${_this.openingHoursUnknown})';
}


}

/// @nodoc
abstract mixin class $ProposalChangeDtoCopyWith<$Res>  {
  factory $ProposalChangeDtoCopyWith(ProposalChangeDto value, $Res Function(ProposalChangeDto) _then) = _$ProposalChangeDtoCopyWithImpl;
@useResult
$Res call({
 String? kind, String? activityId, ProposalPointDto? before, ProposalPointDto? after, bool? openingHoursUnknown
});


$ProposalPointDtoCopyWith<$Res>? get before;$ProposalPointDtoCopyWith<$Res>? get after;

}
/// @nodoc
class _$ProposalChangeDtoCopyWithImpl<$Res>
    implements $ProposalChangeDtoCopyWith<$Res> {
  _$ProposalChangeDtoCopyWithImpl(this._self, this._then);

  final ProposalChangeDto _self;
  final $Res Function(ProposalChangeDto) _then;

/// Create a copy of ProposalChangeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = freezed,Object? activityId = freezed,Object? before = freezed,Object? after = freezed,Object? openingHoursUnknown = freezed,}) {
  return _then(ProposalChangeDto(
kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,activityId: freezed == activityId ? _self.activityId : activityId // ignore: cast_nullable_to_non_nullable
as String?,before: freezed == before ? _self.before : before // ignore: cast_nullable_to_non_nullable
as ProposalPointDto?,after: freezed == after ? _self.after : after // ignore: cast_nullable_to_non_nullable
as ProposalPointDto?,openingHoursUnknown: freezed == openingHoursUnknown ? _self.openingHoursUnknown : openingHoursUnknown // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}
/// Create a copy of ProposalChangeDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProposalPointDtoCopyWith<$Res>? get before {
    if (_self.before == null) {
    return null;
  }

  return $ProposalPointDtoCopyWith<$Res>(_self.before!, (value) {
    return _then(_self.copyWith(before: value));
  });
}/// Create a copy of ProposalChangeDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProposalPointDtoCopyWith<$Res>? get after {
    if (_self.after == null) {
    return null;
  }

  return $ProposalPointDtoCopyWith<$Res>(_self.after!, (value) {
    return _then(_self.copyWith(after: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProposalChangeDto].
extension ProposalChangeDtoPatterns on ProposalChangeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProposalChangeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProposalChangeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProposalChangeDto value)  $default,){
final _that = this;
switch (_that) {
case _ProposalChangeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProposalChangeDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProposalChangeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? kind,  String? activityId,  ProposalPointDto? before,  ProposalPointDto? after,  bool? openingHoursUnknown)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProposalChangeDto() when $default != null:
return $default(_that.kind,_that.activityId,_that.before,_that.after,_that.openingHoursUnknown);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? kind,  String? activityId,  ProposalPointDto? before,  ProposalPointDto? after,  bool? openingHoursUnknown)  $default,) {final _that = this;
switch (_that) {
case _ProposalChangeDto():
return $default(_that.kind,_that.activityId,_that.before,_that.after,_that.openingHoursUnknown);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? kind,  String? activityId,  ProposalPointDto? before,  ProposalPointDto? after,  bool? openingHoursUnknown)?  $default,) {final _that = this;
switch (_that) {
case _ProposalChangeDto() when $default != null:
return $default(_that.kind,_that.activityId,_that.before,_that.after,_that.openingHoursUnknown);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProposalChangeDto implements ProposalChangeDto {
  const _ProposalChangeDto({this.kind, this.activityId, this.before, this.after, this.openingHoursUnknown});
  factory _ProposalChangeDto.fromJson(Map<String, dynamic> json) => _$ProposalChangeDtoFromJson(json);

@override final  String? kind;
@override final  String? activityId;
@override final  ProposalPointDto? before;
@override final  ProposalPointDto? after;
@override final  bool? openingHoursUnknown;

/// Create a copy of ProposalChangeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProposalChangeDtoCopyWith<_ProposalChangeDto> get copyWith => __$ProposalChangeDtoCopyWithImpl<_ProposalChangeDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProposalChangeDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProposalChangeDto&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.activityId, activityId) || other.activityId == activityId)&&(identical(other.before, before) || other.before == before)&&(identical(other.after, after) || other.after == after)&&(identical(other.openingHoursUnknown, openingHoursUnknown) || other.openingHoursUnknown == openingHoursUnknown));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,activityId,before,after,openingHoursUnknown);
}

@override
String toString() {
    return 'ProposalChangeDto(kind: $kind, activityId: $activityId, before: $before, after: $after, openingHoursUnknown: $openingHoursUnknown)';
}


}

/// @nodoc
abstract mixin class _$ProposalChangeDtoCopyWith<$Res> implements $ProposalChangeDtoCopyWith<$Res> {
  factory _$ProposalChangeDtoCopyWith(_ProposalChangeDto value, $Res Function(_ProposalChangeDto) _then) = __$ProposalChangeDtoCopyWithImpl;
@override @useResult
$Res call({
 String? kind, String? activityId, ProposalPointDto? before, ProposalPointDto? after, bool? openingHoursUnknown
});


@override $ProposalPointDtoCopyWith<$Res>? get before;@override $ProposalPointDtoCopyWith<$Res>? get after;

}
/// @nodoc
class __$ProposalChangeDtoCopyWithImpl<$Res>
    implements _$ProposalChangeDtoCopyWith<$Res> {
  __$ProposalChangeDtoCopyWithImpl(this._self, this._then);

  final _ProposalChangeDto _self;
  final $Res Function(_ProposalChangeDto) _then;

/// Create a copy of ProposalChangeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = freezed,Object? activityId = freezed,Object? before = freezed,Object? after = freezed,Object? openingHoursUnknown = freezed,}) {
  return _then(_ProposalChangeDto(
kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,activityId: freezed == activityId ? _self.activityId : activityId // ignore: cast_nullable_to_non_nullable
as String?,before: freezed == before ? _self.before : before // ignore: cast_nullable_to_non_nullable
as ProposalPointDto?,after: freezed == after ? _self.after : after // ignore: cast_nullable_to_non_nullable
as ProposalPointDto?,openingHoursUnknown: freezed == openingHoursUnknown ? _self.openingHoursUnknown : openingHoursUnknown // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

/// Create a copy of ProposalChangeDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProposalPointDtoCopyWith<$Res>? get before {
    if (_self.before == null) {
    return null;
  }

  return $ProposalPointDtoCopyWith<$Res>(_self.before!, (value) {
    return _then(_self.copyWith(before: value));
  });
}/// Create a copy of ProposalChangeDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProposalPointDtoCopyWith<$Res>? get after {
    if (_self.after == null) {
    return null;
  }

  return $ProposalPointDtoCopyWith<$Res>(_self.after!, (value) {
    return _then(_self.copyWith(after: value));
  });
}
}


/// @nodoc
mixin _$ProposalActivityDto {

 String? get id; String? get placeId; String? get startTime; String? get endTime; bool? get isPinned;
/// Create a copy of ProposalActivityDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProposalActivityDtoCopyWith<ProposalActivityDto> get copyWith => _$ProposalActivityDtoCopyWithImpl<ProposalActivityDto>(this as ProposalActivityDto, _$identity);

  /// Serializes this ProposalActivityDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProposalActivityDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProposalActivityDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.placeId, _this.placeId) || other.placeId == _this.placeId)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.isPinned, _this.isPinned) || other.isPinned == _this.isPinned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProposalActivityDto;
  return Object.hash(runtimeType,_this.id,_this.placeId,_this.startTime,_this.endTime,_this.isPinned);
}

@override
String toString() {
  final _this = this as ProposalActivityDto;
  return 'ProposalActivityDto(id: ${_this.id}, placeId: ${_this.placeId}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, isPinned: ${_this.isPinned})';
}


}

/// @nodoc
abstract mixin class $ProposalActivityDtoCopyWith<$Res>  {
  factory $ProposalActivityDtoCopyWith(ProposalActivityDto value, $Res Function(ProposalActivityDto) _then) = _$ProposalActivityDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? placeId, String? startTime, String? endTime, bool? isPinned
});




}
/// @nodoc
class _$ProposalActivityDtoCopyWithImpl<$Res>
    implements $ProposalActivityDtoCopyWith<$Res> {
  _$ProposalActivityDtoCopyWithImpl(this._self, this._then);

  final ProposalActivityDto _self;
  final $Res Function(ProposalActivityDto) _then;

/// Create a copy of ProposalActivityDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? placeId = freezed,Object? startTime = freezed,Object? endTime = freezed,Object? isPinned = freezed,}) {
  return _then(ProposalActivityDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,placeId: freezed == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String?,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,isPinned: freezed == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProposalActivityDto].
extension ProposalActivityDtoPatterns on ProposalActivityDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProposalActivityDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProposalActivityDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProposalActivityDto value)  $default,){
final _that = this;
switch (_that) {
case _ProposalActivityDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProposalActivityDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProposalActivityDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? placeId,  String? startTime,  String? endTime,  bool? isPinned)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProposalActivityDto() when $default != null:
return $default(_that.id,_that.placeId,_that.startTime,_that.endTime,_that.isPinned);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? placeId,  String? startTime,  String? endTime,  bool? isPinned)  $default,) {final _that = this;
switch (_that) {
case _ProposalActivityDto():
return $default(_that.id,_that.placeId,_that.startTime,_that.endTime,_that.isPinned);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? placeId,  String? startTime,  String? endTime,  bool? isPinned)?  $default,) {final _that = this;
switch (_that) {
case _ProposalActivityDto() when $default != null:
return $default(_that.id,_that.placeId,_that.startTime,_that.endTime,_that.isPinned);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProposalActivityDto implements ProposalActivityDto {
  const _ProposalActivityDto({this.id, this.placeId, this.startTime, this.endTime, this.isPinned});
  factory _ProposalActivityDto.fromJson(Map<String, dynamic> json) => _$ProposalActivityDtoFromJson(json);

@override final  String? id;
@override final  String? placeId;
@override final  String? startTime;
@override final  String? endTime;
@override final  bool? isPinned;

/// Create a copy of ProposalActivityDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProposalActivityDtoCopyWith<_ProposalActivityDto> get copyWith => __$ProposalActivityDtoCopyWithImpl<_ProposalActivityDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProposalActivityDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProposalActivityDto&&(identical(other.id, id) || other.id == id)&&(identical(other.placeId, placeId) || other.placeId == placeId)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.isPinned, isPinned) || other.isPinned == isPinned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,placeId,startTime,endTime,isPinned);
}

@override
String toString() {
    return 'ProposalActivityDto(id: $id, placeId: $placeId, startTime: $startTime, endTime: $endTime, isPinned: $isPinned)';
}


}

/// @nodoc
abstract mixin class _$ProposalActivityDtoCopyWith<$Res> implements $ProposalActivityDtoCopyWith<$Res> {
  factory _$ProposalActivityDtoCopyWith(_ProposalActivityDto value, $Res Function(_ProposalActivityDto) _then) = __$ProposalActivityDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? placeId, String? startTime, String? endTime, bool? isPinned
});




}
/// @nodoc
class __$ProposalActivityDtoCopyWithImpl<$Res>
    implements _$ProposalActivityDtoCopyWith<$Res> {
  __$ProposalActivityDtoCopyWithImpl(this._self, this._then);

  final _ProposalActivityDto _self;
  final $Res Function(_ProposalActivityDto) _then;

/// Create a copy of ProposalActivityDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? placeId = freezed,Object? startTime = freezed,Object? endTime = freezed,Object? isPinned = freezed,}) {
  return _then(_ProposalActivityDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,placeId: freezed == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String?,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,isPinned: freezed == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}


/// @nodoc
mixin _$ProposalMealDto {

 String? get meal; List<String>? get selectedPlaceIds; List<String>? get alternativePlaceIds;
/// Create a copy of ProposalMealDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProposalMealDtoCopyWith<ProposalMealDto> get copyWith => _$ProposalMealDtoCopyWithImpl<ProposalMealDto>(this as ProposalMealDto, _$identity);

  /// Serializes this ProposalMealDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProposalMealDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProposalMealDto&&(identical(other.meal, _this.meal) || other.meal == _this.meal)&&const DeepCollectionEquality().equals(other.selectedPlaceIds, _this.selectedPlaceIds)&&const DeepCollectionEquality().equals(other.alternativePlaceIds, _this.alternativePlaceIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProposalMealDto;
  return Object.hash(runtimeType,_this.meal,const DeepCollectionEquality().hash(_this.selectedPlaceIds),const DeepCollectionEquality().hash(_this.alternativePlaceIds));
}

@override
String toString() {
  final _this = this as ProposalMealDto;
  return 'ProposalMealDto(meal: ${_this.meal}, selectedPlaceIds: ${_this.selectedPlaceIds}, alternativePlaceIds: ${_this.alternativePlaceIds})';
}


}

/// @nodoc
abstract mixin class $ProposalMealDtoCopyWith<$Res>  {
  factory $ProposalMealDtoCopyWith(ProposalMealDto value, $Res Function(ProposalMealDto) _then) = _$ProposalMealDtoCopyWithImpl;
@useResult
$Res call({
 String? meal, List<String>? selectedPlaceIds, List<String>? alternativePlaceIds
});




}
/// @nodoc
class _$ProposalMealDtoCopyWithImpl<$Res>
    implements $ProposalMealDtoCopyWith<$Res> {
  _$ProposalMealDtoCopyWithImpl(this._self, this._then);

  final ProposalMealDto _self;
  final $Res Function(ProposalMealDto) _then;

/// Create a copy of ProposalMealDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meal = freezed,Object? selectedPlaceIds = freezed,Object? alternativePlaceIds = freezed,}) {
  return _then(ProposalMealDto(
meal: freezed == meal ? _self.meal : meal // ignore: cast_nullable_to_non_nullable
as String?,selectedPlaceIds: freezed == selectedPlaceIds ? _self.selectedPlaceIds : selectedPlaceIds // ignore: cast_nullable_to_non_nullable
as List<String>?,alternativePlaceIds: freezed == alternativePlaceIds ? _self.alternativePlaceIds : alternativePlaceIds // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProposalMealDto].
extension ProposalMealDtoPatterns on ProposalMealDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProposalMealDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProposalMealDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProposalMealDto value)  $default,){
final _that = this;
switch (_that) {
case _ProposalMealDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProposalMealDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProposalMealDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? meal,  List<String>? selectedPlaceIds,  List<String>? alternativePlaceIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProposalMealDto() when $default != null:
return $default(_that.meal,_that.selectedPlaceIds,_that.alternativePlaceIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? meal,  List<String>? selectedPlaceIds,  List<String>? alternativePlaceIds)  $default,) {final _that = this;
switch (_that) {
case _ProposalMealDto():
return $default(_that.meal,_that.selectedPlaceIds,_that.alternativePlaceIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? meal,  List<String>? selectedPlaceIds,  List<String>? alternativePlaceIds)?  $default,) {final _that = this;
switch (_that) {
case _ProposalMealDto() when $default != null:
return $default(_that.meal,_that.selectedPlaceIds,_that.alternativePlaceIds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProposalMealDto implements ProposalMealDto {
  const _ProposalMealDto({this.meal,  List<String>? selectedPlaceIds,  List<String>? alternativePlaceIds}): _selectedPlaceIds = selectedPlaceIds,_alternativePlaceIds = alternativePlaceIds;
  factory _ProposalMealDto.fromJson(Map<String, dynamic> json) => _$ProposalMealDtoFromJson(json);

@override final  String? meal;
 final  List<String>? _selectedPlaceIds;
@override List<String>? get selectedPlaceIds {
  final value = _selectedPlaceIds;
  if (value == null) return null;
  if (_selectedPlaceIds is EqualUnmodifiableListView) return _selectedPlaceIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<String>? _alternativePlaceIds;
@override List<String>? get alternativePlaceIds {
  final value = _alternativePlaceIds;
  if (value == null) return null;
  if (_alternativePlaceIds is EqualUnmodifiableListView) return _alternativePlaceIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of ProposalMealDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProposalMealDtoCopyWith<_ProposalMealDto> get copyWith => __$ProposalMealDtoCopyWithImpl<_ProposalMealDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProposalMealDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProposalMealDto&&(identical(other.meal, meal) || other.meal == meal)&&const DeepCollectionEquality().equals(other.selectedPlaceIds, _selectedPlaceIds)&&const DeepCollectionEquality().equals(other.alternativePlaceIds, _alternativePlaceIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meal,const DeepCollectionEquality().hash(_selectedPlaceIds),const DeepCollectionEquality().hash(_alternativePlaceIds));
}

@override
String toString() {
    return 'ProposalMealDto(meal: $meal, selectedPlaceIds: $selectedPlaceIds, alternativePlaceIds: $alternativePlaceIds)';
}


}

/// @nodoc
abstract mixin class _$ProposalMealDtoCopyWith<$Res> implements $ProposalMealDtoCopyWith<$Res> {
  factory _$ProposalMealDtoCopyWith(_ProposalMealDto value, $Res Function(_ProposalMealDto) _then) = __$ProposalMealDtoCopyWithImpl;
@override @useResult
$Res call({
 String? meal, List<String>? selectedPlaceIds, List<String>? alternativePlaceIds
});




}
/// @nodoc
class __$ProposalMealDtoCopyWithImpl<$Res>
    implements _$ProposalMealDtoCopyWith<$Res> {
  __$ProposalMealDtoCopyWithImpl(this._self, this._then);

  final _ProposalMealDto _self;
  final $Res Function(_ProposalMealDto) _then;

/// Create a copy of ProposalMealDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meal = freezed,Object? selectedPlaceIds = freezed,Object? alternativePlaceIds = freezed,}) {
  return _then(_ProposalMealDto(
meal: freezed == meal ? _self.meal : meal // ignore: cast_nullable_to_non_nullable
as String?,selectedPlaceIds: freezed == selectedPlaceIds ? _self._selectedPlaceIds : selectedPlaceIds // ignore: cast_nullable_to_non_nullable
as List<String>?,alternativePlaceIds: freezed == alternativePlaceIds ? _self._alternativePlaceIds : alternativePlaceIds // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}


}


/// @nodoc
mixin _$ProposalDayDto {

 String? get date; List<ProposalActivityDto>? get activities; List<ProposalMealDto>? get meals;
/// Create a copy of ProposalDayDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProposalDayDtoCopyWith<ProposalDayDto> get copyWith => _$ProposalDayDtoCopyWithImpl<ProposalDayDto>(this as ProposalDayDto, _$identity);

  /// Serializes this ProposalDayDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProposalDayDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProposalDayDto&&(identical(other.date, _this.date) || other.date == _this.date)&&const DeepCollectionEquality().equals(other.activities, _this.activities)&&const DeepCollectionEquality().equals(other.meals, _this.meals));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProposalDayDto;
  return Object.hash(runtimeType,_this.date,const DeepCollectionEquality().hash(_this.activities),const DeepCollectionEquality().hash(_this.meals));
}

@override
String toString() {
  final _this = this as ProposalDayDto;
  return 'ProposalDayDto(date: ${_this.date}, activities: ${_this.activities}, meals: ${_this.meals})';
}


}

/// @nodoc
abstract mixin class $ProposalDayDtoCopyWith<$Res>  {
  factory $ProposalDayDtoCopyWith(ProposalDayDto value, $Res Function(ProposalDayDto) _then) = _$ProposalDayDtoCopyWithImpl;
@useResult
$Res call({
 String? date, List<ProposalActivityDto>? activities, List<ProposalMealDto>? meals
});




}
/// @nodoc
class _$ProposalDayDtoCopyWithImpl<$Res>
    implements $ProposalDayDtoCopyWith<$Res> {
  _$ProposalDayDtoCopyWithImpl(this._self, this._then);

  final ProposalDayDto _self;
  final $Res Function(ProposalDayDto) _then;

/// Create a copy of ProposalDayDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = freezed,Object? activities = freezed,Object? meals = freezed,}) {
  return _then(ProposalDayDto(
date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,activities: freezed == activities ? _self.activities : activities // ignore: cast_nullable_to_non_nullable
as List<ProposalActivityDto>?,meals: freezed == meals ? _self.meals : meals // ignore: cast_nullable_to_non_nullable
as List<ProposalMealDto>?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProposalDayDto].
extension ProposalDayDtoPatterns on ProposalDayDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProposalDayDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProposalDayDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProposalDayDto value)  $default,){
final _that = this;
switch (_that) {
case _ProposalDayDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProposalDayDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProposalDayDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? date,  List<ProposalActivityDto>? activities,  List<ProposalMealDto>? meals)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProposalDayDto() when $default != null:
return $default(_that.date,_that.activities,_that.meals);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? date,  List<ProposalActivityDto>? activities,  List<ProposalMealDto>? meals)  $default,) {final _that = this;
switch (_that) {
case _ProposalDayDto():
return $default(_that.date,_that.activities,_that.meals);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? date,  List<ProposalActivityDto>? activities,  List<ProposalMealDto>? meals)?  $default,) {final _that = this;
switch (_that) {
case _ProposalDayDto() when $default != null:
return $default(_that.date,_that.activities,_that.meals);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProposalDayDto implements ProposalDayDto {
  const _ProposalDayDto({this.date,  List<ProposalActivityDto>? activities,  List<ProposalMealDto>? meals}): _activities = activities,_meals = meals;
  factory _ProposalDayDto.fromJson(Map<String, dynamic> json) => _$ProposalDayDtoFromJson(json);

@override final  String? date;
 final  List<ProposalActivityDto>? _activities;
@override List<ProposalActivityDto>? get activities {
  final value = _activities;
  if (value == null) return null;
  if (_activities is EqualUnmodifiableListView) return _activities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<ProposalMealDto>? _meals;
@override List<ProposalMealDto>? get meals {
  final value = _meals;
  if (value == null) return null;
  if (_meals is EqualUnmodifiableListView) return _meals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of ProposalDayDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProposalDayDtoCopyWith<_ProposalDayDto> get copyWith => __$ProposalDayDtoCopyWithImpl<_ProposalDayDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProposalDayDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProposalDayDto&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other.activities, _activities)&&const DeepCollectionEquality().equals(other.meals, _meals));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,const DeepCollectionEquality().hash(_activities),const DeepCollectionEquality().hash(_meals));
}

@override
String toString() {
    return 'ProposalDayDto(date: $date, activities: $activities, meals: $meals)';
}


}

/// @nodoc
abstract mixin class _$ProposalDayDtoCopyWith<$Res> implements $ProposalDayDtoCopyWith<$Res> {
  factory _$ProposalDayDtoCopyWith(_ProposalDayDto value, $Res Function(_ProposalDayDto) _then) = __$ProposalDayDtoCopyWithImpl;
@override @useResult
$Res call({
 String? date, List<ProposalActivityDto>? activities, List<ProposalMealDto>? meals
});




}
/// @nodoc
class __$ProposalDayDtoCopyWithImpl<$Res>
    implements _$ProposalDayDtoCopyWith<$Res> {
  __$ProposalDayDtoCopyWithImpl(this._self, this._then);

  final _ProposalDayDto _self;
  final $Res Function(_ProposalDayDto) _then;

/// Create a copy of ProposalDayDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = freezed,Object? activities = freezed,Object? meals = freezed,}) {
  return _then(_ProposalDayDto(
date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,activities: freezed == activities ? _self._activities : activities // ignore: cast_nullable_to_non_nullable
as List<ProposalActivityDto>?,meals: freezed == meals ? _self._meals : meals // ignore: cast_nullable_to_non_nullable
as List<ProposalMealDto>?,
  ));
}


}


/// @nodoc
mixin _$ProposalLodgingDto {

 String? get destinationId; List<String>? get placeIds;
/// Create a copy of ProposalLodgingDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProposalLodgingDtoCopyWith<ProposalLodgingDto> get copyWith => _$ProposalLodgingDtoCopyWithImpl<ProposalLodgingDto>(this as ProposalLodgingDto, _$identity);

  /// Serializes this ProposalLodgingDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProposalLodgingDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProposalLodgingDto&&(identical(other.destinationId, _this.destinationId) || other.destinationId == _this.destinationId)&&const DeepCollectionEquality().equals(other.placeIds, _this.placeIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProposalLodgingDto;
  return Object.hash(runtimeType,_this.destinationId,const DeepCollectionEquality().hash(_this.placeIds));
}

@override
String toString() {
  final _this = this as ProposalLodgingDto;
  return 'ProposalLodgingDto(destinationId: ${_this.destinationId}, placeIds: ${_this.placeIds})';
}


}

/// @nodoc
abstract mixin class $ProposalLodgingDtoCopyWith<$Res>  {
  factory $ProposalLodgingDtoCopyWith(ProposalLodgingDto value, $Res Function(ProposalLodgingDto) _then) = _$ProposalLodgingDtoCopyWithImpl;
@useResult
$Res call({
 String? destinationId, List<String>? placeIds
});




}
/// @nodoc
class _$ProposalLodgingDtoCopyWithImpl<$Res>
    implements $ProposalLodgingDtoCopyWith<$Res> {
  _$ProposalLodgingDtoCopyWithImpl(this._self, this._then);

  final ProposalLodgingDto _self;
  final $Res Function(ProposalLodgingDto) _then;

/// Create a copy of ProposalLodgingDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? destinationId = freezed,Object? placeIds = freezed,}) {
  return _then(ProposalLodgingDto(
destinationId: freezed == destinationId ? _self.destinationId : destinationId // ignore: cast_nullable_to_non_nullable
as String?,placeIds: freezed == placeIds ? _self.placeIds : placeIds // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProposalLodgingDto].
extension ProposalLodgingDtoPatterns on ProposalLodgingDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProposalLodgingDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProposalLodgingDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProposalLodgingDto value)  $default,){
final _that = this;
switch (_that) {
case _ProposalLodgingDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProposalLodgingDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProposalLodgingDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? destinationId,  List<String>? placeIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProposalLodgingDto() when $default != null:
return $default(_that.destinationId,_that.placeIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? destinationId,  List<String>? placeIds)  $default,) {final _that = this;
switch (_that) {
case _ProposalLodgingDto():
return $default(_that.destinationId,_that.placeIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? destinationId,  List<String>? placeIds)?  $default,) {final _that = this;
switch (_that) {
case _ProposalLodgingDto() when $default != null:
return $default(_that.destinationId,_that.placeIds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProposalLodgingDto implements ProposalLodgingDto {
  const _ProposalLodgingDto({this.destinationId,  List<String>? placeIds}): _placeIds = placeIds;
  factory _ProposalLodgingDto.fromJson(Map<String, dynamic> json) => _$ProposalLodgingDtoFromJson(json);

@override final  String? destinationId;
 final  List<String>? _placeIds;
@override List<String>? get placeIds {
  final value = _placeIds;
  if (value == null) return null;
  if (_placeIds is EqualUnmodifiableListView) return _placeIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of ProposalLodgingDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProposalLodgingDtoCopyWith<_ProposalLodgingDto> get copyWith => __$ProposalLodgingDtoCopyWithImpl<_ProposalLodgingDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProposalLodgingDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProposalLodgingDto&&(identical(other.destinationId, destinationId) || other.destinationId == destinationId)&&const DeepCollectionEquality().equals(other.placeIds, _placeIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,destinationId,const DeepCollectionEquality().hash(_placeIds));
}

@override
String toString() {
    return 'ProposalLodgingDto(destinationId: $destinationId, placeIds: $placeIds)';
}


}

/// @nodoc
abstract mixin class _$ProposalLodgingDtoCopyWith<$Res> implements $ProposalLodgingDtoCopyWith<$Res> {
  factory _$ProposalLodgingDtoCopyWith(_ProposalLodgingDto value, $Res Function(_ProposalLodgingDto) _then) = __$ProposalLodgingDtoCopyWithImpl;
@override @useResult
$Res call({
 String? destinationId, List<String>? placeIds
});




}
/// @nodoc
class __$ProposalLodgingDtoCopyWithImpl<$Res>
    implements _$ProposalLodgingDtoCopyWith<$Res> {
  __$ProposalLodgingDtoCopyWithImpl(this._self, this._then);

  final _ProposalLodgingDto _self;
  final $Res Function(_ProposalLodgingDto) _then;

/// Create a copy of ProposalLodgingDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? destinationId = freezed,Object? placeIds = freezed,}) {
  return _then(_ProposalLodgingDto(
destinationId: freezed == destinationId ? _self.destinationId : destinationId // ignore: cast_nullable_to_non_nullable
as String?,placeIds: freezed == placeIds ? _self._placeIds : placeIds // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}


}


/// @nodoc
mixin _$ProposalCostDto {

 int? get beforeVnd; int? get afterVnd; int? get differenceVnd;
/// Create a copy of ProposalCostDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProposalCostDtoCopyWith<ProposalCostDto> get copyWith => _$ProposalCostDtoCopyWithImpl<ProposalCostDto>(this as ProposalCostDto, _$identity);

  /// Serializes this ProposalCostDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProposalCostDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProposalCostDto&&(identical(other.beforeVnd, _this.beforeVnd) || other.beforeVnd == _this.beforeVnd)&&(identical(other.afterVnd, _this.afterVnd) || other.afterVnd == _this.afterVnd)&&(identical(other.differenceVnd, _this.differenceVnd) || other.differenceVnd == _this.differenceVnd));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProposalCostDto;
  return Object.hash(runtimeType,_this.beforeVnd,_this.afterVnd,_this.differenceVnd);
}

@override
String toString() {
  final _this = this as ProposalCostDto;
  return 'ProposalCostDto(beforeVnd: ${_this.beforeVnd}, afterVnd: ${_this.afterVnd}, differenceVnd: ${_this.differenceVnd})';
}


}

/// @nodoc
abstract mixin class $ProposalCostDtoCopyWith<$Res>  {
  factory $ProposalCostDtoCopyWith(ProposalCostDto value, $Res Function(ProposalCostDto) _then) = _$ProposalCostDtoCopyWithImpl;
@useResult
$Res call({
 int? beforeVnd, int? afterVnd, int? differenceVnd
});




}
/// @nodoc
class _$ProposalCostDtoCopyWithImpl<$Res>
    implements $ProposalCostDtoCopyWith<$Res> {
  _$ProposalCostDtoCopyWithImpl(this._self, this._then);

  final ProposalCostDto _self;
  final $Res Function(ProposalCostDto) _then;

/// Create a copy of ProposalCostDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? beforeVnd = freezed,Object? afterVnd = freezed,Object? differenceVnd = freezed,}) {
  return _then(ProposalCostDto(
beforeVnd: freezed == beforeVnd ? _self.beforeVnd : beforeVnd // ignore: cast_nullable_to_non_nullable
as int?,afterVnd: freezed == afterVnd ? _self.afterVnd : afterVnd // ignore: cast_nullable_to_non_nullable
as int?,differenceVnd: freezed == differenceVnd ? _self.differenceVnd : differenceVnd // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProposalCostDto].
extension ProposalCostDtoPatterns on ProposalCostDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProposalCostDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProposalCostDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProposalCostDto value)  $default,){
final _that = this;
switch (_that) {
case _ProposalCostDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProposalCostDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProposalCostDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? beforeVnd,  int? afterVnd,  int? differenceVnd)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProposalCostDto() when $default != null:
return $default(_that.beforeVnd,_that.afterVnd,_that.differenceVnd);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? beforeVnd,  int? afterVnd,  int? differenceVnd)  $default,) {final _that = this;
switch (_that) {
case _ProposalCostDto():
return $default(_that.beforeVnd,_that.afterVnd,_that.differenceVnd);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? beforeVnd,  int? afterVnd,  int? differenceVnd)?  $default,) {final _that = this;
switch (_that) {
case _ProposalCostDto() when $default != null:
return $default(_that.beforeVnd,_that.afterVnd,_that.differenceVnd);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProposalCostDto implements ProposalCostDto {
  const _ProposalCostDto({this.beforeVnd, this.afterVnd, this.differenceVnd});
  factory _ProposalCostDto.fromJson(Map<String, dynamic> json) => _$ProposalCostDtoFromJson(json);

@override final  int? beforeVnd;
@override final  int? afterVnd;
@override final  int? differenceVnd;

/// Create a copy of ProposalCostDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProposalCostDtoCopyWith<_ProposalCostDto> get copyWith => __$ProposalCostDtoCopyWithImpl<_ProposalCostDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProposalCostDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProposalCostDto&&(identical(other.beforeVnd, beforeVnd) || other.beforeVnd == beforeVnd)&&(identical(other.afterVnd, afterVnd) || other.afterVnd == afterVnd)&&(identical(other.differenceVnd, differenceVnd) || other.differenceVnd == differenceVnd));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,beforeVnd,afterVnd,differenceVnd);
}

@override
String toString() {
    return 'ProposalCostDto(beforeVnd: $beforeVnd, afterVnd: $afterVnd, differenceVnd: $differenceVnd)';
}


}

/// @nodoc
abstract mixin class _$ProposalCostDtoCopyWith<$Res> implements $ProposalCostDtoCopyWith<$Res> {
  factory _$ProposalCostDtoCopyWith(_ProposalCostDto value, $Res Function(_ProposalCostDto) _then) = __$ProposalCostDtoCopyWithImpl;
@override @useResult
$Res call({
 int? beforeVnd, int? afterVnd, int? differenceVnd
});




}
/// @nodoc
class __$ProposalCostDtoCopyWithImpl<$Res>
    implements _$ProposalCostDtoCopyWith<$Res> {
  __$ProposalCostDtoCopyWithImpl(this._self, this._then);

  final _ProposalCostDto _self;
  final $Res Function(_ProposalCostDto) _then;

/// Create a copy of ProposalCostDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? beforeVnd = freezed,Object? afterVnd = freezed,Object? differenceVnd = freezed,}) {
  return _then(_ProposalCostDto(
beforeVnd: freezed == beforeVnd ? _self.beforeVnd : beforeVnd // ignore: cast_nullable_to_non_nullable
as int?,afterVnd: freezed == afterVnd ? _self.afterVnd : afterVnd // ignore: cast_nullable_to_non_nullable
as int?,differenceVnd: freezed == differenceVnd ? _self.differenceVnd : differenceVnd // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$ChangeProposalDto {

 int? get baseVersion; String? get expiresAt; bool? get isExpired; List<ProposalChangeDto>? get changes; List<ProposalDayDto>? get days; List<ProposalLodgingDto>? get lodgingOptions; ProposalCostDto? get cost;
/// Create a copy of ChangeProposalDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChangeProposalDtoCopyWith<ChangeProposalDto> get copyWith => _$ChangeProposalDtoCopyWithImpl<ChangeProposalDto>(this as ChangeProposalDto, _$identity);

  /// Serializes this ChangeProposalDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChangeProposalDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChangeProposalDto&&(identical(other.baseVersion, _this.baseVersion) || other.baseVersion == _this.baseVersion)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.isExpired, _this.isExpired) || other.isExpired == _this.isExpired)&&const DeepCollectionEquality().equals(other.changes, _this.changes)&&const DeepCollectionEquality().equals(other.days, _this.days)&&const DeepCollectionEquality().equals(other.lodgingOptions, _this.lodgingOptions)&&(identical(other.cost, _this.cost) || other.cost == _this.cost));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChangeProposalDto;
  return Object.hash(runtimeType,_this.baseVersion,_this.expiresAt,_this.isExpired,const DeepCollectionEquality().hash(_this.changes),const DeepCollectionEquality().hash(_this.days),const DeepCollectionEquality().hash(_this.lodgingOptions),_this.cost);
}

@override
String toString() {
  final _this = this as ChangeProposalDto;
  return 'ChangeProposalDto(baseVersion: ${_this.baseVersion}, expiresAt: ${_this.expiresAt}, isExpired: ${_this.isExpired}, changes: ${_this.changes}, days: ${_this.days}, lodgingOptions: ${_this.lodgingOptions}, cost: ${_this.cost})';
}


}

/// @nodoc
abstract mixin class $ChangeProposalDtoCopyWith<$Res>  {
  factory $ChangeProposalDtoCopyWith(ChangeProposalDto value, $Res Function(ChangeProposalDto) _then) = _$ChangeProposalDtoCopyWithImpl;
@useResult
$Res call({
 int? baseVersion, String? expiresAt, bool? isExpired, List<ProposalChangeDto>? changes, List<ProposalDayDto>? days, List<ProposalLodgingDto>? lodgingOptions, ProposalCostDto? cost
});


$ProposalCostDtoCopyWith<$Res>? get cost;

}
/// @nodoc
class _$ChangeProposalDtoCopyWithImpl<$Res>
    implements $ChangeProposalDtoCopyWith<$Res> {
  _$ChangeProposalDtoCopyWithImpl(this._self, this._then);

  final ChangeProposalDto _self;
  final $Res Function(ChangeProposalDto) _then;

/// Create a copy of ChangeProposalDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? baseVersion = freezed,Object? expiresAt = freezed,Object? isExpired = freezed,Object? changes = freezed,Object? days = freezed,Object? lodgingOptions = freezed,Object? cost = freezed,}) {
  return _then(ChangeProposalDto(
baseVersion: freezed == baseVersion ? _self.baseVersion : baseVersion // ignore: cast_nullable_to_non_nullable
as int?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as String?,isExpired: freezed == isExpired ? _self.isExpired : isExpired // ignore: cast_nullable_to_non_nullable
as bool?,changes: freezed == changes ? _self.changes : changes // ignore: cast_nullable_to_non_nullable
as List<ProposalChangeDto>?,days: freezed == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<ProposalDayDto>?,lodgingOptions: freezed == lodgingOptions ? _self.lodgingOptions : lodgingOptions // ignore: cast_nullable_to_non_nullable
as List<ProposalLodgingDto>?,cost: freezed == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as ProposalCostDto?,
  ));
}
/// Create a copy of ChangeProposalDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProposalCostDtoCopyWith<$Res>? get cost {
    if (_self.cost == null) {
    return null;
  }

  return $ProposalCostDtoCopyWith<$Res>(_self.cost!, (value) {
    return _then(_self.copyWith(cost: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChangeProposalDto].
extension ChangeProposalDtoPatterns on ChangeProposalDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChangeProposalDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChangeProposalDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChangeProposalDto value)  $default,){
final _that = this;
switch (_that) {
case _ChangeProposalDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChangeProposalDto value)?  $default,){
final _that = this;
switch (_that) {
case _ChangeProposalDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? baseVersion,  String? expiresAt,  bool? isExpired,  List<ProposalChangeDto>? changes,  List<ProposalDayDto>? days,  List<ProposalLodgingDto>? lodgingOptions,  ProposalCostDto? cost)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChangeProposalDto() when $default != null:
return $default(_that.baseVersion,_that.expiresAt,_that.isExpired,_that.changes,_that.days,_that.lodgingOptions,_that.cost);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? baseVersion,  String? expiresAt,  bool? isExpired,  List<ProposalChangeDto>? changes,  List<ProposalDayDto>? days,  List<ProposalLodgingDto>? lodgingOptions,  ProposalCostDto? cost)  $default,) {final _that = this;
switch (_that) {
case _ChangeProposalDto():
return $default(_that.baseVersion,_that.expiresAt,_that.isExpired,_that.changes,_that.days,_that.lodgingOptions,_that.cost);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? baseVersion,  String? expiresAt,  bool? isExpired,  List<ProposalChangeDto>? changes,  List<ProposalDayDto>? days,  List<ProposalLodgingDto>? lodgingOptions,  ProposalCostDto? cost)?  $default,) {final _that = this;
switch (_that) {
case _ChangeProposalDto() when $default != null:
return $default(_that.baseVersion,_that.expiresAt,_that.isExpired,_that.changes,_that.days,_that.lodgingOptions,_that.cost);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChangeProposalDto implements ChangeProposalDto {
  const _ChangeProposalDto({this.baseVersion, this.expiresAt, this.isExpired,  List<ProposalChangeDto>? changes,  List<ProposalDayDto>? days,  List<ProposalLodgingDto>? lodgingOptions, this.cost}): _changes = changes,_days = days,_lodgingOptions = lodgingOptions;
  factory _ChangeProposalDto.fromJson(Map<String, dynamic> json) => _$ChangeProposalDtoFromJson(json);

@override final  int? baseVersion;
@override final  String? expiresAt;
@override final  bool? isExpired;
 final  List<ProposalChangeDto>? _changes;
@override List<ProposalChangeDto>? get changes {
  final value = _changes;
  if (value == null) return null;
  if (_changes is EqualUnmodifiableListView) return _changes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<ProposalDayDto>? _days;
@override List<ProposalDayDto>? get days {
  final value = _days;
  if (value == null) return null;
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<ProposalLodgingDto>? _lodgingOptions;
@override List<ProposalLodgingDto>? get lodgingOptions {
  final value = _lodgingOptions;
  if (value == null) return null;
  if (_lodgingOptions is EqualUnmodifiableListView) return _lodgingOptions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  ProposalCostDto? cost;

/// Create a copy of ChangeProposalDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChangeProposalDtoCopyWith<_ChangeProposalDto> get copyWith => __$ChangeProposalDtoCopyWithImpl<_ChangeProposalDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChangeProposalDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChangeProposalDto&&(identical(other.baseVersion, baseVersion) || other.baseVersion == baseVersion)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.isExpired, isExpired) || other.isExpired == isExpired)&&const DeepCollectionEquality().equals(other.changes, _changes)&&const DeepCollectionEquality().equals(other.days, _days)&&const DeepCollectionEquality().equals(other.lodgingOptions, _lodgingOptions)&&(identical(other.cost, cost) || other.cost == cost));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,baseVersion,expiresAt,isExpired,const DeepCollectionEquality().hash(_changes),const DeepCollectionEquality().hash(_days),const DeepCollectionEquality().hash(_lodgingOptions),cost);
}

@override
String toString() {
    return 'ChangeProposalDto(baseVersion: $baseVersion, expiresAt: $expiresAt, isExpired: $isExpired, changes: $changes, days: $days, lodgingOptions: $lodgingOptions, cost: $cost)';
}


}

/// @nodoc
abstract mixin class _$ChangeProposalDtoCopyWith<$Res> implements $ChangeProposalDtoCopyWith<$Res> {
  factory _$ChangeProposalDtoCopyWith(_ChangeProposalDto value, $Res Function(_ChangeProposalDto) _then) = __$ChangeProposalDtoCopyWithImpl;
@override @useResult
$Res call({
 int? baseVersion, String? expiresAt, bool? isExpired, List<ProposalChangeDto>? changes, List<ProposalDayDto>? days, List<ProposalLodgingDto>? lodgingOptions, ProposalCostDto? cost
});


@override $ProposalCostDtoCopyWith<$Res>? get cost;

}
/// @nodoc
class __$ChangeProposalDtoCopyWithImpl<$Res>
    implements _$ChangeProposalDtoCopyWith<$Res> {
  __$ChangeProposalDtoCopyWithImpl(this._self, this._then);

  final _ChangeProposalDto _self;
  final $Res Function(_ChangeProposalDto) _then;

/// Create a copy of ChangeProposalDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? baseVersion = freezed,Object? expiresAt = freezed,Object? isExpired = freezed,Object? changes = freezed,Object? days = freezed,Object? lodgingOptions = freezed,Object? cost = freezed,}) {
  return _then(_ChangeProposalDto(
baseVersion: freezed == baseVersion ? _self.baseVersion : baseVersion // ignore: cast_nullable_to_non_nullable
as int?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as String?,isExpired: freezed == isExpired ? _self.isExpired : isExpired // ignore: cast_nullable_to_non_nullable
as bool?,changes: freezed == changes ? _self._changes : changes // ignore: cast_nullable_to_non_nullable
as List<ProposalChangeDto>?,days: freezed == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<ProposalDayDto>?,lodgingOptions: freezed == lodgingOptions ? _self._lodgingOptions : lodgingOptions // ignore: cast_nullable_to_non_nullable
as List<ProposalLodgingDto>?,cost: freezed == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as ProposalCostDto?,
  ));
}

/// Create a copy of ChangeProposalDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProposalCostDtoCopyWith<$Res>? get cost {
    if (_self.cost == null) {
    return null;
  }

  return $ProposalCostDtoCopyWith<$Res>(_self.cost!, (value) {
    return _then(_self.copyWith(cost: value));
  });
}
}

// dart format on
