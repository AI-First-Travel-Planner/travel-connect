import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/shared/community/domain/community_models.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';

const double _coverWidth = 104;
const double _coverHeight = 108;
const double _notchRadius = 9;

/// Khoảng từ mép phải tới đường xé vé: ảnh, lề phải và nửa khe giữa chữ với ảnh.
const double _tearInset = _coverWidth + AppSpace.s4 + AppSpace.s3;

/// Chuyến được chia sẻ trên trang một người: người đăng và vé ba số Ngày, Điểm dừng, Người.
class SharedTripTile extends StatelessWidget {
  const SharedTripTile({super.key, required this.trip, required this.onOpen});

  final SharedTripSummary trip;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = trip.publishedAt.toLocal();
    final date = '${'${at.day}'.padLeft(2, '0')}/${'${at.month}'.padLeft(2, '0')}/${at.year}';
    // Chuyến không có ảnh thì là thẻ liền, không kẻ đường xé vé.
    final cover = trip.photos.firstOrNull;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s2),
            child: Row(
              children: [
                CommunityAvatar(name: trip.author.displayName, photo: trip.author.avatar),
                const SizedBox(width: AppSpace.s2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trip.author.displayName, style: AppTypography.titleMd),
                      Text(
                        l10n.personSharedKind(date),
                        style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
            child: Material(
              color: AppColors.surface,
              elevation: AppElevation.card,
              shadowColor: AppColors.textPrimary.withValues(alpha: 0.4),
              shape: _TicketShape(notched: cover != null),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onOpen,
                child: CustomPaint(
                  painter: cover == null ? null : _TearLinePainter(AppColors.border.withValues(alpha: 0.4)),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpace.s4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(trip.title, style: AppTypography.titleSm),
                              const SizedBox(height: AppSpace.s2),
                              Wrap(
                                spacing: AppSpace.s4,
                                runSpacing: AppSpace.s1,
                                children: [
                                  _Number(label: l10n.personTripDays, value: trip.dayCount),
                                  _Number(label: l10n.personTripStops, value: trip.activityCount),
                                  if (trip.travelerCount != null)
                                    _Number(label: l10n.personTripPeople, value: trip.travelerCount!),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (cover != null) ...[
                          const SizedBox(width: AppSpace.s5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            child: SizedBox(width: _coverWidth, height: _coverHeight, child: CommunityImage(photo: cover)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Number extends StatelessWidget {
  const _Number({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
          Text('$value', style: AppTypography.money),
        ],
      );
}

/// Thẻ bo góc, khoét hai nửa tròn ở đầu và cuối đường xé.
class _TicketShape extends ShapeBorder {
  const _TicketShape({required this.notched});

  final bool notched;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final card = Path()..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(AppRadius.lg)));
    if (!notched) return card;
    final x = rect.right - _tearInset;
    final notches = Path()
      ..addOval(Rect.fromCircle(center: Offset(x, rect.top), radius: _notchRadius))
      ..addOval(Rect.fromCircle(center: Offset(x, rect.bottom), radius: _notchRadius));
    return Path.combine(PathOperation.difference, card, notches);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => getOuterPath(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;
}

class _TearLinePainter extends CustomPainter {
  const _TearLinePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    final x = size.width - _tearInset;
    for (var y = AppSpace.s4; y < size.height - AppSpace.s4; y += 10) {
      canvas.drawLine(Offset(x, y), Offset(x, y + 6), paint);
    }
  }

  @override
  bool shouldRepaint(_TearLinePainter old) => old.color != color;
}
