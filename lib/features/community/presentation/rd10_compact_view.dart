import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/utils/format.dart';
import '../data/rd10_data.dart';
import '../data/rd10_logic.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/theme/app_spacing.dart';

class Rd10CompactView extends StatelessWidget {
  const Rd10CompactView({
    super.key,
    required this.days,
    required this.trip,
    required this.onStop,
  });

  final List<List<Rd10Stop>> days;
  final Rd10SharedTrip trip;
  final ValueChanged<Rd10Stop> onStop;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var d = 0; d < days.length; d++) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4 + 4, AppSpace.s6, AppSpace.s4 + 4, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          L10n.rd10DayHeader(d + 1),
                          style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
                        ),
                        if (Rd10Logic.weekdayOf(trip, d).isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            Rd10Logic.weekdayOf(trip, d),
                            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ],
                    ),
                  ),
                  _DayBadge(day: d + 1),
                ],
              ),
            ),
            if (days[d].isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s4, AppSpace.s4, 0),
                child: Text(
                  L10n.rd10NoActivity,
                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, 0),
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    boxShadow: AppShadows.card,
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < days[d].length; i++) ...[
                        if (i > 0)
                          Divider(height: 1, color: AppColors.surfaceVariant),
                        _Row(stop: days[d][i], onTap: () => onStop(days[d][i])),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ],
      );
}

class _Row extends StatelessWidget {
  const _Row({required this.stop, required this.onTap});

  final Rd10Stop stop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: stop.name,
        child: Material(
          color: AppOverlay.transparent,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.touchMin + 4),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.s4,
                  vertical: AppSpace.s1,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 44,
                      child: Text(
                        clock(stop.time),
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: Text(
                        stop.name,
                        style: AppTypography.bodyMd.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSpace.s2),
                    Icon(_iconOf(stop.type), size: 18, color: AppColors.textMuted),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  IconData _iconOf(int type) => switch (type) {
        0 => Icons.restaurant_outlined,
        1 => Icons.bed_outlined,
        2 => Icons.beach_access_outlined,
        3 => Icons.place_outlined,
        4 => Icons.shopping_bag_outlined,
        5 => Icons.church_outlined,
        6 => Icons.park_outlined,
        _ => Icons.attractions_outlined,
      };
}

class _DayBadge extends StatelessWidget {
  const _DayBadge({required this.day});

  final int day;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 68,
        height: 68,
        child: Transform.rotate(
          angle: -10 * 3.14159265 / 180,
          child: CustomPaint(
            painter: _BadgePainter(),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'NGÀY',
                    style: AppTypography.micro.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    day.toString().padLeft(2, '0'),
                    style: AppTypography.titleMd.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _BadgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AppColors.primary;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
        Radius.circular(size.width / 2),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.width / 2)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppColors.primary,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
