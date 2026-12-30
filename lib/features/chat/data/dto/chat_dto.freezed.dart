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

 String get id; String get title; List<ProfileSummaryDto> get participants; bool get canSend;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&const DeepCollectionEquality().equals(other.participants, _this.participants)&&(identical(other.canSend, _this.canSend) || other.canSend == _this.canSend));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ConversationDto;
  return Object.hash(runtimeType,_this.id,_this.title,const DeepCollectionEquality().hash(_this.participants),_this.canSend);
}

@override
String toString() {
  final _this = this as ConversationDto;
  return 'ConversationDto(id: ${_this.id}, title: ${_this.title}, participants: ${_this.participants}, canSend: ${_this.canSend})';
}


}

/// @nodoc
abstract mixin class $ConversationDtoCopyWith<$Res>  {
  factory $ConversationDtoCopyWith(ConversationDto value, $Res Function(ConversationDto) _then) = _$ConversationDtoCopyWithImpl;
@useResult
$Res call({
 String id, String title, List<ProfileSummaryDto> participants, bool canSend
});




}
/// @nodoc
class _$ConversationDtoCopyWithImpl<$Res>
    implements $ConversationDtoCopyWith<$Res> {
  _$ConversationDtoCopyWithImpl(this._self, this._then);

  final ConversationDto _self;
  final $Res Function(ConversationDto) _then;

/// Create a copy of ConversationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? participants = null,Object? canSend = null,}) {
  return _then(ConversationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,participants: null == participants ? _self.participants : participants // ignore: cast_nullable_to_non_nullable
as List<ProfileSummaryDto>,canSend: null == canSend ? _self.canSend : canSend // ignore: cast_nullable_to_non_nullable
as bool,
  ));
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  List<ProfileSummaryDto> participants,  bool canSend)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationDto() when $default != null:
return $default(_that.id,_that.title,_that.participants,_that.canSend);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  List<ProfileSummaryDto> participants,  bool canSend)  $default,) {final _that = this;
switch (_that) {
case _ConversationDto():
return $default(_that.id,_that.title,_that.participants,_that.canSend);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  List<ProfileSummaryDto> participants,  bool canSend)?  $default,) {final _that = this;
switch (_that) {
case _ConversationDto() when $default != null:
return $default(_that.id,_that.title,_that.participants,_that.canSend);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ConversationDto implements ConversationDto {
  const _ConversationDto({required this.id, required this.title, required  List<ProfileSummaryDto> participants, required this.canSend}): _participants = participants;
  factory _ConversationDto.fromJson(Map<String, dynamic> json) => _$ConversationDtoFromJson(json);

@override final  String id;
@override final  String title;
 final  List<ProfileSummaryDto> _participants;
@override List<ProfileSummaryDto> get participants {
  if (_participants is EqualUnmodifiableListView) return _participants;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_participants);
}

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationDto&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&const DeepCollectionEquality().equals(other.participants, _participants)&&(identical(other.canSend, canSend) || other.canSend == canSend));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,const DeepCollectionEquality().hash(_participants),canSend);
}

@override
String toString() {
    return 'ConversationDto(id: $id, title: $title, participants: $participants, canSend: $canSend)';
}


}

/// @nodoc
abstract mixin class _$ConversationDtoCopyWith<$Res> implements $ConversationDtoCopyWith<$Res> {
  factory _$ConversationDtoCopyWith(_ConversationDto value, $Res Function(_ConversationDto) _then) = __$ConversationDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, List<ProfileSummaryDto> participants, bool canSend
});




}
/// @nodoc
class __$ConversationDtoCopyWithImpl<$Res>
    implements _$ConversationDtoCopyWith<$Res> {
  __$ConversationDtoCopyWithImpl(this._self, this._then);

  final _ConversationDto _self;
  final $Res Function(_ConversationDto) _then;

/// Create a copy of ConversationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? participants = null,Object? canSend = null,}) {
  return _then(_ConversationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,participants: null == participants ? _self._participants : participants // ignore: cast_nullable_to_non_nullable
as List<ProfileSummaryDto>,canSend: null == canSend ? _self.canSend : canSend // ignore: cast_nullable_to_non_nullable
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
mixin _$ChatMessageDto {

 String get id; String? get clientMessageId; int get seq; int get syncSeq; String get kind; bool get isMine; String? get text; ChatPlaceDto? get place; bool get recalled; DateTime get createdAt;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessageDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.clientMessageId, _this.clientMessageId) || other.clientMessageId == _this.clientMessageId)&&(identical(other.seq, _this.seq) || other.seq == _this.seq)&&(identical(other.syncSeq, _this.syncSeq) || other.syncSeq == _this.syncSeq)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.isMine, _this.isMine) || other.isMine == _this.isMine)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.recalled, _this.recalled) || other.recalled == _this.recalled)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatMessageDto;
  return Object.hash(runtimeType,_this.id,_this.clientMessageId,_this.seq,_this.syncSeq,_this.kind,_this.isMine,_this.text,_this.place,_this.recalled,_this.createdAt);
}



}

/// @nodoc
abstract mixin class $ChatMessageDtoCopyWith<$Res>  {
  factory $ChatMessageDtoCopyWith(ChatMessageDto value, $Res Function(ChatMessageDto) _then) = _$ChatMessageDtoCopyWithImpl;
@useResult
$Res call({
 String id, String? clientMessageId, int seq, int syncSeq, String kind, bool isMine, String? text, ChatPlaceDto? place, bool recalled, DateTime createdAt
});


$ChatPlaceDtoCopyWith<$Res>? get place;

}
/// @nodoc
class _$ChatMessageDtoCopyWithImpl<$Res>
    implements $ChatMessageDtoCopyWith<$Res> {
  _$ChatMessageDtoCopyWithImpl(this._self, this._then);

  final ChatMessageDto _self;
  final $Res Function(ChatMessageDto) _then;

/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? clientMessageId = freezed,Object? seq = null,Object? syncSeq = null,Object? kind = null,Object? isMine = null,Object? text = freezed,Object? place = freezed,Object? recalled = null,Object? createdAt = null,}) {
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
as DateTime,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? clientMessageId,  int seq,  int syncSeq,  String kind,  bool isMine,  String? text,  ChatPlaceDto? place,  bool recalled,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMessageDto() when $default != null:
return $default(_that.id,_that.clientMessageId,_that.seq,_that.syncSeq,_that.kind,_that.isMine,_that.text,_that.place,_that.recalled,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? clientMessageId,  int seq,  int syncSeq,  String kind,  bool isMine,  String? text,  ChatPlaceDto? place,  bool recalled,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _ChatMessageDto():
return $default(_that.id,_that.clientMessageId,_that.seq,_that.syncSeq,_that.kind,_that.isMine,_that.text,_that.place,_that.recalled,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? clientMessageId,  int seq,  int syncSeq,  String kind,  bool isMine,  String? text,  ChatPlaceDto? place,  bool recalled,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _ChatMessageDto() when $default != null:
return $default(_that.id,_that.clientMessageId,_that.seq,_that.syncSeq,_that.kind,_that.isMine,_that.text,_that.place,_that.recalled,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatMessageDto implements ChatMessageDto {
  const _ChatMessageDto({required this.id, this.clientMessageId, required this.seq, required this.syncSeq, required this.kind, required this.isMine, this.text, this.place, required this.recalled, required this.createdAt});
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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMessageDto&&(identical(other.id, id) || other.id == id)&&(identical(other.clientMessageId, clientMessageId) || other.clientMessageId == clientMessageId)&&(identical(other.seq, seq) || other.seq == seq)&&(identical(other.syncSeq, syncSeq) || other.syncSeq == syncSeq)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.isMine, isMine) || other.isMine == isMine)&&(identical(other.text, text) || other.text == text)&&(identical(other.place, place) || other.place == place)&&(identical(other.recalled, recalled) || other.recalled == recalled)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,clientMessageId,seq,syncSeq,kind,isMine,text,place,recalled,createdAt);
}



}

/// @nodoc
abstract mixin class _$ChatMessageDtoCopyWith<$Res> implements $ChatMessageDtoCopyWith<$Res> {
  factory _$ChatMessageDtoCopyWith(_ChatMessageDto value, $Res Function(_ChatMessageDto) _then) = __$ChatMessageDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String? clientMessageId, int seq, int syncSeq, String kind, bool isMine, String? text, ChatPlaceDto? place, bool recalled, DateTime createdAt
});


@override $ChatPlaceDtoCopyWith<$Res>? get place;

}
/// @nodoc
class __$ChatMessageDtoCopyWithImpl<$Res>
    implements _$ChatMessageDtoCopyWith<$Res> {
  __$ChatMessageDtoCopyWithImpl(this._self, this._then);

  final _ChatMessageDto _self;
  final $Res Function(_ChatMessageDto) _then;

/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clientMessageId = freezed,Object? seq = null,Object? syncSeq = null,Object? kind = null,Object? isMine = null,Object? text = freezed,Object? place = freezed,Object? recalled = null,Object? createdAt = null,}) {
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
as DateTime,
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
