import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../domain/itinerary.dart';
import 'itinerary_plan_days.dart';
import 'timeline_row.dart';

/// Tấm "Di chuyển" (RD-58, TASK-030) của chặng tới [activityId] trong [day]. Chỉ xem: đọc từ lịch đã tải, không gọi API.
/// Nơi đầu ngày không có chặng nên không mở gì.
Future<void> showLegSheet(BuildContext context, {required ItineraryDay day, required String activityId}) async {
  final index = day.activities.indexWhere((a) => a.id == activityId);
  if (index < 1) return;
  final leg = legTo(day, activityId);
  final from =
      day.activities.where((a) => a.id == leg?.fromActivityId).firstOrNull ?? day.activities[index - 1];
  return showAppSheet<void>(
    context: context,
    child: _LegSheet(from: from, to: day.activities[index], leg: leg),
  );
}

class _LegSheet extends StatelessWidget {
  const _LegSheet({required this.from, required this.to, required this.leg});

  final ItineraryActivity from;
  final ItineraryActivity to;

  /// `null` khi máy chủ không trả chặng cho cặp nơi: mọi ô ghi "chưa xác định".
  final ItineraryLeg? leg;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final minutes = leg?.durationMinutes;
    final meters = leg?.distanceMeters;
    final cost = leg?.costVnd;
    final arrival = minutes == null ? null : from.endTime + minutes;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s1, AppSpace.s1),
          child: Row(
            children: [
              Expanded(child: Semantics(header: true, child: Text(l10n.legTitle, style: AppTypography.titleSm))),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                tooltip: l10n.placeSheetClose,
                icon: const Icon(AppIcons.close),
              ),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Milestone(name: from.place.name, when: l10n.legDoneAt(clock(from.endTime)), isStart: true),
                _Milestone(name: to.place.name, when: l10n.legStartsAt(clock(to.startTime)), isStart: false),
                if (arrival != null && arrival > to.startTime)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.s3),
                    child: AppBanner(
                      tone: AppBannerTone.warning,
                      // Qua nửa đêm thì hiện theo giờ trong ngày (§6 luật 4).
                      text: l10n.legLate(clock(arrival % (24 * 60)), long(arrival - to.startTime)),
                    ),
                  ),
                Container(
                  margin: const EdgeInsets.only(top: AppSpace.s4),
                  padding: const EdgeInsets.all(AppSpace.s4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Fact(
                        label: l10n.legDuration,
                        value: switch (minutes) {
                          null => l10n.notDetermined,
                          0 => l10n.legZeroMinutes,
                          _ => long(minutes),
                        },
                      ),
                      const SizedBox(width: AppSpace.s2),
                      _Fact(label: l10n.legDistance, value: meters == null ? l10n.notDetermined : km(meters)),
                      const SizedBox(width: AppSpace.s2),
                      _Fact(
                        label: l10n.legCost,
                        value: switch (cost) {
                          null => l10n.notDetermined,
                          0 => l10n.legFree,
                          _ => money(cost),
                        },
                      ),
                    ],
                  ),
                ),
                if (minutes != null && leg!.isEstimate)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.s2),
                    child: Text(l10n.legEstimated, style: _muted),
                  ),
                const SizedBox(height: AppSpace.s4),
                _Mode(stopTravel(leg?.transportMode)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

TextStyle get _muted => AppTypography.bodySm.copyWith(color: AppColors.textSecondary);
TextStyle get _strong => AppTypography.body.copyWith(fontWeight: FontWeight.w700);

/// Một đầu của chặng: chấm tròn, tên nơi, giờ. Nơi đi có nét chấm nối xuống nơi đến.
class _Milestone extends StatelessWidget {
  const _Milestone({required this.name, required this.when, required this.isStart});

  final String name;
  final String when;
  final bool isStart;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              const SizedBox(height: 6),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isStart ? null : AppColors.primary,
                  border: Border.all(color: AppColors.primary, width: 3),
                ),
              ),
              if (isStart)
                Expanded(child: CustomPaint(size: const Size(2, 0), painter: _DotsPainter(AppColors.primary))),
            ],
          ),
          const SizedBox(width: AppSpace.s3),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isStart ? AppSpace.s3 : 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(name, style: _strong), Text(when, style: _muted)],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _DotsPainter extends CustomPainter {
  const _DotsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var y = 3.0; y + 3 <= size.height; y += 6) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 3), paint);
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => old.color != color;
}

/// Một ô số; trình đọc màn hình đọc liền "nhãn, giá trị".
class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      label: '$label, $value',
      container: true,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
          Text(value, style: _strong),
        ],
      ),
    ),
  );
}

/// Phương tiện hiện tại, chỉ xem; đổi phương tiện chờ route của Backend (B-31).
class _Mode extends StatelessWidget {
  const _Mode(this.mode);

  final StopTravel? mode;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primaryContainer,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(
            mode == null ? AppIcons.path : TimelineRow.travelIcon(mode!),
            size: 22,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: AppSpace.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(L10n.transport, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
              Text(mode == null ? context.l10n.notDetermined : TimelineRow.travelLabel(mode!), style: _strong),
            ],
          ),
        ),
      ],
    ),
  );
}
