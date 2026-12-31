import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/trip_expense/data/trip_expense_repository_provider.dart';
import '../../../core/shared/trip_expense/domain/trip_expense.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart' show vietnamTime;

/// "Hôm nay" của tab Chi tiêu, theo giờ Việt Nam.
final expenseClockProvider = Provider<DateTime Function()>((ref) => vietnamTime);

/// Tổng hợp và mọi khoản chi của chuyến, theo thứ tự máy chủ trả.
class ExpenseBook {
  const ExpenseBook({required this.summary, required this.items});

  final ExpenseSummary summary;
  final List<TripExpense> items;
}

/// Không giữ khi rời tab, nên mở lại là đọc mới (TASK-226 §6 luật 8).
final expenseTabProvider = AsyncNotifierProvider.autoDispose.family<ExpenseTabController, ExpenseBook, String>(
  ExpenseTabController.new,
  dependencies: [tripExpenseRepositoryProvider],
  retry: (_, _) => null,
);

class ExpenseTabController extends AsyncNotifier<ExpenseBook> {
  ExpenseTabController(this.tripId);

  final String tripId;

  TripExpenseRepository get _repository =>
      ref.read(tripExpenseRepositoryProvider) ?? (throw StateError('Chưa có kho chi tiêu'));

  @override
  Future<ExpenseBook> build() async {
    ref.watch(tripExpenseRepositoryProvider);
    return switch (await _read()) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
  }

  Future<Result<ExpenseBook>> _read() async {
    final repository = _repository;
    final (summary, items) = await (repository.fetchSummary(tripId), repository.fetchAll(tripId)).wait;
    return switch ((summary, items)) {
      (Ok(value: final summary), Ok(value: final items)) => Ok(ExpenseBook(summary: summary, items: items)),
      (Err(:final failure), _) || (_, Err(:final failure)) => Err(failure),
    };
  }

  /// Ghi một khoản rồi cập nhật tab từ phản hồi (§6 luật 5). Trả kết quả ngay khi máy chủ nhận: cần đọc lại danh sách
  /// thì đọc sau, không giữ biểu mẫu.
  Future<Result<ExpenseAdded>> add(ExpenseDraft draft, String idempotencyKey) async {
    final result = await _repository.add(tripId, draft, idempotencyKey);
    if (!ref.mounted) return result;
    switch (result) {
      case Ok(:final value):
        unawaited(_apply(value.summary, (items) => _insert(items, value.expense)));
      case Err(:final failure):
        _reloadWhenGone(failure);
    }
    return result;
  }

  /// Sửa một khoản (TASK-227). Đổi ngày thì đọc lại để đúng thứ tự máy chủ (§6 luật 7).
  Future<Result<ExpenseAdded>> edit(String expenseId, ExpensePatch patch) async {
    final result = await _repository.edit(tripId, expenseId, patch);
    if (!ref.mounted) return result;
    switch (result) {
      case Ok(:final value):
        unawaited(
          _apply(
            value.summary,
            (items) => patch.date == null
                ? [for (final e in items) e.id == expenseId ? value.expense : e]
                : _insert([for (final e in items) if (e.id != expenseId) e], value.expense),
            reread: patch.date != null,
          ),
        );
      case Err(:final failure):
        _reloadWhenGone(failure);
    }
    return result;
  }

  /// Xoá một khoản. Máy chủ báo không còn thì coi như đã xoá (§6 luật 6), chỉ là phải đọc lại vì không có tổng mới.
  Future<Result<void>> remove(String expenseId) async {
    final result = await _repository.delete(tripId, expenseId);
    if (!ref.mounted) return result;
    switch (result) {
      case Ok(:final value):
        unawaited(_apply(value, (items) => [for (final e in items) if (e.id != expenseId) e]));
        return const Ok(null);
      case Err(failure: ApiFailure(code: 'EXPENSE_NOT_FOUND')):
        ref.invalidateSelf();
        return const Ok(null);
      case Err(:final failure):
        _reloadWhenGone(failure);
        return Err(failure);
    }
  }

  /// "Tải lại" khi người khác vừa sửa: đọc lại cả tab, trả bản mới của [expenseId], `null` là đã bị xoá. Đọc lỗi thì
  /// tab giữ nguyên (§6 luật 4, 5).
  Future<Result<TripExpense?>> reread(String expenseId) async {
    final result = await _read();
    switch (result) {
      case Ok(:final value):
        if (ref.mounted) state = AsyncData(value);
        return Ok(value.items.where((e) => e.id == expenseId).firstOrNull);
      case Err(:final failure):
        if (ref.mounted) _reloadWhenGone(failure);
        return Err(failure);
    }
  }

  /// Ngân sách và `version` của chuyến, đọc mỗi lần mở tấm vì từ tab này vẫn sửa được chuyến (TASK-228 §5).
  Future<Result<SpendingBudget>> fetchBudget() async {
    final result = await _repository.fetchBudget(tripId);
    if (!ref.mounted) return result;
    switch (result) {
      // Ngân sách trên máy chủ đã khác khối tổng: người khác vừa đổi, hoặc lần lưu trước đã vào.
      case Ok(:final value) when state.value != null && value.budgetVnd != state.value?.summary.budget?.spendingBudgetVnd:
        ref.invalidateSelf();
      case Ok():
        break;
      case Err(:final failure):
        _reloadWhenGone(failure);
    }
    return result;
  }

  /// Đặt ngân sách. Phản hồi của chuyến không có số đã dùng và ngưỡng nên xong thì tab đọc lại, dù tấm còn mở hay
  /// không. Đọc lại lỗi thì tab báo lỗi, ngân sách vẫn đã lưu (TASK-228 §6 luật 7).
  Future<Result<void>> setBudget(int version, int budgetVnd) async {
    final result = await _repository.setBudget(tripId, version: version, budgetVnd: budgetVnd);
    if (!ref.mounted) return result;
    switch (result) {
      case Ok():
        ref.invalidateSelf();
      case Err(:final failure):
        _reloadWhenGone(failure);
    }
    return result;
  }

  /// Chuyến hoặc khoản chi không còn: tab đang nằm dưới biểu mẫu phải đọc lại.
  void _reloadWhenGone(Failure failure) {
    if (failure case ApiFailure(code: 'TRIP_NOT_FOUND' || 'EXPENSE_NOT_FOUND')) ref.invalidateSelf();
  }

  Future<void> _apply(
    ExpenseSummary summary,
    List<TripExpense> Function(List<TripExpense> items) change, {
    bool reread = false,
  }) async {
    final book = state.value;
    if (book == null) return ref.invalidateSelf();
    final items = change(book.items);
    state = AsyncData(ExpenseBook(summary: summary, items: items));
    if (!reread && summary.expenseCount == items.length) return;
    // Người khác vừa ghi, hoặc lần gửi trước đã vào máy chủ. Đọc lại lỗi thì giữ danh sách đang có.
    final fresh = await _repository.fetchAll(tripId);
    if (fresh case Ok(:final value) when ref.mounted && identical(state.value?.summary, summary)) {
      state = AsyncData(ExpenseBook(summary: summary, items: value));
    }
  }

  /// Khoản vừa lưu đứng đầu ngày của nó, như máy chủ sắp.
  static List<TripExpense> _insert(List<TripExpense> items, TripExpense expense) {
    if (items.any((e) => e.id == expense.id)) return items;
    final at = items.indexWhere((e) => !e.date.isAfter(expense.date));
    return [...items]..insert(at < 0 ? items.length : at, expense);
  }
}

/// Một nơi trong lịch để gắn khoản chi (tấm "Ở đâu", TASK-227).
class ExpensePlace {
  const ExpensePlace({required this.activityId, required this.name, required this.date, required this.startTime});

  final String activityId;
  final String name;
  final DateTime date;

  /// Phút từ 00:00.
  final int startTime;
}

/// Một nhóm khoản chi trên tab. Theo ngày thì có [day], `null` là "Trước chuyến đi"; theo nhóm thì có [category].
class ExpenseGroup {
  const ExpenseGroup({required this.key, required this.items, this.day, this.category});

  final String key;
  final List<TripExpense> items;
  final DateTime? day;
  final ExpenseCategory? category;

  int get totalVnd => items.fold(0, (sum, e) => sum + e.amountVnd);
}

/// [items] đã theo thứ tự ngày mới trước, nên khoản trước ngày đi tự nằm cuối.
List<ExpenseGroup> groupExpensesByDay(List<TripExpense> items, DateTime firstDay) {
  final groups = <String, List<TripExpense>>{};
  for (final e in items) {
    final key = e.date.isBefore(firstDay) ? 'before' : e.date.toIso8601String().substring(0, 10);
    (groups[key] ??= []).add(e);
  }
  return [
    for (final MapEntry(:key, :value) in groups.entries)
      ExpenseGroup(key: key, items: value, day: key == 'before' ? null : value.first.date),
  ];
}

List<ExpenseGroup> groupExpensesByCategory(List<TripExpense> items) => [
      for (final category in ExpenseCategory.values)
        if ([for (final e in items) if (e.category == category) e] case final rows when rows.isNotEmpty)
          ExpenseGroup(key: category.name, items: rows, category: category),
    ];

/// Các ngày chọn được ở "Ngày chi" của một chuyến (TASK-226 §6 luật 3).
class ExpenseDays {
  ExpenseDays({required DateTime first, required DateTime last, required DateTime today, DateTime? original})
      : first = _dateOnly(first),
        last = _dateOnly(last),
        today = _dateOnly(today),
        original = original == null ? null : _dateOnly(original);

  final DateTime first;
  final DateTime last;
  final DateTime today;

  /// Ngày của khoản đang sửa. Nằm ngoài lịch thì vẫn phải chọn lại được, không bị đổi ngầm (TASK-227 §6 luật 2).
  final DateTime? original;

  ExpenseDays withOriginal(DateTime date) => ExpenseDays(first: first, last: last, today: today, original: date);

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Ngày gửi cho "Trước chuyến đi": ngày gốc của khoản đang sửa nếu nó đã ở nhóm này; không thì hôm nay nếu chưa tới
  /// ngày đi, hoặc ngày liền trước ngày đi.
  DateTime get beforeTrip {
    if (original case final date? when date.isBefore(first)) return date;
    return today.isBefore(first) ? today : DateTime(first.year, first.month, first.day - 1);
  }

  DateTime get initial => today.isBefore(first) ? beforeTrip : (today.isAfter(last) ? last : today);

  bool get ended => last.isBefore(today);

  /// Các ngày của lịch, thêm ngày gốc của khoản đang sửa khi nó sau ngày cuối.
  List<DateTime> get tripDays => [
        for (var d = first; !d.isAfter(last); d = DateTime(d.year, d.month, d.day + 1)) d,
        if (original case final date? when date.isAfter(last)) date,
      ];
}
