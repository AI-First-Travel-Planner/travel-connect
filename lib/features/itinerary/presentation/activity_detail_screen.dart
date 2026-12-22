import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/async_state_view.dart';
import '../domain/itinerary.dart';
import '../domain/itinerary_repository.dart';
import '../state/activity_detail_controller.dart';
import 'activity_detail_sheets.dart';

export 'activity_detail_sheets.dart' show activityWheelItemExtent;

/// Snackbar có Hoàn tác hiện 5 giây (contract §2.19, TASK-028 §11 A5).
const activityUndoDuration = Duration(seconds: 5);

/// Kết quả trả về RD-63 khi màn đóng sau một thao tác (xoá): RD-63 hiện [message] kèm Hoàn tác.
class ActivityDetailResult {
  const ActivityDetailResult({required this.message, this.undoToken});

  final String message;
  final String? undoToken;
}

/// RD-57 Chi tiết hoạt động (khung 57, 57b, 57d, 57e, 57g, 57i): xem một nơi trong lịch đã lưu, đổi giờ,
/// thời lượng, ngày, thứ tự, cố định, xoá. [city] hiện thay địa chỉ vì contract chưa có địa chỉ (§11 Q1).
class ActivityDetailScreen extends ConsumerStatefulWidget {
  const ActivityDetailScreen({super.key, required this.tripId, required this.activityId, this.city});

  final String tripId;
  final String activityId;
  final String? city;

  @override
  ConsumerState<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends ConsumerState<ActivityDetailScreen> {
  bool _closing = false;

  /// Một lần lưu đang chạy: chạm tiếp lúc này sẽ gửi version cũ và tự gây 409, nên bỏ qua.
  bool _busy = false;

  /// Snackbar "Thử lại" gắn với màn này; đóng khi rời màn để không gọi lại state đã huỷ.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _retrySnack;

  AsyncNotifierProvider<ActivityDetailController, Itinerary> get _provider =>
      activityDetailControllerProvider(widget.tripId);

  ActivityDetailController get _controller => ref.read(_provider.notifier);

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
    if (_busy) return;
    _busy = true;
    try {
      await action();
    } finally {
      _busy = false;
    }
  }

  void _snackWithUndo(String text, String? token) {
    if (token == null) {
      _snack(text);
      return;
    }
    // Màn có thể đã đóng khi người dùng bấm Hoàn tác: giữ editor để vẫn hoàn tác được.
    final editor = ref.read(itineraryEditorProvider);
    _snack(
      text,
      duration: activityUndoDuration,
      action: SnackBarAction(
        label: L10n.undo,
        onPressed: () async {
          final result = mounted ? await _controller.undo(token) : await editor.undo(widget.tripId, token);
          if (result case Err(:final failure)) _handleFailure(failure);
        },
      ),
    );
  }

  /// Lỗi khi lưu (MASTER §5, TASK-028 §7): giá trị đã trả về như cũ ở controller; ở đây chọn câu báo.
  void _handleFailure(Failure failure, {VoidCallback? retry}) {
    if (!mounted) return;
    final l10n = context.l10n;
    final retryAction = retry == null
        ? null
        : SnackBarAction(label: L10n.retry, onPressed: () => mounted ? retry() : null);
    switch (failure) {
      case ApiFailure(code: 'ITINERARY_ACTIVITY_NOT_FOUND'):
        _gone();
      case ApiFailure(code: 'ITINERARY_ACTIVITY_VERSION_CONFLICT'):
        _conflict(failure.displayMessage ?? L10n.activityConflict);
      case ApiFailure(:final fieldErrors) when fieldErrors.any((e) => e.code == 'ITINERARY_ORDER_MISMATCH'):
        _snack(failure.displayMessage ?? l10n.stateErrorMessage);
        _controller.reload();
      case ApiFailure():
        _snack(failure.displayMessage ?? l10n.stateErrorMessage);
      case OfflineFailure():
        _retrySnack = _snack(l10n.stateOfflineMessage, action: retryAction);
      case _:
        _retrySnack = _snack(l10n.stateErrorMessage, action: retryAction);
    }
  }

  /// Hoạt động đã bị xoá ở nơi khác: báo rồi đóng màn (TASK-028 §11 A3).
  void _gone() {
    if (_closing || !mounted) return;
    _closing = true;
    _snack(L10n.activityGone);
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
    if (mounted) _controller.reload();
  }

  Future<void> _patch(ActivityPatch patch, {String? message}) => _guard(() async {
        final result = await _controller.updateActivity(widget.activityId, patch);
        if (!mounted) return;
        switch (result) {
          case Ok(:final value):
            if (message != null) _snackWithUndo(message, value.undoToken);
          case Err(:final failure):
            _handleFailure(failure, retry: () => _patch(patch, message: message));
        }
      });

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
    await _guard(() async {
      final result = await _controller.delete(activity.id);
      if (!mounted || result == null) return;
      switch (result) {
        case Ok(:final value):
          _closing = true;
          Navigator.of(context).pop(ActivityDetailResult(message: L10n.activityDeleted, undoToken: value.undoToken));
        case Err(:final failure):
          _handleFailure(failure, retry: () => _delete(activity));
      }
    });
  }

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

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(_provider);
    final hit = value.value?.find(widget.activityId);
    if (value.hasValue && !value.isLoading && hit == null && !_closing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _gone());
    }
    final activity = hit?.activity;
    final day = hit?.day;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _retrySnack?.close();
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
            if (activity != null && day != null)
              ActivityOptionsButton(
                canMoveUp: day.activities.first.id != activity.id,
                canMoveDown: day.activities.last.id != activity.id,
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
          onRetry: () => ref.invalidate(_provider),
          data: (itinerary) {
            final hit = itinerary.find(widget.activityId);
            if (hit == null) return const SizedBox.shrink();
            return _Body(
              itinerary: itinerary,
              day: hit.day,
              activity: hit.activity,
              city: widget.city,
              onDay: () => _pickDay(itinerary, hit.day, hit.activity),
              onTime: () => _pickTime(hit.activity),
              onStay: () => _pickStay(hit.activity),
              onShift: (time) => _patch(
                ActivityPatch(version: hit.activity.version, startTime: time),
                message: L10n.activityStartsAt(clock(time)),
              ),
              onPin: (pinned) => _patch(ActivityPatch(version: hit.activity.version, isPinned: pinned)),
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
    required this.onDay,
    required this.onTime,
    required this.onStay,
    required this.onShift,
    required this.onPin,
  });

  final Itinerary itinerary;
  final ItineraryDay day;
  final ItineraryActivity activity;
  final String? city;
  final VoidCallback onDay;
  final VoidCallback onTime;
  final VoidCallback onStay;
  final ValueChanged<int> onShift;
  final ValueChanged<bool> onPin;

  @override
  Widget build(BuildContext context) {
    final first = day.activities.first.id == activity.id;
    final leg = day.legs.where((l) => l.toActivityId == activity.id).firstOrNull;
    final dayLabel = dayMonth(activity.date);
    final startLabel = clock(activity.startTime);
    final stayLabel = activity.durationMinutes == null ? L10n.notDetermined : long(activity.durationMinutes!);
    final warnings = _warningLines(itinerary, activity);
    final suggestion = activity.warnings
        .where((w) => w.type == WarningType.timeOverlap || w.type == WarningType.outsideOpeningHours)
        .map((w) => w.suggestedStartTime)
        .nonNulls
        .firstOrNull;

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              _InfoChip(icon: Icons.calendar_today_outlined, name: L10n.activityChipDay, value: dayLabel, caret: true, onTap: onDay),
              _InfoChip(icon: Icons.schedule, name: L10n.activityChipStart, value: startLabel, onTap: onTime),
              _InfoChip(icon: Icons.hourglass_empty, name: L10n.activityChipStay, value: stayLabel, onTap: onStay),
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
                    if (suggestion != null)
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
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          value: activity.isPinned,
          onChanged: onPin,
          title: Text(L10n.pin, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600)),
          subtitle: Text(L10n.activityPinHint, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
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

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.activity, required this.city});

  final ItineraryActivity activity;
  final String? city;

  @override
  Widget build(BuildContext context) {
    final place = activity.place;
    final periods = place.openingHours.periodsOn(activity.date);
    final rating = place.rating;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.lg)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(_kindIcon(place.type == ActivityKind.unknown ? activity.kind : place.type),
                      color: AppColors.primary, size: 28),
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
