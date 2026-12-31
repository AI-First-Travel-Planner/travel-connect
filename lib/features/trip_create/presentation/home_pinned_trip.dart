import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/format/date_time_format.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/widgets/place_image.dart';

/// Đã có lịch đã lưu. Nguồn không báo [TripSummary.hasItinerary] thì suy từ trạng thái lịch.
bool tripHasItinerary(TripSummary trip) =>
    trip.hasItinerary ??
    (trip.scheduleStatus == ScheduleStatus.saved || trip.scheduleStatus == ScheduleStatus.mismatch);

/// Chuyến ghim ở đầu mục "Chuyến của bạn" (RD-01): đã có lịch trình, chưa qua hết ngày về, ngày đi sớm nhất.
/// So theo ngày của chuyến, không theo `phase`: `phase` tính lúc tải nên cũ đi khi app mở qua nửa đêm.
TripSummary? pickPinnedTrip(Iterable<TripSummary> trips, DateTime today) {
  final day = _dayOf(today);
  TripSummary? pinned;
  DateTime? pinnedStart;
  for (final trip in trips) {
    if (trip.isPending || !tripHasItinerary(trip)) continue;
    final dates = _datesOf(trip);
    if (dates == null || day.isAfter(dates.end)) continue;
    if (pinnedStart == null || dates.start.isBefore(pinnedStart)) {
      pinned = trip;
      pinnedStart = dates.start;
    }
  }
  return pinned;
}

/// Ngày lịch thuần, dựng theo UTC để phép trừ ngày không lệch theo múi giờ máy.
DateTime _dayOf(DateTime d) => DateTime.utc(d.year, d.month, d.day);

({DateTime start, DateTime end})? _datesOf(TripSummary trip) {
  final start = DateTime.tryParse(trip.startDate ?? '');
  final end = DateTime.tryParse(trip.endDate ?? '');
  if (start == null || end == null || end.isBefore(start)) return null;
  return (start: _dayOf(start), end: _dayOf(end));
}

/// `03/01 – 05/01/2027`; khác năm thì ghi năm ở cả hai đầu.
String _range(({DateTime start, DateTime end}) dates) {
  String full(DateTime d) => formatCalendarDate(d.toIso8601String().substring(0, 10));
  final from = full(dates.start), to = full(dates.end);
  return '${dates.start.year == dates.end.year ? from.substring(0, 5) : from} – $to';
}

String _countdown(AppLocalizations l, ({DateTime start, DateTime end}) dates, DateTime today) {
  final left = dates.start.difference(_dayOf(today)).inDays;
  if (left > 1) return l.homePinnedDaysLeft(left);
  if (left == 1) return l.homePinnedTomorrow;
  return l.homePinnedOngoing(1 - left, dates.end.difference(dates.start).inDays + 1);
}

/// Thẻ ảnh lớn của chuyến do [pickPinnedTrip] chọn.
class PinnedTripCard extends StatelessWidget {
  const PinnedTripCard({super.key, required this.trip, required this.today, required this.onTap, this.status});

  final TripSummary trip;
  final DateTime today;
  final VoidCallback onTap;

  /// Trạng thái lịch cần nhắc, vd "Lịch trình chưa khớp"; `null` khi lịch đã lưu bình thường.
  final String? status;

  static const double _minHeight = 176;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final dates = _datesOf(trip);
    final title = trip.title ?? l.notDetermined;
    final days = trip.calendarDays;
    final white = AppOverlay.photoWhite;
    final small = AppTypography.bodySm.copyWith(color: white);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, AppSpace.s2),
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: Material(
            color: AppColors.surface,
            clipBehavior: Clip.antiAlias,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: PlaceImage(name: PlaceImage.keyFor(trip.destinations?.firstOrNull?.name ?? '')),
                  ),
                ),
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: AppOverlay.scrim,
                        stops: [0, 0.5, 1],
                      ),
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: _minHeight),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (dates != null) _Tag(_countdown(l, dates, today)),
                        const SizedBox(height: AppSpace.s5),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    days == null ? title : '$title, ${L10n.planningDays(days)}',
                                    style: AppTypography.titleLg.copyWith(color: white, fontWeight: FontWeight.w700),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (dates != null) Text(_range(dates), style: small),
                                  if (status != null)
                                    Row(
                                      children: [
                                        Icon(Icons.info_outline, size: 16, color: white),
                                        const SizedBox(width: AppSpace.s1),
                                        Expanded(child: Text(status!, style: small)),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right, color: white),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // Nằm trên ảnh để thấy gợn khi chạm.
                Positioned.fill(
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(onTap: onTap),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Nhãn đếm ngày trên ảnh: nền trắng, chữ xanh ở cả hai giao diện vì ảnh không đổi theo giao diện.
class _Tag extends StatelessWidget {
  const _Tag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final ink = AppColorPalette.light.onPrimaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: AppSpace.s1),
      decoration: BoxDecoration(
        color: AppOverlay.photoWhite,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.calendar_today_outlined, size: 16, color: ink),
          const SizedBox(width: 6),
          Flexible(child: Text(text, style: AppTypography.label.copyWith(color: ink))),
        ],
      ),
    );
  }
}
