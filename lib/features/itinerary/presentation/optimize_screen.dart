import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/itinerary.dart';
import '../domain/itinerary_optimization.dart';
import '../state/itinerary_optimize_controller.dart';
import '../state/saved_itinerary_controller.dart';

/// Nút "Tối ưu" ở RD-63: tấm chọn mục tiêu rồi RD-65. `null` khi đóng mà không áp dụng (FR-T123-5 bước 5).
Future<OptimizeApplied?> openOptimize(BuildContext context, String tripId) async {
  if (!await showOptimizeGoalSheet(context) || !context.mounted) return null;
  return Navigator.of(context).push(MaterialPageRoute<OptimizeApplied>(builder: (_) => OptimizeScreen(tripId: tripId)));
}

/// Tấm "Bạn muốn lịch thế nào?" (RD-65). Staging chỉ có `less_travel_time` nên chỉ có một dòng (B-25).
Future<bool> showOptimizeGoalSheet(BuildContext context) async =>
    await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, AppSpace.s4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s2),
              child: Text(L10n.optimizeSheetTitle, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
            ),
            ListTile(
              minTileHeight: AppSize.touchMin,
              leading: Icon(Icons.swap_vert, color: AppColors.primary),
              title: const Text(L10n.optimizeReorder),
              subtitle: const Text(L10n.optimizeReorderHint),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    ) ??
    false;

/// RD-65 Tối ưu lịch trình, mục tiêu "Sắp lại điểm dừng" (TASK-123). Mở là gửi xem trước ngay.
class OptimizeScreen extends ConsumerStatefulWidget {
  const OptimizeScreen({super.key, required this.tripId});

  final String tripId;

  @override
  ConsumerState<OptimizeScreen> createState() => _OptimizeScreenState();
}

class _OptimizeScreenState extends ConsumerState<OptimizeScreen> {
  ItineraryOptimizeController get _controller => ref.read(itineraryOptimizeProvider(widget.tripId).notifier);

  /// Snackbar "Thử lại" của lần áp dụng chưa rõ. Bản nháp chưa rõ mất theo controller khi rời RD-65, nên rời màn
  /// thì đóng snackbar, và còn bản nháp chưa rõ thì đọc lại lịch để RD-63 hiện đúng máy chủ (§6 luật 9).
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _retrySnack;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _preview();
    });
  }

  Future<void> _preview() async => _handle(await _controller.preview());

  Future<void> _apply() async {
    if (!mounted) return;
    _handle(await _controller.apply());
  }

  void _leaving(bool didPop, Object? _) {
    if (!didPop) return;
    _retrySnack?.close();
    _retrySnack = null;
    if (_controller.hasUnclear) unawaited(ref.read(savedItineraryProvider(widget.tripId).notifier).reload());
  }

  Future<void> _otherGoal() async {
    if (await showOptimizeGoalSheet(context) && mounted) await _preview();
  }

  void _handle(OptimizeNotice? notice) {
    if (!mounted || notice == null) return;
    // Mọi câu mới đều thay snackbar đang hiện.
    _retrySnack = null;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    ScaffoldFeatureController<SnackBar, SnackBarClosedReason> snack(String text, {SnackBarAction? action}) =>
        (messenger..hideCurrentSnackBar()).showSnackBar(SnackBar(content: Text(text), action: action));
    switch (notice) {
      case OptimizeDone(:final applied):
        messenger.hideCurrentSnackBar();
        Navigator.of(context).pop(applied);
      case OptimizeGone(:final text):
        Navigator.of(context).pop();
        snack(text);
      case OptimizeMessage(:final text):
        snack(text);
      case OptimizeRetry(:final failure):
        final bar = _retrySnack = snack(
          failure is OfflineFailure ? l10n.stateOfflineMessage : l10n.stateErrorMessage,
          action: SnackBarAction(
            label: l10n.stateRetry,
            onPressed: () {
              _retrySnack = null;
              _apply();
            },
          ),
        );
        bar.closed.then((_) {
          if (identical(_retrySnack, bar)) _retrySnack = null;
        });
      case OptimizeRejected(:final failure):
        final field = failure is ApiFailure ? failure.fieldErrors.firstOrNull?.messageVi.trim() : null;
        snack(field != null && field.isNotEmpty ? field : failure.displayMessage ?? l10n.stateErrorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(itineraryOptimizeProvider(widget.tripId));
    final held = ref.watch(savedItineraryProvider(widget.tripId)).value;
    final result = state.result;
    final failure = state.failure;
    final Widget body;
    Widget? footer;
    if (failure != null) {
      body = StateView.failure(failure, onRetry: _preview);
    } else if (result == null) {
      body = const _Thinking();
      footer = AppButton(
        label: L10n.optimizeCancel,
        variant: AppButtonVariant.secondary,
        block: true,
        onPressed: () => Navigator.of(context).pop(),
      );
    } else if (result.outcome == OptimizationOutcome.improved) {
      final comparison = state.comparison!;
      body = _Result(
        result: result,
        comparison: comparison,
        off: state.off,
        held: held,
        onToggle: state.applying ? null : _controller.toggle,
      );
      footer = AppButton(
        label: L10n.optimizeApply,
        block: true,
        busy: state.applying,
        onPressed: comparison.canApply && !state.applying ? _apply : null,
      );
    } else {
      body = _Empty(result: result, onOtherGoal: _otherGoal);
    }
    // Đang lưu thì không rời màn: lịch có thể đã đổi mà RD-63 không được báo, không có Hoàn tác (§4).
    return PopScope(
      canPop: !state.applying,
      onPopInvokedWithResult: _leaving,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text(L10n.optimizeReorder)),
        body: body,
        bottomNavigationBar: footer == null
            ? null
            : SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s3),
                  child: footer,
                ),
              ),
      ),
    );
  }
}

/// Tên ngày như RD-63 ghi cho lịch đã lưu.
String _dayName(DateTime date) => '${date.day} ${monthName(date)}';

/// Câu lý do của ngày bỏ qua (§6 luật 5); `not_upcoming` không có câu.
String? _skipNote(OptimizedDay day) => switch (day.skipReason) {
  OptimizationSkipReason.routeDataMissing => L10n.optimizeSkipped(_dayName(day.date), L10n.optimizeReasonNoRoute),
  OptimizationSkipReason.intercityTravelDay => L10n.optimizeSkipped(_dayName(day.date), L10n.optimizeReasonIntercity),
  OptimizationSkipReason.notUpcoming || null => null,
};

class _Thinking extends StatelessWidget {
  const _Thinking();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpace.s5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppMascot(mood: MascotMood.think, motion: MascotMotion.waiting),
          const SizedBox(height: AppSpace.s4),
          Text(
            L10n.optimizeThinking,
            textAlign: TextAlign.center,
            style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(height: AppSpace.s2),
          Text(
            L10n.optimizeOnlyOnApply,
            textAlign: TextAlign.center,
            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    ),
  );
}

/// RD-65g và hai trạng thái rỗng khác (TASK-123 §4).
class _Empty extends StatelessWidget {
  const _Empty({required this.result, required this.onOtherGoal});

  final ItineraryOptimization result;
  final VoidCallback onOtherGoal;

  @override
  Widget build(BuildContext context) {
    final (title, lines) = switch (result.outcome) {
      OptimizationOutcome.insufficientData => (
        L10n.optimizeNoData,
        [
          for (final d in result.days)
            if (d.skipReason == OptimizationSkipReason.routeDataMissing) L10n.optimizeDayNoData(d.dayIndex),
        ],
      ),
      OptimizationOutcome.noDaysLeft => (L10n.optimizeNoDays, const <String>[]),
      _ => (L10n.optimizeNoBetter, [L10n.optimizeKept, for (final d in result.days) ?_skipNote(d)]),
    };
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpace.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppMascot(mood: MascotMood.oops),
            const SizedBox(height: AppSpace.s4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
            ),
            for (final line in lines) ...[
              const SizedBox(height: AppSpace.s2),
              Text(
                line,
                textAlign: TextAlign.center,
                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
              ),
            ],
            const SizedBox(height: AppSpace.s5),
            AppButton(label: L10n.optimizeOtherGoal, variant: AppButtonVariant.tonal, onPressed: onOtherGoal),
          ],
        ),
      ),
    );
  }
}

/// RD-65f: nhãn AI, khối so sánh, thẻ từng ngày `changed`, chú thích.
class _Result extends StatelessWidget {
  const _Result({
    required this.result,
    required this.comparison,
    required this.off,
    required this.held,
    required this.onToggle,
  });

  final ItineraryOptimization result;
  final TravelComparison comparison;
  final Set<int> off;
  final Itinerary? held;
  final ValueChanged<int>? onToggle;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s5),
    children: [
      Row(
        children: [
          const Icon(Icons.auto_awesome, size: 16, color: AppColors.ai),
          const SizedBox(width: AppSpace.s1),
          Text(L10n.orderAi, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
        ],
      ),
      const SizedBox(height: AppSpace.s2),
      _Comparison(comparison: comparison),
      for (final day in result.changedDays) ...[
        const SizedBox(height: AppSpace.s3),
        _DayCard(
          key: ValueKey('rd65-day-${day.dayIndex}'),
          day: day,
          on: !off.contains(day.dayIndex),
          held: held,
          onToggle: onToggle,
        ),
      ],
      const SizedBox(height: AppSpace.s4),
      for (final note in [for (final d in result.days) ?_skipNote(d), L10n.optimizeEstimate])
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.s1),
          child: Text(note, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
        ),
    ],
  );
}

/// Khối so sánh hai thanh "Hiện tại", "Sau khi đổi" (chưa có trong MASTER; dựng bằng token).
class _Comparison extends StatelessWidget {
  const _Comparison({required this.comparison});

  final TravelComparison comparison;

  @override
  Widget build(BuildContext context) {
    final saved = comparison.saved;
    final longest = comparison.current > comparison.after ? comparison.current : comparison.after;
    return Container(
      padding: const EdgeInsets.all(AppSpace.s4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(L10n.optimizeTravelTime, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpace.s1),
          Text(
            saved > 0 ? L10n.optimizeSaved(saved) : L10n.optimizeNoChange,
            style: AppTypography.headlineSm.copyWith(color: saved > 0 ? AppColors.success : AppColors.textPrimary),
          ),
          const SizedBox(height: AppSpace.s3),
          _Bar(
            label: L10n.optimizeCurrent,
            minutes: comparison.current,
            longest: longest,
            color: AppColors.textMuted,
            semantics: L10n.optimizeCurrentLabel(comparison.current),
          ),
          const SizedBox(height: AppSpace.s2),
          _Bar(
            label: L10n.optimizeAfter,
            minutes: comparison.after,
            longest: longest,
            color: AppColors.primary,
            semantics: L10n.optimizeAfterLabel(comparison.after),
          ),
          const SizedBox(height: AppSpace.s3),
          Text(L10n.optimizeTravelCost, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.label,
    required this.minutes,
    required this.longest,
    required this.color,
    required this.semantics,
  });

  final String label;
  final int minutes;
  final int longest;
  final Color color;
  final String semantics;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: semantics,
    excludeSemantics: true,
    child: Row(
      children: [
        SizedBox(
          width: 96,
          child: Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary)),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: longest == 0 ? 0 : minutes / longest,
              child: Container(
                height: AppSpace.s2,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppRadius.sm)),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpace.s2),
        Text(L10n.optimizeMinutes(minutes), style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary)),
      ],
    ),
  );
}

/// Thẻ một ngày `changed`, có công tắc; tắt thì mờ và không tính vào khối so sánh (RD-65e).
class _DayCard extends StatelessWidget {
  const _DayCard({super.key, required this.day, required this.on, required this.held, required this.onToggle});

  final OptimizedDay day;
  final bool on;
  final Itinerary? held;
  final ValueChanged<int>? onToggle;

  @override
  Widget build(BuildContext context) {
    final travel = day.travelMinutes;
    final toggle = onToggle;
    return Opacity(
      opacity: on ? 1 : 0.5,
      child: Container(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s2, AppSpace.s3),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_dayName(day.date), style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary)),
                      if (travel != null)
                        Text(
                          L10n.optimizeDayTravel(travel.before, travel.after),
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                        ),
                    ],
                  ),
                ),
                MergeSemantics(
                  child: Semantics(
                    label: L10n.optimizeToggleLabel(day.dayIndex),
                    child: Switch(value: on, onChanged: toggle == null ? null : (_) => toggle(day.dayIndex)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.s2),
            for (final a in day.activities)
              _ActivityLine(
                index: day.activities.indexOf(a) + 1,
                activity: a,
                name: held?.find(a.activityId)?.activity.place.name,
              ),
          ],
        ),
      ),
    );
  }
}

class _ActivityLine extends StatelessWidget {
  const _ActivityLine({required this.index, required this.activity, required this.name});

  final int index;
  final OptimizedActivity activity;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final moved = activity.previousStartTime != activity.startTime;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s1, right: AppSpace.s2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: AppSpace.s5,
            child: Text('$index', style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name ?? L10n.notDetermined, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                if (moved)
                  Text(
                    L10n.optimizeWasAt(clock(activity.previousStartTime)),
                    style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                  ),
              ],
            ),
          ),
          Text(clock(activity.startTime), style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}
