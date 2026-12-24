// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cost_estimate_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CostEstimateDto {

 int get totalVnd; int get budgetVnd; bool get isOverBudget; int get overBudgetVnd; bool get isIncomplete; bool get excludesIntercityTransport; List<String> get notIncluded; int get travelerCountUsed; bool get isTravelerCountAssumed; List<CostCategoryDto> get categories;
/// Create a copy of CostEstimateDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CostEstimateDtoCopyWith<CostEstimateDto> get copyWith => _$CostEstimateDtoCopyWithImpl<CostEstimateDto>(this as CostEstimateDto, _$identity);

  /// Serializes this CostEstimateDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CostEstimateDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CostEstimateDto&&(identical(other.totalVnd, _this.totalVnd) || other.totalVnd == _this.totalVnd)&&(identical(other.budgetVnd, _this.budgetVnd) || other.budgetVnd == _this.budgetVnd)&&(identical(other.isOverBudget, _this.isOverBudget) || other.isOverBudget == _this.isOverBudget)&&(identical(other.overBudgetVnd, _this.overBudgetVnd) || other.overBudgetVnd == _this.overBudgetVnd)&&(identical(other.isIncomplete, _this.isIncomplete) || other.isIncomplete == _this.isIncomplete)&&(identical(other.excludesIntercityTransport, _this.excludesIntercityTransport) || other.excludesIntercityTransport == _this.excludesIntercityTransport)&&const DeepCollectionEquality().equals(other.notIncluded, _this.notIncluded)&&(identical(other.travelerCountUsed, _this.travelerCountUsed) || other.travelerCountUsed == _this.travelerCountUsed)&&(identical(other.isTravelerCountAssumed, _this.isTravelerCountAssumed) || other.isTravelerCountAssumed == _this.isTravelerCountAssumed)&&const DeepCollectionEquality().equals(other.categories, _this.categories));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CostEstimateDto;
  return Object.hash(runtimeType,_this.totalVnd,_this.budgetVnd,_this.isOverBudget,_this.overBudgetVnd,_this.isIncomplete,_this.excludesIntercityTransport,const DeepCollectionEquality().hash(_this.notIncluded),_this.travelerCountUsed,_this.isTravelerCountAssumed,const DeepCollectionEquality().hash(_this.categories));
}

@override
String toString() {
  final _this = this as CostEstimateDto;
  return 'CostEstimateDto(totalVnd: ${_this.totalVnd}, budgetVnd: ${_this.budgetVnd}, isOverBudget: ${_this.isOverBudget}, overBudgetVnd: ${_this.overBudgetVnd}, isIncomplete: ${_this.isIncomplete}, excludesIntercityTransport: ${_this.excludesIntercityTransport}, notIncluded: ${_this.notIncluded}, travelerCountUsed: ${_this.travelerCountUsed}, isTravelerCountAssumed: ${_this.isTravelerCountAssumed}, categories: ${_this.categories})';
}


}

/// @nodoc
abstract mixin class $CostEstimateDtoCopyWith<$Res>  {
  factory $CostEstimateDtoCopyWith(CostEstimateDto value, $Res Function(CostEstimateDto) _then) = _$CostEstimateDtoCopyWithImpl;
@useResult
$Res call({
 int totalVnd, int budgetVnd, bool isOverBudget, int overBudgetVnd, bool isIncomplete, bool excludesIntercityTransport, List<String> notIncluded, int travelerCountUsed, bool isTravelerCountAssumed, List<CostCategoryDto> categories
});




}
/// @nodoc
class _$CostEstimateDtoCopyWithImpl<$Res>
    implements $CostEstimateDtoCopyWith<$Res> {
  _$CostEstimateDtoCopyWithImpl(this._self, this._then);

  final CostEstimateDto _self;
  final $Res Function(CostEstimateDto) _then;

/// Create a copy of CostEstimateDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalVnd = null,Object? budgetVnd = null,Object? isOverBudget = null,Object? overBudgetVnd = null,Object? isIncomplete = null,Object? excludesIntercityTransport = null,Object? notIncluded = null,Object? travelerCountUsed = null,Object? isTravelerCountAssumed = null,Object? categories = null,}) {
  return _then(CostEstimateDto(
totalVnd: null == totalVnd ? _self.totalVnd : totalVnd // ignore: cast_nullable_to_non_nullable
as int,budgetVnd: null == budgetVnd ? _self.budgetVnd : budgetVnd // ignore: cast_nullable_to_non_nullable
as int,isOverBudget: null == isOverBudget ? _self.isOverBudget : isOverBudget // ignore: cast_nullable_to_non_nullable
as bool,overBudgetVnd: null == overBudgetVnd ? _self.overBudgetVnd : overBudgetVnd // ignore: cast_nullable_to_non_nullable
as int,isIncomplete: null == isIncomplete ? _self.isIncomplete : isIncomplete // ignore: cast_nullable_to_non_nullable
as bool,excludesIntercityTransport: null == excludesIntercityTransport ? _self.excludesIntercityTransport : excludesIntercityTransport // ignore: cast_nullable_to_non_nullable
as bool,notIncluded: null == notIncluded ? _self.notIncluded : notIncluded // ignore: cast_nullable_to_non_nullable
as List<String>,travelerCountUsed: null == travelerCountUsed ? _self.travelerCountUsed : travelerCountUsed // ignore: cast_nullable_to_non_nullable
as int,isTravelerCountAssumed: null == isTravelerCountAssumed ? _self.isTravelerCountAssumed : isTravelerCountAssumed // ignore: cast_nullable_to_non_nullable
as bool,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<CostCategoryDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [CostEstimateDto].
extension CostEstimateDtoPatterns on CostEstimateDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CostEstimateDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CostEstimateDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CostEstimateDto value)  $default,){
final _that = this;
switch (_that) {
case _CostEstimateDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CostEstimateDto value)?  $default,){
final _that = this;
switch (_that) {
case _CostEstimateDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int totalVnd,  int budgetVnd,  bool isOverBudget,  int overBudgetVnd,  bool isIncomplete,  bool excludesIntercityTransport,  List<String> notIncluded,  int travelerCountUsed,  bool isTravelerCountAssumed,  List<CostCategoryDto> categories)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CostEstimateDto() when $default != null:
return $default(_that.totalVnd,_that.budgetVnd,_that.isOverBudget,_that.overBudgetVnd,_that.isIncomplete,_that.excludesIntercityTransport,_that.notIncluded,_that.travelerCountUsed,_that.isTravelerCountAssumed,_that.categories);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int totalVnd,  int budgetVnd,  bool isOverBudget,  int overBudgetVnd,  bool isIncomplete,  bool excludesIntercityTransport,  List<String> notIncluded,  int travelerCountUsed,  bool isTravelerCountAssumed,  List<CostCategoryDto> categories)  $default,) {final _that = this;
switch (_that) {
case _CostEstimateDto():
return $default(_that.totalVnd,_that.budgetVnd,_that.isOverBudget,_that.overBudgetVnd,_that.isIncomplete,_that.excludesIntercityTransport,_that.notIncluded,_that.travelerCountUsed,_that.isTravelerCountAssumed,_that.categories);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int totalVnd,  int budgetVnd,  bool isOverBudget,  int overBudgetVnd,  bool isIncomplete,  bool excludesIntercityTransport,  List<String> notIncluded,  int travelerCountUsed,  bool isTravelerCountAssumed,  List<CostCategoryDto> categories)?  $default,) {final _that = this;
switch (_that) {
case _CostEstimateDto() when $default != null:
return $default(_that.totalVnd,_that.budgetVnd,_that.isOverBudget,_that.overBudgetVnd,_that.isIncomplete,_that.excludesIntercityTransport,_that.notIncluded,_that.travelerCountUsed,_that.isTravelerCountAssumed,_that.categories);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _CostEstimateDto implements CostEstimateDto {
  const _CostEstimateDto({required this.totalVnd, required this.budgetVnd, this.isOverBudget = false, this.overBudgetVnd = 0, this.isIncomplete = false, this.excludesIntercityTransport = false,  List<String> notIncluded = const <String>[], required this.travelerCountUsed, this.isTravelerCountAssumed = false,  List<CostCategoryDto> categories = const <CostCategoryDto>[]}): _notIncluded = notIncluded,_categories = categories;
  factory _CostEstimateDto.fromJson(Map<String, dynamic> json) => _$CostEstimateDtoFromJson(json);

@override final  int totalVnd;
@override final  int budgetVnd;
@override@JsonKey() final  bool isOverBudget;
@override@JsonKey() final  int overBudgetVnd;
@override@JsonKey() final  bool isIncomplete;
@override@JsonKey() final  bool excludesIntercityTransport;
 final  List<String> _notIncluded;
@override@JsonKey() List<String> get notIncluded {
  if (_notIncluded is EqualUnmodifiableListView) return _notIncluded;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notIncluded);
}

@override final  int travelerCountUsed;
@override@JsonKey() final  bool isTravelerCountAssumed;
 final  List<CostCategoryDto> _categories;
@override@JsonKey() List<CostCategoryDto> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}


/// Create a copy of CostEstimateDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CostEstimateDtoCopyWith<_CostEstimateDto> get copyWith => __$CostEstimateDtoCopyWithImpl<_CostEstimateDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CostEstimateDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CostEstimateDto&&(identical(other.totalVnd, totalVnd) || other.totalVnd == totalVnd)&&(identical(other.budgetVnd, budgetVnd) || other.budgetVnd == budgetVnd)&&(identical(other.isOverBudget, isOverBudget) || other.isOverBudget == isOverBudget)&&(identical(other.overBudgetVnd, overBudgetVnd) || other.overBudgetVnd == overBudgetVnd)&&(identical(other.isIncomplete, isIncomplete) || other.isIncomplete == isIncomplete)&&(identical(other.excludesIntercityTransport, excludesIntercityTransport) || other.excludesIntercityTransport == excludesIntercityTransport)&&const DeepCollectionEquality().equals(other.notIncluded, _notIncluded)&&(identical(other.travelerCountUsed, travelerCountUsed) || other.travelerCountUsed == travelerCountUsed)&&(identical(other.isTravelerCountAssumed, isTravelerCountAssumed) || other.isTravelerCountAssumed == isTravelerCountAssumed)&&const DeepCollectionEquality().equals(other.categories, _categories));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,totalVnd,budgetVnd,isOverBudget,overBudgetVnd,isIncomplete,excludesIntercityTransport,const DeepCollectionEquality().hash(_notIncluded),travelerCountUsed,isTravelerCountAssumed,const DeepCollectionEquality().hash(_categories));
}

@override
String toString() {
    return 'CostEstimateDto(totalVnd: $totalVnd, budgetVnd: $budgetVnd, isOverBudget: $isOverBudget, overBudgetVnd: $overBudgetVnd, isIncomplete: $isIncomplete, excludesIntercityTransport: $excludesIntercityTransport, notIncluded: $notIncluded, travelerCountUsed: $travelerCountUsed, isTravelerCountAssumed: $isTravelerCountAssumed, categories: $categories)';
}


}

/// @nodoc
abstract mixin class _$CostEstimateDtoCopyWith<$Res> implements $CostEstimateDtoCopyWith<$Res> {
  factory _$CostEstimateDtoCopyWith(_CostEstimateDto value, $Res Function(_CostEstimateDto) _then) = __$CostEstimateDtoCopyWithImpl;
@override @useResult
$Res call({
 int totalVnd, int budgetVnd, bool isOverBudget, int overBudgetVnd, bool isIncomplete, bool excludesIntercityTransport, List<String> notIncluded, int travelerCountUsed, bool isTravelerCountAssumed, List<CostCategoryDto> categories
});




}
/// @nodoc
class __$CostEstimateDtoCopyWithImpl<$Res>
    implements _$CostEstimateDtoCopyWith<$Res> {
  __$CostEstimateDtoCopyWithImpl(this._self, this._then);

  final _CostEstimateDto _self;
  final $Res Function(_CostEstimateDto) _then;

/// Create a copy of CostEstimateDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalVnd = null,Object? budgetVnd = null,Object? isOverBudget = null,Object? overBudgetVnd = null,Object? isIncomplete = null,Object? excludesIntercityTransport = null,Object? notIncluded = null,Object? travelerCountUsed = null,Object? isTravelerCountAssumed = null,Object? categories = null,}) {
  return _then(_CostEstimateDto(
totalVnd: null == totalVnd ? _self.totalVnd : totalVnd // ignore: cast_nullable_to_non_nullable
as int,budgetVnd: null == budgetVnd ? _self.budgetVnd : budgetVnd // ignore: cast_nullable_to_non_nullable
as int,isOverBudget: null == isOverBudget ? _self.isOverBudget : isOverBudget // ignore: cast_nullable_to_non_nullable
as bool,overBudgetVnd: null == overBudgetVnd ? _self.overBudgetVnd : overBudgetVnd // ignore: cast_nullable_to_non_nullable
as int,isIncomplete: null == isIncomplete ? _self.isIncomplete : isIncomplete // ignore: cast_nullable_to_non_nullable
as bool,excludesIntercityTransport: null == excludesIntercityTransport ? _self.excludesIntercityTransport : excludesIntercityTransport // ignore: cast_nullable_to_non_nullable
as bool,notIncluded: null == notIncluded ? _self._notIncluded : notIncluded // ignore: cast_nullable_to_non_nullable
as List<String>,travelerCountUsed: null == travelerCountUsed ? _self.travelerCountUsed : travelerCountUsed // ignore: cast_nullable_to_non_nullable
as int,isTravelerCountAssumed: null == isTravelerCountAssumed ? _self.isTravelerCountAssumed : isTravelerCountAssumed // ignore: cast_nullable_to_non_nullable
as bool,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<CostCategoryDto>,
  ));
}


}


/// @nodoc
mixin _$CostCategoryDto {

 String? get category; int? get amountVnd; String? get status; bool get basedOnTopChoice; List<CostSourceDto> get sources;
/// Create a copy of CostCategoryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CostCategoryDtoCopyWith<CostCategoryDto> get copyWith => _$CostCategoryDtoCopyWithImpl<CostCategoryDto>(this as CostCategoryDto, _$identity);

  /// Serializes this CostCategoryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CostCategoryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CostCategoryDto&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.amountVnd, _this.amountVnd) || other.amountVnd == _this.amountVnd)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.basedOnTopChoice, _this.basedOnTopChoice) || other.basedOnTopChoice == _this.basedOnTopChoice)&&const DeepCollectionEquality().equals(other.sources, _this.sources));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CostCategoryDto;
  return Object.hash(runtimeType,_this.category,_this.amountVnd,_this.status,_this.basedOnTopChoice,const DeepCollectionEquality().hash(_this.sources));
}

@override
String toString() {
  final _this = this as CostCategoryDto;
  return 'CostCategoryDto(category: ${_this.category}, amountVnd: ${_this.amountVnd}, status: ${_this.status}, basedOnTopChoice: ${_this.basedOnTopChoice}, sources: ${_this.sources})';
}


}

/// @nodoc
abstract mixin class $CostCategoryDtoCopyWith<$Res>  {
  factory $CostCategoryDtoCopyWith(CostCategoryDto value, $Res Function(CostCategoryDto) _then) = _$CostCategoryDtoCopyWithImpl;
@useResult
$Res call({
 String? category, int? amountVnd, String? status, bool basedOnTopChoice, List<CostSourceDto> sources
});




}
/// @nodoc
class _$CostCategoryDtoCopyWithImpl<$Res>
    implements $CostCategoryDtoCopyWith<$Res> {
  _$CostCategoryDtoCopyWithImpl(this._self, this._then);

  final CostCategoryDto _self;
  final $Res Function(CostCategoryDto) _then;

/// Create a copy of CostCategoryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? category = freezed,Object? amountVnd = freezed,Object? status = freezed,Object? basedOnTopChoice = null,Object? sources = null,}) {
  return _then(CostCategoryDto(
category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,amountVnd: freezed == amountVnd ? _self.amountVnd : amountVnd // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,basedOnTopChoice: null == basedOnTopChoice ? _self.basedOnTopChoice : basedOnTopChoice // ignore: cast_nullable_to_non_nullable
as bool,sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as List<CostSourceDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [CostCategoryDto].
extension CostCategoryDtoPatterns on CostCategoryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CostCategoryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CostCategoryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CostCategoryDto value)  $default,){
final _that = this;
switch (_that) {
case _CostCategoryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CostCategoryDto value)?  $default,){
final _that = this;
switch (_that) {
case _CostCategoryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? category,  int? amountVnd,  String? status,  bool basedOnTopChoice,  List<CostSourceDto> sources)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CostCategoryDto() when $default != null:
return $default(_that.category,_that.amountVnd,_that.status,_that.basedOnTopChoice,_that.sources);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? category,  int? amountVnd,  String? status,  bool basedOnTopChoice,  List<CostSourceDto> sources)  $default,) {final _that = this;
switch (_that) {
case _CostCategoryDto():
return $default(_that.category,_that.amountVnd,_that.status,_that.basedOnTopChoice,_that.sources);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? category,  int? amountVnd,  String? status,  bool basedOnTopChoice,  List<CostSourceDto> sources)?  $default,) {final _that = this;
switch (_that) {
case _CostCategoryDto() when $default != null:
return $default(_that.category,_that.amountVnd,_that.status,_that.basedOnTopChoice,_that.sources);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _CostCategoryDto implements CostCategoryDto {
  const _CostCategoryDto({this.category, this.amountVnd, this.status, this.basedOnTopChoice = false,  List<CostSourceDto> sources = const <CostSourceDto>[]}): _sources = sources;
  factory _CostCategoryDto.fromJson(Map<String, dynamic> json) => _$CostCategoryDtoFromJson(json);

@override final  String? category;
@override final  int? amountVnd;
@override final  String? status;
@override@JsonKey() final  bool basedOnTopChoice;
 final  List<CostSourceDto> _sources;
@override@JsonKey() List<CostSourceDto> get sources {
  if (_sources is EqualUnmodifiableListView) return _sources;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sources);
}


/// Create a copy of CostCategoryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CostCategoryDtoCopyWith<_CostCategoryDto> get copyWith => __$CostCategoryDtoCopyWithImpl<_CostCategoryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CostCategoryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CostCategoryDto&&(identical(other.category, category) || other.category == category)&&(identical(other.amountVnd, amountVnd) || other.amountVnd == amountVnd)&&(identical(other.status, status) || other.status == status)&&(identical(other.basedOnTopChoice, basedOnTopChoice) || other.basedOnTopChoice == basedOnTopChoice)&&const DeepCollectionEquality().equals(other.sources, _sources));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,category,amountVnd,status,basedOnTopChoice,const DeepCollectionEquality().hash(_sources));
}

@override
String toString() {
    return 'CostCategoryDto(category: $category, amountVnd: $amountVnd, status: $status, basedOnTopChoice: $basedOnTopChoice, sources: $sources)';
}


}

/// @nodoc
abstract mixin class _$CostCategoryDtoCopyWith<$Res> implements $CostCategoryDtoCopyWith<$Res> {
  factory _$CostCategoryDtoCopyWith(_CostCategoryDto value, $Res Function(_CostCategoryDto) _then) = __$CostCategoryDtoCopyWithImpl;
@override @useResult
$Res call({
 String? category, int? amountVnd, String? status, bool basedOnTopChoice, List<CostSourceDto> sources
});




}
/// @nodoc
class __$CostCategoryDtoCopyWithImpl<$Res>
    implements _$CostCategoryDtoCopyWith<$Res> {
  __$CostCategoryDtoCopyWithImpl(this._self, this._then);

  final _CostCategoryDto _self;
  final $Res Function(_CostCategoryDto) _then;

/// Create a copy of CostCategoryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? category = freezed,Object? amountVnd = freezed,Object? status = freezed,Object? basedOnTopChoice = null,Object? sources = null,}) {
  return _then(_CostCategoryDto(
category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,amountVnd: freezed == amountVnd ? _self.amountVnd : amountVnd // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,basedOnTopChoice: null == basedOnTopChoice ? _self.basedOnTopChoice : basedOnTopChoice // ignore: cast_nullable_to_non_nullable
as bool,sources: null == sources ? _self._sources : sources // ignore: cast_nullable_to_non_nullable
as List<CostSourceDto>,
  ));
}


}


/// @nodoc
mixin _$CostSourceDto {

 String get name; String? get updatedAt;
/// Create a copy of CostSourceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CostSourceDtoCopyWith<CostSourceDto> get copyWith => _$CostSourceDtoCopyWithImpl<CostSourceDto>(this as CostSourceDto, _$identity);

  /// Serializes this CostSourceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CostSourceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CostSourceDto&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CostSourceDto;
  return Object.hash(runtimeType,_this.name,_this.updatedAt);
}

@override
String toString() {
  final _this = this as CostSourceDto;
  return 'CostSourceDto(name: ${_this.name}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $CostSourceDtoCopyWith<$Res>  {
  factory $CostSourceDtoCopyWith(CostSourceDto value, $Res Function(CostSourceDto) _then) = _$CostSourceDtoCopyWithImpl;
@useResult
$Res call({
 String name, String? updatedAt
});




}
/// @nodoc
class _$CostSourceDtoCopyWithImpl<$Res>
    implements $CostSourceDtoCopyWith<$Res> {
  _$CostSourceDtoCopyWithImpl(this._self, this._then);

  final CostSourceDto _self;
  final $Res Function(CostSourceDto) _then;

/// Create a copy of CostSourceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? updatedAt = freezed,}) {
  return _then(CostSourceDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CostSourceDto].
extension CostSourceDtoPatterns on CostSourceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CostSourceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CostSourceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CostSourceDto value)  $default,){
final _that = this;
switch (_that) {
case _CostSourceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CostSourceDto value)?  $default,){
final _that = this;
switch (_that) {
case _CostSourceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CostSourceDto() when $default != null:
return $default(_that.name,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _CostSourceDto():
return $default(_that.name,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _CostSourceDto() when $default != null:
return $default(_that.name,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CostSourceDto implements CostSourceDto {
  const _CostSourceDto({required this.name, this.updatedAt});
  factory _CostSourceDto.fromJson(Map<String, dynamic> json) => _$CostSourceDtoFromJson(json);

@override final  String name;
@override final  String? updatedAt;

/// Create a copy of CostSourceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CostSourceDtoCopyWith<_CostSourceDto> get copyWith => __$CostSourceDtoCopyWithImpl<_CostSourceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CostSourceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CostSourceDto&&(identical(other.name, name) || other.name == name)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,updatedAt);
}

@override
String toString() {
    return 'CostSourceDto(name: $name, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$CostSourceDtoCopyWith<$Res> implements $CostSourceDtoCopyWith<$Res> {
  factory _$CostSourceDtoCopyWith(_CostSourceDto value, $Res Function(_CostSourceDto) _then) = __$CostSourceDtoCopyWithImpl;
@override @useResult
$Res call({
 String name, String? updatedAt
});




}
/// @nodoc
class __$CostSourceDtoCopyWithImpl<$Res>
    implements _$CostSourceDtoCopyWith<$Res> {
  __$CostSourceDtoCopyWithImpl(this._self, this._then);

  final _CostSourceDto _self;
  final $Res Function(_CostSourceDto) _then;

/// Create a copy of CostSourceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? updatedAt = freezed,}) {
  return _then(_CostSourceDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
