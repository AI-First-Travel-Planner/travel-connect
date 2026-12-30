import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/place_image.dart';
import '../../../share/domain/trip_share.dart';

/// Thẻ một chuyến của mình ở Trang cá nhân (RD-36, `.tr36`): đầu thẻ là
/// "Bạn · Chuyến đi · ai xem được", dưới là vé chuyến như danh sách chuyến.
class TripCard extends StatelessWidget {
  const TripCard({
    super.key,
    required this.trip,
    required this.level,
    required this.onOpen,
    required this.onPrivacy,
  });

  final TripSummary trip;

  /// `null` khi chưa biết: ẩn mức và nút, không đoán là Riêng tư.
  final ShareLevel? level;
  final VoidCallback onOpen;
  final VoidCallback onPrivacy;

  static (String, IconData) privacyOf(ShareLevel level) => switch (level) {
        ShareLevel.private => (L10n.mePrivate, Icons.lock_outline),
        ShareLevel.link => (L10n.meLinkOnly, Icons.link),
        ShareLevel.public => (L10n.mePublic, Icons.public),
      };

  @override
  Widget build(BuildContext context) {
    final title = trip.title ?? context.l10n.notDetermined;
    final days = trip.calendarDays;
    final see = level == null ? null : privacyOf(level!);
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, AppSpace.s2, 0, AppSpace.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            // Bằng chiều cao nút mức xem, để thẻ không nhảy khi nút ẩn hiện.
            constraints: const BoxConstraints(minHeight: 48 + AppSpace.s2),
            padding: const EdgeInsets.fromLTRB(16, 0, 4, AppSpace.s2),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(L10n.meYou, style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700)),
                      Text(
                        see == null ? L10n.meTripKind : '${L10n.meTripKind} · ${see.$1}',
                        style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                if (see != null)
                  AppIconButton(
                    icon: see.$2,
                    label: L10n.meWhoSees(title),
                    onPressed: onPrivacy,
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
            child: Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onOpen,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.s2),
                  child: Row(
                    children: [
                      PlaceImage(name: tripCover(trip), width: 84, height: 84, borderRadius: AppRadius.md),
                      const SizedBox(width: AppSpace.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title,
                              style: AppTypography.titleMd,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              _status(context),
                              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                            ),
                            if (days != null) ...[
                              const SizedBox(height: AppSpace.s1),
                              _Num(label: L10n.meTripDays, value: '$days'),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Đã lưu lịch thì khoảng ngày và đang đi, sắp đi, đã đi; chưa thì câu trạng thái như RD-11.
  String _status(BuildContext context) {
    final l = context.l10n;
    return switch (trip.scheduleStatus) {
      ScheduleStatus.saved => [
        tripDates(trip) ?? l.notDetermined,
        ?switch (trip.phase) {
          TripPhase.ongoing => L10n.meTripOngoing,
          TripPhase.upcoming => L10n.meTripUpcoming,
          TripPhase.past => L10n.meTripFinished,
          TripPhase.unknown || null => null,
        },
      ].join(' · '),
      ScheduleStatus.none => l.tripsStatusNone,
      ScheduleStatus.planning => l.tripsStatusPlanning,
      ScheduleStatus.optionsReady => l.tripsStatusOptionsReady,
      ScheduleStatus.failed => l.tripsStatusFailed,
      ScheduleStatus.mismatch => l.tripsStatusMismatch,
      ScheduleStatus.unknown || null => l.notDetermined,
    };
  }

  /// Khoá ảnh theo điểm đến đầu tiên.
  static String tripCover(TripSummary trip) => PlaceImage.keyFor(trip.destinations?.firstOrNull?.name ?? '');

  /// Khoảng ngày của chuyến, `null` khi thiếu ngày đi hoặc ngày về.
  static String? tripDates(TripSummary trip) {
    final start = DateTime.tryParse(trip.startDate ?? '');
    final end = DateTime.tryParse(trip.endDate ?? '');
    return start == null || end == null ? null : dateRange(start, end);
  }
}

class _Num extends StatelessWidget {
  const _Num({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label ', style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
        Text(value, style: AppTypography.captionSm.copyWith(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
