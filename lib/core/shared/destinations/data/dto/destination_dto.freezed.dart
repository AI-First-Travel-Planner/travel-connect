// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'destination_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DestinationDto {

 String get id; String get code; String get name; String? get timezone;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DestinationDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DestinationDto;
  return Object.hash(runtimeType,_this.id,_this.code,_this.name,_this.timezone);
}

@override
String toString() {
  final _this = this as DestinationDto;
  return 'DestinationDto(id: ${_this.id}, code: ${_this.code}, name: ${_this.name}, timezone: ${_this.timezone})';
}


}

/// @nodoc
abstract mixin class $DestinationDtoCopyWith<$Res>  {
  factory $DestinationDtoCopyWith(DestinationDto value, $Res Function(DestinationDto) _then) = _$DestinationDtoCopyWithImpl;
@useResult
$Res call({
 String id, String code, String name, String? timezone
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? name = null,Object? timezone = freezed,}) {
  return _then(DestinationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String code,  String name,  String? timezone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DestinationDto() when $default != null:
return $default(_that.id,_that.code,_that.name,_that.timezone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String code,  String name,  String? timezone)  $default,) {final _that = this;
switch (_that) {
case _DestinationDto():
return $default(_that.id,_that.code,_that.name,_that.timezone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String code,  String name,  String? timezone)?  $default,) {final _that = this;
switch (_that) {
case _DestinationDto() when $default != null:
return $default(_that.id,_that.code,_that.name,_that.timezone);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DestinationDto implements DestinationDto {
  const _DestinationDto({required this.id, required this.code, required this.name, this.timezone});
  factory _DestinationDto.fromJson(Map<String, dynamic> json) => _$DestinationDtoFromJson(json);

@override final  String id;
@override final  String code;
@override final  String name;
@override final  String? timezone;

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DestinationDto&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.timezone, timezone) || other.timezone == timezone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,code,name,timezone);
}

@override
String toString() {
    return 'DestinationDto(id: $id, code: $code, name: $name, timezone: $timezone)';
}


}

/// @nodoc
abstract mixin class _$DestinationDtoCopyWith<$Res> implements $DestinationDtoCopyWith<$Res> {
  factory _$DestinationDtoCopyWith(_DestinationDto value, $Res Function(_DestinationDto) _then) = __$DestinationDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String code, String name, String? timezone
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? name = null,Object? timezone = freezed,}) {
  return _then(_DestinationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$DestinationPaginationDto {

 int get limit; int get offset; int get total;
/// Create a copy of DestinationPaginationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DestinationPaginationDtoCopyWith<DestinationPaginationDto> get copyWith => _$DestinationPaginationDtoCopyWithImpl<DestinationPaginationDto>(this as DestinationPaginationDto, _$identity);

  /// Serializes this DestinationPaginationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DestinationPaginationDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DestinationPaginationDto&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.offset, _this.offset) || other.offset == _this.offset)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DestinationPaginationDto;
  return Object.hash(runtimeType,_this.limit,_this.offset,_this.total);
}

@override
String toString() {
  final _this = this as DestinationPaginationDto;
  return 'DestinationPaginationDto(limit: ${_this.limit}, offset: ${_this.offset}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $DestinationPaginationDtoCopyWith<$Res>  {
  factory $DestinationPaginationDtoCopyWith(DestinationPaginationDto value, $Res Function(DestinationPaginationDto) _then) = _$DestinationPaginationDtoCopyWithImpl;
@useResult
$Res call({
 int limit, int offset, int total
});




}
/// @nodoc
class _$DestinationPaginationDtoCopyWithImpl<$Res>
    implements $DestinationPaginationDtoCopyWith<$Res> {
  _$DestinationPaginationDtoCopyWithImpl(this._self, this._then);

  final DestinationPaginationDto _self;
  final $Res Function(DestinationPaginationDto) _then;

/// Create a copy of DestinationPaginationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? limit = null,Object? offset = null,Object? total = null,}) {
  return _then(DestinationPaginationDto(
limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DestinationPaginationDto].
extension DestinationPaginationDtoPatterns on DestinationPaginationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DestinationPaginationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DestinationPaginationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DestinationPaginationDto value)  $default,){
final _that = this;
switch (_that) {
case _DestinationPaginationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DestinationPaginationDto value)?  $default,){
final _that = this;
switch (_that) {
case _DestinationPaginationDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int limit,  int offset,  int total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DestinationPaginationDto() when $default != null:
return $default(_that.limit,_that.offset,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int limit,  int offset,  int total)  $default,) {final _that = this;
switch (_that) {
case _DestinationPaginationDto():
return $default(_that.limit,_that.offset,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int limit,  int offset,  int total)?  $default,) {final _that = this;
switch (_that) {
case _DestinationPaginationDto() when $default != null:
return $default(_that.limit,_that.offset,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DestinationPaginationDto implements DestinationPaginationDto {
  const _DestinationPaginationDto({required this.limit, required this.offset, required this.total});
  factory _DestinationPaginationDto.fromJson(Map<String, dynamic> json) => _$DestinationPaginationDtoFromJson(json);

@override final  int limit;
@override final  int offset;
@override final  int total;

/// Create a copy of DestinationPaginationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DestinationPaginationDtoCopyWith<_DestinationPaginationDto> get copyWith => __$DestinationPaginationDtoCopyWithImpl<_DestinationPaginationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DestinationPaginationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DestinationPaginationDto&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.offset, offset) || other.offset == offset)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,limit,offset,total);
}

@override
String toString() {
    return 'DestinationPaginationDto(limit: $limit, offset: $offset, total: $total)';
}


}

/// @nodoc
abstract mixin class _$DestinationPaginationDtoCopyWith<$Res> implements $DestinationPaginationDtoCopyWith<$Res> {
  factory _$DestinationPaginationDtoCopyWith(_DestinationPaginationDto value, $Res Function(_DestinationPaginationDto) _then) = __$DestinationPaginationDtoCopyWithImpl;
@override @useResult
$Res call({
 int limit, int offset, int total
});




}
/// @nodoc
class __$DestinationPaginationDtoCopyWithImpl<$Res>
    implements _$DestinationPaginationDtoCopyWith<$Res> {
  __$DestinationPaginationDtoCopyWithImpl(this._self, this._then);

  final _DestinationPaginationDto _self;
  final $Res Function(_DestinationPaginationDto) _then;

/// Create a copy of DestinationPaginationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? limit = null,Object? offset = null,Object? total = null,}) {
  return _then(_DestinationPaginationDto(
limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
