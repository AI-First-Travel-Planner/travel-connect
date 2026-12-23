import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../../../core/shared/trip_expense/data/trip_expense_repository_provider.dart';
import '../../../core/shared/trip_expense/domain/trip_expense.dart';
import '../data/itinerary_repository_provider.dart';
import '../domain/itinerary.dart';
import '../domain/itinerary_repository.dart';

/// Lịch của một chuyến cho màn RD-57. `dependencies` để `ProviderScope` con của app (thay repository) dựng lại controller.
final activityDetailControllerProvider =
    AsyncNotifierProvider.autoDispose.family<ActivityDetailController, Itinerary, String>(
  ActivityDetailController.new,
  dependencies: [itineraryRepositoryProvider],
);

/// Số nơi tối đa ở tấm "Thêm dự phòng" (design RD-57f).
const backupCandidateLimit = 4;

/// Khoản chi gắn một hoạt động (mục "Chi tiêu" của RD-57, `expense.md` §2.2 `activityId`).
typedef ActivityExpenseKey = ({String tripId, String activityId});

/// Có kho chi tiêu hay chưa (backend chưa có `expense.md` thì chưa). Màn hỏi ở đây, không đọc tầng data.
final expenseAvailableProvider = Provider<bool>(
  (ref) => ref.watch(tripExpenseRepositoryProvider) != null,
  dependencies: [tripExpenseRepositoryProvider],
);

final activityExpensesProvider =
    AsyncNotifierProvider.autoDispose.family<ActivityExpensesController, List<TripExpense>, ActivityExpenseKey>(
  ActivityExpensesController.new,
  dependencies: [tripExpenseRepositoryProvider],
);

/// Đọc và ghi khoản chi của một hoạt động. Lỗi đọc chỉ làm mục "Chi tiêu" lỗi, không chặn cả màn.
class ActivityExpensesController extends AsyncNotifier<List<TripExpense>> {
  ActivityExpensesController(this.key);

  final ActivityExpenseKey key;

  @override
  Future<List<TripExpense>> build() async {
    final repository = ref.watch(tripExpenseRepositoryProvider);
    if (repository == null) throw StateError('Chưa có kho chi tiêu: màn không được đọc khoản chi');
    final result = await repository.listForActivity(key.tripId, key.activityId);
    return switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
  }

  void reload() => ref.invalidateSelf();

  /// Ghi một khoản; [idempotencyKey] giữ nguyên khi "Thử lại" (rule 04). Xong thì đọc lại mục.
  Future<Result<ExpenseAdded>> add(ExpenseDraft draft, String idempotencyKey) async {
    final repository = ref.read(tripExpenseRepositoryProvider);
    if (repository == null) throw StateError('Chưa có kho chi tiêu: màn không được ghi khoản chi');
    final result = await repository.add(key.tripId, draft, idempotencyKey);
    if (result is Ok && ref.mounted) ref.invalidateSelf();
    return result;
  }
}

/// Hoàn tác từ RD-63 sau khi RD-57 đã đóng (xoá hoạt động): không cần controller của màn đã đóng.
final itineraryEditorProvider = Provider<ItineraryEditor>(
  (ref) => ItineraryEditor(ref.watch(itineraryRepositoryProvider)),
  dependencies: [itineraryRepositoryProvider],
);

class ItineraryEditor {
  const ItineraryEditor(this._repository);

  final ItineraryRepository _repository;

  Future<Result<ItineraryEdit>> undo(String tripId, String undoToken) => _repository.undo(tripId, undoToken);
}

/// Đọc lịch và gửi từng thao tác sửa. Chip, công tắc đổi ngay; lưu lỗi thì trả về giá trị cũ (MASTER §5).
/// Mọi hàm sửa trả nguyên [Result] để màn chọn câu báo, nút Hoàn tác hoặc hộp thoại xung đột.
class ActivityDetailController extends AsyncNotifier<Itinerary> {
  ActivityDetailController(this.tripId);

  final String tripId;

  ItineraryRepository get _repository => ref.read(itineraryRepositoryProvider);

  @override
  Future<Itinerary> build() async {
    final result = await ref.watch(itineraryRepositoryProvider).load(tripId);
    return switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
  }

  /// Đọc lại lịch (Thử lại, Tải lại sau xung đột); bỏ thao tác vừa làm, không ghi đè.
  void reload() => ref.invalidateSelf();

  Future<Result<ItineraryEdit>> updateActivity(String activityId, ActivityPatch patch) async {
    final before = state.value;
    if (before != null) state = AsyncData(_patched(before, activityId, patch));
    final result = await _repository.updateActivity(tripId, activityId, patch);
    _settle(result, before);
    return result;
  }

  /// Đưa hoạt động lên ([by] = -1) hoặc xuống (+1) trong ngày; giờ giữ nguyên (AC-LT-25.3).
  Future<Result<ItineraryEdit>?> move(String activityId, int by) async {
    final before = state.value;
    final hit = before?.find(activityId);
    if (before == null || hit == null) return null;
    final order = [...hit.day.activities];
    final from = order.indexOf(hit.activity);
    final to = from + by;
    if (to < 0 || to >= order.length) return null;
    order.insert(to, order.removeAt(from));
    final result = await _repository.reorderDay(tripId, hit.day.date, [
      for (final a in order) (activityId: a.id, version: a.version),
    ]);
    _settle(result, before);
    return result;
  }

  /// Xoá xong thì màn đóng và RD-63 báo "Đã xoá": giữ nguyên lịch ở đây để màn không báo "không còn trong lịch".
  Future<Result<ItineraryEdit>?> delete(String activityId) async {
    final activity = state.value?.find(activityId)?.activity;
    if (activity == null) return null;
    return _repository.deleteActivity(tripId, activityId, activity.version);
  }

  /// Đổi sang nơi dự phòng (§2.8); nơi cũ lui về dự phòng, giờ giữ.
  Future<Result<ItineraryEdit>?> swapBackup(String activityId) async {
    final before = state.value;
    final activity = before?.find(activityId)?.activity;
    if (activity == null) return null;
    final result = await _repository.swapBackup(tripId, activityId, activity.version);
    _settle(result, before);
    return result;
  }

  /// Tối đa [backupCandidateLimit] nơi cùng loại, cùng điểm đến của ngày, chưa có trong lịch (TASK-029 FR-T029-3).
  Future<Result<List<ActivityPlace>>?> backupCandidates(String activityId) async {
    final itinerary = state.value;
    final hit = itinerary?.find(activityId);
    if (itinerary == null || hit == null) return null;
    final result = await _repository.searchPlaces(tripId, kind: hit.activity.kind, destinationId: hit.day.destinationId);
    final taken = {
      for (final d in itinerary.days)
        for (final a in d.activities) a.place.id,
    };
    return switch (result) {
      Ok(:final value) => Ok([
          for (final c in value)
            if (!taken.contains(c.place.id)) c.place,
        ].take(backupCandidateLimit).toList()),
      Err(:final failure) => Err(failure),
    };
  }

  Future<Result<ItineraryEdit>> undo(String undoToken) async {
    final result = await _repository.undo(tripId, undoToken);
    _settle(result, state.value);
    return result;
  }

  void _settle(Result<ItineraryEdit> result, Itinerary? before) {
    if (!ref.mounted) return;
    switch (result) {
      case Ok(:final value):
        state = AsyncData(value.itinerary);
      case Err():
        if (before != null) state = AsyncData(before);
    }
  }

  /// Bản hiện tạm trong lúc chờ lưu: chỉ đổi field của hoạt động, chưa xếp lại ngày.
  static Itinerary _patched(Itinerary it, String activityId, ActivityPatch patch) {
    ItineraryActivity apply(ItineraryActivity a) {
      if (a.id != activityId) return a;
      final start = patch.startTime ?? a.startTime;
      final length = patch.durationMinutes ?? a.length;
      return a.copyWith(
        date: patch.date,
        startTime: start,
        endTime: start + length,
        durationMinutes: patch.durationMinutes,
        isPinned: patch.isPinned,
        note: patch.note,
        budgetVnd: patch.budgetVnd,
        // Gắn dự phòng cần nơi từ máy chủ nên chỉ hiện tạm khi bỏ.
        backup: patch.backupPlaceId?.value == null && patch.backupPlaceId != null ? (value: null) : null,
      );
    }

    return it.copyWith(days: [
      for (final d in it.days) d.copyWith(activities: [for (final a in d.activities) apply(a)]),
    ]);
  }
}
