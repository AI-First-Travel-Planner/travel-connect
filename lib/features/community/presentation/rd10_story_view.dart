import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/place_image.dart';
import '../data/rd10_data.dart';
import '../data/rd10_logic.dart';
import '../../../core/theme/app_spacing.dart';

class Rd10StoryView extends StatelessWidget {
  const Rd10StoryView({
    super.key,
    required this.days,
    required this.trip,
    required this.onStop,
    this.bedIndex = 0,
  });

  final List<List<Rd10Stop>> days;
  final Rd10SharedTrip trip;
  final ValueChanged<Rd10Stop> onStop;
  final int bedIndex;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var d = 0; d < days.length; d++) ...[
            _dayHeader(d, days[d]),
            for (var i = 0; i < days[d].length; i++) ...[
              _Connector(fromX: i == 0 ? 170.0 : i.isOdd ? 90.0 : 238.0, toX: i.isOdd ? 238.0 : 90.0),
              _StopCard(stop: days[d][i], alignRight: i.isOdd, onTap: () => onStop(days[d][i])),
            ],
            if (d < days.length - 1)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s5, AppSpace.s4, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bed_outlined, size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: AppSpace.s2),
                    Flexible(
                      child: Text(
                        'Nghỉ đêm: ${Rd10Logic.bedName(trip, bedIndex)}',
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      );

  Widget _dayHeader(int d, List<Rd10Stop> stops) {
    final weekday = Rd10Logic.weekdayOf(trip, d);
    final range = stops.isEmpty ? '' : '${clock(stops.first.time)} – ${clock(stops.last.time)}';
    final info = [
      if (weekday.isNotEmpty) weekday,
      stops.isEmpty ? '' : _stopText(stops.length, range),
    ].where((s) => s.isNotEmpty).join('\n');
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4 + 4, AppSpace.s6, AppSpace.s4 + 4, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ngày ${d + 1}',
                  style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
                ),
                if (info.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    info,
                    style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ],
            ),
          ),
          _DayBadge(day: d + 1),
        ],
      ),
    );
  }

  String _stopText(int count, String range) => '$count điểm dừng, $range';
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
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AppColors.primary;
    final r = Rect.fromLTWH(1, 1, size.width - 2, size.height - 2);
    canvas.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(size.width / 2)), paint);
    final inner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = AppColors.primary;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(4), Radius.circular((size.width - 8) / 2)),
      inner,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Connector extends StatelessWidget {
  const _Connector({required this.fromX, required this.toX});

  final double fromX;
  final double toX;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 44,
        child: CustomPaint(
          painter: _DottedCurvePainter(fromX: fromX, toX: toX),
        ),
      );
}

class _DottedCurvePainter extends CustomPainter {
  const _DottedCurvePainter({required this.fromX, required this.toX});

  final double fromX;
  final double toX;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width == 0 ? 328.0 : size.width;
    final scale = w / 328.0;
    final path = Path()
      ..moveTo(fromX * scale, 2)
      ..cubicTo(
        fromX * scale,
        size.height * 0.7,
        toX * scale,
        size.height * 0.3,
        toX * scale,
        size.height - 2,
      );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = AppColors.primary
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    final meter = Metrics();
    path.computeMetrics().forEach((metric) {
      for (var d = 0.0; d < metric.length; d += 9.0) {
        canvas.drawPath(metric.extractPath(d, d + 0.2 + meter.extra), paint);
      }
    });
  }

  @override
  bool shouldRepaint(covariant _DottedCurvePainter old) =>
      old.fromX != fromX || old.toX != toX;
}

class Metrics {
  double get extra => 0;
}

class _StopCard extends StatelessWidget {
  const _StopCard({
    required this.stop,
    required this.alignRight,
    required this.onTap,
  });

  final Rd10Stop stop;
  final bool alignRight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
        alignment: alignRight ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 296),
          child: Semantics(
            button: true,
            label: stop.name,
            child: Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
              elevation: 0,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(AppRadius.card),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    boxShadow: AppShadows.card,
                  ),
                  padding: const EdgeInsets.fromLTRB(AppSpace.s2, AppSpace.s2, AppSpace.s5, AppSpace.s2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _StopThumb(stop: stop),
                      const SizedBox(width: AppSpace.s3),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              stop.name,
                              style: AppTypography.subtitle.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _openText(stop),
                              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  String _openText(Rd10Stop s) {
    final open = s.open;
    if (open == null) return clock(s.time);
    return '${clock(open.$1)} – ${clock(open.$2)}';
  }
}

class _StopThumb extends StatelessWidget {
  const _StopThumb({required this.stop});

  final Rd10Stop stop;

  @override
  Widget build(BuildContext context) => Container(
        width: 60,
        height: 60,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.primaryContainer,
          borderRadius: BorderRadius.circular(18),
        ),
        alignment: Alignment.center,
        child: stop.photo != null
            ? PlaceImage(name: stop.photo!, width: 60, height: 60, borderRadius: 18)
            : Icon(
                _iconOf(stop.type),
                size: 26,
                color: AppColors.primary,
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
