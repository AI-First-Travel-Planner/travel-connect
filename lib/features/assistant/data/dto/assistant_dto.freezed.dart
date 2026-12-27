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

 String? get id; String? get name; String? get type;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SuggestedPlaceDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SuggestedPlaceDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.type);
}

@override
String toString() {
  final _this = this as SuggestedPlaceDto;
  return 'SuggestedPlaceDto(id: ${_this.id}, name: ${_this.name}, type: ${_this.type})';
}


}

/// @nodoc
abstract mixin class $SuggestedPlaceDtoCopyWith<$Res>  {
  factory $SuggestedPlaceDtoCopyWith(SuggestedPlaceDto value, $Res Function(SuggestedPlaceDto) _then) = _$SuggestedPlaceDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? name, String? type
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? type = freezed,}) {
  return _then(SuggestedPlaceDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? name,  String? type)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SuggestedPlaceDto() when $default != null:
return $default(_that.id,_that.name,_that.type);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? name,  String? type)  $default,) {final _that = this;
switch (_that) {
case _SuggestedPlaceDto():
return $default(_that.id,_that.name,_that.type);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? name,  String? type)?  $default,) {final _that = this;
switch (_that) {
case _SuggestedPlaceDto() when $default != null:
return $default(_that.id,_that.name,_that.type);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SuggestedPlaceDto implements SuggestedPlaceDto {
  const _SuggestedPlaceDto({this.id, this.name, this.type});
  factory _SuggestedPlaceDto.fromJson(Map<String, dynamic> json) => _$SuggestedPlaceDtoFromJson(json);

@override final  String? id;
@override final  String? name;
@override final  String? type;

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SuggestedPlaceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,type);
}

@override
String toString() {
    return 'SuggestedPlaceDto(id: $id, name: $name, type: $type)';
}


}

/// @nodoc
abstract mixin class _$SuggestedPlaceDtoCopyWith<$Res> implements $SuggestedPlaceDtoCopyWith<$Res> {
  factory _$SuggestedPlaceDtoCopyWith(_SuggestedPlaceDto value, $Res Function(_SuggestedPlaceDto) _then) = __$SuggestedPlaceDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? name, String? type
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? type = freezed,}) {
  return _then(_SuggestedPlaceDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,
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

 String get id; String get conversationId; String get status; String? get unsupportedReason; String? get text; List<PlaceSuggestionDto> get placeSuggestions;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AssistantMessageDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.conversationId, _this.conversationId) || other.conversationId == _this.conversationId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.unsupportedReason, _this.unsupportedReason) || other.unsupportedReason == _this.unsupportedReason)&&(identical(other.text, _this.text) || other.text == _this.text)&&const DeepCollectionEquality().equals(other.placeSuggestions, _this.placeSuggestions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AssistantMessageDto;
  return Object.hash(runtimeType,_this.id,_this.conversationId,_this.status,_this.unsupportedReason,_this.text,const DeepCollectionEquality().hash(_this.placeSuggestions));
}

@override
String toString() {
  final _this = this as AssistantMessageDto;
  return 'AssistantMessageDto(id: ${_this.id}, conversationId: ${_this.conversationId}, status: ${_this.status}, unsupportedReason: ${_this.unsupportedReason}, text: ${_this.text}, placeSuggestions: ${_this.placeSuggestions})';
}


}

/// @nodoc
abstract mixin class $AssistantMessageDtoCopyWith<$Res>  {
  factory $AssistantMessageDtoCopyWith(AssistantMessageDto value, $Res Function(AssistantMessageDto) _then) = _$AssistantMessageDtoCopyWithImpl;
@useResult
$Res call({
 String id, String conversationId, String status, String? unsupportedReason, String? text, List<PlaceSuggestionDto> placeSuggestions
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? conversationId = null,Object? status = null,Object? unsupportedReason = freezed,Object? text = freezed,Object? placeSuggestions = null,}) {
  return _then(AssistantMessageDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,unsupportedReason: freezed == unsupportedReason ? _self.unsupportedReason : unsupportedReason // ignore: cast_nullable_to_non_nullable
as String?,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,placeSuggestions: null == placeSuggestions ? _self.placeSuggestions : placeSuggestions // ignore: cast_nullable_to_non_nullable
as List<PlaceSuggestionDto>,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String conversationId,  String status,  String? unsupportedReason,  String? text,  List<PlaceSuggestionDto> placeSuggestions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AssistantMessageDto() when $default != null:
return $default(_that.id,_that.conversationId,_that.status,_that.unsupportedReason,_that.text,_that.placeSuggestions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String conversationId,  String status,  String? unsupportedReason,  String? text,  List<PlaceSuggestionDto> placeSuggestions)  $default,) {final _that = this;
switch (_that) {
case _AssistantMessageDto():
return $default(_that.id,_that.conversationId,_that.status,_that.unsupportedReason,_that.text,_that.placeSuggestions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String conversationId,  String status,  String? unsupportedReason,  String? text,  List<PlaceSuggestionDto> placeSuggestions)?  $default,) {final _that = this;
switch (_that) {
case _AssistantMessageDto() when $default != null:
return $default(_that.id,_that.conversationId,_that.status,_that.unsupportedReason,_that.text,_that.placeSuggestions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AssistantMessageDto implements AssistantMessageDto {
  const _AssistantMessageDto({required this.id, required this.conversationId, required this.status, this.unsupportedReason, this.text,  List<PlaceSuggestionDto> placeSuggestions = const <PlaceSuggestionDto>[]}): _placeSuggestions = placeSuggestions;
  factory _AssistantMessageDto.fromJson(Map<String, dynamic> json) => _$AssistantMessageDtoFromJson(json);

@override final  String id;
@override final  String conversationId;
@override final  String status;
@override final  String? unsupportedReason;
@override final  String? text;
 final  List<PlaceSuggestionDto> _placeSuggestions;
@override@JsonKey() List<PlaceSuggestionDto> get placeSuggestions {
  if (_placeSuggestions is EqualUnmodifiableListView) return _placeSuggestions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_placeSuggestions);
}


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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AssistantMessageDto&&(identical(other.id, id) || other.id == id)&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId)&&(identical(other.status, status) || other.status == status)&&(identical(other.unsupportedReason, unsupportedReason) || other.unsupportedReason == unsupportedReason)&&(identical(other.text, text) || other.text == text)&&const DeepCollectionEquality().equals(other.placeSuggestions, _placeSuggestions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,conversationId,status,unsupportedReason,text,const DeepCollectionEquality().hash(_placeSuggestions));
}

@override
String toString() {
    return 'AssistantMessageDto(id: $id, conversationId: $conversationId, status: $status, unsupportedReason: $unsupportedReason, text: $text, placeSuggestions: $placeSuggestions)';
}


}

/// @nodoc
abstract mixin class _$AssistantMessageDtoCopyWith<$Res> implements $AssistantMessageDtoCopyWith<$Res> {
  factory _$AssistantMessageDtoCopyWith(_AssistantMessageDto value, $Res Function(_AssistantMessageDto) _then) = __$AssistantMessageDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String conversationId, String status, String? unsupportedReason, String? text, List<PlaceSuggestionDto> placeSuggestions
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? conversationId = null,Object? status = null,Object? unsupportedReason = freezed,Object? text = freezed,Object? placeSuggestions = null,}) {
  return _then(_AssistantMessageDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,unsupportedReason: freezed == unsupportedReason ? _self.unsupportedReason : unsupportedReason // ignore: cast_nullable_to_non_nullable
as String?,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,placeSuggestions: null == placeSuggestions ? _self._placeSuggestions : placeSuggestions // ignore: cast_nullable_to_non_nullable
as List<PlaceSuggestionDto>,
  ));
}


}

// dart format on
