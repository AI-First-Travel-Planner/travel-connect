import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/trip_expense/data/trip_expense_repository_provider.dart';
import '../../../core/shared/trip_expense/domain/trip_expense.dart';
import '../data/itinerary_repository_provider.dart';
import '../domain/itinerary.dart';
import '../domain/itinerary_repository.dart';
import '../domain/itinerary_save.dart';
import 'saved_itinerary_controller.dart';

/// Nút Hoàn tác hiện 5 giây (`PRD.md` FR-LT-25, TASK-028 §11 A5).
const activityUndoDuration = Duration(seconds: 5);

/// [serverBacked]: lịch trên máy chủ, dùng chung [savedItineraryProvider] với RD-63 (TASK-120 FR-T120-2).
typedef ActivityDetailKey = ({String tripId, bool serverBacked});

/// Lịch của một chuyến cho màn RD-57. `dependencies` để `ProviderScope` con của app (thay repository) dựng lại controller.
final activityDetailControllerProvider =
    AsyncNotifierProvider.autoDispose.family<ActivityDetailController, Itinerary, ActivityDetailKey>(
  ActivityDetailController.new,
  dependencies: [
    itineraryRepositoryProvider,
    itinerarySaveRepositoryProvider,
    savedItineraryProvider,
    itineraryEditorProvider,
  ],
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

enum UndoKind { put, pin }

/// Một lần sửa trên lịch máy chủ còn hoàn tác được (TASK-120 FR-T120-5).
class PendingUndo {
  const PendingUndo({
    required this.token,
    required this.kind,
    required this.before,
    required this.after,
    required this.activityId,
    required this.expiresAt,
  });

  final String token;
  final UndoKind kind;

  /// Bản chụp lịch ngay trước lần sửa.
  final ItinerarySaveDraft before;

  /// Lịch máy chủ trả về cho lần sửa đó.
  final Itinerary after;

  /// `null` khi lần sửa không gắn một hoạt động (áp dụng tối ưu, TASK-123 FR-T123-6).
  final String? activityId;
  final DateTime expiresAt;
}

/// Hoàn tác của một chuyến, dùng chung cho RD-57 và RD-63. Không `autoDispose`: xoá xong thì RD-57 đã đóng.
final itineraryEditorProvider = NotifierProvider.family<ItineraryEditor, PendingUndo?, String>(
  ItineraryEditor.new,
  dependencies: [savedItineraryProvider, itineraryRepositoryProvider, itinerarySaveRepositoryProvider],
);

class ItineraryEditor extends Notifier<PendingUndo?> {
  ItineraryEditor(this.tripId);

  final String tripId;

  @visibleForTesting
  DateTime Function() now = DateTime.now;

  var _seq = 0;

  @override
  PendingUndo? build() => null;

  /// Ghi bản hoàn tác của lần lưu vừa xong, thay bản cũ. Trả token cho snackbar.
  String record({
    required UndoKind kind,
    required ItinerarySaveDraft before,
    required Itinerary after,
    required String? activityId,
  }) {
    final token = 'sua-${++_seq}';
    state = PendingUndo(
      token: token,
      kind: kind,
      before: before,
      after: after,
      activityId: activityId,
      expiresAt: now().add(activityUndoDuration),
    );
    return token;
  }

  /// Thay một nơi hoặc một quán từ RD-63: gửi [draft], xong thì trả token Hoàn tác về [before]; [before] `null` là
  /// không hoàn tác được nên token cũng `null`. Kết quả `null` là đang lưu dở, chưa gửi gì.
  Future<Result<String?>?> replace(
    ItinerarySaveDraft draft, {
    required ItinerarySaveDraft? before,
    String? activityId,
  }) async {
    // Giữ lịch sống suốt thao tác, kể cả khi RD-63 đã đóng.
    final keep = ref.listen(savedItineraryProvider(tripId), (_, _) {});
    final saved = ref.read(savedItineraryProvider(tripId).notifier);
    final result = await saved.save(draft);
    // Lỗi: có thể đã vào, hoặc lịch đang giữ đã lệch, đọc lại để màn hiện đúng lịch máy chủ. Xung đột thì chờ người
    // dùng chạm "Tải lại".
    if (result case Err(:final failure) when !isVersionConflict(failure)) {
      unawaited(saved.reload().whenComplete(keep.close));
    } else {
      keep.close();
    }
    switch (result) {
      case null:
        return null;
      case Ok(:final value):
        if (before != null) {
          return Ok(record(kind: UndoKind.put, before: before, after: value, activityId: activityId));
        }
        clear();
        return const Ok(null);
      case Err(:final failure):
        return Err(failure);
    }
  }

  /// Vừa lưu một lần không có Hoàn tác: bản cũ không còn đúng.
  void clear() => state = null;

  /// Thời gian Hoàn tác của [token] còn lại; token cũ hoặc đã hết hạn thì [Duration.zero] (TASK-123 FR-T123-6).
  Duration remaining(String token) {
    final pending = state;
    if (pending == null || pending.token != token) return Duration.zero;
    final left = pending.expiresAt.difference(now());
    return left.isNegative ? Duration.zero : left;
  }

  /// Snackbar của [token] đã đóng mà không chạm Hoàn tác.
  void discard(String token) {
    if (ref.mounted && state?.token == token) state = null;
  }

  /// Lịch máy chủ: gửi lại bản chụp với `version` của lần lưu đó, không dựng trên lịch mới nhất; ai đó đã sửa tiếp
  /// thì máy chủ trả `409`. `null` là không gửi gì: token cũ, quá hạn, hoặc đang lưu dở (khi đó bản hoàn tác còn giữ).
  /// Lịch giả: token do kho giả sinh.
  Future<Result<ItineraryEdit>?> undo(String token, {required bool serverBacked}) async {
    if (!serverBacked) return ref.read(itineraryRepositoryProvider).undo(tripId, token);
    final pending = state;
    if (pending == null || pending.token != token) return null;
    // Giữ lịch sống suốt thao tác, kể cả khi RD-63 đã đóng.
    final keep = ref.listen(savedItineraryProvider(tripId), (_, _) {});
    final saved = ref.read(savedItineraryProvider(tripId).notifier);
    if (!now().isBefore(pending.expiresAt) || saved.hasWrittenSince(pending.after)) {
      keep.close();
      state = null;
      return null;
    }
    final after = pending.after;
    final result = await switch (pending.kind) {
      UndoKind.put => saved.save(pending.before.undoOnto(after)),
      UndoKind.pin => saved.setPinned(
        pending.activityId!,
        !after.find(pending.activityId!)!.activity.isPinned,
        after.version,
      ),
    };
    if (result != null) discard(token);
    switch (result) {
      case null:
        keep.close();
        return null;
      case Ok(:final value):
        keep.close();
        return Ok(ItineraryEdit(itinerary: value, changedActivityIds: [?pending.activityId]));
      case Err(:final failure):
        // Không biết đã vào hay chưa, hoặc lịch đang giữ đã lệch: đọc lại để màn hiện đúng lịch máy chủ. Xung đột thì
        // chờ người dùng chạm "Tải lại".
        if (isVersionConflict(failure)) {
          keep.close();
        } else {
          unawaited(saved.reload().whenComplete(keep.close));
        }
        return Err(failure);
    }
  }
}

/// Lịch đã được sửa ở nơi khác. Mã `…_ACTIVITY_…` là của bản giả (contract cũ).
bool isVersionConflict(Failure failure) =>
    failure is ApiFailure &&
    (failure.code == 'ITINERARY_VERSION_CONFLICT' || failure.code == 'ITINERARY_ACTIVITY_VERSION_CONFLICT');

/// Một lần sửa gửi lên máy chủ. Giữ nguyên khi kết quả chưa rõ, để "Thử lại" gửi đúng thân cũ, cùng `version`.
class _ServerEdit {
  const _ServerEdit.put(this.request, this.activityId, this.before, ItinerarySaveDraft this.draft, {required this.undoable})
    : isPinned = null;

  const _ServerEdit.pin(this.request, this.activityId, this.before, bool this.isPinned) : draft = null, undoable = true;

  /// Yêu cầu của màn; "Thử lại" đưa lại đúng đối tượng này.
  final Object request;
  final String activityId;
  final Itinerary before;
  final ItinerarySaveDraft? draft;
  final bool? isPinned;
  final bool undoable;

  bool isReflectedIn(Itinerary current) =>
      draft?.isReflectedIn(current) ?? current.find(activityId)?.activity.isPinned == isPinned;
}

/// Đọc lịch và gửi từng thao tác sửa. Chip, công tắc đổi ngay; lưu lỗi thì trả về giá trị cũ (MASTER §5).
/// Mọi hàm sửa trả nguyên [Result] để màn chọn câu báo, nút Hoàn tác hoặc hộp thoại xung đột; `null` là bỏ qua vì
/// đang có lần lưu khác.
class ActivityDetailController extends AsyncNotifier<Itinerary> {
  ActivityDetailController(this.key);

  final ActivityDetailKey key;

  String get tripId => key.tripId;

  ItineraryRepository get _repository => ref.read(itineraryRepositoryProvider);

  SavedItineraryController get _saved => ref.read(savedItineraryProvider(tripId).notifier);

  /// Đang hiện bản tạm, hoặc đã xoá xong và màn sắp đóng: chưa nhận lịch từ [savedItineraryProvider].
  var _holding = false;

  _ServerEdit? _unclear;

  @override
  Future<Itinerary> build() async {
    if (key.serverBacked) {
      final provider = savedItineraryProvider(tripId);
      ref.listen(provider, (_, next) {
        if (!_holding) state = next;
      });
      return ref.read(provider.future);
    }
    final result = await ref.watch(itineraryRepositoryProvider).load(tripId);
    return switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
  }

  /// Mở màn lỗi, bấm Thử lại: đọc lại từ đầu.
  void retry() => key.serverBacked ? ref.invalidate(savedItineraryProvider(tripId)) : ref.invalidateSelf();

  /// Tải lại sau xung đột: bỏ thao tác vừa làm, không ghi đè. Trả lỗi đọc nếu có.
  Future<Failure?> reload() async {
    if (!key.serverBacked) {
      ref.invalidateSelf();
      return null;
    }
    return switch (await _saved.reload()) {
      Ok() => null,
      Err(:final failure) => failure,
    };
  }

  Future<Result<ItineraryEdit>?> updateActivity(String activityId, ActivityPatch patch) async {
    if (key.serverBacked) {
      // Nơi vừa mất khỏi lịch: màn đang tự báo và đóng, không gửi gì.
      if (ref.read(savedItineraryProvider(tripId)).value?.find(activityId) == null) return null;
      final edit = _editFor(activityId, patch);
      if (edit != null) return _send(edit, shown: patch);
    }
    final before = state.value;
    if (before != null) state = AsyncData(_patched(before, activityId, patch));
    final result = await _repository.updateActivity(tripId, activityId, patch);
    _settle(result, before);
    return result;
  }

  /// `null` khi thao tác chưa có route (ghi chú, ngân sách, dự phòng: B-13); kho trả "chưa hỗ trợ".
  _ServerEdit? _editFor(String activityId, ActivityPatch patch) {
    if (identical(_unclear?.request, patch)) return _unclear;
    final before = ref.read(savedItineraryProvider(tripId)).requireValue;
    final activity = before.find(activityId)!.activity;
    if (patch.isPinned case final isPinned?) return _ServerEdit.pin(patch, activityId, before, isPinned);
    if (patch.date == null && patch.startTime == null && patch.durationMinutes == null) return null;
    final start = patch.startTime ?? activity.startTime;
    final end = start + (patch.durationMinutes ?? activity.length);
    final draft = ItinerarySaveDraft.from(before);
    return _ServerEdit.put(
      patch,
      activityId,
      before,
      patch.date == null ? draft.retime(activityId, start, end) : draft.moveTo(activityId, patch.date!, start, end),
      // Chip thời lượng không có Hoàn tác (TASK-028 FR-T028-4).
      undoable: patch.durationMinutes == null,
    );
  }

  /// Gửi [edit] qua đường ghi chung của lịch máy chủ. [shown] là bản hiện tạm; vắng là xoá, màn đóng khi xong.
  Future<Result<ItineraryEdit>?> _send(_ServerEdit edit, {ActivityPatch? shown}) async {
    final saved = _saved;
    final resent = identical(_unclear, edit);
    final held = state.value;
    _holding = true;
    if (shown != null && held != null) state = AsyncData(_patched(held, edit.activityId, shown));

    final draft = edit.draft;
    var result = draft != null
        ? await saved.save(draft)
        : await saved.setPinned(edit.activityId, edit.isPinned!, edit.before.version);
    if (result case Err(:final failure)) {
      _unclear = isOutcomeUnknown(failure) ? edit : null;
      // Gửi lại mà `409`: có thể lần gửi trước đã vào (§6 luật 5).
      if (resent && isVersionConflict(failure)) {
        if (await saved.reload() case Ok(:final value) when edit.isReflectedIn(value)) result = Ok(value);
      }
    } else if (result != null) {
      _unclear = null;
    }
    if (!ref.mounted) return _asEdit(result, edit, null);

    String? token;
    if (result case Ok(:final value)) {
      final editor = ref.read(itineraryEditorProvider(tripId).notifier);
      if (edit.undoable) {
        token = editor.record(
          kind: draft != null ? UndoKind.put : UndoKind.pin,
          before: ItinerarySaveDraft.from(edit.before),
          after: value,
          activityId: edit.activityId,
        );
      } else {
        editor.clear();
      }
    }
    // Xoá xong thì giữ nguyên lịch ở đây để màn không báo "không còn trong lịch" trước khi đóng.
    if (shown != null || result is! Ok) {
      _holding = false;
      state = ref.read(savedItineraryProvider(tripId));
    }
    return _asEdit(result, edit, token);
  }

  Result<ItineraryEdit>? _asEdit(Result<Itinerary>? result, _ServerEdit edit, String? token) => switch (result) {
    null => null,
    Ok(:final value) => Ok(ItineraryEdit(itinerary: value, changedActivityIds: [edit.activityId], undoToken: token)),
    Err(:final failure) => Err(failure),
  };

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
  Future<Result<ItineraryEdit>?> delete(ItineraryActivity activity) async {
    if (!key.serverBacked) {
      final current = state.value?.find(activity.id)?.activity;
      return current == null ? null : _repository.deleteActivity(tripId, current.id, current.version);
    }
    if (_unclear case final unclear? when identical(unclear.request, activity)) return _send(unclear);
    final before = ref.read(savedItineraryProvider(tripId)).value;
    if (before?.find(activity.id) == null) return null;
    // Nơi tự nhập có thể không được máy chủ nhận lại qua `placeId` (§6 luật 7).
    final custom = activity.place.origin == PlaceOrigin.userManual || activity.place.origin == PlaceOrigin.userPinned;
    final draft = ItinerarySaveDraft.from(before!).remove(activity.id);
    return _send(_ServerEdit.put(activity, activity.id, before, draft, undoable: !custom));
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

  /// Lịch giả vừa hoàn tác xong; lịch máy chủ tự về qua [savedItineraryProvider].
  void undone(Itinerary itinerary) {
    if (!key.serverBacked) state = AsyncData(itinerary);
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
