import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/trip_expense/domain/trip_expense.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/async_state_view.dart';
import '../domain/itinerary.dart';
import '../domain/itinerary_repository.dart';
import '../domain/start_time_suggestion.dart';
import '../state/activity_detail_controller.dart';
import '../state/saved_itinerary_controller.dart';
import 'activity_detail_sheets.dart';
import 'activity_extras_sheets.dart';

export 'activity_detail_sheets.dart' show activityWheelItemExtent;

/// Snackbar [message], có [token] thì kèm Hoàn tác. Đóng mà không chạm Hoàn tác thì bỏ bản hoàn tác (TASK-120
/// FR-T120-5). [onUndone] không được gọi khi không có gì để gửi.
void showUndoSnack(
  ScaffoldMessengerState messenger,
  ItineraryEditor editor, {
  required String message,
  required String? token,
  required bool serverBacked,
  required void Function(Result<ItineraryEdit> result) onUndone,
}) {
  messenger.hideCurrentSnackBar();
  if (token == null) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
    return;
  }
  messenger
      .showSnackBar(
        SnackBar(
          content: Text(message),
          duration: activityUndoDuration,
          // Mặc định Flutter giữ snackbar có nút cho tới khi chạm; Hoàn tác phải tự tắt sau 5 giây.
          persist: false,
          action: SnackBarAction(
            label: L10n.undo,
            onPressed: () async {
              final result = await editor.undo(token, serverBacked: serverBacked);
              if (result != null) onUndone(result);
            },
          ),
        ),
      )
      .closed
      .then((reason) {
        if (reason != SnackBarClosedReason.action) editor.discard(token);
      });
}

/// Hoàn tác hoặc lưu lỗi khi RD-57 đã đóng (FR-T120-6): xung đột có "Tải lại"; lỗi khác chỉ báo vì chưa biết lần gửi đã
/// vào hay chưa, trừ khi có [retry] (chữ người dùng vừa gõ).
void showUndoFailure(
  ScaffoldMessengerState messenger,
  AppLocalizations l10n,
  Failure failure, {
  required Future<Result<Itinerary>> Function() reload,
  VoidCallback? retry,
}) {
  if (!messenger.mounted) return;
  final conflict = isVersionConflict(failure);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(switch (failure) {
          _ when conflict => failure.displayMessage ?? L10n.itineraryChangedElsewhere,
          OfflineFailure() => l10n.stateOfflineMessage,
          ApiFailure() => _apiMessage(failure) ?? l10n.stateErrorMessage,
          _ => l10n.stateErrorMessage,
        }),
        action: conflict
            ? SnackBarAction(
                label: L10n.activityReload,
                onPressed: () async {
                  if (await reload() case Err(:final failure)) {
                    showUndoFailure(messenger, l10n, failure, reload: reload);
                  }
                },
              )
            : retry != null && isOutcomeUnknown(failure)
            ? SnackBarAction(label: L10n.retry, onPressed: retry)
            : null,
      ),
    );
}

/// Gửi ghi chú, ngân sách trong [patch] khi RD-57 đã đóng rồi báo ở màn đang hiện.
Future<void> _saveAfterClose(
  ScaffoldMessengerState messenger,
  AppLocalizations l10n,
  ProviderContainer container, {
  required String tripId,
  required String activityId,
  required ActivityPatch patch,
  required String message,
  required bool resent,
}) async {
  final provider = savedItineraryProvider(tripId);
  final keep = container.listen(provider, (_, _) {});
  try {
    final result = await container.read(provider.notifier).patchWhenFree(activityId, patch, resent: resent);
    if (!messenger.mounted) return;
    switch (result) {
      case Ok():
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      case Err(:final failure):
        showUndoFailure(
          messenger,
          l10n,
          failure,
          reload: () => container.read(provider.notifier).reload(),
          retry: () => _saveAfterClose(
            messenger,
            l10n,
            container,
            tripId: tripId,
            activityId: activityId,
            patch: patch,
            message: message,
            resent: true,
          ),
        );
    }
  } finally {
    keep.close();
  }
}

/// Câu của trường sai cụ thể hơn câu ngoài; rỗng thì câu ngoài.
String? _apiMessage(ApiFailure failure) {
  final field = failure.fieldErrors.firstOrNull?.messageVi.trim() ?? '';
  return field.isNotEmpty ? field : failure.displayMessage;
}

/// Lịch đang giữ lệch máy chủ (TASK-120 §7): báo lỗi xong phải đọc lại.
const _staleCodes = {
  'ITINERARY_TIME_FORMAT_INVALID',
  'ITINERARY_DAYS_MISMATCH',
  'ITINERARY_ACTIVITY_DUPLICATED',
  'ITINERARY_PLACE_NOT_ALLOWED',
};

/// Kết quả trả về RD-63 khi màn đóng sau một thao tác (xoá): RD-63 hiện [message] kèm Hoàn tác.
class ActivityDetailResult {
  const ActivityDetailResult({required this.message, this.undoToken});

  final String message;
  final String? undoToken;
}

/// RD-57 Chi tiết hoạt động (khung 57, 57b, 57d, 57e, 57g, 57i): xem một nơi trong lịch đã lưu, đổi giờ,
/// thời lượng, ngày, thứ tự, cố định, xoá. [city] hiện thay địa chỉ vì contract chưa có địa chỉ (§11 Q1).
class ActivityDetailScreen extends ConsumerStatefulWidget {
  const ActivityDetailScreen({
    super.key,
    required this.tripId,
    required this.activityId,
    this.city,
    this.serverBacked = false,
    this.canEdit = true,
  });

  final String tripId;
  final String activityId;
  final String? city;

  /// Người xem của chuyến chỉ đọc: không menu, không đổi ngày giờ, không cố định, không ghi chú, dự phòng, ngân sách.
  final bool canEdit;

  /// Lịch đọc từ máy chủ (TASK-051): sửa qua [savedItineraryProvider], dùng chung với RD-63 (TASK-120, TASK-029).
  final bool serverBacked;

  @override
  ConsumerState<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends ConsumerState<ActivityDetailScreen> {
  bool _closing = false;

  /// Đã bấm quay lại: màn còn `mounted` tới hết hiệu ứng, nhưng hộp thoại và nút của màn không dùng được nữa.
  bool _left = false;

  /// Một lần lưu đang chạy: chạm tiếp lúc này sẽ gửi version cũ và tự gây 409, nên bỏ qua.
  Future<void>? _running;

  /// Snackbar "Thử lại" gắn với màn này; đóng khi rời màn để không gọi lại state đã huỷ.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _retrySnack;

  AsyncNotifierProvider<ActivityDetailController, Itinerary> get _provider =>
      activityDetailControllerProvider((tripId: widget.tripId, serverBacked: widget.serverBacked));

  ActivityDetailController get _controller => ref.read(_provider.notifier);

  ActivityExpenseKey get _expenseKey => (tripId: widget.tripId, activityId: widget.activityId);

  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> _snack(
    String text, {
    SnackBarAction? action,
    Duration duration = const Duration(seconds: 4),
  }) {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    return messenger.showSnackBar(SnackBar(content: Text(text), action: action, duration: duration));
  }

  /// Chạy một lần lưu; bỏ qua nếu lần trước chưa xong.
  Future<void> _guard(Future<void> Function() action) async {
    if (_running != null) return;
    final done = Completer<void>();
    _running = done.future;
    try {
      await action();
    } finally {
      _running = null;
      done.complete();
    }
  }

  void _snackWithUndo(String text, String? token) {
    // Màn có thể đã đóng khi người dùng bấm Hoàn tác: giữ sẵn mọi thứ cần để vẫn hoàn tác và báo lỗi được.
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final container = ProviderScope.containerOf(context, listen: false);
    final tripId = widget.tripId;
    showUndoSnack(
      messenger,
      ref.read(itineraryEditorProvider(tripId).notifier),
      message: text,
      token: token,
      serverBacked: widget.serverBacked,
      onUndone: (result) {
        switch (result) {
          case Ok(:final value):
            if (mounted) _controller.undone(value.itinerary);
          case Err(:final failure) when mounted && !_left:
            _handleFailure(failure);
          case Err(:final failure):
            showUndoFailure(
              messenger,
              l10n,
              failure,
              reload: () => container.read(savedItineraryProvider(tripId).notifier).reload(),
            );
        }
      },
    );
  }

  /// Lỗi khi lưu (MASTER §5, TASK-028 §7): giá trị đã trả về như cũ ở controller; ở đây chọn câu báo. Có
  /// [retryAfterClose] thì "Thử lại" còn ở màn sau khi rời màn này.
  void _handleFailure(Failure failure, {VoidCallback? retry, VoidCallback? retryAfterClose}) {
    if (!mounted || _left) return;
    final l10n = context.l10n;
    final retryAction = retry == null
        ? null
        : SnackBarAction(label: L10n.retry, onPressed: () => mounted ? retry() : retryAfterClose?.call());
    if (isVersionConflict(failure)) {
      _conflict(failure.displayMessage ?? L10n.itineraryChangedElsewhere);
      return;
    }
    if (widget.serverBacked && isItineraryGone(failure)) {
      _leave(failure.displayMessage ?? l10n.stateErrorMessage);
      return;
    }
    switch (failure) {
      // Máy chủ chưa có route sửa (TASK-051 FR-T051-5): giá trị đã trả về như cũ, không có Thử lại.
      case UnsupportedFailure():
        _snack(l10n.itineraryEditUnsupported);
      case ApiFailure(code: 'ITINERARY_ACTIVITY_NOT_FOUND'):
        _gone();
      case ApiFailure(code: 'ITINERARY_NO_BACKUP'):
        _snack(failure.displayMessage ?? l10n.stateErrorMessage);
        _controller.reload();
      case ApiFailure(:final fieldErrors) when fieldErrors.any((e) => e.code == 'ITINERARY_ACTIVITY_NOT_FOUND'):
        _gone();
      case ApiFailure(:final fieldErrors) when fieldErrors.any((e) => e.code == 'ITINERARY_ORDER_MISMATCH'):
        _snack(failure.displayMessage ?? l10n.stateErrorMessage);
        _controller.reload();
      // Ghi chú, ngân sách, dự phòng sai (§7 TASK-029): câu của trường cụ thể hơn câu ngoài; rỗng thì câu ngoài.
      case ApiFailure(:final fieldErrors):
        _snack(_apiMessage(failure) ?? l10n.stateErrorMessage);
        if (widget.serverBacked && fieldErrors.any((e) => _staleCodes.contains(e.code))) _controller.reload();
      case OfflineFailure():
        final snack = _snack(l10n.stateOfflineMessage, action: retryAction);
        _retrySnack = retryAfterClose == null ? snack : null;
      case _:
        final snack = _snack(l10n.stateErrorMessage, action: retryAction);
        _retrySnack = retryAfterClose == null ? snack : null;
    }
  }

  /// Hoạt động đã bị xoá ở nơi khác: báo rồi đóng màn (TASK-028 §11 A3).
  void _gone() => _leave(L10n.activityGone);

  void _leave(String message) {
    if (_closing || !mounted) return;
    _closing = true;
    _snack(message);
    // RD-63 dùng chung lịch này: đọc lại để không còn hiện nơi đã mất.
    if (widget.serverBacked) _controller.reload();
    Navigator.of(context).maybePop();
  }

  /// Sửa ở máy khác: báo, "Tải lại" đọc lại lịch, bỏ thao tác vừa làm, không ghi đè (MASTER §5).
  Future<void> _conflict(String message) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        content: Text(message, style: AppTypography.body),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        actions: [AppButton(label: L10n.activityReload, onPressed: () => Navigator.pop(dialogContext))],
      ),
    );
    if (!mounted) return;
    final failure = await _controller.reload();
    if (failure != null) _handleFailure(failure, retry: () => _controller.reload());
  }

  Future<void> _patch(ActivityPatch patch, {String? message}) => _guard(() async {
        final result = await _controller.updateActivity(widget.activityId, patch);
        if (!mounted || result == null) return;
        switch (result) {
          case Ok(:final value):
            if (message != null) _snackWithUndo(message, value.undoToken);
          case Err(:final failure):
            _handleFailure(failure, retry: () => _patch(patch, message: message));
        }
      });

  /// Lưu thứ người dùng vừa gõ (ghi chú, ngân sách): đang lưu việc khác thì đợi rồi gửi, không bỏ qua như các nút khác;
  /// rời màn giữa chừng thì vẫn gửi, lỗi thì báo ở màn đang hiện.
  Future<void> _saveTyped(ActivityPatch patch, {required String message}) async {
    if (!widget.serverBacked) return _patch(patch, message: message);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final container = ProviderScope.containerOf(context, listen: false);
    final tripId = widget.tripId;
    final activityId = widget.activityId;
    final saved = ref.read(savedItineraryProvider(tripId).notifier);
    final known = saved.current?.version ?? patch.version;
    Future<void> saveAfterClose({required bool resent}) => _saveAfterClose(
      messenger,
      l10n,
      container,
      tripId: tripId,
      activityId: activityId,
      patch: ActivityPatch(
        version: math.max(known, saved.writtenVersion ?? 0),
        note: patch.note,
        budgetVnd: patch.budgetVnd,
      ),
      message: message,
      resent: resent,
    );
    for (var busy = _running ?? saved.writing; busy != null; busy = _running ?? saved.writing) {
      await busy;
    }
    if (!mounted) return saveAfterClose(resent: false);
    await _guard(() async {
      final result = await _controller.updateActivity(activityId, patch);
      switch (result) {
        case Err(:final failure) when !mounted || _left:
          showUndoFailure(
            messenger,
            l10n,
            failure,
            reload: () => container.read(savedItineraryProvider(tripId).notifier).reload(),
            retry: () => saveAfterClose(resent: true),
          );
        case Err(:final failure):
          _handleFailure(
            failure,
            retry: () => _saveTyped(patch, message: message),
            retryAfterClose: () => saveAfterClose(resent: true),
          );
        case Ok(:final value) when mounted:
          _snackWithUndo(message, value.undoToken);
        case _:
      }
    });
  }

  Future<void> _move(int by) => _guard(() async {
        final result = await _controller.move(widget.activityId, by);
        if (!mounted || result == null) return;
        switch (result) {
          case Ok(:final value):
            _snackWithUndo(L10n.activityReordered, value.undoToken);
          case Err(:final failure):
            _handleFailure(failure, retry: () => _move(by));
        }
      });

  Future<void> _delete(ItineraryActivity activity) async {
    final ok = await showAppDialog(
      context: context,
      title: L10n.activityDeleteTitle(activity.place.name),
      message: L10n.activityDeleteBody,
      cancel: L10n.cancel,
      confirm: L10n.delete,
      destructive: true,
    );
    if (ok != true || !mounted) return;
    await _sendDelete(activity);
  }

  Future<void> _sendDelete(ItineraryActivity activity) => _guard(() async {
        final result = await _controller.delete(activity);
        if (!mounted || result == null) return;
        switch (result) {
          case Ok(:final value):
            _closing = true;
            Navigator.of(context).pop(ActivityDetailResult(message: L10n.activityDeleted, undoToken: value.undoToken));
          case Err(:final failure):
            _handleFailure(failure, retry: () => _sendDelete(activity));
        }
      });

  Future<void> _pickTime(ItineraryActivity activity) async {
    final picked = await showActivityTimePicker(context, initial: activity.startTime, length: activity.length);
    if (picked == null || picked == activity.startTime || !mounted) return;
    await _patch(
      ActivityPatch(version: activity.version, startTime: picked),
      message: L10n.activityStartsAt(clock(picked)),
    );
  }

  Future<void> _pickStay(ItineraryActivity activity) async {
    final picked = await showStaySheet(
      context,
      current: activity.durationMinutes,
      maxLength: 23 * 60 + 59 - activity.startTime,
    );
    if (picked == null || picked == activity.durationMinutes || !mounted) return;
    await _patch(ActivityPatch(version: activity.version, durationMinutes: picked));
  }

  Future<void> _pickDay(Itinerary itinerary, ItineraryDay current, ItineraryActivity activity) async {
    final days = [for (final d in itinerary.days) (date: d.date, dayIndex: d.dayIndex)];
    final picked = await showMoveDaySheet(context, days: days, current: itinerary.days.indexOf(current));
    if (picked == null || !mounted) return;
    final target = itinerary.days[picked];
    if (identical(target, current)) return;
    await _patch(
      ActivityPatch(version: activity.version, date: target.date),
      message: L10n.activityMovedToDay(target.dayIndex),
    );
  }

  Future<void> _addBackup() async {
    final place = await showBackupSheet(context, load: () => _controller.backupCandidates(widget.activityId));
    if (place == null || !mounted) return;
    final activity = ref.read(_provider).value?.find(widget.activityId)?.activity;
    if (activity == null) return;
    await _patch(ActivityPatch(version: activity.version, backupPlaceId: (value: place.id)));
  }

  Future<void> _swapBackup(ItineraryActivity activity) => _guard(() async {
    final name = activity.backup?.name;
    final result = await _controller.swapBackup(activity);
    if (!mounted || result == null) return;
    switch (result) {
      case Ok(:final value):
        _snackWithUndo(L10n.activityBackupSwapped(name ?? ''), value.undoToken);
      case Err(:final failure):
        // Lịch đã đọc lại và thấy nơi mới thì lần trước đã vào: gửi nữa là đổi ngược. Dự phòng đã là nơi khác thì không
        // đổi sang nơi người dùng chưa chọn.
        _handleFailure(
          failure,
          retry: () {
            final now = ref.read(_provider).value?.find(activity.id)?.activity;
            if (now?.place.id == activity.place.id && now?.backup?.id == activity.backup?.id) _swapBackup(activity);
          },
        );
    }
  });

  Future<void> _removeBackup(ItineraryActivity activity) => _patch(
    ActivityPatch(version: activity.version, backupPlaceId: (value: null)),
    message: L10n.activityDeleted,
  );

  Future<void> _editNote(ItineraryActivity activity) async {
    final note = await showNoteSheet(context, initial: activity.note);
    if (note == null || note == activity.note || !mounted) return;
    final current = ref.read(_provider).value?.find(activity.id)?.activity ?? activity;
    await _saveTyped(
      ActivityPatch(version: current.version, note: (value: note)),
      message: L10n.activityNoteSaved,
    );
  }

  Future<void> _removeNote(ItineraryActivity activity) => _patch(
    ActivityPatch(version: activity.version, note: (value: null)),
    message: L10n.activityDeleted,
  );

  Future<void> _editBudget(ItineraryActivity activity) async {
    final budget = await showBudgetSheet(context, initial: activity.budgetVnd);
    if (budget == null || budget == activity.budgetVnd || !mounted) return;
    final current = ref.read(_provider).value?.find(activity.id)?.activity ?? activity;
    await _saveTyped(
      ActivityPatch(version: current.version, budgetVnd: (value: budget)),
      message: L10n.activityBudgetSaved,
    );
  }

  /// Màn "Thêm chi tiêu" (RD-57h); lưu xong báo theo `budgetAlert` (AC-CD-54.2), không chặn khi vượt.
  Future<void> _addExpense(ItineraryActivity activity) async {
    final expenses = ref.read(activityExpensesProvider(_expenseKey).notifier);
    final added = await Navigator.of(context).push<ExpenseAdded>(
      MaterialPageRoute(
        builder: (_) => AddExpenseScreen(
          placeName: activity.place.name,
          kind: activity.kind,
          date: activity.date,
          activityId: activity.id,
          onSubmit: expenses.add,
        ),
      ),
    );
    if (added == null || !mounted) return;
    _snack(switch (added.budgetAlert) {
      BudgetAlert.reached80 when added.usedPercent != null => L10n.expenseSavedUsed(added.usedPercent!),
      // Chạm đúng 100% vẫn là `exceeded_100` (`expense.md` §2.3) nhưng chưa vượt đồng nào (Sang chốt 23/12, BUG-021).
      BudgetAlert.exceeded100 when added.remainingVnd == 0 => L10n.expenseSavedUsed(100),
      BudgetAlert.exceeded100 when added.remainingVnd != null => L10n.expenseSavedOver(money(-added.remainingVnd!)),
      _ => L10n.expenseSaved,
    });
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(_provider);
    // Chưa có kho chi tiêu (backend chưa có expense) thì không đọc khoản chi.
    final expenses = ref.watch(expenseAvailableProvider) ? ref.watch(activityExpensesProvider(_expenseKey)) : null;
    final hit = value.value?.find(widget.activityId);
    if (value.hasValue && !value.isLoading && hit == null && !_closing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _gone());
    }
    final activity = hit?.activity;
    final day = hit?.day;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) return;
        _left = true;
        _retrySnack?.close();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          leading: IconButton(
            tooltip: L10n.back,
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Text(activity?.place.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            if (activity != null && day != null && widget.canEdit)
              ActivityOptionsButton(
                canMoveUp: day.activities.first.id != activity.id,
                canMoveDown: day.activities.last.id != activity.id,
                // Máy chủ xếp theo giờ bắt đầu (CQ-IT-03, TASK-120 §11 A1).
                canReorder: !widget.serverBacked,
                onSelected: (action) => switch (action) {
                  ActivityMenuAction.moveUp => _move(-1),
                  ActivityMenuAction.moveDown => _move(1),
                  ActivityMenuAction.delete => _delete(activity),
                },
              ),
          ],
        ),
        body: AsyncStateView<Itinerary>(
          value: value,
          isEmpty: (_) => false,
          onRetry: _controller.retry,
          data: (itinerary) {
            final hit = itinerary.find(widget.activityId);
            if (hit == null) return const SizedBox.shrink();
            return _Body(
              itinerary: itinerary,
              day: hit.day,
              activity: hit.activity,
              city: widget.city,
              canEdit: widget.canEdit,
              onDay: () => _pickDay(itinerary, hit.day, hit.activity),
              onTime: () => _pickTime(hit.activity),
              onStay: () => _pickStay(hit.activity),
              onShift: (time) => _patch(
                ActivityPatch(version: hit.activity.version, startTime: time),
                message: L10n.activityStartsAt(clock(time)),
              ),
              onPin: (pinned) => _patch(ActivityPatch(version: hit.activity.version, isPinned: pinned)),
              extras: _Extras(
                activity: hit.activity,
                canEdit: widget.canEdit,
                // Máy chủ tạm tính 1 người thì chưa biết số người.
                travelers: switch (itinerary.costEstimate) {
                  final cost? when !cost.isTravelerCountAssumed => cost.travelerCountUsed,
                  _ => null,
                },
                expenses: expenses,
                onNote: () => _editNote(hit.activity),
                onRemoveNote: () => _removeNote(hit.activity),
                onExpense: () => _addExpense(hit.activity),
                onAddBackup: _addBackup,
                onSwapBackup: () => _swapBackup(hit.activity),
                onRemoveBackup: () => _removeBackup(hit.activity),
                onBudget: () => _editBudget(hit.activity),
                onRetryExpenses: () => ref.read(activityExpensesProvider(_expenseKey).notifier).reload(),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.itinerary,
    required this.day,
    required this.activity,
    required this.city,
    required this.canEdit,
    required this.onDay,
    required this.onTime,
    required this.onStay,
    required this.onShift,
    required this.onPin,
    required this.extras,
  });

  final Itinerary itinerary;
  final ItineraryDay day;
  final ItineraryActivity activity;
  final String? city;
  final bool canEdit;
  final VoidCallback onDay;
  final VoidCallback onTime;
  final VoidCallback onStay;
  final ValueChanged<int> onShift;
  final ValueChanged<bool> onPin;
  final _Extras extras;

  @override
  Widget build(BuildContext context) {
    final first = day.activities.first.id == activity.id;
    final leg = day.legs.where((l) => l.toActivityId == activity.id).firstOrNull;
    final dayLabel = dayMonth(activity.date);
    final startLabel = clock(activity.startTime);
    final stayLabel = activity.durationMinutes == null ? L10n.notDetermined : long(activity.durationMinutes!);
    final warnings = _warningLines(itinerary, activity);
    final shiftable = activity.warnings.where(
      (w) => w.type == WarningType.timeOverlap || w.type == WarningType.outsideOpeningHours,
    );
    // Máy chủ không gửi giờ gợi ý thì app tự tính (TASK-120 FR-T120-4).
    final suggestion = shiftable.isEmpty
        ? null
        : shiftable.map((w) => w.suggestedStartTime).nonNulls.firstOrNull ??
              suggestStartTime(activity, day.activities);

    // Hàng chip đứng yên dưới thanh trên: phần dưới dài (TASK-029) cuộn mà vẫn thấy ngày, giờ, thời lượng.
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              _InfoChip(
                icon: Icons.calendar_today_outlined,
                name: L10n.activityChipDay,
                value: dayLabel,
                caret: canEdit,
                onTap: canEdit ? onDay : null,
              ),
              _InfoChip(
                icon: Icons.schedule,
                name: L10n.activityChipStart,
                value: startLabel,
                onTap: canEdit ? onTime : null,
              ),
              _InfoChip(
                icon: Icons.hourglass_empty,
                name: L10n.activityChipStay,
                value: stayLabel,
                onTap: canEdit ? onStay : null,
              ),
              // Nơi đầu ngày không có chặng tới; chip chỉ hiển thị, đổi phương tiện ở RD-58.
              if (!first)
                _InfoChip(
                  icon: _transportIcon(leg?.transportMode),
                  name: L10n.activityChipTransport,
                  value: _transportLabel(leg?.transportMode),
                  caret: true,
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              _PlaceCard(activity: activity, city: city),
              if (warnings.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.warningContainer,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Semantics(
                      liveRegion: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final line in warnings)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.warning_amber_rounded, size: 18, color: AppColors.onWarningContainer),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      line,
                                      style: AppTypography.bodySm.copyWith(
                                        color: AppColors.onWarningContainer,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (suggestion != null && canEdit)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: AppButton(
                                label: L10n.activityShiftTo(clock(suggestion)),
                                variant: AppButtonVariant.tonal,
                                onPressed: () => onShift(suggestion),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              extras.actions(),
              extras.backupRow(),
              const SizedBox(height: 8),
              if (canEdit)
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  value: activity.isPinned,
                  onChanged: onPin,
                  title: Text(L10n.pin, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600)),
                  subtitle: Text(L10n.activityPinHint, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                ),
              extras.budget(),
              ...extras.noteSection(),
              ...extras.expenseSection(context),
            ],
          ),
        ),
      ],
    );
  }

  /// Câu cảnh báo theo design RD-57b. Thiếu giờ mở cửa đã có ở dòng giờ mở cửa nên không vào hộp.
  static List<String> _warningLines(Itinerary itinerary, ItineraryActivity activity) {
    final periods = activity.place.openingHours.periodsOn(activity.date);
    final lines = <String>[];
    for (final w in activity.warnings) {
      final line = switch (w.type) {
        WarningType.timeOverlap => L10n.activityOverlapWith(
            (w.relatedActivityId == null ? null : itinerary.find(w.relatedActivityId!)?.activity.place.name) ??
                L10n.notDetermined,
          ),
        WarningType.outsideOpeningHours => periods == null || periods.isEmpty
            ? L10n.activityOutsideHours
            : L10n.activityOutsideRange(clock(periods.first.open), clock(periods.last.close)),
        WarningType.openingHoursUnknown || WarningType.unknown => null,
      };
      if (line != null && !lines.contains(line)) lines.add(line);
    }
    return lines;
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.name, required this.value, this.caret = false, this.onTap});

  final IconData icon;
  final String name;
  final String value;
  final bool caret;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        label: '$name: $value',
        button: onTap != null,
        excludeSemantics: true,
        child: Material(
          color: AppColors.surface,
          shape: const StadiumBorder(),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 20, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text(value, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600)),
                    if (caret) ...[
                      const SizedBox(width: 4),
                      Icon(Icons.keyboard_arrow_down, size: 20, color: AppColors.textSecondary),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceCard extends ConsumerWidget {
  const _PlaceCard({required this.activity, required this.city});

  final ItineraryActivity activity;
  final String? city;

  /// Chạm thẻ mở RD-06 chỉ với nơi có trong kho địa điểm; tour mở RD-19, chưa dựng
  /// (journal 2026-12-27-rd57-cham-the-mo-rd06, AC-1 → AC-3).
  bool get _opensPlace => activity.place.origin == PlaceOrigin.catalog && activity.kind != ActivityKind.tour;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final place = activity.place;
    final periods = place.openingHours.periodsOn(activity.date);
    final rating = place.rating;
    final opens = _opensPlace;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Semantics(
        button: opens,
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: opens
                ? () => ref.read(communityNavigatorProvider).openPlace(context, placeId: place.id, name: place.name)
                : null,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PlaceThumb(
                        photoUrl: place.coverPhotoUrl,
                        kind: place.type == ActivityKind.unknown ? activity.kind : place.type,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(place.name, style: AppTypography.titleMd),
                            if (city != null && city!.isNotEmpty)
                              Text(city!, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                            const SizedBox(height: 4),
                            if (rating == null)
                              Text(L10n.activityRatingUnknown, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary))
                            else
                              Row(
                                children: [
                                  Icon(Icons.star_rounded, size: 18, color: AppColors.warning),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      place.ratingCount == null
                                          ? rating.toStringAsFixed(1)
                                          : '${rating.toStringAsFixed(1)} (${_thousands(place.ratingCount!)})',
                                      style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.schedule, size: 20, color: AppColors.textSecondary),
                      const SizedBox(width: 8),
                      if (periods == null)
                        Expanded(
                          child: Text(L10n.activityOpeningUnknown, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                        )
                      else ...[
                        Expanded(
                          child: Text(
                            L10n.activityOpeningOn(weekdayShort(activity.date)),
                            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            periods.isEmpty
                                ? L10n.activityClosed
                                : periods.map((p) => '${clock(p.open)}–${clock(p.close)}').join(', '),
                            textAlign: TextAlign.end,
                            style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _thousands(int value) {
  final digits = value.toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write('.');
    out.write(digits[i]);
  }
  return out.toString();
}

/// Ảnh bìa của nơi; chưa có ảnh, đang tải hoặc tải lỗi thì là ô biểu tượng theo loại.
class _PlaceThumb extends StatelessWidget {
  const _PlaceThumb({required this.photoUrl, required this.kind});

  final Uri? photoUrl;
  final ActivityKind kind;

  static const _size = 64.0;

  @override
  Widget build(BuildContext context) {
    final tile = _KindTile(kind: kind);
    final url = photoUrl;
    if (url == null) return tile;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Image.network(
        url.toString(),
        width: _size,
        height: _size,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        frameBuilder: (_, child, frame, _) => frame == null ? tile : child,
        // Bắt buộc có: thiếu thì lỗi tải ảnh, có chứa URL ký, rơi vào nhật ký gỡ lỗi (TASK-142 §6.4).
        errorBuilder: (_, _, _) => tile,
      ),
    );
  }
}

class _KindTile extends StatelessWidget {
  const _KindTile({required this.kind});

  final ActivityKind kind;

  @override
  Widget build(BuildContext context) => Container(
        width: _PlaceThumb._size,
        height: _PlaceThumb._size,
        decoration: BoxDecoration(
          color: AppColors.primaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Icon(_kindIcon(kind), color: AppColors.primary, size: 28),
      );
}

IconData _kindIcon(ActivityKind kind) => switch (kind) {
      ActivityKind.attraction => Icons.account_balance_outlined,
      ActivityKind.dining => Icons.restaurant,
      ActivityKind.lodging => Icons.bed_outlined,
      ActivityKind.tour => Icons.tour_outlined,
      ActivityKind.unknown => Icons.place_outlined,
    };

IconData _transportIcon(TransportMode? mode) => switch (mode) {
      TransportMode.walking => Icons.directions_walk,
      TransportMode.motorbike => Icons.two_wheeler,
      TransportMode.coach => Icons.directions_bus,
      TransportMode.train => Icons.train,
      TransportMode.ferry => Icons.directions_boat,
      TransportMode.plane => Icons.flight,
      TransportMode.taxiRideHailing => Icons.local_taxi,
      TransportMode.privateCar || TransportMode.unknown || null => Icons.directions_car,
    };

String _transportLabel(TransportMode? mode) => switch (mode) {
      null => L10n.activityPickTransport,
      TransportMode.walking => L10n.transportWalking,
      TransportMode.motorbike => L10n.transportMotorbike,
      TransportMode.privateCar => L10n.transportCar,
      TransportMode.coach => L10n.transportCoach,
      TransportMode.train => L10n.transportTrain,
      TransportMode.ferry => L10n.transportFerry,
      TransportMode.plane => L10n.transportPlane,
      TransportMode.taxiRideHailing => L10n.transportTaxi,
      TransportMode.unknown => L10n.notDetermined,
    };

/// Phần của TASK-029 trên RD-57c: hàng nút, dự phòng, ngân sách, ghi chú, chi tiêu.
class _Extras {
  const _Extras({
    required this.activity,
    required this.canEdit,
    required this.travelers,
    required this.expenses,
    required this.onNote,
    required this.onRemoveNote,
    required this.onExpense,
    required this.onAddBackup,
    required this.onSwapBackup,
    required this.onRemoveBackup,
    required this.onBudget,
    required this.onRetryExpenses,
  });

  final ItineraryActivity activity;

  final bool canEdit;

  /// Số người máy chủ dùng để tính chi phí; `null` là chưa biết.
  final int? travelers;

  /// `null`: chưa có kho chi tiêu, ẩn nút ghi chi và ghi "Đã chi chưa xác định".
  final AsyncValue<List<TripExpense>>? expenses;
  final VoidCallback onNote;
  final VoidCallback onRemoveNote;
  final VoidCallback onExpense;
  final VoidCallback onAddBackup;
  final VoidCallback onSwapBackup;
  final VoidCallback onRemoveBackup;
  final VoidCallback onBudget;
  final VoidCallback onRetryExpenses;

  static const _pad = EdgeInsets.symmetric(horizontal: 16);

  Widget actions() => Padding(
    padding: _pad,
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (canEdit)
          AppButton(label: L10n.activityNote, icon: Icons.edit_note, variant: AppButtonVariant.tonal, onPressed: onNote),
        if (expenses != null)
          AppButton(
            label: L10n.activityExpense,
            icon: Icons.receipt_long_outlined,
            variant: AppButtonVariant.tonal,
            onPressed: onExpense,
          ),
      ],
    ),
  );

  /// Một dự phòng mỗi hoạt động (contract §3.3): có thì một dòng, chưa có thì chip "Thêm dự phòng".
  Widget backupRow() {
    final backup = activity.backup;
    if (backup == null && !canEdit) return const SizedBox.shrink();
    if (backup == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Align(
          alignment: Alignment.centerLeft,
          child: AppChip(label: L10n.activityBackupAdd, icon: Icons.add, selected: false, onPressed: onAddBackup),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 0),
      child: Row(
        children: [
          Icon(Icons.swap_horiz, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(L10n.activityBackup, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                Text(backup.name, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          if (canEdit) ...[
            AppButton(label: L10n.activityBackupSwap, variant: AppButtonVariant.text, onPressed: onSwapBackup),
            IconButton(
              tooltip: L10n.activityBackupRemove(backup.name),
              icon: const Icon(Icons.close),
              onPressed: onRemoveBackup,
            ),
          ],
        ],
      ),
    );
  }

  /// "Dự kiến" là tiền cả nhóm, cùng đơn vị với "Đã chi"; không ghi 0 cho thứ chưa biết.
  Widget budget() {
    final planned = activity.plannedVnd(travelers);
    final expenses = this.expenses;
    final spent = expenses != null && expenses.hasValue && !expenses.hasError
        ? expenses.requireValue.fold<int>(0, (sum, e) => sum + e.amountVnd)
        : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.lg)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    planned == null ? L10n.activityPlannedUnknown : L10n.activityPlanned(money(planned)),
                    style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    spent == null ? L10n.activitySpentUnknown : L10n.activitySpent(money(spent)),
                    style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            if (canEdit)
              AppButton(
                label: activity.budgetVnd == null ? L10n.activityBudgetSet : L10n.activityBudgetEdit,
                variant: AppButtonVariant.text,
                onPressed: onBudget,
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> noteSection() {
    final note = activity.note;
    // Người xem không thêm được ghi chú nên mục trống không có gì để đọc.
    if (!canEdit && (note == null || note.isEmpty)) return const [];
    return [
      AppSection(title: L10n.activityNote),
      if (note == null || note.isEmpty)
        Padding(
          padding: _pad,
          child: Text(L10n.activityNoteEmpty, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
        )
      else
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 4, 0),
          child: Row(
            children: [
              Expanded(child: Text(note, style: AppTypography.body)),
              if (canEdit)
                IconButton(tooltip: L10n.delete, icon: const Icon(Icons.delete_outline), onPressed: onRemoveNote),
            ],
          ),
        ),
    ];
  }

  /// Bốn trạng thái của riêng mục "Chi tiêu"; lỗi ở đây không chặn phần còn lại của màn (FR-T029-6).
  List<Widget> expenseSection(BuildContext context) {
    final l10n = context.l10n;
    final expenses = this.expenses;
    if (expenses == null) {
      final unknown = Text(L10n.activitySpentUnknown, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary));
      return [AppSection(title: L10n.activityExpense), Padding(padding: _pad, child: unknown)];
    }
    Widget body;
    // Đang đọc lại sau lỗi cũng hiện khung xương, không giữ banner lỗi cũ.
    final loading = expenses.isLoading ? expenses.hasError || !expenses.hasValue : !expenses.hasValue && !expenses.hasError;
    if (loading) {
      body = Container(
        key: const Key('activity-expenses-loading'),
        height: 48,
        decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(AppRadius.md)),
      );
    } else if (expenses.hasError) {
      final offline = expenses.error is OfflineFailure;
      body = AppBanner(
        text: offline ? l10n.stateOfflineMessage : l10n.stateErrorMessage,
        tone: offline ? AppBannerTone.warning : AppBannerTone.error,
        action: TextButton(
          onPressed: onRetryExpenses,
          style: offline ? null : TextButton.styleFrom(foregroundColor: AppColors.onPrimary),
          child: Text(L10n.retry),
        ),
      );
    } else if (expenses.requireValue.isEmpty) {
      body = Text(L10n.activityExpenseEmpty, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary));
    } else {
      body = Column(
        children: [
          for (final e in expenses.requireValue)
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Row(
                children: [
                  Icon(expenseCategoryIcon(e.category), size: 20, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(e.description, style: AppTypography.body),
                        Text(dayMonth(e.date), style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(money(e.amountVnd), style: AppTypography.body.copyWith(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
        ],
      );
    }
    return [AppSection(title: L10n.activityExpense), Padding(padding: _pad, child: body)];
  }
}
