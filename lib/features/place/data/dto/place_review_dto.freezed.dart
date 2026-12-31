// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'place_review_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PlaceReviewDto {

 String get id; ProfileSummaryDto get author; int get stars; String? get content; bool get isMine; DateTime get createdAt;
/// Create a copy of PlaceReviewDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceReviewDtoCopyWith<PlaceReviewDto> get copyWith => _$PlaceReviewDtoCopyWithImpl<PlaceReviewDto>(this as PlaceReviewDto, _$identity);

  /// Serializes this PlaceReviewDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlaceReviewDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceReviewDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.author, _this.author) || other.author == _this.author)&&(identical(other.stars, _this.stars) || other.stars == _this.stars)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.isMine, _this.isMine) || other.isMine == _this.isMine)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlaceReviewDto;
  return Object.hash(runtimeType,_this.id,_this.author,_this.stars,_this.content,_this.isMine,_this.createdAt);
}



}

/// @nodoc
abstract mixin class $PlaceReviewDtoCopyWith<$Res>  {
  factory $PlaceReviewDtoCopyWith(PlaceReviewDto value, $Res Function(PlaceReviewDto) _then) = _$PlaceReviewDtoCopyWithImpl;
@useResult
$Res call({
 String id, ProfileSummaryDto author, int stars, String? content, bool isMine, DateTime createdAt
});


$ProfileSummaryDtoCopyWith<$Res> get author;

}
/// @nodoc
class _$PlaceReviewDtoCopyWithImpl<$Res>
    implements $PlaceReviewDtoCopyWith<$Res> {
  _$PlaceReviewDtoCopyWithImpl(this._self, this._then);

  final PlaceReviewDto _self;
  final $Res Function(PlaceReviewDto) _then;

/// Create a copy of PlaceReviewDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? author = null,Object? stars = null,Object? content = freezed,Object? isMine = null,Object? createdAt = null,}) {
  return _then(PlaceReviewDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as ProfileSummaryDto,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of PlaceReviewDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSummaryDtoCopyWith<$Res> get author {
  
  return $ProfileSummaryDtoCopyWith<$Res>(_self.author, (value) {
    return _then(_self.copyWith(author: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlaceReviewDto].
extension PlaceReviewDtoPatterns on PlaceReviewDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaceReviewDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaceReviewDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaceReviewDto value)  $default,){
final _that = this;
switch (_that) {
case _PlaceReviewDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaceReviewDto value)?  $default,){
final _that = this;
switch (_that) {
case _PlaceReviewDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ProfileSummaryDto author,  int stars,  String? content,  bool isMine,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaceReviewDto() when $default != null:
return $default(_that.id,_that.author,_that.stars,_that.content,_that.isMine,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ProfileSummaryDto author,  int stars,  String? content,  bool isMine,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _PlaceReviewDto():
return $default(_that.id,_that.author,_that.stars,_that.content,_that.isMine,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ProfileSummaryDto author,  int stars,  String? content,  bool isMine,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _PlaceReviewDto() when $default != null:
return $default(_that.id,_that.author,_that.stars,_that.content,_that.isMine,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlaceReviewDto implements PlaceReviewDto {
  const _PlaceReviewDto({required this.id, required this.author, required this.stars, this.content, this.isMine = false, required this.createdAt});
  factory _PlaceReviewDto.fromJson(Map<String, dynamic> json) => _$PlaceReviewDtoFromJson(json);

@override final  String id;
@override final  ProfileSummaryDto author;
@override final  int stars;
@override final  String? content;
@override@JsonKey() final  bool isMine;
@override final  DateTime createdAt;

/// Create a copy of PlaceReviewDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceReviewDtoCopyWith<_PlaceReviewDto> get copyWith => __$PlaceReviewDtoCopyWithImpl<_PlaceReviewDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlaceReviewDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceReviewDto&&(identical(other.id, id) || other.id == id)&&(identical(other.author, author) || other.author == author)&&(identical(other.stars, stars) || other.stars == stars)&&(identical(other.content, content) || other.content == content)&&(identical(other.isMine, isMine) || other.isMine == isMine)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,author,stars,content,isMine,createdAt);
}



}

/// @nodoc
abstract mixin class _$PlaceReviewDtoCopyWith<$Res> implements $PlaceReviewDtoCopyWith<$Res> {
  factory _$PlaceReviewDtoCopyWith(_PlaceReviewDto value, $Res Function(_PlaceReviewDto) _then) = __$PlaceReviewDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, ProfileSummaryDto author, int stars, String? content, bool isMine, DateTime createdAt
});


@override $ProfileSummaryDtoCopyWith<$Res> get author;

}
/// @nodoc
class __$PlaceReviewDtoCopyWithImpl<$Res>
    implements _$PlaceReviewDtoCopyWith<$Res> {
  __$PlaceReviewDtoCopyWithImpl(this._self, this._then);

  final _PlaceReviewDto _self;
  final $Res Function(_PlaceReviewDto) _then;

/// Create a copy of PlaceReviewDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? author = null,Object? stars = null,Object? content = freezed,Object? isMine = null,Object? createdAt = null,}) {
  return _then(_PlaceReviewDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as ProfileSummaryDto,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of PlaceReviewDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSummaryDtoCopyWith<$Res> get author {
  
  return $ProfileSummaryDtoCopyWith<$Res>(_self.author, (value) {
    return _then(_self.copyWith(author: value));
  });
}
}


/// @nodoc
mixin _$PlaceReviewSummaryDto {

 int get count; double? get averageStars; PlaceReviewDto? get myReview;
/// Create a copy of PlaceReviewSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceReviewSummaryDtoCopyWith<PlaceReviewSummaryDto> get copyWith => _$PlaceReviewSummaryDtoCopyWithImpl<PlaceReviewSummaryDto>(this as PlaceReviewSummaryDto, _$identity);

  /// Serializes this PlaceReviewSummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlaceReviewSummaryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceReviewSummaryDto&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.averageStars, _this.averageStars) || other.averageStars == _this.averageStars)&&(identical(other.myReview, _this.myReview) || other.myReview == _this.myReview));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlaceReviewSummaryDto;
  return Object.hash(runtimeType,_this.count,_this.averageStars,_this.myReview);
}



}

/// @nodoc
abstract mixin class $PlaceReviewSummaryDtoCopyWith<$Res>  {
  factory $PlaceReviewSummaryDtoCopyWith(PlaceReviewSummaryDto value, $Res Function(PlaceReviewSummaryDto) _then) = _$PlaceReviewSummaryDtoCopyWithImpl;
@useResult
$Res call({
 int count, double? averageStars, PlaceReviewDto? myReview
});


$PlaceReviewDtoCopyWith<$Res>? get myReview;

}
/// @nodoc
class _$PlaceReviewSummaryDtoCopyWithImpl<$Res>
    implements $PlaceReviewSummaryDtoCopyWith<$Res> {
  _$PlaceReviewSummaryDtoCopyWithImpl(this._self, this._then);

  final PlaceReviewSummaryDto _self;
  final $Res Function(PlaceReviewSummaryDto) _then;

/// Create a copy of PlaceReviewSummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? count = null,Object? averageStars = freezed,Object? myReview = freezed,}) {
  return _then(PlaceReviewSummaryDto(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,averageStars: freezed == averageStars ? _self.averageStars : averageStars // ignore: cast_nullable_to_non_nullable
as double?,myReview: freezed == myReview ? _self.myReview : myReview // ignore: cast_nullable_to_non_nullable
as PlaceReviewDto?,
  ));
}
/// Create a copy of PlaceReviewSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceReviewDtoCopyWith<$Res>? get myReview {
    if (_self.myReview == null) {
    return null;
  }

  return $PlaceReviewDtoCopyWith<$Res>(_self.myReview!, (value) {
    return _then(_self.copyWith(myReview: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlaceReviewSummaryDto].
extension PlaceReviewSummaryDtoPatterns on PlaceReviewSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaceReviewSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaceReviewSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaceReviewSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _PlaceReviewSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaceReviewSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _PlaceReviewSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int count,  double? averageStars,  PlaceReviewDto? myReview)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaceReviewSummaryDto() when $default != null:
return $default(_that.count,_that.averageStars,_that.myReview);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int count,  double? averageStars,  PlaceReviewDto? myReview)  $default,) {final _that = this;
switch (_that) {
case _PlaceReviewSummaryDto():
return $default(_that.count,_that.averageStars,_that.myReview);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int count,  double? averageStars,  PlaceReviewDto? myReview)?  $default,) {final _that = this;
switch (_that) {
case _PlaceReviewSummaryDto() when $default != null:
return $default(_that.count,_that.averageStars,_that.myReview);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlaceReviewSummaryDto implements PlaceReviewSummaryDto {
  const _PlaceReviewSummaryDto({required this.count, this.averageStars, this.myReview});
  factory _PlaceReviewSummaryDto.fromJson(Map<String, dynamic> json) => _$PlaceReviewSummaryDtoFromJson(json);

@override final  int count;
@override final  double? averageStars;
@override final  PlaceReviewDto? myReview;

/// Create a copy of PlaceReviewSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceReviewSummaryDtoCopyWith<_PlaceReviewSummaryDto> get copyWith => __$PlaceReviewSummaryDtoCopyWithImpl<_PlaceReviewSummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlaceReviewSummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceReviewSummaryDto&&(identical(other.count, count) || other.count == count)&&(identical(other.averageStars, averageStars) || other.averageStars == averageStars)&&(identical(other.myReview, myReview) || other.myReview == myReview));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,count,averageStars,myReview);
}



}

/// @nodoc
abstract mixin class _$PlaceReviewSummaryDtoCopyWith<$Res> implements $PlaceReviewSummaryDtoCopyWith<$Res> {
  factory _$PlaceReviewSummaryDtoCopyWith(_PlaceReviewSummaryDto value, $Res Function(_PlaceReviewSummaryDto) _then) = __$PlaceReviewSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 int count, double? averageStars, PlaceReviewDto? myReview
});


@override $PlaceReviewDtoCopyWith<$Res>? get myReview;

}
/// @nodoc
class __$PlaceReviewSummaryDtoCopyWithImpl<$Res>
    implements _$PlaceReviewSummaryDtoCopyWith<$Res> {
  __$PlaceReviewSummaryDtoCopyWithImpl(this._self, this._then);

  final _PlaceReviewSummaryDto _self;
  final $Res Function(_PlaceReviewSummaryDto) _then;

/// Create a copy of PlaceReviewSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? count = null,Object? averageStars = freezed,Object? myReview = freezed,}) {
  return _then(_PlaceReviewSummaryDto(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,averageStars: freezed == averageStars ? _self.averageStars : averageStars // ignore: cast_nullable_to_non_nullable
as double?,myReview: freezed == myReview ? _self.myReview : myReview // ignore: cast_nullable_to_non_nullable
as PlaceReviewDto?,
  ));
}

/// Create a copy of PlaceReviewSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceReviewDtoCopyWith<$Res>? get myReview {
    if (_self.myReview == null) {
    return null;
  }

  return $PlaceReviewDtoCopyWith<$Res>(_self.myReview!, (value) {
    return _then(_self.copyWith(myReview: value));
  });
}
}

// dart format on
