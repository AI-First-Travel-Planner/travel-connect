// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'media_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UploadDto {

 String get url; String get method; String get fileField; Map<String, String> get fields; DateTime get expiresAt;
/// Create a copy of UploadDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadDtoCopyWith<UploadDto> get copyWith => _$UploadDtoCopyWithImpl<UploadDto>(this as UploadDto, _$identity);

  /// Serializes this UploadDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UploadDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadDto&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.method, _this.method) || other.method == _this.method)&&(identical(other.fileField, _this.fileField) || other.fileField == _this.fileField)&&const DeepCollectionEquality().equals(other.fields, _this.fields)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UploadDto;
  return Object.hash(runtimeType,_this.url,_this.method,_this.fileField,const DeepCollectionEquality().hash(_this.fields),_this.expiresAt);
}



}

/// @nodoc
abstract mixin class $UploadDtoCopyWith<$Res>  {
  factory $UploadDtoCopyWith(UploadDto value, $Res Function(UploadDto) _then) = _$UploadDtoCopyWithImpl;
@useResult
$Res call({
 String url, String method, String fileField, Map<String, String> fields, DateTime expiresAt
});




}
/// @nodoc
class _$UploadDtoCopyWithImpl<$Res>
    implements $UploadDtoCopyWith<$Res> {
  _$UploadDtoCopyWithImpl(this._self, this._then);

  final UploadDto _self;
  final $Res Function(UploadDto) _then;

/// Create a copy of UploadDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? method = null,Object? fileField = null,Object? fields = null,Object? expiresAt = null,}) {
  return _then(UploadDto(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,fileField: null == fileField ? _self.fileField : fileField // ignore: cast_nullable_to_non_nullable
as String,fields: null == fields ? _self.fields : fields // ignore: cast_nullable_to_non_nullable
as Map<String, String>,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [UploadDto].
extension UploadDtoPatterns on UploadDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UploadDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UploadDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UploadDto value)  $default,){
final _that = this;
switch (_that) {
case _UploadDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UploadDto value)?  $default,){
final _that = this;
switch (_that) {
case _UploadDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String url,  String method,  String fileField,  Map<String, String> fields,  DateTime expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UploadDto() when $default != null:
return $default(_that.url,_that.method,_that.fileField,_that.fields,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String url,  String method,  String fileField,  Map<String, String> fields,  DateTime expiresAt)  $default,) {final _that = this;
switch (_that) {
case _UploadDto():
return $default(_that.url,_that.method,_that.fileField,_that.fields,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String url,  String method,  String fileField,  Map<String, String> fields,  DateTime expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _UploadDto() when $default != null:
return $default(_that.url,_that.method,_that.fileField,_that.fields,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UploadDto implements UploadDto {
  const _UploadDto({required this.url, required this.method, required this.fileField, required  Map<String, String> fields, required this.expiresAt}): _fields = fields;
  factory _UploadDto.fromJson(Map<String, dynamic> json) => _$UploadDtoFromJson(json);

@override final  String url;
@override final  String method;
@override final  String fileField;
 final  Map<String, String> _fields;
@override Map<String, String> get fields {
  if (_fields is EqualUnmodifiableMapView) return _fields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_fields);
}

@override final  DateTime expiresAt;

/// Create a copy of UploadDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UploadDtoCopyWith<_UploadDto> get copyWith => __$UploadDtoCopyWithImpl<_UploadDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UploadDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UploadDto&&(identical(other.url, url) || other.url == url)&&(identical(other.method, method) || other.method == method)&&(identical(other.fileField, fileField) || other.fileField == fileField)&&const DeepCollectionEquality().equals(other.fields, _fields)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,url,method,fileField,const DeepCollectionEquality().hash(_fields),expiresAt);
}



}

/// @nodoc
abstract mixin class _$UploadDtoCopyWith<$Res> implements $UploadDtoCopyWith<$Res> {
  factory _$UploadDtoCopyWith(_UploadDto value, $Res Function(_UploadDto) _then) = __$UploadDtoCopyWithImpl;
@override @useResult
$Res call({
 String url, String method, String fileField, Map<String, String> fields, DateTime expiresAt
});




}
/// @nodoc
class __$UploadDtoCopyWithImpl<$Res>
    implements _$UploadDtoCopyWith<$Res> {
  __$UploadDtoCopyWithImpl(this._self, this._then);

  final _UploadDto _self;
  final $Res Function(_UploadDto) _then;

/// Create a copy of UploadDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? method = null,Object? fileField = null,Object? fields = null,Object? expiresAt = null,}) {
  return _then(_UploadDto(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,fileField: null == fileField ? _self.fileField : fileField // ignore: cast_nullable_to_non_nullable
as String,fields: null == fields ? _self._fields : fields // ignore: cast_nullable_to_non_nullable
as Map<String, String>,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$MediaDto {

 String get mediaId; String get kind; String get status; String get moderation; String? get rejectionReason; String? get failureReason; int? get width; int? get height; String? get url; String? get thumbUrl; UploadDto? get upload;
/// Create a copy of MediaDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaDtoCopyWith<MediaDto> get copyWith => _$MediaDtoCopyWithImpl<MediaDto>(this as MediaDto, _$identity);

  /// Serializes this MediaDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MediaDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaDto&&(identical(other.mediaId, _this.mediaId) || other.mediaId == _this.mediaId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.moderation, _this.moderation) || other.moderation == _this.moderation)&&(identical(other.rejectionReason, _this.rejectionReason) || other.rejectionReason == _this.rejectionReason)&&(identical(other.failureReason, _this.failureReason) || other.failureReason == _this.failureReason)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.thumbUrl, _this.thumbUrl) || other.thumbUrl == _this.thumbUrl)&&(identical(other.upload, _this.upload) || other.upload == _this.upload));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MediaDto;
  return Object.hash(runtimeType,_this.mediaId,_this.kind,_this.status,_this.moderation,_this.rejectionReason,_this.failureReason,_this.width,_this.height,_this.url,_this.thumbUrl,_this.upload);
}



}

/// @nodoc
abstract mixin class $MediaDtoCopyWith<$Res>  {
  factory $MediaDtoCopyWith(MediaDto value, $Res Function(MediaDto) _then) = _$MediaDtoCopyWithImpl;
@useResult
$Res call({
 String mediaId, String kind, String status, String moderation, String? rejectionReason, String? failureReason, int? width, int? height, String? url, String? thumbUrl, UploadDto? upload
});


$UploadDtoCopyWith<$Res>? get upload;

}
/// @nodoc
class _$MediaDtoCopyWithImpl<$Res>
    implements $MediaDtoCopyWith<$Res> {
  _$MediaDtoCopyWithImpl(this._self, this._then);

  final MediaDto _self;
  final $Res Function(MediaDto) _then;

/// Create a copy of MediaDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mediaId = null,Object? kind = null,Object? status = null,Object? moderation = null,Object? rejectionReason = freezed,Object? failureReason = freezed,Object? width = freezed,Object? height = freezed,Object? url = freezed,Object? thumbUrl = freezed,Object? upload = freezed,}) {
  return _then(MediaDto(
mediaId: null == mediaId ? _self.mediaId : mediaId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,moderation: null == moderation ? _self.moderation : moderation // ignore: cast_nullable_to_non_nullable
as String,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,failureReason: freezed == failureReason ? _self.failureReason : failureReason // ignore: cast_nullable_to_non_nullable
as String?,width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,upload: freezed == upload ? _self.upload : upload // ignore: cast_nullable_to_non_nullable
as UploadDto?,
  ));
}
/// Create a copy of MediaDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UploadDtoCopyWith<$Res>? get upload {
    if (_self.upload == null) {
    return null;
  }

  return $UploadDtoCopyWith<$Res>(_self.upload!, (value) {
    return _then(_self.copyWith(upload: value));
  });
}
}


/// Adds pattern-matching-related methods to [MediaDto].
extension MediaDtoPatterns on MediaDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MediaDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MediaDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MediaDto value)  $default,){
final _that = this;
switch (_that) {
case _MediaDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MediaDto value)?  $default,){
final _that = this;
switch (_that) {
case _MediaDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String mediaId,  String kind,  String status,  String moderation,  String? rejectionReason,  String? failureReason,  int? width,  int? height,  String? url,  String? thumbUrl,  UploadDto? upload)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MediaDto() when $default != null:
return $default(_that.mediaId,_that.kind,_that.status,_that.moderation,_that.rejectionReason,_that.failureReason,_that.width,_that.height,_that.url,_that.thumbUrl,_that.upload);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String mediaId,  String kind,  String status,  String moderation,  String? rejectionReason,  String? failureReason,  int? width,  int? height,  String? url,  String? thumbUrl,  UploadDto? upload)  $default,) {final _that = this;
switch (_that) {
case _MediaDto():
return $default(_that.mediaId,_that.kind,_that.status,_that.moderation,_that.rejectionReason,_that.failureReason,_that.width,_that.height,_that.url,_that.thumbUrl,_that.upload);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String mediaId,  String kind,  String status,  String moderation,  String? rejectionReason,  String? failureReason,  int? width,  int? height,  String? url,  String? thumbUrl,  UploadDto? upload)?  $default,) {final _that = this;
switch (_that) {
case _MediaDto() when $default != null:
return $default(_that.mediaId,_that.kind,_that.status,_that.moderation,_that.rejectionReason,_that.failureReason,_that.width,_that.height,_that.url,_that.thumbUrl,_that.upload);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MediaDto implements MediaDto {
  const _MediaDto({required this.mediaId, required this.kind, required this.status, required this.moderation, this.rejectionReason, this.failureReason, this.width, this.height, this.url, this.thumbUrl, this.upload});
  factory _MediaDto.fromJson(Map<String, dynamic> json) => _$MediaDtoFromJson(json);

@override final  String mediaId;
@override final  String kind;
@override final  String status;
@override final  String moderation;
@override final  String? rejectionReason;
@override final  String? failureReason;
@override final  int? width;
@override final  int? height;
@override final  String? url;
@override final  String? thumbUrl;
@override final  UploadDto? upload;

/// Create a copy of MediaDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MediaDtoCopyWith<_MediaDto> get copyWith => __$MediaDtoCopyWithImpl<_MediaDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MediaDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MediaDto&&(identical(other.mediaId, mediaId) || other.mediaId == mediaId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.status, status) || other.status == status)&&(identical(other.moderation, moderation) || other.moderation == moderation)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason)&&(identical(other.failureReason, failureReason) || other.failureReason == failureReason)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.url, url) || other.url == url)&&(identical(other.thumbUrl, thumbUrl) || other.thumbUrl == thumbUrl)&&(identical(other.upload, upload) || other.upload == upload));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mediaId,kind,status,moderation,rejectionReason,failureReason,width,height,url,thumbUrl,upload);
}



}

/// @nodoc
abstract mixin class _$MediaDtoCopyWith<$Res> implements $MediaDtoCopyWith<$Res> {
  factory _$MediaDtoCopyWith(_MediaDto value, $Res Function(_MediaDto) _then) = __$MediaDtoCopyWithImpl;
@override @useResult
$Res call({
 String mediaId, String kind, String status, String moderation, String? rejectionReason, String? failureReason, int? width, int? height, String? url, String? thumbUrl, UploadDto? upload
});


@override $UploadDtoCopyWith<$Res>? get upload;

}
/// @nodoc
class __$MediaDtoCopyWithImpl<$Res>
    implements _$MediaDtoCopyWith<$Res> {
  __$MediaDtoCopyWithImpl(this._self, this._then);

  final _MediaDto _self;
  final $Res Function(_MediaDto) _then;

/// Create a copy of MediaDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mediaId = null,Object? kind = null,Object? status = null,Object? moderation = null,Object? rejectionReason = freezed,Object? failureReason = freezed,Object? width = freezed,Object? height = freezed,Object? url = freezed,Object? thumbUrl = freezed,Object? upload = freezed,}) {
  return _then(_MediaDto(
mediaId: null == mediaId ? _self.mediaId : mediaId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,moderation: null == moderation ? _self.moderation : moderation // ignore: cast_nullable_to_non_nullable
as String,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,failureReason: freezed == failureReason ? _self.failureReason : failureReason // ignore: cast_nullable_to_non_nullable
as String?,width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,upload: freezed == upload ? _self.upload : upload // ignore: cast_nullable_to_non_nullable
as UploadDto?,
  ));
}

/// Create a copy of MediaDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UploadDtoCopyWith<$Res>? get upload {
    if (_self.upload == null) {
    return null;
  }

  return $UploadDtoCopyWith<$Res>(_self.upload!, (value) {
    return _then(_self.copyWith(upload: value));
  });
}
}

// dart format on
