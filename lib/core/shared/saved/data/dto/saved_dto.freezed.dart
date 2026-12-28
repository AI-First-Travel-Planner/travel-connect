// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'saved_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SavedPlaceDto {

 String get id; String get type; String get name; String? get address; String? get category; String? get diningCategory;
/// Create a copy of SavedPlaceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedPlaceDtoCopyWith<SavedPlaceDto> get copyWith => _$SavedPlaceDtoCopyWithImpl<SavedPlaceDto>(this as SavedPlaceDto, _$identity);

  /// Serializes this SavedPlaceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SavedPlaceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedPlaceDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.diningCategory, _this.diningCategory) || other.diningCategory == _this.diningCategory));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SavedPlaceDto;
  return Object.hash(runtimeType,_this.id,_this.type,_this.name,_this.address,_this.category,_this.diningCategory);
}

@override
String toString() {
  final _this = this as SavedPlaceDto;
  return 'SavedPlaceDto(id: ${_this.id}, type: ${_this.type}, name: ${_this.name}, address: ${_this.address}, category: ${_this.category}, diningCategory: ${_this.diningCategory})';
}


}

/// @nodoc
abstract mixin class $SavedPlaceDtoCopyWith<$Res>  {
  factory $SavedPlaceDtoCopyWith(SavedPlaceDto value, $Res Function(SavedPlaceDto) _then) = _$SavedPlaceDtoCopyWithImpl;
@useResult
$Res call({
 String id, String type, String name, String? address, String? category, String? diningCategory
});




}
/// @nodoc
class _$SavedPlaceDtoCopyWithImpl<$Res>
    implements $SavedPlaceDtoCopyWith<$Res> {
  _$SavedPlaceDtoCopyWithImpl(this._self, this._then);

  final SavedPlaceDto _self;
  final $Res Function(SavedPlaceDto) _then;

/// Create a copy of SavedPlaceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? name = null,Object? address = freezed,Object? category = freezed,Object? diningCategory = freezed,}) {
  return _then(SavedPlaceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,diningCategory: freezed == diningCategory ? _self.diningCategory : diningCategory // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SavedPlaceDto].
extension SavedPlaceDtoPatterns on SavedPlaceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SavedPlaceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedPlaceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SavedPlaceDto value)  $default,){
final _that = this;
switch (_that) {
case _SavedPlaceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SavedPlaceDto value)?  $default,){
final _that = this;
switch (_that) {
case _SavedPlaceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String type,  String name,  String? address,  String? category,  String? diningCategory)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SavedPlaceDto() when $default != null:
return $default(_that.id,_that.type,_that.name,_that.address,_that.category,_that.diningCategory);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String type,  String name,  String? address,  String? category,  String? diningCategory)  $default,) {final _that = this;
switch (_that) {
case _SavedPlaceDto():
return $default(_that.id,_that.type,_that.name,_that.address,_that.category,_that.diningCategory);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String type,  String name,  String? address,  String? category,  String? diningCategory)?  $default,) {final _that = this;
switch (_that) {
case _SavedPlaceDto() when $default != null:
return $default(_that.id,_that.type,_that.name,_that.address,_that.category,_that.diningCategory);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SavedPlaceDto implements SavedPlaceDto {
  const _SavedPlaceDto({required this.id, required this.type, required this.name, this.address, this.category, this.diningCategory});
  factory _SavedPlaceDto.fromJson(Map<String, dynamic> json) => _$SavedPlaceDtoFromJson(json);

@override final  String id;
@override final  String type;
@override final  String name;
@override final  String? address;
@override final  String? category;
@override final  String? diningCategory;

/// Create a copy of SavedPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedPlaceDtoCopyWith<_SavedPlaceDto> get copyWith => __$SavedPlaceDtoCopyWithImpl<_SavedPlaceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SavedPlaceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedPlaceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.name, name) || other.name == name)&&(identical(other.address, address) || other.address == address)&&(identical(other.category, category) || other.category == category)&&(identical(other.diningCategory, diningCategory) || other.diningCategory == diningCategory));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,name,address,category,diningCategory);
}

@override
String toString() {
    return 'SavedPlaceDto(id: $id, type: $type, name: $name, address: $address, category: $category, diningCategory: $diningCategory)';
}


}

/// @nodoc
abstract mixin class _$SavedPlaceDtoCopyWith<$Res> implements $SavedPlaceDtoCopyWith<$Res> {
  factory _$SavedPlaceDtoCopyWith(_SavedPlaceDto value, $Res Function(_SavedPlaceDto) _then) = __$SavedPlaceDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String type, String name, String? address, String? category, String? diningCategory
});




}
/// @nodoc
class __$SavedPlaceDtoCopyWithImpl<$Res>
    implements _$SavedPlaceDtoCopyWith<$Res> {
  __$SavedPlaceDtoCopyWithImpl(this._self, this._then);

  final _SavedPlaceDto _self;
  final $Res Function(_SavedPlaceDto) _then;

/// Create a copy of SavedPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? name = null,Object? address = freezed,Object? category = freezed,Object? diningCategory = freezed,}) {
  return _then(_SavedPlaceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,diningCategory: freezed == diningCategory ? _self.diningCategory : diningCategory // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SavedItemDto {

 String get kind; DateTime get savedAt; String? get note; SavedPlaceDto? get place; SharedTripSummaryDto? get sharedTrip;
/// Create a copy of SavedItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedItemDtoCopyWith<SavedItemDto> get copyWith => _$SavedItemDtoCopyWithImpl<SavedItemDto>(this as SavedItemDto, _$identity);

  /// Serializes this SavedItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SavedItemDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedItemDto&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.savedAt, _this.savedAt) || other.savedAt == _this.savedAt)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.sharedTrip, _this.sharedTrip) || other.sharedTrip == _this.sharedTrip));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SavedItemDto;
  return Object.hash(runtimeType,_this.kind,_this.savedAt,_this.note,_this.place,_this.sharedTrip);
}

@override
String toString() {
  final _this = this as SavedItemDto;
  return 'SavedItemDto(kind: ${_this.kind}, savedAt: ${_this.savedAt}, note: ${_this.note}, place: ${_this.place}, sharedTrip: ${_this.sharedTrip})';
}


}

/// @nodoc
abstract mixin class $SavedItemDtoCopyWith<$Res>  {
  factory $SavedItemDtoCopyWith(SavedItemDto value, $Res Function(SavedItemDto) _then) = _$SavedItemDtoCopyWithImpl;
@useResult
$Res call({
 String kind, DateTime savedAt, String? note, SavedPlaceDto? place, SharedTripSummaryDto? sharedTrip
});


$SavedPlaceDtoCopyWith<$Res>? get place;$SharedTripSummaryDtoCopyWith<$Res>? get sharedTrip;

}
/// @nodoc
class _$SavedItemDtoCopyWithImpl<$Res>
    implements $SavedItemDtoCopyWith<$Res> {
  _$SavedItemDtoCopyWithImpl(this._self, this._then);

  final SavedItemDto _self;
  final $Res Function(SavedItemDto) _then;

/// Create a copy of SavedItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? savedAt = null,Object? note = freezed,Object? place = freezed,Object? sharedTrip = freezed,}) {
  return _then(SavedItemDto(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,savedAt: null == savedAt ? _self.savedAt : savedAt // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as SavedPlaceDto?,sharedTrip: freezed == sharedTrip ? _self.sharedTrip : sharedTrip // ignore: cast_nullable_to_non_nullable
as SharedTripSummaryDto?,
  ));
}
/// Create a copy of SavedItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SavedPlaceDtoCopyWith<$Res>? get place {
    if (_self.place == null) {
    return null;
  }

  return $SavedPlaceDtoCopyWith<$Res>(_self.place!, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of SavedItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SharedTripSummaryDtoCopyWith<$Res>? get sharedTrip {
    if (_self.sharedTrip == null) {
    return null;
  }

  return $SharedTripSummaryDtoCopyWith<$Res>(_self.sharedTrip!, (value) {
    return _then(_self.copyWith(sharedTrip: value));
  });
}
}


/// Adds pattern-matching-related methods to [SavedItemDto].
extension SavedItemDtoPatterns on SavedItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SavedItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SavedItemDto value)  $default,){
final _that = this;
switch (_that) {
case _SavedItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SavedItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _SavedItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String kind,  DateTime savedAt,  String? note,  SavedPlaceDto? place,  SharedTripSummaryDto? sharedTrip)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SavedItemDto() when $default != null:
return $default(_that.kind,_that.savedAt,_that.note,_that.place,_that.sharedTrip);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String kind,  DateTime savedAt,  String? note,  SavedPlaceDto? place,  SharedTripSummaryDto? sharedTrip)  $default,) {final _that = this;
switch (_that) {
case _SavedItemDto():
return $default(_that.kind,_that.savedAt,_that.note,_that.place,_that.sharedTrip);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String kind,  DateTime savedAt,  String? note,  SavedPlaceDto? place,  SharedTripSummaryDto? sharedTrip)?  $default,) {final _that = this;
switch (_that) {
case _SavedItemDto() when $default != null:
return $default(_that.kind,_that.savedAt,_that.note,_that.place,_that.sharedTrip);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SavedItemDto implements SavedItemDto {
  const _SavedItemDto({required this.kind, required this.savedAt, this.note, this.place, this.sharedTrip});
  factory _SavedItemDto.fromJson(Map<String, dynamic> json) => _$SavedItemDtoFromJson(json);

@override final  String kind;
@override final  DateTime savedAt;
@override final  String? note;
@override final  SavedPlaceDto? place;
@override final  SharedTripSummaryDto? sharedTrip;

/// Create a copy of SavedItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedItemDtoCopyWith<_SavedItemDto> get copyWith => __$SavedItemDtoCopyWithImpl<_SavedItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SavedItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedItemDto&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.savedAt, savedAt) || other.savedAt == savedAt)&&(identical(other.note, note) || other.note == note)&&(identical(other.place, place) || other.place == place)&&(identical(other.sharedTrip, sharedTrip) || other.sharedTrip == sharedTrip));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,savedAt,note,place,sharedTrip);
}

@override
String toString() {
    return 'SavedItemDto(kind: $kind, savedAt: $savedAt, note: $note, place: $place, sharedTrip: $sharedTrip)';
}


}

/// @nodoc
abstract mixin class _$SavedItemDtoCopyWith<$Res> implements $SavedItemDtoCopyWith<$Res> {
  factory _$SavedItemDtoCopyWith(_SavedItemDto value, $Res Function(_SavedItemDto) _then) = __$SavedItemDtoCopyWithImpl;
@override @useResult
$Res call({
 String kind, DateTime savedAt, String? note, SavedPlaceDto? place, SharedTripSummaryDto? sharedTrip
});


@override $SavedPlaceDtoCopyWith<$Res>? get place;@override $SharedTripSummaryDtoCopyWith<$Res>? get sharedTrip;

}
/// @nodoc
class __$SavedItemDtoCopyWithImpl<$Res>
    implements _$SavedItemDtoCopyWith<$Res> {
  __$SavedItemDtoCopyWithImpl(this._self, this._then);

  final _SavedItemDto _self;
  final $Res Function(_SavedItemDto) _then;

/// Create a copy of SavedItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? savedAt = null,Object? note = freezed,Object? place = freezed,Object? sharedTrip = freezed,}) {
  return _then(_SavedItemDto(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,savedAt: null == savedAt ? _self.savedAt : savedAt // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as SavedPlaceDto?,sharedTrip: freezed == sharedTrip ? _self.sharedTrip : sharedTrip // ignore: cast_nullable_to_non_nullable
as SharedTripSummaryDto?,
  ));
}

/// Create a copy of SavedItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SavedPlaceDtoCopyWith<$Res>? get place {
    if (_self.place == null) {
    return null;
  }

  return $SavedPlaceDtoCopyWith<$Res>(_self.place!, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of SavedItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SharedTripSummaryDtoCopyWith<$Res>? get sharedTrip {
    if (_self.sharedTrip == null) {
    return null;
  }

  return $SharedTripSummaryDtoCopyWith<$Res>(_self.sharedTrip!, (value) {
    return _then(_self.copyWith(sharedTrip: value));
  });
}
}

// dart format on
