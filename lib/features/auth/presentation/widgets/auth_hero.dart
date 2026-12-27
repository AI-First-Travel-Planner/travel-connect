import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/widgets/app_mascot.dart';

class AuthHero extends StatelessWidget {
  const AuthHero({super.key, required this.title, this.subtitle, this.mood = MascotMood.hi});

  final String title;
  final String? subtitle;
  final MascotMood mood;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppRadius.lg)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.surfaceVariant, AppColors.surfaceVariant, AppColors.warningContainer],
            stops: [0, 0.6, 1],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _DottedWayPainter(AppColors.border))),
            Padding(
              padding: EdgeInsets.fromLTRB(24, top + 80, 16, 18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: AppTypography.headline.copyWith(
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (subtitle != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              subtitle!,
                              style: AppTypography.bodyMd.copyWith(height: 22 / 15, color: AppColors.textSecondary),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  AppMascot(size: 64, mood: mood),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DottedWayPainter extends CustomPainter {
  _DottedWayPainter(this.color);

  /// Màu đọc lúc dựng widget, để đổi sáng/tối thì vẽ lại (BUG-030).
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(-10, size.height * 0.13)
      ..cubicTo(size.width * 0.2, -size.height * 0.02, size.width * 0.39, size.height * 0.29, size.width * 0.58, size.height * 0.18)
      ..cubicTo(size.width * 0.83, 0, size.width * 0.83, -size.height * 0.02, size.width * 1.03, size.height * 0.06);

    final paint = Paint()
      ..color = color.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, math.min(distance + 1, metric.length)), paint);
        distance += 12;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DottedWayPainter oldDelegate) => oldDelegate.color != color;
}
