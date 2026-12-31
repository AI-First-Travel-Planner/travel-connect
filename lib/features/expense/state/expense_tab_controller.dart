import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    final repository = _repository;
    final (summary, items) = await (repository.fetchSummary(tripId), repository.fetchAll(tripId)).wait;
    return switch ((summary, items)) {
      (Ok(value: final summary), Ok(value: final items)) => ExpenseBook(summary: summary, items: items),
      (Err(:final failure), _) || (_, Err(:final failure)) => throw failure,
    };
  }

  /// Ghi một khoản rồi cập nhật tab từ phản hồi (§6 luật 5). Trả kết quả ngay khi máy chủ nhận: cần đọc lại danh sách
  /// thì đọc sau, không giữ biểu mẫu.
  Future<Result<ExpenseAdded>> add(ExpenseDraft draft, String idempotencyKey) async {
    final result = await _repository.add(tripId, draft, idempotencyKey);
    if (result case Ok(:final value) when ref.mounted) unawaited(_apply(value));
    return result;
  }

  Future<void> _apply(ExpenseAdded added) async {
    final book = state.value;
    if (book == null) return ref.invalidateSelf();
    final summary = added.summary;
    final items = _insert(book.items, added.expense);
    state = AsyncData(ExpenseBook(summary: summary, items: items));
    if (summary.expenseCount == items.length) return;
    // Người khác vừa ghi, hoặc lần gửi trước đã vào máy chủ. Đọc lại lỗi thì giữ danh sách đang có.
    final fresh = await _repository.fetchAll(tripId);
    if (fresh case Ok(:final value) when ref.mounted && identical(state.value?.summary, summary)) {
      state = AsyncData(ExpenseBook(summary: summary, items: value));
    }
  }

  /// Khoản vừa ghi đứng đầu ngày của nó, như máy chủ sắp.
  static List<TripExpense> _insert(List<TripExpense> items, TripExpense expense) {
    if (items.any((e) => e.id == expense.id)) return items;
    final at = items.indexWhere((e) => !e.date.isAfter(expense.date));
    return [...items]..insert(at < 0 ? items.length : at, expense);
  }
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

/// Các ngày chọn được ở "Ngày chi" của một chuyến (§6 luật 3).
class ExpenseDays {
  ExpenseDays({required DateTime first, required DateTime last, required DateTime today})
      : first = _dateOnly(first),
        last = _dateOnly(last),
        today = _dateOnly(today);

  final DateTime first;
  final DateTime last;
  final DateTime today;

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Ngày gửi cho "Trước chuyến đi": hôm nay nếu chưa tới ngày đi, không thì ngày liền trước ngày đi.
  DateTime get beforeTrip => today.isBefore(first) ? today : DateTime(first.year, first.month, first.day - 1);

  DateTime get initial => today.isBefore(first) ? beforeTrip : (today.isAfter(last) ? last : today);

  bool get ended => last.isBefore(today);

  List<DateTime> get tripDays => [
        for (var d = first; !d.isAfter(last); d = DateTime(d.year, d.month, d.day + 1)) d,
      ];
}
