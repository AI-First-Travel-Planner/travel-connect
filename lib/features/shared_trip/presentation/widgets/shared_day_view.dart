import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/format/date_time_format.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/shared/community/domain/community_models.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';
import '../../../../core/theme/app_spacing.dart';

IconData stopTypeIcon(StopType type) => switch (type) {
      StopType.dining => AppIcons.forkKnife,
      StopType.lodging => AppIcons.bed,
      StopType.beach => AppIcons.umbrella,
      StopType.attraction => AppIcons.bank,
      StopType.shopping => AppIcons.shoppingBag,
      StopType.spiritual => AppIcons.church,
      StopType.nature => AppIcons.tree,
      StopType.entertainment => AppIcons.maskHappy,
      StopType.other => AppIcons.mapTrifold,
    };

/// Một ngày của chuyến: kiểu câu chuyện (so le, đường chấm) hoặc bảng giờ.
class SharedDayView extends StatelessWidget {
  const SharedDayView({super.key, required this.day, required this.isLast, required this.brief, required this.onPlace});

  final SharedDay day;
  final bool isLast;
  final bool brief;
  final ValueChanged<SharedActivity> onPlace;

  @override
  Widget build(BuildContext context) {
    final lodging = day.lodgingName;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s6, AppSpace.s4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(context),
          if (day.activities.isNotEmpty) brief ? _table() : _story(),
          if (!isLast && lodging != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(AppIcons.bed, size: 18, color: AppColors.textSecondary),
                  const SizedBox(width: AppSpace.s2),
                  Flexible(
                    child: Text(
                      context.l10n.sharedTripLodging(lodging),
                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final l10n = context.l10n;
    final date = day.date;
    final stops = day.activities;
    final lines = [
      // Ngày đi bị giấu thì máy chủ trả `null`, chỉ còn số thứ tự ngày.
      if (date != null)
        l10n.sharedTripDayDate(
          l10n.sharedTripWeekday('${DateTime.parse(date).weekday}'),
          formatCalendarDate(date).substring(0, 5),
        ),
      stops.isEmpty
          ? l10n.sharedTripDayEmpty
          : l10n.sharedTripDaySummary(
              stops.length, formatLocalTime(stops.first.startTime), formatLocalTime(stops.last.startTime)),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s1),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(l10n.sharedTripDayTitle(day.dayIndex),
                      style: AppTypography.headlineXs.copyWith(color: AppColors.textPrimary)),
                ),
                Text(lines.join('\n'), style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.s3),
          _Stamp(day: day.dayIndex),
        ],
      ),
    );
  }

  Widget _story() => Column(
        children: [
          for (final (i, stop) in day.activities.indexed) ...[
            // Toạ độ ngang theo khung 328 của bản vẽ.
            _DotPath(from: i == 0 ? 170 : (i.isOdd ? 90 : 238), to: i.isOdd ? 238 : 90),
            Align(
              alignment: i.isOdd ? Alignment.centerRight : Alignment.centerLeft,
              child: _StoryStop(
                key: ValueKey('sharedStop-${day.dayIndex}-$i'),
                stop: stop,
                onTap: () => onPlace(stop),
              ),
            ),
          ],
        ],
      );

  Widget _table() => Padding(
        padding: const EdgeInsets.only(top: AppSpace.s3),
        child: DecoratedBox(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.lg), boxShadow: AppShadows.card),
          child: Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (i, stop) in day.activities.indexed) ...[
                  if (i > 0) Divider(height: 1, color: AppColors.surfaceVariant),
                  _TableStop(
                    key: ValueKey('sharedStop-${day.dayIndex}-$i'),
                    stop: stop,
                    onTap: () => onPlace(stop),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
}

/// Con dấu "NGÀY 01", chỉ để trang trí.
class _Stamp extends StatelessWidget {
  const _Stamp({required this.day});

  final int day;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.primary;
    return ExcludeSemantics(
      child: Transform.rotate(
        angle: -10 * math.pi / 180,
        child: Container(
          width: 68,
          height: 68,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color, width: 2)),
          child: DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color)),
            // Con dấu cỡ cố định nên chữ không phóng theo hệ thống.
            child: MediaQuery.withNoTextScaling(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(context.l10n.sharedTripStamp,
                      style: AppTypography.micro.copyWith(color: color, fontWeight: FontWeight.w700)),
                  Text('$day'.padLeft(2, '0'), style: AppTypography.titleLg.copyWith(color: color, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DotPath extends StatelessWidget {
  const _DotPath({required this.from, required this.to});

  final double from;
  final double to;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(size: const Size(double.infinity, 44), painter: _DotPainter(from, to, AppColors.primary)),
      );
}

class _DotPainter extends CustomPainter {
  const _DotPainter(this.from, this.to, this.color);

  final double from;
  final double to;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final a = from * size.width / 328;
    final b = to * size.width / 328;
    final h = size.height;
    final path = Path()
      ..moveTo(a, 2)
      ..cubicTo(a, h * .7, b, h * .3, b, h - 2);
    final paint = Paint()..color = color;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 8) {
        canvas.drawCircle(metric.getTangentForOffset(d)!.position, 1.25, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotPainter old) => old.from != from || old.to != to || old.color != color;
}

class _StoryStop extends StatelessWidget {
  const _StoryStop({super.key, required this.stop, required this.onTap});

  final SharedActivity stop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final photo = stop.photo;
    final kindFrame = ColoredBox(
      color: AppColors.primaryContainer,
      child: Center(child: Icon(stopTypeIcon(stop.type), size: 26, color: AppColors.primary)),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 296, minHeight: 76),
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.lg), boxShadow: AppShadows.card),
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s2, AppSpace.s2, AppSpace.s5, AppSpace.s2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: SizedBox(
                      width: 60,
                      height: 60,
                      // Tác giả, giấy phép của ảnh hiện ở RD-06, mở khi chạm nơi này (`place-api.md` §3.7).
                      child: photo == null
                          ? kindFrame
                          : ExcludeSemantics(child: CommunityImage(photo: photo, placeholder: kindFrame)),
                    ),
                  ),
                  const SizedBox(width: AppSpace.s3),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(stop.name,
                            style: AppTypography.bodyLg
                                .copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700, height: 1.35)),
                        Text(formatLocalTime(stop.startTime),
                            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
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

class _TableStop extends StatelessWidget {
  const _TableStop({super.key, required this.stop, required this.onTap});

  final SharedActivity stop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: 6),
            child: Row(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 44),
                  child: Text(formatLocalTime(stop.startTime),
                      style: AppTypography.label.copyWith(color: AppColors.textSecondary)),
                ),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Text(stop.name,
                      style: AppTypography.body.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: AppSpace.s3),
                Icon(stopTypeIcon(stop.type), size: 18, color: AppColors.textMuted),
              ],
            ),
          ),
        ),
      );
}
