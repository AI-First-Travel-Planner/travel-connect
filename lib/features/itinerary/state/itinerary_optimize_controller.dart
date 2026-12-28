import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../data/itinerary_repository_provider.dart';
import '../domain/itinerary.dart';
import '../domain/itinerary_optimization.dart';
import '../domain/itinerary_save.dart';
import 'activity_detail_controller.dart';
import 'saved_itinerary_controller.dart';

// RD-65 Tối ưu lịch trình (TASK-123 FR-T123-2, 4, 5, 6): xem trước bằng `POST …/optimizations`, áp dụng bằng
// `SavedItineraryController.save`, hoàn tác qua `itineraryEditorProvider` của TASK-120.

/// Giờ hiện tại cho lối vào "Tối ưu" và bước kiểm ngày lúc áp dụng; test thay để đi qua nửa đêm.
final itineraryClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Kết quả RD-65 trả cho RD-63 khi áp dụng xong. [undoToken] `null` thì snackbar không có "Hoàn tác" (§6 luật 9).
class OptimizeApplied {
  const OptimizeApplied({required this.firstAppliedDate, this.undoToken});

  final DateTime firstAppliedDate;
  final String? undoToken;
}

/// Điều màn phải làm sau một thao tác.
sealed class OptimizeNotice {
  const OptimizeNotice();
}

/// Lưu xong: RD-65 đóng và trả [applied].
final class OptimizeDone extends OptimizeNotice {
  const OptimizeDone(this.applied);

  final OptimizeApplied applied;
}

/// Snackbar một câu, giữ RD-65.
final class OptimizeMessage extends OptimizeNotice {
  const OptimizeMessage(this.text);

  final String text;
}

/// Áp dụng chưa rõ kết quả (mất mạng, `5xx`): snackbar kèm "Thử lại" gửi lại đúng bản nháp (§6 luật 9).
final class OptimizeRetry extends OptimizeNotice {
  const OptimizeRetry(this.failure);

  final Failure failure;
}

/// Áp dụng bị máy chủ từ chối (`422` và 4xx khác): snackbar không có "Thử lại", giữ RD-65.
final class OptimizeRejected extends OptimizeNotice {
  const OptimizeRejected(this.failure);

  final Failure failure;
}

/// Chuyến hoặc lịch không còn: đóng RD-65, RD-63 báo [text].
final class OptimizeGone extends OptimizeNotice {
  const OptimizeGone(this.text);

  final String text;
}

class OptimizeState {
  const OptimizeState({this.result, this.off = const {}, this.applying = false, this.failure});

  final ItineraryOptimization? result;

  /// `dayIndex` của các ngày `changed` người dùng đã tắt.
  final Set<int> off;
  final bool applying;
  final Failure? failure;

  bool get loading => result == null && failure == null;

  TravelComparison? get comparison => result?.compare(off);

  OptimizeState copyWith({Set<int>? off, bool? applying}) =>
      OptimizeState(result: result, off: off ?? this.off, applying: applying ?? this.applying, failure: failure);
}

final itineraryOptimizeProvider = NotifierProvider.autoDispose
    .family<ItineraryOptimizeController, OptimizeState, String>(
      ItineraryOptimizeController.new,
      dependencies: [
        savedItineraryProvider,
        itineraryEditorProvider,
        itineraryOptimizeRepositoryProvider,
        itineraryClockProvider,
      ],
    );

/// Bản nháp áp dụng giữ lại khi kết quả chưa rõ, để "Thử lại" gửi đúng thân cũ, cùng `version`.
class _Apply {
  const _Apply(this.draft, this.restore, this.firstAppliedDate);

  final ItinerarySaveDraft draft;

  /// Bản chụp hoàn tác: lịch trước khi áp dụng, mang `isManuallyEdited` cũ.
  final ItinerarySaveDraft restore;
  final DateTime firstAppliedDate;
}

class ItineraryOptimizeController extends Notifier<OptimizeState> {
  ItineraryOptimizeController(this.tripId);

  final String tripId;

  /// Lúc gửi `POST` xem trước đang hiện, và `timezone` của lịch lúc đó (FR-T123-5 bước 1).
  DateTime? _previewAt;
  String? _timezone;

  /// Lần áp dụng chưa rõ kết quả gần nhất (§6 luật 9). [_toggled]: người dùng đã đổi công tắc sau lần đó, nên lần
  /// bấm sau dựng bản nháp mới; [_unclear] chỉ còn để đối chiếu khi gặp `409`.
  _Apply? _unclear;
  var _toggled = false;

  /// Còn lần áp dụng chưa rõ kết quả: rời RD-65 thì phải đọc lại lịch.
  bool get hasUnclear => _unclear != null;

  /// Lần xem trước mới nhất; phản hồi của lần cũ hơn bị bỏ.
  var _run = 0;

  SavedItineraryController get _saved => ref.read(savedItineraryProvider(tripId).notifier);

  @override
  OptimizeState build() {
    // Giữ lịch sống suốt RD-65, kể cả khi mở thẳng không qua RD-63.
    ref.listen(savedItineraryProvider(tripId), (_, _) {});
    return const OptimizeState();
  }

  /// Gửi xem trước với `version` đang giữ (FR-T123-2). `409` thì đọc lại và tự tính lại một lần (§6 luật 8).
  Future<OptimizeNotice?> preview() => _preview(recompute: true);

  Future<OptimizeNotice?> _preview({required bool recompute}) async {
    final run = ++_run;
    _unclear = null;
    state = const OptimizeState();
    final Itinerary held;
    try {
      held = await ref.read(savedItineraryProvider(tripId).future);
    } on Failure catch (failure) {
      if (!_isCurrent(run)) return null;
      if (isItineraryGone(failure)) return _gone(failure);
      state = OptimizeState(failure: failure);
      return null;
    }
    if (!_isCurrent(run)) return null;
    final sentAt = ref.read(itineraryClockProvider)();
    final result = await ref.read(itineraryOptimizeRepositoryProvider).preview(tripId, held.version);
    if (!_isCurrent(run)) return null;
    switch (result) {
      case Ok(:final value):
        _previewAt = sentAt;
        _timezone = held.timezone;
        state = OptimizeState(result: value);
        return null;
      case Err(:final failure) when isVersionConflict(failure):
        final reloaded = await _saved.reload();
        if (!_isCurrent(run)) return null;
        return _afterConflict(failure, reloaded, sent: held.version, recompute: recompute);
      case Err(:final failure) when isItineraryGone(failure):
        return _gone(failure);
      case Err(:final failure):
        state = OptimizeState(failure: failure);
        return null;
    }
  }

  bool _isCurrent(int run) => ref.mounted && run == _run;

  /// §6 luật 8: lịch đọc lại mới hơn lịch đã gửi thì tính lại một lần; không thì trạng thái lỗi có "Thử lại".
  Future<OptimizeNotice?> _afterConflict(
    Failure failure,
    Result<Itinerary> reloaded, {
    required int sent,
    required bool recompute,
  }) async {
    final message = OptimizeMessage(failure.displayMessage ?? L10n.itineraryChangedElsewhere);
    switch (reloaded) {
      case Ok(:final value) when recompute && value.version > sent:
        return await _preview(recompute: false) ?? message;
      case Err(failure: final reason) when isItineraryGone(reason):
        return _gone(reason);
      case Err(failure: final reason):
        state = OptimizeState(failure: reason);
      case Ok():
        state = OptimizeState(failure: failure);
    }
    return message;
  }

  Future<OptimizeNotice> _gone(Failure failure) async {
    _unclear = null;
    await _saved.reload();
    return OptimizeGone(failure.displayMessage ?? L10n.optimizeGone);
  }

  /// Bật hoặc tắt một ngày `changed` (FR-T123-4).
  void toggle(int dayIndex) {
    if (state.result == null || state.applying) return;
    // Bản nháp chưa rõ mang các ngày cũ: đổi công tắc thì lần sau dựng lại (AC-05). Nếu lần trước đã vào, lần gửi
    // mới gặp `409`, đọc lại thấy bản cũ thì coi là đã áp dụng (§6 luật 9).
    if (_unclear != null) _toggled = true;
    final off = {...state.off};
    if (!off.remove(dayIndex)) off.add(dayIndex);
    state = state.copyWith(off: off);
  }

  /// Áp dụng các ngày đang bật (FR-T123-5). `null`: đang có lần lưu khác, hoặc chưa áp dụng được; state không đổi.
  Future<OptimizeNotice?> apply() async {
    final current = state;
    final result = current.result;
    if (result == null || current.applying || !(current.comparison?.canApply ?? false)) return null;

    // Bước 1, chạy cả khi "Thử lại": qua ngày thì không gửi `PUT`, tính lại trên lịch đang giữ.
    if (dayChanged(_timezone, _previewAt!, ref.read(itineraryClockProvider)())) {
      final notice = await preview();
      if (!ref.mounted) return null;
      return notice ?? (state.result != null ? const OptimizeMessage(L10n.optimizeRecomputed) : null);
    }

    final saved = _saved;
    final earlier = _unclear;
    final resent = _toggled ? null : earlier;
    // Lịch đang giữ đã khác lịch dùng để tính (vd đọc lại sau `422`): không dựng bản nháp trên lịch mới, tính lại.
    if (resent == null && ref.read(savedItineraryProvider(tripId)).value?.version != result.baseVersion) {
      final notice = await preview();
      if (!ref.mounted) return null;
      return notice ?? const OptimizeMessage(L10n.itineraryChangedElsewhere);
    }
    final apply = resent ?? _draft(result, current.off);
    state = current.copyWith(applying: true);
    final sent = await saved.save(apply.draft);
    if (!ref.mounted) return null;
    if (sent == null) {
      state = current;
      return null;
    }
    switch (sent) {
      case Ok(:final value):
        _unclear = null;
        return _done(apply, value, undoable: true);
      case Err(:final failure) when isOutcomeUnknown(failure):
        _unclear = apply;
        _toggled = false;
        state = current;
        return OptimizeRetry(failure);
      case Err(:final failure) when isVersionConflict(failure):
        _unclear = null;
        final reloaded = await saved.reload();
        if (!ref.mounted) return null;
        // §6 luật 9: lần gửi chưa rõ trước có thể đã vào, kể cả khi bản nháp lần này đã khác vì đổi công tắc. Có bản
        // lưu khác chen sau thì không còn Hoàn tác được.
        if (earlier != null) {
          if (reloaded case Ok(:final value) when earlier.draft.isReflectedIn(value)) {
            return _done(earlier, value, undoable: value.version == earlier.draft.version + 1);
          }
        }
        return _afterConflict(failure, reloaded, sent: apply.draft.version, recompute: true);
      case Err(:final failure) when isItineraryGone(failure):
        return _gone(failure);
      case Err(:final failure):
        _unclear = null;
        state = current;
        await saved.reload();
        return OptimizeRejected(failure);
    }
  }

  _Apply _draft(ItineraryOptimization result, Set<int> off) {
    final before = ref.read(savedItineraryProvider(tripId)).requireValue;
    return _Apply(result.applyTo(before, off), ItinerarySaveDraft.restoreOf(before), result.firstAppliedDate(off)!);
  }

  OptimizeNotice _done(_Apply apply, Itinerary after, {required bool undoable}) {
    final editor = ref.read(itineraryEditorProvider(tripId).notifier);
    String? token;
    if (undoable) {
      token = editor.record(kind: UndoKind.put, before: apply.restore, after: after, activityId: null);
    } else {
      editor.clear();
    }
    state = state.copyWith(applying: false);
    return OptimizeDone(OptimizeApplied(firstAppliedDate: apply.firstAppliedDate, undoToken: token));
  }
}

/// Chạm "Hoàn tác" ở snackbar RD-65h (FR-T123-6). `409` thì đọc lại ngay, không gửi lại; mất mạng, `5xx` thì
/// `ItineraryEditor.undo` đã tự đọc lại. `null`: token hết hạn hoặc đã dùng, không gửi gì.
Future<Result<ItineraryEdit>?> undoOptimization(ProviderContainer container, String tripId, String token) async {
  final keep = container.listen(savedItineraryProvider(tripId), (_, _) {});
  try {
    final result = await container.read(itineraryEditorProvider(tripId).notifier).undo(token, serverBacked: true);
    if (result case Err(:final failure) when isVersionConflict(failure)) {
      await container.read(savedItineraryProvider(tripId).notifier).reload();
    }
    return result;
  } finally {
    keep.close();
  }
}
