// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ConversationDto {

 String get id; String get kind; String get title; List<ProfileSummaryDto> get participants; LastMessageDto? get lastMessage; int get unreadCount; bool get isMuted; bool get canSend;
/// Create a copy of ConversationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationDtoCopyWith<ConversationDto> get copyWith => _$ConversationDtoCopyWithImpl<ConversationDto>(this as ConversationDto, _$identity);

  /// Serializes this ConversationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ConversationDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.title, _this.title) || other.title == _this.title)&&const DeepCollectionEquality().equals(other.participants, _this.participants)&&(identical(other.lastMessage, _this.lastMessage) || other.lastMessage == _this.lastMessage)&&(identical(other.unreadCount, _this.unreadCount) || other.unreadCount == _this.unreadCount)&&(identical(other.isMuted, _this.isMuted) || other.isMuted == _this.isMuted)&&(identical(other.canSend, _this.canSend) || other.canSend == _this.canSend));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ConversationDto;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.title,const DeepCollectionEquality().hash(_this.participants),_this.lastMessage,_this.unreadCount,_this.isMuted,_this.canSend);
}



}

/// @nodoc
abstract mixin class $ConversationDtoCopyWith<$Res>  {
  factory $ConversationDtoCopyWith(ConversationDto value, $Res Function(ConversationDto) _then) = _$ConversationDtoCopyWithImpl;
@useResult
$Res call({
 String id, String kind, String title, List<ProfileSummaryDto> participants, LastMessageDto? lastMessage, int unreadCount, bool isMuted, bool canSend
});


$LastMessageDtoCopyWith<$Res>? get lastMessage;

}
/// @nodoc
class _$ConversationDtoCopyWithImpl<$Res>
    implements $ConversationDtoCopyWith<$Res> {
  _$ConversationDtoCopyWithImpl(this._self, this._then);

  final ConversationDto _self;
  final $Res Function(ConversationDto) _then;

/// Create a copy of ConversationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? title = null,Object? participants = null,Object? lastMessage = freezed,Object? unreadCount = null,Object? isMuted = null,Object? canSend = null,}) {
  return _then(ConversationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,participants: null == participants ? _self.participants : participants // ignore: cast_nullable_to_non_nullable
as List<ProfileSummaryDto>,lastMessage: freezed == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as LastMessageDto?,unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,isMuted: null == isMuted ? _self.isMuted : isMuted // ignore: cast_nullable_to_non_nullable
as bool,canSend: null == canSend ? _self.canSend : canSend // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ConversationDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LastMessageDtoCopyWith<$Res>? get lastMessage {
    if (_self.lastMessage == null) {
    return null;
  }

  return $LastMessageDtoCopyWith<$Res>(_self.lastMessage!, (value) {
    return _then(_self.copyWith(lastMessage: value));
  });
}
}


/// Adds pattern-matching-related methods to [ConversationDto].
extension ConversationDtoPatterns on ConversationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationDto value)  $default,){
final _that = this;
switch (_that) {
case _ConversationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationDto value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String kind,  String title,  List<ProfileSummaryDto> participants,  LastMessageDto? lastMessage,  int unreadCount,  bool isMuted,  bool canSend)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationDto() when $default != null:
return $default(_that.id,_that.kind,_that.title,_that.participants,_that.lastMessage,_that.unreadCount,_that.isMuted,_that.canSend);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String kind,  String title,  List<ProfileSummaryDto> participants,  LastMessageDto? lastMessage,  int unreadCount,  bool isMuted,  bool canSend)  $default,) {final _that = this;
switch (_that) {
case _ConversationDto():
return $default(_that.id,_that.kind,_that.title,_that.participants,_that.lastMessage,_that.unreadCount,_that.isMuted,_that.canSend);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String kind,  String title,  List<ProfileSummaryDto> participants,  LastMessageDto? lastMessage,  int unreadCount,  bool isMuted,  bool canSend)?  $default,) {final _that = this;
switch (_that) {
case _ConversationDto() when $default != null:
return $default(_that.id,_that.kind,_that.title,_that.participants,_that.lastMessage,_that.unreadCount,_that.isMuted,_that.canSend);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ConversationDto implements ConversationDto {
  const _ConversationDto({required this.id, required this.kind, required this.title, required  List<ProfileSummaryDto> participants, this.lastMessage, required this.unreadCount, required this.isMuted, required this.canSend}): _participants = participants;
  factory _ConversationDto.fromJson(Map<String, dynamic> json) => _$ConversationDtoFromJson(json);

@override final  String id;
@override final  String kind;
@override final  String title;
 final  List<ProfileSummaryDto> _participants;
@override List<ProfileSummaryDto> get participants {
  if (_participants is EqualUnmodifiableListView) return _participants;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_participants);
}

@override final  LastMessageDto? lastMessage;
@override final  int unreadCount;
@override final  bool isMuted;
@override final  bool canSend;

/// Create a copy of ConversationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationDtoCopyWith<_ConversationDto> get copyWith => __$ConversationDtoCopyWithImpl<_ConversationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConversationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationDto&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&const DeepCollectionEquality().equals(other.participants, _participants)&&(identical(other.lastMessage, lastMessage) || other.lastMessage == lastMessage)&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount)&&(identical(other.isMuted, isMuted) || other.isMuted == isMuted)&&(identical(other.canSend, canSend) || other.canSend == canSend));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,title,const DeepCollectionEquality().hash(_participants),lastMessage,unreadCount,isMuted,canSend);
}



}

/// @nodoc
abstract mixin class _$ConversationDtoCopyWith<$Res> implements $ConversationDtoCopyWith<$Res> {
  factory _$ConversationDtoCopyWith(_ConversationDto value, $Res Function(_ConversationDto) _then) = __$ConversationDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String kind, String title, List<ProfileSummaryDto> participants, LastMessageDto? lastMessage, int unreadCount, bool isMuted, bool canSend
});


@override $LastMessageDtoCopyWith<$Res>? get lastMessage;

}
/// @nodoc
class __$ConversationDtoCopyWithImpl<$Res>
    implements _$ConversationDtoCopyWith<$Res> {
  __$ConversationDtoCopyWithImpl(this._self, this._then);

  final _ConversationDto _self;
  final $Res Function(_ConversationDto) _then;

/// Create a copy of ConversationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? title = null,Object? participants = null,Object? lastMessage = freezed,Object? unreadCount = null,Object? isMuted = null,Object? canSend = null,}) {
  return _then(_ConversationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,participants: null == participants ? _self._participants : participants // ignore: cast_nullable_to_non_nullable
as List<ProfileSummaryDto>,lastMessage: freezed == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as LastMessageDto?,unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,isMuted: null == isMuted ? _self.isMuted : isMuted // ignore: cast_nullable_to_non_nullable
as bool,canSend: null == canSend ? _self.canSend : canSend // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ConversationDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LastMessageDtoCopyWith<$Res>? get lastMessage {
    if (_self.lastMessage == null) {
    return null;
  }

  return $LastMessageDtoCopyWith<$Res>(_self.lastMessage!, (value) {
    return _then(_self.copyWith(lastMessage: value));
  });
}
}


/// @nodoc
mixin _$LastMessageDto {

 String get preview; bool get isMine; DateTime get createdAt;
/// Create a copy of LastMessageDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LastMessageDtoCopyWith<LastMessageDto> get copyWith => _$LastMessageDtoCopyWithImpl<LastMessageDto>(this as LastMessageDto, _$identity);

  /// Serializes this LastMessageDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LastMessageDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LastMessageDto&&(identical(other.preview, _this.preview) || other.preview == _this.preview)&&(identical(other.isMine, _this.isMine) || other.isMine == _this.isMine)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LastMessageDto;
  return Object.hash(runtimeType,_this.preview,_this.isMine,_this.createdAt);
}



}

/// @nodoc
abstract mixin class $LastMessageDtoCopyWith<$Res>  {
  factory $LastMessageDtoCopyWith(LastMessageDto value, $Res Function(LastMessageDto) _then) = _$LastMessageDtoCopyWithImpl;
@useResult
$Res call({
 String preview, bool isMine, DateTime createdAt
});




}
/// @nodoc
class _$LastMessageDtoCopyWithImpl<$Res>
    implements $LastMessageDtoCopyWith<$Res> {
  _$LastMessageDtoCopyWithImpl(this._self, this._then);

  final LastMessageDto _self;
  final $Res Function(LastMessageDto) _then;

/// Create a copy of LastMessageDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? preview = null,Object? isMine = null,Object? createdAt = null,}) {
  return _then(LastMessageDto(
preview: null == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as String,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [LastMessageDto].
extension LastMessageDtoPatterns on LastMessageDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LastMessageDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LastMessageDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LastMessageDto value)  $default,){
final _that = this;
switch (_that) {
case _LastMessageDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LastMessageDto value)?  $default,){
final _that = this;
switch (_that) {
case _LastMessageDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String preview,  bool isMine,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LastMessageDto() when $default != null:
return $default(_that.preview,_that.isMine,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String preview,  bool isMine,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _LastMessageDto():
return $default(_that.preview,_that.isMine,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String preview,  bool isMine,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _LastMessageDto() when $default != null:
return $default(_that.preview,_that.isMine,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LastMessageDto implements LastMessageDto {
  const _LastMessageDto({required this.preview, required this.isMine, required this.createdAt});
  factory _LastMessageDto.fromJson(Map<String, dynamic> json) => _$LastMessageDtoFromJson(json);

@override final  String preview;
@override final  bool isMine;
@override final  DateTime createdAt;

/// Create a copy of LastMessageDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LastMessageDtoCopyWith<_LastMessageDto> get copyWith => __$LastMessageDtoCopyWithImpl<_LastMessageDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LastMessageDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LastMessageDto&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.isMine, isMine) || other.isMine == isMine)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,preview,isMine,createdAt);
}



}

/// @nodoc
abstract mixin class _$LastMessageDtoCopyWith<$Res> implements $LastMessageDtoCopyWith<$Res> {
  factory _$LastMessageDtoCopyWith(_LastMessageDto value, $Res Function(_LastMessageDto) _then) = __$LastMessageDtoCopyWithImpl;
@override @useResult
$Res call({
 String preview, bool isMine, DateTime createdAt
});




}
/// @nodoc
class __$LastMessageDtoCopyWithImpl<$Res>
    implements _$LastMessageDtoCopyWith<$Res> {
  __$LastMessageDtoCopyWithImpl(this._self, this._then);

  final _LastMessageDto _self;
  final $Res Function(_LastMessageDto) _then;

/// Create a copy of LastMessageDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? preview = null,Object? isMine = null,Object? createdAt = null,}) {
  return _then(_LastMessageDto(
preview: null == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as String,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$MessageHitDto {

 String get conversationId; String get conversationTitle; String get messageId; String get preview; bool get isMine; DateTime get createdAt;
/// Create a copy of MessageHitDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MessageHitDtoCopyWith<MessageHitDto> get copyWith => _$MessageHitDtoCopyWithImpl<MessageHitDto>(this as MessageHitDto, _$identity);

  /// Serializes this MessageHitDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MessageHitDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MessageHitDto&&(identical(other.conversationId, _this.conversationId) || other.conversationId == _this.conversationId)&&(identical(other.conversationTitle, _this.conversationTitle) || other.conversationTitle == _this.conversationTitle)&&(identical(other.messageId, _this.messageId) || other.messageId == _this.messageId)&&(identical(other.preview, _this.preview) || other.preview == _this.preview)&&(identical(other.isMine, _this.isMine) || other.isMine == _this.isMine)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MessageHitDto;
  return Object.hash(runtimeType,_this.conversationId,_this.conversationTitle,_this.messageId,_this.preview,_this.isMine,_this.createdAt);
}



}

/// @nodoc
abstract mixin class $MessageHitDtoCopyWith<$Res>  {
  factory $MessageHitDtoCopyWith(MessageHitDto value, $Res Function(MessageHitDto) _then) = _$MessageHitDtoCopyWithImpl;
@useResult
$Res call({
 String conversationId, String conversationTitle, String messageId, String preview, bool isMine, DateTime createdAt
});




}
/// @nodoc
class _$MessageHitDtoCopyWithImpl<$Res>
    implements $MessageHitDtoCopyWith<$Res> {
  _$MessageHitDtoCopyWithImpl(this._self, this._then);

  final MessageHitDto _self;
  final $Res Function(MessageHitDto) _then;

/// Create a copy of MessageHitDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? conversationId = null,Object? conversationTitle = null,Object? messageId = null,Object? preview = null,Object? isMine = null,Object? createdAt = null,}) {
  return _then(MessageHitDto(
conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,conversationTitle: null == conversationTitle ? _self.conversationTitle : conversationTitle // ignore: cast_nullable_to_non_nullable
as String,messageId: null == messageId ? _self.messageId : messageId // ignore: cast_nullable_to_non_nullable
as String,preview: null == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as String,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [MessageHitDto].
extension MessageHitDtoPatterns on MessageHitDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MessageHitDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MessageHitDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MessageHitDto value)  $default,){
final _that = this;
switch (_that) {
case _MessageHitDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MessageHitDto value)?  $default,){
final _that = this;
switch (_that) {
case _MessageHitDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String conversationId,  String conversationTitle,  String messageId,  String preview,  bool isMine,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MessageHitDto() when $default != null:
return $default(_that.conversationId,_that.conversationTitle,_that.messageId,_that.preview,_that.isMine,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String conversationId,  String conversationTitle,  String messageId,  String preview,  bool isMine,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _MessageHitDto():
return $default(_that.conversationId,_that.conversationTitle,_that.messageId,_that.preview,_that.isMine,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String conversationId,  String conversationTitle,  String messageId,  String preview,  bool isMine,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _MessageHitDto() when $default != null:
return $default(_that.conversationId,_that.conversationTitle,_that.messageId,_that.preview,_that.isMine,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MessageHitDto implements MessageHitDto {
  const _MessageHitDto({required this.conversationId, required this.conversationTitle, required this.messageId, required this.preview, required this.isMine, required this.createdAt});
  factory _MessageHitDto.fromJson(Map<String, dynamic> json) => _$MessageHitDtoFromJson(json);

@override final  String conversationId;
@override final  String conversationTitle;
@override final  String messageId;
@override final  String preview;
@override final  bool isMine;
@override final  DateTime createdAt;

/// Create a copy of MessageHitDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MessageHitDtoCopyWith<_MessageHitDto> get copyWith => __$MessageHitDtoCopyWithImpl<_MessageHitDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MessageHitDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MessageHitDto&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId)&&(identical(other.conversationTitle, conversationTitle) || other.conversationTitle == conversationTitle)&&(identical(other.messageId, messageId) || other.messageId == messageId)&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.isMine, isMine) || other.isMine == isMine)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,conversationId,conversationTitle,messageId,preview,isMine,createdAt);
}



}

/// @nodoc
abstract mixin class _$MessageHitDtoCopyWith<$Res> implements $MessageHitDtoCopyWith<$Res> {
  factory _$MessageHitDtoCopyWith(_MessageHitDto value, $Res Function(_MessageHitDto) _then) = __$MessageHitDtoCopyWithImpl;
@override @useResult
$Res call({
 String conversationId, String conversationTitle, String messageId, String preview, bool isMine, DateTime createdAt
});




}
/// @nodoc
class __$MessageHitDtoCopyWithImpl<$Res>
    implements _$MessageHitDtoCopyWith<$Res> {
  __$MessageHitDtoCopyWithImpl(this._self, this._then);

  final _MessageHitDto _self;
  final $Res Function(_MessageHitDto) _then;

/// Create a copy of MessageHitDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? conversationId = null,Object? conversationTitle = null,Object? messageId = null,Object? preview = null,Object? isMine = null,Object? createdAt = null,}) {
  return _then(_MessageHitDto(
conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,conversationTitle: null == conversationTitle ? _self.conversationTitle : conversationTitle // ignore: cast_nullable_to_non_nullable
as String,messageId: null == messageId ? _self.messageId : messageId // ignore: cast_nullable_to_non_nullable
as String,preview: null == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as String,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$ChatSearchDto {

 List<ConversationDto> get conversations; List<MessageHitDto> get messages;
/// Create a copy of ChatSearchDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatSearchDtoCopyWith<ChatSearchDto> get copyWith => _$ChatSearchDtoCopyWithImpl<ChatSearchDto>(this as ChatSearchDto, _$identity);

  /// Serializes this ChatSearchDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatSearchDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatSearchDto&&const DeepCollectionEquality().equals(other.conversations, _this.conversations)&&const DeepCollectionEquality().equals(other.messages, _this.messages));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatSearchDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.conversations),const DeepCollectionEquality().hash(_this.messages));
}



}

/// @nodoc
abstract mixin class $ChatSearchDtoCopyWith<$Res>  {
  factory $ChatSearchDtoCopyWith(ChatSearchDto value, $Res Function(ChatSearchDto) _then) = _$ChatSearchDtoCopyWithImpl;
@useResult
$Res call({
 List<ConversationDto> conversations, List<MessageHitDto> messages
});




}
/// @nodoc
class _$ChatSearchDtoCopyWithImpl<$Res>
    implements $ChatSearchDtoCopyWith<$Res> {
  _$ChatSearchDtoCopyWithImpl(this._self, this._then);

  final ChatSearchDto _self;
  final $Res Function(ChatSearchDto) _then;

/// Create a copy of ChatSearchDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? conversations = null,Object? messages = null,}) {
  return _then(ChatSearchDto(
conversations: null == conversations ? _self.conversations : conversations // ignore: cast_nullable_to_non_nullable
as List<ConversationDto>,messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as List<MessageHitDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatSearchDto].
extension ChatSearchDtoPatterns on ChatSearchDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatSearchDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatSearchDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatSearchDto value)  $default,){
final _that = this;
switch (_that) {
case _ChatSearchDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatSearchDto value)?  $default,){
final _that = this;
switch (_that) {
case _ChatSearchDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ConversationDto> conversations,  List<MessageHitDto> messages)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatSearchDto() when $default != null:
return $default(_that.conversations,_that.messages);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ConversationDto> conversations,  List<MessageHitDto> messages)  $default,) {final _that = this;
switch (_that) {
case _ChatSearchDto():
return $default(_that.conversations,_that.messages);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ConversationDto> conversations,  List<MessageHitDto> messages)?  $default,) {final _that = this;
switch (_that) {
case _ChatSearchDto() when $default != null:
return $default(_that.conversations,_that.messages);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatSearchDto implements ChatSearchDto {
  const _ChatSearchDto({required  List<ConversationDto> conversations, required  List<MessageHitDto> messages}): _conversations = conversations,_messages = messages;
  factory _ChatSearchDto.fromJson(Map<String, dynamic> json) => _$ChatSearchDtoFromJson(json);

 final  List<ConversationDto> _conversations;
@override List<ConversationDto> get conversations {
  if (_conversations is EqualUnmodifiableListView) return _conversations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conversations);
}

 final  List<MessageHitDto> _messages;
@override List<MessageHitDto> get messages {
  if (_messages is EqualUnmodifiableListView) return _messages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_messages);
}


/// Create a copy of ChatSearchDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatSearchDtoCopyWith<_ChatSearchDto> get copyWith => __$ChatSearchDtoCopyWithImpl<_ChatSearchDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatSearchDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatSearchDto&&const DeepCollectionEquality().equals(other.conversations, _conversations)&&const DeepCollectionEquality().equals(other.messages, _messages));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_conversations),const DeepCollectionEquality().hash(_messages));
}



}

/// @nodoc
abstract mixin class _$ChatSearchDtoCopyWith<$Res> implements $ChatSearchDtoCopyWith<$Res> {
  factory _$ChatSearchDtoCopyWith(_ChatSearchDto value, $Res Function(_ChatSearchDto) _then) = __$ChatSearchDtoCopyWithImpl;
@override @useResult
$Res call({
 List<ConversationDto> conversations, List<MessageHitDto> messages
});




}
/// @nodoc
class __$ChatSearchDtoCopyWithImpl<$Res>
    implements _$ChatSearchDtoCopyWith<$Res> {
  __$ChatSearchDtoCopyWithImpl(this._self, this._then);

  final _ChatSearchDto _self;
  final $Res Function(_ChatSearchDto) _then;

/// Create a copy of ChatSearchDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? conversations = null,Object? messages = null,}) {
  return _then(_ChatSearchDto(
conversations: null == conversations ? _self._conversations : conversations // ignore: cast_nullable_to_non_nullable
as List<ConversationDto>,messages: null == messages ? _self._messages : messages // ignore: cast_nullable_to_non_nullable
as List<MessageHitDto>,
  ));
}


}


/// @nodoc
mixin _$ShareResultsDto {

 List<ShareResultDto> get results;
/// Create a copy of ShareResultsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShareResultsDtoCopyWith<ShareResultsDto> get copyWith => _$ShareResultsDtoCopyWithImpl<ShareResultsDto>(this as ShareResultsDto, _$identity);

  /// Serializes this ShareResultsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShareResultsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShareResultsDto&&const DeepCollectionEquality().equals(other.results, _this.results));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShareResultsDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.results));
}

@override
String toString() {
  final _this = this as ShareResultsDto;
  return 'ShareResultsDto(results: ${_this.results})';
}


}

/// @nodoc
abstract mixin class $ShareResultsDtoCopyWith<$Res>  {
  factory $ShareResultsDtoCopyWith(ShareResultsDto value, $Res Function(ShareResultsDto) _then) = _$ShareResultsDtoCopyWithImpl;
@useResult
$Res call({
 List<ShareResultDto> results
});




}
/// @nodoc
class _$ShareResultsDtoCopyWithImpl<$Res>
    implements $ShareResultsDtoCopyWith<$Res> {
  _$ShareResultsDtoCopyWithImpl(this._self, this._then);

  final ShareResultsDto _self;
  final $Res Function(ShareResultsDto) _then;

/// Create a copy of ShareResultsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? results = null,}) {
  return _then(ShareResultsDto(
results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as List<ShareResultDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [ShareResultsDto].
extension ShareResultsDtoPatterns on ShareResultsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShareResultsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShareResultsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShareResultsDto value)  $default,){
final _that = this;
switch (_that) {
case _ShareResultsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShareResultsDto value)?  $default,){
final _that = this;
switch (_that) {
case _ShareResultsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ShareResultDto> results)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShareResultsDto() when $default != null:
return $default(_that.results);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ShareResultDto> results)  $default,) {final _that = this;
switch (_that) {
case _ShareResultsDto():
return $default(_that.results);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ShareResultDto> results)?  $default,) {final _that = this;
switch (_that) {
case _ShareResultsDto() when $default != null:
return $default(_that.results);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShareResultsDto implements ShareResultsDto {
  const _ShareResultsDto({required  List<ShareResultDto> results}): _results = results;
  factory _ShareResultsDto.fromJson(Map<String, dynamic> json) => _$ShareResultsDtoFromJson(json);

 final  List<ShareResultDto> _results;
@override List<ShareResultDto> get results {
  if (_results is EqualUnmodifiableListView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_results);
}


/// Create a copy of ShareResultsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShareResultsDtoCopyWith<_ShareResultsDto> get copyWith => __$ShareResultsDtoCopyWithImpl<_ShareResultsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShareResultsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShareResultsDto&&const DeepCollectionEquality().equals(other.results, _results));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_results));
}

@override
String toString() {
    return 'ShareResultsDto(results: $results)';
}


}

/// @nodoc
abstract mixin class _$ShareResultsDtoCopyWith<$Res> implements $ShareResultsDtoCopyWith<$Res> {
  factory _$ShareResultsDtoCopyWith(_ShareResultsDto value, $Res Function(_ShareResultsDto) _then) = __$ShareResultsDtoCopyWithImpl;
@override @useResult
$Res call({
 List<ShareResultDto> results
});




}
/// @nodoc
class __$ShareResultsDtoCopyWithImpl<$Res>
    implements _$ShareResultsDtoCopyWith<$Res> {
  __$ShareResultsDtoCopyWithImpl(this._self, this._then);

  final _ShareResultsDto _self;
  final $Res Function(_ShareResultsDto) _then;

/// Create a copy of ShareResultsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? results = null,}) {
  return _then(_ShareResultsDto(
results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as List<ShareResultDto>,
  ));
}


}


/// @nodoc
mixin _$ShareResultDto {

 String get accountId; bool get isSent;
/// Create a copy of ShareResultDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShareResultDtoCopyWith<ShareResultDto> get copyWith => _$ShareResultDtoCopyWithImpl<ShareResultDto>(this as ShareResultDto, _$identity);

  /// Serializes this ShareResultDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShareResultDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShareResultDto&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.isSent, _this.isSent) || other.isSent == _this.isSent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShareResultDto;
  return Object.hash(runtimeType,_this.accountId,_this.isSent);
}

@override
String toString() {
  final _this = this as ShareResultDto;
  return 'ShareResultDto(accountId: ${_this.accountId}, isSent: ${_this.isSent})';
}


}

/// @nodoc
abstract mixin class $ShareResultDtoCopyWith<$Res>  {
  factory $ShareResultDtoCopyWith(ShareResultDto value, $Res Function(ShareResultDto) _then) = _$ShareResultDtoCopyWithImpl;
@useResult
$Res call({
 String accountId, bool isSent
});




}
/// @nodoc
class _$ShareResultDtoCopyWithImpl<$Res>
    implements $ShareResultDtoCopyWith<$Res> {
  _$ShareResultDtoCopyWithImpl(this._self, this._then);

  final ShareResultDto _self;
  final $Res Function(ShareResultDto) _then;

/// Create a copy of ShareResultDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accountId = null,Object? isSent = null,}) {
  return _then(ShareResultDto(
accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,isSent: null == isSent ? _self.isSent : isSent // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ShareResultDto].
extension ShareResultDtoPatterns on ShareResultDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShareResultDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShareResultDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShareResultDto value)  $default,){
final _that = this;
switch (_that) {
case _ShareResultDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShareResultDto value)?  $default,){
final _that = this;
switch (_that) {
case _ShareResultDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String accountId,  bool isSent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShareResultDto() when $default != null:
return $default(_that.accountId,_that.isSent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String accountId,  bool isSent)  $default,) {final _that = this;
switch (_that) {
case _ShareResultDto():
return $default(_that.accountId,_that.isSent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String accountId,  bool isSent)?  $default,) {final _that = this;
switch (_that) {
case _ShareResultDto() when $default != null:
return $default(_that.accountId,_that.isSent);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShareResultDto implements ShareResultDto {
  const _ShareResultDto({required this.accountId, required this.isSent});
  factory _ShareResultDto.fromJson(Map<String, dynamic> json) => _$ShareResultDtoFromJson(json);

@override final  String accountId;
@override final  bool isSent;

/// Create a copy of ShareResultDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShareResultDtoCopyWith<_ShareResultDto> get copyWith => __$ShareResultDtoCopyWithImpl<_ShareResultDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShareResultDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShareResultDto&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.isSent, isSent) || other.isSent == isSent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accountId,isSent);
}

@override
String toString() {
    return 'ShareResultDto(accountId: $accountId, isSent: $isSent)';
}


}

/// @nodoc
abstract mixin class _$ShareResultDtoCopyWith<$Res> implements $ShareResultDtoCopyWith<$Res> {
  factory _$ShareResultDtoCopyWith(_ShareResultDto value, $Res Function(_ShareResultDto) _then) = __$ShareResultDtoCopyWithImpl;
@override @useResult
$Res call({
 String accountId, bool isSent
});




}
/// @nodoc
class __$ShareResultDtoCopyWithImpl<$Res>
    implements _$ShareResultDtoCopyWith<$Res> {
  __$ShareResultDtoCopyWithImpl(this._self, this._then);

  final _ShareResultDto _self;
  final $Res Function(_ShareResultDto) _then;

/// Create a copy of ShareResultDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accountId = null,Object? isSent = null,}) {
  return _then(_ShareResultDto(
accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,isSent: null == isSent ? _self.isSent : isSent // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ChatPlaceDto {

 String get name;
/// Create a copy of ChatPlaceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatPlaceDtoCopyWith<ChatPlaceDto> get copyWith => _$ChatPlaceDtoCopyWithImpl<ChatPlaceDto>(this as ChatPlaceDto, _$identity);

  /// Serializes this ChatPlaceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatPlaceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatPlaceDto&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatPlaceDto;
  return Object.hash(runtimeType,_this.name);
}

@override
String toString() {
  final _this = this as ChatPlaceDto;
  return 'ChatPlaceDto(name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $ChatPlaceDtoCopyWith<$Res>  {
  factory $ChatPlaceDtoCopyWith(ChatPlaceDto value, $Res Function(ChatPlaceDto) _then) = _$ChatPlaceDtoCopyWithImpl;
@useResult
$Res call({
 String name
});




}
/// @nodoc
class _$ChatPlaceDtoCopyWithImpl<$Res>
    implements $ChatPlaceDtoCopyWith<$Res> {
  _$ChatPlaceDtoCopyWithImpl(this._self, this._then);

  final ChatPlaceDto _self;
  final $Res Function(ChatPlaceDto) _then;

/// Create a copy of ChatPlaceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,}) {
  return _then(ChatPlaceDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatPlaceDto].
extension ChatPlaceDtoPatterns on ChatPlaceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatPlaceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatPlaceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatPlaceDto value)  $default,){
final _that = this;
switch (_that) {
case _ChatPlaceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatPlaceDto value)?  $default,){
final _that = this;
switch (_that) {
case _ChatPlaceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatPlaceDto() when $default != null:
return $default(_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name)  $default,) {final _that = this;
switch (_that) {
case _ChatPlaceDto():
return $default(_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name)?  $default,) {final _that = this;
switch (_that) {
case _ChatPlaceDto() when $default != null:
return $default(_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatPlaceDto implements ChatPlaceDto {
  const _ChatPlaceDto({required this.name});
  factory _ChatPlaceDto.fromJson(Map<String, dynamic> json) => _$ChatPlaceDtoFromJson(json);

@override final  String name;

/// Create a copy of ChatPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatPlaceDtoCopyWith<_ChatPlaceDto> get copyWith => __$ChatPlaceDtoCopyWithImpl<_ChatPlaceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatPlaceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatPlaceDto&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name);
}

@override
String toString() {
    return 'ChatPlaceDto(name: $name)';
}


}

/// @nodoc
abstract mixin class _$ChatPlaceDtoCopyWith<$Res> implements $ChatPlaceDtoCopyWith<$Res> {
  factory _$ChatPlaceDtoCopyWith(_ChatPlaceDto value, $Res Function(_ChatPlaceDto) _then) = __$ChatPlaceDtoCopyWithImpl;
@override @useResult
$Res call({
 String name
});




}
/// @nodoc
class __$ChatPlaceDtoCopyWithImpl<$Res>
    implements _$ChatPlaceDtoCopyWith<$Res> {
  __$ChatPlaceDtoCopyWithImpl(this._self, this._then);

  final _ChatPlaceDto _self;
  final $Res Function(_ChatPlaceDto) _then;

/// Create a copy of ChatPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,}) {
  return _then(_ChatPlaceDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ReplyToDto {

 String get messageId; String get preview; String? get senderId; bool get isMine; bool get recalled;
/// Create a copy of ReplyToDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReplyToDtoCopyWith<ReplyToDto> get copyWith => _$ReplyToDtoCopyWithImpl<ReplyToDto>(this as ReplyToDto, _$identity);

  /// Serializes this ReplyToDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReplyToDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReplyToDto&&(identical(other.messageId, _this.messageId) || other.messageId == _this.messageId)&&(identical(other.preview, _this.preview) || other.preview == _this.preview)&&(identical(other.senderId, _this.senderId) || other.senderId == _this.senderId)&&(identical(other.isMine, _this.isMine) || other.isMine == _this.isMine)&&(identical(other.recalled, _this.recalled) || other.recalled == _this.recalled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReplyToDto;
  return Object.hash(runtimeType,_this.messageId,_this.preview,_this.senderId,_this.isMine,_this.recalled);
}



}

/// @nodoc
abstract mixin class $ReplyToDtoCopyWith<$Res>  {
  factory $ReplyToDtoCopyWith(ReplyToDto value, $Res Function(ReplyToDto) _then) = _$ReplyToDtoCopyWithImpl;
@useResult
$Res call({
 String messageId, String preview, String? senderId, bool isMine, bool recalled
});




}
/// @nodoc
class _$ReplyToDtoCopyWithImpl<$Res>
    implements $ReplyToDtoCopyWith<$Res> {
  _$ReplyToDtoCopyWithImpl(this._self, this._then);

  final ReplyToDto _self;
  final $Res Function(ReplyToDto) _then;

/// Create a copy of ReplyToDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? messageId = null,Object? preview = null,Object? senderId = freezed,Object? isMine = null,Object? recalled = null,}) {
  return _then(ReplyToDto(
messageId: null == messageId ? _self.messageId : messageId // ignore: cast_nullable_to_non_nullable
as String,preview: null == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as String,senderId: freezed == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as String?,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,recalled: null == recalled ? _self.recalled : recalled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReplyToDto].
extension ReplyToDtoPatterns on ReplyToDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReplyToDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReplyToDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReplyToDto value)  $default,){
final _that = this;
switch (_that) {
case _ReplyToDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReplyToDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReplyToDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String messageId,  String preview,  String? senderId,  bool isMine,  bool recalled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReplyToDto() when $default != null:
return $default(_that.messageId,_that.preview,_that.senderId,_that.isMine,_that.recalled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String messageId,  String preview,  String? senderId,  bool isMine,  bool recalled)  $default,) {final _that = this;
switch (_that) {
case _ReplyToDto():
return $default(_that.messageId,_that.preview,_that.senderId,_that.isMine,_that.recalled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String messageId,  String preview,  String? senderId,  bool isMine,  bool recalled)?  $default,) {final _that = this;
switch (_that) {
case _ReplyToDto() when $default != null:
return $default(_that.messageId,_that.preview,_that.senderId,_that.isMine,_that.recalled);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReplyToDto implements ReplyToDto {
  const _ReplyToDto({required this.messageId, required this.preview, this.senderId, required this.isMine, required this.recalled});
  factory _ReplyToDto.fromJson(Map<String, dynamic> json) => _$ReplyToDtoFromJson(json);

@override final  String messageId;
@override final  String preview;
@override final  String? senderId;
@override final  bool isMine;
@override final  bool recalled;

/// Create a copy of ReplyToDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReplyToDtoCopyWith<_ReplyToDto> get copyWith => __$ReplyToDtoCopyWithImpl<_ReplyToDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReplyToDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReplyToDto&&(identical(other.messageId, messageId) || other.messageId == messageId)&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.senderId, senderId) || other.senderId == senderId)&&(identical(other.isMine, isMine) || other.isMine == isMine)&&(identical(other.recalled, recalled) || other.recalled == recalled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,messageId,preview,senderId,isMine,recalled);
}



}

/// @nodoc
abstract mixin class _$ReplyToDtoCopyWith<$Res> implements $ReplyToDtoCopyWith<$Res> {
  factory _$ReplyToDtoCopyWith(_ReplyToDto value, $Res Function(_ReplyToDto) _then) = __$ReplyToDtoCopyWithImpl;
@override @useResult
$Res call({
 String messageId, String preview, String? senderId, bool isMine, bool recalled
});




}
/// @nodoc
class __$ReplyToDtoCopyWithImpl<$Res>
    implements _$ReplyToDtoCopyWith<$Res> {
  __$ReplyToDtoCopyWithImpl(this._self, this._then);

  final _ReplyToDto _self;
  final $Res Function(_ReplyToDto) _then;

/// Create a copy of ReplyToDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? messageId = null,Object? preview = null,Object? senderId = freezed,Object? isMine = null,Object? recalled = null,}) {
  return _then(_ReplyToDto(
messageId: null == messageId ? _self.messageId : messageId // ignore: cast_nullable_to_non_nullable
as String,preview: null == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as String,senderId: freezed == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as String?,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,recalled: null == recalled ? _self.recalled : recalled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ChatMessageDto {

 String get id; String? get clientMessageId; int get seq; int get syncSeq; String get kind; bool get isMine; String? get text; ChatPlaceDto? get place; bool get recalled; DateTime get createdAt; ProfileSummaryDto? get sender; bool get hiddenByBlock; int get heartCount; bool get isHeartedByMe; ReplyToDto? get replyTo;
/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageDtoCopyWith<ChatMessageDto> get copyWith => _$ChatMessageDtoCopyWithImpl<ChatMessageDto>(this as ChatMessageDto, _$identity);

  /// Serializes this ChatMessageDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatMessageDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessageDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.clientMessageId, _this.clientMessageId) || other.clientMessageId == _this.clientMessageId)&&(identical(other.seq, _this.seq) || other.seq == _this.seq)&&(identical(other.syncSeq, _this.syncSeq) || other.syncSeq == _this.syncSeq)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.isMine, _this.isMine) || other.isMine == _this.isMine)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.recalled, _this.recalled) || other.recalled == _this.recalled)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.sender, _this.sender) || other.sender == _this.sender)&&(identical(other.hiddenByBlock, _this.hiddenByBlock) || other.hiddenByBlock == _this.hiddenByBlock)&&(identical(other.heartCount, _this.heartCount) || other.heartCount == _this.heartCount)&&(identical(other.isHeartedByMe, _this.isHeartedByMe) || other.isHeartedByMe == _this.isHeartedByMe)&&(identical(other.replyTo, _this.replyTo) || other.replyTo == _this.replyTo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatMessageDto;
  return Object.hash(runtimeType,_this.id,_this.clientMessageId,_this.seq,_this.syncSeq,_this.kind,_this.isMine,_this.text,_this.place,_this.recalled,_this.createdAt,_this.sender,_this.hiddenByBlock,_this.heartCount,_this.isHeartedByMe,_this.replyTo);
}



}

/// @nodoc
abstract mixin class $ChatMessageDtoCopyWith<$Res>  {
  factory $ChatMessageDtoCopyWith(ChatMessageDto value, $Res Function(ChatMessageDto) _then) = _$ChatMessageDtoCopyWithImpl;
@useResult
$Res call({
 String id, String? clientMessageId, int seq, int syncSeq, String kind, bool isMine, String? text, ChatPlaceDto? place, bool recalled, DateTime createdAt, ProfileSummaryDto? sender, bool hiddenByBlock, int heartCount, bool isHeartedByMe, ReplyToDto? replyTo
});


$ChatPlaceDtoCopyWith<$Res>? get place;$ProfileSummaryDtoCopyWith<$Res>? get sender;$ReplyToDtoCopyWith<$Res>? get replyTo;

}
/// @nodoc
class _$ChatMessageDtoCopyWithImpl<$Res>
    implements $ChatMessageDtoCopyWith<$Res> {
  _$ChatMessageDtoCopyWithImpl(this._self, this._then);

  final ChatMessageDto _self;
  final $Res Function(ChatMessageDto) _then;

/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? clientMessageId = freezed,Object? seq = null,Object? syncSeq = null,Object? kind = null,Object? isMine = null,Object? text = freezed,Object? place = freezed,Object? recalled = null,Object? createdAt = null,Object? sender = freezed,Object? hiddenByBlock = null,Object? heartCount = null,Object? isHeartedByMe = null,Object? replyTo = freezed,}) {
  return _then(ChatMessageDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientMessageId: freezed == clientMessageId ? _self.clientMessageId : clientMessageId // ignore: cast_nullable_to_non_nullable
as String?,seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,syncSeq: null == syncSeq ? _self.syncSeq : syncSeq // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as ChatPlaceDto?,recalled: null == recalled ? _self.recalled : recalled // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,sender: freezed == sender ? _self.sender : sender // ignore: cast_nullable_to_non_nullable
as ProfileSummaryDto?,hiddenByBlock: null == hiddenByBlock ? _self.hiddenByBlock : hiddenByBlock // ignore: cast_nullable_to_non_nullable
as bool,heartCount: null == heartCount ? _self.heartCount : heartCount // ignore: cast_nullable_to_non_nullable
as int,isHeartedByMe: null == isHeartedByMe ? _self.isHeartedByMe : isHeartedByMe // ignore: cast_nullable_to_non_nullable
as bool,replyTo: freezed == replyTo ? _self.replyTo : replyTo // ignore: cast_nullable_to_non_nullable
as ReplyToDto?,
  ));
}
/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatPlaceDtoCopyWith<$Res>? get place {
    if (_self.place == null) {
    return null;
  }

  return $ChatPlaceDtoCopyWith<$Res>(_self.place!, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSummaryDtoCopyWith<$Res>? get sender {
    if (_self.sender == null) {
    return null;
  }

  return $ProfileSummaryDtoCopyWith<$Res>(_self.sender!, (value) {
    return _then(_self.copyWith(sender: value));
  });
}/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReplyToDtoCopyWith<$Res>? get replyTo {
    if (_self.replyTo == null) {
    return null;
  }

  return $ReplyToDtoCopyWith<$Res>(_self.replyTo!, (value) {
    return _then(_self.copyWith(replyTo: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChatMessageDto].
extension ChatMessageDtoPatterns on ChatMessageDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatMessageDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatMessageDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatMessageDto value)  $default,){
final _that = this;
switch (_that) {
case _ChatMessageDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatMessageDto value)?  $default,){
final _that = this;
switch (_that) {
case _ChatMessageDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? clientMessageId,  int seq,  int syncSeq,  String kind,  bool isMine,  String? text,  ChatPlaceDto? place,  bool recalled,  DateTime createdAt,  ProfileSummaryDto? sender,  bool hiddenByBlock,  int heartCount,  bool isHeartedByMe,  ReplyToDto? replyTo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMessageDto() when $default != null:
return $default(_that.id,_that.clientMessageId,_that.seq,_that.syncSeq,_that.kind,_that.isMine,_that.text,_that.place,_that.recalled,_that.createdAt,_that.sender,_that.hiddenByBlock,_that.heartCount,_that.isHeartedByMe,_that.replyTo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? clientMessageId,  int seq,  int syncSeq,  String kind,  bool isMine,  String? text,  ChatPlaceDto? place,  bool recalled,  DateTime createdAt,  ProfileSummaryDto? sender,  bool hiddenByBlock,  int heartCount,  bool isHeartedByMe,  ReplyToDto? replyTo)  $default,) {final _that = this;
switch (_that) {
case _ChatMessageDto():
return $default(_that.id,_that.clientMessageId,_that.seq,_that.syncSeq,_that.kind,_that.isMine,_that.text,_that.place,_that.recalled,_that.createdAt,_that.sender,_that.hiddenByBlock,_that.heartCount,_that.isHeartedByMe,_that.replyTo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? clientMessageId,  int seq,  int syncSeq,  String kind,  bool isMine,  String? text,  ChatPlaceDto? place,  bool recalled,  DateTime createdAt,  ProfileSummaryDto? sender,  bool hiddenByBlock,  int heartCount,  bool isHeartedByMe,  ReplyToDto? replyTo)?  $default,) {final _that = this;
switch (_that) {
case _ChatMessageDto() when $default != null:
return $default(_that.id,_that.clientMessageId,_that.seq,_that.syncSeq,_that.kind,_that.isMine,_that.text,_that.place,_that.recalled,_that.createdAt,_that.sender,_that.hiddenByBlock,_that.heartCount,_that.isHeartedByMe,_that.replyTo);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatMessageDto implements ChatMessageDto {
  const _ChatMessageDto({required this.id, this.clientMessageId, required this.seq, required this.syncSeq, required this.kind, required this.isMine, this.text, this.place, required this.recalled, required this.createdAt, this.sender, this.hiddenByBlock = false, this.heartCount = 0, this.isHeartedByMe = false, this.replyTo});
  factory _ChatMessageDto.fromJson(Map<String, dynamic> json) => _$ChatMessageDtoFromJson(json);

@override final  String id;
@override final  String? clientMessageId;
@override final  int seq;
@override final  int syncSeq;
@override final  String kind;
@override final  bool isMine;
@override final  String? text;
@override final  ChatPlaceDto? place;
@override final  bool recalled;
@override final  DateTime createdAt;
@override final  ProfileSummaryDto? sender;
@override@JsonKey() final  bool hiddenByBlock;
@override@JsonKey() final  int heartCount;
@override@JsonKey() final  bool isHeartedByMe;
@override final  ReplyToDto? replyTo;

/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatMessageDtoCopyWith<_ChatMessageDto> get copyWith => __$ChatMessageDtoCopyWithImpl<_ChatMessageDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatMessageDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMessageDto&&(identical(other.id, id) || other.id == id)&&(identical(other.clientMessageId, clientMessageId) || other.clientMessageId == clientMessageId)&&(identical(other.seq, seq) || other.seq == seq)&&(identical(other.syncSeq, syncSeq) || other.syncSeq == syncSeq)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.isMine, isMine) || other.isMine == isMine)&&(identical(other.text, text) || other.text == text)&&(identical(other.place, place) || other.place == place)&&(identical(other.recalled, recalled) || other.recalled == recalled)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.sender, sender) || other.sender == sender)&&(identical(other.hiddenByBlock, hiddenByBlock) || other.hiddenByBlock == hiddenByBlock)&&(identical(other.heartCount, heartCount) || other.heartCount == heartCount)&&(identical(other.isHeartedByMe, isHeartedByMe) || other.isHeartedByMe == isHeartedByMe)&&(identical(other.replyTo, replyTo) || other.replyTo == replyTo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,clientMessageId,seq,syncSeq,kind,isMine,text,place,recalled,createdAt,sender,hiddenByBlock,heartCount,isHeartedByMe,replyTo);
}



}

/// @nodoc
abstract mixin class _$ChatMessageDtoCopyWith<$Res> implements $ChatMessageDtoCopyWith<$Res> {
  factory _$ChatMessageDtoCopyWith(_ChatMessageDto value, $Res Function(_ChatMessageDto) _then) = __$ChatMessageDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String? clientMessageId, int seq, int syncSeq, String kind, bool isMine, String? text, ChatPlaceDto? place, bool recalled, DateTime createdAt, ProfileSummaryDto? sender, bool hiddenByBlock, int heartCount, bool isHeartedByMe, ReplyToDto? replyTo
});


@override $ChatPlaceDtoCopyWith<$Res>? get place;@override $ProfileSummaryDtoCopyWith<$Res>? get sender;@override $ReplyToDtoCopyWith<$Res>? get replyTo;

}
/// @nodoc
class __$ChatMessageDtoCopyWithImpl<$Res>
    implements _$ChatMessageDtoCopyWith<$Res> {
  __$ChatMessageDtoCopyWithImpl(this._self, this._then);

  final _ChatMessageDto _self;
  final $Res Function(_ChatMessageDto) _then;

/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clientMessageId = freezed,Object? seq = null,Object? syncSeq = null,Object? kind = null,Object? isMine = null,Object? text = freezed,Object? place = freezed,Object? recalled = null,Object? createdAt = null,Object? sender = freezed,Object? hiddenByBlock = null,Object? heartCount = null,Object? isHeartedByMe = null,Object? replyTo = freezed,}) {
  return _then(_ChatMessageDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientMessageId: freezed == clientMessageId ? _self.clientMessageId : clientMessageId // ignore: cast_nullable_to_non_nullable
as String?,seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,syncSeq: null == syncSeq ? _self.syncSeq : syncSeq // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as ChatPlaceDto?,recalled: null == recalled ? _self.recalled : recalled // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,sender: freezed == sender ? _self.sender : sender // ignore: cast_nullable_to_non_nullable
as ProfileSummaryDto?,hiddenByBlock: null == hiddenByBlock ? _self.hiddenByBlock : hiddenByBlock // ignore: cast_nullable_to_non_nullable
as bool,heartCount: null == heartCount ? _self.heartCount : heartCount // ignore: cast_nullable_to_non_nullable
as int,isHeartedByMe: null == isHeartedByMe ? _self.isHeartedByMe : isHeartedByMe // ignore: cast_nullable_to_non_nullable
as bool,replyTo: freezed == replyTo ? _self.replyTo : replyTo // ignore: cast_nullable_to_non_nullable
as ReplyToDto?,
  ));
}

/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatPlaceDtoCopyWith<$Res>? get place {
    if (_self.place == null) {
    return null;
  }

  return $ChatPlaceDtoCopyWith<$Res>(_self.place!, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSummaryDtoCopyWith<$Res>? get sender {
    if (_self.sender == null) {
    return null;
  }

  return $ProfileSummaryDtoCopyWith<$Res>(_self.sender!, (value) {
    return _then(_self.copyWith(sender: value));
  });
}/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReplyToDtoCopyWith<$Res>? get replyTo {
    if (_self.replyTo == null) {
    return null;
  }

  return $ReplyToDtoCopyWith<$Res>(_self.replyTo!, (value) {
    return _then(_self.copyWith(replyTo: value));
  });
}
}


/// @nodoc
mixin _$ChatMessagePageDto {

 List<ChatMessageDto> get messages; int get latestSyncSeq; bool get hasMore;
/// Create a copy of ChatMessagePageDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessagePageDtoCopyWith<ChatMessagePageDto> get copyWith => _$ChatMessagePageDtoCopyWithImpl<ChatMessagePageDto>(this as ChatMessagePageDto, _$identity);

  /// Serializes this ChatMessagePageDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatMessagePageDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessagePageDto&&const DeepCollectionEquality().equals(other.messages, _this.messages)&&(identical(other.latestSyncSeq, _this.latestSyncSeq) || other.latestSyncSeq == _this.latestSyncSeq)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatMessagePageDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.messages),_this.latestSyncSeq,_this.hasMore);
}



}

/// @nodoc
abstract mixin class $ChatMessagePageDtoCopyWith<$Res>  {
  factory $ChatMessagePageDtoCopyWith(ChatMessagePageDto value, $Res Function(ChatMessagePageDto) _then) = _$ChatMessagePageDtoCopyWithImpl;
@useResult
$Res call({
 List<ChatMessageDto> messages, int latestSyncSeq, bool hasMore
});




}
/// @nodoc
class _$ChatMessagePageDtoCopyWithImpl<$Res>
    implements $ChatMessagePageDtoCopyWith<$Res> {
  _$ChatMessagePageDtoCopyWithImpl(this._self, this._then);

  final ChatMessagePageDto _self;
  final $Res Function(ChatMessagePageDto) _then;

/// Create a copy of ChatMessagePageDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? messages = null,Object? latestSyncSeq = null,Object? hasMore = null,}) {
  return _then(ChatMessagePageDto(
messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as List<ChatMessageDto>,latestSyncSeq: null == latestSyncSeq ? _self.latestSyncSeq : latestSyncSeq // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatMessagePageDto].
extension ChatMessagePageDtoPatterns on ChatMessagePageDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatMessagePageDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatMessagePageDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatMessagePageDto value)  $default,){
final _that = this;
switch (_that) {
case _ChatMessagePageDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatMessagePageDto value)?  $default,){
final _that = this;
switch (_that) {
case _ChatMessagePageDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ChatMessageDto> messages,  int latestSyncSeq,  bool hasMore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMessagePageDto() when $default != null:
return $default(_that.messages,_that.latestSyncSeq,_that.hasMore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ChatMessageDto> messages,  int latestSyncSeq,  bool hasMore)  $default,) {final _that = this;
switch (_that) {
case _ChatMessagePageDto():
return $default(_that.messages,_that.latestSyncSeq,_that.hasMore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ChatMessageDto> messages,  int latestSyncSeq,  bool hasMore)?  $default,) {final _that = this;
switch (_that) {
case _ChatMessagePageDto() when $default != null:
return $default(_that.messages,_that.latestSyncSeq,_that.hasMore);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatMessagePageDto implements ChatMessagePageDto {
  const _ChatMessagePageDto({required  List<ChatMessageDto> messages, required this.latestSyncSeq, required this.hasMore}): _messages = messages;
  factory _ChatMessagePageDto.fromJson(Map<String, dynamic> json) => _$ChatMessagePageDtoFromJson(json);

 final  List<ChatMessageDto> _messages;
@override List<ChatMessageDto> get messages {
  if (_messages is EqualUnmodifiableListView) return _messages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_messages);
}

@override final  int latestSyncSeq;
@override final  bool hasMore;

/// Create a copy of ChatMessagePageDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatMessagePageDtoCopyWith<_ChatMessagePageDto> get copyWith => __$ChatMessagePageDtoCopyWithImpl<_ChatMessagePageDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatMessagePageDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMessagePageDto&&const DeepCollectionEquality().equals(other.messages, _messages)&&(identical(other.latestSyncSeq, latestSyncSeq) || other.latestSyncSeq == latestSyncSeq)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_messages),latestSyncSeq,hasMore);
}



}

/// @nodoc
abstract mixin class _$ChatMessagePageDtoCopyWith<$Res> implements $ChatMessagePageDtoCopyWith<$Res> {
  factory _$ChatMessagePageDtoCopyWith(_ChatMessagePageDto value, $Res Function(_ChatMessagePageDto) _then) = __$ChatMessagePageDtoCopyWithImpl;
@override @useResult
$Res call({
 List<ChatMessageDto> messages, int latestSyncSeq, bool hasMore
});




}
/// @nodoc
class __$ChatMessagePageDtoCopyWithImpl<$Res>
    implements _$ChatMessagePageDtoCopyWith<$Res> {
  __$ChatMessagePageDtoCopyWithImpl(this._self, this._then);

  final _ChatMessagePageDto _self;
  final $Res Function(_ChatMessagePageDto) _then;

/// Create a copy of ChatMessagePageDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? messages = null,Object? latestSyncSeq = null,Object? hasMore = null,}) {
  return _then(_ChatMessagePageDto(
messages: null == messages ? _self._messages : messages // ignore: cast_nullable_to_non_nullable
as List<ChatMessageDto>,latestSyncSeq: null == latestSyncSeq ? _self.latestSyncSeq : latestSyncSeq // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
