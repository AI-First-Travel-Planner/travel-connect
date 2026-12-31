import 'package:flutter/material.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../l10n/l10n_context.dart';
import '../../../l10n/strings.dart';
import '../../../widgets/place_image.dart';
import '../../../widgets/ticket.dart';
import '../domain/trip_manage.dart';

/// Vé một chuyến của mình (RD-11, RD-36 xem khung).
class TripTicket extends StatelessWidget {
  const TripTicket({super.key, required this.trip, required this.onTap, this.action});

  final TripSummary trip;
  final VoidCallback onTap;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = trip.title ?? l10n.notDetermined;
    final saved = trip.scheduleStatus == ScheduleStatus.saved;
    final places = [for (final d in trip.destinations ?? const <TripDestinationRef>[]) d.name].join(', ');
    // Tên chuyến thường là tên nơi đến: khi trùng thì dòng này ghi khoảng ngày, không lặp tên.
    final showPlaces = places.isNotEmpty && places != title;
    final start = DateTime.tryParse(trip.startDate ?? '');
    final phase = saved ? _phase(trip.phase) : null;
    // Gần hôm nay thì ngày và tháng đã đủ rõ; ghi thêm năm chỉ làm chật vé.
    final showYear = start != null && start.difference(DateTime.now()).inDays.abs() > 330;
    return TicketCard(
      title: title,
      onTap: onTap,
      action: action,
      image: tripCover(trip),
      line: switch (saved) {
        false => tripStatusLine(l10n, trip.scheduleStatus),
        true when showPlaces => (icon: Icons.place_outlined, text: places, color: null),
        true => (
            icon: Icons.event_outlined,
            text: tripDates(trip) ?? l10n.notDetermined,
            color: null,
          ),
      },
      facts: [
        if (trip.calendarDays case final days?) (label: l10n.tripsDayLabel, value: '$days'),
        if (start != null)
          (label: l10n.ticketStartDate, value: showYear ? _date(start) : _dayMonth(start))
        else if (saved && showPlaces)
          (label: l10n.ticketStartDate, value: l10n.notDetermined),
        if (phase != null) (label: l10n.ticketPhase, value: phase),
      ],
    );
  }
}

/// Vé đứng của một chuyến của mình (RD-36 xem lưới).
class TripTicketTile extends StatelessWidget {
  const TripTicketTile({super.key, required this.trip, required this.onTap, this.badge});

  final TripSummary trip;
  final VoidCallback onTap;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final saved = trip.scheduleStatus == ScheduleStatus.saved;
    final parts = [
      if (saved) ...[
        if (trip.calendarDays case final days?) l10n.postCardDays(days),
        ?_phase(trip.phase),
      ] else
        tripStatusLine(l10n, trip.scheduleStatus).text,
    ];
    return TicketTile(
      title: trip.title ?? l10n.notDetermined,
      subtitle: parts.isEmpty ? l10n.notDetermined : parts.join(' · '),
      image: tripCover(trip),
      badge: badge,
      onTap: onTap,
    );
  }
}

/// Ảnh bìa của chuyến, không có thì ảnh đóng gói của điểm đến đầu tiên; `null` khi nơi đó chưa có ảnh.
Widget? tripCover(TripSummary trip) {
  final key = PlaceImage.photoKeyOf(trip.destinations?.firstOrNull?.name ?? '');
  final bundled = key == null ? null : ExcludeSemantics(child: PlacePhoto(name: key));
  final url = Uri.tryParse(trip.coverImageUrl ?? '');
  if (url?.scheme != 'https' || url!.host.isEmpty) return bundled;
  return Image.network(
    '$url',
    fit: BoxFit.cover,
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => bundled ?? const TicketNoImage(),
  );
}

/// Khoảng ngày của chuyến, `null` khi thiếu ngày đi hoặc ngày về.
String? tripDates(TripSummary trip) {
  final start = DateTime.tryParse(trip.startDate ?? '');
  final end = DateTime.tryParse(trip.endDate ?? '');
  if (start == null || end == null) return null;
  return start == end ? _date(end) : '${_dayMonth(start)} – ${_date(end)}';
}

/// Ngày trên vé ghi đủ hai chữ số (MASTER §8): 02/01.
String _dayMonth(DateTime d) => '${'${d.day}'.padLeft(2, '0')}/${'${d.month}'.padLeft(2, '0')}';

String _date(DateTime d) => '${_dayMonth(d)}/${d.year}';

String? _phase(TripPhase? phase) => switch (phase) {
      TripPhase.ongoing => L10n.meTripOngoing,
      TripPhase.upcoming => L10n.meTripUpcoming,
      TripPhase.past => L10n.meTripFinished,
      TripPhase.unknown || null => null,
    };

/// Câu trạng thái của chuyến chưa lưu lịch.
TicketLine tripStatusLine(AppLocalizations l10n, ScheduleStatus? status) => switch (status) {
      ScheduleStatus.none => (icon: Icons.event_note, text: l10n.tripsStatusNone, color: null),
      ScheduleStatus.planning => (icon: Icons.hourglass_top, text: l10n.tripsStatusPlanning, color: null),
      ScheduleStatus.optionsReady => (icon: Icons.compare_arrows, text: l10n.tripsStatusOptionsReady, color: null),
      ScheduleStatus.failed => (icon: Icons.error_outline, text: l10n.tripsStatusFailed, color: null),
      ScheduleStatus.mismatch =>
        (icon: Icons.warning_amber, text: l10n.tripsStatusMismatch, color: AppColors.warning),
      _ => (icon: Icons.help_outline, text: l10n.notDetermined, color: null),
    };
