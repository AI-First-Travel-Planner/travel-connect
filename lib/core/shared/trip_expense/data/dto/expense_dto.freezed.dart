// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'expense_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExpenseDto {

 String get id; int get amountVnd; String get category; String get description; String get date; String? get activityId; int get version;
/// Create a copy of ExpenseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExpenseDtoCopyWith<ExpenseDto> get copyWith => _$ExpenseDtoCopyWithImpl<ExpenseDto>(this as ExpenseDto, _$identity);

  /// Serializes this ExpenseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExpenseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExpenseDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.amountVnd, _this.amountVnd) || other.amountVnd == _this.amountVnd)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.activityId, _this.activityId) || other.activityId == _this.activityId)&&(identical(other.version, _this.version) || other.version == _this.version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExpenseDto;
  return Object.hash(runtimeType,_this.id,_this.amountVnd,_this.category,_this.description,_this.date,_this.activityId,_this.version);
}

@override
String toString() {
  final _this = this as ExpenseDto;
  return 'ExpenseDto(id: ${_this.id}, amountVnd: ${_this.amountVnd}, category: ${_this.category}, description: ${_this.description}, date: ${_this.date}, activityId: ${_this.activityId}, version: ${_this.version})';
}


}

/// @nodoc
abstract mixin class $ExpenseDtoCopyWith<$Res>  {
  factory $ExpenseDtoCopyWith(ExpenseDto value, $Res Function(ExpenseDto) _then) = _$ExpenseDtoCopyWithImpl;
@useResult
$Res call({
 String id, int amountVnd, String category, String description, String date, String? activityId, int version
});




}
/// @nodoc
class _$ExpenseDtoCopyWithImpl<$Res>
    implements $ExpenseDtoCopyWith<$Res> {
  _$ExpenseDtoCopyWithImpl(this._self, this._then);

  final ExpenseDto _self;
  final $Res Function(ExpenseDto) _then;

/// Create a copy of ExpenseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? amountVnd = null,Object? category = null,Object? description = null,Object? date = null,Object? activityId = freezed,Object? version = null,}) {
  return _then(ExpenseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,amountVnd: null == amountVnd ? _self.amountVnd : amountVnd // ignore: cast_nullable_to_non_nullable
as int,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,activityId: freezed == activityId ? _self.activityId : activityId // ignore: cast_nullable_to_non_nullable
as String?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ExpenseDto].
extension ExpenseDtoPatterns on ExpenseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExpenseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExpenseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExpenseDto value)  $default,){
final _that = this;
switch (_that) {
case _ExpenseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExpenseDto value)?  $default,){
final _that = this;
switch (_that) {
case _ExpenseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int amountVnd,  String category,  String description,  String date,  String? activityId,  int version)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExpenseDto() when $default != null:
return $default(_that.id,_that.amountVnd,_that.category,_that.description,_that.date,_that.activityId,_that.version);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int amountVnd,  String category,  String description,  String date,  String? activityId,  int version)  $default,) {final _that = this;
switch (_that) {
case _ExpenseDto():
return $default(_that.id,_that.amountVnd,_that.category,_that.description,_that.date,_that.activityId,_that.version);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int amountVnd,  String category,  String description,  String date,  String? activityId,  int version)?  $default,) {final _that = this;
switch (_that) {
case _ExpenseDto() when $default != null:
return $default(_that.id,_that.amountVnd,_that.category,_that.description,_that.date,_that.activityId,_that.version);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExpenseDto implements ExpenseDto {
  const _ExpenseDto({required this.id, required this.amountVnd, required this.category, required this.description, required this.date, this.activityId, required this.version});
  factory _ExpenseDto.fromJson(Map<String, dynamic> json) => _$ExpenseDtoFromJson(json);

@override final  String id;
@override final  int amountVnd;
@override final  String category;
@override final  String description;
@override final  String date;
@override final  String? activityId;
@override final  int version;

/// Create a copy of ExpenseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExpenseDtoCopyWith<_ExpenseDto> get copyWith => __$ExpenseDtoCopyWithImpl<_ExpenseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExpenseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExpenseDto&&(identical(other.id, id) || other.id == id)&&(identical(other.amountVnd, amountVnd) || other.amountVnd == amountVnd)&&(identical(other.category, category) || other.category == category)&&(identical(other.description, description) || other.description == description)&&(identical(other.date, date) || other.date == date)&&(identical(other.activityId, activityId) || other.activityId == activityId)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,amountVnd,category,description,date,activityId,version);
}

@override
String toString() {
    return 'ExpenseDto(id: $id, amountVnd: $amountVnd, category: $category, description: $description, date: $date, activityId: $activityId, version: $version)';
}


}

/// @nodoc
abstract mixin class _$ExpenseDtoCopyWith<$Res> implements $ExpenseDtoCopyWith<$Res> {
  factory _$ExpenseDtoCopyWith(_ExpenseDto value, $Res Function(_ExpenseDto) _then) = __$ExpenseDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, int amountVnd, String category, String description, String date, String? activityId, int version
});




}
/// @nodoc
class __$ExpenseDtoCopyWithImpl<$Res>
    implements _$ExpenseDtoCopyWith<$Res> {
  __$ExpenseDtoCopyWithImpl(this._self, this._then);

  final _ExpenseDto _self;
  final $Res Function(_ExpenseDto) _then;

/// Create a copy of ExpenseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? amountVnd = null,Object? category = null,Object? description = null,Object? date = null,Object? activityId = freezed,Object? version = null,}) {
  return _then(_ExpenseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,amountVnd: null == amountVnd ? _self.amountVnd : amountVnd // ignore: cast_nullable_to_non_nullable
as int,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,activityId: freezed == activityId ? _self.activityId : activityId // ignore: cast_nullable_to_non_nullable
as String?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ExpenseCreatedDto {

 ExpenseDto get expense; ExpenseSummaryDto get summary; BudgetAlertDto get budgetAlert;
/// Create a copy of ExpenseCreatedDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExpenseCreatedDtoCopyWith<ExpenseCreatedDto> get copyWith => _$ExpenseCreatedDtoCopyWithImpl<ExpenseCreatedDto>(this as ExpenseCreatedDto, _$identity);

  /// Serializes this ExpenseCreatedDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExpenseCreatedDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExpenseCreatedDto&&(identical(other.expense, _this.expense) || other.expense == _this.expense)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.budgetAlert, _this.budgetAlert) || other.budgetAlert == _this.budgetAlert));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExpenseCreatedDto;
  return Object.hash(runtimeType,_this.expense,_this.summary,_this.budgetAlert);
}

@override
String toString() {
  final _this = this as ExpenseCreatedDto;
  return 'ExpenseCreatedDto(expense: ${_this.expense}, summary: ${_this.summary}, budgetAlert: ${_this.budgetAlert})';
}


}

/// @nodoc
abstract mixin class $ExpenseCreatedDtoCopyWith<$Res>  {
  factory $ExpenseCreatedDtoCopyWith(ExpenseCreatedDto value, $Res Function(ExpenseCreatedDto) _then) = _$ExpenseCreatedDtoCopyWithImpl;
@useResult
$Res call({
 ExpenseDto expense, ExpenseSummaryDto summary, BudgetAlertDto budgetAlert
});


$ExpenseDtoCopyWith<$Res> get expense;$ExpenseSummaryDtoCopyWith<$Res> get summary;$BudgetAlertDtoCopyWith<$Res> get budgetAlert;

}
/// @nodoc
class _$ExpenseCreatedDtoCopyWithImpl<$Res>
    implements $ExpenseCreatedDtoCopyWith<$Res> {
  _$ExpenseCreatedDtoCopyWithImpl(this._self, this._then);

  final ExpenseCreatedDto _self;
  final $Res Function(ExpenseCreatedDto) _then;

/// Create a copy of ExpenseCreatedDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? expense = null,Object? summary = null,Object? budgetAlert = null,}) {
  return _then(ExpenseCreatedDto(
expense: null == expense ? _self.expense : expense // ignore: cast_nullable_to_non_nullable
as ExpenseDto,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as ExpenseSummaryDto,budgetAlert: null == budgetAlert ? _self.budgetAlert : budgetAlert // ignore: cast_nullable_to_non_nullable
as BudgetAlertDto,
  ));
}
/// Create a copy of ExpenseCreatedDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExpenseDtoCopyWith<$Res> get expense {
  
  return $ExpenseDtoCopyWith<$Res>(_self.expense, (value) {
    return _then(_self.copyWith(expense: value));
  });
}/// Create a copy of ExpenseCreatedDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExpenseSummaryDtoCopyWith<$Res> get summary {
  
  return $ExpenseSummaryDtoCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of ExpenseCreatedDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BudgetAlertDtoCopyWith<$Res> get budgetAlert {
  
  return $BudgetAlertDtoCopyWith<$Res>(_self.budgetAlert, (value) {
    return _then(_self.copyWith(budgetAlert: value));
  });
}
}


/// Adds pattern-matching-related methods to [ExpenseCreatedDto].
extension ExpenseCreatedDtoPatterns on ExpenseCreatedDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExpenseCreatedDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExpenseCreatedDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExpenseCreatedDto value)  $default,){
final _that = this;
switch (_that) {
case _ExpenseCreatedDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExpenseCreatedDto value)?  $default,){
final _that = this;
switch (_that) {
case _ExpenseCreatedDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ExpenseDto expense,  ExpenseSummaryDto summary,  BudgetAlertDto budgetAlert)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExpenseCreatedDto() when $default != null:
return $default(_that.expense,_that.summary,_that.budgetAlert);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ExpenseDto expense,  ExpenseSummaryDto summary,  BudgetAlertDto budgetAlert)  $default,) {final _that = this;
switch (_that) {
case _ExpenseCreatedDto():
return $default(_that.expense,_that.summary,_that.budgetAlert);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ExpenseDto expense,  ExpenseSummaryDto summary,  BudgetAlertDto budgetAlert)?  $default,) {final _that = this;
switch (_that) {
case _ExpenseCreatedDto() when $default != null:
return $default(_that.expense,_that.summary,_that.budgetAlert);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ExpenseCreatedDto implements ExpenseCreatedDto {
  const _ExpenseCreatedDto({required this.expense, required this.summary, required this.budgetAlert});
  factory _ExpenseCreatedDto.fromJson(Map<String, dynamic> json) => _$ExpenseCreatedDtoFromJson(json);

@override final  ExpenseDto expense;
@override final  ExpenseSummaryDto summary;
@override final  BudgetAlertDto budgetAlert;

/// Create a copy of ExpenseCreatedDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExpenseCreatedDtoCopyWith<_ExpenseCreatedDto> get copyWith => __$ExpenseCreatedDtoCopyWithImpl<_ExpenseCreatedDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExpenseCreatedDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExpenseCreatedDto&&(identical(other.expense, expense) || other.expense == expense)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.budgetAlert, budgetAlert) || other.budgetAlert == budgetAlert));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,expense,summary,budgetAlert);
}

@override
String toString() {
    return 'ExpenseCreatedDto(expense: $expense, summary: $summary, budgetAlert: $budgetAlert)';
}


}

/// @nodoc
abstract mixin class _$ExpenseCreatedDtoCopyWith<$Res> implements $ExpenseCreatedDtoCopyWith<$Res> {
  factory _$ExpenseCreatedDtoCopyWith(_ExpenseCreatedDto value, $Res Function(_ExpenseCreatedDto) _then) = __$ExpenseCreatedDtoCopyWithImpl;
@override @useResult
$Res call({
 ExpenseDto expense, ExpenseSummaryDto summary, BudgetAlertDto budgetAlert
});


@override $ExpenseDtoCopyWith<$Res> get expense;@override $ExpenseSummaryDtoCopyWith<$Res> get summary;@override $BudgetAlertDtoCopyWith<$Res> get budgetAlert;

}
/// @nodoc
class __$ExpenseCreatedDtoCopyWithImpl<$Res>
    implements _$ExpenseCreatedDtoCopyWith<$Res> {
  __$ExpenseCreatedDtoCopyWithImpl(this._self, this._then);

  final _ExpenseCreatedDto _self;
  final $Res Function(_ExpenseCreatedDto) _then;

/// Create a copy of ExpenseCreatedDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? expense = null,Object? summary = null,Object? budgetAlert = null,}) {
  return _then(_ExpenseCreatedDto(
expense: null == expense ? _self.expense : expense // ignore: cast_nullable_to_non_nullable
as ExpenseDto,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as ExpenseSummaryDto,budgetAlert: null == budgetAlert ? _self.budgetAlert : budgetAlert // ignore: cast_nullable_to_non_nullable
as BudgetAlertDto,
  ));
}

/// Create a copy of ExpenseCreatedDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExpenseDtoCopyWith<$Res> get expense {
  
  return $ExpenseDtoCopyWith<$Res>(_self.expense, (value) {
    return _then(_self.copyWith(expense: value));
  });
}/// Create a copy of ExpenseCreatedDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExpenseSummaryDtoCopyWith<$Res> get summary {
  
  return $ExpenseSummaryDtoCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of ExpenseCreatedDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BudgetAlertDtoCopyWith<$Res> get budgetAlert {
  
  return $BudgetAlertDtoCopyWith<$Res>(_self.budgetAlert, (value) {
    return _then(_self.copyWith(budgetAlert: value));
  });
}
}


/// @nodoc
mixin _$ExpenseSummaryDto {

 int get totalSpentVnd; int get expenseCount; ExpenseBudgetDto? get budget;
/// Create a copy of ExpenseSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExpenseSummaryDtoCopyWith<ExpenseSummaryDto> get copyWith => _$ExpenseSummaryDtoCopyWithImpl<ExpenseSummaryDto>(this as ExpenseSummaryDto, _$identity);

  /// Serializes this ExpenseSummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExpenseSummaryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExpenseSummaryDto&&(identical(other.totalSpentVnd, _this.totalSpentVnd) || other.totalSpentVnd == _this.totalSpentVnd)&&(identical(other.expenseCount, _this.expenseCount) || other.expenseCount == _this.expenseCount)&&(identical(other.budget, _this.budget) || other.budget == _this.budget));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExpenseSummaryDto;
  return Object.hash(runtimeType,_this.totalSpentVnd,_this.expenseCount,_this.budget);
}

@override
String toString() {
  final _this = this as ExpenseSummaryDto;
  return 'ExpenseSummaryDto(totalSpentVnd: ${_this.totalSpentVnd}, expenseCount: ${_this.expenseCount}, budget: ${_this.budget})';
}


}

/// @nodoc
abstract mixin class $ExpenseSummaryDtoCopyWith<$Res>  {
  factory $ExpenseSummaryDtoCopyWith(ExpenseSummaryDto value, $Res Function(ExpenseSummaryDto) _then) = _$ExpenseSummaryDtoCopyWithImpl;
@useResult
$Res call({
 int totalSpentVnd, int expenseCount, ExpenseBudgetDto? budget
});


$ExpenseBudgetDtoCopyWith<$Res>? get budget;

}
/// @nodoc
class _$ExpenseSummaryDtoCopyWithImpl<$Res>
    implements $ExpenseSummaryDtoCopyWith<$Res> {
  _$ExpenseSummaryDtoCopyWithImpl(this._self, this._then);

  final ExpenseSummaryDto _self;
  final $Res Function(ExpenseSummaryDto) _then;

/// Create a copy of ExpenseSummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalSpentVnd = null,Object? expenseCount = null,Object? budget = freezed,}) {
  return _then(ExpenseSummaryDto(
totalSpentVnd: null == totalSpentVnd ? _self.totalSpentVnd : totalSpentVnd // ignore: cast_nullable_to_non_nullable
as int,expenseCount: null == expenseCount ? _self.expenseCount : expenseCount // ignore: cast_nullable_to_non_nullable
as int,budget: freezed == budget ? _self.budget : budget // ignore: cast_nullable_to_non_nullable
as ExpenseBudgetDto?,
  ));
}
/// Create a copy of ExpenseSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExpenseBudgetDtoCopyWith<$Res>? get budget {
    if (_self.budget == null) {
    return null;
  }

  return $ExpenseBudgetDtoCopyWith<$Res>(_self.budget!, (value) {
    return _then(_self.copyWith(budget: value));
  });
}
}


/// Adds pattern-matching-related methods to [ExpenseSummaryDto].
extension ExpenseSummaryDtoPatterns on ExpenseSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExpenseSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExpenseSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExpenseSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _ExpenseSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExpenseSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _ExpenseSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int totalSpentVnd,  int expenseCount,  ExpenseBudgetDto? budget)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExpenseSummaryDto() when $default != null:
return $default(_that.totalSpentVnd,_that.expenseCount,_that.budget);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int totalSpentVnd,  int expenseCount,  ExpenseBudgetDto? budget)  $default,) {final _that = this;
switch (_that) {
case _ExpenseSummaryDto():
return $default(_that.totalSpentVnd,_that.expenseCount,_that.budget);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int totalSpentVnd,  int expenseCount,  ExpenseBudgetDto? budget)?  $default,) {final _that = this;
switch (_that) {
case _ExpenseSummaryDto() when $default != null:
return $default(_that.totalSpentVnd,_that.expenseCount,_that.budget);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ExpenseSummaryDto implements ExpenseSummaryDto {
  const _ExpenseSummaryDto({required this.totalSpentVnd, required this.expenseCount, this.budget});
  factory _ExpenseSummaryDto.fromJson(Map<String, dynamic> json) => _$ExpenseSummaryDtoFromJson(json);

@override final  int totalSpentVnd;
@override final  int expenseCount;
@override final  ExpenseBudgetDto? budget;

/// Create a copy of ExpenseSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExpenseSummaryDtoCopyWith<_ExpenseSummaryDto> get copyWith => __$ExpenseSummaryDtoCopyWithImpl<_ExpenseSummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExpenseSummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExpenseSummaryDto&&(identical(other.totalSpentVnd, totalSpentVnd) || other.totalSpentVnd == totalSpentVnd)&&(identical(other.expenseCount, expenseCount) || other.expenseCount == expenseCount)&&(identical(other.budget, budget) || other.budget == budget));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,totalSpentVnd,expenseCount,budget);
}

@override
String toString() {
    return 'ExpenseSummaryDto(totalSpentVnd: $totalSpentVnd, expenseCount: $expenseCount, budget: $budget)';
}


}

/// @nodoc
abstract mixin class _$ExpenseSummaryDtoCopyWith<$Res> implements $ExpenseSummaryDtoCopyWith<$Res> {
  factory _$ExpenseSummaryDtoCopyWith(_ExpenseSummaryDto value, $Res Function(_ExpenseSummaryDto) _then) = __$ExpenseSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 int totalSpentVnd, int expenseCount, ExpenseBudgetDto? budget
});


@override $ExpenseBudgetDtoCopyWith<$Res>? get budget;

}
/// @nodoc
class __$ExpenseSummaryDtoCopyWithImpl<$Res>
    implements _$ExpenseSummaryDtoCopyWith<$Res> {
  __$ExpenseSummaryDtoCopyWithImpl(this._self, this._then);

  final _ExpenseSummaryDto _self;
  final $Res Function(_ExpenseSummaryDto) _then;

/// Create a copy of ExpenseSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalSpentVnd = null,Object? expenseCount = null,Object? budget = freezed,}) {
  return _then(_ExpenseSummaryDto(
totalSpentVnd: null == totalSpentVnd ? _self.totalSpentVnd : totalSpentVnd // ignore: cast_nullable_to_non_nullable
as int,expenseCount: null == expenseCount ? _self.expenseCount : expenseCount // ignore: cast_nullable_to_non_nullable
as int,budget: freezed == budget ? _self.budget : budget // ignore: cast_nullable_to_non_nullable
as ExpenseBudgetDto?,
  ));
}

/// Create a copy of ExpenseSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExpenseBudgetDtoCopyWith<$Res>? get budget {
    if (_self.budget == null) {
    return null;
  }

  return $ExpenseBudgetDtoCopyWith<$Res>(_self.budget!, (value) {
    return _then(_self.copyWith(budget: value));
  });
}
}


/// @nodoc
mixin _$ExpenseBudgetDto {

 int get spendingBudgetVnd; int get usedPercent; int get remainingVnd; String get threshold;
/// Create a copy of ExpenseBudgetDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExpenseBudgetDtoCopyWith<ExpenseBudgetDto> get copyWith => _$ExpenseBudgetDtoCopyWithImpl<ExpenseBudgetDto>(this as ExpenseBudgetDto, _$identity);

  /// Serializes this ExpenseBudgetDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExpenseBudgetDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExpenseBudgetDto&&(identical(other.spendingBudgetVnd, _this.spendingBudgetVnd) || other.spendingBudgetVnd == _this.spendingBudgetVnd)&&(identical(other.usedPercent, _this.usedPercent) || other.usedPercent == _this.usedPercent)&&(identical(other.remainingVnd, _this.remainingVnd) || other.remainingVnd == _this.remainingVnd)&&(identical(other.threshold, _this.threshold) || other.threshold == _this.threshold));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExpenseBudgetDto;
  return Object.hash(runtimeType,_this.spendingBudgetVnd,_this.usedPercent,_this.remainingVnd,_this.threshold);
}

@override
String toString() {
  final _this = this as ExpenseBudgetDto;
  return 'ExpenseBudgetDto(spendingBudgetVnd: ${_this.spendingBudgetVnd}, usedPercent: ${_this.usedPercent}, remainingVnd: ${_this.remainingVnd}, threshold: ${_this.threshold})';
}


}

/// @nodoc
abstract mixin class $ExpenseBudgetDtoCopyWith<$Res>  {
  factory $ExpenseBudgetDtoCopyWith(ExpenseBudgetDto value, $Res Function(ExpenseBudgetDto) _then) = _$ExpenseBudgetDtoCopyWithImpl;
@useResult
$Res call({
 int spendingBudgetVnd, int usedPercent, int remainingVnd, String threshold
});




}
/// @nodoc
class _$ExpenseBudgetDtoCopyWithImpl<$Res>
    implements $ExpenseBudgetDtoCopyWith<$Res> {
  _$ExpenseBudgetDtoCopyWithImpl(this._self, this._then);

  final ExpenseBudgetDto _self;
  final $Res Function(ExpenseBudgetDto) _then;

/// Create a copy of ExpenseBudgetDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? spendingBudgetVnd = null,Object? usedPercent = null,Object? remainingVnd = null,Object? threshold = null,}) {
  return _then(ExpenseBudgetDto(
spendingBudgetVnd: null == spendingBudgetVnd ? _self.spendingBudgetVnd : spendingBudgetVnd // ignore: cast_nullable_to_non_nullable
as int,usedPercent: null == usedPercent ? _self.usedPercent : usedPercent // ignore: cast_nullable_to_non_nullable
as int,remainingVnd: null == remainingVnd ? _self.remainingVnd : remainingVnd // ignore: cast_nullable_to_non_nullable
as int,threshold: null == threshold ? _self.threshold : threshold // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ExpenseBudgetDto].
extension ExpenseBudgetDtoPatterns on ExpenseBudgetDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExpenseBudgetDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExpenseBudgetDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExpenseBudgetDto value)  $default,){
final _that = this;
switch (_that) {
case _ExpenseBudgetDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExpenseBudgetDto value)?  $default,){
final _that = this;
switch (_that) {
case _ExpenseBudgetDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int spendingBudgetVnd,  int usedPercent,  int remainingVnd,  String threshold)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExpenseBudgetDto() when $default != null:
return $default(_that.spendingBudgetVnd,_that.usedPercent,_that.remainingVnd,_that.threshold);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int spendingBudgetVnd,  int usedPercent,  int remainingVnd,  String threshold)  $default,) {final _that = this;
switch (_that) {
case _ExpenseBudgetDto():
return $default(_that.spendingBudgetVnd,_that.usedPercent,_that.remainingVnd,_that.threshold);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int spendingBudgetVnd,  int usedPercent,  int remainingVnd,  String threshold)?  $default,) {final _that = this;
switch (_that) {
case _ExpenseBudgetDto() when $default != null:
return $default(_that.spendingBudgetVnd,_that.usedPercent,_that.remainingVnd,_that.threshold);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExpenseBudgetDto implements ExpenseBudgetDto {
  const _ExpenseBudgetDto({required this.spendingBudgetVnd, required this.usedPercent, required this.remainingVnd, required this.threshold});
  factory _ExpenseBudgetDto.fromJson(Map<String, dynamic> json) => _$ExpenseBudgetDtoFromJson(json);

@override final  int spendingBudgetVnd;
@override final  int usedPercent;
@override final  int remainingVnd;
@override final  String threshold;

/// Create a copy of ExpenseBudgetDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExpenseBudgetDtoCopyWith<_ExpenseBudgetDto> get copyWith => __$ExpenseBudgetDtoCopyWithImpl<_ExpenseBudgetDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExpenseBudgetDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExpenseBudgetDto&&(identical(other.spendingBudgetVnd, spendingBudgetVnd) || other.spendingBudgetVnd == spendingBudgetVnd)&&(identical(other.usedPercent, usedPercent) || other.usedPercent == usedPercent)&&(identical(other.remainingVnd, remainingVnd) || other.remainingVnd == remainingVnd)&&(identical(other.threshold, threshold) || other.threshold == threshold));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,spendingBudgetVnd,usedPercent,remainingVnd,threshold);
}

@override
String toString() {
    return 'ExpenseBudgetDto(spendingBudgetVnd: $spendingBudgetVnd, usedPercent: $usedPercent, remainingVnd: $remainingVnd, threshold: $threshold)';
}


}

/// @nodoc
abstract mixin class _$ExpenseBudgetDtoCopyWith<$Res> implements $ExpenseBudgetDtoCopyWith<$Res> {
  factory _$ExpenseBudgetDtoCopyWith(_ExpenseBudgetDto value, $Res Function(_ExpenseBudgetDto) _then) = __$ExpenseBudgetDtoCopyWithImpl;
@override @useResult
$Res call({
 int spendingBudgetVnd, int usedPercent, int remainingVnd, String threshold
});




}
/// @nodoc
class __$ExpenseBudgetDtoCopyWithImpl<$Res>
    implements _$ExpenseBudgetDtoCopyWith<$Res> {
  __$ExpenseBudgetDtoCopyWithImpl(this._self, this._then);

  final _ExpenseBudgetDto _self;
  final $Res Function(_ExpenseBudgetDto) _then;

/// Create a copy of ExpenseBudgetDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? spendingBudgetVnd = null,Object? usedPercent = null,Object? remainingVnd = null,Object? threshold = null,}) {
  return _then(_ExpenseBudgetDto(
spendingBudgetVnd: null == spendingBudgetVnd ? _self.spendingBudgetVnd : spendingBudgetVnd // ignore: cast_nullable_to_non_nullable
as int,usedPercent: null == usedPercent ? _self.usedPercent : usedPercent // ignore: cast_nullable_to_non_nullable
as int,remainingVnd: null == remainingVnd ? _self.remainingVnd : remainingVnd // ignore: cast_nullable_to_non_nullable
as int,threshold: null == threshold ? _self.threshold : threshold // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$BudgetAlertDto {

 String? get crossed;
/// Create a copy of BudgetAlertDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BudgetAlertDtoCopyWith<BudgetAlertDto> get copyWith => _$BudgetAlertDtoCopyWithImpl<BudgetAlertDto>(this as BudgetAlertDto, _$identity);

  /// Serializes this BudgetAlertDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BudgetAlertDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BudgetAlertDto&&(identical(other.crossed, _this.crossed) || other.crossed == _this.crossed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BudgetAlertDto;
  return Object.hash(runtimeType,_this.crossed);
}

@override
String toString() {
  final _this = this as BudgetAlertDto;
  return 'BudgetAlertDto(crossed: ${_this.crossed})';
}


}

/// @nodoc
abstract mixin class $BudgetAlertDtoCopyWith<$Res>  {
  factory $BudgetAlertDtoCopyWith(BudgetAlertDto value, $Res Function(BudgetAlertDto) _then) = _$BudgetAlertDtoCopyWithImpl;
@useResult
$Res call({
 String? crossed
});




}
/// @nodoc
class _$BudgetAlertDtoCopyWithImpl<$Res>
    implements $BudgetAlertDtoCopyWith<$Res> {
  _$BudgetAlertDtoCopyWithImpl(this._self, this._then);

  final BudgetAlertDto _self;
  final $Res Function(BudgetAlertDto) _then;

/// Create a copy of BudgetAlertDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? crossed = freezed,}) {
  return _then(BudgetAlertDto(
crossed: freezed == crossed ? _self.crossed : crossed // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BudgetAlertDto].
extension BudgetAlertDtoPatterns on BudgetAlertDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BudgetAlertDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BudgetAlertDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BudgetAlertDto value)  $default,){
final _that = this;
switch (_that) {
case _BudgetAlertDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BudgetAlertDto value)?  $default,){
final _that = this;
switch (_that) {
case _BudgetAlertDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? crossed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BudgetAlertDto() when $default != null:
return $default(_that.crossed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? crossed)  $default,) {final _that = this;
switch (_that) {
case _BudgetAlertDto():
return $default(_that.crossed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? crossed)?  $default,) {final _that = this;
switch (_that) {
case _BudgetAlertDto() when $default != null:
return $default(_that.crossed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BudgetAlertDto implements BudgetAlertDto {
  const _BudgetAlertDto({this.crossed});
  factory _BudgetAlertDto.fromJson(Map<String, dynamic> json) => _$BudgetAlertDtoFromJson(json);

@override final  String? crossed;

/// Create a copy of BudgetAlertDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BudgetAlertDtoCopyWith<_BudgetAlertDto> get copyWith => __$BudgetAlertDtoCopyWithImpl<_BudgetAlertDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BudgetAlertDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BudgetAlertDto&&(identical(other.crossed, crossed) || other.crossed == crossed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,crossed);
}

@override
String toString() {
    return 'BudgetAlertDto(crossed: $crossed)';
}


}

/// @nodoc
abstract mixin class _$BudgetAlertDtoCopyWith<$Res> implements $BudgetAlertDtoCopyWith<$Res> {
  factory _$BudgetAlertDtoCopyWith(_BudgetAlertDto value, $Res Function(_BudgetAlertDto) _then) = __$BudgetAlertDtoCopyWithImpl;
@override @useResult
$Res call({
 String? crossed
});




}
/// @nodoc
class __$BudgetAlertDtoCopyWithImpl<$Res>
    implements _$BudgetAlertDtoCopyWith<$Res> {
  __$BudgetAlertDtoCopyWithImpl(this._self, this._then);

  final _BudgetAlertDto _self;
  final $Res Function(_BudgetAlertDto) _then;

/// Create a copy of BudgetAlertDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? crossed = freezed,}) {
  return _then(_BudgetAlertDto(
crossed: freezed == crossed ? _self.crossed : crossed // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
